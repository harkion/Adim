import Foundation
@main struct AchievementTests {
    @MainActor static func main() throws {
        let suite = "adim.awards." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = LearningStore(defaults: defaults)
        let nl = store.currentUnits
        let en = store.topicUnits.filter { $0.language == .english && $0.level == .a1 }
        let lines = try String(contentsOfFile: "Audits/badges/mapping.tsv", encoding: .utf8).split(separator: "\n").dropFirst()
        let expected = Dictionary(uniqueKeysWithValues: lines.map { line in
            let fields = line.split(separator: "\t")
            return (String(fields[0]), [String(fields[2]), String(fields[3])])
        })
        for badge in Achievement.catalogue {
            precondition(expected[badge.id] == [badge.artKey, badge.ribbon], badge.id)
            precondition(FileManager.default.fileExists(atPath: "Assets.xcassets/badge-\(badge.artKey).imageset/art.png"))
        }
        let ids = Achievement.catalogue.map(\.id)
        precondition(ids.count == 74 && Set(ids).count == 74)
        precondition(store.motivation.awards.isEmpty)
        let noon = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!
        let first = nl[0].lessons[0]
        store.finish(first, on: noon)
        store.finish(first, on: noon)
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
        store.recordPracticeDay(on: noon)
        store.recordPracticeDay(on: noon)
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
        precondition(defaults.data(forKey: "progress") == data)
        precondition(full.motivation.awards.count == 52)
        precondition(full.motivation.awards["shared:morning"] == nil)
        precondition(full.streak == 0 && full.motivation.awards["shared:streak-30"] != nil)
        for hour in [1,4,10,20,5,9,21,0] {
            let time = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: noon)!
            full.recordPracticeDay(on: time)
            if hour == 20 { precondition(full.motivation.awards.count == 52) }
        }
        precondition(full.motivation.awards.count == 54)
        for unit in full.topicUnits { path.passed[unit.id] = known }
        defaults.set(try JSONEncoder().encode(path), forKey: "topicProgress.v1")
        var seed = full.motivation
        seed.spokenWords = ["nl-NL": 996, "en-GB": 996]
        defaults.set(try JSONEncoder().encode(seed), forKey: "motivation.v1")
        let advanced = LearningStore(defaults: defaults)
        precondition(advanced.motivation.awards.count == 72)
        let sample = Phrase(target: "I'm here today.", turkish: "", tip: "", alternatives: [])
        for course in LearningLanguage.allCases {
            for i in 0..<2 {
                advanced.creditSpeech(["wrong", sample.target], phrase: sample, language: course, event: "\(course.rawValue)-\(i)")
                advanced.creditSpeech([sample.target], phrase: sample, language: course, event: "\(course.rawValue)-\(i)")
            }
            advanced.creditSpeech(["wrong"], phrase: sample, language: course, event: "wrong")
            precondition(advanced.motivation.spokenWords?[course.rawValue] == 1002)
        }
        let restored = LearningStore(defaults: defaults)
        precondition(Set(restored.motivation.awards.keys) == Set(ids))
        precondition(restored.motivation.spokenWords?["nl-NL"] == 1002)
        precondition(full.motivation.awards["nl-NL:recap"]?.date == known)
        precondition(full.motivation.awards["nl-NL:ten"]?.date == nil)
        precondition(full.motivation.awards["shared:three-days"]?.date == nil)


        print("74 achievements verified across both languages and shared history")
    }
}
