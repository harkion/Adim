import SwiftUI
import Security
import WidgetKit

@MainActor final class LearningStore: ObservableObject {
    @Published var language: LearningLanguage { didSet { defaults.set(language.rawValue, forKey: "language") } }
    @Published private(set) var progress: ProgressRecord
    @Published var level: CEFR = .a1
    private let defaults: UserDefaults
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        language = LearningLanguage(rawValue: defaults.string(forKey: "language") ?? "") ?? .dutch
        progress = defaults.data(forKey: "progress").flatMap { try? JSONDecoder().decode(ProgressRecord.self, from: $0) } ?? ProgressRecord()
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
    func skillCount(_ kind: ExerciseKind) -> Int { progress.skills["\(language.rawValue):\(kind.rawValue)"]?.count ?? 0 }
    /// Records that the learner reached the end of a lesson and updates the
    /// daily practice streak. Skill mastery is recorded separately as each
    /// exercise is answered, so a lesson can be finished even when some steps
    /// were skipped without pretending those skills were mastered.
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
