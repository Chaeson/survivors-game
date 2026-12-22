import StoreKit
import StoreKitTest
import XCTest
@testable import StoreHost

@MainActor
final class StoreChecks: XCTestCase {
    private func value(_ name: String) -> String {
        getenv("NIGHTFALL_" + name).map { String(cString: $0) } ?? ""
    }

    private func waitFor(_ name: String, _ expected: String, line: UInt = #line) async throws {
        for _ in 0..<100 {
            if value(name) == expected { return }
            try await Task.sleep(nanoseconds: 100_000_000)
        }
        XCTFail("Expected \(name) = \(expected), got \(value(name))", line: line)
    }

    func testCatalogAndOwnership() async throws {
        let url = try XCTUnwrap(Bundle(for: StoreChecks.self).url(forResource: "Nightfall", withExtension: "storekit"))
        let store = try SKTestSession(contentsOf: url)
        store.disableDialogs = true
        store.clearTransactions()
        defer { store.clearTransactions() }
        let productID = "com.chaeson.nightfallsurvivors.bloodmoon"
        NightfallStore.shared.start()
        XCTAssertEqual(value("NATIVE"), "store")
        try await waitFor("BLOOD", "0")
        setenv("NIGHTFALL_REQUEST", "1:catalog", 1)
        try await waitFor("RESPONSE", "1:ready")
        XCTAssertFalse(value("PRICE").isEmpty)
        let transaction = try await store.buyProduct(identifier: productID)
        guard transaction.environment == .xcode else { return XCTFail("Requires a local test session") }
        XCTAssertEqual(transaction.productType, .nonConsumable)
        XCTAssertEqual(transaction.productID, productID)
        try await waitFor("BLOOD", "1")
        unsetenv("NIGHTFALL_BLOOD")
        setenv("NIGHTFALL_REQUEST", "2:restore", 1)
        try await waitFor("RESPONSE", "2:restored")
        try await waitFor("BLOOD", "1")
        try store.refundTransaction(identifier: UInt(transaction.id))
        try await waitFor("BLOOD", "0")
        store.clearTransactions()
        setenv("NIGHTFALL_REQUEST", "3:buy", 1)
        try await waitFor("RESPONSE", "3:purchased")
        try await waitFor("BLOOD", "1")
    }
}
