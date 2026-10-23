import SwiftUI
import Security
import WidgetKit

@MainActor final class LearningStore: ObservableObject {
    @Published var language: LearningLanguage { didSet { defaults.set(language.rawValue, forKey: "language") } }
    @Published private(set) var progress: ProgressRecord
    @Published private(set) var practiceHistory: PracticeHistory
    @Published var level: CEFR = .a1
    private let defaults: UserDefaults
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        language = LearningLanguage(rawValue: defaults.string(forKey: "language") ?? "") ?? .dutch
        progress = defaults.data(forKey: "progress").flatMap { try? JSONDecoder().decode(ProgressRecord.self, from: $0) } ?? ProgressRecord()
        practiceHistory = defaults.data(forKey: "practiceHistory.v1").flatMap { try? JSONDecoder().decode(PracticeHistory.self, from: $0) } ?? PracticeHistory()
        publishStreak()
    }
    @Published private var ordering: [String] = []
    var lessons: [Lesson] {
        let list = Curriculum.lessons.filter { $0.language == language && $0.level == level }
        return list.sorted { left, right in
            let a = progress.completed.contains(left.id), b = progress.completed.contains(right.id)
            if a != b { return !a }
            let x = ordering.firstIndex(of: left.id) ?? list.firstIndex(where: { $0.id == left.id }) ?? 0
            let y = ordering.firstIndex(of: right.id) ?? list.firstIndex(where: { $0.id == right.id }) ?? 0
            return x < y
        }
    }
    func sessionLesson(_ lesson: Lesson) -> Lesson {
        let key = "order:" + lesson.id
        let previous = defaults.stringArray(forKey: key) ?? lesson.phrases.map(\.target)
        let order = progress.completed.contains(lesson.id) ? PracticeOrder.next(lesson.phrases.map(\.target), avoiding: previous) : lesson.phrases.map(\.target)
        defaults.set(order, forKey: key)
        return Lesson(id: lesson.id, language: lesson.language, level: lesson.level, title: lesson.title, subtitle: lesson.subtitle, icon: lesson.icon, phrases: order.compactMap { name in lesson.phrases.first { $0.target == name } })
    }
    var languageCompleted: Int { Curriculum.lessons.filter { $0.language == language && progress.completed.contains($0.id) }.count }
    var practicedToday: Bool { progress.practiceDays.contains(dayKey(Date())) }
    var streak: Int { StreakSnapshot(days: progress.practiceDays).count(on: Date()) }
    func publishStreak() {
        UserDefaults(suiteName: StreakSnapshot.group)?.set(Array(progress.practiceDays), forKey: StreakSnapshot.key)
        WidgetCenter.shared.reloadTimelines(ofKind: "AdimStreak")
    }
    func markSkill(lesson: Lesson, phrase: Phrase, kind: ExerciseKind) {
        let key = "\(lesson.language.rawValue):\(kind.rawValue)"
        progress.skills[key, default: []].insert("\(lesson.id):\(phrase.target)")
        save()
    }
    func recordPhrase(lesson: Lesson, phrase: Phrase, skill: ExerciseKind, correct: Bool, independent: Bool, session: String) {
        let entry = PracticeEvidence(id: "\(lesson.language.rawValue):phrase:\(lesson.id):\(phrase.target):\(skill.rawValue)",
            language: lesson.language, label: phrase.target, translation: phrase.turkish,
            wordID: nil, lessonID: lesson.id, skill: skill)
        record(entry, correct: correct, independent: independent, session: session)
    }
    func submitChallenge(_ round: inout LessonChallenge, lesson: Lesson, answer: String) {
        guard progress.completed.contains(lesson.id), let question = round.question,
              let score = round.submit(answer), score.firstAttempt else { return }
        recordPhrase(lesson: lesson, phrase: question.phrase, skill: question.skill,
                     correct: score.correct, independent: score.independent, session: round.sessionID)
    }
    func recordWord(_ word: PictureWord, language: LearningLanguage, correct: Bool, independent: Bool, session: String) {
        let entry = PracticeEvidence(id: "\(language.rawValue):word:\(word.id)", language: language,
            label: word.word(language), translation: word.turkish, wordID: word.id, lessonID: nil, skill: nil)
        record(entry, correct: correct, independent: independent, session: session)
    }
    private func record(_ entry: PracticeEvidence, correct: Bool, independent: Bool, session: String) {
        practiceHistory.record(entry, correct: correct, independent: independent, session: session)
        if let data = try? JSONEncoder().encode(practiceHistory) { defaults.set(data, forKey: "practiceHistory.v1") }
    }
    func recordMatch(_ game: PictureMatch, match: String?, words: [PictureWord], language: LearningLanguage, independent: Bool, session: String) {
        let ids = match.map { [$0] } ?? (game.mismatch ? game.selected.compactMap { id in game.tiles.first { $0.id == id }?.concept } : [])
        for id in Set(ids) {
            if let word = words.first(where: { $0.id == id }) {
                recordWord(word, language: language, correct: match != nil, independent: independent, session: session)
            }
        }
    }
    func skillCount(_ kind: ExerciseKind) -> Int { progress.skills["\(language.rawValue):\(kind.rawValue)"]?.count ?? 0 }
    /// Records that the learner reached the end of a lesson and updates the
    /// daily practice streak. The lesson flow requires deferred activities to
    /// be completed first. Skill mastery remains separate: a written replacement
    /// for speaking does not grant speaking mastery.
    func finish(_ lesson: Lesson) {
        ordering = PracticeOrder.next(lessons.map(\.id), avoiding: lessons.map(\.id))
        progress.completed.insert(lesson.id)
        progress.practiceDays.insert(dayKey(Date()))
        save()
        publishStreak()
    }
    func complete(_ lesson: Lesson) { finish(lesson) }
    func dayKey(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(c.year!)-\(c.month!)-\(c.day!)"
    }
    func save() { if let data = try? JSONEncoder().encode(progress) { defaults.set(data, forKey: "progress") } }
}
enum SecureToken {
    static let service = "com.adim.tutor"
    static func read() -> String {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
                                     kSecAttrAccount as String: "access", kSecReturnData as String: true]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess, let data = item as? Data else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }
    @discardableResult static func save(_ value: String) -> Bool {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: "access"]
        if value.isEmpty { let s = SecItemDelete(query as CFDictionary); return s == errSecSuccess || s == errSecItemNotFound }
        let attributes: [String: Any] = [kSecValueData as String: Data(value.utf8), kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly]
        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound { return SecItemAdd(query.merging(attributes) { _, new in new } as CFDictionary, nil) == errSecSuccess }
        return status == errSecSuccess
    }
}
