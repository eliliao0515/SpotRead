import SwiftUI
import FirebaseCore

@main
struct ADHDApp: App {
    init() {
        FirebaseApp.configure()
    }
    
    @StateObject private var appState = ADHDAppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .task {
                    await appState.restoreSessionIfPossible()
                }
                .onOpenURL { url in
                    Task {
                        await appState.handleAuthCallback(url)
                    }
                }
        }
    }
}
