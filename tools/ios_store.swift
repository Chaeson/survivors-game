import UIKit
import StoreKit
#if canImport(GoogleMobileAds)
import GoogleMobileAds
#endif

// The exported Godot target calls this once from its Apple plugin entry point.
@_cdecl("nightfall_store_start")
public func nightfallStoreStart() {
    DispatchQueue.main.async { NightfallStore.shared.start() }
}

@MainActor
final class NightfallStore: NSObject {
    static let shared = NightfallStore()
    private let productID = "com.chaeson.nightfallsurvivors.bloodmoon"
    private var product: Product?
    private var running = false
    private var busy = false
    private var token = ""
    private var adsEnabled = false
    #if canImport(GoogleMobileAds)
    private var rewardAd: RewardedAd?
    private var earned = false
    #endif

    // A single ephemeral request slot, scoped to this app process. Godot and UIKit
    // both read and write it on the main thread. No receipts or account data cross it.
    func start() {
        guard !running else { return }
        running = true
        #if canImport(GoogleMobileAds)
        adsEnabled = Bundle.main.object(forInfoDictionaryKey: "GADApplicationIdentifier") != nil
        #endif
        setenv("NIGHTFALL_NATIVE", adsEnabled ? "store+ads" : "store", 1)
        Task {
            for await update in Transaction.updates {
                guard case .verified(let transaction) = update, transaction.productID == productID else { continue }
                await refreshOwnership()
                await transaction.finish()
            }
        }
        Task { await refreshOwnership() }
        let timer = Timer(timeInterval: 0.25, target: self, selector: #selector(poll), userInfo: nil, repeats: true)
        timer.tolerance = 0.05
        RunLoop.main.add(timer, forMode: .common)
    }

    private func refreshOwnership() async {
        var owns = false
        for await entry in Transaction.currentEntitlements {
            if case .verified(let item) = entry, item.productID == productID, item.revocationDate == nil {
                owns = true
            }
        }
        setenv("NIGHTFALL_BLOOD", owns ? "1" : "0", 1)
    }

    @objc private func poll() {
        guard !busy, let raw = getenv("NIGHTFALL_REQUEST") else { return }
        let request = String(cString: raw).split(separator: ":", maxSplits: 1)
        unsetenv("NIGHTFALL_REQUEST")
        guard request.count == 2 else { return }
        token = String(request[0])
        busy = true
        let action = String(request[1])
        Task {
            do {
                switch action {
                case "catalog":
                    product = try await Product.products(for: [productID]).first
                    setenv("NIGHTFALL_PRICE", product?.displayPrice ?? "", 1)
                    finish(product == nil ? "unavailable" : "ready")
                case "buy":
                    guard let product else { finish("unavailable"); return }
                    switch try await product.purchase() {
                    case .success(.verified(let transaction)):
                        guard transaction.productID == productID, transaction.revocationDate == nil else { finish("failed"); return }
                        await refreshOwnership()
                        await transaction.finish()
                        finish("purchased")
                    case .pending: finish("pending")
                    case .userCancelled: finish("cancelled")
                    default: finish("failed")
                    }
                case "restore":
                    try await AppStore.sync()
                    await refreshOwnership()
                    finish("restored")
                #if canImport(GoogleMobileAds)
                case "reward":
                    guard adsEnabled else { finish("unavailable"); return }
                    earned = false
                    await MobileAds.shared.start()
                    let loaded = try await RewardedAd.load(with: "ca-app-pub-3940256099942544/1712485313", request: Request())
                    guard UIApplication.shared.applicationState == .active,
                          let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
                          let view = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController,
                          view.presentedViewController == nil, !cancelled else { finish("cancelled"); return }
                    rewardAd = loaded
                    loaded.fullScreenContentDelegate = self
                    loaded.present(from: view) { self.earned = true }
                #endif
                default: finish("unavailable")
                }
            } catch { finish("failed") }
        }
    }

    private var cancelled: Bool {
        guard let raw = getenv("NIGHTFALL_CANCEL") else { return false }
        return String(cString: raw) == token
    }

    private func finish(_ result: String) {
        setenv("NIGHTFALL_RESPONSE", token + ":" + result, 1)
        busy = false
    }
}

#if canImport(GoogleMobileAds)
extension NightfallStore: FullScreenContentDelegate {
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        rewardAd = nil
        finish(earned ? "rewarded" : "skipped")
    }

    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        rewardAd = nil
        finish("failed")
    }
}
#endif
