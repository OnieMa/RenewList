import SwiftUI

@main
struct RenewListApp: App {
    @StateObject private var store = RenewListStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(store.darkMode ? .dark : .light)
        }
    }
}
