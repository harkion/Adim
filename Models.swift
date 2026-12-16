import Foundation

enum LearningLanguage: String, CaseIterable, Codable, Identifiable {
    case dutch = "nl-NL", english = "en-GB"
    var id: String { rawValue }
    var title: String { self == .dutch ? "Hollandaca" : "İngilizce" }
    var flag: String { self == .dutch ? "🇳🇱" : "🇬🇧" }
}
enum CEFR: String, CaseIterable, Codable, Identifiable {
    case a1 = "A1", a2 = "A2", b1 = "B1", b2 = "B2", c1 = "C1", c2 = "C2"
    var id: String { rawValue }
    var title: String {
        switch self {
        case .a1: return "İlk adımlar"
        case .a2: return "Günlük hayat"
        case .b1: return "Kendini anlat"
        case .b2: return "Fikrini paylaş"
        case .c1: return "İncelikleri keşfet"
        case .c2: return "Ustalığa doğru"
        }
    }
    var goal: String {
        switch self {
        case .a1: return "Kendini tanıtabilir, basit sorular sorabilir ve yavaş konuşulan tanıdık ifadeleri anlayabilirsin."
        case .a2: return "Alışveriş ve yol tarifi gibi günlük konularda kısa bilgi alışverişi yapabilirsin."
        case .b1: return "Deneyimlerini anlatabilir, tanıdık konularda bağlantılı metinler kurabilirsin."
        case .b2: return "Karmaşık metinlerin ana fikrini anlayabilir, görüşlerini gerekçeleriyle açıklayabilirsin."
        case .c1: return "Uzun metinlerde örtük anlamı fark edebilir, dili esnek ve akıcı kullanabilirsin."
        case .c2: return "Farklı kaynakları sentezleyebilir, ince anlam farklarını akıcı ve kesin biçimde ifade edebilirsin."
        }
    }
}
enum ExerciseKind: String, CaseIterable, Codable {
    case reading, listening, writing, speaking
    var title: String {
        switch self { case .reading: return "Oku"; case .listening: return "Dinle"; case .writing: return "Yaz"; case .speaking: return "Konuş" }
    }
    var icon: String {
        switch self { case .reading: return "book"; case .listening: return "headphones"; case .writing: return "pencil.line"; case .speaking: return "mic" }
    }
}
/// Keep pre-rename persistence keys while using the current names in content.
enum CharacterNames {
    static func historyKey(_ text: String) -> String {
        text.replacingOccurrences(of: #"\bKatya\b"#, with: "Ece", options: .regularExpression)
            .replacingOccurrences(of: #"\bJohn\b"#, with: "Eren", options: .regularExpression)
    }
    static func display(_ text: String) -> String {
        text.replacingOccurrences(of: #"\bEce\b"#, with: "Katya", options: .regularExpression)
            .replacingOccurrences(of: #"\bEren\b"#, with: "John", options: .regularExpression)
            .replacingOccurrences(of: "Katya’nin", with: "Katya’nın")
            .replacingOccurrences(of: "Katya’yim", with: "Katya’yım")
            .replacingOccurrences(of: "John’i", with: "John’u")
            .replacingOccurrences(of: "John’in", with: "John’un")
    }
}
struct Phrase: Codable, Identifiable {
    var id: String { target }
    let target: String
    let turkish: String
    let tip: String
    let alternatives: [String]
    var visual: MemoryVisual? = nil
}
struct Lesson: Codable, Identifiable {
    let id: String
    let language: LearningLanguage
    let level: CEFR
    let title: String
    let subtitle: String
    let icon: String
    let phrases: [Phrase]
}
enum Curriculum {
    static let lessons: [Lesson] = {
        guard let url = Bundle.main.url(forResource: "curriculum", withExtension: "json"),
              let data = try? Data(contentsOf: url), let result = try? JSONDecoder().decode([Lesson].self, from: data) else { return A1Foundations.lessons + A1Expansion.lessons }
        return A1Foundations.lessons + result + A1Expansion.lessons
    }()
}
struct ProgressRecord: Codable {
    var completed: Set<String> = []
    var practiceDays: Set<String> = []
    var skills: [String: Set<String>] = [:]
}
enum PracticeStrength { case learning, needsPractice, strong }

enum PracticeFormat: String, Codable {
    case listeningWordBank, readingWordBank
}

struct PracticeEvidence: Codable, Identifiable {
    struct Attempt: Codable {
        let session: String
        let correct: Bool
        let independent: Bool
        let date: Date
    }
    let id: String
    let language: LearningLanguage
    var label: String
    var translation: String
    let wordID: String?
    let lessonID: String?
    let skill: ExerciseKind?
    var format: PracticeFormat? = nil
    var attempts: [Attempt] = []
    var strength: PracticeStrength {
        let recent = attempts.suffix(5)
        if recent.count >= 3 && recent.suffix(3).allSatisfy({ $0.correct && $0.independent }) { return .strong }
        if recent.filter({ !$0.correct }).count >= 3 { return .needsPractice }
        return .learning
    }
    var advice: String {
        if format != nil { return "Kelimeleri sıraya koyarak cümleyi yeniden kur. Bu çalışma, kelimeleri yardımsız yazmaktan farklıdır." }
        guard let skill else { return "Önce kelimeyi dinle ve resmine bak. Sonra kartları kapatıp yeniden eşleştir." }
        switch skill {
        case .reading: return "İfadeyi Türkçe anlamıyla karşılaştır. Sonra anlamını kapatıp yeniden oku."
        case .listening: return "Örneği iki kez dinle. İkinci dinleyişte kelimeleri tek tek ayırt etmeyi dene."
        case .writing: return "Örneği oku, kapat ve hafızandan yaz. Sonra kelime sırasını ve yazımını karşılaştır."
        case .speaking: return "Örneği dinle, kısa parçalara böl ve tekrar söyle. Ekrandaki duyulan metni de kontrol et; cihaz farklı duymuş olabilir."
        }
    }
}

struct PracticeHistory: Codable {
    var items: [String: PracticeEvidence] = [:]
    mutating func refreshCharacterNames() {
        for key in Array(items.keys) {
            guard var entry = items[key] else { continue }
            entry.label = CharacterNames.display(entry.label)
            entry.translation = CharacterNames.display(entry.translation)
            items[key] = entry
        }
    }
    mutating func record(_ evidence: PracticeEvidence, correct: Bool, independent: Bool, session: String, date: Date = Date()) {
        var entry = items[evidence.id] ?? evidence
        // Only the first scored attempt per item/skill/session is evidence.
        // Repeated taps and immediate correction must not inflate confidence.
        guard !entry.attempts.contains(where: { $0.session == session }) else { return }
        entry.attempts.append(.init(session: session, correct: correct, independent: independent, date: date))
        entry.attempts = Array(entry.attempts.suffix(20))
        items[evidence.id] = entry
    }
    func entries(language: LearningLanguage, strength: PracticeStrength) -> [PracticeEvidence] {
        items.values.filter { $0.language == language && $0.strength == strength }
            .sorted { left, right in
                let a = left.attempts.last?.date ?? .distantPast
                let b = right.attempts.last?.date ?? .distantPast
                return a == b ? left.id < right.id : a > b
            }
    }
}

/// One optional round; retries never create a new evidence session.
struct LessonChallenge {
    struct Question {
        let phrase: Phrase
        let skill: ExerciseKind
    }
    struct Score: Equatable {
        let correct: Bool
        let independent: Bool
        let firstAttempt: Bool
    }
    let sessionID = UUID().uuidString
    let questions: [Question]
    private(set) var index = 0
    private(set) var attemptCount = 0
    private(set) var usedHelp = false
    private(set) var result: Bool?
    private(set) var independentSuccesses = 0
    var heardPrompt = false
    var question: Question? { finished ? nil : questions[index] }
    var finished: Bool { index >= questions.count }
    init(lesson: Lesson) {
        questions = [.writing, .listening].flatMap { skill in
            lesson.phrases.map { Question(phrase: $0, skill: skill) }
        }
    }
    mutating func revealHelp() {
        guard attemptCount > 0, result != true else { return }
        usedHelp = true
    }
    mutating func submit(_ answer: String) -> Score? {
        guard let question, result != true,
              !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              question.skill != .listening || heardPrompt else { return nil }
        let correct = AnswerChecker.accepts(answer, phrase: question.phrase)
        let score = Score(correct: correct, independent: !usedHelp && attemptCount == 0, firstAttempt: attemptCount == 0)
        attemptCount += 1
        result = correct
        if correct && score.independent { independentSuccesses += 1 }
        return score
    }
    mutating func advance() {
        guard result == true else { return }
        index += 1
        attemptCount = 0
        usedHelp = false
        result = nil
        heardPrompt = false
    }
}

/// Resolve against current content; never route a stale or other-language item.
struct PracticeRecommendation: Identifiable {
    let evidence: PracticeEvidence
    let lesson: Lesson?
    let phraseIndex: Int?
    let word: PictureWord?
    var id: String { evidence.id }
}
extension PracticeHistory {
    func recommendations(language: LearningLanguage, lessons: [Lesson], words: [PictureWord]) -> [PracticeRecommendation] {
        entries(language: language, strength: .needsPractice).compactMap { entry in
            if let id = entry.lessonID,
               let lesson = lessons.first(where: { $0.id == id && $0.language == language }),
               let index = lesson.phrases.firstIndex(where: { CharacterNames.historyKey($0.target) == CharacterNames.historyKey(entry.label) }), entry.skill != nil {
                return PracticeRecommendation(evidence: entry, lesson: lesson, phraseIndex: index, word: nil)
            }
            if let id = entry.wordID, let word = words.first(where: { $0.id == id }) {
                return PracticeRecommendation(evidence: entry, lesson: nil, phraseIndex: nil, word: word)
            }
            return nil
        }.sorted {
            let left = $0.evidence.attempts.suffix(5).filter { !$0.correct }.count
            let right = $1.evidence.attempts.suffix(5).filter { !$0.correct }.count
            if left != right { return left > right }
            let a = $0.evidence.attempts.last?.date ?? .distantPast
            let b = $1.evidence.attempts.last?.date ?? .distantPast
            return a == b ? $0.id < $1.id : a > b
        }
    }
}

enum SpeakingTiming {
    // A pause alone cannot end an unfinished sentence. Only a final recognition result is graded.
    static func shouldFinish(elapsed: Double, quiet: Double, stableMatch: Double?) -> Bool {
        if elapsed >= 25 { return true }
        guard let stableMatch else { return false }
        return stableMatch >= 1.2 && quiet >= 0.9
    }
}

enum AnswerChecker {
    static func normalized(_ text: String) -> String {
        text.folding(options: [.caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .components(separatedBy: CharacterSet.punctuationCharacters.union(.whitespacesAndNewlines))
            .filter { !$0.isEmpty }.joined(separator: " ")
    }
    static func accepts(_ answer: String, phrase: Phrase) -> Bool {
        ([phrase.target] + phrase.alternatives).contains { keyboardFriendly($0) == keyboardFriendly(answer) }
    }
    /// Speech recognition can format spoken quantities as digits and equations.
    /// Keep this separate from spelling checks in writing exercises.
    static func acceptsSpoken(_ answer: String, phrase: Phrase, language: LearningLanguage) -> Bool {
        guard !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        let actual = spokenForm(answer, language: language)
        return ([phrase.target] + phrase.alternatives).contains {
            let expected = spokenForm($0, language: language)
            guard !expected.isEmpty else { return false }
            let heard = spokenNames(actual, expected: expected)
            if heard == expected { return true }
            // Permit one repeated opening pronoun only when the rest matches exactly.
            let parts = heard.split(separator: " ")
            let starters = language == .dutch ? ["ik", "wij", "jij"] : ["i", "we", "you"]
            return parts.count >= 4 && parts[0] == parts[1] && parts[1] != parts[2]
                && starters.contains(String(parts[0])) && parts.dropFirst().joined(separator: " ") == expected
        }
    }

    /// Ordered matching keeps repeated words from lighting up more than once.
    /// Recompute from each partial transcript because recognizers revise earlier words.
    static func spokenWordHighlights(_ transcript: String, target: String, language: LearningLanguage) -> Set<Int> {
        let display = target.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        // Keep display-word ownership as whole-phrase normalization merges tokens
        // ("twenty one" → "21", "divided by" → "opdivide").
        var expected: [String] = []
        var owners: [Set<Int>] = []
        for index in display.indices {
            let next = spokenForm(display[...index].joined(separator: " "), language: language)
                .split(separator: " ").map(String.init)
            var common = 0
            while common < min(expected.count, next.count), expected[common] == next[common] { common += 1 }
            let changedOwners = owners.dropFirst(common).reduce(into: Set([index])) { $0.formUnion($1) }
            owners = Array(owners.prefix(common)) + next.dropFirst(common).map { _ in changedOwners }
            expected = next
        }
        let context = spokenForm(target, language: language)
        let actual = spokenNames(spokenForm(transcript, language: language), expected: context)
            .split(separator: " ").map(String.init)
        guard !expected.isEmpty, !actual.isEmpty else { return [] }
        var lengths = Array(repeating: Array(repeating: 0, count: actual.count + 1), count: expected.count + 1)
        for i in expected.indices.reversed() {
            for j in actual.indices.reversed() {
                lengths[i][j] = !expected[i].isEmpty && expected[i] == actual[j]
                    ? 1 + lengths[i + 1][j + 1] : max(lengths[i + 1][j], lengths[i][j + 1])
            }
        }
        var result = Set<Int>()
        var i = 0, j = 0
        while i < expected.count && j < actual.count {
            if !expected[i].isEmpty && expected[i] == actual[j] { result.insert(i); i += 1; j += 1 }
            else if lengths[i + 1][j] > lengths[i][j + 1] { i += 1 }
            else { j += 1 }
        }
        // A display word containing several tokens lights only when all were heard.
        return Set(display.indices.filter { word in
            let tokens = owners.indices.filter { owners[$0].contains(word) }
            return !tokens.isEmpty && tokens.allSatisfy { result.contains($0) }
        })
    }

    enum SpokenAssessment: Equatable { case accepted, uncertainName, mismatch }
    static func assessSpoken(_ candidates: [String], phrase: Phrase, language: LearningLanguage) -> SpokenAssessment {
        let candidates = Array(candidates.prefix(5)).filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        if candidates.contains(where: { acceptsSpoken($0, phrase: phrase, language: language) }) { return .accepted }
        for expected in [phrase.target] + phrase.alternatives {
            let names = Set(recognitionNames(for: expected).map { spokenForm($0, language: language) })
            guard !names.isEmpty else { continue }
            let words = spokenForm(expected, language: language).split(separator: " ").map(String.init)
            let nonNames = words.filter { !names.contains($0) }
            guard !nonNames.isEmpty else { continue }
            for candidate in candidates {
                let actual = spokenForm(candidate, language: language).split(separator: " ").map(String.init)
                // Same sentence with only name slots changed, or names omitted entirely.
                if actual == nonNames || (actual.count == words.count && zip(words, actual).allSatisfy { names.contains($0.0) || $0.0 == $0.1 }) {
                    return .uncertainName
                }
            }
        }
        return .mismatch
    }

    static func spokenFeedback(_ transcript: String, phrase: Phrase, language: LearningLanguage) -> String {
        let actual = spokenForm(transcript, language: language).split(separator: " ").map(String.init)
        guard !actual.isEmpty else { return "Konuşma duyulmadı. Mikrofona yakınlaşıp tekrar dene." }
        let expected = spokenForm(phrase.target, language: language).split(separator: " ").map(String.init)
        var position = 0
        var missing: [String] = []
        for word in expected {
            if position < actual.count && actual[position] == word { position += 1 }
            else { missing.append(word) }
        }
        if position == actual.count && !missing.isEmpty {
            return "Duyulan metinde eksik görünüyor: " + missing.joined(separator: ", ") + ". Telefon atlamış olabilir; örneği dinleyip tekrar dene."
        }
        return "Duyulan metin örnekten farklı. Örnek: " + phrase.target + " Telefon farklı duymuş olabilir; kelimeleri ve fiilin biçimini kontrol edip tekrar dene."
    }

    // Only normalize known recognizer spellings when that exact character is expected.
    // Never remove names or permit an arbitrary replacement/missing word.
    private static func spokenNames(_ actual: String, expected: String) -> String {
        let variants = ["filiz": ["phyllis", "phylliz", "filis"],
                        "john": ["jon"], "katya": ["katja"]]
        let expectedWords = Set(expected.split(separator: " ").map(String.init))
        return actual.split(separator: " ").map { token in
            let word = String(token)
            for (name, spellings) in variants where expectedWords.contains(name) {
                if spellings.contains(word) { return name }
            }
            return word
        }.joined(separator: " ")
    }
    static func recognitionNames(for text: String) -> [String] {
        let words = Set(keyboardFriendly(text).split(separator: " ").map(String.init))
        return ["Filiz", "John", "Katya", "Misket"].filter { words.contains(keyboardFriendly($0)) }
    }

    private static let spokenNumbers: [LearningLanguage: [(String, String)]] =
        Dictionary(uniqueKeysWithValues: LearningLanguage.allCases.map { language in
            var entries = (1...100).map { number in
                (A1Vocabulary.number(number, language: language == .dutch ? "nl" : "en")
                    .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
                    .replacingOccurrences(of: "-", with: " "), String(number))
            }
            if language == .english { entries.append(("a hundred", "100")) }
            return (language, entries.sorted { $0.0.count > $1.0.count })
        })

    private static let contractions = [
        "i'm": "i am", "we're": "we are", "you're": "you are", "they're": "they are",
        "don't": "do not", "doesn't": "does not", "didn't": "did not",
        "isn't": "is not", "aren't": "are not", "won't": "will not", "can't": "cannot",
        "wasn't": "was not", "weren't": "were not", "haven't": "have not", "hasn't": "has not"
    ]
    private static func spokenForm(_ text: String, language: LearningLanguage) -> String {
        var value = text.replacingOccurrences(of: "≠", with: " opnotequal ").folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
        if language == .english && (value.contains("'") || value.contains("’")) {
            value = value.replacingOccurrences(of: "’", with: "'")
            for (short, full) in contractions where value.contains(short) {
                value = value.replacingOccurrences(of: #"\b"# + short + #"\b"#, with: full, options: .regularExpression)
            }
        }
        // A recognizer can put the currency before the amount. Only discard zero cents.
        if value.contains("€") {
            value = value.replacingOccurrences(of: #"-(?=\s*€)"#, with: " − ", options: .regularExpression)
            value = value.replacingOccurrences(
                of: #"€\s*([0-9]+)(?:[.,]00)?(?!\d|[.,]\d)"#,
                with: " $1 € ", options: .regularExpression
            )
        }
        // Preserve subtraction before normal punctuation normalization removes it.
        value = value.replacingOccurrences(of: #"(?<=\d)\s*-\s*(?=\d)"#, with: " − ", options: .regularExpression)
        value = value.replacingOccurrences(of: "-", with: " ")
        for (word, number) in spokenNumbers[language] ?? [] {
            let pattern = #"(?<![\p{L}\p{N}])"# + NSRegularExpression.escapedPattern(for: word) + #"(?![\p{L}\p{N}])"#
            value = value.replacingOccurrences(of: pattern, with: number, options: .regularExpression)
        }
        let operators: [(String, String)] = language == .dutch
            ? [("is niet gelijk aan", "≠"), ("niet gelijk aan", "≠"), ("is gelijk aan", "="), ("gelijk aan", "="), ("gedeeld door", "÷"), ("groter dan", ">"), ("kleiner dan", "<"), ("plus", "+"), ("minus", "−"), ("min", "−"), ("keer", "×"), ("procent", "%")]
            : [("is not equal to", "≠"), ("not equal to", "≠"), ("is equal to", "="), ("equal to", "="), ("divided by", "÷"), ("multiplied by", "×"), ("greater than", ">"), ("less than", "<"), ("equals", "="), ("plus", "+"), ("minus", "−"), ("times", "×"), ("per cent", "%"), ("percent", "%")]
        for (word, symbol) in operators {
            value = value.replacingOccurrences(of: #"\b"# + word + #"\b"#, with: " " + symbol + " ", options: .regularExpression)
        }
        value = value.replacingOccurrences(of: #"(?<=\d)\s*[x*]\s*(?=\d)"#, with: " × ", options: .regularExpression)
        value = value.replacingOccurrences(of: "/", with: " ÷ ")
        // 'is' is equivalent to '=' only inside a numerical comparison/equation.
        value = value.replacingOccurrences(of: #"(?<=\d)\s+is\s+(?=[\d><])"#, with: " = ", options: .regularExpression)
        value = value.replacingOccurrences(of: "= >", with: ">").replacingOccurrences(of: "= <", with: "<")
        value = value.replacingOccurrences(of: "€", with: language == .dutch ? " euro " : " euros ")
        // Tokenize operators first so punctuation removal cannot erase their meaning.
        for (symbol, token) in [("+", "opplus"), ("−", "opminus"), ("×", "optimes"), ("÷", "opdivide"), ("≠", "opnotequal"), ("=", "opequal"), (">", "opgreater"), ("<", "opless"), ("%", "oppercent")] {
            value = value.replacingOccurrences(of: symbol, with: " " + token + " ")
        }
        return keyboardFriendly(value)
    }

    private static func keyboardFriendly(_ text: String) -> String {
        // Accept ASCII spellings of these Turkish proper names, preserving Dutch accents.
        normalized(text).split(separator: " ").map { word in
            let aliases = ["ayşe": "ayse", "i̇stanbul": "istanbul", "ıstanbul": "istanbul"]
            return aliases[String(word)] ?? String(word)
        }.joined(separator: " ")
    }
}

extension Phrase {
    var visualSymbol: String { visual?.symbol ?? "text.bubble.fill" }
    var memoryCue: String { visual?.cue ?? "Bu ifadeyi kendi hayatındaki bir durumla eşleştir." }
}
struct MemoryVisual: Codable {
    let symbol: String
    let cue: String
    var illustration: String? = nil
    var face: String? = nil
}
struct SpokenPart: Equatable {
    let text: String
    let locale: String
}
enum SpeechText {
    // Explicit name boundaries avoid changing unrelated words or the written lesson.
    static func parts(_ text: String, locale: String) -> [SpokenPart] {
        let pattern = "\\b(Mehmet|Fatma|Ahmet|İstanbul)\\b"
        guard locale != "tr-TR", let regex = try? NSRegularExpression(pattern: pattern) else { return [SpokenPart(text: text, locale: locale)] }
        let source = text as NSString
        var end = 0
        var parts: [SpokenPart] = []
        for match in regex.matches(in: text, range: NSRange(location: 0, length: source.length)) {
            if match.range.location > end { parts.append(SpokenPart(text: source.substring(with: NSRange(location: end, length: match.range.location - end)), locale: locale)) }
            parts.append(SpokenPart(text: source.substring(with: match.range), locale: "tr-TR"))
            end = NSMaxRange(match.range)
        }
        if end < source.length { parts.append(SpokenPart(text: source.substring(from: end), locale: locale)) }
        return parts
    }
}
enum PracticeOrder {
    static func next<T: Equatable>(_ values: [T], avoiding previous: [T]) -> [T] {
        guard values.count > 1 else { return values }
        var result = values.shuffled()
        if result == previous { result.append(result.removeFirst()) }
        return result
    }
}
extension Lesson {
    func reordered() -> Lesson {
        let order = PracticeOrder.next(phrases.map(\.target), avoiding: phrases.map(\.target))
        return Lesson(id: id, language: language, level: level, title: title, subtitle: subtitle, icon: icon, phrases: order.compactMap { name in phrases.first { $0.target == name } })
    }
}

extension SpeechText {
    // Known lesson examples use the learning-language voice inside Turkish explanations.
    // Unknown AI examples cannot be language-tagged reliably, so narration is offered
    // for the curated lesson explanation rather than arbitrary generated replies.
    static func guidance(_ text: String, phrase: Phrase, locale: String) -> [SpokenPart] {
        let pattern = NSRegularExpression.escapedPattern(for: phrase.target) + "|“[^”]+”"
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [SpokenPart(text: text, locale: "tr-TR")] }
        let source = text as NSString
        var result: [SpokenPart] = []
        var end = 0
        for match in regex.matches(in: text, range: NSRange(location: 0, length: source.length)) {
            let example = source.substring(with: match.range)
            let normalized = AnswerChecker.normalized(example)
            guard !normalized.isEmpty, AnswerChecker.normalized(phrase.target).contains(normalized) else { continue }
            if match.range.location > end { result.append(SpokenPart(text: source.substring(with: NSRange(location: end, length: match.range.location - end)), locale: "tr-TR")) }
            result += parts(example, locale: locale)
            end = NSMaxRange(match.range)
        }
        if end < source.length { result.append(SpokenPart(text: source.substring(from: end), locale: "tr-TR")) }
        return result
    }
}

struct PictureWord: Identifiable, Equatable {
    let id: String
    let level: CEFR
    let turkish: String
    let dutch: String
    let english: String
    let cue: String
    var artwork: String? = nil
    var topicID: String = ""
    var face: String? = nil
    var imageName: String { artwork ?? "card-" + id }
    func guidance(_ language: LearningLanguage) -> String {
        A1Foundations.tip(for: id.replacingOccurrences(of: "foundation-", with: ""), language: language, fallback: cue)
    }
    func word(_ language: LearningLanguage) -> String { language == .dutch ? dutch : english }
}
enum PictureWords {
    static let all: [PictureWord] = original + A1Vocabulary.cards + A1Foundations.cards + FamilyVocabulary.cards
    private static let original: [PictureWord] = [
        PictureWord(id: "apple", level: .a1, turkish: "elma", dutch: "de appel", english: "the apple", cue: "Elmayı elinde tuttuğunu düşün."),
        PictureWord(id: "bread", level: .a1, turkish: "ekmek", dutch: "het brood", english: "the bread", cue: "Fırından yeni çıkmış bir ekmek."),
        PictureWord(id: "water", level: .a1, turkish: "su", dutch: "het water", english: "the water", cue: "Bir bardak su iste."),
        PictureWord(id: "coffee", level: .a1, turkish: "kahve", dutch: "de koffie", english: "the coffee", cue: "Kafede bir kahve söyle."),
        PictureWord(id: "house", level: .a1, turkish: "ev", dutch: "het huis", english: "the house", cue: "Evin kapısını açtığını düşün."),
        PictureWord(id: "book", level: .a1, turkish: "kitap", dutch: "het boek", english: "the book", cue: "Kitabı aç ve okumaya başla."),
        PictureWord(id: "flower", level: .a1, turkish: "çiçek", dutch: "de bloem", english: "the flower", cue: "Vazodaki çiçeğe bak."),
        PictureWord(id: "chair", level: .a1, turkish: "sandalye", dutch: "de stoel", english: "the chair", cue: "Sandalyeye otur."),
        PictureWord(id: "cat", level: .a1, turkish: "kedi", dutch: "de kat", english: "the cat", cue: "Kedi sessizce dinleniyor."),
        PictureWord(id: "bicycle", level: .a1, turkish: "bisiklet", dutch: "de fiets", english: "the bicycle", cue: "Bisikletle kısa bir yolculuk yap."),
        PictureWord(id: "banana", level: .a1, turkish: "muz", dutch: "de banaan", english: "the banana", cue: "Soyup yediğin sarı muzu düşün."),
        PictureWord(id: "milk", level: .a1, turkish: "süt", dutch: "de melk", english: "the milk", cue: "Kahvaltıda bir bardak süt iç."),
        PictureWord(id: "egg", level: .a1, turkish: "yumurta", dutch: "het ei", english: "the egg", cue: "Tavuk yumurtasını düşün."),
        PictureWord(id: "cheese", level: .a1, turkish: "peynir", dutch: "de kaas", english: "the cheese", cue: "Ekmeğin üstündeki peyniri düşün."),
        PictureWord(id: "tomato", level: .a1, turkish: "domates", dutch: "de tomaat", english: "the tomato", cue: "Kırmızı domatesi dilimle."),
        PictureWord(id: "carrot", level: .a1, turkish: "havuç", dutch: "de wortel", english: "the carrot", cue: "Turuncu havucu düşün."),
        PictureWord(id: "dog", level: .a1, turkish: "köpek", dutch: "de hond", english: "the dog", cue: "Sadık bir köpeğin kuyruğunu salladığını düşün."),
        PictureWord(id: "table", level: .a1, turkish: "masa", dutch: "de tafel", english: "the table", cue: "Yemeği masanın üzerine koy."),
        PictureWord(id: "door", level: .a1, turkish: "kapı", dutch: "de deur", english: "the door", cue: "Kapıyı açıp içeri gir."),
        PictureWord(id: "key", level: .a1, turkish: "anahtar", dutch: "de sleutel", english: "the key", cue: "Anahtarı kapının kilidine tak."),
        PictureWord(id: "bed", level: .a1, turkish: "yatak", dutch: "het bed", english: "the bed", cue: "Gece yatağında dinlen."),
        PictureWord(id: "bag", level: .a1, turkish: "çanta", dutch: "de tas", english: "the bag", cue: "Çantanı omzuna as."),
        PictureWord(id: "shoe", level: .a1, turkish: "ayakkabı", dutch: "de schoen", english: "the shoe", cue: "Ayakkabını giy."),
        PictureWord(id: "bus", level: .a1, turkish: "otobüs", dutch: "de bus", english: "the bus", cue: "Otobüs durağında bekle."),
        PictureWord(id: "clock", level: .a1, turkish: "saat", dutch: "de klok", english: "the clock", cue: "Duvar saatine bak."),
        PictureWord(id: "ticket", level: .a1, turkish: "bilet", dutch: "het kaartje", english: "the ticket", cue: "Trene binmeden biletini hazırla."),
        PictureWord(id: "station", level: .a1, turkish: "istasyon", dutch: "het station", english: "the station", cue: "İstasyonda tren bekliyorsun."),
        PictureWord(id: "umbrella", level: .a2, turkish: "şemsiye", dutch: "de paraplu", english: "the umbrella", cue: "Yağmurda şemsiyeni aç."),
        PictureWord(id: "medicine", level: .a1, turkish: "ilaç", dutch: "het medicijn", english: "the medicine", cue: "İlaçların paketlerini tanı."),
        PictureWord(id: "market", level: .a2, turkish: "pazar", dutch: "de markt", english: "the market", cue: "Pazardan meyve alıyorsun."),
        PictureWord(id: "appointment", level: .a1, turkish: "randevu", dutch: "de afspraak", english: "the appointment", cue: "Randevunun gününü hatırla."),
        PictureWord(id: "suitcase", level: .a2, turkish: "bavul", dutch: "de koffer", english: "the suitcase", cue: "Yolculuk için bavulunu hazırla."),
        PictureWord(id: "cook", level: .a2, turkish: "yemek pişirmek", dutch: "koken", english: "to cook", cue: "Akşam yemeğini pişiriyorsun."),
        PictureWord(id: "walk", level: .a2, turkish: "yürümek", dutch: "wandelen", english: "to walk", cue: "Parkta kısa bir yürüyüş yap."),
        PictureWord(id: "neighbor", level: .a2, turkish: "komşu", dutch: "de buur", english: "the neighbor", cue: "Yan evdeki komşuna selam ver."),
        PictureWord(id: "journey", level: .b1, turkish: "yolculuk", dutch: "de reis", english: "the journey", cue: "Yolculuk deneyimini anlat."),
        PictureWord(id: "memory", level: .b1, turkish: "anı", dutch: "de herinnering", english: "the memory", cue: "Bir fotoğraf albümünün saklayabileceği anıları düşün."),
        PictureWord(id: "goal", level: .b1, turkish: "hedef", dutch: "het doel", english: "the goal", cue: "Okçuluk hedefi gibi, ulaşmak istediğin bir hedef belirle."),
        PictureWord(id: "choice", level: .b1, turkish: "seçim", dutch: "de keuze", english: "the choice", cue: "İki seçenekten birini seç."),
        PictureWord(id: "help", level: .b1, turkish: "yardım", dutch: "de hulp", english: "the help", cue: "Birine yardım ettiğin günü anlat."),
        PictureWord(id: "repair", level: .b1, turkish: "onarmak", dutch: "repareren", english: "to repair", cue: "Bozulan bisikleti onarıyorsun."),
        PictureWord(id: "invite", level: .b1, turkish: "davet etmek", dutch: "uitnodigen", english: "to invite", cue: "Bir arkadaşını yemeğe davet et."),
        PictureWord(id: "compare", level: .b1, turkish: "karşılaştırmak", dutch: "vergelijken", english: "to compare", cue: "İki elmanın rengini ve büyüklüğünü karşılaştır."),
        PictureWord(id: "worry", level: .b1, turkish: "endişe", dutch: "de zorg", english: "the worry", cue: "Kara bulutları endişenin görsel çağrışımı olarak düşün."),
        PictureWord(id: "celebrate", level: .b1, turkish: "kutlamak", dutch: "vieren", english: "to celebrate", cue: "Bir başarıyı birlikte kutla."),
        PictureWord(id: "compromise", level: .b2, turkish: "uzlaşma", dutch: "het compromis", english: "the compromise", cue: "İki tarafın da kabul ettiği orta yolu düşün."),
        PictureWord(id: "evidence", level: .b2, turkish: "kanıt", dutch: "het bewijs", english: "the evidence", cue: "Bir iddiayı destekleyen somut izi düşün."),
        PictureWord(id: "consequence", level: .b2, turkish: "sonuç", dutch: "het gevolg", english: "the consequence", cue: "Bir olay başka bir sonuca yol açar."),
        PictureWord(id: "advantage", level: .b2, turkish: "avantaj", dutch: "het voordeel", english: "the advantage", cue: "Bir seçeneği yararlı yapan özelliği anlat."),
        PictureWord(id: "responsibility", level: .b2, turkish: "sorumluluk", dutch: "de verantwoordelijkheid", english: "the responsibility", cue: "Su taşıyan kişinin üstlendiği görevi düşün."),
        PictureWord(id: "sustainability", level: .b2, turkish: "sürdürülebilirlik", dutch: "de duurzaamheid", english: "sustainability", cue: "Kaynakları gelecek için korumayı düşün."),
        PictureWord(id: "cooperation", level: .b2, turkish: "iş birliği", dutch: "de samenwerking", english: "cooperation", cue: "Kürekçiler gibi ortak bir hedef için birlikte çalış."),
        PictureWord(id: "perspective", level: .b2, turkish: "bakış açısı", dutch: "het perspectief", english: "the perspective", cue: "Rayların uzaktaki görünüşünü düşün: bakış açısı gördüğünü değiştirir."),
        PictureWord(id: "negotiate", level: .b2, turkish: "müzakere etmek", dutch: "onderhandelen", english: "to negotiate", cue: "Koşulları konuşarak anlaşmaya çalış."),
        PictureWord(id: "obstacle", level: .b2, turkish: "engel", dutch: "het obstakel", english: "the obstacle", cue: "Hedefe giden yoldaki engeli anlat."),
        PictureWord(id: "nuance", level: .c1, turkish: "ince fark", dutch: "de nuance", english: "the nuance", cue: "Benzer anlamlar arasındaki küçük farkı düşün."),
        PictureWord(id: "assumption", level: .c1, turkish: "varsayım", dutch: "de aanname", english: "the assumption", cue: "Henüz doğrulamadan doğru kabul edilen düşünce."),
        PictureWord(id: "contradiction", level: .c1, turkish: "çelişki", dutch: "de tegenstrijdigheid", english: "the contradiction", cue: "Aynı anda hem dur hem geç denmesi gibi, bağdaşmayan iki ifadeyi düşün."),
        PictureWord(id: "interpretation", level: .c1, turkish: "yorum", dutch: "de interpretatie", english: "the interpretation", cue: "Bu mürekkep lekesinde ne görüyorsun? Ona yüklediğin anlam bir yorumdur."),
        PictureWord(id: "coherence", level: .c1, turkish: "tutarlılık", dutch: "de samenhang", english: "coherence", cue: "Düşünceler birbirine anlamlı biçimde bağlanır."),
        PictureWord(id: "incentive", level: .c1, turkish: "teşvik", dutch: "de stimulans", english: "the incentive", cue: "Bir davranışı destekleyen etkeni düşün."),
        PictureWord(id: "uncertainty", level: .c1, turkish: "belirsizlik", dutch: "de onzekerheid", english: "uncertainty", cue: "Yolun sonunu göremediğinde neler olacağı belirsizdir."),
        PictureWord(id: "credibility", level: .c1, turkish: "güvenilirlik", dutch: "de geloofwaardigheid", english: "credibility", cue: "Sağlam köprüyü güvenilirliğin görsel çağrışımı olarak düşün."),
        PictureWord(id: "adaptability", level: .c1, turkish: "uyum sağlama becerisi", dutch: "het aanpassingsvermogen", english: "adaptability", cue: "Değişen koşullara uygun davranmayı düşün."),
        PictureWord(id: "weigh", level: .c1, turkish: "artısını eksisini tartmak", dutch: "afwegen", english: "to weigh up", cue: "Karar vermeden önce iki tarafı değerlendir."),
        PictureWord(id: "ambiguity", level: .c2, turkish: "çok anlamlılık", dutch: "de dubbelzinnigheid", english: "ambiguity", cue: "Bir ifadenin birden fazla yoruma açık olması."),
        PictureWord(id: "paradox", level: .c2, turkish: "paradoks", dutch: "de paradox", english: "the paradox", cue: "İlk bakışta çelişkili görünen düşünceyi incele."),
        PictureWord(id: "inference", level: .c2, turkish: "çıkarım", dutch: "de gevolgtrekking", english: "the inference", cue: "İpuçlarından açıkça söylenmeyen sonuca ulaş."),
        PictureWord(id: "reconciliation", level: .c2, turkish: "uzlaştırma", dutch: "de verzoening", english: "reconciliation", cue: "İki kıyıyı bağlayan köprü gibi, karşıt tarafları yakınlaştır."),
        PictureWord(id: "impartiality", level: .c2, turkish: "tarafsızlık", dutch: "de onpartijdigheid", english: "impartiality", cue: "Taraf tutmadan değerlendirmeyi düşün."),
        PictureWord(id: "resilience", level: .c2, turkish: "dayanıklılık", dutch: "de veerkracht", english: "resilience", cue: "Zorluktan sonra yeniden toparlanmayı düşün."),
        PictureWord(id: "interdependence", level: .c2, turkish: "karşılıklı bağımlılık", dutch: "de onderlinge afhankelijkheid", english: "interdependence", cue: "Dişli çarklar gibi birbirine bağlı çalışan unsurları düşün."),
        PictureWord(id: "understatement", level: .c2, turkish: "hafifleterek ifade etme", dutch: "het understatement", english: "understatement", cue: "Bu büyük dağa “küçük bir tepe” demek, hafifleterek ifade etmeye örnektir."),
        PictureWord(id: "eloquence", level: .c2, turkish: "etkili anlatım", dutch: "de welsprekendheid", english: "eloquence", cue: "Düşünceyi akıcı ve etkileyici biçimde anlat."),
        PictureWord(id: "qualify", level: .c2, turkish: "sınırlarını belirterek ifade etmek", dutch: "nuanceren", english: "to qualify a statement", cue: "Resimdeki farklı tonlar gibi, bir yargıya koşul veya ince ayrım ekle."),
    ]
    static func deck(_ level: CEFR) -> [PictureWord] { all.filter { $0.level == level } }
}
struct PictureMatch: Codable {
    struct Tile: Identifiable, Equatable, Codable {
        let concept: String
        let picture: Bool
        var id: String { concept + (picture ? ":picture" : ":word") }
    }
    private(set) var tiles: [Tile] = []
    private(set) var selected: [String] = []
    private(set) var matched: Set<String> = []
    var mismatch: Bool { selected.count == 2 }
    var complete: Bool { !tiles.isEmpty && matched.count * 2 == tiles.count }
    init(words: [PictureWord]) {
        tiles = words.flatMap { [Tile(concept: $0.id, picture: true), Tile(concept: $0.id, picture: false)] }.shuffled()
    }
    mutating func choose(_ id: String) -> String? {
        guard !mismatch, !selected.contains(id), let tile = tiles.first(where: { $0.id == id }), !matched.contains(tile.concept) else { return nil }
        selected.append(id)
        guard selected.count == 2, let first = tiles.first(where: { $0.id == selected[0] }) else { return nil }
        if first.concept == tile.concept {
            matched.insert(tile.concept)
            selected = []
            return tile.concept
        }
        return nil
    }
    mutating func retry() { selected = [] }
}

// Curated topic decks only: do not substitute random level-wide vocabulary.
enum LessonCards {
    private static func vocabulary(_ ids: [String]) -> [PictureWord] {
        ids.compactMap { id in PictureWords.all.first { $0.id == id } }
    }

    static func words(for lesson: Lesson) -> [PictureWord] {
        guard lesson.level == .a1 else { return [] }
        if let ids = A1Foundations.cardIDs(for: lesson) { return vocabulary(ids) }
        if lesson.id == lesson.language.rawValue + "-2" { return vocabulary(["station", "ticket", "train"]) }
        if lesson.id.hasSuffix("-a1-family") {
            return FamilyVocabulary.cards
        }
        if lesson.id.hasSuffix("-a1-home") {
            return vocabulary(["house", "foundation-kitchen", "foundation-bathroom"])
        }
        if lesson.id.hasSuffix("-a1-weather") {
            return vocabulary(["foundation-weather", "foundation-nice", "foundation-cold", "foundation-rain", "foundation-outside"])
        }
        let ids: [String]
        if lesson.id.hasSuffix("-a1-shopping") { ids = ["apple", "foundation-want", "foundation-buy", "foundation-cost", "foundation-expensive", "foundation-how-much"] }
        else if lesson.id.hasSuffix("-a1-routine") { ids = ["foundation-get-up", "foundation-drink", "coffee", "foundation-go", "foundation-home", "clock"] }
        else if lesson.id.hasSuffix("-a1-time") { return vocabulary(["clock", "foundation-time", "foundation-today", "weekday-1", "foundation-work", "foundation-at"]) }
        else if lesson.id.hasSuffix("-a1-directions") { ids = ["foundation-where", "foundation-supermarket", "foundation-go-straight", "foundation-turn-left"] }
        else if lesson.id.hasSuffix("-unit-introductions") { ids = ["foundation-i", "foundation-you", "foundation-come", "foundation-from", "foundation-live", "foundation-here"] }
        else if lesson.id == lesson.language.rawValue + "-1" || lesson.id.hasSuffix("-unit-cafe-order") { ids = ["foundation-bill", "sugar", "foundation-without", "tea", "foundation-please"] }
        else if let grouped = groupedIDs(for: lesson) { return vocabulary(grouped) }
        else { return [] }
        return vocabulary(ids)
    }

    /// Full card groups shown when a segmented vocabulary lesson opens Kartlar.
    /// Lesson matching teaches the entire group in small consecutive rounds.
    static func deckIDs(for lesson: Lesson) -> [String]? {
        let ids = words(for: lesson).map(\.id)
        return ids.isEmpty ? nil : ids
    }

    private static func groupedIDs(for lesson: Lesson) -> [String]? {
        let id = lesson.id
        if let ids = A1Foundations.cardIDs(for: lesson) { return ids }
        if id.contains("-a1-numbers-") {
            let groups: [ClosedRange<Int>] = [1...20, 21...40, 41...60, 61...80, 81...100]
            guard let marker = id.range(of: "-a1-numbers-"),
                  let group = Int(id[marker.upperBound...]), (1...groups.count).contains(group) else { return nil }
            return groups[group - 1].map { "number-\($0)" }
        }
        if id.hasSuffix("-a1-maths-1") { return ["math-plus", "math-minus", "math-times"] }
        if id.hasSuffix("-a1-maths-2") { return ["math-divide", "math-equals", "math-greater", "math-less", "math-not-equal", "math-percent"] }
        if id.hasSuffix("-a1-calendar-1") { return (1...6).map { "month-\($0)" } }
        if id.hasSuffix("-a1-calendar-2") { return (7...12).map { "month-\($0)" } }
        if id.hasSuffix("-a1-calendar-3") { return (1...7).map { "weekday-\($0)" } + ["spring", "summer", "autumn", "winter"] }
        if id.hasSuffix("-a1-household-1") { return ["house", "chair", "table", "sofa", "lamp", "mirror", "door", "key", "window", "carpet", "curtain"] }
        if id.hasSuffix("-a1-household-2") { return ["plate", "bowl", "cup", "glass", "spoon", "fork", "knife", "pan", "pot", "napkin"] }
        if id.hasSuffix("-a1-household-3") { return ["bed", "pillow", "blanket", "washing-machine", "bucket", "soap", "towel", "vacuum", "broom", "toothbrush", "toothpaste", "bin"] }
        if id.hasSuffix("-a1-household-4") { return ["fridge", "oven", "kettle", "wardrobe", "shelf", "book"] }
        if id.hasSuffix("-a1-produce-1") { return ["apple", "banana", "strawberry", "orange", "lemon", "pear", "peach", "apricot", "plum", "cherry", "pineapple", "watermelon", "melon", "kiwi", "mango", "avocado", "pomegranate", "mandarin", "fig", "coconut", "raspberry", "blueberry"] }
        if id.hasSuffix("-a1-produce-2") { return ["tomato", "carrot", "potato", "onion", "cucumber", "pepper", "eggplant", "courgette", "broccoli", "cauliflower", "cabbage", "lettuce", "pumpkin"] }
        if id.hasSuffix("-a1-everyday-1") { return ["shirt", "trousers", "dress", "coat", "hat", "sock", "scarf", "shoe", "wallet", "bag"] }
        if id.hasSuffix("-a1-everyday-2") { return ["bread", "tea", "rice", "pasta", "soup", "butter", "honey", "salt", "sugar", "milk", "egg", "water", "coffee", "cheese", "bread-roll"] }
        if id.hasSuffix("-a1-everyday-3") { return ["car", "bicycle", "train", "boat", "plane", "bus", "road", "bridge"] }
        if id.hasSuffix("-a1-everyday-4") { return ["phone", "computer", "pen", "pencil", "notebook", "eraser", "scissors"] }
        if id.hasSuffix("-a1-everyday-5") { return ["cat", "dog", "flower"] }
        return nil
    }

    /// Keep every word while avoiding an oversized matching board.
    static func rounds(for words: [PictureWord]) -> [[PictureWord]] {
        guard !words.isEmpty else { return [] }
        let count = (words.count + 4) / 5
        let size = words.count / count
        let extra = words.count % count
        var offset = 0
        return (0..<count).map { index in
            let length = size + (index < extra ? 1 : 0)
            defer { offset += length }
            return Array(words[offset..<(offset + length)])
        }
    }

    static func topic(for lesson: Lesson) -> String? {
        guard lesson.level == .a1 else { return nil }
        if lesson.id.contains("-foundation-family-") || lesson.id.hasSuffix("-a1-family") { return "family" }
        if A1Foundations.cardIDs(for: lesson) != nil { return "foundations" }
        if lesson.id.contains("-a1-numbers-") { return "numbers" }
        if lesson.id.contains("-a1-maths-") { return "math" }
        if lesson.id.contains("-a1-calendar-") { return "calendar" }
        if lesson.id.contains("-a1-household-") { return "home" }
        if lesson.id.contains("-a1-produce-") { return "produce" }
        if lesson.id.contains("-a1-everyday-") { return "everyday" }
        if lesson.id.hasSuffix("-a1-home") { return "home" }
        if lesson.id.hasSuffix("-a1-time") || lesson.id.hasSuffix("-a1-weather") { return "calendar" }
        if lesson.id.hasSuffix("-a1-shopping") { return "produce" }
        if lesson.id.hasSuffix("-a1-family") || lesson.id.hasSuffix("-a1-routine") || lesson.id.hasSuffix("-a1-directions") || lesson.id.hasSuffix("-unit-introductions") || lesson.id.hasSuffix("-unit-cafe-order") || lesson.id == lesson.language.rawValue + "-1" { return "everyday" }
        return nil
    }
}

// Additional A1 lessons keep the large vocabulary library teachable in short,
// focused groups. The same Turkish guidance is used for both learning
// languages, while each phrase keeps its Dutch and English target text.
enum A1Expansion {
    private struct PhraseSeed {
        let dutch: String
        let english: String
        let turkish: String
        let tip: String
        let symbol: String
    }
    private struct LessonSeed {
        let id: String
        let title: String
        let subtitle: String
        let icon: String
        let phrases: [PhraseSeed]
    }

    static let lessons: [Lesson] = LearningLanguage.allCases.flatMap { language in
        seeds.map { seed in
            Lesson(
                id: "\(language.rawValue)-\(seed.id)", language: language, level: .a1,
                title: seed.title, subtitle: seed.subtitle, icon: seed.icon,
                phrases: seed.phrases.enumerated().map { index, item in
                    Phrase(target: language == .dutch ? item.dutch : item.english,
                           turkish: item.turkish, tip: item.tip, alternatives: [],
                           visual: visual(for: seed.id, index: index, item: item))
                }
            )
        }
    }

    private static func visual(for id: String, index: Int, item: PhraseSeed) -> MemoryVisual {
        let photos: [String: [String]] = [
            "a1-household-1": ["chair", "lamp", "mirror"],
            "a1-household-2": ["plate", "spoon", "glass"],
            "a1-household-3": ["bed", "blanket", "pillow"],
            "a1-household-4": ["fridge", "oven", "kettle"],
            "a1-produce-1": ["apple", "banana", "strawberry"],
            "a1-produce-2": ["tomato", "carrot", "cucumber"],
            "a1-everyday-1": ["shirt", "trousers", "coat"],
            "a1-everyday-2": ["bread", "tea", "rice"],
            "a1-everyday-3": ["bicycle", "train", "bus"],
            "a1-everyday-4": ["phone", "computer", "pen"],
            "a1-everyday-5": ["cat", "dog", "flower"]
        ]
        let faces: [String: [String]] = [
            "a1-numbers-1": ["1 → 20", "12", "20 €"],
            "a1-numbers-2": ["21 → 40", "25 €", "40 min"],
            "a1-numbers-3": ["41 → 60", "50", "60 s"],
            "a1-numbers-4": ["61 → 80", "70", "80"],
            "a1-numbers-5": ["81 → 100", "90", "100 %"],
            "a1-maths-1": ["2 + 3 = 5", "7 − 2 = 5", "4 × 3 = 12"],
            "a1-maths-2": ["12 ÷ 3 = 4", "8 > 5", "3 < 9"],
            "a1-calendar-1": ["01", "05", "05 → 06"],
            "a1-calendar-2": ["07", "08", "12"],
            "a1-calendar-3": ["Pazartesi", "Cumartesi → Pazar", "Kış"]
        ]
        return MemoryVisual(symbol: item.symbol, cue: item.tip,
            illustration: photos[id].map { "card-" + $0[index] }, face: faces[id]?[index])
    }

    private static let seeds: [LessonSeed] = [
        LessonSeed(id: "a1-numbers-1", title: "Sayılar 1", subtitle: "1–20 arasında say", icon: "number.square", phrases: [
            p("Ik tel van één tot twintig.", "I count from one to twenty.", "Birden yirmiye sayıyorum.", "1–20 aralığını yüksek sesle say.", "number.square"),
            p("Ik heb twaalf appels.", "I have twelve apples.", "On iki elmam var.", "12 sayısını bir nesneyle kullan.", "12.circle"),
            p("Twintig euro, alstublieft.", "Twenty euros, please.", "Yirmi avro, lütfen.", "20'yi fiyat söylerken kullan.", "eurosign.circle")
        ]),
        LessonSeed(id: "a1-numbers-2", title: "Sayılar 2", subtitle: "21–40 arasında say", icon: "number.square", phrases: [
            p("Ik tel van eenentwintig tot veertig.", "I count from twenty-one to forty.", "Yirmi birden kırka sayıyorum.", "21–40 aralığını yüksek sesle say.", "number.square"),
            p("Vijfentwintig euro, alstublieft.", "Twenty-five euros, please.", "Yirmi beş avro, lütfen.", "25'i alışverişte kullan.", "25.circle"),
            p("Veertig minuten.", "Forty minutes.", "Kırk dakika.", "40'ı zaman söylerken kullan.", "40.circle")
        ]),
        LessonSeed(id: "a1-numbers-3", title: "Sayılar 3", subtitle: "41–60 arasında say", icon: "number.square", phrases: [
            p("Ik tel van eenenveertig tot zestig.", "I count from forty-one to sixty.", "Kırk birden altmışa sayıyorum.", "41–60 aralığını yüksek sesle say.", "number.square"),
            p("Vijftig pagina's.", "Fifty pages.", "Elli sayfa.", "50'yi miktar söylerken kullan.", "50.circle"),
            p("Zestig seconden.", "Sixty seconds.", "Altmış saniye.", "60'ı süre söylerken kullan.", "60.circle")
        ]),
        LessonSeed(id: "a1-numbers-4", title: "Sayılar 4", subtitle: "61–80 arasında say", icon: "number.square", phrases: [
            p("Ik tel van eenenzestig tot tachtig.", "I count from sixty-one to eighty.", "Altmış birden seksene sayıyorum.", "61–80 aralığını yüksek sesle say.", "number.square"),
            p("Zeventig punten.", "Seventy points.", "Yetmiş puan.", "70'i puan söylerken kullan.", "70.circle"),
            p("Tachtig kaartjes.", "Eighty tickets.", "Seksen bilet.", "80'i sayı olarak tekrar et.", "80.circle")
        ]),
        LessonSeed(id: "a1-numbers-5", title: "Sayılar 5", subtitle: "81–100 arasında say", icon: "number.square", phrases: [
            p("Ik tel van eenentachtig tot honderd.", "I count from eighty-one to one hundred.", "Seksen birden yüze sayıyorum.", "81–100 aralığını yüksek sesle say.", "number.square"),
            p("Negentig jaar.", "Ninety years.", "Doksan yıl.", "90'ı yaş veya süre söylerken kullan.", "90.circle"),
            p("Honderd procent.", "One hundred percent.", "Yüzde yüz.", "100'ü tamamlanmış bir miktar olarak kullan.", "100.circle")
        ]),
        LessonSeed(id: "a1-maths-1", title: "Matematik 1", subtitle: "Topla, çıkar ve çarp", icon: "plus.forwardslash.minus", phrases: [
            p("Twee plus drie is vijf.", "Two plus three is five.", "İki artı üç beş eder.", "Artı işaretini toplama için kullan.", "plus.circle"),
            p("Zeven min twee is vijf.", "Seven minus two is five.", "Yedi eksi iki beş eder.", "Eksi işaretini çıkarma için kullan.", "minus.circle"),
            p("Vier keer drie is twaalf.", "Four times three is twelve.", "Dört çarpı üç on iki eder.", "Çarpı işaretini tekrar eden gruplar için kullan.", "multiply.circle")
        ]),
        LessonSeed(id: "a1-maths-2", title: "Matematik 2", subtitle: "Böl ve karşılaştır", icon: "equal.circle", phrases: [
            p("Twaalf gedeeld door drie is vier.", "Twelve divided by three is four.", "On iki bölü üç dört eder.", "Bölme işaretini eşit gruplar için kullan.", "divide.circle"),
            p("Acht is groter dan vijf.", "Eight is greater than five.", "Sekiz beşten büyüktür.", "Büyüktür işaretini daha büyük sayıda kullan.", "greaterthan.circle"),
            p("Drie is kleiner dan negen.", "Three is less than nine.", "Üç dokuzdan küçüktür.", "Küçüktür işaretini daha küçük sayıda kullan.", "lessthan.circle")
        ]),
        LessonSeed(id: "a1-calendar-1", title: "Aylar 1", subtitle: "Ocak–Haziran", icon: "calendar", phrases: [
            p("Januari is de eerste maand.", "January is the first month.", "Ocak ilk aydır.", "Ocak, yılın ilk ayıdır.", "calendar"),
            p("Mijn verjaardag is in mei.", "My birthday is in May.", "Doğum günüm mayısta.", "Bir ay içinde zamanı söylerken in kullan.", "gift"),
            p("Juni komt na mei.", "June comes after May.", "Haziran mayıstan sonra gelir.", "Ayları sırayla söylemeyi dene.", "arrow.right")
        ]),
        LessonSeed(id: "a1-calendar-2", title: "Aylar 2", subtitle: "Temmuz–Aralık", icon: "calendar", phrases: [
            p("Juli is een zomermaand.", "July is a summer month.", "Temmuz bir yaz ayıdır.", "Temmuz yaz mevsimindedir.", "sun.max"),
            p("Mijn vakantie is in augustus.", "My holiday is in August.", "Tatilim ağustosta.", "Ağustosu takvimde bul.", "airplane"),
            p("December is de laatste maand.", "December is the last month.", "Aralık son aydır.", "Aralık, yılın on ikinci ayıdır.", "calendar.badge.clock")
        ]),
        LessonSeed(id: "a1-calendar-3", title: "Günler ve mevsimler", subtitle: "Haftayı ve dört mevsimi söyle", icon: "sun.max", phrases: [
            p("Vandaag is maandag.", "Today is Monday.", "Bugün pazartesi.", "Bugünün gününü söylemek için Today is veya Vandaag is kullan.", "calendar.day.timeline.left"),
            p("Na zaterdag komt zondag.", "Sunday comes after Saturday.", "Cumartesiden sonra pazar gelir.", "Hafta günlerini sırayla tekrar et.", "calendar"),
            p("In de winter is het koud.", "It is cold in winter.", "Kışın hava soğuktur.", "Mevsimleri hava durumuyla eşleştir.", "snowflake")
        ]),
        LessonSeed(id: "a1-household-1", title: "Ev eşyaları 1", subtitle: "Oturma odası ve mobilyalar", icon: "sofa", phrases: [
            p("De stoel staat aan de tafel.", "The chair is by the table.", "Sandalye masanın yanındadır.", "Sandalye ve masayı birlikte düşün.", "chair"),
            p("De lamp staat naast de sofa.", "The lamp is next to the sofa.", "Lamba kanepenin yanındadır.", "Yanında anlamı için naast veya next to kullan.", "lamp.desk"),
            p("De spiegel hangt aan de muur.", "The mirror hangs on the wall.", "Ayna duvarda asılıdır.", "Aynayı duvarda hayal et.", "rectangle.portrait")
        ]),
        LessonSeed(id: "a1-household-2", title: "Ev eşyaları 2", subtitle: "Mutfak eşyaları", icon: "fork.knife", phrases: [
            p("Het bord ligt op de tafel.", "The plate is on the table.", "Tabak masanın üzerindedir.", "Tabak ve masayı mutfakta eşleştir.", "rectangle"),
            p("De lepel ligt naast de vork.", "The spoon is next to the fork.", "Kaşık çatalın yanındadır.", "Kaşık ve çatalı birlikte kullan.", "fork.knife"),
            p("Het glas staat naast de kom.", "The glass is next to the bowl.", "Bardak kasenin yanındadır.", "Bardak ve kaseyi masada hayal et.", "cup.and.saucer")
        ]),
        LessonSeed(id: "a1-household-3", title: "Ev eşyaları 3", subtitle: "Yatak odası ve temizlik", icon: "bed.double", phrases: [
            p("Mijn bed is zacht.", "My bed is soft.", "Yatağım yumuşak.", "Bed veya bed kelimesini yatağınla eşleştir.", "bed.double"),
            p("Ik slaap onder een deken.", "I sleep under a blanket.", "Battaniyenin altında uyurum.", "Battaniyeyi yatağın üzerinde düşün.", "bed.double"),
            p("Mijn kussen ligt op het bed.", "My pillow is on the bed.", "Yastığım yatağın üzerindedir.", "Yastık ve yatağı birlikte tekrar et.", "rectangle.portrait")
        ]),
        LessonSeed(id: "a1-household-4", title: "Ev eşyaları 4", subtitle: "Mutfak aletleri ve depolama", icon: "refrigerator", phrases: [
            p("De melk staat in de koelkast.", "The milk is in the fridge.", "Süt buzdolabındadır.", "Sütü buzdolabında sakladığını düşün.", "refrigerator"),
            p("De oven is warm.", "The oven is warm.", "Fırın sıcak.", "Fırını yemek pişirmekle eşleştir.", "flame"),
            p("De waterkoker maakt heet water.", "The kettle makes hot water.", "Su ısıtıcısı sıcak su yapar.", "Su ısıtıcısını çay hazırlamakla eşleştir.", "kettle")
        ]),
        LessonSeed(id: "a1-produce-1", title: "Meyveler", subtitle: "Yaygın meyveleri söyle", icon: "leaf", phrases: [
            p("Ik eet een appel.", "I eat an apple.", "Bir elma yerim.", "Elmayı yediğin bir anı düşün.", "apple.logo"),
            p("De banaan is geel.", "The banana is yellow.", "Muz sarıdır.", "Muzun rengini ve kelimesini birlikte hatırla.", "leaf"),
            p("De aardbei is zoet.", "The strawberry is sweet.", "Çilek tatlıdır.", "Çileği tatlı tadıyla eşleştir.", "circle.fill")
        ]),
        LessonSeed(id: "a1-produce-2", title: "Sebzeler", subtitle: "Yaygın sebzeleri söyle", icon: "carrot", phrases: [
            p("De tomaat is rood.", "The tomato is red.", "Domates kırmızıdır.", "Domatesi kırmızı rengiyle hatırla.", "circle.fill"),
            p("Ik snijd een wortel.", "I cut a carrot.", "Bir havuç kesiyorum.", "Havucu yemek hazırlarken düşün.", "carrot"),
            p("De komkommer is groen.", "The cucumber is green.", "Salatalık yeşildir.", "Salatalığı yeşil rengiyle eşleştir.", "leaf")
        ]),
        LessonSeed(id: "a1-everyday-1", title: "Günlük yaşam 1", subtitle: "Kıyafetleri söyle", icon: "tshirt", phrases: [
            p("Ik draag een overhemd.", "I wear a shirt.", "Bir gömlek giyerim.", "Üzerindeki gömleği düşün.", "tshirt"),
            p("Mijn broek is blauw.", "My trousers are blue.", "Pantolonum mavi.", "Pantolonu mavi rengiyle eşleştir.", "person.fill"),
            p("Ik zoek mijn jas.", "I look for my coat.", "Paltomu arıyorum.", "Paltoyu dışarı çıkarken hatırla.", "cloud.sun")
        ]),
        LessonSeed(id: "a1-everyday-2", title: "Günlük yaşam 2", subtitle: "Yiyecek ve içecekler", icon: "fork.knife", phrases: [
            p("Ik eet brood.", "I eat bread.", "Ekmek yerim.", "Ekmeği kahvaltıyla eşleştir.", "rectangle"),
            p("Ik drink thee.", "I drink tea.", "Çay içerim.", "Çayı bir fincanla düşün.", "cup.and.saucer"),
            p("Ik kook rijst.", "I cook rice.", "Pirinç pişiririm.", "Pirinci mutfakta pişirirken düşün.", "flame")
        ]),
        LessonSeed(id: "a1-everyday-3", title: "Günlük yaşam 3", subtitle: "Ulaşım araçları", icon: "bus", phrases: [
            p("Ik ga met de fiets.", "I go by bicycle.", "Bisikletle giderim.", "Bisikletle kısa bir yolculuk düşün.", "bicycle"),
            p("De trein vertrekt om acht uur.", "The train leaves at eight.", "Tren saat sekizde kalkıyor.", "Treni bir saatle birlikte hatırla.", "train.side.front.car"),
            p("Ik neem de bus.", "I take the bus.", "Otobüse binerim.", "Otobüse binerken bu cümleyi kullan.", "bus")
        ]),
        LessonSeed(id: "a1-everyday-4", title: "Günlük yaşam 4", subtitle: "Eşyalarla basit eylemler", icon: "hand.raised", phrases: [
            p("Ik bel met mijn telefoon.", "I call with my phone.", "Telefonumla ararım.", "Telefonu arama eylemiyle eşleştir.", "phone"),
            p("Ik werk op de computer.", "I work on the computer.", "Bilgisayarda çalışırım.", "Bilgisayarı günlük çalışma ile eşleştir.", "desktopcomputer"),
            p("Ik schrijf met een pen.", "I write with a pen.", "Kalemle yazarım.", "Kalemi yazma eylemiyle eşleştir.", "pencil")
        ]),
        LessonSeed(id: "a1-everyday-5", title: "Günlük yaşam 5", subtitle: "Evcil hayvanlar ve çiçekler", icon: "leaf", phrases: [
            p("Ik heb een kat.", "I have a cat.", "Bir kedim var.", "Evcil hayvanını tanıtırken bu cümleyi kullan.", "cat"),
            p("De hond speelt.", "The dog is playing.", "Köpek oynuyor.", "Oynayan bir köpeği düşün.", "dog"),
            p("Ik geef de bloem water.", "I water the flower.", "Çiçeği sularım.", "Çiçeğe su verirken bu cümleyi söyle.", "leaf")
        ])
    ]

    private static func p(_ dutch: String, _ english: String, _ turkish: String, _ tip: String, _ symbol: String) -> PhraseSeed {
        PhraseSeed(dutch: dutch, english: english, turkish: turkish, tip: tip, symbol: symbol)
    }
}
struct LessonPracticeStep {
    let phraseIndex: Int
    let skill: ExerciseKind? // nil is a matching step
    var replacement: LessonPracticeStep {
        LessonPracticeStep(phraseIndex: phraseIndex, skill: skill == .speaking ? .writing : skill)
    }
}
extension Lesson {
    var practiceSteps: [LessonPracticeStep] {
        let lessonIsFoundation = id.contains("-foundation-")
        let receptive: [LessonPracticeStep] = phrases.indices.flatMap { i -> [LessonPracticeStep] in [ExerciseKind.reading, .listening].map { LessonPracticeStep(phraseIndex: i, skill: $0) } }
        let matching = LessonCards.words(for: self).isEmpty ? [] : [LessonPracticeStep(phraseIndex: 0, skill: nil)]
        let productive: [LessonPracticeStep] = phrases.indices.flatMap { i -> [LessonPracticeStep] in [ExerciseKind.writing, .speaking].map { LessonPracticeStep(phraseIndex: i, skill: $0) } }
        return lessonIsFoundation ? matching + receptive + productive : receptive + matching + productive
    }
}

// Token identity is its original index, so repeated words remain separate tiles.
enum SentenceTokens {
    static func moving(_ id: Int, before target: Int?, in selected: [Int], wordCount: Int) -> [Int] {
        guard (0..<wordCount).contains(id), target != id else { return selected }
        var result = selected.filter { $0 != id }
        let position = target.flatMap { result.firstIndex(of: $0) } ?? result.endIndex
        result.insert(id, at: position)
        return result
    }
}
struct ReviewQuestion: Identifiable {
    let lesson: Lesson
    let phrase: Phrase
    let kind: ExerciseKind
    var id: String { lesson.id + ":" + phrase.target + ":" + kind.rawValue }
}
struct ReviewPlan: Identifiable {
    let id: String
    let title: String
    let lessons: [Lesson]
    let questionLimit: Int?
    init(id: String, title: String, lessons: [Lesson], questionLimit: Int? = nil) {
        self.id = id; self.title = title; self.lessons = lessons; self.questionLimit = questionLimit
    }
    var questionCount: Int { questionLimit ?? lessons.count * 2 }
    func available(completed: Set<String>) -> Bool { !lessons.isEmpty && lessons.allSatisfy { completed.contains($0.id) } }
    func questions() -> [ReviewQuestion] {
        let kinds: [ExerciseKind] = [.reading, .listening, .writing]
        let pool = lessons.enumerated().flatMap { index, lesson -> [ReviewQuestion] in
            Array(lesson.phrases.shuffled().prefix(2)).enumerated().map { offset, phrase in
                ReviewQuestion(lesson: lesson, phrase: phrase, kind: kinds[(index * 2 + offset) % kinds.count])
            }
        }.shuffled()
        return Array(pool.prefix(questionCount))
    }
    static func a1(language: LearningLanguage, curriculum: [Lesson]) -> [ReviewPlan] {
        let lessons = curriculum.filter { $0.language == language && $0.level == .a1 }
        var plans: [ReviewPlan] = []
        for start in stride(from: 0, to: lessons.count, by: 3) {
            let group = Array(lessons[start..<min(start + 3, lessons.count)])
            guard !group.isEmpty else { continue }
            plans.append(ReviewPlan(id: language.rawValue + ":mini:\(start / 3)", title: "Mini tekrar \(start / 3 + 1)", lessons: group))
        }
        if !lessons.isEmpty { plans.append(ReviewPlan(id: language.rawValue + ":level:A1", title: "A1 seviye tekrarı", lessons: lessons, questionLimit: min(24, lessons.count * 2))) }
        return plans
    }
}
struct ReviewResult: Codable, Identifiable {
    var id: UUID = UUID()
    let planID: String
    let date: Date
    let correct: Int
    let total: Int
    let missedLessonIDs: [String]
}

// Stable concept IDs are shared across languages and reserved for later lesson links.
enum A1Vocabulary {
    static let topics: [(id: String, title: String)] = [("all", "Tüm konular"), ("numbers", "Sayılar · 1–100"), ("math", "Matematik"), ("calendar", "Takvim ve mevsimler"), ("produce", "Meyve ve sebzeler"), ("home", "Ev eşyaları"), ("everyday", "Günlük yaşam"), ("foundations", "Temel kelimeler ve cümleler"), ("family", "Aile")]
    static func deck(topic: String, numberGroup: Int = 0) -> [PictureWord] {
        PictureWords.deck(.a1).filter { word in
            guard topic == "all" || self.topic(of: word) == topic else { return false }
            guard topic == "numbers", numberGroup > 0 else { return true }
            guard let value = Int(word.face ?? "") else { return false }
            return (((numberGroup - 1) * 10 + 1)...(numberGroup * 10)).contains(value)
        }
    }
    static func topic(of word: PictureWord) -> String {
        if !word.topicID.isEmpty { return word.topicID }
        if ["apple", "banana", "tomato", "carrot"].contains(word.id) { return "produce" }
        if ["house", "book", "chair", "table", "door", "key", "bed", "clock"].contains(word.id) { return "home" }
        return "everyday"
    }
    static let cards: [PictureWord] = numbers + maths + calendar + objects
    static let numbers: [PictureWord] = (1...100).map { n in
        PictureWord(id: "number-\(n)", level: .a1, turkish: number(n, language: "tr"), dutch: number(n, language: "nl"), english: number(n, language: "en"), cue: "Sayıyı dinle, ardından sesli söyle.", topicID: "numbers", face: String(n))
    }
    static func number(_ n: Int, language: String) -> String {
        precondition((1...100).contains(n))
        let en = ["zero","one","two","three","four","five","six","seven","eight","nine","ten","eleven","twelve","thirteen","fourteen","fifteen","sixteen","seventeen","eighteen","nineteen"]
        let nl = ["nul","één","twee","drie","vier","vijf","zes","zeven","acht","negen","tien","elf","twaalf","dertien","veertien","vijftien","zestien","zeventien","achttien","negentien"]
        let tr = ["sıfır","bir","iki","üç","dört","beş","altı","yedi","sekiz","dokuz"]
        if n == 100 { return language == "tr" ? "yüz" : language == "nl" ? "honderd" : "one hundred" }
        let tens = n / 10, unit = n % 10
        if language == "tr" {
            if n < 10 { return tr[n] }
            return ["","on","yirmi","otuz","kırk","elli","altmış","yetmiş","seksen","doksan"][tens] + (unit == 0 ? "" : " " + tr[unit])
        }
        if n < 20 { return language == "nl" ? nl[n] : en[n] }
        if language == "en" { return ["","","twenty","thirty","forty","fifty","sixty","seventy","eighty","ninety"][tens] + (unit == 0 ? "" : "-" + en[unit]) }
        let ending = ["","","twintig","dertig","veertig","vijftig","zestig","zeventig","tachtig","negentig"][tens]
        if unit == 0 { return ending }
        let start = unit == 1 ? "een" : nl[unit]
        return start + ([2,3].contains(unit) ? "ën" : "en") + ending
    }
    static let maths: [PictureWord] = [
        PictureWord(id: "math-not-equal", level: .a1, turkish: "eşit değildir", dutch: "niet gelijk aan", english: "not equal to", cue: "İki değerin eşit olmadığını gösterir.", topicID: "math", face: "≠"),
        PictureWord(id: "math-percent", level: .a1, turkish: "yüzde", dutch: "procent", english: "percent", cue: "Yüzde işaretini tanı.", topicID: "math", face: "%"),
        PictureWord(id: "math-plus", level: .a1, turkish: "artı", dutch: "plus", english: "plus", cue: "İşareti ve anlamını eşleştir.", topicID: "math", face: "+"),
        PictureWord(id: "math-minus", level: .a1, turkish: "eksi", dutch: "min", english: "minus", cue: "İşareti ve anlamını eşleştir.", topicID: "math", face: "−"),
        PictureWord(id: "math-times", level: .a1, turkish: "çarpı", dutch: "keer", english: "times", cue: "İşareti ve anlamını eşleştir.", topicID: "math", face: "×"),
        PictureWord(id: "math-divide", level: .a1, turkish: "bölü", dutch: "gedeeld door", english: "divided by", cue: "İşareti ve anlamını eşleştir.", topicID: "math", face: "÷"),
        PictureWord(id: "math-equals", level: .a1, turkish: "eşittir", dutch: "is gelijk aan", english: "equals", cue: "İşareti ve anlamını eşleştir.", topicID: "math", face: "="),
        PictureWord(id: "math-greater", level: .a1, turkish: "büyüktür", dutch: "groter dan", english: "greater than", cue: "İşareti ve anlamını eşleştir.", topicID: "math", face: ">"),
        PictureWord(id: "math-less", level: .a1, turkish: "küçüktür", dutch: "kleiner dan", english: "less than", cue: "İşareti ve anlamını eşleştir.", topicID: "math", face: "<"),
    ]
    static let calendar: [PictureWord] = [
        PictureWord(id: "month-1", level: .a1, turkish: "ocak", dutch: "januari", english: "January", cue: "Yılın 1. ayı.", topicID: "calendar", face: "ocak"),
        PictureWord(id: "month-2", level: .a1, turkish: "şubat", dutch: "februari", english: "February", cue: "Yılın 2. ayı.", topicID: "calendar", face: "şubat"),
        PictureWord(id: "month-3", level: .a1, turkish: "mart", dutch: "maart", english: "March", cue: "Yılın 3. ayı.", topicID: "calendar", face: "mart"),
        PictureWord(id: "month-4", level: .a1, turkish: "nisan", dutch: "april", english: "April", cue: "Yılın 4. ayı.", topicID: "calendar", face: "nisan"),
        PictureWord(id: "month-5", level: .a1, turkish: "mayıs", dutch: "mei", english: "May", cue: "Yılın 5. ayı.", topicID: "calendar", face: "mayıs"),
        PictureWord(id: "month-6", level: .a1, turkish: "haziran", dutch: "juni", english: "June", cue: "Yılın 6. ayı.", topicID: "calendar", face: "haziran"),
        PictureWord(id: "month-7", level: .a1, turkish: "temmuz", dutch: "juli", english: "July", cue: "Yılın 7. ayı.", topicID: "calendar", face: "temmuz"),
        PictureWord(id: "month-8", level: .a1, turkish: "ağustos", dutch: "augustus", english: "August", cue: "Yılın 8. ayı.", topicID: "calendar", face: "ağustos"),
        PictureWord(id: "month-9", level: .a1, turkish: "eylül", dutch: "september", english: "September", cue: "Yılın 9. ayı.", topicID: "calendar", face: "eylül"),
        PictureWord(id: "month-10", level: .a1, turkish: "ekim", dutch: "oktober", english: "October", cue: "Yılın 10. ayı.", topicID: "calendar", face: "ekim"),
        PictureWord(id: "month-11", level: .a1, turkish: "kasım", dutch: "november", english: "November", cue: "Yılın 11. ayı.", topicID: "calendar", face: "kasım"),
        PictureWord(id: "month-12", level: .a1, turkish: "aralık", dutch: "december", english: "December", cue: "Yılın 12. ayı.", topicID: "calendar", face: "aralık"),
        PictureWord(id: "weekday-1", level: .a1, turkish: "pazartesi", dutch: "maandag", english: "Monday", cue: "Haftanın 1. günü.", topicID: "calendar", face: "pazartesi"),
        PictureWord(id: "weekday-2", level: .a1, turkish: "salı", dutch: "dinsdag", english: "Tuesday", cue: "Haftanın 2. günü.", topicID: "calendar", face: "salı"),
        PictureWord(id: "weekday-3", level: .a1, turkish: "çarşamba", dutch: "woensdag", english: "Wednesday", cue: "Haftanın 3. günü.", topicID: "calendar", face: "çarşamba"),
        PictureWord(id: "weekday-4", level: .a1, turkish: "perşembe", dutch: "donderdag", english: "Thursday", cue: "Haftanın 4. günü.", topicID: "calendar", face: "perşembe"),
        PictureWord(id: "weekday-5", level: .a1, turkish: "cuma", dutch: "vrijdag", english: "Friday", cue: "Haftanın 5. günü.", topicID: "calendar", face: "cuma"),
        PictureWord(id: "weekday-6", level: .a1, turkish: "cumartesi", dutch: "zaterdag", english: "Saturday", cue: "Haftanın 6. günü.", topicID: "calendar", face: "cumartesi"),
        PictureWord(id: "weekday-7", level: .a1, turkish: "pazar", dutch: "zondag", english: "Sunday", cue: "Haftanın 7. günü.", topicID: "calendar", face: "pazar"),
    ]
    static let objects: [PictureWord] = [
        PictureWord(id: "strawberry", level: .a1, turkish: "çilek", dutch: "de aardbei", english: "the strawberry", cue: "Çilek: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "orange", level: .a1, turkish: "portakal", dutch: "de sinaasappel", english: "the orange", cue: "Portakal: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "lemon", level: .a1, turkish: "limon", dutch: "de citroen", english: "the lemon", cue: "Limon: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "pear", level: .a1, turkish: "armut", dutch: "de peer", english: "the pear", cue: "Armut: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "peach", level: .a1, turkish: "şeftali", dutch: "de perzik", english: "the peach", cue: "Şeftali: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "apricot", level: .a1, turkish: "kayısı", dutch: "de abrikoos", english: "the apricot", cue: "Kayısı: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "plum", level: .a1, turkish: "erik", dutch: "de pruim", english: "the plum", cue: "Erik: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "cherry", level: .a1, turkish: "kiraz", dutch: "de kers", english: "the cherry", cue: "Kiraz: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "pineapple", level: .a1, turkish: "ananas", dutch: "de ananas", english: "the pineapple", cue: "Ananas: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "watermelon", level: .a1, turkish: "karpuz", dutch: "de watermeloen", english: "the watermelon", cue: "Karpuz: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "melon", level: .a1, turkish: "kavun", dutch: "de meloen", english: "the melon", cue: "Kavun: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "kiwi", level: .a1, turkish: "kivi", dutch: "de kiwi", english: "the kiwi", cue: "Kivi: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "mango", level: .a1, turkish: "mango", dutch: "de mango", english: "the mango", cue: "Mango: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "avocado", level: .a1, turkish: "avokado", dutch: "de avocado", english: "the avocado", cue: "Avokado: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "pomegranate", level: .a1, turkish: "nar", dutch: "de granaatappel", english: "the pomegranate", cue: "Nar: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "mandarin", level: .a1, turkish: "mandalina", dutch: "de mandarijn", english: "the mandarin", cue: "Mandalina: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "fig", level: .a1, turkish: "incir", dutch: "de vijg", english: "the fig", cue: "Incir: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "coconut", level: .a1, turkish: "Hindistan cevizi", dutch: "de kokosnoot", english: "the coconut", cue: "Hindistan cevizi: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "raspberry", level: .a1, turkish: "ahududu", dutch: "de framboos", english: "the raspberry", cue: "Ahududu: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "blueberry", level: .a1, turkish: "yaban mersini", dutch: "de blauwe bes", english: "the blueberry", cue: "Yaban mersini: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "potato", level: .a1, turkish: "patates", dutch: "de aardappel", english: "the potato", cue: "Patates: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "onion", level: .a1, turkish: "soğan", dutch: "de ui", english: "the onion", cue: "Soğan: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "cucumber", level: .a1, turkish: "salatalık", dutch: "de komkommer", english: "the cucumber", cue: "Salatalık: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "pepper", level: .a1, turkish: "dolmalık biber", dutch: "de paprika", english: "the bell pepper", cue: "Dolmalık biber: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "eggplant", level: .a1, turkish: "patlıcan", dutch: "de aubergine", english: "the aubergine", cue: "Patlıcan: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "courgette", level: .a1, turkish: "kabak", dutch: "de courgette", english: "the courgette", cue: "Kabak: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "broccoli", level: .a1, turkish: "brokoli", dutch: "de broccoli", english: "the broccoli", cue: "Brokoli: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "cauliflower", level: .a1, turkish: "karnabahar", dutch: "de bloemkool", english: "the cauliflower", cue: "Karnabahar: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "cabbage", level: .a1, turkish: "lahana", dutch: "de kool", english: "the cabbage", cue: "Lahana: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "lettuce", level: .a1, turkish: "marul", dutch: "de sla", english: "the lettuce", cue: "Marul: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "pumpkin", level: .a1, turkish: "bal kabağı", dutch: "de pompoen", english: "the pumpkin", cue: "Bal kabağı: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "produce"),
        PictureWord(id: "window", level: .a1, turkish: "pencere", dutch: "het raam", english: "the window", cue: "Pencere: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "sofa", level: .a1, turkish: "kanepe", dutch: "de bank", english: "the sofa", cue: "Kanepe: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "lamp", level: .a1, turkish: "lamba", dutch: "de lamp", english: "the lamp", cue: "Lamba: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "mirror", level: .a1, turkish: "ayna", dutch: "de spiegel", english: "the mirror", cue: "Ayna: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "pillow", level: .a1, turkish: "yastık", dutch: "het kussen", english: "the pillow", cue: "Yastık: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "blanket", level: .a1, turkish: "battaniye", dutch: "de deken", english: "the blanket", cue: "Battaniye: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "wardrobe", level: .a1, turkish: "gardırop", dutch: "de kledingkast", english: "the wardrobe", cue: "Gardırop: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "shelf", level: .a1, turkish: "raf", dutch: "de plank", english: "the shelf", cue: "Raf: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "carpet", level: .a1, turkish: "halı", dutch: "het tapijt", english: "the carpet", cue: "Halı: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "curtain", level: .a1, turkish: "perde", dutch: "het gordijn", english: "the curtain", cue: "Perde: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "plate", level: .a1, turkish: "tabak", dutch: "het bord", english: "the plate", cue: "Tabak: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "bowl", level: .a1, turkish: "kâse", dutch: "de kom", english: "the bowl", cue: "Kâse: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "cup", level: .a1, turkish: "fincan", dutch: "het kopje", english: "the cup", cue: "Fincan: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "glass", level: .a1, turkish: "bardak", dutch: "het glas", english: "the glass", cue: "Bardak: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "spoon", level: .a1, turkish: "kaşık", dutch: "de lepel", english: "the spoon", cue: "Kaşık: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "fork", level: .a1, turkish: "çatal", dutch: "de vork", english: "the fork", cue: "Çatal: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "knife", level: .a1, turkish: "bıçak", dutch: "het mes", english: "the knife", cue: "Bıçak: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "pan", level: .a1, turkish: "tava", dutch: "de koekenpan", english: "the frying pan", cue: "Tava: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "pot", level: .a1, turkish: "tencere", dutch: "de pan", english: "the cooking pot", cue: "Tencere: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "fridge", level: .a1, turkish: "buzdolabı", dutch: "de koelkast", english: "the fridge", cue: "Buzdolabı: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "oven", level: .a1, turkish: "fırın", dutch: "de oven", english: "the oven", cue: "Fırın: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "kettle", level: .a1, turkish: "su ısıtıcısı", dutch: "de waterkoker", english: "the kettle", cue: "Su ısıtıcısı: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "washing-machine", level: .a1, turkish: "çamaşır makinesi", dutch: "de wasmachine", english: "the washing machine", cue: "Çamaşır makinesi: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "vacuum", level: .a1, turkish: "elektrikli süpürge", dutch: "de stofzuiger", english: "the vacuum cleaner", cue: "Elektrikli süpürge: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "broom", level: .a1, turkish: "süpürge", dutch: "de bezem", english: "the broom", cue: "Süpürge: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "bucket", level: .a1, turkish: "kova", dutch: "de emmer", english: "the bucket", cue: "Kova: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "soap", level: .a1, turkish: "sabun", dutch: "de zeep", english: "the soap", cue: "Sabun: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "towel", level: .a1, turkish: "havlu", dutch: "de handdoek", english: "the towel", cue: "Havlu: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "toothbrush", level: .a1, turkish: "diş fırçası", dutch: "de tandenborstel", english: "the toothbrush", cue: "Diş fırçası: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "toothpaste", level: .a1, turkish: "diş macunu", dutch: "de tandpasta", english: "the toothpaste", cue: "Diş macunu: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "napkin", level: .a1, turkish: "peçete", dutch: "het servet", english: "the napkin", cue: "Peçete: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "bin", level: .a1, turkish: "çöp kutusu", dutch: "de prullenbak", english: "the bin", cue: "Çöp kutusu: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "home"),
        PictureWord(id: "shirt", level: .a1, turkish: "gömlek", dutch: "het overhemd", english: "the shirt", cue: "Gömlek: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "trousers", level: .a1, turkish: "pantolon", dutch: "de broek", english: "the trousers", cue: "Pantolon: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "dress", level: .a1, turkish: "elbise", dutch: "de jurk", english: "the dress", cue: "Elbise: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "coat", level: .a1, turkish: "palto", dutch: "de jas", english: "the coat", cue: "Palto: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "hat", level: .a1, turkish: "şapka", dutch: "de hoed", english: "the hat", cue: "Şapka: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "sock", level: .a1, turkish: "çorap", dutch: "de sok", english: "the sock", cue: "Çorap: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "scarf", level: .a1, turkish: "atkı", dutch: "de sjaal", english: "the scarf", cue: "Atkı: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "phone", level: .a1, turkish: "telefon", dutch: "de telefoon", english: "the phone", cue: "Telefon: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "computer", level: .a1, turkish: "bilgisayar", dutch: "de computer", english: "the computer", cue: "Bilgisayar: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "pen", level: .a1, turkish: "tükenmez kalem", dutch: "de pen", english: "the pen", cue: "Tükenmez kalem: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "pencil", level: .a1, turkish: "kurşun kalem", dutch: "het potlood", english: "the pencil", cue: "Kurşun kalem: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "eraser", level: .a1, turkish: "silgi", dutch: "de gum", english: "the eraser", cue: "Silgi: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "notebook", level: .a1, turkish: "defter", dutch: "het schrift", english: "the notebook", cue: "Defter: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "scissors", level: .a1, turkish: "makas", dutch: "de schaar", english: "the scissors", cue: "Makas: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "wallet", level: .a1, turkish: "cüzdan", dutch: "de portemonnee", english: "the wallet", cue: "Cüzdan: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "car", level: .a1, turkish: "araba", dutch: "de auto", english: "the car", cue: "Araba: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "train", level: .a1, turkish: "tren", dutch: "de trein", english: "the train", cue: "Tren: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "boat", level: .a1, turkish: "tekne", dutch: "de boot", english: "the boat", cue: "Tekne: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "plane", level: .a1, turkish: "uçak", dutch: "het vliegtuig", english: "the plane", cue: "Uçak: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "road", level: .a1, turkish: "yol", dutch: "de weg", english: "the road", cue: "Yol: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "bridge", level: .a1, turkish: "köprü", dutch: "de brug", english: "the bridge", cue: "Köprü: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "tea", level: .a1, turkish: "çay", dutch: "de thee", english: "the tea", cue: "Çay: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "rice", level: .a1, turkish: "pirinç", dutch: "de rijst", english: "the rice", cue: "Pirinç: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "pasta", level: .a1, turkish: "makarna", dutch: "de pasta", english: "the pasta", cue: "Makarna: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "soup", level: .a1, turkish: "çorba", dutch: "de soep", english: "the soup", cue: "Çorba: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "butter", level: .a1, turkish: "tereyağı", dutch: "de boter", english: "the butter", cue: "Tereyağı: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "honey", level: .a1, turkish: "bal", dutch: "de honing", english: "the honey", cue: "Bal: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "salt", level: .a1, turkish: "tuz", dutch: "het zout", english: "the salt", cue: "Tuz: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "sugar", level: .a1, turkish: "şeker", dutch: "de suiker", english: "the sugar", cue: "Şeker: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "bread-roll", level: .a1, turkish: "küçük ekmek", dutch: "het broodje", english: "the bread roll", cue: "Küçük ekmek: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "everyday"),
        PictureWord(id: "spring", level: .a1, turkish: "ilkbahar", dutch: "de lente", english: "spring", cue: "Ilkbahar: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "calendar"),
        PictureWord(id: "summer", level: .a1, turkish: "yaz", dutch: "de zomer", english: "summer", cue: "Yaz: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "calendar"),
        PictureWord(id: "autumn", level: .a1, turkish: "sonbahar", dutch: "de herfst", english: "autumn", cue: "Sonbahar: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "calendar"),
        PictureWord(id: "winter", level: .a1, turkish: "kış", dutch: "de winter", english: "winter", cue: "Kış: resmi incele, kelimeyi dinle ve tekrar söyle.", topicID: "calendar"),
    ]
}

// Prefer fresh concepts, then avoid the previous round wherever the topic permits.
enum PictureRounds {
    static func next(from deck: [PictureWord], count: Int, excluding previous: Set<String>, remembered: Set<String>) -> [PictureWord] {
        let fresh = deck.filter { !previous.contains($0.id) && !remembered.contains($0.id) }.shuffled()
        let review = deck.filter { !previous.contains($0.id) && remembered.contains($0.id) }.shuffled()
        let repeated = deck.filter { previous.contains($0.id) }.shuffled()
        return Array((fresh + review + repeated).prefix(max(0, count)))
    }
}

// Context cards teach meanings before production; no unrelated object artwork.
enum A1Foundations {
    struct Entry { let id: String; let tr: String; let nl: String; let en: String; let face: String; let dutch: String; let english: String; let translation: String; let tip: String }
    struct Group { let id: String; let title: String; let entries: [Entry] }
    static let groups: [Group] = [
        Group(id: "people", title: "Arkadaşlarımız", entries: [
            Entry(id: "he", tr: "o (erkek)", nl: "hij", en: "he", face: "John → o", dutch: "Hij is John.", english: "He is John.", translation: "O John.", tip: "John yeni arkadaşımız. İngilizcede he, Hollandacada hij erkek bir kişi için kullanılır."),
            Entry(id: "she", tr: "o …-dır (kadın)", nl: "zij is", en: "she is", face: "Katya → o …-dır", dutch: "Zij is Katya.", english: "She is Katya.", translation: "O Katya.", tip: "Katya yeni arkadaşımız. Zij burada tek bir kadın kişiyi anlatır."),
            Entry(id: "it", tr: "o (nesne / durum)", nl: "het", en: "it", face: "bir şey → o", dutch: "Het is een boek.", english: "It is a book.", translation: "O bir kitap.", tip: "İngilizcede it bir nesneyi anlatabilir. Hollandacada het/de ayrımı nedeniyle her it sözcüğü het diye çevrilmez."),
        ]),
        Group(id: "together", title: "Birlikte ve onlar", entries: [
            Entry(id: "we", tr: "biz", nl: "wij", en: "we", face: "ben + sen → biz", dutch: "Wij zijn hier.", english: "We are here.", translation: "Biz buradayız.", tip: "Katya ve John birlikte konuşuyor: wij/we biz demektir."),
            Entry(id: "they", tr: "onlar …-dır", nl: "zij zijn", en: "they are", face: "Katya + John → onlar …-dır", dutch: "Zij zijn hier.", english: "They are here.", translation: "Onlar burada.", tip: "Zij hem o (kadın) hem onlar olabilir. Zijn çoğul olduğunu gösterir."),
            Entry(id: "them", tr: "onları", nl: "hen", en: "them", face: "Katya + John → onları", dutch: "Ik zie hen.", english: "I see them.", translation: "Onları görüyorum.", tip: "Them/hen burada eylemden etkilenen kişileri anlatır. They/zij ise eylemi yapan özne olabilir."),
        ]),
        Group(id: "being", title: "Olmak: ben, sen, biz", entries: [
            Entry(id: "i-am", tr: "ben …-im", nl: "ik ben", en: "I am", face: "ben → …-im", dutch: "Ik ben Katya.", english: "I am Katya.", translation: "Ben Katya’yım.", tip: "Ben/Am olmak fiilinin ben ile kullanılan biçimidir."),
            Entry(id: "you-are", tr: "sen …-sin", nl: "jij bent", en: "you are", face: "sen → …-sin", dutch: "Jij bent John.", english: "You are John.", translation: "Sen John’sun.", tip: "Jij bent tek kişiye samimi hitaptır. You are İngilizcede sen veya siz olabilir."),
            Entry(id: "we-are", tr: "biz …-iz", nl: "wij zijn", en: "we are", face: "biz → …-iz", dutch: "Wij zijn hier.", english: "We are here.", translation: "Biz buradayız.", tip: "Özne değişince fiilin biçimi de değişebilir: ben/bent/zijn; am/is/are."),
        ]),
        Group(id: "having", title: "Sahip olmak", entries: [
            Entry(id: "i-have", tr: "benim … var", nl: "ik heb", en: "I have", face: "benim … var", dutch: "Ik heb een kat.", english: "I have a cat.", translation: "Bir kedim var.", tip: "Katya’nın kedisinin adı Misket. Have/heb burada sahip olmayı anlatır."),
            Entry(id: "she-has", tr: "onun … var (kadın)", nl: "zij heeft", en: "she has", face: "Katya’nın … var", dutch: "Zij heeft een boek.", english: "She has a book.", translation: "Onun bir kitabı var.", tip: "İngilizcede he/she/it ile has kullanılır; Hollandacada hij/zij ile heeft."),
            Entry(id: "we-have", tr: "bizim … var", nl: "wij hebben", en: "we have", face: "bizim … var", dutch: "Wij hebben een huis.", english: "We have a house.", translation: "Bir evimiz var.", tip: "Wij ile hebben kullanılır. İngilizcede we ile have kullanılır."),
        ]),
        Group(id: "requests", title: "Yapabilirim ve rica", entries: [
            Entry(id: "can", tr: "yapabilmek", nl: "kunnen", en: "can", face: "yapabilmek", dutch: "Ik kan zwemmen.", english: "I can swim.", translation: "Yüzebilirim.", tip: "Can/kan bir beceriyi anlatabilir. İngilizcede can ardından yalın fiil gelir."),
            Entry(id: "please", tr: "lütfen", nl: "alstublieft", en: "please", face: "nazik bir rica", dutch: "Een thee, alstublieft.", english: "A tea, please.", translation: "Bir çay, lütfen.", tip: "Alstublieft ve please isteği nazikleştirir."),
            Entry(id: "without", tr: "olmadan / -siz", nl: "zonder", en: "without", face: "şeker yok → şekersiz", dutch: "Zonder suiker, alstublieft.", english: "Without sugar, please.", translation: "Şekersiz, lütfen.", tip: "Without/zonder bir şeyin bulunmamasını anlatır."),
        ]),
        Group(id: "location", title: "Nerede?", entries: [
            Entry(id: "in", tr: "içinde", nl: "in", en: "in", face: "kutunun içinde", dutch: "De sleutel is in de tas.", english: "The key is in the bag.", translation: "Anahtar çantanın içinde.", tip: "In bu örnekte bir şeyin içinde olmayı anlatır."),
            Entry(id: "on", tr: "üstünde (temas ederek)", nl: "op", en: "on", face: "yüzeye temas → üstünde", dutch: "Het boek ligt op de tafel.", english: "The book is on the table.", translation: "Kitap masanın üstünde.", tip: "On/op burada yüzeyle temas vardır. Hollandacada nesneler için ligt kullanılabilir."),
            Entry(id: "under", tr: "altında", nl: "onder", en: "under", face: "masanın altında", dutch: "De kat is onder de tafel.", english: "The cat is under the table.", translation: "Kedi masanın altında.", tip: "Misket masanın altında. Under/onder konum bildirir."),
        ]),
        Group(id: "places", title: "Ev ve kafe sözcükleri", entries: [
            Entry(id: "bill", tr: "hesap (kafede)", nl: "de rekening", en: "the bill", face: "kafe → ödenecek hesap", dutch: "Mag ik de rekening?", english: "Can I have the bill?", translation: "Hesabı alabilir miyim?", tip: "Can I have / Mag ik burada nazik bir isteme kalıbıdır; kelimesi kelimesine çevirmeyelim."),
            Entry(id: "kitchen", tr: "mutfak", nl: "de keuken", en: "the kitchen", face: "ev → yemek hazırlanan oda", dutch: "Dit is de keuken.", english: "This is the kitchen.", translation: "Burası mutfak.", tip: "Kitchen/keuken yemek hazırlanan odadır."),
            Entry(id: "bathroom", tr: "banyo", nl: "de badkamer", en: "the bathroom", face: "ev → yıkanılan oda", dutch: "Waar is de badkamer?", english: "Where is the bathroom?", translation: "Banyo nerede?", tip: "Where/waar nerede diye sorar."),
        ]),
        Group(id: "actions-learning", title: "Katya ile gör, oku, yüz", entries: [
            Entry(id: "see", tr: "görmek", nl: "zien", en: "see", face: "gözlerimizle fark etmek", dutch: "Ik zie John.", english: "I see John.", translation: "John’u görüyorum.", tip: "Filiz John’u gösteriyor. See/zien görmek demektir."),
            Entry(id: "read", tr: "okumak", nl: "lezen", en: "read", face: "yazılı kelimeleri okumak", dutch: "Ik lees een boek.", english: "I read a book.", translation: "Bir kitap okuyorum.", tip: "Katya kitap okuyor. Lezen fiili ik ile lees olur."),
            Entry(id: "swim", tr: "yüzmek", nl: "zwemmen", en: "swim", face: "suda yüzmek", dutch: "Ik kan zwemmen.", english: "I can swim.", translation: "Yüzebilirim.", tip: "Katya yüzebiliyor. Can/kan beceri bildirir; swim/zwemmen yüzmek demektir."),
        ]),
        Group(id: "actions-food", title: "John ile mutfakta", entries: [
            Entry(id: "eat", tr: "yemek yemek", nl: "eten", en: "eat", face: "yiyeceği yemek", dutch: "Ik eet een appel.", english: "I eat an apple.", translation: "Bir elma yiyorum.", tip: "John elma yiyor. Eten fiili ik ile eet olur."),
            Entry(id: "drink", tr: "içmek", nl: "drinken", en: "drink", face: "bir içeceği içmek", dutch: "Ik drink water.", english: "I drink water.", translation: "Su içiyorum.", tip: "Drink/drinken içmek demektir. Ik ile drink kullanılır."),
            Entry(id: "cook", tr: "yemek pişirmek", nl: "koken", en: "cook", face: "mutfakta yemek hazırlamak", dutch: "Ik kook rijst.", english: "I cook rice.", translation: "Pirinç pişiriyorum.", tip: "John pişirmeyi seviyor. Koken fiili ik ile kook olur."),
        ]),
        Group(id: "actions-day", title: "Birlikte günlük işler", entries: [
            Entry(id: "buy", tr: "satın almak", nl: "kopen", en: "buy", face: "bir şey için ödeme yapmak", dutch: "Ik koop een appel.", english: "I buy an apple.", translation: "Bir elma satın alıyorum.", tip: "Katya alışverişte. Kopen fiili ik ile koop olur."),
            Entry(id: "work", tr: "çalışmak", nl: "werken", en: "work", face: "bir iş yapmak", dutch: "Ik werk hier.", english: "I work here.", translation: "Burada çalışıyorum.", tip: "John kafede çalışıyor. Here/hier burada demektir."),
            Entry(id: "sleep", tr: "uyumak", nl: "slapen", en: "sleep", face: "uykuda dinlenmek", dutch: "De kat slaapt.", english: "The cat sleeps.", translation: "Kedi uyuyor.", tip: "Misket uyuyor. İngilizcede he/she/it ile sleeps; Hollandacada de kat ile slaapt kullanılır."),
        ]),
    ] + gapGroups + continuationGroups + everydayGroups + practicalGroups
    static let continuationGroups: [Group] = [
        Group(id: "clothes-pick", title: "Katya bir kazak arıyor", entries: [
            Entry(id: "jumper", tr: "kazak", nl: "de trui", en: "the sweater", face: "Soğukta giyilen örgü üst", dutch: "Ik zoek een trui.", english: "I am looking for a sweater.", translation: "Bir kazak arıyorum.", tip: "Soğukta giyilen örgü üst."),
            Entry(id: "size", tr: "beden", nl: "de maat", en: "the size", face: "Giysinin üzerindeki S, M veya L", dutch: "Welke maat heb je?", english: "What size are you?", translation: "Kaç beden giyiyorsun?", tip: "Giysinin üzerindeki S, M veya L."),
            Entry(id: "medium", tr: "M beden", nl: "maat M", en: "size M", face: "Küçük ile büyük arasında", dutch: "Ik draag maat M.", english: "I wear size M.", translation: "M beden giyiyorum.", tip: "Küçük ile büyük arasında."),
        ]),
        Group(id: "clothes-try", title: "Deneme kabininde", entries: [
            Entry(id: "fitting-room", tr: "deneme kabini", nl: "de paskamer", en: "the fitting room", face: "Mağazada kıyafet denenen yer", dutch: "Waar is de paskamer?", english: "Where is the fitting room?", translation: "Deneme kabini nerede?", tip: "Mağazada kıyafet denenen yer."),
            Entry(id: "try-on", tr: "üzerinde denemek", nl: "passen", en: "try on", face: "Satın almadan önce giymek", dutch: "Mag ik deze trui passen?", english: "Can I try on this sweater?", translation: "Bu kazağı deneyebilir miyim?", tip: "Satın almadan önce giymek."),
            Entry(id: "tight", tr: "dar", nl: "strak", en: "tight", face: "Vücudu sıkan giysi", dutch: "Deze trui is te strak.", english: "This sweater is too tight.", translation: "Bu kazak çok dar.", tip: "Vücudu sıkan giysi."),
        ]),
        Group(id: "clothes-decide", title: "Başka bir beden", entries: [
            Entry(id: "larger", tr: "daha büyük", nl: "groter", en: "larger", face: "M yerine L", dutch: "Heeft u een grotere maat?", english: "Do you have a larger size?", translation: "Daha büyük bir beden var mı?", tip: "M yerine L."),
            Entry(id: "comfortable", tr: "rahat", nl: "comfortabel", en: "comfortable", face: "Sıkmayan, içinde rahat hissedilen", dutch: "Deze trui is comfortabel.", english: "This sweater is comfortable.", translation: "Bu kazak rahat.", tip: "Sıkmayan, içinde rahat hissedilen."),
            Entry(id: "take-it", tr: "bunu alıyorum", nl: "ik neem deze", en: "I will take this one", face: "Satın almaya karar verirken söylenir", dutch: "Ik neem deze.", english: "I will take this one.", translation: "Bunu alıyorum.", tip: "Satın almaya karar verirken söylenir."),
        ]),
        Group(id: "rail-ticket", title: "Gişede bilet alalım", entries: [
            Entry(id: "counter", tr: "bilet gişesi", nl: "het loket", en: "the ticket counter", face: "İstasyonda bilet alınan banko", dutch: "Waar is het loket?", english: "Where is the ticket counter?", translation: "Bilet gişesi nerede?", tip: "İstasyonda bilet alınan banko."),
            Entry(id: "one-way", tr: "tek yön bilet", nl: "het enkeltje", en: "the single ticket", face: "Yalnızca gidiş için", dutch: "Een enkeltje naar Utrecht, alstublieft.", english: "A single ticket to Utrecht, please.", translation: "Utrecht’e tek yön bilet lütfen.", tip: "Yalnızca gidiş için."),
            Entry(id: "return-ticket", tr: "gidiş dönüş bileti", nl: "het retourtje", en: "the return ticket", face: "Gidiş ve dönüş birlikte", dutch: "Wat kost een retourtje?", english: "How much is a return ticket?", translation: "Gidiş dönüş bileti ne kadar?", tip: "Gidiş ve dönüş birlikte."),
        ]),
        Group(id: "rail-board", title: "Doğru treni bulalım", entries: [
            Entry(id: "track", tr: "hat numarası", nl: "het spoornummer", en: "the track number", face: "Trenin kalkacağı hattın numarası", dutch: "Wat is het spoornummer?", english: "What is the track number?", translation: "Hat numarası kaç?", tip: "Trenin kalkacağı hattın numarası."),
            Entry(id: "platform", tr: "peron", nl: "het perron", en: "the platform", face: "Trene binmek için beklenen yer", dutch: "John staat op het perron.", english: "John is on the platform.", translation: "John peronda.", tip: "Trene binmek için beklenen yer."),
            Entry(id: "delay", tr: "gecikme", nl: "de vertraging", en: "the delay", face: "Planlanan saatten sonra gelme", dutch: "De trein heeft tien minuten vertraging.", english: "The train is ten minutes late.", translation: "Tren on dakika gecikti.", tip: "Planlanan saatten sonra gelme."),
        ]),
        Group(id: "rail-ride", title: "Trenin içinde", entries: [
            Entry(id: "seat", tr: "oturma yeri", nl: "de zitplaats", en: "the seat", face: "Trende oturulan yer", dutch: "Is deze zitplaats vrij?", english: "Is this seat free?", translation: "Bu yer boş mu?", tip: "Trende oturulan yer."),
            Entry(id: "change-trains", tr: "aktarma yapmak", nl: "overstappen", en: "change trains", face: "Bir trenden diğerine geçmek", dutch: "Moet ik overstappen?", english: "Do I need to change trains?", translation: "Aktarma yapmam gerekiyor mu?", tip: "Bir trenden diğerine geçmek."),
            Entry(id: "get-off", tr: "inmek", nl: "uitstappen", en: "get off", face: "Trenden dışarı çıkmak", dutch: "Ik stap hier uit.", english: "I get off here.", translation: "Burada iniyorum.", tip: "Trenden dışarı çıkmak."),
        ]),
        Group(id: "garden-weather", title: "Bugün hava nasıl?", entries: [
            Entry(id: "cloud", tr: "bulut", nl: "de wolk", en: "the cloud", face: "Gökyüzündeki beyaz veya gri küme", dutch: "Ik zie een wolk.", english: "I see a cloud.", translation: "Bir bulut görüyorum.", tip: "Gökyüzündeki beyaz veya gri küme."),
            Entry(id: "sunny", tr: "güneşli", nl: "zonnig", en: "sunny", face: "Güneşin parladığı hava", dutch: "Het is vandaag zonnig.", english: "It is sunny today.", translation: "Bugün hava güneşli.", tip: "Güneşin parladığı hava."),
            Entry(id: "dry", tr: "kuru, yağışsız", nl: "droog", en: "dry", face: "Islak olmayan", dutch: "Het is droog.", english: "It is dry.", translation: "Hava yağışsız.", tip: "Islak olmayan."),
        ]),
        Group(id: "garden-pot", title: "Filiz’in orkidesi", entries: [
            Entry(id: "orchid", tr: "orkide", nl: "de orchidee", en: "the orchid", face: "Adım bahçesinin ana çiçeği", dutch: "Filiz heeft een orchidee.", english: "Filiz has an orchid.", translation: "Filiz’in bir orkidesi var.", tip: "Adım bahçesinin ana çiçeği."),
            Entry(id: "pot", tr: "saksı", nl: "de bloempot", en: "the flowerpot", face: "Çiçeğin yetiştiği kap", dutch: "De bloempot is klein.", english: "The flowerpot is small.", translation: "Saksı küçük.", tip: "Çiçeğin yetiştiği kap."),
            Entry(id: "soil", tr: "toprak", nl: "de grond", en: "the soil", face: "Saksıda kökleri saran madde", dutch: "De grond is nat.", english: "The soil is wet.", translation: "Toprak ıslak.", tip: "Saksıda kökleri saran madde."),
        ]),
        Group(id: "garden-care", title: "Yeni bir yaprak", entries: [
            Entry(id: "water-plant", tr: "sulamak", nl: "water geven", en: "to water", face: "Bitkiye su vermek", dutch: "Ik geef de orchidee water.", english: "I water the orchid.", translation: "Orkideyi suluyorum.", tip: "Bitkiye su vermek."),
            Entry(id: "leaf", tr: "yaprak", nl: "het blad", en: "the leaf", face: "Bitkinin genelde yeşil olan kısmı", dutch: "Ik zie een nieuw blad.", english: "I see a new leaf.", translation: "Yeni bir yaprak görüyorum.", tip: "Bitkinin genelde yeşil olan kısmı."),
            Entry(id: "bloom", tr: "çiçek açmak", nl: "bloeien", en: "to bloom", face: "Tomurcuğun açılması", dutch: "De orchidee bloeit.", english: "The orchid is blooming.", translation: "Orkide çiçek açıyor.", tip: "Tomurcuğun açılması."),
        ]),
        Group(id: "housing-entry", title: "Yeni evin anahtarı", entries: [
            Entry(id: "flat-home", tr: "daire", nl: "het appartement", en: "the apartment", face: "Bir binadaki bağımsız ev", dutch: "Dit is mijn appartement.", english: "This is my apartment.", translation: "Bu benim dairem.", tip: "Bir binadaki bağımsız ev."),
            Entry(id: "storey", tr: "kat", nl: "de verdieping", en: "the floor", face: "Bir binanın girişten yukarı sayılan bölümü", dutch: "Ik woon op de eerste verdieping.", english: "I live on the first floor.", translation: "Birinci katta oturuyorum.", tip: "Bir binanın girişten yukarı sayılan bölümü."),
            Entry(id: "lock-home", tr: "kilit", nl: "het slot", en: "the lock", face: "Anahtarın takıldığı mekanizma", dutch: "De sleutel zit in het slot.", english: "The key is in the lock.", translation: "Anahtar kilitte.", tip: "Anahtarın takıldığı mekanizma."),
        ]),
        Group(id: "housing-leak", title: "Mutfakta bir sorun", entries: [
            Entry(id: "tap", tr: "musluk", nl: "de kraan", en: "the tap", face: "Suyu açıp kapatan parça", dutch: "De kraan is in de keuken.", english: "The tap is in the kitchen.", translation: "Musluk mutfakta.", tip: "Suyu açıp kapatan parça."),
            Entry(id: "leak", tr: "su sızdırmak", nl: "lekken", en: "to leak", face: "Suyun istenmeyen bir yerden damlaması", dutch: "De kraan lekt.", english: "The tap is leaking.", translation: "Musluk su sızdırıyor.", tip: "Suyun istenmeyen bir yerden damlaması."),
            Entry(id: "broken", tr: "bozuk", nl: "kapot", en: "broken", face: "Artık çalışmayan bir eşya", dutch: "De wasmachine is kapot.", english: "The washing machine is broken.", translation: "Çamaşır makinesi bozuk.", tip: "Artık çalışmayan bir eşya."),
        ]),
        Group(id: "housing-help", title: "Usta ne zaman gelecek?", entries: [
            Entry(id: "landlord", tr: "ev sahibi", nl: "de verhuurder", en: "the landlord", face: "Evi kiraya veren kişi", dutch: "Ik bel de verhuurder.", english: "I am calling the landlord.", translation: "Ev sahibini arıyorum.", tip: "Evi kiraya veren kişi."),
            Entry(id: "plumber", tr: "tesisatçı", nl: "de loodgieter", en: "the plumber", face: "Su borularını ve muslukları onaran kişi", dutch: "De loodgieter komt morgen.", english: "The plumber is coming tomorrow.", translation: "Tesisatçı yarın geliyor.", tip: "Su borularını ve muslukları onaran kişi."),
            Entry(id: "works-again", tr: "yine çalışıyor", nl: "het werkt weer", en: "it works again", face: "Tamirden sonra söylenir", dutch: "Het werkt weer!", english: "It works again!", translation: "Yine çalışıyor!", tip: "Tamirden sonra söylenir."),
        ]),
        Group(id: "post-letter", title: "Bir mektup yazalım", entries: [
            Entry(id: "letter-mail", tr: "mektup", nl: "de brief", en: "the letter", face: "Postayla gönderilen yazı", dutch: "Ik schrijf een brief.", english: "I am writing a letter.", translation: "Bir mektup yazıyorum.", tip: "Postayla gönderilen yazı."),
            Entry(id: "envelope", tr: "zarf", nl: "de envelop", en: "the envelope", face: "Mektubu içine koyduğumuz kâğıt kılıf", dutch: "De brief zit in de envelop.", english: "The letter is in the envelope.", translation: "Mektup zarfın içinde.", tip: "Mektubu içine koyduğumuz kâğıt kılıf."),
            Entry(id: "stamp", tr: "posta pulu", nl: "de postzegel", en: "the stamp", face: "Zarfın köşesine yapıştırılır", dutch: "Ik heb een postzegel nodig.", english: "I need a stamp.", translation: "Bir posta puluna ihtiyacım var.", tip: "Zarfın köşesine yapıştırılır."),
        ]),
        Group(id: "post-send", title: "Paketi gönderelim", entries: [
            Entry(id: "post-office", tr: "postane", nl: "het postkantoor", en: "the post office", face: "Mektup ve paket gönderilen yer", dutch: "Waar is het postkantoor?", english: "Where is the post office?", translation: "Postane nerede?", tip: "Mektup ve paket gönderilen yer."),
            Entry(id: "parcel", tr: "paket", nl: "het pakket", en: "the parcel", face: "Kargoyla giden kutu", dutch: "Dit pakket is voor Katya.", english: "This parcel is for Katya.", translation: "Bu paket Katya için.", tip: "Kargoyla giden kutu."),
            Entry(id: "send", tr: "göndermek", nl: "versturen", en: "to send", face: "Bir şeyi başka bir adrese yollamak", dutch: "Ik wil dit pakket versturen.", english: "I want to send this parcel.", translation: "Bu paketi göndermek istiyorum.", tip: "Bir şeyi başka bir adrese yollamak."),
        ]),
        Group(id: "post-delivery", title: "Doğru adrese teslim", entries: [
            Entry(id: "postcode", tr: "posta kodu", nl: "de postcode", en: "the postcode", face: "Adresin bölge kodu", dutch: "Wat is uw postcode?", english: "What is your postcode?", translation: "Posta kodunuz nedir?", tip: "Adresin bölge kodu."),
            Entry(id: "mailbox", tr: "posta kutusu", nl: "de brievenbus", en: "the letterbox", face: "Eve gelen mektupların bırakıldığı yer", dutch: "De brief ligt in de brievenbus.", english: "The letter is in the letterbox.", translation: "Mektup posta kutusunda.", tip: "Eve gelen mektupların bırakıldığı yer."),
            Entry(id: "deliver", tr: "teslim etmek", nl: "bezorgen", en: "to deliver", face: "Gönderiyi alıcının adresine ulaştırmak", dutch: "Wij bezorgen het pakket morgen.", english: "We will deliver the parcel tomorrow.", translation: "Paketi yarın teslim edeceğiz.", tip: "Gönderiyi alıcının adresine ulaştırmak."),
        ]),
        Group(id: "dining-arrive", title: "İki kişilik masa", entries: [
            Entry(id: "restaurant", tr: "restoran", nl: "het restaurant", en: "the restaurant", face: "Dışarıda yemek yenen yer", dutch: "Het restaurant is open.", english: "The restaurant is open.", translation: "Restoran açık.", tip: "Dışarıda yemek yenen yer."),
            Entry(id: "for-two", tr: "iki kişilik", nl: "voor twee personen", en: "for two people", face: "Bir çift için gereken yer", dutch: "Een tafel voor twee personen, graag.", english: "A table for two people, please.", translation: "İki kişilik bir masa lütfen.", tip: "Bir çift için gereken yer."),
            Entry(id: "menu", tr: "menü", nl: "de menukaart", en: "the menu", face: "Yemeklerin ve fiyatların listesi", dutch: "Mag ik de menukaart?", english: "May I see the menu?", translation: "Menüyü görebilir miyim?", tip: "Yemeklerin ve fiyatların listesi."),
        ]),
        Group(id: "dining-order", title: "Ne sipariş edelim?", entries: [
            Entry(id: "order-food", tr: "sipariş vermek", nl: "bestellen", en: "to order", face: "Garsona ne istediğini söylemek", dutch: "Wilt u bestellen?", english: "Would you like to order?", translation: "Sipariş vermek ister misiniz?", tip: "Garsona ne istediğini söylemek."),
            Entry(id: "salad", tr: "salata", nl: "de salade", en: "the salad", face: "Karışık sebzelerle yapılan yemek", dutch: "Ik wil graag een salade.", english: "I would like a salad.", translation: "Bir salata istiyorum.", tip: "Karışık sebzelerle yapılan yemek."),
            Entry(id: "meat", tr: "et", nl: "het vlees", en: "the meat", face: "Etsiz yemek isterken bu sözcüğü kullan", dutch: "Is de soep zonder vlees?", english: "Is the soup made without meat?", translation: "Çorba etsiz mi?", tip: "Etsiz yemek isterken bu sözcüğü kullan."),
        ]),
        Group(id: "dining-end", title: "Yemeğin sonunda", entries: [
            Entry(id: "delicious", tr: "lezzetli", nl: "lekker", en: "delicious", face: "Tadını çok beğendiğin yemek", dutch: "De soep is lekker.", english: "The soup is delicious.", translation: "Çorba lezzetli.", tip: "Tadını çok beğendiğin yemek."),
            Entry(id: "dessert", tr: "tatlı (yemek)", nl: "het nagerecht", en: "the dessert", face: "Ana yemekten sonra gelen tatlı yiyecek", dutch: "Wilt u een nagerecht?", english: "Would you like a dessert?", translation: "Tatlı ister misiniz?", tip: "Ana yemekten sonra gelen tatlı yiyecek."),
            Entry(id: "separately", tr: "ayrı ayrı", nl: "apart", en: "separately", face: "Herkes kendi hesabını öder", dutch: "Kunnen we apart betalen?", english: "Can we pay separately?", translation: "Ayrı ayrı ödeyebilir miyiz?", tip: "Herkes kendi hesabını öder."),
        ]),
        Group(id: "booking-call", title: "Telefonda randevu alalım", entries: [
            Entry(id: "book-appointment", tr: "randevu almak", nl: "een afspraak maken", en: "to make an appointment", face: "Görüşme için gün ve saat belirlemek", dutch: "Ik wil graag een afspraak maken.", english: "I would like to make an appointment.", translation: "Randevu almak istiyorum.", tip: "Görüşme için gün ve saat belirlemek."),
            Entry(id: "available", tr: "müsait", nl: "beschikbaar", en: "available", face: "O saatte başka işi olmayan", dutch: "Bent u morgen beschikbaar?", english: "Are you available tomorrow?", translation: "Yarın müsait misiniz?", tip: "O saatte başka işi olmayan."),
            Entry(id: "at-ten", tr: "saat onda", nl: "om tien uur", en: "at ten o’clock", face: "Saat on için zaman belirtir", dutch: "Kan het om tien uur?", english: "Is ten o’clock possible?", translation: "Saat onda olur mu?", tip: "Saat on için zaman belirtir."),
        ]),
        Group(id: "booking-change", title: "Başka bir saat mümkün mü?", entries: [
            Entry(id: "busy", tr: "meşgul", nl: "bezig", en: "busy", face: "Şu anda başka bir işle uğraşan", dutch: "Ik ben nu bezig.", english: "I am busy now.", translation: "Şu an meşgulüm.", tip: "Şu anda başka bir işle uğraşan."),
            Entry(id: "later", tr: "daha sonra", nl: "later", en: "later", face: "Şimdiki saatten daha ileri bir zaman", dutch: "Kan het later?", english: "Can we do it later?", translation: "Daha sonra olur mu?", tip: "Şimdiki saatten daha ileri bir zaman."),
            Entry(id: "reschedule", tr: "randevuyu değiştirmek", nl: "de afspraak verzetten", en: "to reschedule the appointment", face: "Görüşmeyi başka bir zamana almak", dutch: "Kan ik de afspraak verzetten?", english: "Can I reschedule the appointment?", translation: "Randevuyu değiştirebilir miyim?", tip: "Görüşmeyi başka bir zamana almak."),
        ]),
        Group(id: "booking-arrival", title: "Randevuya geldim", entries: [
            Entry(id: "on-time", tr: "zamanında", nl: "op tijd", en: "on time", face: "Geç kalmadan", dutch: "Ik ben op tijd.", english: "I am on time.", translation: "Zamanında geldim.", tip: "Geç kalmadan."),
            Entry(id: "reception", tr: "danışma", nl: "de receptie", en: "the reception desk", face: "Girişte bilgi alınan banko", dutch: "Waar is de receptie?", english: "Where is the reception desk?", translation: "Danışma nerede?", tip: "Girişte bilgi alınan banko."),
            Entry(id: "waiting-room", tr: "bekleme odası", nl: "de wachtkamer", en: "the waiting room", face: "Sıranı beklediğin oda", dutch: "De wachtkamer is hier.", english: "The waiting room is here.", translation: "Bekleme odası burada.", tip: "Sıranı beklediğin oda."),
        ]),
        Group(id: "neighbour-door", title: "Kapıda tanışalım", entries: [
            Entry(id: "doorbell", tr: "kapı zili", nl: "de deurbel", en: "the doorbell", face: "Kapıya gelen kişinin çaldığı zil", dutch: "Ik hoor de deurbel.", english: "I hear the doorbell.", translation: "Kapı zilini duyuyorum.", tip: "Kapıya gelen kişinin çaldığı zil."),
            Entry(id: "live-next-door", tr: "yan dairede oturmak", nl: "hiernaast wonen", en: "to live next door", face: "Hemen yandaki evde yaşamak", dutch: "Ik woon hiernaast.", english: "I live next door.", translation: "Yan dairede oturuyorum.", tip: "Hemen yandaki evde yaşamak."),
            Entry(id: "welcome", tr: "hoş geldiniz", nl: "welkom", en: "welcome", face: "Yeni gelen birini karşılarken söylenir", dutch: "Welkom in onze straat!", english: "Welcome to our street!", translation: "Sokağımıza hoş geldiniz!", tip: "Yeni gelen birini karşılarken söylenir."),
        ]),
        Group(id: "neighbour-tea", title: "Bir fincan çay", entries: [
            Entry(id: "come-in", tr: "içeri buyurun", nl: "kom binnen", en: "come in", face: "Kapıdaki kişiyi içeri çağırırken söylenir", dutch: "Kom binnen, John!", english: "Come in, John!", translation: "İçeri buyur, John!", tip: "Kapıdaki kişiyi içeri çağırırken söylenir."),
            Entry(id: "biscuit", tr: "kurabiye", nl: "het koekje", en: "the biscuit", face: "Çayın yanında yenen küçük tatlı", dutch: "Wil je een koekje?", english: "Would you like a biscuit?", translation: "Kurabiye ister misin?", tip: "Çayın yanında yenen küçük tatlı."),
            Entry(id: "no-thanks", tr: "hayır, teşekkürler", nl: "nee, dank je", en: "no, thank you", face: "Bir ikramı nazikçe geri çevirirken söylenir", dutch: "Nee, dank je.", english: "No, thank you.", translation: "Hayır, teşekkürler.", tip: "Bir ikramı nazikçe geri çevirirken söylenir."),
        ]),
        Group(id: "neighbour-garden", title: "Balkondaki çiçekler", entries: [
            Entry(id: "balcony", tr: "balkon", nl: "het balkon", en: "the balcony", face: "Evin dışarı açılan küçük açık alanı", dutch: "De bloemen staan op het balkon.", english: "The flowers are on the balcony.", translation: "Çiçekler balkonda.", tip: "Evin dışarı açılan küçük açık alanı."),
            Entry(id: "together-social", tr: "birlikte", nl: "samen", en: "together", face: "İki veya daha fazla kişiyle", dutch: "Zullen we samen thee drinken?", english: "Shall we have tea together?", translation: "Birlikte çay içelim mi?", tip: "İki veya daha fazla kişiyle."),
            Entry(id: "see-tomorrow", tr: "yarın görüşürüz", nl: "tot morgen", en: "see you tomorrow", face: "Ertesi gün buluşmak üzere vedalaşırken söylenir", dutch: "Tot morgen, Katya!", english: "See you tomorrow, Katya!", translation: "Yarın görüşürüz, Katya!", tip: "Ertesi gün buluşmak üzere vedalaşırken söylenir."),
        ]),
    ]
    static let everydayGroups: [Group] = [
        Group(id: "lost-1", title: "Çantam nerede?", entries: [
            Entry(id: "lost", tr: "çantamı kaybettim", nl: "ik ben mijn tas kwijt", en: "I lost my bag", face: "Artık bulamadığın bir eşyayı anlat", dutch: "Ik ben mijn tas kwijt.", english: "I lost my bag.", translation: "Çantamı kaybettim.", tip: "Artık bulamadığın bir eşyayı anlat."),
            Entry(id: "backpack", tr: "sırt çantası", nl: "de rugzak", en: "the backpack", face: "Omuzlara takılan çanta", dutch: "Het is een blauwe rugzak.", english: "It is a blue backpack.", translation: "Mavi bir sırt çantası.", tip: "Omuzlara takılan çanta."),
            Entry(id: "pocket", tr: "cep", nl: "de zak", en: "the pocket", face: "Giyside küçük eşya konan bölüm", dutch: "Mijn sleutel zit in mijn zak.", english: "My key is in my pocket.", translation: "Anahtarım cebimde.", tip: "Giyside küçük eşya konan bölüm."),
        ]),
        Group(id: "lost-2", title: "En son nerede gördün?", entries: [
            Entry(id: "bench", tr: "park bankı", nl: "het parkbankje", en: "the park bench", face: "Parkta oturulan uzun sıra", dutch: "Ik zat op een parkbankje.", english: "I was sitting on a park bench.", translation: "Bir park bankında oturuyordum.", tip: "Parkta oturulan uzun sıra."),
            Entry(id: "stop-bus", tr: "otobüs durağı", nl: "de bushalte", en: "the bus stop", face: "Otobüs beklenen yer", dutch: "De tas ligt bij de bushalte.", english: "The bag is at the bus stop.", translation: "Çanta otobüs durağında.", tip: "Otobüs beklenen yer."),
            Entry(id: "left-behind", tr: "geride bırakmak", nl: "laten liggen", en: "to leave behind", face: "Bir eşyayı almayı unutmak", dutch: "Ik heb mijn tas laten liggen.", english: "I left my bag behind.", translation: "Çantamı unuttum.", tip: "Bir eşyayı almayı unutmak."),
        ]),
        Group(id: "lost-3", title: "Çantayı tanıyalım", entries: [
            Entry(id: "zip", tr: "fermuar", nl: "de rits", en: "the zip", face: "Çantayı açıp kapatan dişli şerit", dutch: "De rits is geel.", english: "The zip is yellow.", translation: "Fermuar sarı.", tip: "Çantayı açıp kapatan dişli şerit."),
            Entry(id: "mine-bag", tr: "benimki", nl: "van mij", en: "mine", face: "Bir eşyanın sana ait olduğunu söyle", dutch: "Die is van mij!", english: "That one is mine!", translation: "O benimki!", tip: "Bir eşyanın sana ait olduğunu söyle."),
            Entry(id: "found-bag", tr: "buldum", nl: "ik heb het gevonden", en: "I found it", face: "Aradığın şeyi görünce söyle", dutch: "Ik heb het gevonden!", english: "I found it!", translation: "Buldum!", tip: "Aradığın şeyi görünce söyle."),
        ]),
        Group(id: "returns-1", title: "Fişi bulalım", entries: [
            Entry(id: "receipt", tr: "alışveriş fişi", nl: "de kassabon", en: "the receipt", face: "Kasada verilen alışveriş belgesi", dutch: "Hier is de kassabon.", english: "Here is the receipt.", translation: "İşte alışveriş fişi.", tip: "Kasada verilen alışveriş belgesi."),
            Entry(id: "purchase-date", tr: "satın alma tarihi", nl: "de aankoopdatum", en: "the purchase date", face: "Ürünü aldığın gün", dutch: "Wat is de aankoopdatum?", english: "What is the purchase date?", translation: "Satın alma tarihi nedir?", tip: "Ürünü aldığın gün."),
            Entry(id: "pair", tr: "bir çift", nl: "een paar", en: "a pair", face: "Birlikte kullanılan iki parça", dutch: "Ik heb een paar schoenen.", english: "I have a pair of shoes.", translation: "Bir çift ayakkabım var.", tip: "Birlikte kullanılan iki parça."),
        ]),
        Group(id: "returns-2", title: "Beden uymadı", entries: [
            Entry(id: "too-small", tr: "çok küçük", nl: "te klein", en: "too small", face: "Daha büyük beden gerektiğinde söyle", dutch: "Deze schoenen zijn te klein.", english: "These shoes are too small.", translation: "Bu ayakkabılar çok küçük.", tip: "Daha büyük beden gerektiğinde söyle."),
            Entry(id: "exchange", tr: "değiştirmek", nl: "ruilen", en: "to exchange", face: "Ürün yerine başkasını almak", dutch: "Kan ik deze schoenen ruilen?", english: "Can I exchange these shoes?", translation: "Bu ayakkabıları değiştirebilir miyim?", tip: "Ürün yerine başkasını almak."),
            Entry(id: "another-colour", tr: "başka bir renk", nl: "een andere kleur", en: "another colour", face: "Aynı ürünün farklı rengini sor", dutch: "Heeft u een andere kleur?", english: "Do you have another colour?", translation: "Başka bir renk var mı?", tip: "Aynı ürünün farklı rengini sor."),
        ]),
        Group(id: "returns-3", title: "İade ve geri ödeme", entries: [
            Entry(id: "return-goods", tr: "iade etmek", nl: "terugbrengen", en: "to return an item", face: "Aldığın ürünü mağazaya geri götürmek", dutch: "Ik wil dit terugbrengen.", english: "I want to return this.", translation: "Bunu iade etmek istiyorum.", tip: "Aldığın ürünü mağazaya geri götürmek."),
            Entry(id: "refund", tr: "para iadesi", nl: "geld terug", en: "a refund", face: "Ödediğin tutarı geri istemek", dutch: "Krijg ik mijn geld terug?", english: "Can I get a refund?", translation: "Paramı geri alabilir miyim?", tip: "Ödediğin tutarı geri istemek."),
            Entry(id: "box", tr: "kutu", nl: "de doos", en: "the box", face: "Ayakkabıların satıldığı karton kap", dutch: "De schoenen zitten in de doos.", english: "The shoes are in the box.", translation: "Ayakkabılar kutuda.", tip: "Ayakkabıların satıldığı karton kap."),
        ]),
        Group(id: "municipal-1", title: "Sıram ne zaman?", entries: [
            Entry(id: "town-hall", tr: "belediye binası", nl: "het gemeentehuis", en: "the town hall", face: "Belediye işlemleri için gidilen bina", dutch: "Waar is het gemeentehuis?", english: "Where is the town hall?", translation: "Belediye binası nerede?", tip: "Belediye işlemleri için gidilen bina."),
            Entry(id: "queue-ticket", tr: "sıra numarası", nl: "het volgnummer", en: "the queue number", face: "Sıranı gösteren sayı", dutch: "Mijn volgnummer is twaalf.", english: "My queue number is twelve.", translation: "Sıra numaram on iki.", tip: "Sıranı gösteren sayı."),
            Entry(id: "turn-now", tr: "sıra sizde", nl: "u bent aan de beurt", en: "it is your turn", face: "Bekleyen kişiyi çağırırken söylenir", dutch: "U bent aan de beurt.", english: "It is your turn.", translation: "Sıra sizde.", tip: "Bekleyen kişiyi çağırırken söylenir."),
        ]),
        Group(id: "municipal-2", title: "Adımı harf harf söylüyorum", entries: [
            Entry(id: "form", tr: "form", nl: "het formulier", en: "the form", face: "Bilgilerini yazdığın belge", dutch: "Hier is het formulier.", english: "Here is the form.", translation: "İşte form.", tip: "Bilgilerini yazdığın belge."),
            Entry(id: "surname", tr: "soyadı", nl: "de achternaam", en: "the surname", face: "Aile adı", dutch: "Wat is uw achternaam?", english: "What is your surname?", translation: "Soyadınız nedir?", tip: "Aile adı."),
            Entry(id: "spell-name", tr: "harf harf söylemek", nl: "spellen", en: "to spell", face: "Adın her harfini sırayla söylemek", dutch: "Kunt u dat spellen?", english: "Can you spell that?", translation: "Bunu harf harf söyleyebilir misiniz?", tip: "Adın her harfini sırayla söylemek."),
        ]),
        Group(id: "municipal-3", title: "Kimlik ve imza", entries: [
            Entry(id: "identity-card", tr: "kimlik kartı", nl: "de identiteitskaart", en: "the identity card", face: "Kim olduğunu gösteren kart", dutch: "Mag ik uw identiteitskaart zien?", english: "May I see your identity card?", translation: "Kimlik kartınızı görebilir miyim?", tip: "Kim olduğunu gösteren kart."),
            Entry(id: "birth-date", tr: "doğum tarihi", nl: "de geboortedatum", en: "the date of birth", face: "Doğduğun gün, ay ve yıl", dutch: "Wat is uw geboortedatum?", english: "What is your date of birth?", translation: "Doğum tarihiniz nedir?", tip: "Doğduğun gün, ay ve yıl."),
            Entry(id: "signature", tr: "imza", nl: "de handtekening", en: "the signature", face: "Belgeyi onaylayan kişisel işaret", dutch: "Uw handtekening hier, graag.", english: "Your signature here, please.", translation: "İmzanızı buraya lütfen.", tip: "Belgeyi onaylayan kişisel işaret."),
        ]),
        Group(id: "payment-1", title: "Nasıl ödeyeceksiniz?", entries: [
            Entry(id: "cash-pay", tr: "nakit", nl: "contant", en: "in cash", face: "Kâğıt veya madeni parayla ödeme", dutch: "Kan ik contant betalen?", english: "Can I pay in cash?", translation: "Nakit ödeyebilir miyim?", tip: "Kâğıt veya madeni parayla ödeme."),
            Entry(id: "debit-card", tr: "banka kartı", nl: "de bankpas", en: "the debit card", face: "Hesabına bağlı ödeme kartı", dutch: "Hier is mijn bankpas.", english: "Here is my debit card.", translation: "İşte banka kartım.", tip: "Hesabına bağlı ödeme kartı."),
            Entry(id: "card-pay", tr: "kartla ödemek", nl: "pinnen", en: "to pay by card", face: "Kasada kart kullanmak", dutch: "Kan ik hier pinnen?", english: "Can I pay by card here?", translation: "Burada kartla ödeyebilir miyim?", tip: "Kasada kart kullanmak."),
        ]),
        Group(id: "payment-2", title: "Ödeme cihazı", entries: [
            Entry(id: "terminal", tr: "ödeme cihazı", nl: "het pinapparaat", en: "the card machine", face: "Kartın okutulduğu cihaz", dutch: "Het pinapparaat is hier.", english: "The card machine is here.", translation: "Ödeme cihazı burada.", tip: "Kartın okutulduğu cihaz."),
            Entry(id: "contactless", tr: "temassız", nl: "contactloos", en: "contactless", face: "Kartı yaklaştırarak ödeme", dutch: "Kan ik contactloos betalen?", english: "Can I make a contactless payment?", translation: "Temassız ödeyebilir miyim?", tip: "Kartı yaklaştırarak ödeme."),
            Entry(id: "amount", tr: "tutar", nl: "het bedrag", en: "the amount", face: "Ödenecek toplam para", dutch: "Het bedrag is acht euro.", english: "The amount is eight euros.", translation: "Tutar sekiz avro.", tip: "Ödenecek toplam para."),
        ]),
        Group(id: "payment-3", title: "Ödeme oldu mu?", entries: [
            Entry(id: "failed-pay", tr: "olmadı", nl: "het is niet gelukt", en: "it did not work", face: "İşlem başarısız olduğunda söylenir", dutch: "Het is niet gelukt.", english: "It did not work.", translation: "Olmadı.", tip: "İşlem başarısız olduğunda söylenir."),
            Entry(id: "again-pay", tr: "bir kez daha", nl: "nog een keer", en: "one more time", face: "Tekrar istemek için kullan", dutch: "Nog een keer, graag.", english: "One more time, please.", translation: "Bir kez daha lütfen.", tip: "Tekrar istemek için kullan."),
            Entry(id: "paid", tr: "ödendi", nl: "betaald", en: "paid", face: "Ödeme tamamlandı", dutch: "Ik heb al betaald.", english: "I have already paid.", translation: "Zaten ödedim.", tip: "Ödeme tamamlandı."),
        ]),
        Group(id: "digital-1", title: "İnternete bağlanalım", entries: [
            Entry(id: "wifi", tr: "kablosuz internet", nl: "de wifi", en: "the Wi-Fi", face: "Kablo olmadan internete bağlanma", dutch: "Is er hier wifi?", english: "Is there Wi-Fi here?", translation: "Burada kablosuz internet var mı?", tip: "Kablo olmadan internete bağlanma."),
            Entry(id: "password", tr: "şifre", nl: "het wachtwoord", en: "the password", face: "Bağlantı için gereken gizli sözcük", dutch: "Wat is het wachtwoord?", english: "What is the password?", translation: "Şifre nedir?", tip: "Bağlantı için gereken gizli sözcük."),
            Entry(id: "connect", tr: "bağlanmak", nl: "verbinding maken", en: "to connect", face: "Bir ağa erişmek", dutch: "Ik kan geen verbinding maken.", english: "I cannot connect.", translation: "Bağlanamıyorum.", tip: "Bir ağa erişmek."),
        ]),
        Group(id: "digital-2", title: "Bir fotoğraf gönderelim", entries: [
            Entry(id: "photo", tr: "fotoğraf", nl: "de foto", en: "the photo", face: "Kamerayla çekilen görüntü", dutch: "Ik maak een foto.", english: "I am taking a photo.", translation: "Fotoğraf çekiyorum.", tip: "Kamerayla çekilen görüntü."),
            Entry(id: "message", tr: "mesaj", nl: "het bericht", en: "the message", face: "Telefona gelen kısa yazı", dutch: "Ik lees je bericht.", english: "I am reading your message.", translation: "Mesajını okuyorum.", tip: "Telefona gelen kısa yazı."),
            Entry(id: "screen", tr: "ekran", nl: "het scherm", en: "the screen", face: "Telefonda görüntünün olduğu yüzey", dutch: "Kijk op het scherm.", english: "Look at the screen.", translation: "Ekrana bak.", tip: "Telefonda görüntünün olduğu yüzey."),
        ]),
        Group(id: "digital-3", title: "Şarjım bitti", entries: [
            Entry(id: "battery", tr: "pil", nl: "de batterij", en: "the battery", face: "Telefona enerji veren parça", dutch: "Mijn batterij is leeg.", english: "My battery is flat.", translation: "Şarjım bitti.", tip: "Telefona enerji veren parça."),
            Entry(id: "charger", tr: "şarj aleti", nl: "de oplader", en: "the charger", face: "Telefonun pilini dolduran araç", dutch: "Heb je een oplader?", english: "Do you have a charger?", translation: "Şarj aletin var mı?", tip: "Telefonun pilini dolduran araç."),
            Entry(id: "charge", tr: "şarj etmek", nl: "opladen", en: "to charge", face: "Pili yeniden doldurmak", dutch: "Kan ik mijn telefoon hier opladen?", english: "Can I charge my phone here?", translation: "Telefonumu burada şarj edebilir miyim?", tip: "Pili yeniden doldurmak."),
        ]),
        Group(id: "hotel-1", title: "Rezervasyonum var", entries: [
            Entry(id: "hotel", tr: "otel", nl: "het hotel", en: "the hotel", face: "Seyahatte konaklanan yer", dutch: "Ons hotel is hier.", english: "Our hotel is here.", translation: "Otelimiz burada.", tip: "Seyahatte konaklanan yer."),
            Entry(id: "reservation", tr: "rezervasyon", nl: "de reservering", en: "the reservation", face: "Önceden yer ayırtma", dutch: "Ik heb een reservering.", english: "I have a reservation.", translation: "Rezervasyonum var.", tip: "Önceden yer ayırtma."),
            Entry(id: "two-nights", tr: "iki gece", nl: "twee nachten", en: "two nights", face: "Konaklama süresini söyle", dutch: "Ik blijf twee nachten.", english: "I am staying for two nights.", translation: "İki gece kalıyorum.", tip: "Konaklama süresini söyle."),
        ]),
        Group(id: "hotel-2", title: "Odamı buluyorum", entries: [
            Entry(id: "room-number", tr: "oda numarası", nl: "het kamernummer", en: "the room number", face: "Kapıdaki sayı", dutch: "Wat is mijn kamernummer?", english: "What is my room number?", translation: "Oda numaram kaç?", tip: "Kapıdaki sayı."),
            Entry(id: "key-card", tr: "oda kartı", nl: "de kamerpas", en: "the key card", face: "Otel kapısını açan kart", dutch: "Hier is uw kamerpas.", english: "Here is your key card.", translation: "İşte oda kartınız.", tip: "Otel kapısını açan kart."),
            Entry(id: "lift", tr: "asansör", nl: "de lift", en: "the lift", face: "Katlar arasında taşıyan kabin", dutch: "Waar is de lift?", english: "Where is the lift?", translation: "Asansör nerede?", tip: "Katlar arasında taşıyan kabin."),
        ]),
        Group(id: "hotel-3", title: "Kahvaltı ve çıkış", entries: [
            Entry(id: "included", tr: "dahil", nl: "inbegrepen", en: "included", face: "Ücrete ek ödeme gerektirmeyen", dutch: "Is het ontbijt inbegrepen?", english: "Is breakfast included?", translation: "Kahvaltı dahil mi?", tip: "Ücrete ek ödeme gerektirmeyen."),
            Entry(id: "downstairs", tr: "alt katta", nl: "beneden", en: "downstairs", face: "Merdivenden aşağıda", dutch: "Het ontbijt is beneden.", english: "Breakfast is downstairs.", translation: "Kahvaltı alt katta.", tip: "Merdivenden aşağıda."),
            Entry(id: "check-out", tr: "otelden çıkış yapmak", nl: "uitchecken", en: "to check out", face: "Kalma süresini bitirip odayı teslim etmek", dutch: "Hoe laat moet ik uitchecken?", english: "What time do I need to check out?", translation: "Saat kaçta çıkış yapmalıyım?", tip: "Kalma süresini bitirip odayı teslim etmek."),
        ]),
        Group(id: "airport-1", title: "Uçuş bilgileri", entries: [
            Entry(id: "airport", tr: "havalimanı", nl: "de luchthaven", en: "the airport", face: "Uçakların kalktığı yer", dutch: "We zijn op de luchthaven.", english: "We are at the airport.", translation: "Havalimanındayız.", tip: "Uçakların kalktığı yer."),
            Entry(id: "flight", tr: "uçuş", nl: "de vlucht", en: "the flight", face: "Uçakla yapılan yolculuk", dutch: "Onze vlucht is morgen.", english: "Our flight is tomorrow.", translation: "Uçuşumuz yarın.", tip: "Uçakla yapılan yolculuk."),
            Entry(id: "passport", tr: "pasaport", nl: "het paspoort", en: "the passport", face: "Yurt dışı seyahat belgesi", dutch: "Hier is mijn paspoort.", english: "Here is my passport.", translation: "İşte pasaportum.", tip: "Yurt dışı seyahat belgesi."),
        ]),
        Group(id: "airport-2", title: "Bagajımı teslim ediyorum", entries: [
            Entry(id: "luggage", tr: "bagaj", nl: "de bagage", en: "the luggage", face: "Yolculuktaki eşyaların tümü", dutch: "Dit is mijn bagage.", english: "This is my luggage.", translation: "Bu benim bagajım.", tip: "Yolculuktaki eşyaların tümü."),
            Entry(id: "hand-luggage", tr: "el bagajı", nl: "de handbagage", en: "the hand luggage", face: "Kabine aldığın çanta", dutch: "Dit is mijn handbagage.", english: "This is my hand luggage.", translation: "Bu benim el bagajım.", tip: "Kabine aldığın çanta."),
            Entry(id: "kilo", tr: "kilogram", nl: "de kilo", en: "the kilo", face: "Ağırlık birimi", dutch: "Mijn koffer weegt tien kilo.", english: "My suitcase weighs ten kilos.", translation: "Bavulum on kilo.", tip: "Ağırlık birimi."),
        ]),
        Group(id: "airport-3", title: "Uçağa biniyoruz", entries: [
            Entry(id: "boarding-pass", tr: "biniş kartı", nl: "de instapkaart", en: "the boarding pass", face: "Uçağa giriş belgesi", dutch: "Mag ik uw instapkaart zien?", english: "May I see your boarding pass?", translation: "Biniş kartınızı görebilir miyim?", tip: "Uçağa giriş belgesi."),
            Entry(id: "gate", tr: "biniş kapısı", nl: "de gate", en: "the boarding gate", face: "Uçağa geçilen kapı", dutch: "Waar is gate vier?", english: "Where is gate four?", translation: "Dört numaralı biniş kapısı nerede?", tip: "Uçağa geçilen kapı."),
            Entry(id: "board-plane", tr: "uçağa binmek", nl: "instappen", en: "to board", face: "Uçağın içine geçmek", dutch: "We kunnen nu instappen.", english: "We can board now.", translation: "Şimdi uçağa binebiliriz.", tip: "Uçağın içine geçmek."),
        ]),
        Group(id: "library-1", title: "Üyelik kartı", entries: [
            Entry(id: "library", tr: "kütüphane", nl: "de bibliotheek", en: "the library", face: "Kitap ödünç alınan yer", dutch: "De bibliotheek is open.", english: "The library is open.", translation: "Kütüphane açık.", tip: "Kitap ödünç alınan yer."),
            Entry(id: "member", tr: "üye", nl: "het lid", en: "the member", face: "Bir kuruluşa kayıtlı kişi", dutch: "Ik wil lid worden.", english: "I want to become a member.", translation: "Üye olmak istiyorum.", tip: "Bir kuruluşa kayıtlı kişi."),
            Entry(id: "library-card", tr: "kütüphane kartı", nl: "de bibliotheekpas", en: "the library card", face: "Kitap alırken gösterilen üyelik kartı", dutch: "Hier is mijn bibliotheekpas.", english: "Here is my library card.", translation: "İşte kütüphane kartım.", tip: "Kitap alırken gösterilen üyelik kartı."),
        ]),
        Group(id: "library-2", title: "Okuyacak bir şey bulalım", entries: [
            Entry(id: "magazine", tr: "dergi", nl: "het tijdschrift", en: "the magazine", face: "Düzenli çıkan resimli yayın", dutch: "Ik lees een tijdschrift.", english: "I am reading a magazine.", translation: "Dergi okuyorum.", tip: "Düzenli çıkan resimli yayın."),
            Entry(id: "storybook", tr: "çocuk kitabı", nl: "het kinderboek", en: "the children’s book", face: "Küçük okurlar için kitap", dutch: "Ik zoek een kinderboek.", english: "I am looking for a children’s book.", translation: "Çocuk kitabı arıyorum.", tip: "Küçük okurlar için kitap."),
            Entry(id: "borrow", tr: "ödünç almak", nl: "lenen", en: "to borrow", face: "Sonra geri vermek üzere almak", dutch: "Mag ik dit boek lenen?", english: "Can I borrow this book?", translation: "Bu kitabı ödünç alabilir miyim?", tip: "Sonra geri vermek üzere almak."),
        ]),
        Group(id: "library-3", title: "Ne zaman geri vereyim?", entries: [
            Entry(id: "how-long", tr: "ne kadar süre", nl: "hoe lang", en: "how long", face: "Süreyi sor", dutch: "Hoe lang mag ik het houden?", english: "How long can I keep it?", translation: "Ne kadar süre bende kalabilir?", tip: "Süreyi sor."),
            Entry(id: "two-weeks", tr: "iki hafta", nl: "twee weken", en: "two weeks", face: "On dört gün", dutch: "U mag het twee weken houden.", english: "You can keep it for two weeks.", translation: "İki hafta sizde kalabilir.", tip: "On dört gün."),
            Entry(id: "hand-in", tr: "geri vermek", nl: "inleveren", en: "to hand back", face: "Ödünç aldığını teslim etmek", dutch: "Waar kan ik het boek inleveren?", english: "Where can I hand the book back?", translation: "Kitabı nerede geri verebilirim?", tip: "Ödünç aldığını teslim etmek."),
        ]),
        Group(id: "recycle-1", title: "Hangi malzeme?", entries: [
            Entry(id: "paper-trash", tr: "kâğıt", nl: "het papier", en: "the paper", face: "Üzerine yazı yazılan malzeme", dutch: "Dit is papier.", english: "This is paper.", translation: "Bu kâğıt.", tip: "Üzerine yazı yazılan malzeme."),
            Entry(id: "plastic-trash", tr: "plastik", nl: "het plastic", en: "the plastic", face: "Birçok ambalajda kullanılan malzeme", dutch: "Dit is plastic.", english: "This is plastic.", translation: "Bu plastik.", tip: "Birçok ambalajda kullanılan malzeme."),
            Entry(id: "glass-trash", tr: "camdan yapılmış", nl: "van glas", en: "made of glass", face: "Kırılabilen saydam malzeme", dutch: "Dit is van glas.", english: "This is made of glass.", translation: "Bu camdan yapılmış.", tip: "Kırılabilen saydam malzeme."),
        ]),
        Group(id: "recycle-2", title: "Kutu ve şişeler", entries: [
            Entry(id: "bottle", tr: "şişe", nl: "de fles", en: "the bottle", face: "Dar ağızlı içecek kabı", dutch: "De fles is leeg.", english: "The bottle is empty.", translation: "Şişe boş.", tip: "Dar ağızlı içecek kabı."),
            Entry(id: "jar", tr: "kavanoz", nl: "de pot", en: "the jar", face: "Geniş ağızlı kapaklı kap", dutch: "De pot is van glas.", english: "The jar is made of glass.", translation: "Kavanoz camdan yapılmış.", tip: "Geniş ağızlı kapaklı kap."),
            Entry(id: "cardboard", tr: "karton", nl: "het karton", en: "cardboard", face: "Kalın ve sert kâğıt", dutch: "De doos is van karton.", english: "The box is made of cardboard.", translation: "Kutu kartondan yapılmış.", tip: "Kalın ve sert kâğıt."),
        ]),
        Group(id: "recycle-3", title: "Hangi kutuya?", entries: [
            Entry(id: "waste", tr: "atık", nl: "het afval", en: "waste", face: "Artık kullanılmayan malzemeler", dutch: "We scheiden het afval.", english: "We sort the waste.", translation: "Atıkları ayırıyoruz.", tip: "Artık kullanılmayan malzemeler."),
            Entry(id: "glass-bin", tr: "cam kumbarası", nl: "de glasbak", en: "the glass recycling bin", face: "Cam ambalajların toplandığı kutu", dutch: "Waar is de glasbak?", english: "Where is the glass recycling bin?", translation: "Cam kumbarası nerede?", tip: "Cam ambalajların toplandığı kutu."),
            Entry(id: "paper-bin", tr: "kâğıt kutusu", nl: "de papierbak", en: "the paper recycling bin", face: "Kâğıtların toplandığı kutu", dutch: "De krant gaat in de papierbak.", english: "The newspaper goes in the paper recycling bin.", translation: "Gazete kâğıt kutusuna gider.", tip: "Kâğıtların toplandığı kutu."),
        ]),
        Group(id: "haircut-1", title: "Saçımı kestireceğim", entries: [
            Entry(id: "hairdresser", tr: "kuaför", nl: "de kapper", en: "the hairdresser", face: "Saç kesen kişi", dutch: "Ik ga naar de kapper.", english: "I am going to the hairdresser.", translation: "Kuaföre gidiyorum.", tip: "Saç kesen kişi."),
            Entry(id: "hair-head", tr: "saç", nl: "het haar", en: "hair", face: "Başımızda uzar", dutch: "Mijn haar is lang.", english: "My hair is long.", translation: "Saçım uzun.", tip: "Başımızda uzar."),
            Entry(id: "shampoo", tr: "şampuan", nl: "de shampoo", en: "the shampoo", face: "Saç yıkamak için kullanılan ürün", dutch: "Deze shampoo ruikt lekker.", english: "This shampoo smells nice.", translation: "Bu şampuan güzel kokuyor.", tip: "Saç yıkamak için kullanılan ürün."),
        ]),
        Group(id: "haircut-2", title: "Ne kadar kısa?", entries: [
            Entry(id: "shorter", tr: "daha kısa", nl: "korter", en: "shorter", face: "Uzunluğu azaltmak için söyle", dutch: "Een beetje korter, graag.", english: "A little shorter, please.", translation: "Biraz daha kısa lütfen.", tip: "Uzunluğu azaltmak için söyle."),
            Entry(id: "ends-hair", tr: "saç uçları", nl: "de haarpunten", en: "the ends of the hair", face: "Saçın en son kısmı", dutch: "Alleen de punten, graag.", english: "Just the ends, please.", translation: "Sadece uçları lütfen.", tip: "Saçın en son kısmı."),
            Entry(id: "centimetre", tr: "santimetre", nl: "de centimeter", en: "the centimetre", face: "Küçük uzunluk ölçüsü", dutch: "Twee centimeter, graag.", english: "Two centimetres, please.", translation: "İki santimetre lütfen.", tip: "Küçük uzunluk ölçüsü."),
        ]),
        Group(id: "haircut-3", title: "Aynada bakalım", entries: [
            Entry(id: "mirror-hair", tr: "el aynası", nl: "de handspiegel", en: "the hand mirror", face: "Elde tutulan küçük ayna", dutch: "Mag ik de handspiegel?", english: "Can I have the hand mirror?", translation: "El aynasını alabilir miyim?", tip: "Elde tutulan küçük ayna."),
            Entry(id: "back-hair", tr: "arka taraf", nl: "de achterkant", en: "the back", face: "Başının arkada kalan kısmı", dutch: "Mag ik de achterkant zien?", english: "Can I see the back?", translation: "Arka tarafı görebilir miyim?", tip: "Başının arkada kalan kısmı."),
            Entry(id: "just-right", tr: "tam istediğim gibi", nl: "precies goed", en: "just right", face: "Sonucu beğendiğini belirt", dutch: "Zo is het precies goed.", english: "That is just right.", translation: "Böyle tam istediğim gibi.", tip: "Sonucu beğendiğini belirt."),
        ]),
        Group(id: "museum-1", title: "Giriş nerede?", entries: [
            Entry(id: "museum", tr: "müze", nl: "het museum", en: "the museum", face: "Eserlerin sergilendiği yer", dutch: "Het museum is vandaag open.", english: "The museum is open today.", translation: "Müze bugün açık.", tip: "Eserlerin sergilendiği yer."),
            Entry(id: "entrance", tr: "giriş", nl: "de ingang", en: "the entrance", face: "İçeri girilen yer", dutch: "Waar is de ingang?", english: "Where is the entrance?", translation: "Giriş nerede?", tip: "İçeri girilen yer."),
            Entry(id: "adult", tr: "yetişkin", nl: "de volwassene", en: "the adult", face: "Çocuk olmayan kişi", dutch: "Twee kaartjes voor volwassenen, graag.", english: "Two adult tickets, please.", translation: "İki yetişkin bileti lütfen.", tip: "Çocuk olmayan kişi."),
        ]),
        Group(id: "museum-2", title: "Sergiyi geziyoruz", entries: [
            Entry(id: "exhibition", tr: "sergi", nl: "de tentoonstelling", en: "the exhibition", face: "Birlikte gösterilen eserler", dutch: "Waar is de tentoonstelling?", english: "Where is the exhibition?", translation: "Sergi nerede?", tip: "Birlikte gösterilen eserler."),
            Entry(id: "painting", tr: "tablo", nl: "het schilderij", en: "the painting", face: "Boyayla yapılan resim", dutch: "Dit schilderij is mooi.", english: "This painting is beautiful.", translation: "Bu tablo güzel.", tip: "Boyayla yapılan resim."),
            Entry(id: "hall-art", tr: "salon", nl: "de zaal", en: "the hall", face: "Eserlerin bulunduğu büyük oda", dutch: "De bloemen zijn in zaal drie.", english: "The flowers are in hall three.", translation: "Çiçekler üç numaralı salonda.", tip: "Eserlerin bulunduğu büyük oda."),
        ]),
        Group(id: "museum-3", title: "Fotoğraf çekebilir miyim?", entries: [
            Entry(id: "allowed-photo", tr: "izin var mı", nl: "mag dat", en: "is that allowed", face: "Bir şey yapmadan önce izin iste", dutch: "Mag ik hier een foto maken?", english: "Can I take a photo here?", translation: "Burada fotoğraf çekebilir miyim?", tip: "Bir şey yapmadan önce izin iste."),
            Entry(id: "flash", tr: "flaş", nl: "de flits", en: "the flash", face: "Fotoğraf çekerken parlayan ışık", dutch: "Zonder flits, graag.", english: "No flash, please.", translation: "Flaşsız lütfen.", tip: "Fotoğraf çekerken parlayan ışık."),
            Entry(id: "exit", tr: "çıkış", nl: "de uitgang", en: "the exit", face: "Dışarı çıkılan yer", dutch: "De uitgang is daar.", english: "The exit is over there.", translation: "Çıkış şurada.", tip: "Dışarı çıkılan yer."),
        ]),
        Group(id: "picnic-1", title: "Nerede buluşalım?", entries: [
            Entry(id: "picnic", tr: "piknik", nl: "de picknick", en: "the picnic", face: "Açık havada birlikte yemek", dutch: "De picknick is morgen.", english: "The picnic is tomorrow.", translation: "Piknik yarın.", tip: "Açık havada birlikte yemek."),
            Entry(id: "park-green", tr: "park", nl: "het park", en: "the park", face: "Şehirde yeşil dinlenme alanı", dutch: "We gaan naar het park.", english: "We are going to the park.", translation: "Parka gidiyoruz.", tip: "Şehirde yeşil dinlenme alanı."),
            Entry(id: "meet-up", tr: "buluşmak", nl: "afspreken", en: "to meet up", face: "Bir yerde bir araya gelmek", dutch: "Waar spreken we af?", english: "Where shall we meet?", translation: "Nerede buluşalım?", tip: "Bir yerde bir araya gelmek."),
        ]),
        Group(id: "picnic-2", title: "Kim ne getirecek?", entries: [
            Entry(id: "bring-food", tr: "yanında getirmek", nl: "meenemen", en: "to bring along", face: "Gelirken bir şeyi de taşımak", dutch: "Wat neem je mee?", english: "What are you bringing?", translation: "Yanında ne getiriyorsun?", tip: "Gelirken bir şeyi de taşımak."),
            Entry(id: "sandwich", tr: "sandviç", nl: "de sandwich", en: "the sandwich", face: "İki dilim ekmek arasındaki yiyecek", dutch: "Ik neem sandwiches mee.", english: "I am bringing sandwiches.", translation: "Sandviç getiriyorum.", tip: "İki dilim ekmek arasındaki yiyecek."),
            Entry(id: "juice", tr: "meyve suyu", nl: "het vruchtensap", en: "the fruit juice", face: "Meyveden yapılan içecek", dutch: "Ik neem vruchtensap mee.", english: "I am bringing fruit juice.", translation: "Meyve suyu getiriyorum.", tip: "Meyveden yapılan içecek."),
        ]),
        Group(id: "picnic-3", title: "Gölge bir yer bulalım", entries: [
            Entry(id: "grass", tr: "çimen", nl: "het gras", en: "the grass", face: "Parkta yerde yetişen yeşillik", dutch: "Het gras is droog.", english: "The grass is dry.", translation: "Çimen kuru.", tip: "Parkta yerde yetişen yeşillik."),
            Entry(id: "shade", tr: "gölge", nl: "de schaduw", en: "the shade", face: "Güneşin doğrudan vurmadığı yer", dutch: "We zitten in de schaduw.", english: "We are sitting in the shade.", translation: "Gölgede oturuyoruz.", tip: "Güneşin doğrudan vurmadığı yer."),
            Entry(id: "basket", tr: "sepet", nl: "de mand", en: "the basket", face: "Yiyecekleri taşımak için saplı kap", dutch: "De appels zitten in de mand.", english: "The apples are in the basket.", translation: "Elmalar sepette.", tip: "Yiyecekleri taşımak için saplı kap."),
        ]),
    ]
    static let practicalGroups: [Group] = [
        Group(id: "cycle-1", title: "Lastiği kontrol edelim", entries: [
            Entry(id: "cycle-1-1", tr: "lastik", nl: "de band", en: "the tyre", face: "lastik", dutch: "Mijn band is lek.", english: "My tyre is flat.", translation: "Lastiğim patlak.", tip: "Lastiğim patlak."),
            Entry(id: "cycle-1-2", tr: "pompa", nl: "de pomp", en: "the pump", face: "pompa", dutch: "Heeft u een pomp?", english: "Do you have a pump?", translation: "Pompanız var mı?", tip: "Pompanız var mı?"),
            Entry(id: "cycle-1-3", tr: "hava", nl: "de lucht", en: "air", face: "hava", dutch: "Er zit geen lucht in.", english: "There is no air in it.", translation: "İçinde hava yok.", tip: "İçinde hava yok."),
        ]),
        Group(id: "cycle-2", title: "Tamir gerekiyor", entries: [
            Entry(id: "cycle-2-1", tr: "delik", nl: "het gat", en: "the hole", face: "delik", dutch: "Ik zie een klein gat.", english: "I see a small hole.", translation: "Küçük bir delik görüyorum.", tip: "Küçük bir delik görüyorum."),
            Entry(id: "cycle-2-2", tr: "iç lastik", nl: "de binnenband", en: "the inner tube", face: "iç lastik", dutch: "U hebt een nieuwe binnenband nodig.", english: "You need a new inner tube.", translation: "Yeni bir iç lastik gerekiyor.", tip: "Yeni bir iç lastik gerekiyor."),
            Entry(id: "cycle-2-3", tr: "fren", nl: "de rem", en: "the brake", face: "fren", dutch: "De rem werkt goed.", english: "The brake works well.", translation: "Fren iyi çalışıyor.", tip: "Fren iyi çalışıyor."),
        ]),
        Group(id: "cycle-3", title: "Bisikleti alalım", entries: [
            Entry(id: "cycle-3-1", tr: "hazır", nl: "klaar", en: "ready", face: "hazır", dutch: "Wanneer is mijn fiets klaar?", english: "When will my bike be ready?", translation: "Bisikletim ne zaman hazır olur?", tip: "Bisikletim ne zaman hazır olur?"),
            Entry(id: "cycle-3-2", tr: "öğlen", nl: "om twaalf uur", en: "at noon", face: "öğlen", dutch: "Om twaalf uur.", english: "At noon.", translation: "Öğlen saat on ikide.", tip: "Öğlen saat on ikide."),
            Entry(id: "cycle-3-3", tr: "teslim almak", nl: "ophalen", en: "to collect", face: "teslim almak", dutch: "Ik kom mijn fiets ophalen.", english: "I am here to collect my bike.", translation: "Bisikletimi almaya geldim.", tip: "Bisikletimi almaya geldim."),
        ]),
        Group(id: "florist-1", title: "Bir çiçek seçelim", entries: [
            Entry(id: "florist-1-1", tr: "çiçekçi", nl: "de bloemist", en: "the florist", face: "çiçekçi", dutch: "Ik ga naar de bloemist.", english: "I am going to the florist.", translation: "Çiçekçiye gidiyorum.", tip: "Çiçekçiye gidiyorum."),
            Entry(id: "florist-1-2", tr: "hediye", nl: "het cadeau", en: "the gift", face: "hediye", dutch: "Ik zoek een cadeau voor Filiz.", english: "I am looking for a gift for Filiz.", translation: "Filiz için bir hediye arıyorum.", tip: "Filiz için bir hediye arıyorum."),
            Entry(id: "florist-1-3", tr: "lale", nl: "de tulp", en: "the tulip", face: "lale", dutch: "Deze tulp is mooi.", english: "This tulip is beautiful.", translation: "Bu lale güzel.", tip: "Bu lale güzel."),
        ]),
        Group(id: "florist-2", title: "Bitkinin yeri", entries: [
            Entry(id: "florist-2-1", tr: "ışık", nl: "het licht", en: "light", face: "ışık", dutch: "Deze plant heeft veel licht nodig.", english: "This plant needs a lot of light.", translation: "Bu bitkinin çok ışığa ihtiyacı var.", tip: "Bu bitkinin çok ışığa ihtiyacı var."),
            Entry(id: "florist-2-2", tr: "bitki", nl: "de plant", en: "the plant", face: "bitki", dutch: "Mag de plant hier staan?", english: "Can the plant go here?", translation: "Bitki burada durabilir mi?", tip: "Bitki burada durabilir mi?"),
            Entry(id: "florist-2-3", tr: "pencere önü", nl: "de vensterbank", en: "the windowsill", face: "pencere önü", dutch: "Zet hem op de vensterbank.", english: "Put it on the windowsill.", translation: "Pencere önüne koy.", tip: "Pencere önüne koy."),
        ]),
        Group(id: "florist-3", title: "Hediye paketi", entries: [
            Entry(id: "florist-3-1", tr: "buket", nl: "het boeket", en: "the bouquet", face: "buket", dutch: "Ik wil graag een boeket.", english: "I would like a bouquet.", translation: "Bir buket istiyorum.", tip: "Bir buket istiyorum."),
            Entry(id: "florist-3-2", tr: "paketlemek", nl: "inpakken", en: "to wrap", face: "paketlemek", dutch: "Kunt u het inpakken?", english: "Can you wrap it?", translation: "Paketleyebilir misiniz?", tip: "Paketleyebilir misiniz?"),
            Entry(id: "florist-3-3", tr: "kurdele", nl: "het lint", en: "the ribbon", face: "kurdele", dutch: "Een groen lint, graag.", english: "A green ribbon, please.", translation: "Yeşil bir kurdele lütfen.", tip: "Yeşil bir kurdele lütfen."),
        ]),
        Group(id: "bakery-1", title: "Ekmek çeşitleri", entries: [
            Entry(id: "bakery-1-1", tr: "fırıncı", nl: "de bakker", en: "the baker", face: "fırıncı", dutch: "Ik ga naar de bakker.", english: "I am going to the bakery.", translation: "Fırına gidiyorum.", tip: "Fırına gidiyorum."),
            Entry(id: "bakery-1-2", tr: "tam buğday ekmeği", nl: "het volkorenbrood", en: "wholemeal bread", face: "tam buğday ekmeği", dutch: "Heeft u volkorenbrood?", english: "Do you have wholemeal bread?", translation: "Tam buğday ekmeğiniz var mı?", tip: "Tam buğday ekmeğiniz var mı?"),
            Entry(id: "bakery-1-3", tr: "beyaz ekmek", nl: "het witbrood", en: "white bread", face: "beyaz ekmek", dutch: "We hebben alleen witbrood.", english: "We only have white bread.", translation: "Sadece beyaz ekmeğimiz var.", tip: "Sadece beyaz ekmeğimiz var."),
        ]),
        Group(id: "bakery-2", title: "Dilimleyelim", entries: [
            Entry(id: "bakery-2-1", tr: "dilim", nl: "de snee", en: "the slice", face: "dilim", dutch: "Ik wil twee sneetjes brood.", english: "I want two slices of bread.", translation: "İki dilim ekmek istiyorum.", tip: "İki dilim ekmek istiyorum."),
            Entry(id: "bakery-2-2", tr: "dilimlenmiş", nl: "gesneden", en: "sliced", face: "dilimlenmiş", dutch: "Gesneden, graag.", english: "Sliced, please.", translation: "Dilimlenmiş olsun lütfen.", tip: "Dilimlenmiş olsun lütfen."),
            Entry(id: "bakery-2-3", tr: "yarım", nl: "een half", en: "half a", face: "yarım", dutch: "Een half brood, graag.", english: "Half a loaf, please.", translation: "Yarım ekmek lütfen.", tip: "Yarım ekmek lütfen."),
        ]),
        Group(id: "bakery-3", title: "Kahvaltı için", entries: [
            Entry(id: "bakery-3-1", tr: "kruvasan", nl: "de croissant", en: "the croissant", face: "kruvasan", dutch: "Ik wil ook een croissant.", english: "I would also like a croissant.", translation: "Bir de kruvasan istiyorum.", tip: "Bir de kruvasan istiyorum."),
            Entry(id: "bakery-3-2", tr: "taze", nl: "vers", en: "fresh", face: "taze", dutch: "Is het brood vers?", english: "Is the bread fresh?", translation: "Ekmek taze mi?", tip: "Ekmek taze mi?"),
            Entry(id: "bakery-3-3", tr: "kese", nl: "het zakje", en: "the small bag", face: "kese", dutch: "Alles in één zakje, graag.", english: "Everything in one bag, please.", translation: "Hepsi tek kese içinde olsun lütfen.", tip: "Hepsi tek kese içinde olsun lütfen."),
        ]),
        Group(id: "weigh-1", title: "Meyve seçelim", entries: [
            Entry(id: "weigh-1-1", tr: "tezgâh", nl: "de kraam", en: "the stall", face: "tezgâh", dutch: "Ik zie een fruitkraam.", english: "I see a fruit stall.", translation: "Bir meyve tezgâhı görüyorum.", tip: "Bir meyve tezgâhı görüyorum."),
            Entry(id: "weigh-1-2", tr: "olgun", nl: "rijp", en: "ripe", face: "olgun", dutch: "Zijn deze peren rijp?", english: "Are these pears ripe?", translation: "Bu armutlar olgun mu?", tip: "Bu armutlar olgun mu?"),
            Entry(id: "weigh-1-3", tr: "kilosu", nl: "per kilo", en: "per kilo", face: "kilosu", dutch: "Twee euro per kilo.", english: "Two euros per kilo.", translation: "Kilosu iki avro.", tip: "Kilosu iki avro."),
        ]),
        Group(id: "weigh-2", title: "Tartıda", entries: [
            Entry(id: "weigh-2-1", tr: "yarım kilo", nl: "een halve kilo", en: "half a kilo", face: "yarım kilo", dutch: "Een halve kilo peren, graag.", english: "Half a kilo of pears, please.", translation: "Yarım kilo armut lütfen.", tip: "Yarım kilo armut lütfen."),
            Entry(id: "weigh-2-2", tr: "tartı", nl: "de weegschaal", en: "the scales", face: "tartı", dutch: "De appels liggen op de weegschaal.", english: "The apples are on the scales.", translation: "Elmalar tartıda.", tip: "Elmalar tartıda."),
            Entry(id: "weigh-2-3", tr: "gram", nl: "de gram", en: "the gram", face: "gram", dutch: "Dat is vierhonderd gram.", english: "That is four hundred grams.", translation: "Bu dört yüz gram.", tip: "Bu dört yüz gram."),
        ]),
        Group(id: "weigh-3", title: "Toplamı soralım", entries: [
            Entry(id: "weigh-3-1", tr: "bir tane daha", nl: "nog eentje", en: "one more", face: "bir tane daha", dutch: "Nog eentje, graag.", english: "One more, please.", translation: "Bir tane daha lütfen.", tip: "Bir tane daha lütfen."),
            Entry(id: "weigh-3-2", tr: "toplamda", nl: "in totaal", en: "in total", face: "toplamda", dutch: "Hoeveel is dat in totaal?", english: "How much is that in total?", translation: "Toplamda ne kadar?", tip: "Toplamda ne kadar?"),
            Entry(id: "weigh-3-3", tr: "para üstü", nl: "het wisselgeld", en: "the change", face: "para üstü", dutch: "Hier is uw wisselgeld.", english: "Here is your change.", translation: "İşte para üstünüz.", tip: "İşte para üstünüz."),
        ]),
        Group(id: "tram-1", title: "Hat seçelim", entries: [
            Entry(id: "tram-1-1", tr: "tramvay", nl: "de tram", en: "the tram", face: "tramvay", dutch: "Welke tram gaat naar het strand?", english: "Which tram goes to the beach?", translation: "Hangi tramvay plaja gidiyor?", tip: "Hangi tramvay plaja gidiyor?"),
            Entry(id: "tram-1-2", tr: "hat", nl: "de lijn", en: "the line", face: "hat", dutch: "Neem lijn drie.", english: "Take line three.", translation: "Üç numaralı hatta bin.", tip: "Üç numaralı hatta bin."),
            Entry(id: "tram-1-3", tr: "yön", nl: "de richting", en: "the direction", face: "yön", dutch: "Is dit de goede richting?", english: "Is this the right direction?", translation: "Doğru yön bu mu?", tip: "Doğru yön bu mu?"),
        ]),
        Group(id: "tram-2", title: "Kartı okutalım", entries: [
            Entry(id: "tram-2-1", tr: "ulaşım kartı", nl: "de ov-chipkaart", en: "the travel card", face: "ulaşım kartı", dutch: "Ik heb een ov-chipkaart.", english: "I have a travel card.", translation: "Ulaşım kartım var.", tip: "Ulaşım kartım var."),
            Entry(id: "tram-2-2", tr: "girişte kart okutmak", nl: "inchecken", en: "to tap in", face: "girişte kart okutmak", dutch: "Waar kan ik inchecken?", english: "Where can I tap in?", translation: "Girişte kartımı nerede okutabilirim?", tip: "Girişte kartımı nerede okutabilirim?"),
            Entry(id: "tram-2-3", tr: "kart okuyucu", nl: "de kaartlezer", en: "the card reader", face: "kart okuyucu", dutch: "De kaartlezer is hier.", english: "The card reader is here.", translation: "Kart okuyucu burada.", tip: "Kart okuyucu burada."),
        ]),
        Group(id: "tram-3", title: "İneceğimiz durak", entries: [
            Entry(id: "tram-3-1", tr: "sonraki durak", nl: "de volgende halte", en: "the next stop", face: "sonraki durak", dutch: "Wat is de volgende halte?", english: "What is the next stop?", translation: "Sonraki durak neresi?", tip: "Sonraki durak neresi?"),
            Entry(id: "tram-3-2", tr: "plaj", nl: "het strand", en: "the beach", face: "plaj", dutch: "Hier is het strand.", english: "Here is the beach.", translation: "İşte plaj.", tip: "İşte plaj."),
            Entry(id: "tram-3-3", tr: "çıkışta kart okutmak", nl: "uitchecken bij het uitstappen", en: "to tap out", face: "çıkışta kart okutmak", dutch: "Vergeet niet uit te checken.", english: "Remember to tap out.", translation: "Çıkışta kartını okutmayı unutma.", tip: "Çıkışta kartını okutmayı unutma."),
        ]),
        Group(id: "pickup-1", title: "Reçetemi almaya geldim", entries: [
            Entry(id: "pickup-1-1", tr: "reçete", nl: "het recept", en: "the prescription", face: "reçete", dutch: "Ik heb een recept.", english: "I have a prescription.", translation: "Reçetem var.", tip: "Reçetem var."),
            Entry(id: "pickup-1-2", tr: "eczacı", nl: "de apotheker", en: "the pharmacist", face: "eczacı", dutch: "Kan ik de apotheker spreken?", english: "Can I speak to the pharmacist?", translation: "Eczacıyla konuşabilir miyim?", tip: "Eczacıyla konuşabilir miyim?"),
            Entry(id: "pickup-1-3", tr: "adıma", nl: "op mijn naam", en: "in my name", face: "adıma", dutch: "Het recept staat op mijn naam.", english: "The prescription is in my name.", translation: "Reçete benim adıma.", tip: "Reçete benim adıma."),
        ]),
        Group(id: "pickup-2", title: "Bilgileri doğrulayalım", entries: [
            Entry(id: "pickup-2-1", tr: "ad (ilk isim)", nl: "de voornaam", en: "the first name", face: "ad (ilk isim)", dutch: "Wat is uw voornaam?", english: "What is your first name?", translation: "Adınız nedir?", tip: "Adınız nedir?"),
            Entry(id: "pickup-2-2", tr: "doğru mu", nl: "klopt dat", en: "is that right", face: "doğru mu", dutch: "Klopt dat?", english: "Is that right?", translation: "Doğru mu?", tip: "Doğru mu?"),
            Entry(id: "pickup-2-3", tr: "aynı", nl: "dezelfde", en: "the same", face: "aynı", dutch: "We hebben dezelfde achternaam.", english: "We have the same surname.", translation: "Soyadımız aynı.", tip: "Soyadımız aynı."),
        ]),
        Group(id: "pickup-3", title: "Teslim zamanı", entries: [
            Entry(id: "pickup-3-1", tr: "hazır mı", nl: "is het klaar", en: "is it ready", face: "hazır mı", dutch: "Is het klaar?", english: "Is it ready?", translation: "Hazır mı?", tip: "Hazır mı?"),
            Entry(id: "pickup-3-2", tr: "birazdan", nl: "straks", en: "in a little while", face: "birazdan", dutch: "Kom straks terug.", english: "Come back in a little while.", translation: "Birazdan tekrar gel.", tip: "Birazdan tekrar gel."),
            Entry(id: "pickup-3-3", tr: "kapalı poşet", nl: "de gesloten zak", en: "the sealed bag", face: "kapalı poşet", dutch: "Hier is de gesloten zak.", english: "Here is the sealed bag.", translation: "İşte kapalı poşet.", tip: "İşte kapalı poşet."),
        ]),
        Group(id: "optics-1", title: "Çerçeve seçelim", entries: [
            Entry(id: "optics-1-1", tr: "gözlük", nl: "de bril", en: "the glasses", face: "gözlük", dutch: "Ik zoek een nieuwe bril.", english: "I need new glasses.", translation: "Yeni gözlük arıyorum.", tip: "Yeni gözlük arıyorum."),
            Entry(id: "optics-1-2", tr: "çerçeve", nl: "het montuur", en: "the frame", face: "çerçeve", dutch: "Dit montuur is blauw.", english: "This frame is blue.", translation: "Bu çerçeve mavi.", tip: "Bu çerçeve mavi."),
            Entry(id: "optics-1-3", tr: "yuvarlak", nl: "rond", en: "round", face: "yuvarlak", dutch: "Ik wil een ronde bril.", english: "I want round glasses.", translation: "Yuvarlak gözlük istiyorum.", tip: "Yuvarlak gözlük istiyorum."),
        ]),
        Group(id: "optics-2", title: "Deneyelim", entries: [
            Entry(id: "optics-2-1", tr: "hafif", nl: "licht van gewicht", en: "lightweight", face: "hafif", dutch: "Deze bril is licht.", english: "These glasses are light.", translation: "Bu gözlük hafif.", tip: "Bu gözlük hafif."),
            Entry(id: "optics-2-2", tr: "burun", nl: "de neus", en: "the nose", face: "burun", dutch: "Hij zit goed op mijn neus.", english: "It fits well on my nose.", translation: "Burnuma iyi oturuyor.", tip: "Burnuma iyi oturuyor."),
            Entry(id: "optics-2-3", tr: "geniş", nl: "breed", en: "wide", face: "geniş", dutch: "Dit montuur is te breed.", english: "This frame is too wide.", translation: "Bu çerçeve çok geniş.", tip: "Bu çerçeve çok geniş."),
        ]),
        Group(id: "optics-3", title: "Ne zaman alabilirim?", entries: [
            Entry(id: "optics-3-1", tr: "gözlükçü", nl: "de opticien", en: "the optician", face: "gözlükçü", dutch: "Ik bel de opticien.", english: "I am calling the optician.", translation: "Gözlükçüyü arıyorum.", tip: "Gözlükçüyü arıyorum."),
            Entry(id: "optics-3-2", tr: "gelecek hafta", nl: "volgende week", en: "next week", face: "gelecek hafta", dutch: "Uw bril is volgende week klaar.", english: "Your glasses will be ready next week.", translation: "Gözlüğünüz gelecek hafta hazır.", tip: "Gözlüğünüz gelecek hafta hazır."),
            Entry(id: "optics-3-3", tr: "cuma günü", nl: "op vrijdag", en: "on Friday", face: "cuma günü", dutch: "Ik kom op vrijdag.", english: "I will come on Friday.", translation: "Cuma günü geleceğim.", tip: "Cuma günü geleceğim."),
        ]),
        Group(id: "laundry-1", title: "Makine seçimi", entries: [
            Entry(id: "laundry-1-1", tr: "çamaşırhane", nl: "de wasserette", en: "the laundrette", face: "çamaşırhane", dutch: "Ik ben in de wasserette.", english: "I am at the laundrette.", translation: "Çamaşırhanedeyim.", tip: "Çamaşırhanedeyim."),
            Entry(id: "laundry-1-2", tr: "makine", nl: "de machine", en: "the machine", face: "makine", dutch: "Machine drie is vrij.", english: "Machine three is free.", translation: "Üç numaralı makine boş.", tip: "Üç numaralı makine boş."),
            Entry(id: "laundry-1-3", tr: "çamaşır", nl: "de was", en: "the laundry", face: "çamaşır", dutch: "Mijn was zit erin.", english: "My laundry is inside.", translation: "Çamaşırlarım içinde.", tip: "Çamaşırlarım içinde."),
        ]),
        Group(id: "laundry-2", title: "Programı başlatalım", entries: [
            Entry(id: "laundry-2-1", tr: "deterjan", nl: "het wasmiddel", en: "the detergent", face: "deterjan", dutch: "Waar is het wasmiddel?", english: "Where is the detergent?", translation: "Deterjan nerede?", tip: "Deterjan nerede?"),
            Entry(id: "laundry-2-2", tr: "program", nl: "het programma", en: "the programme", face: "program", dutch: "Kies het korte programma.", english: "Choose the short programme.", translation: "Kısa programı seç.", tip: "Kısa programı seç."),
            Entry(id: "laundry-2-3", tr: "derece", nl: "de graad", en: "the degree", face: "derece", dutch: "Ik was op dertig graden.", english: "I wash at thirty degrees.", translation: "Otuz derecede yıkıyorum.", tip: "Otuz derecede yıkıyorum."),
        ]),
        Group(id: "laundry-3", title: "Kurutma", entries: [
            Entry(id: "laundry-3-1", tr: "kurutma makinesi", nl: "de droger", en: "the dryer", face: "kurutma makinesi", dutch: "De droger is vrij.", english: "The dryer is free.", translation: "Kurutma makinesi boş.", tip: "Kurutma makinesi boş."),
            Entry(id: "laundry-3-2", tr: "kurutmak", nl: "drogen", en: "to dry", face: "kurutmak", dutch: "Ik droog mijn sokken.", english: "I am drying my socks.", translation: "Çoraplarımı kurutuyorum.", tip: "Çoraplarımı kurutuyorum."),
            Entry(id: "laundry-3-3", tr: "yirmi dakika", nl: "twintig minuten", en: "twenty minutes", face: "yirmi dakika", dutch: "Het duurt twintig minuten.", english: "It takes twenty minutes.", translation: "Yirmi dakika sürüyor.", tip: "Yirmi dakika sürüyor."),
        ]),
        Group(id: "vet-1", title: "Misket’i tanıtalım", entries: [
            Entry(id: "vet-1-1", tr: "veteriner", nl: "de dierenarts", en: "the vet", face: "veteriner", dutch: "We gaan naar de dierenarts.", english: "We are going to the vet.", translation: "Veterinere gidiyoruz.", tip: "Veterinere gidiyoruz."),
            Entry(id: "vet-1-2", tr: "evcil hayvan", nl: "het huisdier", en: "the pet", face: "evcil hayvan", dutch: "Misket is mijn huisdier.", english: "Misket is my pet.", translation: "Misket benim evcil hayvanım.", tip: "Misket benim evcil hayvanım."),
            Entry(id: "vet-1-3", tr: "üç yaşında", nl: "drie jaar oud", en: "three years old", face: "üç yaşında", dutch: "Misket is drie jaar oud.", english: "Misket is three years old.", translation: "Misket üç yaşında.", tip: "Misket üç yaşında."),
        ]),
        Group(id: "vet-2", title: "Neresi ağrıyor?", entries: [
            Entry(id: "vet-2-1", tr: "pati", nl: "de poot", en: "the paw", face: "pati", dutch: "De poot doet pijn.", english: "The paw hurts.", translation: "Patisi ağrıyor.", tip: "Patisi ağrıyor."),
            Entry(id: "vet-2-2", tr: "topallamak", nl: "mank lopen", en: "to limp", face: "topallamak", dutch: "Mijn kat loopt mank.", english: "My cat is limping.", translation: "Kedim topallıyor.", tip: "Kedim topallıyor."),
            Entry(id: "vet-2-3", tr: "kuyruk", nl: "de staart", en: "the tail", face: "kuyruk", dutch: "De staart is lang.", english: "The tail is long.", translation: "Kuyruğu uzun.", tip: "Kuyruğu uzun."),
        ]),
        Group(id: "vet-3", title: "Kontrole gelelim", entries: [
            Entry(id: "vet-3-1", tr: "kontrol", nl: "de controle", en: "the check-up", face: "kontrol", dutch: "Wanneer is de controle?", english: "When is the check-up?", translation: "Kontrol ne zaman?", tip: "Kontrol ne zaman?"),
            Entry(id: "vet-3-2", tr: "geri gelmek", nl: "terugkomen", en: "to come back", face: "geri gelmek", dutch: "Kom maandag terug.", english: "Come back on Monday.", translation: "Pazartesi geri gel.", tip: "Pazartesi geri gel."),
            Entry(id: "vet-3-3", tr: "taşıma çantası", nl: "de reismand", en: "the pet carrier", face: "taşıma çantası", dutch: "Misket zit in de reismand.", english: "Misket is in the pet carrier.", translation: "Misket taşıma çantasında.", tip: "Misket taşıma çantasında."),
        ]),
        Group(id: "cinema-1", title: "Seans seçimi", entries: [
            Entry(id: "cinema-1-1", tr: "sinema", nl: "de bioscoop", en: "the cinema", face: "sinema", dutch: "We gaan naar de bioscoop.", english: "We are going to the cinema.", translation: "Sinemaya gidiyoruz.", tip: "Sinemaya gidiyoruz."),
            Entry(id: "cinema-1-2", tr: "film", nl: "de film", en: "the film", face: "film", dutch: "De film begint om acht uur.", english: "The film starts at eight.", translation: "Film saat sekizde başlıyor.", tip: "Film saat sekizde başlıyor."),
            Entry(id: "cinema-1-3", tr: "seans", nl: "de voorstelling", en: "the screening", face: "seans", dutch: "Is er een eerdere voorstelling?", english: "Is there an earlier screening?", translation: "Daha erken seans var mı?", tip: "Daha erken seans var mı?"),
        ]),
        Group(id: "cinema-2", title: "Koltuk seçimi", entries: [
            Entry(id: "cinema-2-1", tr: "sıra (koltuk)", nl: "de rij", en: "the row", face: "sıra (koltuk)", dutch: "We zitten op rij vier.", english: "We are in row four.", translation: "Dördüncü sıradayız.", tip: "Dördüncü sıradayız."),
            Entry(id: "cinema-2-2", tr: "yan yana", nl: "naast elkaar", en: "side by side", face: "yan yana", dutch: "We zitten naast elkaar.", english: "We are sitting side by side.", translation: "Yan yana oturuyoruz.", tip: "Yan yana oturuyoruz."),
            Entry(id: "cinema-2-3", tr: "ortada", nl: "in het midden", en: "in the middle", face: "ortada", dutch: "Twee plaatsen in het midden, graag.", english: "Two seats in the middle, please.", translation: "Ortada iki yer lütfen.", tip: "Ortada iki yer lütfen."),
        ]),
        Group(id: "cinema-3", title: "Altyazı var mı?", entries: [
            Entry(id: "cinema-3-1", tr: "altyazı", nl: "de ondertiteling", en: "the subtitles", face: "altyazı", dutch: "Heeft de film ondertiteling?", english: "Does the film have subtitles?", translation: "Filmde altyazı var mı?", tip: "Filmde altyazı var mı?"),
            Entry(id: "cinema-3-2", tr: "Türkçe", nl: "het Turks", en: "Turkish", face: "Türkçe", dutch: "Ik spreek Turks.", english: "I speak Turkish.", translation: "Türkçe konuşuyorum.", tip: "Türkçe konuşuyorum."),
            Entry(id: "cinema-3-3", tr: "ses", nl: "het geluid", en: "the sound", face: "ses", dutch: "Het geluid is goed.", english: "The sound is good.", translation: "Ses iyi.", tip: "Ses iyi."),
        ]),
        Group(id: "party-1", title: "Davet edelim", entries: [
            Entry(id: "party-1-1", tr: "parti", nl: "het feest", en: "the party", face: "parti", dutch: "Mijn feest is op zaterdag.", english: "My party is on Saturday.", translation: "Partim cumartesi günü.", tip: "Partim cumartesi günü."),
            Entry(id: "party-1-2", tr: "davet", nl: "de uitnodiging", en: "the invitation", face: "davet", dutch: "Bedankt voor de uitnodiging.", english: "Thank you for the invitation.", translation: "Davet için teşekkürler.", tip: "Davet için teşekkürler."),
            Entry(id: "party-1-3", tr: "gelir misin", nl: "kom je", en: "will you come", face: "gelir misin", dutch: "Kom je ook?", english: "Will you come too?", translation: "Sen de gelir misin?", tip: "Sen de gelir misin?"),
        ]),
        Group(id: "party-2", title: "Cevap verelim", entries: [
            Entry(id: "party-2-1", tr: "seve seve", nl: "met plezier", en: "with pleasure", face: "seve seve", dutch: "Ja, met plezier!", english: "Yes, with pleasure!", translation: "Evet, seve seve!", tip: "Evet, seve seve!"),
            Entry(id: "party-2-2", tr: "ne yazık ki", nl: "helaas", en: "unfortunately", face: "ne yazık ki", dutch: "Helaas kan ik niet komen.", english: "Unfortunately I cannot come.", translation: "Ne yazık ki gelemiyorum.", tip: "Ne yazık ki gelemiyorum."),
            Entry(id: "party-2-3", tr: "belki", nl: "misschien", en: "maybe", face: "belki", dutch: "Misschien kom ik later.", english: "Maybe I will come later.", translation: "Belki sonra gelirim.", tip: "Belki sonra gelirim."),
        ]),
        Group(id: "party-3", title: "Sürpriz hazırlığı", entries: [
            Entry(id: "party-3-1", tr: "pasta", nl: "de taart", en: "the cake", face: "pasta", dutch: "Ik maak een taart.", english: "I am making a cake.", translation: "Pasta yapıyorum.", tip: "Pasta yapıyorum."),
            Entry(id: "party-3-2", tr: "mum", nl: "de kaars", en: "the candle", face: "mum", dutch: "Waar zijn de kaarsen?", english: "Where are the candles?", translation: "Mumlar nerede?", tip: "Mumlar nerede?"),
            Entry(id: "party-3-3", tr: "iyi ki doğdun", nl: "gefeliciteerd met je verjaardag", en: "happy birthday", face: "iyi ki doğdun", dutch: "Gefeliciteerd met je verjaardag!", english: "Happy birthday!", translation: "İyi ki doğdun!", tip: "İyi ki doğdun!"),
        ]),
        Group(id: "pool-1", title: "Havuz saatleri", entries: [
            Entry(id: "pool-1-1", tr: "yüzme havuzu", nl: "het zwembad", en: "the swimming pool", face: "yüzme havuzu", dutch: "Het zwembad is open.", english: "The swimming pool is open.", translation: "Yüzme havuzu açık.", tip: "Yüzme havuzu açık."),
            Entry(id: "pool-1-2", tr: "açılış saati", nl: "de openingstijd", en: "the opening time", face: "açılış saati", dutch: "We gaan om negen uur open.", english: "We open at nine.", translation: "Saat dokuzda açıyoruz.", tip: "Saat dokuzda açıyoruz."),
            Entry(id: "pool-1-3", tr: "kapanış saati", nl: "de sluitingstijd", en: "the closing time", face: "kapanış saati", dutch: "We sluiten om zes uur.", english: "We close at six.", translation: "Saat altıda kapatıyoruz.", tip: "Saat altıda kapatıyoruz."),
        ]),
        Group(id: "pool-2", title: "Dolabım nerede?", entries: [
            Entry(id: "pool-2-1", tr: "kilitli dolap", nl: "het kluisje", en: "the locker", face: "kilitli dolap", dutch: "Mijn kluisje is hier.", english: "My locker is here.", translation: "Dolabım burada.", tip: "Dolabım burada."),
            Entry(id: "pool-2-2", tr: "soyunma odası", nl: "de kleedkamer", en: "the changing room", face: "soyunma odası", dutch: "Waar is de kleedkamer?", english: "Where is the changing room?", translation: "Soyunma odası nerede?", tip: "Soyunma odası nerede?"),
            Entry(id: "pool-2-3", tr: "bileklik", nl: "het polsbandje", en: "the wristband", face: "bileklik", dutch: "Hier is uw polsbandje.", english: "Here is your wristband.", translation: "İşte bilekliğiniz.", tip: "İşte bilekliğiniz."),
        ]),
        Group(id: "pool-3", title: "Havlu kiralayalım", entries: [
            Entry(id: "pool-3-1", tr: "kiralamak", nl: "huren", en: "to rent", face: "kiralamak", dutch: "Kan ik een handdoek huren?", english: "Can I rent a towel?", translation: "Havlu kiralayabilir miyim?", tip: "Havlu kiralayabilir miyim?"),
            Entry(id: "pool-3-2", tr: "unuttum", nl: "ik ben het vergeten", en: "I forgot it", face: "unuttum", dutch: "Ik ben het vergeten.", english: "I forgot it.", translation: "Unuttum.", tip: "Unuttum."),
            Entry(id: "pool-3-3", tr: "duş", nl: "de douche", en: "the shower", face: "duş", dutch: "De douche is daar.", english: "The shower is over there.", translation: "Duş şurada.", tip: "Duş şurada."),
        ]),
        Group(id: "patterns-1", title: "İyelik · Kimin?", entries: [
            Entry(id: "patterns-1-1", tr: "benim çantam", nl: "mijn tas", en: "my bag", face: "benim çantam", dutch: "Dit is mijn tas.", english: "This is my bag.", translation: "Bu benim çantam.", tip: "İyelik sözcüğü isimden önce gelir."),
            Entry(id: "patterns-1-2", tr: "senin anahtarın", nl: "jouw sleutel", en: "your key", face: "senin anahtarın", dutch: "Is dit jouw sleutel?", english: "Is this your key?", translation: "Bu senin anahtarın mı?", tip: "Anahtarın kime ait olduğunu sor."),
            Entry(id: "patterns-1-3", tr: "bizim evimiz", nl: "ons huis", en: "our house", face: "bizim evimiz", dutch: "Dit is ons huis.", english: "This is our house.", translation: "Bu bizim evimiz.", tip: "Hollandacada het huis ile ons kullanılır."),
        ]),
        Group(id: "patterns-2", title: "Soru · Nerede ve ne zaman?", entries: [
            Entry(id: "patterns-2-1", tr: "çantam nerede", nl: "waar is mijn tas", en: "where is my bag", face: "çantam nerede", dutch: "Waar is mijn tas?", english: "Where is my bag?", translation: "Çantam nerede?", tip: "Yer sorarken soru sözcüğünü başa getir."),
            Entry(id: "patterns-2-2", tr: "ne zaman geliyorsun", nl: "wanneer kom je", en: "when are you coming", face: "ne zaman geliyorsun", dutch: "Wanneer kom je?", english: "When are you coming?", translation: "Ne zaman geliyorsun?", tip: "Zaman sorarken önce soru sözcüğü gelir."),
            Entry(id: "patterns-2-3", tr: "çay ister misin", nl: "wil je thee", en: "do you want tea", face: "çay ister misin", dutch: "Wil je thee?", english: "Do you want tea?", translation: "Çay ister misin?", tip: "İngilizcede do ile başla. Hollandacada fiili başa al."),
        ]),
        Group(id: "patterns-3", title: "Olumsuzluk · Yok ve değil", entries: [
            Entry(id: "patterns-3-1", tr: "çantam yok", nl: "ik heb geen tas", en: "I do not have a bag", face: "çantam yok", dutch: "Ik heb geen tas.", english: "I do not have a bag.", translation: "Çantam yok.", tip: "Hollandacada belirsiz ismi geen ile olumsuz yap."),
            Entry(id: "patterns-3-2", tr: "evde değil", nl: "niet thuis", en: "not at home", face: "evde değil", dutch: "John is niet thuis.", english: "John is not at home.", translation: "John evde değil.", tip: "Yer bildiren ifadenin önüne olumsuzluk gelir."),
            Entry(id: "patterns-3-3", tr: "kahve içmiyorum", nl: "ik drink geen koffie", en: "I do not drink coffee", face: "kahve içmiyorum", dutch: "Ik drink geen koffie.", english: "I do not drink coffee.", translation: "Kahve içmiyorum.", tip: "İngilizcede do not sonrasında fiilin yalın biçimi gelir."),
        ]),
        Group(id: "patterns-4", title: "Yer · Nerede?", entries: [
            Entry(id: "patterns-4-1", tr: "masanın altında", nl: "onder de tafel", en: "under the table", face: "masanın altında", dutch: "De tas ligt onder de tafel.", english: "The bag is under the table.", translation: "Çanta masanın altında.", tip: "Önce konumu, sonra nesneyi söyle."),
            Entry(id: "patterns-4-2", tr: "kapının yanında", nl: "naast de deur", en: "beside the door", face: "kapının yanında", dutch: "Ik sta naast de deur.", english: "I am standing beside the door.", translation: "Kapının yanında duruyorum.", tip: "Yanında anlamı veren sözcük kapıdan önce gelir."),
            Entry(id: "patterns-4-3", tr: "çantanın içinde", nl: "in de tas", en: "in the bag", face: "çantanın içinde", dutch: "De sleutel zit in de tas.", english: "The key is in the bag.", translation: "Anahtar çantanın içinde.", tip: "İçinde anlamı için iki dilde de in kullan."),
        ]),
        Group(id: "patterns-5", title: "Sözcük sırası · Önce zaman", entries: [
            Entry(id: "patterns-5-1", tr: "bugün çalışıyorum", nl: "vandaag werk ik", en: "today I work", face: "bugün çalışıyorum", dutch: "Vandaag werk ik thuis.", english: "Today I work at home.", translation: "Bugün evde çalışıyorum.", tip: "Zaman başta ise Hollandacada fiil ikinci yerde, İngilizcede özne fiilden önce kalır."),
            Entry(id: "patterns-5-2", tr: "yarın geliyorum", nl: "morgen kom ik", en: "tomorrow I am coming", face: "yarın geliyorum", dutch: "Morgen kom ik terug.", english: "Tomorrow I am coming back.", translation: "Yarın geri geliyorum.", tip: "Hollandacada morgen sonrasında kom, ardından ik gelir."),
            Entry(id: "patterns-5-3", tr: "şimdi gidiyoruz", nl: "nu gaan we", en: "now we are going", face: "şimdi gidiyoruz", dutch: "Nu gaan we naar huis.", english: "Now we are going home.", translation: "Şimdi eve gidiyoruz.", tip: "İki dilde özne ile fiilin sırasını karşılaştır."),
        ]),
    ] + practiceGroups

    // Stable lesson and card IDs are saved in learner progress.
    private static func exchange(_ id: String, _ title: String, _ lines: [(String, String, String)]) -> Group {
        Group(id: id, title: title, entries: lines.enumerated().map { index, line in
            let (nl, en, tr) = line
            return Entry(id: id + "-" + String(index + 1), tr: tr, nl: nl, en: en, face: tr,
                         dutch: nl, english: en, translation: tr, tip: title + " · Bu ifadeyi konuşmadaki yeriyle hatırla.")
        })
    }

    static let practiceGroups: [Group] = [
        exchange("extra-school-work-1", "Sınıfı bulma", [
            ("Waar is lokaal drie?", "Where is classroom three?", "Üç numaralı sınıf nerede?"),
            ("Boven, naast de trap.", "Upstairs, next to the stairs.", "Üst katta, merdivenin yanında."),
            ("De les begint zo.", "Class starts soon.", "Ders birazdan başlıyor."),
        ]),
        exchange("extra-school-work-2", "Kalem isteme", [
            ("Mijn pen is leeg.", "My pen has run out.", "Kalemimin mürekkebi bitti."),
            ("Mag ik je potlood lenen?", "Can I borrow your pencil?", "Kurşun kalemini ödünç alabilir miyim?"),
            ("Hier is je potlood terug.", "Here's your pencil back.", "İşte kalemin, geri veriyorum."),
        ]),
        exchange("extra-school-work-3", "İş saatleri", [
            ("Ik werk op maandag.", "I work on Mondays.", "Pazartesileri çalışıyorum."),
            ("Hoe laat begin je?", "What time do you start?", "Saat kaçta başlıyorsun?"),
            ("Mijn dienst begint om acht uur.", "My shift starts at eight.", "Vardiyam sekizde başlıyor."),
        ]),
        exchange("extra-school-work-4", "Molada", [
            ("Het is pauze.", "It's break time.", "Mola zamanı."),
            ("Ga je mee naar de kantine?", "Are you coming to the canteen?", "Kantine geliyor musun?"),
            ("Ik ben zo terug.", "I'll be right back.", "Hemen döneceğim."),
        ]),
        exchange("extra-clothes-1", "Renk seçimi", [
            ("Heeft u deze in het blauw?", "Do you have this in blue?", "Bunun mavisi var mı?"),
            ("Ik draag graag groen.", "I like wearing green.", "Yeşil giymeyi seviyorum."),
            ("Die kleur staat je goed.", "That colour suits you.", "O renk sana yakışıyor."),
        ]),
        exchange("extra-clothes-2", "Kumaşlar", [
            ("Is dit katoen?", "Is this cotton?", "Bu pamuk mu?"),
            ("De trui is van wol.", "The jumper is made of wool.", "Kazak yünden yapılmış."),
            ("De stof is zacht.", "The fabric is soft.", "Kumaş yumuşak."),
        ]),
        exchange("extra-clothes-3", "Kalıp ve boy", [
            ("De mouwen zijn te lang.", "The sleeves are too long.", "Kolları çok uzun."),
            ("Deze broek zit strak.", "These trousers are tight.", "Bu pantolon dar geliyor."),
            ("De rok past goed.", "The skirt fits well.", "Etek tam oluyor."),
        ]),
        exchange("extra-clothes-4", "İndirimde", [
            ("Is deze jas in de aanbieding?", "Is this coat on sale?", "Bu mont indirimde mi?"),
            ("Hij kost nu minder.", "It costs less now.", "Şimdi daha ucuz."),
            ("Ik neem alleen de jas.", "I'll just take the coat.", "Yalnızca montu alacağım."),
        ]),
        exchange("extra-rail-1", "Bilet türleri", [
            ("Een enkeltje naar Delft, graag.", "A single to Delft, please.", "Delft'e tek yön lütfen."),
            ("Wilt u een retourtje?", "Would you like a return ticket?", "Gidiş dönüş bileti ister misiniz?"),
            ("Ik kom vanavond terug.", "I'm coming back tonight.", "Bu akşam dönüyorum."),
        ]),
        exchange("extra-rail-2", "Aktarma", [
            ("Rijdt deze trein direct naar Utrecht?", "Does this train go straight to Utrecht?", "Bu tren doğrudan Utrecht'e mi gidiyor?"),
            ("U moet overstappen.", "You need to change trains.", "Aktarma yapmanız gerekiyor."),
            ("Waar stap ik over?", "Where do I change trains?", "Nerede aktarma yapacağım?"),
        ]),
        exchange("extra-rail-3", "Gecikme", [
            ("De trein is te laat.", "The train is late.", "Tren gecikti."),
            ("Hoeveel minuten vertraging?", "How many minutes late?", "Kaç dakika gecikme var?"),
            ("We wachten nog even.", "We'll wait a little longer.", "Biraz daha bekleyeceğiz."),
        ]),
        exchange("extra-rail-4", "Trende yer bulma", [
            ("Is deze plaats vrij?", "Is this seat free?", "Bu koltuk boş mu?"),
            ("Hier zit al iemand.", "Someone is sitting here.", "Burada biri oturuyor."),
            ("Daar is nog plek.", "There's still room over there.", "Şurada hâlâ yer var."),
        ]),
        exchange("extra-orchids-1", "Hava tahmini", [
            ("Morgen wordt het warm.", "It'll be warm tomorrow.", "Yarın hava sıcak olacak."),
            ("Komt er regen?", "Is it going to rain?", "Yağmur yağacak mı?"),
            ("Het blijft droog.", "It'll stay dry.", "Hava yağışsız kalacak."),
        ]),
        exchange("extra-orchids-2", "Işık ve gölge", [
            ("De zon schijnt fel.", "The sun is shining brightly.", "Güneş parlak parlıyor."),
            ("Zet de pot in de schaduw.", "Put the pot in the shade.", "Saksıyı gölgeye koy."),
            ("Hier is genoeg licht.", "There's enough light here.", "Burada yeterince ışık var."),
        ]),
        exchange("extra-orchids-3", "Sulama", [
            ("De aarde is droog.", "The soil is dry.", "Toprak kuru."),
            ("Waar is de gieter?", "Where's the watering can?", "Sulama kabı nerede?"),
            ("Ik geef de planten water.", "I'm watering the plants.", "Bitkileri suluyorum."),
        ]),
        exchange("extra-orchids-4", "Yeni çiçekler", [
            ("Ik zie een knop.", "I can see a bud.", "Bir tomurcuk görüyorum."),
            ("Mijn orchidee bloeit.", "My orchid is blooming.", "Orkidem çiçek açıyor."),
            ("Wat een mooie bloem!", "What a beautiful flower!", "Ne güzel bir çiçek!"),
        ]),
        exchange("extra-housing-1", "Arızayı anlatma", [
            ("De kraan lekt.", "The tap is leaking.", "Musluk sızdırıyor."),
            ("De vloer is nat.", "The floor is wet.", "Zemin ıslak."),
            ("Ik bel de verhuurder.", "I'll call the landlord.", "Ev sahibini arayacağım."),
        ]),
        exchange("extra-housing-2", "Isınma", [
            ("De verwarming werkt niet.", "The heating isn't working.", "Kalorifer çalışmıyor."),
            ("Het is koud binnen.", "It's cold inside.", "İçerisi soğuk."),
            ("Heeft u een extra deken?", "Do you have a spare blanket?", "Fazladan battaniyeniz var mı?"),
        ]),
        exchange("extra-housing-3", "Usta bekleme", [
            ("Wanneer komt de monteur?", "When is the repair person coming?", "Tamirci ne zaman geliyor?"),
            ("Ik ben thuis tot twaalf uur.", "I'm home until twelve.", "On ikiye kadar evdeyim."),
            ("Bel eerst even.", "Call me first, please.", "Önce beni ara lütfen."),
        ]),
        exchange("extra-housing-4", "Tamirden sonra", [
            ("Is alles nu klaar?", "Is everything ready now?", "Şimdi her şey hazır mı?"),
            ("De deur gaat weer dicht.", "The door closes again.", "Kapı yine kapanıyor."),
            ("Bedankt voor de reparatie.", "Thanks for the repair.", "Tamir için teşekkürler."),
        ]),
        exchange("extra-post-1", "Zarf hazırlama", [
            ("Ik heb een envelop nodig.", "I need an envelope.", "Bir zarfa ihtiyacım var."),
            ("Schrijf het adres hier.", "Write the address here.", "Adresi buraya yaz."),
            ("Vergeet de postcode niet.", "Don't forget the postcode.", "Posta kodunu unutma."),
        ]),
        exchange("extra-post-2", "Yurt dışına gönderme", [
            ("Deze brief gaat naar Turkije.", "This letter is going to Turkey.", "Bu mektup Türkiye'ye gidiyor."),
            ("Hoeveel postzegels heb ik nodig?", "How many stamps do I need?", "Kaç pula ihtiyacım var?"),
            ("Eén postzegel is genoeg.", "One stamp is enough.", "Bir pul yeterli."),
        ]),
        exchange("extra-post-3", "Teslimat zamanı", [
            ("Wanneer komt mijn pakket?", "When will my parcel arrive?", "Paketim ne zaman gelecek?"),
            ("De bezorger komt vanmiddag.", "The courier is coming this afternoon.", "Kurye bugün öğleden sonra geliyor."),
            ("Ik ben dan niet thuis.", "I won't be home then.", "O sırada evde olmayacağım."),
        ]),
        exchange("extra-post-4", "Paketi alma", [
            ("Ik kom een pakket ophalen.", "I'm here to collect a parcel.", "Paket almaya geldim."),
            ("Heeft u de code bij u?", "Do you have the code with you?", "Kod yanınızda mı?"),
            ("De code staat op mijn telefoon.", "The code is on my phone.", "Kod telefonumda."),
        ]),
        exchange("extra-dining-1", "Masa ayırtma", [
            ("Ik wil graag reserveren.", "I'd like to book a table.", "Masa ayırtmak istiyorum."),
            ("Voor welke avond?", "For which evening?", "Hangi akşam için?"),
            ("Voor vrijdag om zeven uur.", "For Friday at seven.", "Cuma saat yedi için."),
        ]),
        exchange("extra-dining-2", "Menüyü anlama", [
            ("Wat is de soep van de dag?", "What's the soup of the day?", "Günün çorbası ne?"),
            ("Vandaag hebben we tomatensoep.", "We have tomato soup today.", "Bugün domates çorbamız var."),
            ("Zit er brood bij?", "Does it come with bread?", "Yanında ekmek var mı?"),
        ]),
        exchange("extra-dining-3", "İçecek seçimi", [
            ("Wilt u iets drinken?", "Would you like something to drink?", "Bir şey içmek ister misiniz?"),
            ("Water zonder prik, graag.", "Still water, please.", "Gazsız su lütfen."),
            ("Mag ik nog een glas?", "Can I have another glass?", "Bir bardak daha alabilir miyim?"),
        ]),
        exchange("extra-dining-4", "Özel istekler", [
            ("Ik eet geen vlees.", "I don't eat meat.", "Et yemiyorum."),
            ("Kan het zonder ui?", "Can I have it without onion?", "Soğansız olabilir mi?"),
            ("De saus apart, graag.", "The sauce on the side, please.", "Sos ayrı olsun lütfen."),
        ]),
        exchange("extra-dining-5", "Siparişte sorun", [
            ("Ik heb vis besteld.", "I ordered fish.", "Balık sipariş ettim."),
            ("Dit is niet mijn gerecht.", "This isn't my dish.", "Bu benim yemeğim değil."),
            ("Ik breng u de vis.", "I'll bring you the fish.", "Size balığı getireceğim."),
        ]),
        exchange("extra-booking-1", "Uygun saat", [
            ("Heeft u morgen tijd?", "Do you have time tomorrow?", "Yarın vaktiniz var mı?"),
            ("De ochtend is vol.", "The morning is fully booked.", "Sabah saatleri dolu."),
            ("Na de lunch kan ik.", "I'm free after lunch.", "Öğle yemeğinden sonra müsaitim."),
        ]),
        exchange("extra-booking-2", "Gün değiştirme", [
            ("Maandag lukt niet.", "Monday doesn't work for me.", "Pazartesi bana uymuyor."),
            ("Kan het op dinsdag?", "Can we do Tuesday?", "Salı olabilir mi?"),
            ("Dinsdag is prima.", "Tuesday is fine.", "Salı uygun."),
        ]),
        exchange("extra-booking-3", "Gecikeceğini söyleme", [
            ("Ik sta in de file.", "I'm stuck in traffic.", "Trafikte kaldım."),
            ("Ik kom tien minuten later.", "I'll be ten minutes late.", "On dakika geç geleceğim."),
            ("Dat is geen probleem.", "That's no problem.", "Sorun değil."),
        ]),
        exchange("extra-booking-4", "Randevuyu doğrulama", [
            ("Klopt de datum?", "Is the date correct?", "Tarih doğru mu?"),
            ("Ik stuur u een bericht.", "I'll send you a message.", "Size bir mesaj göndereceğim."),
            ("Tot morgenmiddag!", "See you tomorrow afternoon!", "Yarın öğleden sonra görüşürüz!"),
        ]),
        exchange("extra-neighbourhood-1", "Yeni komşu", [
            ("Wij zijn hier nieuw.", "We're new here.", "Burada yeniyiz."),
            ("Wij wonen boven.", "We live upstairs.", "Üst katta oturuyoruz."),
            ("Welkom in de straat!", "Welcome to the neighbourhood!", "Mahalleye hoş geldiniz!"),
        ]),
        exchange("extra-neighbourhood-2", "Yakındaki yerler", [
            ("Is er een park in de buurt?", "Is there a park nearby?", "Yakında park var mı?"),
            ("Achter de school.", "Behind the school.", "Okulun arkasında."),
            ("Ik wandel daar vaak.", "I often walk there.", "Orada sık sık yürürüm."),
        ]),
        exchange("extra-neighbourhood-3", "Komşuya rica", [
            ("Wij gaan op vakantie.", "We're going on holiday.", "Tatile çıkıyoruz."),
            ("Kun je de planten water geven?", "Can you water the plants?", "Bitkileri sulayabilir misin?"),
            ("Ik geef je de sleutel.", "I'll give you the key.", "Anahtarı sana vereceğim."),
        ]),
        exchange("extra-neighbourhood-4", "Kahveye davet", [
            ("Kom je koffie drinken?", "Would you like to come over for coffee?", "Kahve içmeye gelir misin?"),
            ("Vanavond ben ik vrij.", "I'm free this evening.", "Bu akşam boşum."),
            ("Ik neem koekjes mee.", "I'll bring biscuits.", "Kurabiye getireceğim."),
        ]),
        exchange("extra-lost-1", "Eşyayı tarif etme", [
            ("Mijn tas is donkerblauw.", "My bag is dark blue.", "Çantam lacivert."),
            ("Er zit een ster op.", "There's a star on it.", "Üzerinde bir yıldız var."),
            ("Hij heeft twee vakken.", "It has two pockets.", "İki gözü var."),
        ]),
        exchange("extra-lost-2", "En son nerede?", [
            ("Waar was je net?", "Where were you just now?", "Az önce neredeydin?"),
            ("Ik zat op een bankje.", "I was sitting on a bench.", "Bir bankta oturuyordum."),
            ("Mijn tas lag naast me.", "My bag was next to me.", "Çantam yanımdaydı."),
        ]),
        exchange("extra-lost-3", "Kayıp eşya bürosu", [
            ("Heeft iemand een tas gevonden?", "Has anyone found a bag?", "Bir çanta bulan oldu mu?"),
            ("Kijk bij de balie.", "Check at the desk.", "Danışmaya bak."),
            ("Laat uw nummer achter.", "Leave your number.", "Numaranızı bırakın."),
        ]),
        exchange("extra-lost-4", "Eşyayı tanıma", [
            ("Is deze tas van u?", "Is this your bag?", "Bu çanta sizin mi?"),
            ("Mijn naam staat erin.", "My name is inside.", "İçinde adım yazıyor."),
            ("Gelukkig, dat is mijn tas!", "What a relief, that's my bag!", "Neyse ki bu benim çantam!"),
        ]),
        exchange("extra-returns-1", "İade nedeni", [
            ("Deze jurk is te klein.", "This dress is too small.", "Bu elbise çok küçük."),
            ("Ik wil hem terugbrengen.", "I'd like to return it.", "Onu iade etmek istiyorum."),
            ("Heeft u de bon nog?", "Do you still have the receipt?", "Fiş hâlâ sizde mi?"),
        ]),
        exchange("extra-returns-2", "Kusurlu ürün", [
            ("Er zit een gat in.", "There's a hole in it.", "Üzerinde bir delik var."),
            ("De rits is kapot.", "The zip is broken.", "Fermuar bozuk."),
            ("Kijk, hier aan de zijkant.", "Look, here on the side.", "Bakın, burada yanda."),
        ]),
        exchange("extra-returns-3", "Başka beden", [
            ("Mag ik een maat groter?", "Can I try the next size up?", "Bir büyük beden deneyebilir miyim?"),
            ("Die maat is er niet meer.", "That size is sold out.", "O beden kalmadı."),
            ("En in een andere kleur?", "What about another colour?", "Peki başka bir renkte?"),
        ]),
        exchange("extra-returns-4", "Para iadesi", [
            ("Krijg ik mijn geld terug?", "Can I get a refund?", "Paramı geri alabilir miyim?"),
            ("Hoe heeft u betaald?", "How did you pay?", "Nasıl ödediniz?"),
            ("Met mijn bankpas.", "With my debit card.", "Banka kartımla."),
        ]),
        exchange("extra-municipal-1", "Sıra alma", [
            ("Ik heb een afspraak bij de gemeente.", "I have an appointment at the town hall.", "Belediyede randevum var."),
            ("Neem een nummer.", "Take a number.", "Sıra numarası alın."),
            ("U bent aan de beurt.", "It's your turn.", "Sıra sizde."),
        ]),
        exchange("extra-municipal-2", "Kişisel bilgiler", [
            ("Wat is uw achternaam?", "What's your surname?", "Soyadınız nedir?"),
            ("Kunt u dat spellen?", "Can you spell that?", "Harf harf söyler misiniz?"),
            ("Hier is mijn paspoort.", "Here's my passport.", "İşte pasaportum."),
        ]),
        exchange("extra-municipal-3", "Adres değişikliği", [
            ("Ik ben verhuisd.", "I've moved house.", "Taşındım."),
            ("Dit is mijn nieuwe adres.", "This is my new address.", "Bu benim yeni adresim."),
            ("Mijn huisnummer is acht.", "My house number is eight.", "Kapı numaram sekiz."),
        ]),
        exchange("extra-municipal-4", "Formu bitirme", [
            ("Moet ik hier tekenen?", "Do I need to sign here?", "Burayı imzalamam gerekiyor mu?"),
            ("Zet de datum erbij.", "Add the date.", "Tarihi de ekleyin."),
            ("Mag ik een kopie?", "May I have a copy?", "Bir kopya alabilir miyim?"),
        ]),
        exchange("extra-payment-1", "Kasada tutar", [
            ("Hoeveel is het samen?", "How much is it altogether?", "Hepsi ne kadar?"),
            ("Dat is twaalf euro.", "That's twelve euros.", "On iki avro tutuyor."),
            ("De prijs klopt niet.", "The price is wrong.", "Fiyat yanlış."),
        ]),
        exchange("extra-payment-2", "Kartla işlem", [
            ("Kan ik contactloos betalen?", "Can I pay contactless?", "Temassız ödeyebilir miyim?"),
            ("Houd de pas hier.", "Hold your card here.", "Kartınızı burada tutun."),
            ("Wacht op de piep.", "Wait for the beep.", "Bip sesini bekleyin."),
        ]),
        exchange("extra-payment-3", "Ödeme olmadığında", [
            ("De betaling is mislukt.", "The payment failed.", "Ödeme başarısız oldu."),
            ("Mag ik het nog eens proberen?", "Can I try again?", "Tekrar deneyebilir miyim?"),
            ("Ik heb een andere pas.", "I have another card.", "Başka bir kartım var."),
        ]),
        exchange("extra-payment-4", "Fiş ve para üstü", [
            ("Wilt u de bon?", "Would you like the receipt?", "Fiş ister misiniz?"),
            ("Ik betaal liever contant.", "I'd rather pay in cash.", "Nakit ödemeyi tercih ederim."),
            ("Hier is uw wisselgeld.", "Here's your change.", "İşte para üstünüz."),
        ]),
        exchange("extra-digital-1", "Telefon görüşmesi", [
            ("Kun je me horen?", "Can you hear me?", "Beni duyabiliyor musun?"),
            ("De verbinding is slecht.", "The connection is bad.", "Bağlantı kötü."),
            ("Ik bel je straks terug.", "I'll call you back later.", "Seni birazdan geri arayacağım."),
        ]),
        exchange("extra-digital-2", "Mesaj ve fotoğraf", [
            ("Stuur je me een foto?", "Can you send me a photo?", "Bana bir fotoğraf gönderir misin?"),
            ("Ik zie je bericht.", "I can see your message.", "Mesajını görüyorum."),
            ("De foto is mooi.", "The photo is lovely.", "Fotoğraf güzel."),
        ]),
        exchange("extra-digital-3", "Şarj ve pil", [
            ("Mijn batterij is bijna leeg.", "My battery is nearly flat.", "Şarjım bitmek üzere."),
            ("Heb je een oplader?", "Do you have a charger?", "Şarj aletin var mı?"),
            ("Daar is een stopcontact.", "There's a socket over there.", "Şurada priz var."),
        ]),
        exchange("extra-digital-4", "Ekranda gezinme", [
            ("Open de app.", "Open the app.", "Uygulamayı aç."),
            ("Tik op de foto.", "Tap the photo.", "Fotoğrafa dokun."),
            ("Ga terug naar het menu.", "Go back to the menu.", "Menüye geri dön."),
        ]),
        exchange("extra-hotel-1", "Oda tercihi", [
            ("Ik zoek een rustige kamer.", "I'd like a quiet room.", "Sessiz bir oda istiyorum."),
            ("Met twee bedden, graag.", "With two beds, please.", "İki yataklı olsun lütfen."),
            ("Is er een balkon?", "Is there a balcony?", "Balkon var mı?"),
        ]),
        exchange("extra-hotel-2", "Odaya çıkma", [
            ("Uw kamer is boven.", "Your room is upstairs.", "Odanız üst katta."),
            ("Waar is de lift?", "Where's the lift?", "Asansör nerede?"),
            ("Aan het eind van de gang.", "At the end of the corridor.", "Koridorun sonunda."),
        ]),
        exchange("extra-hotel-3", "Kahvaltı", [
            ("Is het ontbijt inbegrepen?", "Is breakfast included?", "Kahvaltı dahil mi?"),
            ("Vanaf zeven uur.", "From seven o'clock.", "Saat yediden itibaren."),
            ("We eten beneden.", "We eat downstairs.", "Alt katta yemek yiyoruz."),
        ]),
        exchange("extra-hotel-4", "Çıkış günü", [
            ("Hoe laat moet ik uitchecken?", "What time do I need to check out?", "Saat kaçta çıkış yapmam gerekiyor?"),
            ("Mag mijn koffer hier blijven?", "Can I leave my suitcase here?", "Bavulumu burada bırakabilir miyim?"),
            ("Ik haal hem later op.", "I'll pick it up later.", "Onu daha sonra alacağım."),
        ]),
        exchange("extra-airport-1", "Uçuş bilgisi", [
            ("Waar is het vertrekbord?", "Where's the departures board?", "Gidiş panosu nerede?"),
            ("Ik vlieg naar Londen.", "I'm flying to London.", "Londra'ya uçuyorum."),
            ("Onze vlucht is op tijd.", "Our flight is on time.", "Uçağımız zamanında."),
        ]),
        exchange("extra-airport-2", "Bagaj teslimi", [
            ("Ik heb één koffer.", "I have one suitcase.", "Bir bavulum var."),
            ("Zet hem op de band.", "Put it on the belt.", "Onu banda koyun."),
            ("Dit is mijn handbagage.", "This is my hand luggage.", "Bu benim el bagajım."),
        ]),
        exchange("extra-airport-3", "Kapıyı bulma", [
            ("Welke gate hebben we?", "Which gate do we need?", "Hangi kapıya gitmeliyiz?"),
            ("De gate is veranderd.", "The gate has changed.", "Kapı değişti."),
            ("Volg de borden.", "Follow the signs.", "Tabelaları takip edin."),
        ]),
        exchange("extra-airport-4", "Varışta", [
            ("Waar zijn de koffers?", "Where are the suitcases?", "Bavullar nerede?"),
            ("Bij band vijf.", "At carousel five.", "Beş numaralı bantta."),
            ("Daar komt mijn koffer.", "Here comes my suitcase.", "İşte bavulum geliyor."),
        ]),
        exchange("extra-library-1", "Üyelik", [
            ("Ik wil lid worden.", "I'd like to join.", "Üye olmak istiyorum."),
            ("Wat kost een pas?", "How much is a library card?", "Kütüphane kartı ne kadar?"),
            ("Dit is mijn eerste bezoek.", "This is my first visit.", "Bu ilk ziyaretim."),
        ]),
        exchange("extra-library-2", "Kitap arama", [
            ("Ik zoek een makkelijk boek.", "I'm looking for an easy book.", "Kolay bir kitap arıyorum."),
            ("Waar staan de woordenboeken?", "Where are the dictionaries?", "Sözlükler nerede?"),
            ("Op de onderste plank.", "On the bottom shelf.", "En alt rafta."),
        ]),
        exchange("extra-library-3", "Sessiz alan", [
            ("Mag ik hier lezen?", "Can I read here?", "Burada okuyabilir miyim?"),
            ("Hier is het stil.", "It's quiet here.", "Burası sessiz."),
            ("Mijn telefoon staat uit.", "My phone is off.", "Telefonum kapalı."),
        ]),
        exchange("extra-library-4", "Süre uzatma", [
            ("Wanneer moet het boek terug?", "When is the book due back?", "Kitabı ne zaman geri vermeliyim?"),
            ("Kan ik het langer houden?", "Can I keep it longer?", "Daha uzun süre tutabilir miyim?"),
            ("Nog een week mag.", "One more week is fine.", "Bir hafta daha olabilir."),
        ]),
        exchange("extra-recycle-1", "Kâğıt ve karton", [
            ("Deze doos is van karton.", "This box is made of cardboard.", "Bu kutu kartondan yapılmış."),
            ("Maak de doos plat.", "Flatten the box.", "Kutuyu düzleştir."),
            ("Waar kan het papier in?", "Where does the paper go?", "Kâğıt nereye atılır?"),
        ]),
        exchange("extra-recycle-2", "Cam şişeler", [
            ("De fles is leeg.", "The bottle is empty.", "Şişe boş."),
            ("Waar is de glasbak?", "Where's the glass recycling bin?", "Cam kumbarası nerede?"),
            ("Ik neem de potten ook mee.", "I'll take the jars too.", "Kavanozları da götüreceğim."),
        ]),
        exchange("extra-recycle-3", "Şişe iadesi", [
            ("Zit er statiegeld op?", "Is there a deposit on it?", "Bunda depozito var mı?"),
            ("De automaat is vol.", "The machine is full.", "Makine dolu."),
            ("Ik krijg een bonnetje.", "I get a voucher.", "Bir fiş alıyorum."),
        ]),
        exchange("extra-recycle-4", "Çöp toplama günü", [
            ("Wanneer komt de vuilniswagen?", "When does the bin lorry come?", "Çöp kamyonu ne zaman geliyor?"),
            ("Morgen is het donderdag.", "Tomorrow is Thursday.", "Yarın perşembe."),
            ("Zet de bak buiten.", "Put the bin outside.", "Çöp kutusunu dışarı çıkar."),
        ]),
        exchange("extra-haircut-1", "Salona giriş", [
            ("Heeft u vandaag nog plek?", "Do you have a slot today?", "Bugün boş yeriniz var mı?"),
            ("Ik kan even wachten.", "I can wait a bit.", "Biraz bekleyebilirim."),
            ("Gaat u maar zitten.", "Please take a seat.", "Buyurun oturun."),
        ]),
        exchange("extra-haircut-2", "Uzunluğu anlatma", [
            ("Alleen de puntjes, graag.", "Just a trim, please.", "Sadece uçlarından lütfen."),
            ("Niet te kort.", "Not too short.", "Çok kısa olmasın."),
            ("Zo is het lang genoeg.", "That's long enough.", "Bu uzunluk yeterli."),
        ]),
        exchange("extra-haircut-3", "Yıkama ve kurutma", [
            ("Wilt u uw haar laten wassen?", "Would you like a hair wash?", "Saçınızı yıkatalım mı?"),
            ("Het water is te warm.", "The water is too warm.", "Su çok sıcak."),
            ("Kunt u mijn haar föhnen?", "Can you blow-dry my hair?", "Saçıma fön çekebilir misiniz?"),
        ]),
        exchange("extra-haircut-4", "Aynada kontrol", [
            ("Mag ik de achterkant zien?", "Can I see the back?", "Arkayı görebilir miyim?"),
            ("Links iets korter, graag.", "A little shorter on the left, please.", "Sol taraf biraz daha kısa olsun lütfen."),
            ("Ik vind het mooi zo.", "I like it like this.", "Böyle beğendim."),
        ]),
        exchange("extra-museum-1", "Giriş saatleri", [
            ("Is het museum vandaag open?", "Is the museum open today?", "Müze bugün açık mı?"),
            ("We sluiten om vijf uur.", "We close at five.", "Saat beşte kapatıyoruz."),
            ("We hebben nog een uur.", "We've got an hour left.", "Bir saatimiz kaldı."),
        ]),
        exchange("extra-museum-2", "Sergi bulma", [
            ("Waar is de tentoonstelling?", "Where's the exhibition?", "Sergi nerede?"),
            ("In de grote zaal.", "In the main hall.", "Büyük salonda."),
            ("De ingang is links.", "The entrance is on the left.", "Giriş solda."),
        ]),
        exchange("extra-museum-3", "Eser hakkında", [
            ("Wie is de schilder?", "Who is the painter?", "Ressam kim?"),
            ("Ik zie een boot.", "I can see a boat.", "Bir tekne görüyorum."),
            ("De kleuren zijn prachtig.", "The colours are beautiful.", "Renkler harika."),
        ]),
        exchange("extra-museum-4", "Ziyaret kuralları", [
            ("Mag ik foto's maken?", "Can I take photos?", "Fotoğraf çekebilir miyim?"),
            ("Zonder flits, graag.", "No flash, please.", "Flaşsız lütfen."),
            ("Laat uw tas hier.", "Leave your bag here.", "Çantanızı burada bırakın."),
        ]),
        exchange("extra-picnic-1", "Yer seçimi", [
            ("Zullen we bij het meer zitten?", "Shall we sit by the lake?", "Göl kenarında oturalım mı?"),
            ("Het gras is nog nat.", "The grass is still wet.", "Çimenler hâlâ ıslak."),
            ("Daar staat een picknicktafel.", "There's a picnic table over there.", "Şurada piknik masası var."),
        ]),
        exchange("extra-picnic-2", "Sepeti hazırlama", [
            ("Ik pak de mand.", "I'll get the basket.", "Sepeti alacağım."),
            ("Hebben we genoeg bekers?", "Do we have enough cups?", "Yeterince bardağımız var mı?"),
            ("Neem ook servetten mee.", "Bring napkins too.", "Peçete de getir."),
        ]),
        exchange("extra-picnic-3", "Yiyecek paylaşma", [
            ("Wil je een stukje kaas?", "Would you like some cheese?", "Bir parça peynir ister misin?"),
            ("Ik deel de appel.", "I'll split the apple.", "Elmayı böleceğim."),
            ("Er is nog brood over.", "There's some bread left.", "Biraz ekmek kaldı."),
        ]),
        exchange("extra-picnic-4", "Toparlanma", [
            ("Het begint te regenen.", "It's starting to rain.", "Yağmur yağmaya başlıyor."),
            ("Vouw de deken op.", "Fold the blanket.", "Örtüyü katla."),
            ("We nemen alles mee naar huis.", "We'll take everything home.", "Her şeyi eve götüreceğiz."),
        ]),
        exchange("extra-cycle-1", "Fren kontrolü", [
            ("Mijn rem piept.", "My brake squeaks.", "Frenim ötüyor."),
            ("Welke rem?", "Which brake?", "Hangi fren?"),
            ("De voorrem.", "The front brake.", "Ön fren."),
        ]),
        exchange("extra-cycle-2", "Işıklar", [
            ("Het is al donker.", "It's already dark.", "Hava karardı bile."),
            ("Mijn achterlicht is kapot.", "My rear light is broken.", "Arka lambam bozuk."),
            ("Heeft u batterijen?", "Do you have batteries?", "Piliniz var mı?"),
        ]),
        exchange("extra-cycle-3", "Sele ayarı", [
            ("Het zadel is te hoog.", "The saddle is too high.", "Sele çok yüksek."),
            ("Kan het lager?", "Can it go lower?", "Daha aşağı inebilir mi?"),
            ("Zo zit ik goed.", "I'm comfortable like this.", "Böyle rahat oturuyorum."),
        ]),
        exchange("extra-cycle-4", "Tamir süresi", [
            ("Wanneer is mijn fiets klaar?", "When will my bike be ready?", "Bisikletim ne zaman hazır olur?"),
            ("Na de lunch.", "After lunch.", "Öğle yemeğinden sonra."),
            ("Ik kom om twee uur terug.", "I'll come back at two.", "Saat ikide dönerim."),
        ]),
        exchange("extra-florist-1", "Kime alıyoruz?", [
            ("Voor wie zijn de bloemen?", "Who are the flowers for?", "Çiçekler kimin için?"),
            ("Voor mijn tante.", "For my aunt.", "Teyzem için."),
            ("Ze houdt van tulpen.", "She likes tulips.", "Laleleri sever."),
        ]),
        exchange("extra-florist-2", "Renk seçimi", [
            ("Heeft u witte rozen?", "Do you have white roses?", "Beyaz gülünüz var mı?"),
            ("Alleen roze rozen.", "Only pink roses.", "Sadece pembe gül var."),
            ("Dan neem ik er vijf.", "Then I'll take five.", "O zaman beş tane alayım."),
        ]),
        exchange("extra-florist-3", "Saksı", [
            ("Deze pot is klein.", "This pot is small.", "Bu saksı küçük."),
            ("Past de orchidee erin?", "Does the orchid fit in it?", "Orkide buna sığar mı?"),
            ("Neem de blauwe pot.", "Take the blue pot.", "Mavi saksıyı al."),
        ]),
        exchange("extra-florist-4", "Çiçek kartı", [
            ("Wilt u een kaartje erbij?", "Would you like a card with it?", "Yanına bir kart ister misiniz?"),
            ("Schrijf maar lieve oma.", "Just write dear Grandma.", "Sevgili büyükanne yazın yeter."),
            ("Hier is een pen.", "Here's a pen.", "İşte bir kalem."),
        ]),
        exchange("extra-bakery-1", "Taze ekmek", [
            ("Ruik je het brood?", "Can you smell the bread?", "Ekmeğin kokusunu alıyor musun?"),
            ("Het komt uit de oven.", "It's fresh from the oven.", "Fırından yeni çıktı."),
            ("Het is nog warm.", "It's still warm.", "Hâlâ sıcak."),
        ]),
        exchange("extra-bakery-2", "Dilimler", [
            ("Wilt u het gesneden?", "Would you like it sliced?", "Dilimlenmiş ister misiniz?"),
            ("Graag dunne sneetjes.", "Thin slices, please.", "İnce dilimler lütfen."),
            ("De helft is genoeg.", "Half is enough.", "Yarısı yeter."),
        ]),
        exchange("extra-bakery-3", "Tatlı seçimi", [
            ("Wat zit hierin?", "What's in this?", "Bunun içinde ne var?"),
            ("Appel en kaneel.", "Apple and cinnamon.", "Elma ve tarçın."),
            ("Dat ruikt lekker.", "That smells good.", "Nefis kokuyor."),
        ]),
        exchange("extra-bakery-4", "Pazar sabahı", [
            ("Bent u zondag open?", "Are you open on Sunday?", "Pazar günü açık mısınız?"),
            ("Tot twaalf uur.", "Until twelve.", "Saat on ikiye kadar."),
            ("Bewaar twee broodjes voor mij.", "Save two rolls for me.", "Bana iki küçük ekmek ayırın."),
        ]),
        exchange("extra-weigh-1", "Meyve seçimi", [
            ("Zijn deze peren rijp?", "Are these pears ripe?", "Bu armutlar olgun mu?"),
            ("De gele zijn zacht.", "The yellow ones are soft.", "Sarı olanlar yumuşak."),
            ("Ik neem de groene.", "I'll take the green ones.", "Yeşil olanları alayım."),
        ]),
        exchange("extra-weigh-2", "Biraz daha", [
            ("Mag het iets meer zijn?", "Is a little more OK?", "Biraz fazla olabilir mi?"),
            ("Nog één tomaat graag.", "One more tomato, please.", "Bir domates daha lütfen."),
            ("Zo is het precies een kilo.", "That's exactly one kilo.", "Böyle tam bir kilo oldu."),
        ]),
        exchange("extra-weigh-3", "Pazar çantası", [
            ("Ik heb zelf een tas.", "I have my own bag.", "Kendi çantam var."),
            ("De aardappels onderin graag.", "Potatoes at the bottom, please.", "Patatesler en alta lütfen."),
            ("Leg de aardbeien bovenop.", "Put the strawberries on top.", "Çilekleri üste koy."),
        ]),
        exchange("extra-weigh-4", "Fiyat karşılaştırma", [
            ("Hoeveel kost een kilo kersen?", "How much is a kilo of cherries?", "Kirazın kilosu ne kadar?"),
            ("Vandaag vier euro.", "Four euros today.", "Bugün dört avro."),
            ("Dan graag een halve kilo.", "Then half a kilo, please.", "O zaman yarım kilo lütfen."),
        ]),
        exchange("extra-tram-1", "Doğru yön", [
            ("Gaat deze bus naar het park?", "Does this bus go to the park?", "Bu otobüs parka gidiyor mu?"),
            ("Nee, de andere kant op.", "No, the other way.", "Hayır, ters yöne gidiyor."),
            ("Neem lijn acht.", "Take line eight.", "Sekiz numaralı hatta bin."),
        ]),
        exchange("extra-tram-2", "Durak sayma", [
            ("Hoeveel haltes nog?", "How many more stops?", "Kaç durak kaldı?"),
            ("Nog drie haltes.", "Three more stops.", "Üç durak daha."),
            ("Ik druk op de knop.", "I'll press the button.", "Düğmeye basacağım."),
        ]),
        exchange("extra-tram-3", "Yer verme", [
            ("Wilt u hier zitten?", "Would you like to sit here?", "Buraya oturmak ister misiniz?"),
            ("Ik stap zo uit.", "I'm getting off soon.", "Birazdan iniyorum."),
            ("Wat aardig van u!", "That's very kind of you!", "Çok naziksiniz!"),
        ]),
        exchange("extra-tram-4", "Aktarma", [
            ("Waar moet ik overstappen?", "Where do I change?", "Nerede aktarma yapmalıyım?"),
            ("Bij de markt.", "At the market.", "Pazarın orada."),
            ("Daar neem ik de tram.", "I'll take the tram there.", "Oradan tramvaya bineceğim."),
        ]),
        exchange("extra-pickup-1", "Sıra alma", [
            ("Trek hier een nummer.", "Take a number here.", "Buradan sıra numarası al."),
            ("Ik heb nummer twintig.", "I've got number twenty.", "Numaram yirmi."),
            ("Kijk op het scherm.", "Look at the screen.", "Ekrana bak."),
        ]),
        exchange("extra-pickup-2", "Kimlik gösterme", [
            ("Heeft u uw pasje bij u?", "Do you have your card with you?", "Kartınız yanınızda mı?"),
            ("Het zit in mijn jas.", "It's in my coat.", "Montumun içinde."),
            ("Hier is mijn pasje.", "Here's my card.", "İşte kartım."),
        ]),
        exchange("extra-pickup-3", "Hazır bildirimi", [
            ("Ik heb een bericht gekregen.", "I got a message.", "Bir mesaj aldım."),
            ("Uw bestelling is binnen.", "Your order has arrived.", "Siparişiniz geldi."),
            ("Kan ik die nu ophalen?", "Can I collect it now?", "Şimdi teslim alabilir miyim?"),
        ]),
        exchange("extra-pickup-4", "Teslim yeri", [
            ("Waar is de afhaalbalie?", "Where is the collection desk?", "Teslim bankosu nerede?"),
            ("Achter de glazen deur.", "Behind the glass door.", "Cam kapının arkasında."),
            ("Ik zie de balie nu.", "I can see the desk now.", "Şimdi bankoyu görüyorum."),
        ]),
        exchange("extra-optics-1", "Çerçeve biçimi", [
            ("Ik zoek een ronde bril.", "I'm looking for round glasses.", "Yuvarlak gözlük arıyorum."),
            ("Probeer dit montuur.", "Try this frame.", "Bu çerçeveyi dene."),
            ("Het is heel licht.", "It's very light.", "Çok hafif."),
        ]),
        exchange("extra-optics-2", "Ayna", [
            ("Mag ik in de spiegel kijken?", "Can I look in the mirror?", "Aynaya bakabilir miyim?"),
            ("De spiegel hangt links.", "The mirror is on the left.", "Ayna solda asılı."),
            ("Deze kleur staat me goed.", "This colour suits me.", "Bu renk bana yakışıyor."),
        ]),
        exchange("extra-optics-3", "Gözlük ayarı", [
            ("Mijn bril zakt af.", "My glasses slip down.", "Gözlüğüm kayıyor."),
            ("Ik maak hem wat strakker.", "I'll tighten it a little.", "Biraz sıkılaştırayım."),
            ("Nu blijft hij zitten.", "Now it stays in place.", "Şimdi yerinde duruyor."),
        ]),
        exchange("extra-optics-4", "Kılıf seçimi", [
            ("Heeft u een brillenkoker?", "Do you have a glasses case?", "Gözlük kılıfınız var mı?"),
            ("Er zit een doekje in.", "There's a cloth inside.", "İçinde bir bez var."),
            ("De koker past in mijn tas.", "The case fits in my bag.", "Kılıf çantama sığıyor."),
        ]),
        exchange("extra-laundry-1", "Renkleri ayırma", [
            ("Waar is de witte was?", "Where's the white laundry?", "Beyaz çamaşırlar nerede?"),
            ("In de grote mand.", "In the big basket.", "Büyük sepette."),
            ("Die sok is rood!", "That sock is red!", "O çorap kırmızı!"),
        ]),
        exchange("extra-laundry-2", "Makine seçimi", [
            ("Is deze machine vrij?", "Is this machine free?", "Bu makine boş mu?"),
            ("Er zit nog was in.", "There's still laundry inside.", "İçinde hâlâ çamaşır var."),
            ("Nummer zes is vrij.", "Number six is available.", "Altı numara boş."),
        ]),
        exchange("extra-laundry-3", "Kalan süre", [
            ("Hoe lang duurt het programma?", "How long is the cycle?", "Program ne kadar sürüyor?"),
            ("Nog tien minuten.", "Ten minutes left.", "On dakika kaldı."),
            ("Ik wacht op de bank.", "I'll wait on the sofa.", "Kanepede bekleyeceğim."),
        ]),
        exchange("extra-laundry-4", "Katlama", [
            ("Zijn de handdoeken droog?", "Are the towels dry?", "Havlular kuru mu?"),
            ("Deze is nog nat.", "This one is still wet.", "Bu hâlâ ıslak."),
            ("Ik vouw de andere op.", "I'll fold the others.", "Diğerlerini katlayacağım."),
        ]),
        exchange("extra-vet-1", "Taşıma çantası", [
            ("Waar is Misket?", "Where's Misket?", "Misket nerede?"),
            ("Ze zit onder het bed.", "She's under the bed.", "Yatağın altında."),
            ("De reismand staat klaar.", "The carrier is ready.", "Taşıma çantası hazır."),
        ]),
        exchange("extra-vet-2", "Kayıt", [
            ("Hoe oud is uw kat?", "How old is your cat?", "Kediniz kaç yaşında?"),
            ("Ze is drie jaar oud.", "She's three years old.", "Üç yaşında."),
            ("Ze heet Misket.", "Her name is Misket.", "Adı Misket."),
        ]),
        exchange("extra-vet-3", "Bekleme odası", [
            ("Er is hier een hond.", "There's a dog here.", "Burada bir köpek var."),
            ("Misket is een beetje bang.", "Misket is a little scared.", "Misket biraz korkuyor."),
            ("We wachten buiten.", "We'll wait outside.", "Dışarıda bekleyeceğiz."),
        ]),
        exchange("extra-vet-4", "Tartıda", [
            ("Misket staat op de weegschaal.", "Misket is on the scales.", "Misket tartının üzerinde."),
            ("Hoeveel weegt ze?", "How much does she weigh?", "Kaç kilo geliyor?"),
            ("Bijna vier kilo.", "Almost four kilos.", "Neredeyse dört kilo."),
        ]),
        exchange("extra-cinema-1", "Film seçimi", [
            ("Welke film wil je zien?", "Which film do you want to see?", "Hangi filmi görmek istiyorsun?"),
            ("Ik wil graag lachen.", "I want to laugh.", "Gülmek istiyorum."),
            ("Dan kiezen we een komedie.", "Then let's choose a comedy.", "O zaman komedi seçelim."),
        ]),
        exchange("extra-cinema-2", "Altyazı", [
            ("In welke taal is de film?", "What language is the film in?", "Film hangi dilde?"),
            ("De film is in het Frans.", "The film is in French.", "Film Fransızca."),
            ("Er is Turkse ondertiteling.", "There are Turkish subtitles.", "Türkçe altyazı var."),
        ]),
        exchange("extra-cinema-3", "Koltuk arama", [
            ("Op welke rij zitten we?", "Which row are we in?", "Hangi sıradayız?"),
            ("Rij vijf, in het midden.", "Row five, in the middle.", "Beşinci sıra, ortada."),
            ("Mag ik er even langs?", "Can I get past, please?", "Geçebilir miyim?"),
        ]),
        exchange("extra-cinema-4", "Film çıkışı", [
            ("Vond je de film leuk?", "Did you like the film?", "Filmi beğendin mi?"),
            ("Het einde was grappig.", "The ending was funny.", "Sonu komikti."),
            ("Ik wil hem nog eens zien.", "I want to see it again.", "Tekrar izlemek istiyorum."),
        ]),
        exchange("extra-party-1", "Davet yanıtı", [
            ("Kom je op mijn feest?", "Are you coming to my party?", "Partime geliyor musun?"),
            ("Ik kom graag!", "I'd love to come!", "Seve seve gelirim!"),
            ("Mag mijn zus ook mee?", "Can my sister come too?", "Kız kardeşim de gelebilir mi?"),
        ]),
        exchange("extra-party-2", "Hediye fikri", [
            ("Wat geven we John?", "What shall we give John?", "John’a ne verelim?"),
            ("Hij leest graag.", "He likes reading.", "Okumayı seviyor."),
            ("We kopen samen een boek.", "We'll buy a book together.", "Birlikte kitap alacağız."),
        ]),
        exchange("extra-party-3", "Masayı kurma", [
            ("Hoeveel gasten komen er?", "How many guests are coming?", "Kaç misafir geliyor?"),
            ("We hebben acht borden nodig.", "We need eight plates.", "Sekiz tabak lazım."),
            ("Ik pak de glazen.", "I'll get the glasses.", "Bardakları getireyim."),
        ]),
        exchange("extra-party-4", "Mumlar", [
            ("Waar zijn de kaarsjes?", "Where are the candles?", "Mumlar nerede?"),
            ("Ze liggen naast de taart.", "They're next to the cake.", "Pastanın yanındalar."),
            ("Doe het licht uit!", "Turn off the light!", "Işığı kapat!"),
        ]),
        exchange("extra-pool-1", "Giriş ücreti", [
            ("Wat kost een zwemkaartje?", "How much is a swimming ticket?", "Havuz bileti ne kadar?"),
            ("Voor volwassenen zes euro.", "Six euros for adults.", "Yetişkinler için altı avro."),
            ("Is er korting voor kinderen?", "Is there a discount for children?", "Çocuklara indirim var mı?"),
        ]),
        exchange("extra-pool-2", "Dolap", [
            ("Mijn kluisje gaat niet open.", "My locker won't open.", "Dolabım açılmıyor."),
            ("Welk nummer heeft u?", "What number do you have?", "Numaranız kaç?"),
            ("Dit is de verkeerde sleutel.", "This is the wrong key.", "Bu yanlış anahtar."),
        ]),
        exchange("extra-pool-3", "Kulvar seçimi", [
            ("Ik zwem langzaam.", "I swim slowly.", "Yavaş yüzüyorum."),
            ("Welke baan is voor beginners?", "Which lane is for beginners?", "Yeni başlayanlar için hangi kulvar?"),
            ("De baan aan de linkerkant.", "The lane on the left.", "Sol taraftaki kulvar."),
        ]),
        exchange("extra-pool-4", "Yüzme sonrası", [
            ("Ben je klaar met zwemmen?", "Have you finished swimming?", "Yüzmeyi bitirdin mi?"),
            ("Ik ga even douchen.", "I'm going to take a quick shower.", "Hemen bir duş alacağım."),
            ("We zien elkaar bij de uitgang.", "See you at the exit.", "Çıkışta görüşürüz."),
        ]),
    ]
    static let cards: [PictureWord] = groups.flatMap { group in
        group.entries.filter { !["medicine", "appointment"].contains($0.id) }.map { e in PictureWord(id: "foundation-" + e.id, level: .a1, turkish: e.tr, dutch: e.nl, english: e.en, cue: e.tip, topicID: group.id.hasPrefix("family-") ? "family" : "foundations", face: e.face) }
    }
    static func tip(for id: String, language: LearningLanguage, fallback: String) -> String {
        guard language == .english else { return fallback }
        return [
            "he": "John yeni arkadaşımız. He erkek bir kişiyi anlatır.",
            "she": "Katya yeni arkadaşımız. She burada bir kadın kişiyi anlatır; is ile kullanılır.",
            "they": "They birden fazla kişiyi anlatır. They are: onlar …-dır.",
            "it": "It bir nesneyi veya durumu anlatabilir. It is a book: o bir kitap.",
            "i-am": "I am, olmak fiilinin ben ile kullanılan biçimidir.",
            "you-are": "You are, sen veya siz anlamında kullanılabilir.",
            "we-are": "We are: biz …-iz. Özneye göre am, is veya are kullanılır.",
            "the-het": "The, hangi nesneden söz ettiğimiz belli olduğunda kullanılır. The book: sözünü ettiğimiz kitap."
        ][id] ?? fallback
    }
    static let lessons: [Lesson] = LearningLanguage.allCases.flatMap { language in
        groups.map { group in
            Lesson(id: language.rawValue + "-foundation-" + group.id, language: language, level: .a1, title: group.title, subtitle: "Önce anlamını öğren, sonra cümlede kullan", icon: "person.2", phrases: group.entries.map { e in
                Phrase(target: language == .dutch ? e.dutch : e.english, turkish: e.translation, tip: tip(for: e.id, language: language, fallback: e.tip), alternatives: language == .dutch ? (e.id == "hungry" ? ["Ik heb honger."] : (e.id == "thirsty" ? ["Ik heb dorst."] : [])) : (e.id == "ill" ? ["I am sick."] : (e.id == "grey" ? ["The coat is gray."] : [])), visual: MemoryVisual(symbol: "text.bubble", cue: tip(for: e.id, language: language, fallback: e.tip), illustration: e.id == "he" ? "character-eren" : (e.id == "she" ? "character-ayse" : nil), face: e.face))
            })
        }
    }
    static func cardIDs(for lesson: Lesson) -> [String]? {
        groups.first(where: { lesson.id.hasSuffix("-foundation-" + $0.id) })?.entries.map { ["medicine", "appointment"].contains($0.id) ? $0.id : "foundation-" + $0.id }
    }
}


// Recurring cast supports the topic; Filiz remains the teacher in every lesson.
enum StoryCharacter: String, CaseIterable, Identifiable {
    case filiz, ayse, eren, misket
    var id: String { rawValue }
    var name: String { switch self { case .filiz: return "Filiz"; case .ayse: return "Katya"; case .eren: return "John"; case .misket: return "Misket" } }
    var role: String { switch self {
    case .filiz: return "Öğretmenin ve rehberin"
    case .ayse: return "Meraklı arkadaşın"
    case .eren: return "Kafedeki arkadaşın"
    case .misket: return "Katya’nın meraklı kedisi"
    } }
    var story: String { switch self {
    case .filiz: return "Filiz her konuyu küçük adımlarla açıklar. Katya ve John ile günlük yaşamdan örnekler kurar; takıldığında sana yol gösterir."
    case .ayse: return "Katya kitap okumayı, yüzmeyi ve mahallesini keşfetmeyi sever. John ile arkadaştır; Misket onun kedisidir. Tanışma ve günlük yaşam derslerinde onunla karşılaşırsın."
    case .eren: return "John mahalledeki kafede çalışır. Yemek hazırlamayı ve arkadaşlarıyla geziler planlamayı sever. Kafede, alışverişte ve yolculuklarda ona rastlarsın."
    case .misket: return "Misket turuncu, meraklı bir kedidir. Katya ile yaşar; bazen masanın altına saklanır, bazen uyur. Evdeki nesneleri ve konumları onunla keşfederiz."
    } }
    static func guests(for lesson: Lesson) -> [StoryCharacter] {
        let id = lesson.id
        if id.contains("foundation-people") || id.contains("foundation-together") || id.contains("foundation-being") { return [.ayse, .eren] }
        if id.contains("foundation-having") || id.contains("foundation-location") || id.contains("foundation-actions-day") { return [.ayse, .eren, .misket] }
        if id.contains("foundation-actions-learning") { return [.ayse] }
        if id.contains("foundation-actions-food") || id.contains("foundation-requests") || id.contains("foundation-places") || id.contains("cafe-order") { return [.eren] }
        return []
    }
}




enum FamilyVocabulary {
    static let cards: [PictureWord] = [
        PictureWord(id: "lesson-family", level: .a1, turkish: "aile", dutch: "de familie", english: "the family", cue: "Bir aileyi birlikte düşün.", artwork: "lesson-photo-family", topicID: "family"),
        PictureWord(id: "lesson-mother", level: .a1, turkish: "anne", dutch: "de moeder", english: "the mother", cue: "Moeder/mother anne demektir.", artwork: "lesson-photo-mother", topicID: "family"),
        PictureWord(id: "lesson-brother", level: .a1, turkish: "erkek kardeş", dutch: "de broer", english: "the brother", cue: "Broer/brother erkek kardeş veya ağabey demektir.", artwork: "lesson-photo-brother", topicID: "family")
    ]
}

// BEGIN GENERATED A1 GAP GROUPS
extension A1Foundations {
    static let gapGroups: [Group] = [
        Group(id: "verbs-1", title: "Günlük fiiller 1", entries: [
            Entry(id: "come", tr: "gelmek", nl: "komen", en: "come", face: "gelmek", dutch: "Ik kom uit Turkije.", english: "I come from Turkey.", translation: "Türkiye’den geliyorum.", tip: "Come/kom gelmek demektir; from/uit burada geldiğin yeri belirtir."),
            Entry(id: "go", tr: "gitmek", nl: "gaan", en: "go", face: "gitmek", dutch: "Ik ga naar huis.", english: "I go home.", translation: "Eve gidiyorum.", tip: "Go/gaan gitmek demektir. Hollandacada naar huis, İngilizcede home kullanılır."),
            Entry(id: "live", tr: "yaşamak, oturmak", nl: "wonen", en: "live", face: "yaşamak, oturmak", dutch: "Ik woon hier.", english: "I live here.", translation: "Burada yaşıyorum.", tip: "Wonen bir yerde oturmak demektir; ik ile woon olur."),
        ]),
        Group(id: "verbs-2", title: "Günlük fiiller 2", entries: [
            Entry(id: "call", tr: "telefon etmek", nl: "bellen", en: "call", face: "telefon etmek", dutch: "Ik bel John.", english: "I call John.", translation: "John’u arıyorum.", tip: "Bellen telefon etmek demektir; ik ile bel kullanılır."),
            Entry(id: "write", tr: "yazmak", nl: "schrijven", en: "write", face: "yazmak", dutch: "Ik schrijf met een pen.", english: "I write with a pen.", translation: "Kalemle yazıyorum.", tip: "Schrijven fiili ik ile schrijf olur. With/met bir araçla yapmayı anlatır."),
            Entry(id: "repeat", tr: "tekrar etmek", nl: "herhalen", en: "repeat", face: "tekrar etmek", dutch: "Kunt u dat herhalen?", english: "Could you repeat that?", translation: "Bunu tekrar edebilir misiniz?", tip: "Could you / kunt u nazik rica kalıbıdır. U kibar hitaptır."),
        ]),
        Group(id: "verbs-3", title: "Günlük fiiller 3", entries: [
            Entry(id: "want", tr: "istemek", nl: "willen", en: "want", face: "istemek", dutch: "Ik wil een appel.", english: "I want an apple.", translation: "Bir elma istiyorum.", tip: "Hollandacada wil istemek demektir; İngilizce will ile aynı anlamda değildir."),
            Entry(id: "understand", tr: "anlamak", nl: "begrijpen", en: "understand", face: "anlamak", dutch: "Ik begrijp het niet.", english: "I do not understand.", translation: "Anlamıyorum.", tip: "Understand/begrijpen anlamak; not/niet olumsuzluk bildirir."),
            Entry(id: "look-for", tr: "aramak", nl: "zoeken", en: "look for", face: "aramak", dutch: "Ik zoek mijn jas.", english: "I look for my coat.", translation: "Montumu arıyorum.", tip: "Look for birlikte aramak demektir. For sözcüğünü bu kalıpta birlikte öğren."),
        ]),
        Group(id: "verbs-4", title: "Günlük fiiller 4", entries: [
            Entry(id: "wear", tr: "giymek, üzerinde olmak", nl: "dragen", en: "wear", face: "giymek, üzerinde olmak", dutch: "Ik draag een jas.", english: "I wear a coat.", translation: "Mont giyiyorum.", tip: "Dragen ik ile draag olur; wear üzerindeki kıyafeti anlatır."),
            Entry(id: "get-up", tr: "kalkmak", nl: "opstaan", en: "get up", face: "kalkmak", dutch: "Ik sta om zeven uur op.", english: "I get up at seven.", translation: "Saat yedide kalkıyorum.", tip: "Get up bir kalıptır. Opstaan ayrılır: ik sta ... op."),
            Entry(id: "play", tr: "oynamak", nl: "spelen", en: "play", face: "oynamak", dutch: "De kat speelt.", english: "The cat plays.", translation: "Kedi oynuyor.", tip: "He/she/it ile İngilizcede plays kullanılır. Hollandacada de kat ile speelt."),
        ]),
        Group(id: "verbs-5", title: "Günlük fiiller 5", entries: [
            Entry(id: "count", tr: "saymak", nl: "tellen", en: "count", face: "saymak", dutch: "Ik tel tot twintig.", english: "I count to twenty.", translation: "Yirmiye kadar sayıyorum.", tip: "Tellen ik ile tel olur; tot/to burada saymanın bittiği noktayı belirtir."),
            Entry(id: "cut", tr: "kesmek", nl: "snijden", en: "cut", face: "kesmek", dutch: "Ik snijd een tomaat.", english: "I cut a tomato.", translation: "Bir domates kesiyorum.", tip: "Snijden ik ile snijd olur. Cut kesmek demektir."),
            Entry(id: "make", tr: "yapmak, hazırlamak", nl: "maken", en: "make", face: "yapmak, hazırlamak", dutch: "Ik maak soep.", english: "I make soup.", translation: "Çorba hazırlıyorum.", tip: "Maken ik ile maak olur. Make burada hazırlamak anlamındadır."),
        ]),
        Group(id: "verbs-6", title: "Yolculuk fiilleri", entries: [
            Entry(id: "take", tr: "almak, kullanmak", nl: "nemen", en: "take", face: "almak, kullanmak", dutch: "Ik neem de bus.", english: "I take the bus.", translation: "Otobüse biniyorum.", tip: "Take the bus / de bus nemen ulaşım aracını kullanma kalıbıdır."),
            Entry(id: "leave", tr: "ayrılmak, hareket etmek", nl: "vertrekken", en: "leave", face: "ayrılmak, hareket etmek", dutch: "De trein vertrekt.", english: "The train leaves.", translation: "Tren hareket ediyor.", tip: "Leave/vertrekken burada bir taşıtın hareket etmesini anlatır."),
            Entry(id: "turn-left", tr: "sola dönmek", nl: "linksaf slaan", en: "turn left", face: "sola dönmek", dutch: "Sla linksaf.", english: "Turn left.", translation: "Sola dön.", tip: "Sla linksaf yön bildiren bir komuttur. Left burada sol demektir."),
        ]),
        Group(id: "verbs-7", title: "Evde ve dışarıda", entries: [
            Entry(id: "hang", tr: "asılı durmak", nl: "hangen", en: "hang", face: "asılı durmak", dutch: "De spiegel hangt aan de muur.", english: "The mirror hangs on the wall.", translation: "Ayna duvarda asılı.", tip: "Hangen asılı durmak demektir. Aan burada duvara bağlı olmayı anlatır."),
            Entry(id: "rain", tr: "yağmur yağmak", nl: "regenen", en: "rain", face: "yağmur yağmak", dutch: "Het regent.", english: "It is raining.", translation: "Yağmur yağıyor.", tip: "Hava olayında it/het kullanılır; burada bir kişiyi anlatmaz."),
            Entry(id: "go-straight", tr: "düz gitmek", nl: "rechtdoor gaan", en: "go straight ahead", face: "düz gitmek", dutch: "Ga rechtdoor.", english: "Go straight ahead.", translation: "Düz git.", tip: "Straight ahead/rechtdoor düz ileri yönünü belirtir."),
        ]),
        Group(id: "description-1", title: "Renkler 1", entries: [
            Entry(id: "red", tr: "kırmızı", nl: "rood", en: "red", face: "kırmızı", dutch: "De tomaat is rood.", english: "The tomato is red.", translation: "Domates kırmızı.", tip: "Rood/red kırmızı demektir."),
            Entry(id: "yellow", tr: "sarı", nl: "geel", en: "yellow", face: "sarı", dutch: "De banaan is geel.", english: "The banana is yellow.", translation: "Muz sarı.", tip: "Geel/yellow sarı demektir."),
            Entry(id: "green", tr: "yeşil", nl: "groen", en: "green", face: "yeşil", dutch: "De komkommer is groen.", english: "The cucumber is green.", translation: "Salatalık yeşil.", tip: "Groen/green yeşil demektir."),
        ]),
        Group(id: "description-2", title: "Nesneleri anlat", entries: [
            Entry(id: "blue", tr: "mavi", nl: "blauw", en: "blue", face: "mavi", dutch: "Mijn broek is blauw.", english: "My trousers are blue.", translation: "Pantolonum mavi.", tip: "İngilizcede trousers çoğul biçimlidir; are kullanılır. Hollandacada broek ile is kullanılır."),
            Entry(id: "small", tr: "küçük", nl: "klein", en: "small", face: "küçük", dutch: "Het huis is klein.", english: "The house is small.", translation: "Ev küçük.", tip: "Klein/small küçük demektir."),
            Entry(id: "soft", tr: "yumuşak", nl: "zacht", en: "soft", face: "yumuşak", dutch: "Het kussen is zacht.", english: "The pillow is soft.", translation: "Yastık yumuşak.", tip: "Zacht/soft burada dokununca hissedilen yumuşaklığı anlatır."),
        ]),
        Group(id: "description-3", title: "Sıcak mı soğuk mu?", entries: [
            Entry(id: "cold", tr: "soğuk", nl: "koud", en: "cold", face: "soğuk", dutch: "Het water is koud.", english: "The water is cold.", translation: "Su soğuk.", tip: "Koud/cold soğuk demektir."),
            Entry(id: "warm", tr: "ılık, sıcak", nl: "warm", en: "warm", face: "ılık, sıcak", dutch: "Het water is warm.", english: "The water is warm.", translation: "Su ılık.", tip: "Warm, hot kadar yüksek bir sıcaklık anlatmak zorunda değildir."),
            Entry(id: "hot", tr: "çok sıcak", nl: "heet", en: "hot", face: "çok sıcak", dutch: "De thee is heet.", english: "The tea is hot.", translation: "Çay çok sıcak.", tip: "Heet burada sıcak demektir. Ik heet Katya kalıbındaki heet ise ad belirtir."),
        ]),
        Group(id: "description-4", title: "Nasıl bir şey?", entries: [
            Entry(id: "sweet", tr: "tatlı", nl: "zoet", en: "sweet", face: "tatlı", dutch: "De aardbei is zoet.", english: "The strawberry is sweet.", translation: "Çilek tatlı.", tip: "Zoet/sweet burada tat anlamıdır."),
            Entry(id: "expensive", tr: "pahalı", nl: "duur", en: "expensive", face: "pahalı", dutch: "Dat is duur.", english: "That is expensive.", translation: "O pahalı.", tip: "Duur/expensive fiyatı yüksek demektir."),
            Entry(id: "nice", tr: "güzel, hoş", nl: "mooi", en: "nice", face: "güzel, hoş", dutch: "Het weer is mooi.", english: "The weather is nice.", translation: "Hava güzel.", tip: "Nice/mooi burada havanın güzel olduğunu anlatır."),
        ]),
        Group(id: "time-1", title: "Zaman sözcükleri 1", entries: [
            Entry(id: "minute", tr: "dakika", nl: "de minuut", en: "the minute", face: "dakika", dutch: "Veertig minuten.", english: "Forty minutes.", translation: "Kırk dakika.", tip: "Çoğul biçimler: minuten/minutes."),
            Entry(id: "second", tr: "saniye", nl: "de seconde", en: "the second", face: "saniye", dutch: "Zestig seconden.", english: "Sixty seconds.", translation: "Altmış saniye.", tip: "Second burada zaman birimidir; sıra sayısı ikinci ile karıştırma."),
            Entry(id: "hour", tr: "saat (süre)", nl: "het uur", en: "the hour", face: "saat (süre)", dutch: "Een uur.", english: "One hour.", translation: "Bir saat.", tip: "Uur/hour süre birimidir; duvar saati clock/klok başka bir kelimedir."),
        ]),
        Group(id: "time-2", title: "Zaman sözcükleri 2", entries: [
            Entry(id: "month", tr: "ay (takvim)", nl: "de maand", en: "the month", face: "ay (takvim)", dutch: "Januari is een maand.", english: "January is a month.", translation: "Ocak bir aydır.", tip: "Maand/month takvim ayıdır."),
            Entry(id: "year", tr: "yıl", nl: "het jaar", en: "the year", face: "yıl", dutch: "Een jaar.", english: "One year.", translation: "Bir yıl.", tip: "Sayılardan sonra Hollandacada jaar çoğunlukla tekil kalır; İngilizcede years kullanılır."),
            Entry(id: "today", tr: "bugün", nl: "vandaag", en: "today", face: "bugün", dutch: "Vandaag is maandag.", english: "Today is Monday.", translation: "Bugün pazartesi.", tip: "Vandaag/today içinde bulunduğumuz günü anlatır."),
        ]),
        Group(id: "time-3", title: "Özel günler", entries: [
            Entry(id: "birthday", tr: "doğum günü", nl: "de verjaardag", en: "the birthday", face: "doğum günü", dutch: "Mijn verjaardag is in mei.", english: "My birthday is in May.", translation: "Doğum günüm mayısta.", tip: "Ay isimleriyle bu örnekte in kullanılır."),
            Entry(id: "holiday", tr: "tatil", nl: "de vakantie", en: "the holiday", face: "tatil", dutch: "Mijn vakantie is in augustus.", english: "My holiday is in August.", translation: "Tatilim ağustosta.", tip: "Vakantie/holiday tatil demektir."),
            Entry(id: "time", tr: "zaman, saat bilgisi", nl: "de tijd", en: "the time", face: "zaman, saat bilgisi", dutch: "Hoe laat is het?", english: "What time is it?", translation: "Saat kaç?", tip: "Saat sormak için tüm kalıbı birlikte öğren."),
        ]),
        Group(id: "time-4", title: "Sıra ve zaman", entries: [
            Entry(id: "first", tr: "ilk", nl: "eerste", en: "first", face: "ilk", dutch: "Januari is de eerste maand.", english: "January is the first month.", translation: "Ocak ilk aydır.", tip: "Eerste/first sıranın başını belirtir."),
            Entry(id: "last", tr: "son", nl: "laatste", en: "last", face: "son", dutch: "December is de laatste maand.", english: "December is the last month.", translation: "Aralık son aydır.", tip: "Laatste/last sıranın sonunu belirtir."),
            Entry(id: "after", tr: "sonra", nl: "na", en: "after", face: "sonra", dutch: "Juni komt na mei.", english: "June comes after May.", translation: "Haziran mayıstan sonra gelir.", tip: "Na/after burada zaman sırasını belirtir."),
        ]),
        Group(id: "nouns-1", title: "Çevremizdeki yerler", entries: [
            Entry(id: "wall", tr: "duvar", nl: "de muur", en: "the wall", face: "duvar", dutch: "De spiegel hangt aan de muur.", english: "The mirror hangs on the wall.", translation: "Ayna duvarda asılı.", tip: "Muur/wall duvar demektir."),
            Entry(id: "supermarket", tr: "süpermarket", nl: "de supermarkt", en: "the supermarket", face: "süpermarket", dutch: "Waar is de supermarkt?", english: "Where is the supermarket?", translation: "Süpermarket nerede?", tip: "Supermarkt/supermarket alışveriş yapılan yerdir."),
            Entry(id: "weather", tr: "hava durumu", nl: "het weer", en: "the weather", face: "hava durumu", dutch: "Het weer is mooi.", english: "The weather is nice.", translation: "Hava güzel.", tip: "Weer/weather burada hava durumunu anlatır."),
        ]),
        Group(id: "nouns-2", title: "Miktar ve adlar", entries: [
            Entry(id: "euro", tr: "avro", nl: "de euro", en: "the euro", face: "avro", dutch: "Twintig euro.", english: "Twenty euros.", translation: "Yirmi avro.", tip: "Hollandacada sayıdan sonra euro kullanılır; İngilizcede euros çoğuldur."),
            Entry(id: "page", tr: "sayfa", nl: "de pagina", en: "the page", face: "sayfa", dutch: "Vijftig pagina's.", english: "Fifty pages.", translation: "Elli sayfa.", tip: "Çoğullar: pagina’s/pages."),
            Entry(id: "point", tr: "puan", nl: "het punt", en: "the point", face: "puan", dutch: "Zeventig punten.", english: "Seventy points.", translation: "Yetmiş puan.", tip: "Punt/point burada puan anlamındadır; başka bağlamlarda nokta olabilir."),
        ]),
        Group(id: "greetings", title: "Selamlaşma kalıpları", entries: [
            Entry(id: "hello", tr: "merhaba", nl: "hallo", en: "hello", face: "merhaba", dutch: "Hallo, Katya.", english: "Hello, Katya.", translation: "Merhaba Katya.", tip: "Selamlaşmak için hallo/hello kullan."),
            Entry(id: "thank-you", tr: "teşekkür ederim", nl: "dank je wel", en: "thank you", face: "teşekkür ederim", dutch: "Dank je wel, John.", english: "Thank you, John.", translation: "Teşekkür ederim John.", tip: "Dankjewel biçimi de kullanılır. Thank you / dank je wel bütün bir kalıptır."),
            Entry(id: "name", tr: "isim", nl: "de naam", en: "the name", face: "isim", dutch: "Ik heet Katya.", english: "My name is Katya.", translation: "Benim adım Katya.", tip: "Ik heet ve my name is aynı işi yapan farklı kalıplardır."),
        ]),
        Group(id: "location-2", title: "Konumlar ve yönler", entries: [
            Entry(id: "next-to", tr: "yanında", nl: "naast", en: "next to", face: "yanında", dutch: "De lamp is naast de bank.", english: "The lamp is next to the sofa.", translation: "Lamba kanepenin yanında.", tip: "Next to/naast bir şeyin yanında demektir."),
            Entry(id: "here", tr: "burada", nl: "hier", en: "here", face: "burada", dutch: "Ik woon hier.", english: "I live here.", translation: "Burada yaşıyorum.", tip: "Hier/here konuşanın bulunduğu yere işaret edebilir."),
            Entry(id: "outside", tr: "dışarıda", nl: "buiten", en: "outside", face: "dışarıda", dutch: "Het is koud buiten.", english: "It is cold outside.", translation: "Dışarıda hava soğuk.", tip: "Buiten/outside dışarıda demektir."),
        ]),
        Group(id: "location-3", title: "Nereden, nereye?", entries: [
            Entry(id: "from", tr: "bir yerden", nl: "uit", en: "from", face: "bir yerden", dutch: "Ik kom uit Turkije.", english: "I come from Turkey.", translation: "Türkiye’den geliyorum.", tip: "From bu örnekte uit olur; her bağlamda aynı çeviri kullanılmaz."),
            Entry(id: "to", tr: "bir yere doğru", nl: "naar", en: "to", face: "bir yere doğru", dutch: "Ik ga naar het station.", english: "I go to the station.", translation: "İstasyona gidiyorum.", tip: "To/naar burada yönelme belirtir. To fiilden önce farklı görev alabilir."),
            Entry(id: "home", tr: "ev, eve", nl: "thuis / naar huis", en: "home", face: "ev, eve", dutch: "Ik ga naar huis.", english: "I go home.", translation: "Eve gidiyorum.", tip: "At home evde; go home eve gitmek. Hollandacada thuis ile naar huis farklı kullanılır."),
        ]),
        Group(id: "grammar-articles", title: "Bir ve belirli olan", entries: [
            Entry(id: "a-an", tr: "bir (belirsiz)", nl: "een", en: "a / an", face: "bir (belirsiz)", dutch: "Een appel.", english: "An apple.", translation: "Bir elma.", tip: "İngilizcede sesli sesle başlayan kelimeden önce an, diğerlerinde a kullanılır. Hollandacada een."),
            Entry(id: "the-de", tr: "belirli bir şey (de)", nl: "de", en: "the (de)", face: "belirli bir şey (de)", dutch: "De appel is rood.", english: "The apple is red.", translation: "Elma kırmızı.", tip: "The belirli şeyi gösterir. Hollandacada isimleri de/het ile öğren; de appel."),
            Entry(id: "the-het", tr: "belirli bir şey (het)", nl: "het (lidwoord)", en: "the (het)", face: "belirli bir şey (het)", dutch: "Het boek is hier.", english: "The book is here.", translation: "Kitap burada.", tip: "Het burada artikel görevindedir; het zamiriyle aynı yazılır ama görevi farklıdır."),
        ]),
        Group(id: "grammar-questions", title: "Soru sözcükleri", entries: [
            Entry(id: "what", tr: "ne", nl: "wat", en: "what", face: "ne", dutch: "Wat is dat?", english: "What is that?", translation: "O ne?", tip: "What/wat bir şeyin ne olduğunu sorar."),
            Entry(id: "where", tr: "nerede", nl: "waar", en: "where", face: "nerede", dutch: "Waar is John?", english: "Where is John?", translation: "John nerede?", tip: "Where/waar yer sorar."),
            Entry(id: "how", tr: "nasıl", nl: "hoe", en: "how", face: "nasıl", dutch: "Hoe gaat het?", english: "How are you?", translation: "Nasılsın?", tip: "How/hoe nasıl demektir; selamlaşmada tüm kalıbı birlikte öğren."),
        ]),
        Group(id: "grammar-demonstratives", title: "Bu, o ve benim", entries: [
            Entry(id: "this", tr: "bu", nl: "dit", en: "this", face: "bu", dutch: "Dit is mijn boek.", english: "This is my book.", translation: "Bu benim kitabım.", tip: "Dit/this yakındaki bir şeyi gösterir."),
            Entry(id: "that", tr: "o, şu", nl: "dat", en: "that", face: "o, şu", dutch: "Dat is mijn huis.", english: "That is my house.", translation: "O benim evim.", tip: "Dat/that uzaktaki veya sözü edilen şeyi gösterebilir."),
            Entry(id: "my", tr: "benim", nl: "mijn", en: "my", face: "benim", dutch: "Mijn naam is Katya.", english: "My name is Katya.", translation: "Benim adım Katya.", tip: "My/mijn sahiplik bildirir; isimden önce gelir."),
        ]),
        Group(id: "grammar-negative", title: "Olumsuz cümleler", entries: [
            Entry(id: "not", tr: "değil, olumsuzluk", nl: "niet", en: "not", face: "değil, olumsuzluk", dutch: "Het is niet koud.", english: "It is not cold.", translation: "Soğuk değil.", tip: "Not/niet olumsuzluk yapar; cümledeki yeri dillere göre değişebilir."),
            Entry(id: "do-not", tr: "yapmıyorum kalıbı", nl: "ik ... niet", en: "I do not", face: "yapmıyorum kalıbı", dutch: "Ik begrijp het niet.", english: "I do not understand.", translation: "Anlamıyorum.", tip: "İngilizcede sıradan fiillerle do not kullanılır. Hollandacada ayrı do yardımcı fiili yoktur."),
            Entry(id: "dont", tr: "do not kısaltması", nl: "niet (ontkenning)", en: "don't", face: "do not kısaltması", dutch: "Ik werk vandaag niet.", english: "I don't work today.", translation: "Bugün çalışmıyorum.", tip: "Don’t = do not. Yazılı ve konuşma dilinde iki biçim de kullanılabilir."),
        ]),
        Group(id: "grammar-pronouns", title: "Ben, sen ve kibar hitap", entries: [
            Entry(id: "i", tr: "ben", nl: "ik", en: "I", face: "ben", dutch: "Ik ben Katya.", english: "I am Katya.", translation: "Ben Katya’yım.", tip: "I her zaman büyük yazılır. İkisi de konuşan kişiyi belirtir."),
            Entry(id: "you", tr: "sen", nl: "jij / je", en: "you", face: "sen", dutch: "Jij bent John.", english: "You are John.", translation: "Sen John’sun.", tip: "Je ve jij samimi tekil hitaptır; İngilizce you hem sen hem siz olabilir."),
            Entry(id: "polite-you", tr: "siz (kibar hitap)", nl: "u", en: "you (polite)", face: "siz (kibar hitap)", dutch: "Kunt u dat herhalen?", english: "Could you repeat that?", translation: "Bunu tekrar edebilir misiniz?", tip: "Hollandacada u kibar hitaptır. İngilizcede ayrı siz zamiri yoktur; rica kalıbı nazikleşir."),
        ]),
        Group(id: "grammar-links", title: "Kelimeleri bağla", entries: [
            Entry(id: "and", tr: "ve", nl: "en", en: "and", face: "ve", dutch: "Katya en John zijn hier.", english: "Katya and John are here.", translation: "Katya ve John burada.", tip: "And/en iki öğeyi birleştirir."),
            Entry(id: "with", tr: "ile", nl: "met", en: "with", face: "ile", dutch: "Ik schrijf met een pen.", english: "I write with a pen.", translation: "Kalemle yazıyorum.", tip: "With/met burada araç belirtir."),
            Entry(id: "for", tr: "için", nl: "voor", en: "for", face: "için", dutch: "Dit is voor John.", english: "This is for John.", translation: "Bu John için.", tip: "For/voor bu örnekte kimin için olduğunu belirtir. Look for ayrı bir kalıptır."),
        ]),
        Group(id: "grammar-time", title: "Saat, araç ve aralık", entries: [
            Entry(id: "at", tr: "saatinde", nl: "om", en: "at", face: "saatinde", dutch: "Ik werk om negen uur.", english: "I work at nine o'clock.", translation: "Saat dokuzda çalışıyorum.", tip: "At/om bu örnekte saat bildirir; o’clock tam saat ifadesidir."),
            Entry(id: "by", tr: "araç ile", nl: "met (vervoer)", en: "by", face: "araç ile", dutch: "Ik ga met de trein.", english: "I go by train.", translation: "Trenle gidiyorum.", tip: "By train / met de trein ulaşım kalıbıdır. Matematikte divided by / gedeeld door bölme kalıbıdır; by her zaman met değildir."),
            Entry(id: "until", tr: "kadar", nl: "tot", en: "until / to", face: "kadar", dutch: "Ik tel tot twintig.", english: "I count to twenty.", translation: "Yirmiye kadar sayıyorum.", tip: "Van ... tot başlangıç ve bitişi belirtir: van één tot twintig. İngilizcede from ... to; zaman sınırında until kullanılabilir."),
        ]),
        Group(id: "grammar-comparison", title: "Miktar ve karşılaştırma", entries: [
            Entry(id: "how-much", tr: "ne kadar", nl: "hoeveel", en: "how much", face: "ne kadar", dutch: "Hoeveel kost dit?", english: "How much does this cost?", translation: "Bu ne kadar?", tip: "Fiyat sormak için bu kalıbı birlikte kullan."),
            Entry(id: "too", tr: "fazla, gereğinden çok", nl: "te", en: "too", face: "fazla, gereğinden çok", dutch: "Dat is te duur.", english: "That is too expensive.", translation: "O çok pahalı.", tip: "Too/te burada gereğinden fazla anlamı verir."),
            Entry(id: "than", tr: "karşılaştırmada -den", nl: "dan", en: "than", face: "karşılaştırmada -den", dutch: "Acht is groter dan vijf.", english: "Eight is greater than five.", translation: "Sekiz beşten büyüktür.", tip: "Than/dan karşılaştırılan ikinci öğeden önce gelir. Less than küçüktür kalıbıdır."),
        ]),
        Group(id: "grammar-requests", title: "Nazik istekler", entries: [
            Entry(id: "could-you", tr: "yapabilir misiniz?", nl: "kunt u", en: "could you", face: "yapabilir misiniz?", dutch: "Kunt u dat herhalen?", english: "Could you repeat that?", translation: "Bunu tekrar edebilir misiniz?", tip: "Could you burada geçmiş zaman değil, nazik ricadır."),
            Entry(id: "may-i", tr: "alabilir miyim?", nl: "mag ik", en: "may I", face: "alabilir miyim?", dutch: "Mag ik de rekening?", english: "May I have the bill?", translation: "Hesabı alabilir miyim?", tip: "Mag ik / may I izin veya nazik istek başlatır."),
            Entry(id: "graag", tr: "memnuniyetle, lütfen", nl: "graag", en: "gladly / please", face: "memnuniyetle, lütfen", dutch: "Een thee, graag.", english: "A tea, please.", translation: "Bir çay, lütfen.", tip: "Graag siparişte please gibi kullanılır; başka bağlamda severek/memnuniyetle anlamı taşır."),
        ]),
        Group(id: "grammar-future", title: "Şimdi ve gelecek", entries: [
            Entry(id: "will", tr: "gelecek: yapacağım", nl: "zal", en: "will", face: "gelecek: yapacağım", dutch: "Ik zal morgen werken.", english: "I will work tomorrow.", translation: "Yarın çalışacağım.", tip: "İngilizce will gelecek anlatabilir. Hollandaca wil ise istemek demektir; zal ile karıştırma."),
            Entry(id: "tomorrow", tr: "yarın", nl: "morgen", en: "tomorrow", face: "yarın", dutch: "Ik werk morgen.", english: "I work tomorrow.", translation: "Yarın çalışıyorum.", tip: "Morgen/tomorrow bir sonraki gündür."),
            Entry(id: "now", tr: "şimdi", nl: "nu", en: "now", face: "şimdi", dutch: "Ik werk nu.", english: "I am working now.", translation: "Şimdi çalışıyorum.", tip: "İngilizcede am working şu an süren eylemdir; Hollandacada werk kullanılabilir."),
        ]),
        Group(id: "grammar-extra-pronouns", title: "Ona ve bize", entries: [
            Entry(id: "him", tr: "onu, ona (erkek)", nl: "hem", en: "him", face: "onu, ona (erkek)", dutch: "Ik zie hem.", english: "I see him.", translation: "Onu görüyorum.", tip: "He/hij özne; him/hem burada nesnedir. John’dan söz ediyoruz."),
            Entry(id: "her", tr: "onu, ona (kadın)", nl: "haar", en: "her", face: "onu, ona (kadın)", dutch: "Ik bel haar.", english: "I call her.", translation: "Onu arıyorum.", tip: "She/zij özne; her/haar burada nesnedir. Katya’dan söz ediyoruz."),
            Entry(id: "us", tr: "bizi, bize", nl: "ons", en: "us", face: "bizi, bize", dutch: "John ziet ons.", english: "John sees us.", translation: "John bizi görüyor.", tip: "We/wij özne; us/ons burada nesnedir."),
        ]),
        Group(id: "grammar-position", title: "Konumları karşılaştır", entries: [
            Entry(id: "over", tr: "üstünde, üzerinden", nl: "boven / over", en: "over", face: "üstünde, üzerinden", dutch: "De lamp hangt boven de tafel.", english: "The lamp hangs over the table.", translation: "Lamba masanın üstünde asılı.", tip: "Over burada temas etmeden üstte olmayı anlatır. Hollandacada bu konum için boven kullanılır; hareket bağlamında over olabilir."),
            Entry(id: "between", tr: "arasında", nl: "tussen", en: "between", face: "arasında", dutch: "De stoel is tussen de tafel en het bed.", english: "The chair is between the table and the bed.", translation: "Sandalye masa ile yatağın arasında.", tip: "Between/tussen iki şeyin arasında demektir."),
            Entry(id: "beside", tr: "hemen yanında", nl: "naast (positie)", en: "beside", face: "hemen yanında", dutch: "De stoel is naast het bed.", english: "The chair is beside the bed.", translation: "Sandalye yatağın yanında.", tip: "Beside ve next to yakın anlamlıdır; Hollandacada naast kullanılır."),
        ]),
        Group(id: "family-1", title: "Ailemiz: yakınlarımız", entries: [
            Entry(id: "father", tr: "baba", nl: "de vader", en: "the father", face: "baba", dutch: "Dit is mijn vader.", english: "This is my father.", translation: "Bu benim babam.", tip: "Vader/father baba demektir. Bir karakterin gerçek ilişkisini tahmin etmek yerine örnek bir aileyi tanıyoruz."),
            Entry(id: "sister", tr: "kız kardeş", nl: "de zus", en: "the sister", face: "kız kardeş", dutch: "Ik heb een zus.", english: "I have a sister.", translation: "Bir kız kardeşim var.", tip: "Zus/sister kız kardeş demektir; abla için de kullanılabilir."),
            Entry(id: "parents", tr: "anne ve baba, ebeveynler", nl: "de ouders", en: "the parents", face: "anne ve baba, ebeveynler", dutch: "Dit zijn mijn ouders.", english: "These are my parents.", translation: "Bunlar benim anne ve babam.", tip: "Parents/ouders çoğuldur; these are / dit zijn kullanılır."),
        ]),
        Group(id: "family-2", title: "Ailemiz: kuşaklar", entries: [
            Entry(id: "grandmother", tr: "büyükanne", nl: "de oma", en: "the grandmother", face: "büyükanne", dutch: "Dit is mijn oma.", english: "This is my grandmother.", translation: "Bu benim büyükannem.", tip: "Oma büyükanne demektir; İngilizcede grandmother."),
            Entry(id: "grandfather", tr: "büyükbaba", nl: "de opa", en: "the grandfather", face: "büyükbaba", dutch: "Dit is mijn opa.", english: "This is my grandfather.", translation: "Bu benim büyükbabam.", tip: "Opa büyükbaba demektir; İngilizcede grandfather."),
            Entry(id: "child", tr: "çocuk", nl: "het kind", en: "the child", face: "çocuk", dutch: "Het kind speelt.", english: "The child plays.", translation: "Çocuk oynuyor.", tip: "Kind/child çocuk demektir; çoğulları kinderen/children."),
        ]),
        Group(id: "verbs-8", title: "Ver ve fiyatını sor", entries: [
            Entry(id: "give", tr: "vermek", nl: "geven", en: "give", face: "vermek", dutch: "Ik geef John een boek.", english: "I give John a book.", translation: "John’a bir kitap veriyorum.", tip: "Geven ik ile geef olur. Give vermek demektir; geef water bitkiye su vermek kalıbında da kullanılır."),
            Entry(id: "cost", tr: "fiyatı olmak", nl: "kosten", en: "cost", face: "fiyatı olmak", dutch: "Hoeveel kost het?", english: "How much does it cost?", translation: "Fiyatı ne kadar?", tip: "Kosten tekil bir şeyle kost olur. İngilizcede soruda does yardımcı fiili kullanılır; cost yalın kalır."),
            Entry(id: "stand", tr: "dik durmak", nl: "staan", en: "stand", face: "dik durmak", dutch: "Het glas staat op de tafel.", english: "The glass stands on the table.", translation: "Bardak masada dik duruyor.", tip: "Hollandacada duran nesneler için staat kullanılabilir. İngilizcede gündelik anlatımda is on the table da denir."),
        ]),
        Group(id: "time-5", title: "Konum ve takvim kalıpları", entries: [
            Entry(id: "lie", tr: "yatay durmak", nl: "liggen", en: "lie", face: "yatay durmak", dutch: "Het boek ligt op de tafel.", english: "The book lies on the table.", translation: "Kitap masada yatay duruyor.", tip: "Liggen/lie yatay durmayı anlatır. Buradaki lie yalan söylemek anlamında değildir."),
            Entry(id: "summer-month", tr: "yaz ayı", nl: "de zomermaand", en: "the summer month", face: "yaz ayı", dutch: "Juli is een zomermaand.", english: "July is a summer month.", translation: "Temmuz bir yaz ayıdır.", tip: "Zomermaand = zomer + maand. İngilizcede summer month iki kelimedir."),
            Entry(id: "oclock", tr: "tam saat", nl: "uur (kloktijd)", en: "o'clock", face: "tam saat", dutch: "Het is negen uur.", english: "It is nine o'clock.", translation: "Saat dokuz.", tip: "O’clock tam saat belirtir. Hollandacada uur kullanılır."),
        ]),
        Group(id: "grammar-final", title: "Ben, bunlar ve olmak", entries: [
            Entry(id: "me", tr: "beni, bana", nl: "mij", en: "me", face: "beni, bana", dutch: "John ziet mij.", english: "John sees me.", translation: "John beni görüyor.", tip: "I/ik özne; me/mij burada nesnedir. Zien John ile ziet olur."),
            Entry(id: "these", tr: "bunlar", nl: "dit (meervoud)", en: "these", face: "bunlar", dutch: "Dit zijn mijn boeken.", english: "These are my books.", translation: "Bunlar benim kitaplarım.", tip: "This tekil; these çoğul. Hollandacada dit zijn çoğul tanıtma kalıbıdır."),
            Entry(id: "be", tr: "olmak", nl: "zijn (werkwoord)", en: "be", face: "olmak", dutch: "Ik wil hier zijn.", english: "I want to be here.", translation: "Burada olmak istiyorum.", tip: "Be yalın biçimdir; I am, you are, he/she/it is, we/they are. Hollandacada ik ben, jij bent, hij/zij is, wij/zij zijn."),
        ]),
        Group(id: "communication-1", title: "Soru sor ve cevap ver", entries: [
            Entry(id: "question", tr: "soru", nl: "de vraag", en: "the question", face: "soru", dutch: "Dit is mijn vraag.", english: "This is my question.", translation: "Bu benim sorum.", tip: "Question/vraag soru demektir. Filiz’e bir soru sorarken bu cümleyi kullanabilirsin."),
            Entry(id: "ask", tr: "sormak", nl: "vragen", en: "ask", face: "sormak", dutch: "Ik vraag het aan Filiz.", english: "I ask Filiz.", translation: "Filiz’e soruyorum.", tip: "Ask/vragen sormaktır. Hollandacada kişiyi aan ile belirtiriz: aan Filiz. Ik ile vraag kullanılır."),
            Entry(id: "answer", tr: "cevap vermek", nl: "antwoorden", en: "answer", face: "cevap vermek", dutch: "Ik antwoord.", english: "I answer.", translation: "Cevap veriyorum.", tip: "Answer/antwoorden burada fiildir. Hollandacada ik antwoord, İngilizcede I answer kullanılır."),
        ]),
        Group(id: "communication-2", title: "Söyle, anlat, bil", entries: [
            Entry(id: "say", tr: "söylemek", nl: "zeggen", en: "say", face: "söylemek", dutch: "Ik zeg hallo.", english: "I say hello.", translation: "Merhaba diyorum.", tip: "Say/zeggen bir sözü söylemektir. Zeggen ik ile zeg olur."),
            Entry(id: "tell", tr: "anlatmak, söylemek", nl: "vertellen", en: "tell", face: "anlatmak, söylemek", dutch: "Ik vertel het aan John.", english: "I tell John.", translation: "John’a anlatıyorum.", tip: "Tell/vertellen birine bir şeyi anlatır. İngilizcede tell John, Hollandacada vertel het aan John kullanılır."),
            Entry(id: "know", tr: "bilmek", nl: "weten", en: "know", face: "bilmek", dutch: "Ik weet het.", english: "I know.", translation: "Biliyorum.", tip: "Weten bilgiyi bilmektir; ik weet olur. Bir kişiyi tanımak için kullanılan kennen ile aynı değildir."),
        ]),
        Group(id: "communication-3", title: "Düşün ve yardım iste", entries: [
            Entry(id: "think", tr: "düşünmek", nl: "denken", en: "think", face: "düşünmek", dutch: "Ik denk aan Katya.", english: "I think about Katya.", translation: "Katya’yı düşünüyorum.", tip: "Think about/denken aan birini veya bir şeyi düşünmektir. Denken ik ile denk olur."),
            Entry(id: "need", tr: "ihtiyacı olmak", nl: "nodig hebben", en: "need", face: "ihtiyacı olmak", dutch: "Ik heb water nodig.", english: "I need water.", translation: "Suya ihtiyacım var.", tip: "Need bir ihtiyacı anlatır. Hollandacada ik heb ... nodig kalıbında ihtiyaç duyduğun şey araya gelir."),
            Entry(id: "help-verb", tr: "yardım etmek", nl: "helpen", en: "help", face: "yardım etmek", dutch: "Ik help John.", english: "I help John.", translation: "John’a yardım ediyorum.", tip: "Help/helpen burada fiildir. De hulp ise yardım anlamındaki isimdir; bu iki kullanımı ayır."),
        ]),
        Group(id: "daily-actions-1", title: "Kullan, bul, öğren", entries: [
            Entry(id: "use", tr: "kullanmak", nl: "gebruiken", en: "use", face: "kullanmak", dutch: "Ik gebruik een pen.", english: "I use a pen.", translation: "Kalem kullanıyorum.", tip: "Use/gebruiken kullanmak demektir. Ik ile gebruik kullanılır."),
            Entry(id: "find", tr: "bulmak", nl: "vinden", en: "find", face: "bulmak", dutch: "Ik vind mijn sleutel.", english: "I find my key.", translation: "Anahtarımı buluyorum.", tip: "Find/vinden bulmaktır. Look for/zoeken aramak demektir; bulmak aramanın sonucudur."),
            Entry(id: "learn", tr: "öğrenmek", nl: "leren", en: "learn", face: "öğrenmek", dutch: "Ik leer met Filiz.", english: "I learn with Filiz.", translation: "Filiz’le öğreniyorum.", tip: "Learn/leren öğrenmektir. Hollandacada ik leer kullanılır; with/met birlikte çalıştığın kişiyi gösterir."),
        ]),
        Group(id: "daily-actions-2", title: "Dinle, konuş, bekle", entries: [
            Entry(id: "listen", tr: "dinlemek", nl: "luisteren", en: "listen", face: "dinlemek", dutch: "Ik luister naar Filiz.", english: "I listen to Filiz.", translation: "Filiz’i dinliyorum.", tip: "Listen to ve luisteren naar birlikte öğrenilir. Hollandacada ik luister naar kullanılır."),
            Entry(id: "speak", tr: "konuşmak", nl: "spreken", en: "speak", face: "konuşmak", dutch: "Ik spreek met Katya.", english: "I speak with Katya.", translation: "Katya’yla konuşuyorum.", tip: "Speak/spreken konuşmaktır. Spreken ik ile spreek olur. Met/with kiminle konuştuğunu gösterir."),
            Entry(id: "wait", tr: "beklemek", nl: "wachten", en: "wait", face: "beklemek", dutch: "Ik wacht op John.", english: "I wait for John.", translation: "John’u bekliyorum.", tip: "Wait for/wachten op birini beklemektir. Op burada beklemek fiilinin parçasıdır; üstünde diye çevrilmez."),
        ]),
        Group(id: "daily-actions-3", title: "Evde küçük işler", entries: [
            Entry(id: "open", tr: "açmak", nl: "openen", en: "open", face: "açmak", dutch: "Ik open de deur.", english: "I open the door.", translation: "Kapıyı açıyorum.", tip: "Open/openen burada açmak fiilidir. Ik open de deur kapıyı açtığını anlatır."),
            Entry(id: "close", tr: "kapatmak", nl: "sluiten", en: "close", face: "kapatmak", dutch: "Ik sluit het raam.", english: "I close the window.", translation: "Pencereyi kapatıyorum.", tip: "Close/sluiten kapatmaktır. Sluiten fiili ik ile sluit olur."),
            Entry(id: "wash", tr: "yıkamak", nl: "wassen", en: "wash", face: "yıkamak", dutch: "Ik was het bord.", english: "I wash the plate.", translation: "Tabağı yıkıyorum.", tip: "Wash/wassen yıkamaktır. Ik was burada yıkıyorum demektir; het bord/the plate tabaktır."),
        ]),
        Group(id: "daily-actions-4", title: "Başla, bitir, öde", entries: [
            Entry(id: "start", tr: "başlamak", nl: "beginnen", en: "start", face: "başlamak", dutch: "Ik begin met lezen.", english: "I start reading.", translation: "Okumaya başlıyorum.", tip: "Beginnen met bir işe başlamaktır. İngilizcede start reading, Hollandacada begin met lezen kullanılır."),
            Entry(id: "finish", tr: "bitirmek, tamamlamak", nl: "afmaken", en: "finish", face: "bitirmek, tamamlamak", dutch: "Ik maak het af.", english: "I finish it.", translation: "Onu bitiriyorum.", tip: "Afmaken ayrılabilen fiildir: ik maak ... af. Finish bir işi tamamlamak anlamındadır."),
            Entry(id: "pay", tr: "ödemek", nl: "betalen", en: "pay", face: "ödemek", dutch: "Ik betaal de rekening.", english: "I pay the bill.", translation: "Hesabı ödüyorum.", tip: "Pay/betalen ödemektir. Rekening/bill hesabı belirtir. Ik ile betaal kullanılır."),
        ]),
        Group(id: "day-parts", title: "Günün bölümleri", entries: [
            Entry(id: "morning", tr: "sabah", nl: "de ochtend", en: "the morning", face: "sabah", dutch: "Ik lees in de ochtend.", english: "I read in the morning.", translation: "Sabah okuyorum.", tip: "Morning/ochtend sabah demektir. In the morning ve in de ochtend günün bu bölümünde anlamındadır."),
            Entry(id: "afternoon", tr: "öğleden sonra", nl: "de middag", en: "the afternoon", face: "öğleden sonra", dutch: "Ik werk in de middag.", english: "I work in the afternoon.", translation: "Öğleden sonra çalışıyorum.", tip: "Afternoon/middag öğleden sonra demektir. In the afternoon/in de middag kalıplarını birlikte öğren."),
            Entry(id: "evening", tr: "akşam", nl: "de avond", en: "the evening", face: "akşam", dutch: "Ik leer in de avond.", english: "I learn in the evening.", translation: "Akşam öğreniyorum.", tip: "Evening/avond akşam demektir. Hollandacada in de avond, İngilizcede in the evening kullanılır."),
        ]),
        Group(id: "time-basics", title: "Gece, dün ve hafta", entries: [
            Entry(id: "night", tr: "gece", nl: "de nacht", en: "the night", face: "gece", dutch: "De nacht is koud.", english: "The night is cold.", translation: "Gece soğuk.", tip: "Night/nacht gecedir. De nacht is koud cümlesinde is, gecenin nasıl olduğunu belirtir."),
            Entry(id: "yesterday", tr: "dün", nl: "gisteren", en: "yesterday", face: "dün", dutch: "Gisteren was het maandag.", english: "Yesterday was Monday.", translation: "Dün pazartesiydi.", tip: "Yesterday/gisteren dün demektir. Was burada geçmiş zamanı anlatır: is yerine was kullanınca pazartesiydi deriz."),
            Entry(id: "week", tr: "hafta", nl: "de week", en: "the week", face: "hafta", dutch: "Een week heeft zeven dagen.", english: "A week has seven days.", translation: "Bir haftada yedi gün vardır.", tip: "Week hafta demektir. Day/dag gün, days/dagen günlerdir. Has/heeft burada bir haftanın yedi günü olduğunu anlatır."),
        ]),
        Group(id: "frequency-1", title: "Ne sıklıkla yapıyorsun?", entries: [
            Entry(id: "always", tr: "her zaman", nl: "altijd", en: "always", face: "her zaman", dutch: "Ik drink altijd water.", english: "I always drink water.", translation: "Her zaman su içerim.", tip: "Always/altijd her zaman demektir. İngilizcede I always drink, Hollandacada ik drink altijd sırasını karşılaştır."),
            Entry(id: "often", tr: "sık sık", nl: "vaak", en: "often", face: "sık sık", dutch: "Ik lees vaak.", english: "I often read.", translation: "Sık sık okurum.", tip: "Often/vaak sık sık demektir; her zaman anlamına gelmez. İngilizcede fiilden önce, bu Hollandaca cümlede fiilden sonra gelir."),
            Entry(id: "sometimes", tr: "bazen", nl: "soms", en: "sometimes", face: "bazen", dutch: "Ik drink soms thee.", english: "I sometimes drink tea.", translation: "Bazen çay içerim.", tip: "Sometimes/soms bazen demektir. Sıklık sözcüğü alışkanlığı anlatır."),
        ]),
        Group(id: "frequency-2", title: "Alışkanlıklar ve iyi olmak", entries: [
            Entry(id: "never", tr: "hiçbir zaman, asla", nl: "nooit", en: "never", face: "hiçbir zaman, asla", dutch: "Ik drink nooit koffie.", english: "I never drink coffee.", translation: "Hiç kahve içmem.", tip: "Never/nooit zaten olumsuzdur; bu cümleye ayrıca not/niet eklemeyiz."),
            Entry(id: "usually", tr: "genellikle", nl: "meestal", en: "usually", face: "genellikle", dutch: "Ik lees meestal in de avond.", english: "I usually read in the evening.", translation: "Genellikle akşam okurum.", tip: "Usually/meestal genellikle demektir. Always/altijd kadar kesin değildir."),
            Entry(id: "good", tr: "iyi", nl: "goed", en: "good", face: "iyi", dutch: "Het boek is goed.", english: "The book is good.", translation: "Kitap iyi.", tip: "Good/goed iyi demektir. Burada kitabın nasıl olduğunu anlatır; bir eylemin nasıl yapıldığını anlatan well kullanımı ayrı öğrenilir."),
        ]),
        Group(id: "describe-1", title: "Nasıl bir şey?", entries: [
            Entry(id: "bad", tr: "kötü", nl: "slecht", en: "bad", face: "kötü", dutch: "Het weer is slecht.", english: "The weather is bad.", translation: "Hava kötü.", tip: "Bad/slecht kötü demektir. Hava için het weer kullanılır."),
            Entry(id: "big", tr: "büyük", nl: "groot", en: "big", face: "büyük", dutch: "Het huis is groot.", english: "The house is big.", translation: "Ev büyük.", tip: "Big/groot büyük demektir. Küçük için daha önce öğrendiğin small/klein kullanılır."),
            Entry(id: "new", tr: "yeni", nl: "nieuw", en: "new", face: "yeni", dutch: "De tas is nieuw.", english: "The bag is new.", translation: "Çanta yeni.", tip: "New/nieuw yeni demektir. İsimden sonra is ile kullanıldığında bu örnekte nieuw değişmez."),
        ]),
        Group(id: "feelings-1", title: "Eşyalar ve duygular", entries: [
            Entry(id: "old", tr: "eski; yaşlı", nl: "oud", en: "old", face: "eski; yaşlı", dutch: "De stoel is oud.", english: "The chair is old.", translation: "Sandalye eski.", tip: "Old/oud eşya için eski, kişi için yaşlı olabilir. Bu derste eşyanın eski olmasını anlatıyoruz."),
            Entry(id: "happy", tr: "mutlu", nl: "blij", en: "happy", face: "mutlu", dutch: "Ik ben blij.", english: "I am happy.", translation: "Mutluyum.", tip: "Happy/blij mutlu demektir. Kendi duygunu İngilizcede I am, Hollandacada ik ben ile anlat."),
            Entry(id: "sad", tr: "üzgün", nl: "verdrietig", en: "sad", face: "üzgün", dutch: "Ik ben verdrietig.", english: "I am sad.", translation: "Üzgünüm.", tip: "Sad/verdrietig üzgün demektir. Bu bir duygu anlatımıdır; özür dilemek için kullanılan sorry ile aynı değildir."),
        ]),
        Group(id: "feelings-2", title: "Nasıl hissediyorsun?", entries: [
            Entry(id: "tired", tr: "yorgun", nl: "moe", en: "tired", face: "yorgun", dutch: "Ik ben moe.", english: "I am tired.", translation: "Yorgunum.", tip: "Tired/moe yorgun demektir. Ik ben moe ile nasıl hissettiğini söyleyebilirsin."),
            Entry(id: "hungry", tr: "aç", nl: "hongerig", en: "hungry", face: "aç", dutch: "Ik ben hongerig.", english: "I am hungry.", translation: "Açım.", tip: "Hungry/hongerig aç demektir. Hollandacada günlük konuşmada ik heb honger de denir; İngilizcede I am hungry kullanılır."),
            Entry(id: "thirsty", tr: "susamış", nl: "dorstig", en: "thirsty", face: "susamış", dutch: "Ik ben dorstig.", english: "I am thirsty.", translation: "Susadım.", tip: "Thirsty/dorstig susamış demektir. Hollandacada ik heb dorst da yaygındır; İngilizcede I am thirsty kullanılır."),
        ]),
        Group(id: "people-everyday", title: "Çevremizdeki insanlar", entries: [
            Entry(id: "friend", tr: "arkadaş", nl: "de vriend", en: "the friend", face: "arkadaş", dutch: "John is mijn vriend.", english: "John is my friend.", translation: "John benim arkadaşım.", tip: "Friend/vriend arkadaş demektir. Burada romantik ilişki değil arkadaşlık anlatılıyor."),
            Entry(id: "man", tr: "erkek", nl: "de man", en: "the man", face: "erkek", dutch: "De man leest.", english: "The man reads.", translation: "Erkek okuyor.", tip: "Man yetişkin erkek demektir. De man burada koca anlamında kullanılmıyor."),
            Entry(id: "woman", tr: "kadın", nl: "de vrouw", en: "the woman", face: "kadın", dutch: "De vrouw schrijft.", english: "The woman writes.", translation: "Kadın yazıyor.", tip: "Woman/vrouw yetişkin kadın demektir. De vrouw burada eş anlamında kullanılmıyor."),
            Entry(id: "baby", tr: "bebek", nl: "de baby", en: "the baby", face: "bebek", dutch: "De baby slaapt.", english: "The baby sleeps.", translation: "Bebek uyuyor.", tip: "Baby/bebek küçük bir çocuktur. Sleeps/slaapt uyuyor demektir."),
        ]),
        Group(id: "family-children", title: "Ailede çocuklar", entries: [
            Entry(id: "son", tr: "oğul", nl: "de zoon", en: "the son", face: "oğul", dutch: "Dit is mijn zoon.", english: "This is my son.", translation: "Bu benim oğlum.", tip: "Son/zoon oğul demektir. My/mijn aile bağını belirtir; bu bir örnek konuşmacının cümlesidir."),
            Entry(id: "daughter", tr: "kız evlat", nl: "de dochter", en: "the daughter", face: "kız evlat", dutch: "Dit is mijn dochter.", english: "This is my daughter.", translation: "Bu benim kızım.", tip: "Daughter/dochter kız evlat demektir; herhangi bir kız çocuğu anlamından farklıdır."),
            Entry(id: "cousin", tr: "kuzen", nl: "de neef / de nicht", en: "the cousin", face: "kuzen", dutch: "Dit is mijn neef.", english: "This is my cousin.", translation: "Bu benim kuzenim.", tip: "Cousin kuzen demektir. Hollandacada erkek kuzen neef, kadın kuzen nicht olur; bu örnekte erkek kuzen var. Neef/nicht başka bağlamda yeğen de olabilir."),
        ]),
        Group(id: "family-adults", title: "Ailede yetişkinler", entries: [
            Entry(id: "husband", tr: "koca, erkek eş", nl: "de echtgenoot", en: "the husband", face: "koca, erkek eş", dutch: "Dit is mijn echtgenoot.", english: "This is my husband.", translation: "Bu benim kocam.", tip: "Husband/echtgenoot erkek eştir. Hollandacada mijn man da denir. Bu cümle örnek bir konuşmacıya aittir."),
            Entry(id: "wife", tr: "kadın eş", nl: "de echtgenote", en: "the wife", face: "kadın eş", dutch: "Dit is mijn echtgenote.", english: "This is my wife.", translation: "Bu benim eşim.", tip: "Wife/echtgenote kadın eştir. Hollandacada mijn vrouw da denir. Woman/vrouw tek başına kadın demektir; bağlam anlamı belirler."),
            Entry(id: "aunt", tr: "teyze, hala", nl: "de tante", en: "the aunt", face: "teyze, hala", dutch: "Mijn tante komt.", english: "My aunt comes.", translation: "Teyzem geliyor.", tip: "Aunt/tante hem teyze hem hala olabilir; bu örnekte teyze olarak çevrildi."),
            Entry(id: "uncle", tr: "dayı, amca", nl: "de oom", en: "the uncle", face: "dayı, amca", dutch: "Mijn oom belt.", english: "My uncle calls.", translation: "Amcam arıyor.", tip: "Uncle/oom hem dayı hem amca olabilir; bu örnekte amca olarak çevrildi."),
        ]),
        Group(id: "body-face", title: "Başımız ve duyularımız", entries: [
            Entry(id: "head", tr: "baş", nl: "het hoofd", en: "the head", face: "baş", dutch: "Dit is mijn hoofd.", english: "This is my head.", translation: "Bu benim başım.", tip: "Head/hoofd baş demektir. Hollandacada het hoofd kullanılır."),
            Entry(id: "hand", tr: "el", nl: "de hand", en: "the hand", face: "el", dutch: "Dit is mijn hand.", english: "This is my hand.", translation: "Bu benim elim.", tip: "Hand el demektir. Bu örnek tek bir eli anlatır."),
            Entry(id: "eye", tr: "göz", nl: "het oog", en: "the eye", face: "göz", dutch: "Dit is mijn oog.", english: "This is my eye.", translation: "Bu benim gözüm.", tip: "Eye/oog göz demektir. Hollandacada het oog kullanılır."),
            Entry(id: "ear", tr: "kulak", nl: "het oor", en: "the ear", face: "kulak", dutch: "Dit is mijn oor.", english: "This is my ear.", translation: "Bu benim kulağım.", tip: "Ear/oor kulak demektir. Hollandacada het oor kullanılır."),
        ]),
        Group(id: "body-more", title: "Vücudumuzu tanıyalım", entries: [
            Entry(id: "mouth", tr: "ağız", nl: "de mond", en: "the mouth", face: "ağız", dutch: "Dit is mijn mond.", english: "This is my mouth.", translation: "Bu benim ağzım.", tip: "Mouth/mond ağız demektir. My/mijn kendi vücudundan söz ettiğini gösterir."),
            Entry(id: "tooth", tr: "diş", nl: "de tand", en: "the tooth", face: "diş", dutch: "Dit is mijn tand.", english: "This is my tooth.", translation: "Bu benim dişim.", tip: "Tooth/tand tek bir diştir. İngilizcede çoğulu teeth, Hollandacada tanden olur."),
            Entry(id: "foot", tr: "ayak", nl: "de voet", en: "the foot", face: "ayak", dutch: "Dit is mijn voet.", english: "This is my foot.", translation: "Bu benim ayağım.", tip: "Foot/voet tek bir ayaktır. İngilizcede çoğulu feet, Hollandacada voeten olur."),
        ]),
        Group(id: "health-basic", title: "Sağlığımızı anlatmak", entries: [
            Entry(id: "doctor", tr: "doktor", nl: "de dokter", en: "the doctor", face: "doktor", dutch: "Ik bel de dokter.", english: "I call the doctor.", translation: "Doktoru arıyorum.", tip: "Doctor/dokter doktor demektir. Bu bir dil örneğidir; bellen/call telefon etmektir."),
            Entry(id: "hospital", tr: "hastane", nl: "het ziekenhuis", en: "the hospital", face: "hastane", dutch: "Ik ga naar het ziekenhuis.", english: "I go to the hospital.", translation: "Hastaneye gidiyorum.", tip: "Hospital/ziekenhuis hastane demektir. To/naar gidilen yeri gösterir."),
            Entry(id: "ill", tr: "hasta", nl: "ziek", en: "ill", face: "hasta", dutch: "Ik ben ziek.", english: "I am ill.", translation: "Hastayım.", tip: "Ill/ziek hasta demektir. İngilizcede I am sick de kullanılabilir."),
        ]),
        Group(id: "places-basic", title: "Mahalledeki yerler", entries: [
            Entry(id: "school", tr: "okul", nl: "de school", en: "the school", face: "okul", dutch: "Ik ga naar school.", english: "I go to school.", translation: "Okula gidiyorum.", tip: "School okul demektir. Okula gitmek için go to school/naar school gaan kullanılır."),
            Entry(id: "shop", tr: "mağaza, dükkân", nl: "de winkel", en: "the shop", face: "mağaza, dükkân", dutch: "De winkel is hier.", english: "The shop is here.", translation: "Mağaza burada.", tip: "Shop/winkel mağaza demektir. Here/hier burada anlamındadır."),
            Entry(id: "street", tr: "sokak", nl: "de straat", en: "the street", face: "sokak", dutch: "De straat is hier.", english: "The street is here.", translation: "Sokak burada.", tip: "Street/straat sokak demektir. Here/hier burada anlamına gelir."),
        ]),
        Group(id: "places-details", title: "Şehir ve adres", entries: [
            Entry(id: "city", tr: "şehir", nl: "de stad", en: "the city", face: "şehir", dutch: "De stad is groot.", english: "The city is big.", translation: "Şehir büyük.", tip: "City/stad şehir demektir. Big/groot büyük anlamındadır."),
            Entry(id: "address", tr: "adres", nl: "het adres", en: "the address", face: "adres", dutch: "Dit is mijn adres.", english: "This is my address.", translation: "Bu benim adresim.", tip: "Address/adres adres demektir. My/mijn kendi adresini belirtir."),
            Entry(id: "money", tr: "para", nl: "het geld", en: "the money", face: "para", dutch: "Ik heb geld.", english: "I have money.", translation: "Param var.", tip: "Money/geld para demektir. Bu örnekte a/een kullanılmaz; para sayılamayan isim olarak kullanılır."),
        ]),
        Group(id: "meals-basic", title: "Günün öğünleri", entries: [
            Entry(id: "breakfast", tr: "kahvaltı", nl: "het ontbijt", en: "the breakfast", face: "kahvaltı", dutch: "Het ontbijt is om acht uur.", english: "Breakfast is at eight.", translation: "Kahvaltı saat sekizde.", tip: "Breakfast/ontbijt kahvaltıdır. At eight/om acht uur saati belirtir."),
            Entry(id: "lunch", tr: "öğle yemeği", nl: "de lunch", en: "the lunch", face: "öğle yemeği", dutch: "De lunch is om twaalf uur.", english: "Lunch is at twelve.", translation: "Öğle yemeği saat on ikide.", tip: "Lunch öğle yemeğidir. İngilizcede bu kullanımda öğün adından önce the gerekmez."),
            Entry(id: "dinner", tr: "akşam yemeği", nl: "het avondeten", en: "the dinner", face: "akşam yemeği", dutch: "Het avondeten is om zeven uur.", english: "Dinner is at seven.", translation: "Akşam yemeği saat yedide.", tip: "Dinner burada akşam yemeğidir; Hollandacada het avondeten kullanılır."),
        ]),
        Group(id: "home-spaces", title: "Evdeki alanlar", entries: [
            Entry(id: "bedroom", tr: "yatak odası", nl: "de slaapkamer", en: "the bedroom", face: "yatak odası", dutch: "Ik slaap in de slaapkamer.", english: "I sleep in the bedroom.", translation: "Yatak odasında uyuyorum.", tip: "Bedroom/slaapkamer yatak odasıdır. In burada içinde anlamındadır."),
            Entry(id: "room", tr: "oda", nl: "de kamer", en: "the room", face: "oda", dutch: "De kamer is klein.", english: "The room is small.", translation: "Oda küçük.", tip: "Room/kamer oda demektir. Bedroom/slaapkamer ise özel olarak yatak odasıdır."),
            Entry(id: "garden", tr: "bahçe", nl: "de tuin", en: "the garden", face: "bahçe", dutch: "Ik lees in de tuin.", english: "I read in the garden.", translation: "Bahçede okuyorum.", tip: "Garden/tuin bahçe demektir. In the garden/in de tuin bahçede anlamındadır."),
        ]),
        Group(id: "questions-more", title: "Soruları genişletelim", entries: [
            Entry(id: "who", tr: "kim", nl: "wie", en: "who", face: "kim", dutch: "Wie is dat?", english: "Who is that?", translation: "O kim?", tip: "Who/wie kişi sorar. Bu soruda is özneden önce gelir."),
            Entry(id: "when", tr: "ne zaman", nl: "wanneer", en: "when", face: "ne zaman", dutch: "Wanneer kom je?", english: "When do you come?", translation: "Ne zaman geliyorsun?", tip: "When/wanneer zaman sorar. İngilizcede do you come, Hollandacada kom je sırasını kullan."),
            Entry(id: "why", tr: "neden", nl: "waarom", en: "why", face: "neden", dutch: "Waarom wacht je?", english: "Why do you wait?", translation: "Neden bekliyorsun?", tip: "Why/waarom neden sorar. Hollandacada soru sözcüğünden sonra fiil gelir: waarom wacht je?"),
            Entry(id: "which", tr: "hangi", nl: "welke", en: "which", face: "hangi", dutch: "Welke tas is nieuw?", english: "Which bag is new?", translation: "Hangi çanta yeni?", tip: "Which/welke seçenekler arasından hangisi olduğunu sorar. Burada de tas ile welke kullanılır; het isimlerinde welk de görülür."),
        ]),
        Group(id: "links-basic", title: "Cümleleri bağlayalım", entries: [
            Entry(id: "but", tr: "ama", nl: "maar", en: "but", face: "ama", dutch: "Ik ben moe, maar ik lees.", english: "I am tired, but I read.", translation: "Yorgunum ama okuyorum.", tip: "But/maar iki düşünce arasında karşıtlık kurar. Maar sonrasında bu örnekte normal cümle sırası korunur."),
            Entry(id: "or", tr: "veya", nl: "of", en: "or", face: "veya", dutch: "Wil je thee of koffie?", english: "Do you want tea or coffee?", translation: "Çay mı kahve mi istiyorsun?", tip: "Or/of iki seçenek sunar. Hollandacadaki of burada İngilizce or demektir."),
            Entry(id: "because", tr: "çünkü", nl: "omdat", en: "because", face: "çünkü", dutch: "Ik drink water omdat ik dorstig ben.", english: "I drink water because I am thirsty.", translation: "Susadığım için su içiyorum.", tip: "Because/omdat sebep bildirir. Hollandacada omdat bölümünde fiil sona gider: omdat ik dorstig ben."),
        ]),
        Group(id: "links-time", title: "Ek bilgi ve zaman", entries: [
            Entry(id: "also", tr: "de, da; ayrıca", nl: "ook", en: "also", face: "de, da; ayrıca", dutch: "Ik lees ook.", english: "I also read.", translation: "Ben de okuyorum.", tip: "Also/ook ek bilgi verir. İngilizcede I also read, Hollandacada ik lees ook sırasını karşılaştır."),
            Entry(id: "before", tr: "önce (öğle yemeğinden önce)", nl: "voor de lunch", en: "before lunch", face: "önce (öğle yemeğinden önce)", dutch: "Ik lees voor de lunch.", english: "I read before lunch.", translation: "Öğle yemeğinden önce okuyorum.", tip: "Before/voor burada zamanca önce demektir. Daha önce öğrendiğin for/voor birisi için anlamından farklıdır."),
            Entry(id: "there", tr: "orada", nl: "daar", en: "there", face: "orada", dutch: "De winkel is daar.", english: "The shop is there.", translation: "Mağaza orada.", tip: "There/daar orada demektir. Here/hier burada anlamındadır; iki konumu karşılaştır."),
        ]),
        Group(id: "greetings-more", title: "Günün selamları", entries: [
            Entry(id: "good-morning", tr: "günaydın", nl: "goedemorgen", en: "good morning", face: "günaydın", dutch: "Goedemorgen, Filiz.", english: "Good morning, Filiz.", translation: "Günaydın, Filiz.", tip: "Sabah selamlaşırken good morning/goedemorgen kullan. Morning/ochtend günün bölümüdür; goedemorgen bir selamdır."),
            Entry(id: "good-evening", tr: "iyi akşamlar", nl: "goedenavond", en: "good evening", face: "iyi akşamlar", dutch: "Goedenavond, Katya.", english: "Good evening, Katya.", translation: "İyi akşamlar, Katya.", tip: "Akşam karşılaştığında good evening/goedenavond de. Bu bir karşılama selamıdır."),
            Entry(id: "goodbye", tr: "hoşça kal, görüşürüz", nl: "tot ziens", en: "goodbye", face: "hoşça kal, görüşürüz", dutch: "Tot ziens, John.", english: "Goodbye, John.", translation: "Görüşürüz, John.", tip: "Ayrılırken goodbye/tot ziens kullan. Tot ziens birlikte bir vedalaşma ifadesidir."),
        ]),
        Group(id: "colours-neutral", title: "Siyah, beyaz ve gri", entries: [
            Entry(id: "black", tr: "siyah", nl: "zwart", en: "black", face: "siyah", dutch: "De tas is zwart.", english: "The bag is black.", translation: "Çanta siyah.", tip: "Black/zwart siyah demektir. Renk bu örnekte is fiilinden sonra gelir."),
            Entry(id: "white", tr: "beyaz", nl: "wit", en: "white", face: "beyaz", dutch: "De tafel is wit.", english: "The table is white.", translation: "Masa beyaz.", tip: "White/wit beyaz demektir. Hollandacada is sonrasında wit kullanılır."),
            Entry(id: "grey", tr: "gri", nl: "grijs", en: "grey", face: "gri", dutch: "De jas is grijs.", english: "The coat is grey.", translation: "Palto gri.", tip: "Grey/grijs gri demektir. Amerikan İngilizcesinde gray yazımı da kullanılır."),
        ]),
        Group(id: "numbers-order", title: "Sıfır ve sıra sayıları", entries: [
            Entry(id: "zero", tr: "sıfır", nl: "nul", en: "zero", face: "sıfır", dutch: "Ik heb nul appels.", english: "I have zero apples.", translation: "Sıfır elmam var.", tip: "Zero/nul sıfırdır. İngilizcede zero sonrasında apples çoğul olur; Hollandacada appels kullanılır."),
            Entry(id: "second-ordinal", tr: "ikinci", nl: "tweede", en: "second", face: "ikinci", dutch: "Dit is het tweede boek.", english: "This is the second book.", translation: "Bu ikinci kitap.", tip: "Second/tweede bir sıradaki ikinciyi belirtir. Zaman birimi second/seconde ile karıştırma."),
            Entry(id: "third-ordinal", tr: "üçüncü", nl: "derde", en: "third", face: "üçüncü", dutch: "Dit is het derde boek.", english: "This is the third book.", translation: "Bu üçüncü kitap.", tip: "Third/derde bir sıradaki üçüncüyü belirtir. Three/drie üç adettir; third/derde sıra bildirir."),
        ]),
        Group(id: "shopping-basics", title: "Alışverişte fiyat ve kasa", entries: [
            Entry(id: "price", tr: "fiyat", nl: "de prijs", en: "the price", face: "fiyat", dutch: "Wat is de prijs?", english: "What is the price?", translation: "Fiyat nedir?", tip: "Price/prijs fiyat demektir. Bir ürünün fiyatını bu soruyla sorabilirsin."),
            Entry(id: "cheap", tr: "ucuz", nl: "goedkoop", en: "cheap", face: "ucuz", dutch: "De tas is goedkoop.", english: "The bag is cheap.", translation: "Çanta ucuz.", tip: "Cheap/goedkoop ucuz demektir. Expensive/duur pahalıdır; bu iki anlamı karşılaştır."),
            Entry(id: "checkout", tr: "kasa (ödeme yeri)", nl: "de kassa", en: "the checkout", face: "kasa (ödeme yeri)", dutch: "Ik betaal bij de kassa.", english: "I pay at the checkout.", translation: "Kasada ödeme yapıyorum.", tip: "Checkout/kassa mağazada ödeme yaptığın yerdir. At/bij burada konumu belirtir."),
        ]),
        Group(id: "school-basics", title: "Filiz ile okul kelimeleri", entries: [
            Entry(id: "teacher", tr: "öğretmen", nl: "de leraar", en: "the teacher", face: "öğretmen", dutch: "Filiz is mijn leraar.", english: "Filiz is my teacher.", translation: "Filiz benim öğretmenim.", tip: "Teacher/leraar öğretmen demektir. Kadın öğretmen için Hollandacada lerares de kullanılır; Filiz ana öğretmenimizdir."),
            Entry(id: "student", tr: "öğrenci", nl: "de leerling", en: "the student", face: "öğrenci", dutch: "De leerling leest.", english: "The student reads.", translation: "Öğrenci okuyor.", tip: "Student burada okul öğrencisidir; Hollandacada leerling kullanılır. Üniversite öğrencisi için student kelimesi de vardır."),
            Entry(id: "homework", tr: "ev ödevi", nl: "het huiswerk", en: "the homework", face: "ev ödevi", dutch: "Ik maak mijn huiswerk.", english: "I do my homework.", translation: "Ev ödevimi yapıyorum.", tip: "Homework/huiswerk ev ödevidir. İngilizcede do homework, Hollandacada huiswerk maken kullanılır."),
        ]),
        Group(id: "work-basics", title: "İş ve çalışma arkadaşları", entries: [
            Entry(id: "job", tr: "iş (meslek, çalışma yeri)", nl: "de baan", en: "the job", face: "iş (meslek, çalışma yeri)", dutch: "Ik heb een baan.", english: "I have a job.", translation: "Bir işim var.", tip: "Job/baan sahip olduğun işi anlatır. Work/werken ise çalışmak fiilidir."),
            Entry(id: "colleague", tr: "iş arkadaşı", nl: "de collega", en: "the colleague", face: "iş arkadaşı", dutch: "Dit is mijn collega.", english: "This is my colleague.", translation: "Bu benim iş arkadaşım.", tip: "Colleague/collega birlikte çalıştığın kişidir. Friend/vriend arkadaş demektir; her arkadaş iş arkadaşı değildir."),
            Entry(id: "office", tr: "ofis", nl: "het kantoor", en: "the office", face: "ofis", dutch: "Ik werk op kantoor.", english: "I work in an office.", translation: "Bir ofiste çalışıyorum.", tip: "Office/kantoor ofistir. Hollandacada op kantoor, İngilizcede in an office kullanılır."),
        ]),
        Group(id: "health-places", title: "Sağlıkta yardım istemek", entries: [
            Entry(id: "pain", tr: "ağrı", nl: "de pijn", en: "the pain", face: "ağrı", dutch: "Ik heb pijn.", english: "I am in pain.", translation: "Ağrım var.", tip: "Pain/pijn ağrı demektir. Hollandacada ik heb pijn, İngilizcede I am in pain kullanılır."),
            Entry(id: "nurse", tr: "hemşire", nl: "de verpleegkundige", en: "the nurse", face: "hemşire", dutch: "De verpleegkundige is hier.", english: "The nurse is here.", translation: "Hemşire burada.", tip: "Nurse/verpleegkundige hemşiredir. Bu kelime farklı cinsiyetlerden kişiler için kullanılabilir."),
            Entry(id: "pharmacy", tr: "eczane", nl: "de apotheek", en: "the pharmacy", face: "eczane", dutch: "Waar is de apotheek?", english: "Where is the pharmacy?", translation: "Eczane nerede?", tip: "Pharmacy/apotheek eczane demektir. Where/waar ile yerini sorabilirsin."),
        ]),
        Group(id: "health-appointments", title: "Randevu ve sağlık kelimeleri", entries: [
            Entry(id: "appointment", tr: "randevu", nl: "de afspraak", en: "the appointment", face: "randevu", dutch: "Ik heb morgen een afspraak.", english: "I have an appointment tomorrow.", translation: "Yarın bir randevum var.", tip: "Appointment/afspraak önceden belirlenen görüşmedir. Have an appointment/een afspraak hebben randevusu olmak demektir."),
            Entry(id: "medicine", tr: "ilaç", nl: "het medicijn", en: "the medicine", face: "ilaç", dutch: "Waar is het medicijn?", english: "Where is the medicine?", translation: "İlaç nerede?", tip: "Medicine/medicijn ilaç demektir. Bu örnek yalnızca ilacın yerini sormayı öğretir."),
            Entry(id: "dentist", tr: "diş hekimi", nl: "de tandarts", en: "the dentist", face: "diş hekimi", dutch: "Ik bel de tandarts.", english: "I call the dentist.", translation: "Diş hekimini arıyorum.", tip: "Dentist/tandarts diş hekimidir. Call/bellen telefon etmek anlamındadır."),
        ]),
        Group(id: "transport-actions", title: "Yola çıkalım", entries: [
            Entry(id: "drive", tr: "araç sürmek", nl: "rijden", en: "drive", face: "araç sürmek", dutch: "Ik rijd naar school.", english: "I drive to school.", translation: "Okula arabayla gidiyorum.", tip: "Drive araç sürmektir. Rijden araçla gitmek veya sürmek olabilir; ik ile rijd kullanılır. Bu örnekte arabayla gidiyoruz."),
            Entry(id: "travel", tr: "seyahat etmek", nl: "reizen", en: "travel", face: "seyahat etmek", dutch: "Ik reis met de trein.", english: "I travel by train.", translation: "Trenle seyahat ediyorum.", tip: "Travel/reizen seyahat etmektir. İngilizcede by train, Hollandacada met de trein kullanılır; ik ile reis olur."),
            Entry(id: "arrive", tr: "varmak", nl: "aankomen", en: "arrive", face: "varmak", dutch: "Ik kom om negen uur aan.", english: "I arrive at nine.", translation: "Saat dokuzda varıyorum.", tip: "Arrive/aankomen varmak demektir. Aankomen ayrılabilen bir fiildir: ik kom ... aan. Saat için at nine/om negen uur kullanılır."),
        ]),
        Group(id: "personal-details", title: "Kendimizden söz edelim", entries: [
            Entry(id: "age", tr: "yaş", nl: "de leeftijd", en: "the age", face: "yaş", dutch: "Wat is je leeftijd?", english: "What is your age?", translation: "Yaşın kaç?", tip: "Age/leeftijd yaş demektir. Your/je burada senin anlamındadır; soru yaşını sorar. İngilizcede How old are you? ve Hollandacada Hoe oud ben je? de sık kullanılır."),
            Entry(id: "country", tr: "ülke", nl: "het land", en: "the country", face: "ülke", dutch: "Dit is mijn land.", english: "This is my country.", translation: "Bu benim ülkem.", tip: "Country/land ülke demektir. My/mijn kişinin kendi ülkesini belirtir."),
            Entry(id: "language", tr: "dil", nl: "de taal", en: "the language", face: "dil", dutch: "Ik leer een taal.", english: "I learn a language.", translation: "Bir dil öğreniyorum.", tip: "Language/taal dil demektir. Learn/leren öğrenmektir; ik ile leer kullanılır."),
        ]),
        Group(id: "contact-details", title: "İletişim bilgilerimiz", entries: [
            Entry(id: "email", tr: "e-posta", nl: "de e-mail", en: "the email", face: "e-posta", dutch: "Ik schrijf een e-mail.", english: "I write an email.", translation: "Bir e-posta yazıyorum.", tip: "Email/e-mail bir e-posta iletisidir. İngilizcede sesli sesle başladığı için an email, Hollandacada een e-mail kullanılır."),
            Entry(id: "phone-number", tr: "telefon numarası", nl: "het telefoonnummer", en: "the phone number", face: "telefon numarası", dutch: "Dit is mijn telefoonnummer.", english: "This is my phone number.", translation: "Bu benim telefon numaram.", tip: "Phone number/telefoonnummer telefon numarasıdır. İngilizcede iki kelime, Hollandacada tek kelime olarak yazılır."),
            Entry(id: "person", tr: "kişi", nl: "de persoon", en: "the person", face: "kişi", dutch: "Ik ken die persoon.", english: "I know that person.", translation: "O kişiyi tanıyorum.", tip: "Person/persoon kişi demektir. İngilizce know hem bilmek hem tanımaktır; Hollandacada bir kişiyi tanımak kennen, bilgi bilmek weten olur. Ik ile ken kullanılır. That/die burada o anlamındadır; de persoon ile die kullanılır."),
        ]),
        Group(id: "nature-basics", title: "Dışarıya bakalım", entries: [
            Entry(id: "tree", tr: "ağaç", nl: "de boom", en: "the tree", face: "ağaç", dutch: "De boom is groot.", english: "The tree is big.", translation: "Ağaç büyük.", tip: "Tree/boom ağaç demektir. Big/groot büyük anlamındadır."),
            Entry(id: "sun", tr: "güneş", nl: "de zon", en: "the sun", face: "güneş", dutch: "Ik zie de zon.", english: "I see the sun.", translation: "Güneşi görüyorum.", tip: "Sun/zon güneştir. See/zien görmek demektir; ik ile zie kullanılır."),
            Entry(id: "wind", tr: "rüzgâr", nl: "de wind", en: "the wind", face: "rüzgâr", dutch: "De wind is koud.", english: "The wind is cold.", translation: "Rüzgâr soğuk.", tip: "Wind iki dilde de rüzgâr demektir; telaffuzları farklıdır. Cold/koud soğuk anlamındadır."),
        ]),
    ]
}
// END GENERATED A1 GAP GROUPS
