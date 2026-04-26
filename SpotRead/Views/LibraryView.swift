import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @EnvironmentObject private var appState: ADHDAppState
    @State private var showsOverview = false
    @State private var showsImporter = false
    @State private var showsUploadOptions = false
    @State private var showsNamePrompt = false
    @State private var pendingImportURL: URL?
    @State private var pendingImportTitle = ""

    private let gridColumns = [
        GridItem(.flexible(), spacing: 18),
        GridItem(.flexible(), spacing: 18)
    ]

    var body: some View {
        ZStack {
            LibraryBackground()
                .ignoresSafeArea()

            if appState.decks.isEmpty {
                emptyState
            } else {
                populatedState
            }
        }
        .sheet(isPresented: $showsOverview) {
            NavigationStack {
                AppOverviewView()
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("完成") {
                                showsOverview = false
                            }
                        }
                    }
            }
            .presentationDetents([.large])
        }
        .sheet(isPresented: $showsUploadOptions) {
            NavigationStack {
                UploadSourceSheet(
                    importBundledFile: importBundledFile,
                    openFilesImporter: {
                        showsUploadOptions = false
                        showsImporter = true
                    }
                )
                .presentationDetents([.fraction(0.34), .medium])
            }
        }
        .fileImporter(
            isPresented: $showsImporter,
            allowedContentTypes: [.plainText, .utf8PlainText, .pdf],
            allowsMultipleSelection: false
        ) { result in
            guard case let .success(urls) = result, let url = urls.first else { return }
            prepareImport(url: url)
        }
        .alert("卡片命名", isPresented: $showsNamePrompt) {
            TextField("請輸入名稱", text: $pendingImportTitle)
            Button("取消", role: .cancel) {
                pendingImportURL = nil
                pendingImportTitle = ""
            }
            Button("加入卡片") {
                guard let pendingImportURL else { return }
                let title = pendingImportTitle
                self.pendingImportURL = nil
                pendingImportTitle = ""
                Task {
                    await appState.importDeck(from: pendingImportURL, titleOverride: title)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack {
            Spacer()

            Button(action: openImporter) {
                Label("上傳檔案", systemImage: "square.and.arrow.up")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 18)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.cyan, Color.blue, Color.indigo],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .overlay {
                        Capsule()
                            .stroke(.white.opacity(0.35), lineWidth: 1)
                    }
                    .shadow(color: .blue.opacity(0.22), radius: 16, y: 10)
            }
            .buttonStyle(.plain)

            Spacer()
        }
        .padding(.horizontal, 24)
    }

    private var populatedState: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                topBar

                LazyVGrid(columns: gridColumns, spacing: 18) {
                    ForEach(appState.decks) { deck in
                        NavigationLink {
                            CardReaderView(deckID: deck.id)
                        } label: {
                            LibraryDeckCard(deck: deck)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 120)
        }
    }

    private var topBar: some View {
        HStack(alignment: .top, spacing: 12) {
            Button {
                showsOverview = true
            } label: {
                Image(systemName: "info.circle")
                    .font(.system(size: 36, weight: .regular))
                    .foregroundStyle(.black.opacity(0.85))
                    .frame(width: 56, height: 56)
                    .background(Circle().fill(.white.opacity(0.82)))
                    .glassCircle()
            }
            .buttonStyle(.plain)

            Spacer()

            Button(action: openImporter) {
                Label("上傳檔案", systemImage: "plus")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.blue, Color.indigo, Color.cyan],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .overlay {
                        Capsule()
                            .stroke(.white.opacity(0.4), lineWidth: 1)
                    }
                    .shadow(color: .blue.opacity(0.25), radius: 16, y: 10)
            }
            .buttonStyle(.plain)
        }
    }

    private func openImporter() {
        showsUploadOptions = true
    }

    private func importBundledFile() {
        guard let bundledURL = Bundle.main.url(forResource: "pg11", withExtension: "txt") else { return }
        showsUploadOptions = false
        prepareImport(url: bundledURL)
    }

    private func prepareImport(url: URL) {
        pendingImportURL = url
        pendingImportTitle = url.deletingPathExtension().lastPathComponent
        showsNamePrompt = true
    }
}

private struct UploadSourceSheet: View {
    @Environment(\.dismiss) private var dismiss

    let importBundledFile: () -> Void
    let openFilesImporter: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("上傳檔案")
                .font(.title2.weight(.bold))

            Text("你可以直接匯入專案內建的 `pg11.txt`，或改從系統檔案中選擇其他文字檔。")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button {
                importBundledFile()
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "doc.text.fill")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.indigo)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(.white.opacity(0.65)))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("pg11.txt")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.primary)
                        Text("Alice's Adventures in Wonderland")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }
                .padding(18)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(.white.opacity(0.45), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)

            Button {
                openFilesImporter()
            } label: {
                Label("從檔案選擇", systemImage: "folder")
                    .font(.headline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.indigo.opacity(0.12), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(.plain)

            Spacer()
        }
        .padding(20)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("關閉") { dismiss() }
            }
        }
    }
}

private struct LibraryDeckCard: View {
    let deck: CardDeck

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(deckCardGradient)
                    .frame(height: 220)
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(.white.opacity(0.14))
                    }
                    .overlay(alignment: .center) {
                        Image(systemName: deck.coverSymbol)
                            .font(.system(size: 62))
                            .foregroundStyle(.white.opacity(0.92))
                    }

                Text(deck.progress >= 1 ? "完成" : "新")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.orange))
                    .padding(14)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(deck.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        ProgressView(value: deck.progress)
                            .tint(deck.accentColor)
                        Text("\(Int(deck.progress * 100))%")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.primary)
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 34, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .stroke(.white.opacity(0.45), lineWidth: 1)
        }
        .shadow(color: .white.opacity(0.22), radius: 8, y: -2)
        .shadow(color: .blue.opacity(0.12), radius: 20, y: 12)
    }

    private var deckCardGradient: LinearGradient {
        LinearGradient(
            colors: [deck.accentColor.opacity(0.95), deck.accentColor.opacity(0.45), .black.opacity(0.18)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct LibraryBackground: View {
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

            Canvas { context, size in
                let step: CGFloat = 14
                for x in stride(from: 0, through: size.width, by: step) {
                    for y in stride(from: 0, through: size.height, by: step) {
                        let rect = CGRect(x: x, y: y, width: 1.4, height: 1.4)
                        context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.4)))
                    }
                }
            }
            .blendMode(.overlay)
            .opacity(0.16)
        }
    }
}

private extension View {
    func glassCircle() -> some View {
        self
            .overlay {
                Circle()
                    .stroke(.white.opacity(0.45), lineWidth: 1)
            }
            .shadow(color: .white.opacity(0.22), radius: 8, y: -2)
            .shadow(color: .blue.opacity(0.12), radius: 18, y: 10)
    }
}

struct LibraryView_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContainer {
            NavigationStack {
                LibraryView()
            }
        }
    }
}
