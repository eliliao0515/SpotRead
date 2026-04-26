import Combine
import SwiftUI

struct CardReaderView: View {
    @EnvironmentObject private var appState: ADHDAppState
    @Environment(\.dismiss) private var dismiss

    let deckID: UUID

    @State private var currentIndex = 0
    @State private var elapsedSeconds: TimeInterval = 0
    @State private var summary: ReadingSummary?
    @State private var hasSubmittedCompletion = false
    @GestureState private var dragOffsetY: CGFloat = 0
    @State private var animatedOffsetY: CGFloat = 0
    @State private var isPageTurning = false
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var deck: CardDeck? {
        appState.deck(by: deckID)
    }

    var body: some View {
        Group {
            if let deck {
                ZStack {
                    Color(.systemBackground)
                        .ignoresSafeArea()

                    VStack(alignment: .leading, spacing: 24) {
                        topProgressBar(deck: deck)

                        GeometryReader { proxy in
                            verticalPager(deck: deck, size: proxy.size)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
                }
                .navigationBarBackButtonHidden(true)
                .toolbar(.hidden, for: .navigationBar)
                .onReceive(timer) { _ in
                    elapsedSeconds += 1
                }
                .sheet(item: $summary) { summary in
                    NavigationStack {
                        ReadingSummaryView(summary: summary) {
                            self.summary = nil
                            DispatchQueue.main.async {
                                dismiss()
                            }
                        }
                    }
                }
            } else {
                ContentUnavailableView("找不到卡片資料集", systemImage: "exclamationmark.circle")
            }
        }
    }

    private func topProgressBar(deck: CardDeck) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.black.opacity(0.82))
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color(.systemGray6)))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    ProgressView(value: readingProgress(in: deck))
                        .tint(.green)
                    Text("\(Int(readingProgress(in: deck) * 100))%/100%")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.primary)
                }

                Text("\(currentIndex + 1)/\(deck.cards.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func readingProgress(in deck: CardDeck) -> Double {
        guard !deck.cards.isEmpty else { return 0 }
        return Double(currentIndex + 1) / Double(deck.cards.count)
    }

    private func verticalPager(deck: CardDeck, size: CGSize) -> some View {
        let activeOffsetY = isPageTurning ? animatedOffsetY : dragOffsetY
        let previewDirection = dragDirection(for: activeOffsetY)
        let incomingIndex = targetIndex(for: deck, direction: previewDirection)
        let dragProgress = min(abs(activeOffsetY) / max(size.height, 1), 1)

        return ZStack {
            if let incomingIndex {
                cardContent(deck.cards[incomingIndex])
                    .frame(width: size.width, height: size.height)
                    .offset(y: baseOffset(height: size.height, direction: previewDirection) + activeOffsetY)
                    .scaleEffect(0.88 + dragProgress * 0.12)
                    .opacity(0.35 + dragProgress * 0.65)
            }

            cardContent(deck.cards[currentIndex])
                .frame(width: size.width, height: size.height)
                .offset(y: activeOffsetY)
                .scaleEffect(1.0 - dragProgress * 0.08)
                .opacity(1.0 - dragProgress * 0.45)
                .rotation3DEffect(
                    .degrees(Double(activeOffsetY / max(size.height, 1)) * 10),
                    axis: (x: 1, y: 0, z: 0),
                    perspective: 0.5
                )
                .shadow(color: .black.opacity(0.12), radius: 18, y: 8)
        }
        .clipped()
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 14)
                .updating($dragOffsetY) { value, state, _ in
                    guard !isPageTurning else { return }
                    state = value.translation.height
                }
                .onEnded { value in
                    handleSwipeEnded(value: value, deck: deck, size: size)
                }
        )
        .animation(.interactiveSpring(response: 0.26, dampingFraction: 0.82), value: dragOffsetY)
        .animation(.easeOut(duration: 0.22), value: animatedOffsetY)
    }

    private func cardContent(_ card: ReadingCard) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            if !card.title.isEmpty {
                Text(card.title)
                    .font(.title.bold())
                    .foregroundStyle(.primary)
            }

            Text(card.body)
                .font(
                    .system(
                        size: appState.settings.fontSize,
                        weight: appState.settings.isBoldEnabled ? .bold : .regular,
                        design: appState.settings.fontStyle == "Rounded" ? .rounded : .default
                    )
                )
                .foregroundStyle(.primary)
                .lineSpacing(6)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
        .padding(.vertical, 6)
    }

    private func handleSwipeEnded(value: DragGesture.Value, deck: CardDeck, size: CGSize) {
        guard !isPageTurning else { return }

        let threshold = max(100, size.height * 0.15)
        let translation = value.translation.height

        if translation < -threshold, currentIndex < deck.cards.count - 1 {
            turnPage(direction: -1, targetIndex: currentIndex + 1, height: size.height)
        } else if translation < -threshold, currentIndex == deck.cards.count - 1 {
            triggerCompletionIfNeeded(for: deck)
        } else if translation > threshold, currentIndex > 0 {
            turnPage(direction: 1, targetIndex: currentIndex - 1, height: size.height)
        }
    }

    private func triggerCompletionIfNeeded(for deck: CardDeck) {
        guard !hasSubmittedCompletion else { return }
        hasSubmittedCompletion = true
        summary = appState.completeSession(
            for: deck.id,
            completedCards: deck.cards.count,
            focusedSeconds: elapsedSeconds
        )
    }

    private func turnPage(direction: Int, targetIndex: Int, height: CGFloat) {
        isPageTurning = true
        withAnimation(.easeOut(duration: 0.22)) {
            animatedOffsetY = direction < 0 ? -height : height
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            currentIndex = targetIndex
            animatedOffsetY = 0
            isPageTurning = false
        }
    }

    private func dragDirection(for offset: CGFloat) -> Int {
        if offset < 0 { return -1 }
        if offset > 0 { return 1 }
        return 0
    }

    private func targetIndex(for deck: CardDeck, direction: Int) -> Int? {
        if direction < 0, currentIndex < deck.cards.count - 1 { return currentIndex + 1 }
        if direction > 0, currentIndex > 0 { return currentIndex - 1 }
        return nil
    }

    private func baseOffset(height: CGFloat, direction: Int) -> CGFloat {
        direction < 0 ? height : -height
    }

}

struct CardReaderView_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer {
            NavigationStack {
                CardReaderView(deckID: SampleData.decks.first?.id ?? UUID())
            }
        }
    }
}
