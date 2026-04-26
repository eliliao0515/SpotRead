import Foundation
import SwiftUI

enum DeckSourceKind: String, CaseIterable, Identifiable, Codable {
    case text = "文字輸入"
    case file = "文字檔"
    case link = "網路連結"
    case scan = "拍攝掃描"
    case audioVideo = "影音檔"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .text: "character.textbox"
        case .file: "doc.text"
        case .link: "link"
        case .scan: "viewfinder"
        case .audioVideo: "waveform.badge.mic"
        }
    }

    var availabilityLabel: String {
        switch self {
        case .text: "Ready"
        default: "Planned"
        }
    }
}

enum ModuleStatus: String, CaseIterable, Identifiable {
    case done = "Done"
    case inProgress = "In Progress"
    case planned = "Planned"

    var id: String { rawValue }

    var tint: Color {
        switch self {
        case .done: .green
        case .inProgress: .orange
        case .planned: .secondary
        }
    }
}

struct ReadingCard: Identifiable, Hashable, Codable {
    let id: UUID
    let index: Int
    let title: String
    let body: String
    let highlight: String
    let imagePrompt: String

    init(
        id: UUID = UUID(),
        index: Int,
        title: String,
        body: String,
        highlight: String,
        imagePrompt: String
    ) {
        self.id = id
        self.index = index
        self.title = title
        self.body = body
        self.highlight = highlight
        self.imagePrompt = imagePrompt
    }
}

struct CardDeck: Identifiable, Hashable, Codable {
    let id: UUID
    var title: String
    var sourceKind: DeckSourceKind
    var sourceDescription: String
    var createdAt: Date
    var cards: [ReadingCard]
    var coverSymbol: String
    var accentHex: String
    var totalCompletedCards: Int
    var reviewIntervalDays: Int

    init(
        id: UUID = UUID(),
        title: String,
        sourceKind: DeckSourceKind,
        sourceDescription: String,
        createdAt: Date = .now,
        cards: [ReadingCard],
        coverSymbol: String,
        accentHex: String,
        totalCompletedCards: Int = 0,
        reviewIntervalDays: Int = 2
    ) {
        self.id = id
        self.title = title
        self.sourceKind = sourceKind
        self.sourceDescription = sourceDescription
        self.createdAt = createdAt
        self.cards = cards
        self.coverSymbol = coverSymbol
        self.accentHex = accentHex
        self.totalCompletedCards = totalCompletedCards
        self.reviewIntervalDays = reviewIntervalDays
    }

    var progress: Double {
        guard !cards.isEmpty else { return 0 }
        return Double(totalCompletedCards) / Double(cards.count)
    }

    var accentColor: Color {
        Color(hex: accentHex)
    }
}

struct FocusRecord: Identifiable, Hashable, Codable {
    let id: UUID
    let date: Date
    let focusedSeconds: TimeInterval
    let completedCards: Int
    let completionRate: Double
    let intensityLevel: Int

    init(
        id: UUID = UUID(),
        date: Date = .now,
        focusedSeconds: TimeInterval,
        completedCards: Int,
        completionRate: Double,
        intensityLevel: Int
    ) {
        self.id = id
        self.date = date
        self.focusedSeconds = focusedSeconds
        self.completedCards = completedCards
        self.completionRate = completionRate
        self.intensityLevel = intensityLevel
    }
}

struct Achievement: Identifiable, Hashable, Codable {
    let id: UUID
    let title: String
    let detail: String
    let systemImage: String
    let unlockedAt: Date
    let tintHex: String

    init(
        id: UUID = UUID(),
        title: String,
        detail: String,
        systemImage: String,
        unlockedAt: Date = .now,
        tintHex: String
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.systemImage = systemImage
        self.unlockedAt = unlockedAt
        self.tintHex = tintHex
    }

    var tint: Color {
        Color(hex: tintHex)
    }
}

struct UserProfile: Hashable, Codable {
    var displayName: String
    var headline: String
    var email: String
    var streakDays: Int
    var totalCardsRead: Int
    var totalFocusMinutes: Int
}

struct AppSettings: Hashable, Codable {
    var fontStyle: String
    var fontSize: Double
    var isBoldEnabled: Bool
    var language: String
    var voiceGuideEnabled: Bool
}

struct ReadingPlan: Hashable {
    let recommendedCards: Int
    let estimatedMinutes: Int
    let intensityLabel: String
    let guidance: String
}

struct ReadingSummary: Identifiable, Hashable {
    let id: UUID
    let deckTitle: String
    let completedCards: Int
    let totalCardsInDeck: Int
    let focusedSeconds: TimeInterval
    let completionRate: Double
    let nextPlan: ReadingPlan
    let encouragement: String

    init(
        id: UUID = UUID(),
        deckTitle: String,
        completedCards: Int,
        totalCardsInDeck: Int,
        focusedSeconds: TimeInterval,
        completionRate: Double,
        nextPlan: ReadingPlan,
        encouragement: String
    ) {
        self.id = id
        self.deckTitle = deckTitle
        self.completedCards = completedCards
        self.totalCardsInDeck = totalCardsInDeck
        self.focusedSeconds = focusedSeconds
        self.completionRate = completionRate
        self.nextPlan = nextPlan
        self.encouragement = encouragement
    }
}

struct OverviewModule: Identifiable, Hashable {
    let id: UUID
    let title: String
    let subtitle: String
    let systemImage: String
    let status: ModuleStatus

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        systemImage: String,
        status: ModuleStatus
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.status = status
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch cleaned.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 53, 90, 120)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

extension TimeInterval {
    var minutesAndSeconds: String {
        let minutes = Int(self) / 60
        let seconds = Int(self) % 60
        return "\(minutes)m \(seconds)s"
    }
}
