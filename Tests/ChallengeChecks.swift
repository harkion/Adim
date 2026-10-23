import Foundation

func checkChallenges() throws {
    let phrases = [Phrase(target: "Ik zie Ece.", turkish: "Ece’yi görüyorum.", tip: "Zie görmek demektir.", alternatives: []),
                   Phrase(target: "Ik drink water.", turkish: "Su içiyorum.", tip: "Drink içmek demektir.", alternatives: [])]
    let lesson = Lesson(id: "nl-test", language: .dutch, level: .a1, title: "Test", subtitle: "", icon: "book", phrases: phrases)
    var session = LessonChallenge(lesson: lesson)
    let sessionID = session.sessionID
    precondition(session.questions.count == 4)
    precondition(session.question?.skill == .writing)
    precondition(session.submit(" ") == nil && session.attemptCount == 0)
    session.revealHelp()
    precondition(!session.usedHelp, "Help is available only after an attempt")
    let wrong = session.submit("wrong")!
    precondition(!wrong.correct && wrong.firstAttempt && wrong.independent)
    session.revealHelp()
    precondition(session.usedHelp)
    let retry = session.submit(phrases[0].target)!
    precondition(retry.correct && !retry.firstAttempt && !retry.independent)
    precondition(session.independentSuccesses == 0)
    session.advance()
    precondition(session.sessionID == sessionID && !session.usedHelp && session.attemptCount == 0)
    precondition(session.submit(phrases[1].target)!.independent)
    precondition(session.submit(phrases[1].target) == nil, "Double submission after success must do nothing")
    session.advance()
    precondition(session.question?.skill == .listening)
    precondition(session.submit(phrases[0].target) == nil, "A dictation prompt must be played first")
    session.heardPrompt = true
    precondition(session.submit(phrases[0].target)!.firstAttempt)
    session.advance()
    session.heardPrompt = true
    _ = session.submit(phrases[1].target)
    session.advance()
    precondition(session.finished && session.independentSuccesses == 3)
    precondition(session.submit("anything") == nil)
    var empty = LessonChallenge(lesson: Lesson(id: "empty", language: .dutch, level: .a1, title: "", subtitle: "", icon: "", phrases: []))
    precondition(empty.finished && empty.submit("x") == nil)

    var history = PracticeHistory()
    let entry = PracticeEvidence(id: "nl:phrase", language: .dutch, label: phrases[0].target, translation: phrases[0].turkish, wordID: nil, lessonID: lesson.id, skill: .writing)
    history.record(entry, correct: wrong.correct, independent: wrong.independent, session: sessionID)
    history.record(entry, correct: retry.correct, independent: retry.independent, session: sessionID)
    precondition(history.items[entry.id]!.attempts.count == 1 && !history.items[entry.id]!.attempts[0].correct)
    precondition(history.recommendations(language: .dutch, lessons: [lesson], words: []).isEmpty)
    for number in 1...2 { history.record(entry, correct: false, independent: true, session: "other-\(number)") }
    let recommendations = history.recommendations(language: .dutch, lessons: [lesson], words: [])
    precondition(recommendations.count == 1)
    precondition(recommendations[0].lesson?.id == lesson.id)
    precondition(recommendations[0].phraseIndex == 0)
    precondition(history.recommendations(language: .english, lessons: [lesson], words: []).isEmpty)
    precondition(history.recommendations(language: .dutch, lessons: [], words: []).isEmpty)
    let apple = PictureWords.all.first { $0.id == "apple" }!
    let wordEvidence = PracticeEvidence(id: "nl:word:apple", language: .dutch, label: apple.word(.dutch), translation: apple.turkish, wordID: apple.id, lessonID: nil, skill: nil)
    for n in 1...3 { history.record(wordEvidence, correct: false, independent: true, session: "word-\(n)") }
    precondition(history.recommendations(language: .dutch, lessons: [], words: [apple]).first?.word?.id == "apple")
    let decoded = try JSONDecoder().decode(PracticeHistory.self, from: JSONEncoder().encode(history))
    precondition(decoded.items[entry.id]!.attempts.count == 3)
    print("Challenge checks passed: hints, retries, session identity, dictation, empty lessons, guidance routing and language isolation.")
}
