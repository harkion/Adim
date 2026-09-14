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

struct PictureWord: Identifiable, Equatable {
    let id: String
    let level: CEFR
    let turkish: String
    let dutch: String
    let english: String
    let cue: String
    var imageName: String { "card-" + id }
    func word(_ language: LearningLanguage) -> String { language == .dutch ? dutch : english }
}
enum PictureWords {
    static let all: [PictureWord] = [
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
