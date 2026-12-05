import SwiftUI

@main
struct SanbaApp: App {
    @StateObject private var reader = NFCReader()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(reader)
        }
    }
}
