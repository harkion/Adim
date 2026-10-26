import Foundation

/// Selecting supplied words demonstrates reconstruction, never independent spelling.
struct SentenceAssembly: Codable {
    struct Token: Identifiable, Codable { let id: Int; let text: String }
    struct Result { let correct: Bool; let independent: Bool; let firstAttempt: Bool; let evidence: PracticeFormat }
    let session: String
    let phrase: Phrase
    let tokens: [Token]
    let bank: [Int]
    private(set) var selected: [Int] = []
    private(set) var assisted = false
    private(set) var readingAlternative = false
    private(set) var attempts = 0
    private(set) var lastCorrect: Bool?
    mutating func clearFeedback() { lastCorrect = nil }
    init(phrase: Phrase, session: String = UUID().uuidString) {
        self.phrase = phrase; self.session = session
        tokens = phrase.target.split(whereSeparator: \.isWhitespace).enumerated().map { Token(id: $0.offset, text: String($0.element)) }
        bank = PracticeOrder.next(Array(tokens.indices), avoiding: Array(tokens.indices))
    }
    var answer: String { selected.compactMap { id in tokens.first { $0.id == id }?.text }.joined(separator: " ") }
    var isCorrect: Bool { selected.count == tokens.count && AnswerChecker.accepts(answer, phrase: phrase) }
    mutating func place(_ id: Int, before anchor: Int? = nil) {
        guard tokens.contains(where: { $0.id == id }), anchor != id else { return }
        if let anchor, !selected.contains(anchor) { return }
        selected.removeAll { $0 == id }
        selected.insert(id, at: anchor.flatMap { selected.firstIndex(of: $0) } ?? selected.count)
    }
    mutating func remove(_ id: Int) { selected.removeAll { $0 == id } }
    mutating func move(_ id: Int, offset: Int) {
        guard let start = selected.firstIndex(of: id) else { return }
        let end = start + offset
        guard selected.indices.contains(end) else { return }
        selected.swapAt(start, end)
    }
    mutating func acceptDrop(_ value: String, before anchor: Int?) -> Bool {
        let prefix = session + ":"
        guard value.hasPrefix(prefix), let id = Int(value.dropFirst(prefix.count)), tokens.contains(where: { $0.id == id }) else { return false }
        place(id, before: anchor); return true
    }
    mutating func revealTranscript() { assisted = true }
    mutating func useReadingAlternative() { readingAlternative = true; assisted = true }
    mutating func submit(audioCompleted: Bool) -> Result? {
        guard !selected.isEmpty, audioCompleted || assisted || readingAlternative else { return nil }
        let first = attempts == 0
        attempts += 1
        lastCorrect = isCorrect
        return Result(correct: isCorrect, independent: first && !assisted, firstAttempt: first,
                      evidence: readingAlternative || assisted ? .readingWordBank : .listeningWordBank)
    }
}
