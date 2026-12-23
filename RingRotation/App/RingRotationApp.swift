import SwiftUI

@main
struct RingRotationApp: App {
    @State private var store = RotationStore(persistence: FileRotationPersistence())

    var body: some Scene {
        WindowGroup {
            RootView(store: store)
        }
    }
}
