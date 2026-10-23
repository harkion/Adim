import Foundation
@main struct StoreChecks {
    @MainActor static func main() throws {
        let suite = "adim.challenge.tests." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let phrase = Phrase(target: "Ik zie Ece.", turkish: "Ece’yi görüyorum.", tip: "", alternatives: [])
        let lesson = Lesson(id: "test-nl", language: .dutch, level: .a1, title: "Test", subtitle: "", icon: "book", phrases: [phrase])
        let initial = ProgressRecord(completed: [lesson.id], practiceDays: ["2026-10-22"], skills: ["nl-NL:writing": ["earlier"]])
        defaults.set(try JSONEncoder().encode(initial), forKey: "progress")
        let before = defaults.data(forKey: "progress")!
        let store = LearningStore(defaults: defaults)
        var round = LessonChallenge(lesson: lesson)
        store.submitChallenge(&round, lesson: lesson, answer: "wrong")
        round.revealHelp()
        store.submitChallenge(&round, lesson: lesson, answer: phrase.target)
        precondition(round.result == true && round.independentSuccesses == 0)
        precondition(store.practiceHistory.items.values.first!.attempts.count == 1)
        precondition(!store.practiceHistory.items.values.first!.attempts[0].correct)
        round.advance()
        round.heardPrompt = true
        store.submitChallenge(&round, lesson: lesson, answer: phrase.target)
        round.advance()
        precondition(round.finished)
        precondition(defaults.data(forKey: "progress")! == before, "Challenge must not rewrite completion or skills")
        let reopened = LearningStore(defaults: defaults)
        precondition(reopened.progress.completed == initial.completed && reopened.progress.skills == initial.skills)
        precondition(reopened.practiceHistory.items.count == 2)
        precondition(reopened.practiceHistory.entries(language: .english, strength: .learning).isEmpty)
        let locked = Lesson(id: "locked", language: .english, level: .a1, title: "", subtitle: "", icon: "", phrases: [phrase])
        var lockedRound = LessonChallenge(lesson: locked)
        store.submitChallenge(&lockedRound, lesson: locked, answer: phrase.target)
        precondition(lockedRound.attemptCount == 0 && store.practiceHistory.items.count == 2)
        print("Store checks passed: completion/skills unchanged, challenge results persist, retries deduplicated, language isolation and completion gate.")
    }
}
