import Foundation
import Combine
import PDFKit
import FirebaseAuth

@MainActor
final class ADHDAppState: ObservableObject {
    @Published var userProfile: UserProfile
    @Published var settings: AppSettings
    @Published var decks: [CardDeck]
    @Published var achievements: [Achievement]
    @Published var focusRecords: [FocusRecord]
    @Published var overviewModules: [OverviewModule]
    @Published var isGeneratingDeck = false
    @Published var isAuthenticated = false
    @Published var authErrorMessage: String?

    private let cardService: CardGenerationServicing
    private let imagePromptService: CardImagePromptServicing
    private let voiceGuideService: VoiceGuideServicing

    init(
        userProfile: UserProfile = SampleData.profile,
        settings: AppSettings = SampleData.settings,
        decks: [CardDeck] = SampleData.decks,
        achievements: [Achievement] = SampleData.achievements,
        focusRecords: [FocusRecord] = SampleData.focusRecords,
        overviewModules: [OverviewModule] = SampleData.overviewModules,
        cardService: CardGenerationServicing? = nil,
        imagePromptService: CardImagePromptServicing? = nil,
        voiceGuideService: VoiceGuideServicing? = nil
    ) {
        self.userProfile = userProfile
        self.settings = settings
        self.decks = decks
        self.achievements = achievements
        self.focusRecords = focusRecords
        self.overviewModules = overviewModules
        self.cardService = cardService ?? MockCardGenerationService()
        self.imagePromptService = imagePromptService ?? MockCardImagePromptService()
        self.voiceGuideService = voiceGuideService ?? MockVoiceGuideService()
    }

    func restoreSessionIfPossible() async {
        if let user = FirebaseAuthService.shared.currentUser {
            applyAuthenticatedUser(user)
            isAuthenticated = true
        } else {
            isAuthenticated = false
        }
    }

    func loginWithAccount(email: String, password: String) async -> Bool {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalizedEmail.isEmpty, !password.isEmpty else {
            authErrorMessage = "請輸入 Email 和密碼"
            return false
        }

        do {
            let user = try await FirebaseAuthService.shared.signIn(email: normalizedEmail, password: password)
            applyAuthenticatedUser(user)
            isAuthenticated = true
            authErrorMessage = nil
            return true
        } catch {
            authErrorMessage = error.localizedDescription
            return false
        }
    }

    func registerAccount(displayName: String, email: String, password: String) async -> Bool {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let trimmedName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !normalizedEmail.isEmpty, !trimmedName.isEmpty, !trimmedPassword.isEmpty else {
            authErrorMessage = "請完整填寫註冊資料"
            return false
        }

        do {
            let user = try await FirebaseAuthService.shared.register(
                displayName: trimmedName,
                email: normalizedEmail,
                password: trimmedPassword
            )
            applyAuthenticatedUser(user)
            isAuthenticated = true
            authErrorMessage = nil
            return true
        } catch {
            authErrorMessage = error.localizedDescription
            return false
        }
    }

    func loginWithGoogle() async -> Bool {
        do {
            let user = try await FirebaseAuthService.shared.signInWithGoogle()
            applyAuthenticatedUser(user)
            isAuthenticated = true
            authErrorMessage = nil
            return true
        } catch {
            authErrorMessage = error.localizedDescription
            return false
        }
    }

    func handleAuthCallback(_ url: URL) async {
        _ = FirebaseAuthService.shared.handleOpenURL(url)
    }

    func logout() {
        do {
            try FirebaseAuthService.shared.signOut()
            isAuthenticated = false
            authErrorMessage = nil
        } catch {
            authErrorMessage = error.localizedDescription
        }
    }

    var totalCompletionRate: Double {
        let totalCards = decks.reduce(0) { $0 + $1.cards.count }
        let totalCompleted = decks.reduce(0) { $0 + $1.totalCompletedCards }
        guard totalCards > 0 else { return 0 }
        return Double(totalCompleted) / Double(totalCards)
    }

    var averageFocusSeconds: TimeInterval {
        guard !focusRecords.isEmpty else { return 0 }
        return focusRecords.map(\.focusedSeconds).reduce(0, +) / Double(focusRecords.count)
    }

    func readingPlan(for deck: CardDeck) -> ReadingPlan {
        let lastCompletion = focusRecords.first?.completionRate ?? 0.9
        let avgFocusMinutes = max(3, Int(averageFocusSeconds / 60))
        let baseCards = max(3, min(deck.cards.count, avgFocusMinutes + 1))
        let adjustedCards = lastCompletion >= 0.95 ? min(deck.cards.count, baseCards + 1) : max(3, baseCards - 1)
        let intensity = adjustedCards >= 6 ? "進階" : adjustedCards >= 4 ? "穩定" : "暖身"
        let guidance = lastCompletion >= 0.95
            ? "你最近完成度很好，下次可以多挑戰 1 張卡片。"
            : "先維持低壓力節奏，等完成率穩定後再增加份量。"

        return ReadingPlan(
            recommendedCards: adjustedCards,
            estimatedMinutes: max(5, adjustedCards * 2),
            intensityLabel: intensity,
            guidance: guidance
        )
    }

