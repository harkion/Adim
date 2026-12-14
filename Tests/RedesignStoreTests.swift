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
        store.finish(started); let days = store.progress.practiceDays
        let count = store.motivation.awards.count
        store.finish(started)
        precondition(store.progress.practiceDays == days)
        precondition(store.motivation.awards.count == count)
        let first = nl[0]
        for lesson in first.lessons { store.finish(lesson) }
        var round = TopicRecap(unit: first)
        for _ in 0..<6 { round.submit(correct: true); round.advance() }
        store.finishRecap(round, unit: first)
        precondition(store.needsStory(first) && !store.isOpen(nl[1]))
        defaults.set(try JSONEncoder().encode(StoryState(completed: true)), forKey: "story.v1." + first.id)
        precondition(!store.needsStory(first))
        precondition(store.needsStory(units.first { $0.language == .english && $0.level == .a1 }!))
        store.finishRecap(round, unit: first)
        defaults.removeObject(forKey: "story.v1." + first.id)
        precondition(!store.needsStory(first))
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
        // A sheet may be recreated whenever recording an answer publishes store changes.
        // Both entry points retain this object, including submitted feedback and position.
        for course in [LearningLanguage.dutch, .english] {
            let topic = units.first { $0.language == course && $0.level == .a1 }!
            let active = TopicRecapSession(unit: topic)
            let identity = active.id
            for index in 0..<6 {
                let question = active.round.question!
                precondition(active.round.index == index)
                active.round.substituted = question.skill == .listening
                active.round.assisted = index == 0
                active.answer = question.skill == .reading ? question.phrase.turkish : question.phrase.target
                active.correct = store.submitRecap(&active.round, answer: active.answer)!
                let recreatedPresentation = active
                precondition(recreatedPresentation.id == identity)
                precondition(recreatedPresentation.round.submitted && recreatedPresentation.correct)
                precondition(store.submitRecap(&active.round, answer: active.answer) == nil)
                recreatedPresentation.round.advance()
                precondition(active.round.index == index + 1)
            }
            precondition(active.round.finished && active.round.passed && active.round.independentCount == 5)
            let retry = TopicRecap(unit: topic, session: active.round.session)
            precondition(retry.index == 0 && retry.session == active.round.session)
        }
        let reopened = LearningStore(defaults: defaults)
        precondition(reopened.topicProgress.passed[first.id] == date)
        precondition(reopened.progress.practiceDays == days)
        precondition(reopened.motivation.awards.count == store.motivation.awards.count)
        store.language = .english
        precondition(store.topicProgress.passed.keys.allSatisfy { !$0.hasPrefix("en-GB") })
        precondition(store.motivation.awards["en-GB:first"] == nil)
        let dining = nl.first { $0.id.hasSuffix(":dining") }!
        let original = dining.lessons.prefix(3)
        for lesson in original { store.finish(lesson) }
        precondition(!store.readyForStory(dining))
        defaults.set(try JSONEncoder().encode(StoryState(index: 2)), forKey: "story.v1." + dining.id)
        precondition(!LearningStore(defaults: defaults).readyForStory(dining))
        defaults.removeObject(forKey: "a1.storyAccessBeforeDepth.v1") // Simulate the pre-expansion store.
        let resumed = LearningStore(defaults: defaults)
        precondition(resumed.readyForStory(dining) && resumed.needsStory(dining))
        precondition(!resumed.progress.completed.contains(dining.lessons.last!.id))
        defaults.set(try JSONEncoder().encode(StoryState(completed: true)), forKey: "story.v1." + dining.id)
        precondition(resumed.readyForStory(dining) && !resumed.needsStory(dining))
        print("Redesign store checks passed: migration preserves old data; same-day repeats, recap dates and awards deduplicate; relaunch persists; languages isolated.")
    }
}
