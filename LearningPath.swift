import Foundation

/// Stable semantic groups. IDs are independent of presentation order and lesson completion.
struct TopicUnit: Identifiable {
    let id: String
    let title: String
    let language: LearningLanguage
    let level: CEFR
    let lessons: [Lesson]
    private static let groups: [(String, String, [String])] = [
        ("introductions", "Tanışalım", ["0", "unit-introductions", "foundation-greetings", "foundation-greetings-more", "foundation-people", "foundation-together", "foundation-being", "foundation-grammar-pronouns", "foundation-personal-details", "foundation-contact-details"]),
        ("needs", "İstekler ve iletişim", ["foundation-having", "foundation-requests", "foundation-grammar-requests", "foundation-communication-1", "foundation-communication-2", "foundation-communication-3"]),
        ("daily", "Günlük işler", ["foundation-actions-learning", "foundation-actions-day", "foundation-verbs-1", "foundation-verbs-2", "foundation-verbs-3", "foundation-verbs-4", "foundation-verbs-5", "foundation-daily-actions-1", "foundation-daily-actions-2", "foundation-daily-actions-3", "foundation-daily-actions-4", "a1-routine"]),
        ("family", "Aile ve yakınlarımız", ["foundation-family-1", "foundation-family-2", "foundation-family-children", "foundation-family-adults", "foundation-people-everyday", "a1-family"]),
        ("home", "Evde yaşam", ["foundation-places", "foundation-home-spaces", "foundation-verbs-7", "a1-home", "a1-household-1", "a1-household-2", "a1-household-3", "a1-household-4"]),
        ("food", "Yemek ve alışveriş", ["foundation-actions-food", "foundation-meals-basic", "1", "unit-cafe-order", "foundation-verbs-8", "foundation-shopping-basics", "a1-shopping", "a1-produce-1", "a1-produce-2", "a1-everyday-2"]),
        ("descriptions", "Çevremizi anlatalım", ["foundation-description-1", "foundation-description-2", "foundation-description-3", "foundation-description-4", "foundation-describe-1", "foundation-colours-neutral", "foundation-feelings-1", "foundation-feelings-2", "foundation-nature-basics", "a1-everyday-1", "a1-everyday-5", "a1-weather"]),
        ("time", "Zaman ve alışkanlıklar", ["foundation-time-1", "foundation-time-2", "foundation-time-3", "foundation-time-4", "foundation-time-5", "foundation-day-parts", "foundation-time-basics", "foundation-frequency-1", "foundation-frequency-2", "foundation-grammar-time", "a1-time", "a1-calendar-1", "a1-calendar-2", "a1-calendar-3"]),
        ("numbers", "Sayılar ve miktarlar", ["foundation-nouns-2", "foundation-numbers-order", "a1-numbers-1", "a1-numbers-2", "a1-numbers-3", "a1-numbers-4", "a1-numbers-5", "a1-maths-1", "a1-maths-2", "foundation-grammar-comparison"]),
        ("places", "Mahalle ve yolculuk", ["foundation-location", "foundation-location-2", "foundation-location-3", "foundation-grammar-position", "foundation-nouns-1", "foundation-places-basic", "foundation-places-details", "foundation-verbs-6", "foundation-transport-actions", "2", "a1-directions", "a1-everyday-3"]),
        ("health", "Vücut ve sağlık", ["foundation-body-face", "foundation-body-more", "foundation-health-basic", "foundation-health-places", "foundation-health-appointments"]),
        ("school-work", "Okul ve iş", ["foundation-school-basics", "foundation-work-basics", "a1-everyday-4"]),
        ("sentences", "Cümleleri geliştirelim", ["foundation-grammar-articles", "foundation-grammar-questions", "foundation-questions-more", "foundation-grammar-demonstratives", "foundation-grammar-negative", "foundation-grammar-links", "foundation-links-basic", "foundation-links-time", "foundation-grammar-future", "foundation-grammar-extra-pronouns", "foundation-grammar-final"]),
        ("clothes", "Giyim alışverişi", ["foundation-clothes-pick", "foundation-clothes-try", "foundation-clothes-decide"]),
        ("rail", "Trenle yolculuk", ["foundation-rail-ticket", "foundation-rail-board", "foundation-rail-ride"]),
        ("orchids", "Hava ve bahçe", ["foundation-garden-weather", "foundation-garden-pot", "foundation-garden-care"]),
        ("housing", "Ev ve tamirat", ["foundation-housing-entry", "foundation-housing-leak", "foundation-housing-help"]),
        ("post", "Postane ve kargo", ["foundation-post-letter", "foundation-post-send", "foundation-post-delivery"]),
        ("dining", "Restoranda", ["foundation-dining-arrive", "foundation-dining-order", "foundation-dining-end"]),
        ("booking", "Randevu planlama", ["foundation-booking-call", "foundation-booking-change", "foundation-booking-arrival"]),
        ("neighbourhood", "Komşularla sohbet", ["foundation-neighbour-door", "foundation-neighbour-tea", "foundation-neighbour-garden"]),
        ("lost", "Kayıp eşya", ["foundation-lost-1", "foundation-lost-2", "foundation-lost-3"]),
        ("returns", "Ürün iadesi", ["foundation-returns-1", "foundation-returns-2", "foundation-returns-3"]),
        ("municipal", "Belediye ve formlar", ["foundation-municipal-1", "foundation-municipal-2", "foundation-municipal-3"]),
        ("payment", "Kartla ödeme", ["foundation-payment-1", "foundation-payment-2", "foundation-payment-3"]),
        ("digital", "Telefonda günlük işler", ["foundation-digital-1", "foundation-digital-2", "foundation-digital-3"]),
        ("hotel", "Otelde", ["foundation-hotel-1", "foundation-hotel-2", "foundation-hotel-3"]),
        ("airport", "Havalimanında", ["foundation-airport-1", "foundation-airport-2", "foundation-airport-3"]),
        ("library", "Kütüphanede", ["foundation-library-1", "foundation-library-2", "foundation-library-3"]),
        ("recycle", "Atık ayrıştırma", ["foundation-recycle-1", "foundation-recycle-2", "foundation-recycle-3"]),
        ("haircut", "Kuaförde", ["foundation-haircut-1", "foundation-haircut-2", "foundation-haircut-3"]),
        ("museum", "Müzede", ["foundation-museum-1", "foundation-museum-2", "foundation-museum-3"]),
        ("picnic", "Piknik hazırlığı", ["foundation-picnic-1", "foundation-picnic-2", "foundation-picnic-3"]),
    ]
    static func make(_ lessons: [Lesson]) -> [TopicUnit] {
        LearningLanguage.allCases.flatMap { language in
            CEFR.allCases.flatMap { level -> [TopicUnit] in
                let pool = lessons.filter { $0.language == language && $0.level == level }
                var used = Set<String>()
                var result: [TopicUnit] = []
                if level == .a1 {
                    for (key, title, suffixes) in groups {
                        let members = suffixes.compactMap { suffix in pool.first { $0.id == language.rawValue + "-" + suffix } }
                        guard !members.isEmpty else { continue }
                        used.formUnion(members.map(\.id))
                        result.append(TopicUnit(id: "\(language.rawValue):\(level.rawValue):\(key)", title: title, language: language, level: level, lessons: members))
                    }
                }
                // Advanced lessons each teach a specific topic. Keep those topics intact.
                for lesson in pool where !used.contains(lesson.id) {
                    result.append(TopicUnit(id: "topic:" + lesson.id, title: lesson.title, language: language, level: level, lessons: [lesson]))
                }
                return result
            }
        }
    }
}

