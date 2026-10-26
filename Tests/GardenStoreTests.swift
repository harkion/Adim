import Foundation
@main struct GardenStoreTests {
    @MainActor static func main() throws {
        let suite = "adim.garden.tests." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let calendar = Calendar.current
        func date(_ day: Int) -> Date { calendar.date(from: DateComponents(year: 2026, month: 10, day: day, hour: 12))! }
        let days = Set((1...29).map { StreakSnapshot.dayKey(date($0)) })
        let nl = Curriculum.lessons.first { $0.language == .dutch }!
        let en = Curriculum.lessons.first { $0.language == .english }!
        let saved = try JSONEncoder().encode(ProgressRecord(completed: [nl.id], practiceDays: days))
        defaults.set(saved, forKey: "progress")
        let store = LearningStore(defaults: defaults)
        precondition(defaults.data(forKey: "progress") == saved && store.garden.collection.isEmpty)
        store.enableFlowerChallenges(at: date(30))
        store.finish(nl, on: date(30))
        precondition(store.garden.collection["orchid:1"]?.date == date(30))
        store.finish(en, on: date(30))
        precondition(store.progress.practiceDays.count == 30 && store.garden.collection.count == 1)
        precondition(store.garden.challengeDays.count == 1)
        let restored = LearningStore(defaults: defaults)
        precondition(restored.garden.collection["orchid:1"]?.date == date(30))
        precondition(restored.garden.challengesEnabledAt == date(30))
        restored.finish(nl, on: date(31))
        precondition(restored.gardenProgress.phase == .seed && restored.garden.collection.count == 1)
        precondition(restored.progress.completed.contains(nl.id) && restored.progress.completed.contains(en.id))
        precondition(restored.practiceHistory.items.isEmpty, "Daily rewards must not invent skill evidence")
        print("Garden store checks passed: migration, shared-day deduplication, retained flowers, opt-in persistence, relaunch and no invented learning evidence.")
    }
}
