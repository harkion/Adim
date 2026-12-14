import Foundation
@main struct AchievementTests {
    @MainActor static func main() throws {
        let suite = "adim.awards." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = LearningStore(defaults: defaults)
        let nl = store.currentUnits
        let en = store.topicUnits.filter { $0.language == .english && $0.level == .a1 }
        let ids = Achievement.catalogue.map(\.id)
        precondition(ids.count == 50 && Set(ids).count == 50)
        precondition(store.motivation.awards.isEmpty)
        let first = nl[0].lessons[0]
        store.finish(first)
        store.finish(first)
        precondition(store.motivation.awards.count == 1 && store.motivation.awards["nl-NL:first"]?.date != nil)
        let word = PictureWords.all[0]
        for i in 0..<12 {
            store.recordWord(word, language: .dutch, correct: false, independent: false, session: String(i))
        }
        precondition(store.motivation.awards.count == 1)
        let words = Array(Dictionary(grouping: PictureWords.all, by: \.id).values.compactMap(\.first).prefix(250))
        precondition(words.count == 250)
        for w in words.prefix(10) {
            store.recordWord(w, language: .english, correct: false, independent: false, session: "test")
        }
        precondition(store.motivation.awards["en-GB:cards-10"]?.date != nil)
        let completed = try JSONEncoder().encode(StoryState(completed: true))
        defaults.set(completed, forKey: "story.v1." + nl[0].id)
        store.recordPracticeDay()
        store.recordPracticeDay()
        precondition(store.motivation.awards["nl-NL:stories-1"]?.date != nil)
        precondition(store.motivation.awards["nl-NL:stories-5"] == nil)
        defaults.set(try JSONEncoder().encode(StoryState(index: 2)), forKey: "story.v1." + en[0].id)
        let reopened = LearningStore(defaults: defaults)
        precondition(reopened.motivation.awards["en-GB:stories-1"] == nil)
        var history = PracticeHistory()
        var path = TopicProgress()
        let known = Date(timeIntervalSince1970: 1600000000)
        for unit in nl + en {
            defaults.set(completed, forKey: "story.v1." + unit.id)
            path.passed[unit.id] = known
        }
        for language in LearningLanguage.allCases {
            for w in words {
                let item = PracticeEvidence(id: language.rawValue + w.id, language: language, label: "", translation: "", wordID: w.id, lessonID: nil, skill: nil)
                history.record(item, correct: true, independent: false, session: "old")
            }
        }
        let days = Set((0..<300).map { StreakSnapshot.dayKey(Calendar.current.date(byAdding: .day, value: $0, to: known)!) })
        let progress = ProgressRecord(completed: Set((nl + en).flatMap(\.lessons).map(\.id)), practiceDays: days)
        let data = try JSONEncoder().encode(progress)
        defaults.set(data, forKey: "progress")
        defaults.set(try JSONEncoder().encode(path), forKey: "topicProgress.v1")
        defaults.set(try JSONEncoder().encode(history), forKey: "practiceHistory.v1")
        let full = LearningStore(defaults: defaults)
        precondition(Set(full.motivation.awards.keys) == Set(ids))
        precondition(full.motivation.awards["nl-NL:recap"]?.date == known)
        precondition(full.motivation.awards["nl-NL:ten"]?.date == nil)
        precondition(full.motivation.awards["shared:three-days"]?.date == nil)
        precondition(defaults.data(forKey: "progress") == data)
        precondition(full.streak == 0 && full.motivation.awards["shared:streak-30"] != nil)
        print("50 achievements verified across both languages and shared history")
    }
}