struct TopicProgress: Codable {
    var grandfathered: Set<String> = []
    var passed: [String: Date] = [:]
    static func migrating(progress: ProgressRecord, history: PracticeHistory, units: [TopicUnit]) -> TopicProgress {
        let historyIDs = Set(history.items.values.compactMap(\.lessonID))
        let skillIDs = progress.skills.values.flatMap { $0 }
        let started = units.filter { unit in unit.lessons.contains { lesson in
            progress.completed.contains(lesson.id) || historyIDs.contains(lesson.id) || skillIDs.contains { $0.hasPrefix(lesson.id + ":") }
        } }.map(\.id)
        return TopicProgress(grandfathered: Set(started))
    }
    func isOpen(_ unit: TopicUnit, among units: [TopicUnit]) -> Bool {
        if grandfathered.contains(unit.id) || passed[unit.id] != nil { return true }
        let course = units.filter { $0.language == unit.language && $0.level == unit.level }
        guard let index = course.firstIndex(where: { $0.id == unit.id }) else { return false }
        return index == 0 || passed[course[index - 1].id] != nil
    }
}

struct TopicRecap {
    struct Question { let lesson: Lesson; let phrase: Phrase; let skill: ExerciseKind }
    let session: String
    let unitID: String
    let questions: [Question]
    var index = 0
    var assisted = false
    var substituted = false
    private(set) var scores: [Bool] = []
    var question: Question? { questions.indices.contains(index) ? questions[index] : nil }
    var submitted: Bool { scores.count > index }
    var finished: Bool { index >= questions.count }
    var independentCount: Int { scores.filter { $0 }.count }
    var passed: Bool { finished && questions.count == 6 && independentCount >= 5 }
    init(unit: TopicUnit, session: String = UUID().uuidString) {
        self.session = session
        self.unitID = unit.id
        let pool = unit.lessons.flatMap { lesson in lesson.phrases.map { (lesson, $0) } }
        // Spread across the entire unit rather than sampling only its opening lesson.
        questions = pool.isEmpty ? [] : (0..<6).map { n in
            let pair = pool[(n * pool.count / 6) % pool.count]
            return Question(lesson: pair.0, phrase: pair.1, skill: [.reading, .listening, .writing][n % 3])
        }
    }
    mutating func submit(correct: Bool) {
        guard !finished, !submitted else { return }
        scores.append(correct && !assisted)
    }
    mutating func advance() {
        guard submitted else { return }
        index += 1; assisted = false; substituted = false
    }
}

enum OrchidStage {
    static let days = [0, 3, 7, 14, 21, 30]
    static let titles = ["Küçük yapraklar", "Büyüyen yapraklar", "Çiçek sapı", "Tomurcuklar", "İlk çiçek", "Çiçek açan orkide"]
    static func forDays(_ count: Int) -> Int { days.lastIndex(where: { count >= $0 }) ?? 0 }
}

struct AchievementAward: Codable { let date: Date? }
struct MotivationRecord: Codable {
    var awards: [String: AchievementAward] = [:]
    /// Nil dates represent supported historical milestones with no known event time.
    mutating func award(_ id: String, date: Date?) {
        guard awards[id] == nil else { return }
        awards[id] = AchievementAward(date: date)
    }
}
