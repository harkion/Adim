import Foundation

@main struct CoreTests {
    static func main() throws {
        let url = URL(fileURLWithPath: CommandLine.arguments[1])
        let lessons = try JSONDecoder().decode([Lesson].self, from: Data(contentsOf: url))
        precondition(lessons.count == 40)
        precondition(Set(lessons.map(\.id)).count == lessons.count)
        for language in LearningLanguage.allCases {
            precondition(Set(lessons.filter { $0.language == language }.map(\.level)) == Set(CEFR.allCases))
        }
        for lesson in lessons {
            precondition(lesson.phrases.count == 3)
            precondition(Set(lesson.phrases.map(\.turkish)).count == 3)
            for phrase in lesson.phrases {
                precondition(!phrase.tip.isEmpty && !phrase.target.isEmpty)
                guard let artwork = phrase.visual?.illustration else { preconditionFailure("Missing illustration") }
                precondition(FileManager.default.fileExists(atPath: url.deletingLastPathComponent().appendingPathComponent("Artwork/\(artwork).png").path), "Missing bundled artwork: \(artwork)")
                precondition(AnswerChecker.accepts(phrase.target, phrase: phrase))
                precondition(AnswerChecker.accepts("  " + phrase.target.uppercased() + "! ", phrase: phrase))
                precondition(!AnswerChecker.accepts("", phrase: phrase))
                precondition(!AnswerChecker.accepts("unrelated answer", phrase: phrase))
                for alternative in phrase.alternatives { precondition(AnswerChecker.accepts(alternative, phrase: phrase)) }
            }
        }
        precondition(PictureWords.all.count == 60)
        precondition(Set(PictureWords.all.map(\.id)).count == 60)
        for level in CEFR.allCases {
            precondition(PictureWords.deck(level).count == 10)
            for language in LearningLanguage.allCases {
                precondition(Set(PictureWords.deck(level).map { $0.word(language) }).count == 10)
            }
        }
        let roundWords = Array(PictureWords.all.prefix(3))
        var match = PictureMatch(words: roundWords)
        precondition(match.tiles.count == 6 && Set(match.tiles.map(\.id)).count == 6)
        precondition(match.choose("apple:picture") == nil)
        precondition(match.choose("apple:picture") == nil && match.selected.count == 1)
        precondition(match.choose("bread:word") == nil && match.mismatch)
        precondition(match.choose("apple:word") == nil && match.matched.isEmpty)
        match.retry()
        for word in roundWords {
            precondition(match.choose(word.id + ":word") == nil)
            precondition(match.choose(word.id + ":picture") == word.id)
            precondition(match.choose(word.id + ":picture") == nil)
        }
        precondition(match.complete && match.matched.count == 3)
        precondition(!PictureMatch(words: roundWords).complete)
        let dutch = Phrase(target: "één", turkish: "bir", tip: "", alternatives: [])
        precondition(!AnswerChecker.accepts("een", phrase: dutch), "Diacritics can change meaning and should not be stripped")
        let name = Phrase(target: "Ik heet Ayşe", turkish: "Benim adım Ayşe", tip: "", alternatives: [])
        precondition(AnswerChecker.accepts("ik heet ayse", phrase: name))
        precondition(!AnswerChecker.accepts("ik heet fatma", phrase: name))
        let mixed = SpeechText.parts("Hello, my name is Ayşe.", locale: "en-GB")
        precondition(mixed.map(\.text).joined() == "Hello, my name is Ayşe.")
        precondition(mixed.first(where: { $0.text == "Ayşe" })?.locale == "tr-TR")
        precondition(SpeechText.parts("Ayşen", locale: "en-GB").allSatisfy { $0.locale == "en-GB" })
        precondition(SpeechText.parts("Merhaba Ayşe", locale: "tr-TR").count == 1)
        precondition(SpeechText.parts("Ik heet Ayşe", locale: "nl-NL").last?.locale == "tr-TR")
        for lesson in lessons {
            precondition(lesson.phrases.allSatisfy { $0.visual != nil && !$0.memoryCue.isEmpty })
            for _ in 0..<30 {
                let next = lesson.reordered()
                precondition(Set(next.phrases.map(\.id)) == Set(lesson.phrases.map(\.id)))
                precondition(next.phrases.map(\.id) != lesson.phrases.map(\.id))
                precondition(next.level == lesson.level && next.id == lesson.id)
            }
        }
        precondition(PracticeOrder.next([Int](), avoiding: []) == [])
        precondition(PracticeOrder.next([1], avoiding: [1]) == [1])
        let phrase = lessons[0].phrases[0]
        precondition(OfflineTeacher.questions.count == 9)
        precondition(OfflineTeacher.reply(to: "Aklımda nasıl tutarım?", phrase: phrase, language: .dutch).contains(phrase.memoryCue))
        precondition(OfflineTeacher.reply(to: "Biraz zorlanıyorum", phrase: phrase, language: .dutch).contains("doğal"))
        precondition(OfflineTeacher.reply(to: "unknown arbitrary question", phrase: phrase, language: .dutch).contains("güvenilir"))
        let namePhrase = lessons[0].phrases[1]
        let guidance = SpeechText.guidance(namePhrase.tip, phrase: namePhrase, locale: "nl-NL")
        precondition(guidance.map(\.text).joined() == namePhrase.tip)
        precondition(guidance.contains { $0.locale == "nl-NL" })
        precondition(guidance.contains { $0.locale == "tr-TR" })
        let sentence = "Örneğimiz: Ik heet Ayşe. Şimdi sen dene."
        let segments = SpeechText.guidance(sentence, phrase: namePhrase, locale: "nl-NL")
        precondition(segments.map(\.text).joined() == sentence)
        precondition(segments.first(where: { $0.text == "Ayşe" })?.locale == "tr-TR")
        var progress = ProgressRecord()
        progress.completed.insert(lessons[0].id); progress.completed.insert(lessons[0].id)
        precondition(progress.completed.count == 1)
        let restored = try JSONDecoder().decode(ProgressRecord.self, from: JSONEncoder().encode(progress))
        precondition(restored.completed == progress.completed)
        print("Core checks passed: 40 lessons, 120 expressions, all CEFR levels, answer normalization, alternatives, progress round-trip, Turkish speech segments, memory cues, non-repeating shuffle and offline help.")
    }
}
