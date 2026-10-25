import Foundation
@main struct ReconstructionStoreTests {
    @MainActor static func main() throws {
        let suite = "adim.reconstruction.tests." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let phrase = Phrase(target: "Ik zie Ece.", turkish: "Ece’yi görüyorum.", tip: "", alternatives: [])
        let lesson = Lesson(id: "test-nl", language: .dutch, level: .a1, title: "Test", subtitle: "", icon: "book", phrases: [phrase])
        let progress = ProgressRecord(completed: [lesson.id], practiceDays: ["2026-10-22"], skills: [:])
        defaults.set(try JSONEncoder().encode(progress), forKey: "progress")
        let before = defaults.data(forKey: "progress")
        let store = LearningStore(defaults: defaults)
        var round = SentenceAssembly(phrase: phrase)
        round.place(2)
        let first = round.submit(audioCompleted: true)!
        store.recordReconstruction(lesson: lesson, phrase: phrase, result: first, session: round.session)
        store.recordReconstruction(lesson: lesson, phrase: phrase, result: first, session: round.session)
        round.revealTranscript()
        for token in round.tokens { round.place(token.id) }
        store.recordReconstruction(lesson: lesson, phrase: phrase, result: round.submit(audioCompleted: true)!, session: round.session)
        precondition(store.practiceHistory.items.count == 1, "Help on retry must not create another evidence item")
        let evidence = store.practiceHistory.items.values.first!
        precondition(evidence.attempts.count == 1 && !evidence.attempts[0].correct)
        precondition(evidence.skill == nil && evidence.wordID == nil && evidence.format == .listeningWordBank)
        var assisted = SentenceAssembly(phrase: phrase)
        assisted.useReadingAlternative()
        for token in assisted.tokens { assisted.place(token.id) }
        store.recordReconstruction(lesson: lesson, phrase: phrase, result: assisted.submit(audioCompleted: false)!, session: assisted.session)
        let reopened = LearningStore(defaults: defaults)
        precondition(reopened.practiceHistory.items.count == 2)
        precondition(reopened.practiceHistory.items.values.filter { $0.format == .readingWordBank }.allSatisfy { !$0.attempts[0].independent })
        precondition(reopened.practiceHistory.items.values.allSatisfy { $0.language == .dutch })
        precondition(defaults.data(forKey: "progress") == before, "Optional practice must preserve completion, days and skill credit")
        print("Reconstruction store checks passed: persistence, session/retry deduplication, reading fallback, separate evidence and unchanged progress.")
    }
}
