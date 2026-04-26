import Foundation

enum SampleData {
    nonisolated(unsafe) static let profile = UserProfile(
        displayName: "Brian",
        headline: "把長文切成可完成的小進步",
        email: "brian@example.com",
        streakDays: 6,
        totalCardsRead: 124,
        totalFocusMinutes: 213
    )

    nonisolated(unsafe) static let settings = AppSettings(
        fontStyle: "Rounded",
        fontSize: 18,
        isBoldEnabled: false,
        language: "繁體中文",
        voiceGuideEnabled: true
    )

    nonisolated(unsafe) static let overviewModules: [OverviewModule] = [
        OverviewModule(title: "Library", subtitle: "瀏覽卡片資料集與最近進度", systemImage: "books.vertical", status: .done),
        OverviewModule(title: "Create", subtitle: "貼上文字並生成閱讀卡片", systemImage: "wand.and.stars", status: .done),
        OverviewModule(title: "Reader", subtitle: "逐張閱讀、計時與完成回饋", systemImage: "rectangle.on.rectangle", status: .done),
        OverviewModule(title: "Rewards", subtitle: "連續閱讀與成就系統", systemImage: "rosette", status: .done),
        OverviewModule(title: "Review Loop", subtitle: "分散式學習與回顧排程", systemImage: "calendar.badge.clock", status: .inProgress),
        OverviewModule(title: "Import Media", subtitle: "檔案、連結、掃描與影音入口", systemImage: "square.and.arrow.down", status: .planned)
    ]

    nonisolated(unsafe) static let achievements: [Achievement] = [
        Achievement(title: "專注開局", detail: "完成第一輪卡片閱讀", systemImage: "sparkles", tintHex: "F59E0B"),
        Achievement(title: "連續 5 天", detail: "維持連續閱讀習慣", systemImage: "flame.fill", tintHex: "EF4444"),
        Achievement(title: "輕量高手", detail: "單次完成 8 張卡片", systemImage: "figure.mind.and.body", tintHex: "10B981")
    ]

    nonisolated(unsafe) static let focusRecords: [FocusRecord] = [
        FocusRecord(focusedSeconds: 240, completedCards: 4, completionRate: 1.0, intensityLevel: 1),
        FocusRecord(focusedSeconds: 330, completedCards: 5, completionRate: 0.92, intensityLevel: 2),
        FocusRecord(focusedSeconds: 420, completedCards: 7, completionRate: 1.0, intensityLevel: 2)
    ]

    nonisolated(unsafe) static let decks: [CardDeck] = []
}
