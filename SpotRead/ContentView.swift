import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var appState: ADHDAppState
    @State private var selectedTab: AppTab = .library

    var body: some View {
        Group {
            if appState.isAuthenticated {
                TabView(selection: $selectedTab) {
                    Tab("書庫", systemImage: "books.vertical", value: .library) {
                        NavigationStack {
                            LibraryView()
                        }
                    }

                    Tab("帳戶", systemImage: "person.crop.circle", value: .profile) {
                        NavigationStack {
                            ProfileView()
                        }
                    }
                }
                .tint(.teal)
            } else {
                AuthView()
            }
        }
    }
}

private enum AppTab: Hashable {
    case library
    case profile
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer {
            ContentView()
        }
    }
}
