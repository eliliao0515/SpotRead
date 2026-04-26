import SwiftUI

struct ReadingSummaryView: View {
    let summary: ReadingSummary
    let onReturnToLibrary: (() -> Void)?

    @State private var showsRewards = false
    @State private var firstProgressValue: CGFloat = 0
    @State private var secondProgressValue: CGFloat = 0
    @State private var thirdProgressValue: CGFloat = 0
    @State private var firstVisible = false
    @State private var secondVisible = false
    @State private var thirdVisible = false

    var body: some View {
        ZStack {
            ReadingSummaryBackground()

            VStack(spacing: 0) {
                Spacer(minLength: 110)

                Text("閱讀完成")
                    .font(.system(size: 42, weight: .heavy))
                    .foregroundStyle(Color(red: 0.28, green: 0.66, blue: 0.96))
                    .padding(.bottom, 50)

                VStack(spacing: 40) {
                    questCard(
                        title: "完成率",
                        value: "100%",
                        progress: firstProgressValue,
                        chestAssetName: "BlueGreen"
                    )
                    .opacity(firstVisible ? 1 : 0)
                    .offset(y: firstVisible ? 0 : 26)

                    questCard(
                        title: "完成卡片數",
                        value: "\(summary.totalCardsInDeck)/\(summary.totalCardsInDeck)",
                        progress: secondProgressValue,
                        chestAssetName: "Purple"
                    )
                    .opacity(secondVisible ? 1 : 0)
                    .offset(y: secondVisible ? 0 : 26)

                    questCard(
                        title: "閱讀時間",
                        value: summary.focusedSeconds.hhmmString,
                        progress: thirdProgressValue,
                        chestAssetName: "Red"
                    )
                    .opacity(thirdVisible ? 1 : 0)
                    .offset(y: thirdVisible ? 0 : 26)
                }
                .padding(.horizontal, 16)

                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .safeAreaInset(edge: .bottom) {
            Button("領取獎勵") {
                showsRewards = true
            }
            .font(.headline.weight(.semibold))
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .foregroundStyle(.white)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.19, green: 0.46, blue: 1.0),
                        Color(red: 0.20, green: 0.21, blue: 0.98)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.42), lineWidth: 1)
            }
            .shadow(color: .blue.opacity(0.28), radius: 14, y: 8)
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 14)
            .background(.ultraThinMaterial)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $showsRewards) {
            RewardsView(onReturnToLibrary: onReturnToLibrary)
        }
        .onAppear { animateQuestCards() }
    }

    private func animateQuestCards() {
        firstVisible = false
        secondVisible = false
        thirdVisible = false
        firstProgressValue = 0
        secondProgressValue = 0
        thirdProgressValue = 0

        withAnimation(.spring(response: 0.48, dampingFraction: 0.86)) {
            firstVisible = true
        }
        withAnimation(.linear(duration: 0.55).delay(0.06)) {
            firstProgressValue = 1
        }

        withAnimation(.spring(response: 0.48, dampingFraction: 0.86).delay(0.66)) {
            secondVisible = true
        }
        withAnimation(.linear(duration: 0.55).delay(0.72)) {
            secondProgressValue = 1
        }

        withAnimation(.spring(response: 0.48, dampingFraction: 0.86).delay(1.32)) {
            thirdVisible = true
        }
        withAnimation(.linear(duration: 0.55).delay(1.38)) {
            thirdProgressValue = 1
        }
    }

    private func questCard(
        title: String,
        value: String,
        progress: CGFloat,
        chestAssetName: String
    ) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.system(size: 29, weight: .bold))
                    .foregroundStyle(.black.opacity(0.72))

                ZStack {
                    Capsule()
                        .fill(Color(.systemGray4))
                        .frame(height: 28)

                    GeometryReader { proxy in
                        Capsule()
                            .fill(Color(red: 0.21, green: 0.73, blue: 0.33))
                            .frame(width: proxy.size.width * progress, height: 28)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Text(value)
                        .font(.system(size: 21, weight: .heavy))
                        .foregroundStyle(.white)
                }
                .frame(height: 28)
            }

            Image(chestAssetName)
                .resizable()
                .scaledToFit()
                .frame(width: 62, height: 62)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 18)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color(.systemGray4), lineWidth: 1.1)
        }
    }
}

private struct ReadingSummaryBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.58, green: 0.67, blue: 1.0),
                    Color(red: 0.92, green: 0.95, blue: 1.0),
                    Color.white
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color.white.opacity(0.42))
                .frame(width: 300, height: 300)
                .blur(radius: 28)
                .offset(x: 110, y: -290)

            Circle()
                .fill(Color.cyan.opacity(0.16))
                .frame(width: 280, height: 280)
                .blur(radius: 36)
                .offset(x: -130, y: -220)
        }
        .ignoresSafeArea()
    }
}

private extension TimeInterval {
    var hhmmString: String {
        let total = max(Int(self), 0)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        return String(format: "%02d:%02d", hours, minutes)
    }
}

struct ReadingSummaryView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ReadingSummaryView(
                summary: ReadingSummary(
                    deckTitle: "原子習慣精讀",
                    completedCards: 6,
                    totalCardsInDeck: 6,
                    focusedSeconds: 356,
                    completionRate: 1.0,
                    nextPlan: ReadingPlan(recommendedCards: 5, estimatedMinutes: 10, intensityLabel: "穩定", guidance: "下一輪可以維持 5 張卡片。"),
                    encouragement: "這次閱讀很穩。"
                ),
                onReturnToLibrary: nil
            )
        }
    }
}
