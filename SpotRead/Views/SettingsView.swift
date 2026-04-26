import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: ADHDAppState

    var body: some View {
        Form {
            Section("文字設定") {
                Picker("字體樣式", selection: binding(\.settings.fontStyle)) {
                    Text("Default").tag("Default")
                    Text("Rounded").tag("Rounded")
                }
                Stepper(value: binding(\.settings.fontSize), in: 14...30, step: 1) {
                    Text("字體大小 \(Int(appState.settings.fontSize))")
                }
                Toggle("粗體顯示", isOn: binding(\.settings.isBoldEnabled))
            }

            Section("閱讀輔助") {
                Toggle("語音導讀", isOn: binding(\.settings.voiceGuideEnabled))
                Picker("語言", selection: binding(\.settings.language)) {
                    Text("繁體中文").tag("繁體中文")
                    Text("English").tag("English")
                    Text("日本語").tag("日本語")
                }
            }

            Section("開發規則") {
                Label("支援 iOS 26 以上", systemImage: "iphone")
                Label("全部畫面使用 SwiftUI", systemImage: "swift")
                Label("每個 View 都提供 #Preview", systemImage: "eye")
            }
        }
        .navigationTitle("Settings")
    }

    private func binding<Value>(_ keyPath: ReferenceWritableKeyPath<ADHDAppState, Value>) -> Binding<Value> {
        Binding(
            get: { appState[keyPath: keyPath] },
            set: { appState[keyPath: keyPath] = $0 }
        )
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer {
            NavigationStack {
                SettingsView()
            }
        }
    }
}
