import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var appState: ADHDAppState

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                HStack {
                    Text("帳號資料")
                        .font(.title.weight(.bold))
                        .foregroundStyle(.primary)

                    Spacer()

                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 24, weight: .regular))
                            .foregroundStyle(.primary)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(.thinMaterial))
                    }
                    .buttonStyle(.plain)
                }

                VStack(spacing: 14) {
                    Circle()
                        .fill(Color.gray.opacity(0.14))
                        .frame(width: 96, height: 96)
                        .overlay {
                            Image(systemName: "face.smiling")
                                .font(.system(size: 42))
                                .foregroundStyle(.secondary)
                        }

                    Text(appState.userProfile.displayName)
                        .font(.title.weight(.bold))
                        .foregroundStyle(.primary)
                }
                .frame(maxWidth: .infinity, alignment: .center)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Level. \(max(1, appState.userProfile.streakDays))")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.primary)

                    ProgressView(value: appState.totalCompletionRate)
                        .tint(.green)
                        .scaleEffect(x: 1, y: 1.35, anchor: .center)
                }
                .padding(.top, 12)
                .padding(16)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.blue.opacity(0.55), lineWidth: 1.5)
                }

                HStack(spacing: 12) {
                    statCard(title: "總閱讀文本", value: "\(appState.userProfile.totalCardsRead) 本")
                    statCard(title: "總閱讀時間", value: "\(appState.userProfile.totalFocusMinutes) min")
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("成就徽章")
                        .font(.title3.weight(.semibold))

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                        ForEach(0..<8, id: \.self) { index in
                            ZStack {
                                Circle()
                                    .fill(index < min(appState.userProfile.streakDays, 8) ? Color.orange.opacity(0.18) : Color.gray.opacity(0.16))
                                    .frame(width: 42, height: 42)

                                Text("🏅")
                                    .font(.system(size: 20))
                                    .opacity(index < min(appState.userProfile.streakDays, 8) ? 1 : 0.28)
                            }
                        }
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.blue.opacity(0.55), lineWidth: 1.5)
                }

                Button {
                    appState.logout()
                } label: {
                    Text("登出")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.red.opacity(0.86), Color.red.opacity(0.72)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .background(ProfileBackground())
    }

    private func statCard(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.body)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.weight(.bold))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.blue.opacity(0.55), lineWidth: 1.5)
        }
    }
}

private struct ProfileBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.62, green: 0.70, blue: 1.0),
                    Color(red: 0.93, green: 0.95, blue: 1.0),
                    Color.white
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color.white.opacity(0.32))
                .frame(width: 340, height: 340)
                .blur(radius: 30)
                .offset(x: 120, y: -280)

            Circle()
                .fill(Color.cyan.opacity(0.18))
                .frame(width: 280, height: 280)
                .blur(radius: 40)
                .offset(x: -130, y: -240)

            Circle()
                .fill(Color.indigo.opacity(0.08))
                .frame(width: 420, height: 420)
                .blur(radius: 50)
                .offset(x: -140, y: 320)
        }
        .ignoresSafeArea()
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer {
            NavigationStack {
                ProfileView()
            }
        }
    }
}
