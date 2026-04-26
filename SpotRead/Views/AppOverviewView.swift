import SwiftUI

struct AppOverviewView: View {
    @EnvironmentObject private var appState: ADHDAppState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HeroHeaderCard(
                    title: "整體總覽",
                    subtitle: "一頁看完產品定位、模組與流程",
                    detail: "適合提案展示、開發導覽與快速檢查資訊架構。",
                    tint: .indigo
                )

                SectionShell(title: "核心定位", subtitle: "不是另一個閱讀器，而是閱讀加專注訓練") {
                    Text("把文章或書摘切成可完成的小卡片，讓使用者在通勤、課間或睡前 5 分鐘，用有限任務建立閱讀節奏與長期記憶。")
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                }

                SectionShell(title: "主要模組", subtitle: "目前規劃與開發狀態") {
                    VStack(spacing: 12) {
                        ForEach(appState.overviewModules) { module in
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: module.systemImage)
                                    .font(.title3)
                                    .frame(width: 32)
                                    .foregroundStyle(.teal)
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(module.title)
                                            .font(.headline)
                                        Spacer()
                                        StatusBadge(status: module.status)
                                    }
                                    Text(module.subtitle)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(14)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                    }
                }

                SectionShell(title: "使用流程", subtitle: "從輸入到回顧的完整路徑") {
                    VStack(alignment: .leading, spacing: 12) {
                        flowRow(step: "1", title: "匯入內容", detail: "文字輸入先完成，檔案、連結、掃描與影音入口已預留。")
                        flowRow(step: "2", title: "AI 生成卡片", detail: "利用文字切分與重點摘要，建立可讀性高的小卡片。")
                        flowRow(step: "3", title: "閱讀與計時", detail: "逐張閱讀、顯示進度，並同步記錄專注時間。")
                        flowRow(step: "4", title: "完成回饋", detail: "顯示完成率、鼓勵訊息與下一次建議任務強度。")
                        flowRow(step: "5", title: "分散式回顧", detail: "依最近表現調整卡片數與回顧節奏。")
                    }
                }
            }
            .padding()
        }
        .navigationTitle("App Overview")
        .background(Color(.systemGroupedBackground))
    }

    private func flowRow(step: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(step)
                .font(.headline.bold())
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(.teal, in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct AppOverviewView_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer {
            NavigationStack {
                AppOverviewView()
            }
        }
    }
}
