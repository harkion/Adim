import Foundation
@main struct RedesignStoreTests {
    @MainActor static func main() throws {
        let suite = "adim.redesign.tests." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let units = TopicUnit.make(Curriculum.lessons)
        let nl = units.filter { $0.language == .dutch && $0.level == .a1 }
        let started = nl[2].lessons[0]
        let saved = ProgressRecord(completed: [started.id], practiceDays: ["2026-10-20", "2026-10-21", "2026-10-22"])
        let data = try JSONEncoder().encode(saved)
        defaults.set(data, forKey: "progress")
        let store = LearningStore(defaults: defaults)
        precondition(defaults.data(forKey: "progress") == data, "Migration must not rewrite old progress")
        precondition(store.isOpen(nl[2]) && !store.isOpen(nl[3]))
        precondition(store.motivation.awards["nl-NL:first"]?.date == nil)
        precondition(store.motivation.awards["shared:three-days"] != nil)
        precondition(store.orchidStage == 1)
        let count = store.motivation.awards.count
        store.finish(started); let days = store.progress.practiceDays
        store.finish(started)
        precondition(store.progress.practiceDays == days)
        precondition(store.motivation.awards.count == count)
        let first = nl[0]
        for lesson in first.lessons { store.finish(lesson) }
        var round = TopicRecap(unit: first)
        for _ in 0..<6 { round.submit(correct: true); round.advance() }
        store.finishRecap(round, unit: first)
        let date = store.topicProgress.passed[first.id]
        precondition(date != nil && store.isOpen(nl[1]))
        store.finishRecap(round, unit: first)
        precondition(store.topicProgress.passed[first.id] == date)
        var evidenceRound = TopicRecap(unit: first)
        evidenceRound.assisted = true
        let q = evidenceRound.question!
        store.submitRecap(&evidenceRound, answer: q.phrase.turkish)
        store.submitRecap(&evidenceRound, answer: q.phrase.turkish)
        precondition(evidenceRound.independentCount == 0)
        let assistedEntry = store.practiceHistory.items.values.first { $0.lessonID == q.lesson.id && $0.label == q.phrase.target && $0.skill == .reading }!
        precondition(assistedEntry.attempts.count == 1 && !assistedEntry.attempts[0].independent)
        evidenceRound.advance()
        evidenceRound.substituted = true
        let audio = evidenceRound.question!
        precondition(audio.skill == .listening)
        store.submitRecap(&evidenceRound, answer: audio.phrase.target)
        precondition(store.practiceHistory.items.values.contains { $0.label == audio.phrase.target && $0.skill == .writing })
        precondition(!store.practiceHistory.items.values.contains { $0.skill == .listening })
        var sameSession = TopicRecap(unit: first, session: evidenceRound.session)
        store.submitRecap(&sameSession, answer: sameSession.question!.phrase.turkish)
        let again = store.practiceHistory.items[assistedEntry.id]!
        precondition(again.attempts.count == 1 && !again.attempts[0].independent)
        let reopened = LearningStore(defaults: defaults)
        precondition(reopened.topicProgress.passed[first.id] == date)
        precondition(reopened.progress.practiceDays == days)
        precondition(reopened.motivation.awards.count == store.motivation.awards.count)
        store.language = .english
        precondition(store.topicProgress.passed.keys.allSatisfy { !$0.hasPrefix("en-GB") })
        precondition(store.motivation.awards["en-GB:first"] == nil)
        print("Redesign store checks passed: migration preserves old data; same-day repeats, recap dates and awards deduplicate; relaunch persists; languages isolated.")
    }
}
