import SwiftUI

@MainActor
func previewAppState() -> ADHDAppState {
    ADHDAppState()
}

struct PreviewContainer<Content: View>: View {
    let content: () -> Content

    var body: some View {
        content()
            .environmentObject(previewAppState())
    }
}
