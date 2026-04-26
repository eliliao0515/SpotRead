import SwiftUI

struct CreateCardDeckView: View {
    @EnvironmentObject private var appState: ADHDAppState
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var sourceKind: DeckSourceKind = .text
    @State private var inputText = "把想閱讀的文章、書摘或上課筆記貼進來，系統會幫你拆成小卡片，方便在通勤或睡前 5 分鐘完成一輪閱讀。"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HeroHeaderCard(
                    title: "建立卡片資料集",
                    subtitle: "先用文字輸入完成 MVP，再往檔案與掃描擴充",
                    detail: "目前可直接用文字生成，其他入口已先預留在流程內。",
                    tint: .blue
                )

                SectionShell(title: "資料集資訊", subtitle: "先命名，再選擇輸入來源") {
                    TextField("例如：深度工作書摘", text: $title)
                        .textFieldStyle(.roundedBorder)
                    Picker("來源", selection: $sourceKind) {
                        ForEach(DeckSourceKind.allCases) { kind in
                            Label(kind.rawValue, systemImage: kind.systemImage)
                                .tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                SectionShell(title: "內容輸入", subtitle: "文字輸入可直接生成；其他來源先作為功能入口展示") {
                    TextEditor(text: $inputText)
                        .frame(minHeight: 220)
                        .padding(12)
                        .background(Color(.tertiarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }

                SectionShell(title: "延伸匯入入口", subtitle: "功能入口先就位，方便後續串接") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(DeckSourceKind.allCases.filter { $0 != .text }) { kind in
                            VStack(alignment: .leading, spacing: 10) {
                                Image(systemName: kind.systemImage)
                                    .font(.title2)
                                    .foregroundStyle(.teal)
                                Text(kind.rawValue)
                                    .font(.headline)
                                Text(kind.availabilityLabel)
                                    .font(.caption.bold())
                                    .foregroundStyle(kind.availabilityLabel == "Ready" ? .green : .orange)
                            }
                            .frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
                            .padding(16)
                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                        }
                    }
                }

                Button {
                    Task {
                        await appState.generateDeck(title: title, inputText: inputText, sourceKind: sourceKind)
                        dismiss()
                    }
                } label: {
                    HStack {
                        if appState.isGeneratingDeck {
                            ProgressView()
                                .tint(.white)
                        }
                        Text(appState.isGeneratingDeck ? "生成中..." : "生成卡片資料集")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .foregroundStyle(.white)
                }
                .disabled(appState.isGeneratingDeck || inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding()
        }
        .navigationTitle("Create")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("關閉") {
                    dismiss()
                }
            }
        }
    }
}

struct CreateCardDeckView_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer {
            NavigationStack {
                CreateCardDeckView()
            }
        }
    }
}
