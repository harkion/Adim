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
              let data = try? Data(contentsOf: url), let result = try? JSONDecoder().decode([Lesson].self, from: data) else { return [] }
        return result
    }()
}
struct ProgressRecord: Codable {
    var completed: Set<String> = []
    var practiceDays: Set<String> = []
    var skills: [String: Set<String>] = [:]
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
}
struct SpokenPart: Equatable {
    let text: String
    let locale: String
}
enum SpeechText {
    // Explicit name boundaries avoid changing unrelated words or the written lesson.
    static func parts(_ text: String, locale: String) -> [SpokenPart] {
        let pattern = "\\b(Ayşe|Mehmet|Fatma|Ahmet|İstanbul)\\b"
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
