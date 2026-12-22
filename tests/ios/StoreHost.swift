import SwiftUI

// Only the StoreKit bridge runs here. No game engine or advertising SDK is linked.
@main
struct StoreHost: App {
    var body: some Scene {
        WindowGroup {
            Text("밤의 숲 · 구매 테스트")
        }
    }
}
