import Foundation
import NaturalLanguage

protocol TextSegmenting {
    nonisolated func segment(_ text: String) -> [String]
}

struct NLTokenizerTextSegmentationService: TextSegmenting {
    private let clauseSeparators = CharacterSet(charactersIn: "，、；：,;")
    private let fallbackWordChunkSize = 18

    nonisolated func segment(_ text: String) -> [String] {
        let normalizedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedText.isEmpty else { return [] }

        // Prefer sentence boundaries first so each card maps to one readable idea.
        let sentenceSegments = tokenize(normalizedText, unit: .sentence)
            .flatMap(splitLongClauseIfNeeded)
            .filter { !$0.isEmpty }

        if !sentenceSegments.isEmpty {
            return sentenceSegments
        }

        let paragraphSegments = normalizedText
            .split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if !paragraphSegments.isEmpty {
            return paragraphSegments
        }

        return chunkWords(in: normalizedText)
    }

    private func tokenize(_ text: String, unit: NLTokenUnit) -> [String] {
        let tokenizer = NLTokenizer(unit: unit)
        tokenizer.string = text

        var segments: [String] = []
        tokenizer.enumerateTokens(in: text.startIndex..<text.endIndex) { range, _ in
            let segment = String(text[range]).trimmingCharacters(in: .whitespacesAndNewlines)
            if !segment.isEmpty {
                segments.append(segment)
            }
            return true
        }

        return segments
    }

    private func splitLongClauseIfNeeded(_ sentence: String) -> [String] {
        guard sentence.count > 36 else { return [sentence] }

        // Long sentences are split again to keep cards short and easier to scan.
        let clauses = sentence
            .components(separatedBy: clauseSeparators)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        return clauses.isEmpty ? [sentence] : clauses
    }

    private func chunkWords(in text: String) -> [String] {
        let words = tokenize(text, unit: .word)
        guard !words.isEmpty else { return [text] }

        // Final fallback for text without reliable punctuation or paragraph breaks.
        var chunks: [String] = []
        var index = 0

        while index < words.count {
            let endIndex = min(index + fallbackWordChunkSize, words.count)
            chunks.append(words[index..<endIndex].joined(separator: " "))
            index = endIndex
        }

        return chunks
    }
}

protocol CardGenerationServicing {
    nonisolated func generateDeck(title: String, from text: String, sourceKind: DeckSourceKind) async -> CardDeck
}

protocol CardImagePromptServicing {
    nonisolated func makePrompt(for card: ReadingCard) -> String
}

protocol VoiceGuideServicing {
    nonisolated func narration(for card: ReadingCard) -> String
}

struct MockCardGenerationService: CardGenerationServicing {
    private let textSegmentationService: TextSegmenting

    init(textSegmentationService: TextSegmenting = NLTokenizerTextSegmentationService()) {
        self.textSegmentationService = textSegmentationService
    }

    nonisolated func generateDeck(title: String, from text: String, sourceKind: DeckSourceKind) async -> CardDeck {
        let sourceSegments = textSegmentationService.segment(text)

        let cards = sourceSegments.prefix(8).enumerated().map { offset, segment in
            let titlePrefix = titleSeed(from: segment)
            return ReadingCard(
                index: offset + 1,
                title: "重點 \(offset + 1) · \(titlePrefix)",
                body: segment,
                highlight: segment.count > 24 ? String(segment.prefix(24)) + "..." : segment,
                imagePrompt: "Editorial illustration for \(titlePrefix)"
            )
        }

        let fallbackCards = [
            ReadingCard(index: 1, title: "輸入內容不足", body: "目前輸入內容較短，系統已建立示範卡片，之後可以再貼更長的文章。", highlight: "先用示範卡片體驗流程。", imagePrompt: "Starter card with a pencil")
        ]

        return CardDeck(
            title: title.isEmpty ? "新卡片集" : title,
            sourceKind: sourceKind,
            sourceDescription: "由 \(sourceKind.rawValue) 自動生成",
            cards: cards.isEmpty ? fallbackCards : cards,
            coverSymbol: "square.stack.3d.up.fill",
            accentHex: "2563EB",
            reviewIntervalDays: 2
        )
    }

    private func titleSeed(from segment: String) -> String {
        let compact = segment.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !compact.isEmpty else { return "重點" }

        let words = compact.split(whereSeparator: \.isWhitespace)
        if let firstWord = words.first, words.count > 1 {
            return String(firstWord.prefix(12))
        }

        return String(compact.prefix(12))
    }
}

struct MockCardImagePromptService: CardImagePromptServicing {
    nonisolated func makePrompt(for card: ReadingCard) -> String {
        "示意圖提示：\(card.imagePrompt)"
    }
}

struct MockVoiceGuideService: VoiceGuideServicing {
    nonisolated func narration(for card: ReadingCard) -> String {
        "語音導讀：\(card.highlight)"
    }
}
