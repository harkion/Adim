import SwiftUI
import Security
import WidgetKit

@MainActor final class LearningStore: ObservableObject {
    @Published var language: LearningLanguage { didSet { defaults.set(language.rawValue, forKey: "language") } }
    @Published private(set) var progress: ProgressRecord
    @Published private(set) var practiceHistory: PracticeHistory
    @Published private(set) var motivation = MotivationRecord()
    @Published private(set) var garden = GardenRecord()
    @Published private(set) var topicProgress = TopicProgress()
    let topicUnits = TopicUnit.make(Curriculum.lessons)
    @Published var level: CEFR = .a1
    @Published private var extraRecords: [String: ExtraRecord] = [:] {
        didSet {
            if let data = try? JSONEncoder().encode(extraRecords) { defaults.set(data, forKey: "extraPractice.v1") }
        }
    }
    private let defaults: UserDefaults
    private var legacyStoryAccess = Set<String>()
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        extraRecords = defaults.data(forKey: "extraPractice.v1").flatMap {
            try? JSONDecoder().decode([String: ExtraRecord].self, from: $0)
        } ?? [:]
        language = LearningLanguage(rawValue: defaults.string(forKey: "language") ?? "") ?? .dutch
        progress = defaults.data(forKey: "progress").flatMap { try? JSONDecoder().decode(ProgressRecord.self, from: $0) } ?? ProgressRecord()
        practiceHistory = defaults.data(forKey: "practiceHistory.v1").flatMap { try? JSONDecoder().decode(PracticeHistory.self, from: $0) } ?? PracticeHistory()
        practiceHistory.refreshCharacterNames()
        topicProgress = defaults.data(forKey: "topicProgress.v1").flatMap { try? JSONDecoder().decode(TopicProgress.self, from: $0) }
            ?? TopicProgress.migrating(progress: progress, history: practiceHistory, units: topicUnits)
        // Snapshot only once. Reading ahead in the library after upgrading cannot bypass lessons.
        let accessKey = "a1.storyAccessBeforeDepth.v1"
        if let saved = defaults.stringArray(forKey: accessKey) {
            legacyStoryAccess = Set(saved)
        } else {
            for unit in topicUnits where unit.level == .a1 {
                let original = unit.lessons.filter { !$0.id.contains("-foundation-extra-") }
                guard original.count < unit.lessons.count,
                      original.allSatisfy({ progress.completed.contains($0.id) }),
                      let data = defaults.data(forKey: "story.v1." + unit.id) else { continue }
                let state = StoryState.load(data)
                if state.completed || state.index > 0 { legacyStoryAccess.insert(unit.id) }
            }
            defaults.set(Array(legacyStoryAccess), forKey: accessKey)
        }
        motivation = defaults.data(forKey: "motivation.v1").flatMap { try? JSONDecoder().decode(MotivationRecord.self, from: $0) } ?? MotivationRecord()
        garden = defaults.data(forKey: "garden.v1").flatMap { try? JSONDecoder().decode(GardenRecord.self, from: $0) } ?? GardenRecord()
        garden.reconcile(totalDays: progress.practiceDays.count)
        saveGarden()
        updateAwards(date: nil)
        saveTopics()
        publishStreak()
    }
    var currentUnits: [TopicUnit] { topicUnits.filter { $0.language == language && $0.level == level } }
    var currentUnit: TopicUnit? { currentUnits.first { isOpen($0) && topicProgress.passed[$0.id] == nil } }
    var nextLesson: Lesson? {
        guard let unit = currentUnit, !readyForStory(unit) else { return nil }
        return unit.lessons.first { !progress.completed.contains($0.id) }
    }
    func readyForStory(_ unit: TopicUnit) -> Bool {
        topicProgress.passed[unit.id] != nil || legacyStoryAccess.contains(unit.id) ||
            unit.lessons.allSatisfy { progress.completed.contains($0.id) }
    }
    func isOpen(_ unit: TopicUnit) -> Bool { topicProgress.isOpen(unit, among: topicUnits) }
    func canOpen(_ lesson: Lesson) -> Bool {
        progress.completed.contains(lesson.id) || topicUnits.first(where: { $0.lessons.contains { $0.id == lesson.id } }).map(isOpen) == true
    }
    func needsStory(_ unit: TopicUnit) -> Bool {
        guard unit.level == .a1, topicProgress.passed[unit.id] == nil else { return false }
        let data = defaults.data(forKey: "story.v1." + unit.id) ?? Data()
        return !StoryState.load(data).completed && ReadingStory(unit) != nil
    }
    func finishRecap(_ recap: TopicRecap, unit: TopicUnit) {
        guard !needsStory(unit), recap.passed, recap.unitID == unit.id, isOpen(unit), readyForStory(unit) else { return }
        if topicProgress.passed[unit.id] == nil { topicProgress.passed[unit.id] = Date(); saveTopics(); updateAwards(date: Date()) }
    }
    /// The first answer is recorded once; help and non-audio replacements retain their actual evidence type.
    @discardableResult func submitRecap(_ round: inout TopicRecap, answer: String) -> Bool? {
        guard !round.submitted, let question = round.question,
              !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let skill: ExerciseKind = round.substituted ? .writing : question.skill
        let correct = skill == .writing ? AnswerChecker.accepts(answer, phrase: question.phrase) : answer == question.phrase.turkish
        round.submit(correct: correct)
        recordPhrase(lesson: question.lesson, phrase: question.phrase, skill: skill,
                     correct: correct, independent: !round.assisted, session: round.session)
        return correct
    }
    var gardenProgress: GardenProgress { GardenProgress(totalDays: progress.practiceDays.count) }
    var orchidStage: Int { max(0, gardenProgress.phase.rawValue - 1) }
    func enableFlowerChallenges(at date: Date = Date()) { garden.enableChallenges(at: date); saveGarden() }
    private func saveGarden() {
        if let data = try? JSONEncoder().encode(garden) { defaults.set(data, forKey: "garden.v1") }
    }
    @Published private(set) var achievementCounts: [String: Int] = [:]
    private func updateAwards(date: Date?, cardsOnly: Bool = false) {
        var counts = achievementCounts
        var updated = motivation
        func apply(_ family: Achievement.Family, _ language: LearningLanguage?, _ count: Int,
                   earned: (Int) -> Date?) {
            for badge in Achievement.catalogue where badge.family == family && badge.language == language {
                counts[badge.id] = count
                if count >= badge.target && updated.awards[badge.id] == nil {
                    updated.award(badge.id, date: earned(badge.target))
                }
            }
        }
        for course in LearningLanguage.allCases {
            let cards = Set(practiceHistory.items.values.compactMap { entry in
                entry.language == course && !entry.attempts.isEmpty ? entry.wordID : nil
            })
            apply(.cards, course, cards.count) { _ in date }
            if cardsOnly { continue }
            let units = topicUnits.filter { $0.language == course }
            let lessons = Curriculum.lessons.filter { $0.language == course && progress.completed.contains($0.id) }
            apply(.lessons, course, Set(lessons.map(\.id)).count) { _ in date }
            for badge in Achievement.catalogue where badge.family == .levels && badge.language == course {
                let dates = units.filter { $0.level == badge.level }.compactMap { topicProgress.passed[$0.id] }
                counts[badge.id] = dates.count
                if let first = dates.min() { updated.award(badge.id, date: first) }
            }
            apply(.speech, course, motivation.spokenWords?[course.rawValue] ?? 0) { _ in date }
            let passes = units.compactMap { topicProgress.passed[$0.id] }.sorted()
            apply(.recaps, course, passes.count) { passes[$0 - 1] }
            let stories = units.filter { unit in
                guard unit.level == .a1, let data = defaults.data(forKey: "story.v1." + unit.id) else { return false }
                return StoryState.load(data).completed
            }
            apply(.stories, course, stories.count) { _ in date }
        }
        if !cardsOnly {
            let calendar = Calendar.current
            let days = progress.practiceDays.compactMap { key -> Date? in
                let parts = key.split(separator: "-").compactMap { Int($0) }
                guard parts.count == 3,
                      let day = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])),
                      dayKey(day) == key else { return nil }
                return day
            }.sorted()
            var best = 0, run = 0
            var previous: Date?
            for day in days {
                let consecutive = previous.flatMap { calendar.date(byAdding: .day, value: 1, to: $0) } == day
                run = consecutive ? run + 1 : 1
                best = max(best, run)
                previous = day
            }
            apply(.streak, nil, best) { _ in date }
            apply(.orchids, nil, gardenProgress.completedPlants) { garden.collection["orchid:\($0)"]?.date }
        }
        if counts != achievementCounts { achievementCounts = counts }
        if updated.awards.count != motivation.awards.count {
            motivation = updated
            if let data = try? JSONEncoder().encode(updated) { defaults.set(data, forKey: "motivation.v1") }
        }
    }
    private func saveTopics() {
        if let data = try? JSONEncoder().encode(topicProgress) { defaults.set(data, forKey: "topicProgress.v1") }
    }
    @Published private var ordering: [String] = []
    var lessons: [Lesson] {
        let list = Curriculum.lessons.filter { $0.language == language && $0.level == level }
        let ranks = Dictionary(uniqueKeysWithValues: ordering.enumerated().map { ($1, $0) })
        return list.enumerated().sorted { left, right in
            let a = progress.completed.contains(left.element.id)
            let b = progress.completed.contains(right.element.id)
            if a != b { return !a }
            return (ranks[left.element.id] ?? left.offset) < (ranks[right.element.id] ?? right.offset)
        }.map(\.element)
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
        guard defaults === UserDefaults.standard else { return }
        UserDefaults(suiteName: StreakSnapshot.group)?.set(Array(progress.practiceDays), forKey: StreakSnapshot.key)
        WidgetCenter.shared.reloadTimelines(ofKind: "AdimStreak")
    }
    func markSkill(lesson: Lesson, phrase: Phrase, kind: ExerciseKind) {
        let key = "\(lesson.language.rawValue):\(kind.rawValue)"
        progress.skills[key, default: []].insert("\(lesson.id):\(CharacterNames.historyKey(phrase.target))")
        save()
    }
    func recordPhrase(lesson: Lesson, phrase: Phrase, skill: ExerciseKind, correct: Bool, independent: Bool, session: String) {
        let entry = PracticeEvidence(id: "\(lesson.language.rawValue):phrase:\(lesson.id):\(CharacterNames.historyKey(phrase.target)):\(skill.rawValue)",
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
    func recordReconstruction(lesson: Lesson, phrase: Phrase, result: SentenceAssembly.Result, session: String) {
        guard result.firstAttempt else { return }
        let entry = PracticeEvidence(id: "\(lesson.language.rawValue):bank:\(lesson.id):\(CharacterNames.historyKey(phrase.target)):\(result.evidence.rawValue)",
            language: lesson.language, label: phrase.target, translation: phrase.turkish,
            wordID: nil, lessonID: lesson.id, skill: nil, format: result.evidence)
        record(entry, correct: result.correct, independent: result.independent, session: session)
    }
    func recordWord(_ word: PictureWord, language: LearningLanguage, correct: Bool, independent: Bool, session: String) {
        let entry = PracticeEvidence(id: "\(language.rawValue):word:\(word.id)", language: language,
            label: word.word(language), translation: word.turkish, wordID: word.id, lessonID: nil, skill: nil)
        record(entry, correct: correct, independent: independent, session: session)
    }
    private func record(_ entry: PracticeEvidence, correct: Bool, independent: Bool, session: String) {
        let newCard = entry.wordID != nil && practiceHistory.items[entry.id]?.attempts.first == nil
        practiceHistory.record(entry, correct: correct, independent: independent, session: session)
        if let data = try? JSONEncoder().encode(practiceHistory) { defaults.set(data, forKey: "practiceHistory.v1") }
        if newCard { updateAwards(date: Date(), cardsOnly: true) }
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
    func finish(_ lesson: Lesson, on now: Date = Date()) {
        let ids = lessons.map(\.id)
        ordering = PracticeOrder.next(ids, avoiding: ids)
        progress.completed.insert(lesson.id)
        recordPracticeDay(on: now)
        rememberLesson(lesson, on: now)
    }
    func creditSpeech(_ candidates: [String], phrase: Phrase, language: LearningLanguage, event: String) {
        let key = language.rawValue
        guard motivation.lastSpeechEvent?[key] != event,
              let accepted = candidates.prefix(5).first(where: {
                  AnswerChecker.acceptsSpoken($0, phrase: phrase, language: language)
              }) else { return }
        var words = accepted.split(whereSeparator: \.isWhitespace).filter { $0.contains { $0.isLetter || $0.isNumber } }
        if words.count >= 4, words[0].lowercased() == words[1].lowercased(),
           ["i", "we", "you", "ik", "wij", "jij"].contains(words[0].lowercased()) { words.removeFirst() }
        var updated = motivation
        var totals = updated.spokenWords ?? [:]
        totals[key, default: 0] += words.count
        updated.spokenWords = totals
        var events = updated.lastSpeechEvent ?? [:]
        events[key] = event
        updated.lastSpeechEvent = events
        let now = Date()
        for badge in Achievement.catalogue where badge.family == .speech && badge.language == language {
            achievementCounts[badge.id] = totals[key]
            if totals[key, default: 0] >= badge.target { updated.award(badge.id, date: now) }
        }
        motivation = updated
        if let data = try? JSONEncoder().encode(updated) { defaults.set(data, forKey: "motivation.v1") }
    }

    func recordPracticeDay(on now: Date = Date()) {
        let hour = Calendar.current.component(.hour, from: now)
        let key = (5..<10).contains(hour) ? "shared:morning" : (hour >= 21 || hour == 0 ? "shared:night" : nil)
        if let key, motivation.awards[key] == nil {
            motivation.award(key, date: now)
            if let data = try? JSONEncoder().encode(motivation) { defaults.set(data, forKey: "motivation.v1") }
        }
        progress.practiceDays.insert(dayKey(now))
        garden.reconcile(totalDays: progress.practiceDays.count, earnedAt: now)
        garden.recordPractice(on: now)
        saveGarden()
        save()
        updateAwards(date: now)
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

/// Owned by the presenting screen so saving history cannot recreate the active recap.
@MainActor final class TopicRecapSession: ObservableObject, Identifiable {
    let id = UUID()
    let unit: TopicUnit
    @Published var round: TopicRecap
    @Published var answer = ""
    @Published var correct = false
    @Published var heard = false

    init(unit: TopicUnit) {
        self.unit = unit
        round = TopicRecap(unit: unit)
    }
}

struct StoryState: Codable {
    var translatedLines: Set<Int>?
    var index = 0
    var answers: [String] = []
    var bank: SentenceAssembly?
    var match: PictureMatch?
    var completed = false
    static func load(_ data: Data) -> Self {
        (try? JSONDecoder().decode(Self.self, from: data)) ?? Self()
    }
}

enum ExtraActivity: String, Codable, Identifiable {
    case cards, sentence
    var id: String { rawValue }
}

struct ExtraPractice {
    let day: String
    let lesson: Lesson
    let words: [PictureWord]
    let phrase: Phrase?
    let remaining: [ExtraActivity]
}

private struct ExtraRecord: Codable {
    let day: String
    var lessonID: String
    var finished: Set<ExtraActivity> = []
    var hidden = false
}

extension LearningStore {
    private func extraKey(_ language: LearningLanguage, _ level: CEFR) -> String {
        "extraPractice.v1." + language.rawValue + "." + level.rawValue
    }

    private func rememberLesson(_ lesson: Lesson, on date: Date) {
        let key = extraKey(lesson.language, lesson.level)
        let day = dayKey(date)
        var record = extraRecords[key]
        if record?.day != day { record = ExtraRecord(day: day, lessonID: lesson.id) }
        record?.lessonID = lesson.id
        extraRecords[key] = record
    }

    func extras(on date: Date) -> ExtraPractice? {
        let day = dayKey(date)
        guard let record = extraRecords[extraKey(language, level)], record.day == day,
              !record.hidden, progress.practiceDays.contains(day),
              progress.completed.contains(record.lessonID),
              let lesson = Curriculum.lessons.first(where: {
                  $0.id == record.lessonID && $0.language == language && $0.level == level
              }) else { return nil }
        var targets = Set<String>(), meanings = Set<String>()
        let words = Array(LessonCards.words(for: lesson).filter {
            targets.insert($0.word(language).lowercased()).inserted && meanings.insert($0.turkish.lowercased()).inserted
        }.prefix(3))
        let phrase = lesson.phrases.first { (2...10).contains($0.target.split(whereSeparator: \.isWhitespace).count) }
        var options: [ExtraActivity] = []
        if words.count >= 2 { options.append(.cards) }
        if phrase != nil { options.append(.sentence) }
        options.removeAll { record.finished.contains($0) }
        guard !options.isEmpty else { return nil }
        return ExtraPractice(day: day, lesson: lesson, words: words, phrase: phrase, remaining: options)
    }

    func endExtra(_ plan: ExtraPractice, activity: ExtraActivity?, on date: Date = Date()) {
        let key = extraKey(plan.lesson.language, plan.lesson.level)
        guard var record = extraRecords[key], record.day == plan.day,
              record.day == dayKey(date), record.lessonID == plan.lesson.id else { return }
        if let activity { record.finished.insert(activity) } else { record.hidden = true }
        extraRecords[key] = record
    }
}
