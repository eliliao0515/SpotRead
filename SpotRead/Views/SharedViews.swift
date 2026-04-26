import SwiftUI

struct HeroHeaderCard: View {
    let title: String
    let subtitle: String
    let detail: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text(subtitle)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.92))
            Text(detail)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.84))
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [tint, tint.opacity(0.75), Color.black.opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

struct MetricPill: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(value)
                .font(.title3.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct SectionShell<Content: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.title3.bold())
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct StatusBadge: View {
    let status: ModuleStatus

    var body: some View {
        Text(status.rawValue)
            .font(.caption.bold())
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(status.tint.opacity(0.15), in: Capsule())
            .foregroundStyle(status.tint)
    }
}

struct SharedViews_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            VStack(spacing: 16) {
                HeroHeaderCard(
                    title: "CardPants",
                    subtitle: "低壓力卡片閱讀",
                    detail: "把長文拆成可完成的小任務",
                    tint: .teal
                )
                HStack {
                    MetricPill(value: "82%", label: "完成率")
                    MetricPill(value: "5m", label: "專注時間")
                }
                SectionShell(title: "模組狀態", subtitle: "快速瀏覽整個 App") {
                    HStack {
                        StatusBadge(status: .done)
                        StatusBadge(status: .inProgress)
                        StatusBadge(status: .planned)
                    }
                }
            }
            .padding()
        }
    }
}
