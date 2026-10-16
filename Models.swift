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
              let data = try? Data(contentsOf: url), let result = try? JSONDecoder().decode([Lesson].self, from: data) else { return A1Expansion.lessons }
        return result + A1Expansion.lessons
    }()
}
struct ProgressRecord: Codable {
    var completed: Set<String> = []
    var practiceDays: Set<String> = []
    var skills: [String: Set<String>] = [:]
}
enum PracticeStrength { case learning, needsPractice, strong }

struct PracticeEvidence: Codable, Identifiable {
    struct Attempt: Codable {
        let session: String
        let correct: Bool
        let independent: Bool
        let date: Date
    }
    let id: String
    let language: LearningLanguage
    let label: String
    let translation: String
    let wordID: String?
    let lessonID: String?
    let skill: ExerciseKind?
    var attempts: [Attempt] = []
    var strength: PracticeStrength {
        let recent = attempts.suffix(5)
        if recent.count >= 3 && recent.suffix(3).allSatisfy({ $0.correct && $0.independent }) { return .strong }
        if recent.filter({ !$0.correct }).count >= 3 { return .needsPractice }
        return .learning
    }
    var advice: String {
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
            spokenForm($0, language: language) == actual
        }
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

    private static func spokenForm(_ text: String, language: LearningLanguage) -> String {
        var value = text.replacingOccurrences(of: "≠", with: " opnotequal ").folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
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
    func word(_ language: LearningLanguage) -> String { language == .dutch ? dutch : english }
}
enum PictureWords {
    static let all: [PictureWord] = original + A1Vocabulary.cards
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
        PictureWord(id: "ticket", level: .a2, turkish: "bilet", dutch: "het kaartje", english: "the ticket", cue: "Trene binmeden biletini hazırla."),
        PictureWord(id: "station", level: .a2, turkish: "istasyon", dutch: "het station", english: "the station", cue: "İstasyonda tren bekliyorsun."),
        PictureWord(id: "umbrella", level: .a2, turkish: "şemsiye", dutch: "de paraplu", english: "the umbrella", cue: "Yağmurda şemsiyeni aç."),
        PictureWord(id: "medicine", level: .a2, turkish: "ilaç", dutch: "het medicijn", english: "the medicine", cue: "İlaçların paketlerini tanı."),
        PictureWord(id: "market", level: .a2, turkish: "pazar", dutch: "de markt", english: "the market", cue: "Pazardan meyve alıyorsun."),
        PictureWord(id: "appointment", level: .a2, turkish: "randevu", dutch: "de afspraak", english: "the appointment", cue: "Randevunun gününü hatırla."),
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
struct PictureMatch {
    struct Tile: Identifiable, Equatable {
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
        if lesson.id.hasSuffix("-a1-family") {
            return [
                PictureWord(id: "lesson-family", level: .a1, turkish: "aile", dutch: "de familie", english: "the family", cue: "", artwork: "lesson-photo-family"),
                PictureWord(id: "lesson-mother", level: .a1, turkish: "anne", dutch: "de moeder", english: "the mother", cue: "", artwork: "lesson-photo-mother"),
                PictureWord(id: "lesson-brother", level: .a1, turkish: "erkek kardeş", dutch: "de broer", english: "the brother", cue: "", artwork: "lesson-photo-brother")]
        }
        if lesson.id.hasSuffix("-a1-home") {
            return vocabulary(["glass", "washing-machine", "bucket"])
        }
        if lesson.id.hasSuffix("-a1-weather") {
            return vocabulary(["spring", "summer", "winter"])
        }
        let ids: [String]
        if lesson.id.hasSuffix("-a1-shopping") { ids = ["apple", "tomato", "carrot"] }
        else if lesson.id.hasSuffix("-a1-routine") { ids = ["bed", "pillow", "clock"] }
        else if lesson.id.hasSuffix("-a1-time") { return vocabulary(["clock", "month-1", "spring"]) }
        else if lesson.id.hasSuffix("-a1-directions") { ids = ["phone", "train", "bus"] }
        else if lesson.id.hasSuffix("-unit-introductions") { ids = ["phone", "computer", "bag"] }
        else if lesson.id == lesson.language.rawValue + "-1" || lesson.id.hasSuffix("-unit-cafe-order") { ids = ["glass", "milk", "tea"] }
        else if let grouped = groupedIDs(for: lesson) { return vocabulary(grouped) }
        else { return [] }
        return vocabulary(ids)
    }

    /// Full card groups shown when a segmented vocabulary lesson opens Kartlar.
    /// Lesson matching teaches the entire group in small consecutive rounds.
    static func deckIDs(for lesson: Lesson) -> [String]? { groupedIDs(for: lesson) }

    private static func groupedIDs(for lesson: Lesson) -> [String]? {
        let id = lesson.id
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
        if id.hasSuffix("-a1-everyday-1") { return ["shirt", "trousers", "dress", "coat", "hat", "sock", "scarf", "shoe", "wallet"] }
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
            p("Ik draag een shirt.", "I wear a shirt.", "Bir gömlek giyerim.", "Üzerindeki gömleği düşün.", "tshirt"),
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
        let receptive: [LessonPracticeStep] = phrases.indices.flatMap { i -> [LessonPracticeStep] in [ExerciseKind.reading, .listening].map { LessonPracticeStep(phraseIndex: i, skill: $0) } }
        let matching = LessonCards.words(for: self).isEmpty ? [] : [LessonPracticeStep(phraseIndex: 0, skill: nil)]
        let productive: [LessonPracticeStep] = phrases.indices.flatMap { i -> [LessonPracticeStep] in [ExerciseKind.writing, .speaking].map { LessonPracticeStep(phraseIndex: i, skill: $0) } }
        return receptive + matching + productive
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
    static let topics: [(id: String, title: String)] = [("all", "Tüm konular"), ("numbers", "Sayılar · 1–100"), ("math", "Matematik"), ("calendar", "Takvim ve mevsimler"), ("produce", "Meyve ve sebzeler"), ("home", "Ev eşyaları"), ("everyday", "Günlük yaşam")]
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