    func deck(by id: UUID) -> CardDeck? {
        decks.first { $0.id == id }
    }

    func makeImagePrompt(for card: ReadingCard) -> String {
        imagePromptService.makePrompt(for: card)
    }

    func makeVoiceGuide(for card: ReadingCard) -> String {
        voiceGuideService.narration(for: card)
    }

    func generateDeck(title: String, inputText: String, sourceKind: DeckSourceKind) async {
        guard !isGeneratingDeck else { return }
        isGeneratingDeck = true
        let deck = await cardService.generateDeck(title: title, from: inputText, sourceKind: sourceKind)
        decks.insert(deck, at: 0)
        isGeneratingDeck = false
    }

    func importDeck(from fileURL: URL, titleOverride: String? = nil) async {
        let fallbackTitle = fileURL.deletingPathExtension().lastPathComponent
        let trimmedOverride = titleOverride?.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalTitle = (trimmedOverride?.isEmpty == false) ? trimmedOverride! : fallbackTitle
        guard let content = extractText(from: fileURL) else { return }
        await generateDeck(title: finalTitle, inputText: content, sourceKind: .file)
    }

    func completeSession(for deckID: UUID, completedCards: Int, focusedSeconds: TimeInterval) -> ReadingSummary? {
        guard let index = decks.firstIndex(where: { $0.id == deckID }) else { return nil }

        let deck = decks[index]
        let cappedCompletedCards = min(deck.cards.count, max(deck.totalCompletedCards, completedCards))
        decks[index].totalCompletedCards = cappedCompletedCards

        let completionRate = deck.cards.isEmpty ? 0 : Double(completedCards) / Double(deck.cards.count)
        let focusRecord = FocusRecord(
            focusedSeconds: focusedSeconds,
            completedCards: completedCards,
            completionRate: completionRate,
            intensityLevel: readingPlan(for: deck).recommendedCards
        )
        focusRecords.insert(focusRecord, at: 0)

        userProfile.totalCardsRead += completedCards
        userProfile.totalFocusMinutes += Int(focusedSeconds / 60)

        unlockAchievementsIfNeeded(completedCards: completedCards, focusedSeconds: focusedSeconds)
        let refreshedDeck = decks[index]
        let nextPlan = readingPlan(for: refreshedDeck)

        return ReadingSummary(
            deckTitle: refreshedDeck.title,
            completedCards: completedCards,
            totalCardsInDeck: refreshedDeck.cards.count,
            focusedSeconds: focusedSeconds,
            completionRate: completionRate,
            nextPlan: nextPlan,
            encouragement: completionRate >= 0.95 ? "這次節奏很穩，下一輪可以把重點量再往上推一點。" : "你已經完成了一輪有效閱讀，先維持這個節奏就很棒。"
        )
    }

    private func unlockAchievementsIfNeeded(completedCards: Int, focusedSeconds: TimeInterval) {
        if completedCards >= 5, !achievements.contains(where: { $0.title == "專注加碼" }) {
            achievements.insert(
                Achievement(
                    title: "專注加碼",
                    detail: "單次完成 5 張以上卡片",
                    systemImage: "bolt.heart.fill",
                    tintHex: "3B82F6"
                ),
                at: 0
            )
        }

        if focusedSeconds >= 300, !achievements.contains(where: { $0.title == "5 分鐘專注" }) {
            achievements.insert(
                Achievement(
                    title: "5 分鐘專注",
                    detail: "首次達成 5 分鐘連續閱讀",
                    systemImage: "timer.circle.fill",
                    tintHex: "14B8A6"
                ),
                at: 0
            )
        }
    }

    private func extractText(from fileURL: URL) -> String? {
        let didAccess = fileURL.startAccessingSecurityScopedResource()
        defer {
            if didAccess {
                fileURL.stopAccessingSecurityScopedResource()
            }
        }

        if fileURL.pathExtension.lowercased() == "pdf" {
            return PDFDocument(url: fileURL)?.string?.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        return try? String(contentsOf: fileURL, encoding: .utf8)
    }

    private func applyAuthenticatedUser(_ user: User) {
        if let displayName = user.displayName, !displayName.isEmpty {
            userProfile.displayName = displayName
        } else {
            let fallback = user.email?.split(separator: "@").first.map(String.init) ?? "User"
            userProfile.displayName = fallback.isEmpty ? "User" : fallback.capitalized
        }
        userProfile.email = user.email ?? userProfile.email
    }
}
