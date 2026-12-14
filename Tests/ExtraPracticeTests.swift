import Foundation
@main struct ExtraPracticeTests {
    @MainActor static func main() throws {
        let suite = "extras." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let day = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: day)!
        let late = tomorrow.addingTimeInterval(-1)
        let lesson = Curriculum.lessons.first { $0.id == "nl-NL-foundation-greetings" }!
        let legacy = ProgressRecord(completed: [lesson.id], practiceDays: [StreakSnapshot.dayKey(day)])
        defaults.set(try JSONEncoder().encode(legacy), forKey: "progress")
        let store = LearningStore(defaults: defaults)
        precondition(store.extras(on: day) == nil && store.progress.completed.contains(lesson.id))
        store.recordPracticeDay(on: day)
        precondition(store.extras(on: day) == nil)
        store.finish(lesson, on: day)
        let plan = store.extras(on: late)!
        precondition(plan.words.count == 3 && plan.phrase != nil)
        let saved = defaults.data(forKey: "progress")
        store.endExtra(plan, activity: .cards, on: late)
        store.endExtra(plan, activity: .cards, on: late)
        precondition(defaults.data(forKey: "progress") == saved)
        let restored = LearningStore(defaults: defaults)
        precondition(restored.extras(on: late)?.remaining == [.sentence])
        restored.finish(lesson, on: late)
        precondition(restored.extras(on: late)?.remaining == [.sentence])
        restored.language = .english
        precondition(restored.extras(on: late) == nil)
        restored.finish(restored.currentUnits[0].lessons[0], on: late)
        let english = restored.extras(on: late)!
        restored.endExtra(english, activity: nil, on: late)
        precondition(restored.extras(on: late) == nil)
        restored.language = .dutch
        restored.endExtra(plan, activity: .sentence, on: late)
        precondition(restored.extras(on: late) == nil && restored.extras(on: tomorrow) == nil)
        restored.finish(lesson, on: tomorrow)
        restored.endExtra(plan, activity: nil, on: tomorrow)
        precondition(restored.extras(on: tomorrow)?.remaining.count == 2)
        let widget = StreakSnapshot(days: restored.progress.practiceDays)
        precondition(widget.count(on: tomorrow) == 2 && restored.gardenProgress.totalDays == 2)
        precondition(restored.topicProgress.passed.isEmpty && restored.practiceHistory.items.isEmpty)
        print("Extra practice passed: midnight, stale completion, dismissal, repeat, relaunch, language, widget and garden")
    }
}
