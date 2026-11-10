import Foundation
@main struct CharacterRenameTests {
    @MainActor static func main() throws {
        let suite = "adim.rename.tests." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let lesson = A1Foundations.lessons.first { $0.language == .english && $0.phrases.contains { $0.target == "He is John." } }!
        let phrase = lesson.phrases.first { $0.target == "He is John." }!
        let oldID = "en-GB:phrase:\(lesson.id):He is Eren.:speaking"
        let old = PracticeEvidence(id: oldID, language: .english, label: "He is Eren.", translation: "O Eren.", wordID: nil, lessonID: lesson.id, skill: .speaking)
        var history = PracticeHistory()
        for i in 0..<3 { history.record(old, correct: false, independent: true, session: "old-\(i)") }
        defaults.set(try JSONEncoder().encode(history), forKey: "practiceHistory.v1")
        let progress = ProgressRecord(completed: [lesson.id], practiceDays: ["2026-11-01"], skills: ["en-GB:speaking": ["\(lesson.id):He is Eren."]])
        defaults.set(try JSONEncoder().encode(progress), forKey: "progress")
        let store = LearningStore(defaults: defaults)
        precondition(store.practiceHistory.items[oldID]?.label == "He is John.")
        precondition(store.practiceHistory.recommendations(language: .english, lessons: [lesson], words: []).first?.phraseIndex == 0)
        precondition(store.practiceHistory.recommendations(language: .dutch, lessons: [lesson], words: []).isEmpty)
        store.recordPhrase(lesson: lesson, phrase: phrase, skill: .speaking, correct: true, independent: true, session: "new")
        store.markSkill(lesson: lesson, phrase: phrase, kind: .speaking)
        precondition(store.practiceHistory.items.count == 1)
        precondition(store.practiceHistory.items[oldID]?.attempts.count == 4)
        precondition(store.progress.skills["en-GB:speaking"]?.count == 1)
        let reopened = LearningStore(defaults: defaults)
        precondition(reopened.progress.completed == progress.completed && reopened.progress.practiceDays == progress.practiceDays)
        precondition(reopened.practiceHistory.items[oldID]?.attempts.count == 4)
        precondition(StoryCharacter.ayse.name == "Katya" && StoryCharacter.eren.name == "John")
        precondition(StoryCharacter.ayse.rawValue == "ayse" && StoryCharacter.eren.rawValue == "eren")
        for language in LearningLanguage.allCases {
            for target in ["Katya", "John"] {
                precondition(AnswerChecker.recognitionNames(for: target) == [target])
                precondition(SpeechText.parts(target, locale: language.rawValue).allSatisfy { $0.locale == language.rawValue })
            }
        }
        precondition(CharacterNames.historyKey("Katya sees John.") == "Ece sees Eren.")
        precondition(CharacterNames.historyKey("Johnathan") == "Johnathan")
        print("Character rename checks passed: stable IDs, history continuity, skill deduplication, routing, course separation and speech hints.")
    }
}
