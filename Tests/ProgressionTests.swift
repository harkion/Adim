import Foundation
@main struct ProgressionTests {
    static func main() throws {
        let bundled = try JSONDecoder().decode([Lesson].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        let lessons = A1Foundations.lessons + bundled + A1Expansion.lessons
        let units = TopicUnit.make(lessons)
        precondition(units.flatMap(\.lessons).count == lessons.count)
        precondition(Set(units.flatMap(\.lessons).map(\.id)).count == lessons.count)
        let nl = units.filter { $0.language == .dutch && $0.level == .a1 }
        let en = units.filter { $0.language == .english && $0.level == .a1 }
        precondition((nl + en).allSatisfy { !$0.id.hasPrefix("topic:") }, "Every A1 lesson has an explicit topic")
        for course in [nl, en] {
            print(course.count, course.flatMap(\.lessons).count)
            let extra = course.flatMap(\.lessons).filter { $0.id.contains("-foundation-extra-") }
            precondition(extra.count == 133)
            for lesson in extra {
                precondition(lesson.practiceSteps.count == 13 && lesson.practiceSteps.first?.skill == nil)
                for skill in [ExerciseKind.reading, .listening, .speaking, .writing] {
                    precondition(lesson.practiceSteps.filter { $0.skill == skill }.count == 3)
                }
                precondition(LessonCards.words(for: lesson).map { $0.word(lesson.language) } == lesson.phrases.map(\.target))
            }
            let stories = course.compactMap(ReadingStory.init)
            precondition(stories.count == course.count)
            precondition(stories.prefix(3).map(\.title) == ["İlk merhaba", "Küçük bir rica", "Sessiz bir sabah"])
            precondition(stories.compactMap(\.preview).count == 3)
            for story in stories {
                precondition(story.dialogue(at: 0) != nil && story.dialogue(at: story.lines.count) == nil)
                for (i, line) in story.lines.enumerated() {
                    let isDialogue = !line[0].hasPrefix("!") && !line[0].hasPrefix("?")
                    precondition((story.dialogue(at: i) != nil) == isDialogue)
                    if isDialogue { precondition(story.dialogue(at: i)?.text == line[1]) }
                }
                let unit = story.unit
                let all = Set(unit.lessons.map(\.id))
                guard case .lesson(let first) = unit.continuation(completed: [], needsStory: true),
                      first.id == unit.lessons.first?.id,
                      case .story(let next) = unit.continuation(completed: all, needsStory: true),
                      next.id == story.id,
                      case .recap(let recap) = unit.continuation(completed: all, needsStory: false),
                      recap.id == unit.id else { fatalError(unit.id) }
                precondition((3...5).contains(story.words.count), story.title)
                var game = PictureMatch(words: story.words)
                for word in story.words {
                    _ = game.choose(word.id + ":picture")
                    _ = game.choose(word.id + ":word")
                    game = try JSONDecoder().decode(PictureMatch.self, from: JSONEncoder().encode(game))
                }
                precondition(game.complete)
                precondition(story.lines.filter { $0[0].hasPrefix("!") }.count == 1)
                precondition(story.lines.flatMap { $0 }.filter { $0.contains("✓") }.count == 1)
            }
            var returning = TopicProgress()
            for old in course.prefix(13) { returning.passed[old.id] = Date() }
            precondition(course.count == 46 && returning.isOpen(course[13], among: units))
            precondition(!returning.isOpen(course[14], among: units))
            precondition(course.flatMap(\.lessons).count == 353)
            for topic in course.suffix(33) {
                precondition(returning.isOpen(topic, among: units))
                if let index = course.firstIndex(where: { $0.id == topic.id }), index + 1 < course.count {
                    precondition(!returning.isOpen(course[index + 1], among: units))
                }
                returning.passed[topic.id] = Date()
                precondition(topic.lessons.count == (topic.id.hasSuffix(":patterns") ? 5 : topic.id.hasSuffix(":dining") ? 8 : 7))
                for lesson in topic.lessons {
                    let deck = LessonCards.words(for: lesson)
                    precondition(deck.count == 3 && Set(deck.map(\.turkish)).count == 3)
                    precondition(Set(deck.map(\.english)).count == 3 && Set(deck.map(\.dutch)).count == 3)
                }
                let cards = topic.lessons.flatMap { LessonCards.words(for: $0) }
                precondition(Set(cards.map(\.id)).count == topic.lessons.count * 3)
                precondition(Set(TopicRecap(unit: topic).questions.map { $0.lesson.id }).count == min(6, topic.lessons.count))
                let sampled = (0..<40).flatMap { TopicRecap(unit: topic, session: String($0)).questions.map { $0.lesson.id } }
                precondition(Set(sampled) == Set(topic.lessons.map(\.id)))
            }
        }
        let completed = nl[2].lessons[0].id
        let progress = ProgressRecord(completed: [completed])
        var path = TopicProgress.migrating(progress: progress, history: PracticeHistory(), units: units)
        precondition(path.isOpen(nl[0], among: units))
        precondition(path.isOpen(nl[2], among: units))
        precondition(!path.isOpen(nl[3], among: units))
        precondition(!path.isOpen(en[2], among: units))
        precondition(path.passed.isEmpty)
        var round = TopicRecap(unit: nl[0])
        precondition(round.questions.count == 6)
        for i in 0..<6 {
            if i == 0 { round.assisted = true }
            round.submit(correct: true)
            round.submit(correct: true) // double tapping must not add a result
            round.advance()
        }
        precondition(round.passed && round.independentCount == 5)
        path.passed[nl[0].id] = Date()
        precondition(path.isOpen(nl[1], among: units))
        var retry = TopicRecap(unit: nl[0])
        retry.submit(correct: false)
        retry.submit(correct: true)
        precondition(retry.independentCount == 0)
        var failed = TopicRecap(unit: nl[0])
        for i in 0..<6 {
            failed.assisted = i < 2
            failed.submit(correct: true); failed.advance()
        }
        precondition(!failed.passed && failed.independentCount == 4)
        let retrySession = TopicRecap(unit: nl[0], session: failed.session)
        precondition(retrySession.session == failed.session && retrySession.scores.isEmpty)
        let empty = TopicProgress.migrating(progress: ProgressRecord(), history: PracticeHistory(), units: units)
        precondition(empty.grandfathered.isEmpty && empty.isOpen(nl[0], among: units) && !empty.isOpen(nl[1], among: units))
        let restored = try JSONDecoder().decode(TopicProgress.self, from: JSONEncoder().encode(path))
        precondition(restored.passed.count == 1 && restored.grandfathered == path.grandfathered)
        precondition(OrchidStage.forDays(0) == 0 && OrchidStage.forDays(3) == 1 && OrchidStage.forDays(30) == 5)
        print("Progression checks passed: coverage, migration, isolation, first attempts, hints, threshold and persistence.")
    }
}
