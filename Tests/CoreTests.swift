import Foundation

@main struct CoreTests {
    static func main() throws {
        let spokenPairs: [(String, String, LearningLanguage, Bool)] = [
            ("Twintig euro, alstublieft.", "€20, alstublieft", .dutch, true),
            ("Twintig euro, alstublieft.", "€ 20,00 alstublieft", .dutch, true),
            ("Twenty-five euros, please.", "€25.00, please", .english, true),
            ("Twenty-five euros, please.", "€25.50, please", .english, false),
            ("Twintig euro.", "€21", .dutch, false),
            ("Twintig euro.", "-€20", .dutch, false),
            ("Twenty euros.", "€20", .english, true),
            ("Twenty euros.", "€20,000", .english, false),
            ("I am John.", "I'm John", .english, true),
            ("I do not work today.", "I don’t work today", .english, true),
            ("I don't work today.", "I do work today", .english, false),
            ("I am here.", "I'm not here", .english, false),
            ("We are ready.", "We're ready", .english, true),
            ("Ik woon hier.", "Ik ik woon hier", .dutch, true),
            ("Ik woon hier.", "Ik woon niet hier", .dutch, false),
            ("Ik woon hier.", "Ik werk hier", .dutch, false),
            ("I want two.", "I want three", .english, false),
            ("Ik heb geen kat.", "Ik heb een kat", .dutch, false),
            ("Very very good.", "Very good", .english, false),
            ("I see John.", "I see Katya", .english, false),
            ("Ik lees.", "Ik lees ik lees", .dutch, false)
        ]
        for (target,heard,language,expected) in spokenPairs {
            let phrase = Phrase(target: target, turkish: "", tip: "", alternatives: [])
            precondition(AnswerChecker.acceptsSpoken(heard, phrase: phrase, language: language) == expected, heard)
            precondition(!AnswerChecker.accepts(heard, phrase: phrase))
        }
        precondition(!SpeakingTiming.shouldFinish(elapsed: 12, quiet: 10, stableMatch: nil))
        precondition(!SpeakingTiming.shouldFinish(elapsed: 4, quiet: 1, stableMatch: 0.2))
        precondition(!SpeakingTiming.shouldFinish(elapsed: 4, quiet: 0.1, stableMatch: 2))
        precondition(SpeakingTiming.shouldFinish(elapsed: 4, quiet: 1, stableMatch: 1.3))
        precondition(SpeakingTiming.shouldFinish(elapsed: 25, quiet: 0, stableMatch: nil))
        try checkChallenges()
        let url = URL(fileURLWithPath: CommandLine.arguments[1])
        let lessons = try JSONDecoder().decode([Lesson].self, from: Data(contentsOf: url))
        precondition(lessons.count == 54)
        precondition(Set(lessons.map(\.id)).count == lessons.count)
        for language in LearningLanguage.allCases {
            precondition(Set(lessons.filter { $0.language == language }.map(\.level)) == Set(CEFR.allCases))
        }
        for lesson in lessons {
            precondition(lesson.phrases.count == 3)
            precondition(Set(lesson.phrases.map(\.turkish)).count == 3)
            for phrase in lesson.phrases {
                precondition(!phrase.tip.isEmpty && !phrase.target.isEmpty)
                guard let artwork = phrase.visual?.illustration else {
                    precondition(phrase.visual?.face != nil, "Missing lesson visual")
                    continue
                }
                let root = url.deletingLastPathComponent()
                let legacyImage = root.appendingPathComponent("Artwork/\(artwork).png")
                let catalog = root.appendingPathComponent("Assets.xcassets/\(artwork).imageset")
                let manifest = (try? Data(contentsOf: catalog.appendingPathComponent("Contents.json")))
                    .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
                let filename = (manifest?["images"] as? [[String: Any]])?.first?["filename"] as? String
                let catalogExists = filename.map { FileManager.default.fileExists(atPath: catalog.appendingPathComponent($0).path) } ?? false
                precondition(FileManager.default.fileExists(atPath: legacyImage.path) || catalogExists, "Missing bundled artwork: \(artwork)")
                precondition(AnswerChecker.accepts(phrase.target, phrase: phrase))
                precondition(AnswerChecker.accepts("  " + phrase.target.uppercased() + "! ", phrase: phrase))
                precondition(!AnswerChecker.accepts("", phrase: phrase))
                precondition(!AnswerChecker.accepts("unrelated answer", phrase: phrase))
                for alternative in phrase.alternatives { precondition(AnswerChecker.accepts(alternative, phrase: phrase)) }
            }
        }
        for lesson in lessons {
            let cards = LessonCards.words(for: lesson)
            let steps = lesson.practiceSteps
            precondition(steps.filter { $0.skill != nil }.count == lesson.phrases.count * 4)
            precondition(steps.filter { $0.skill == nil }.count == (cards.isEmpty ? 0 : 1))
            if !cards.isEmpty {
                precondition(cards.count >= 3 && Set(cards.map(\.id)).count == cards.count)
                let matchIndex = steps.firstIndex { $0.skill == nil }!
                precondition(steps[..<matchIndex].allSatisfy { $0.skill == .reading || $0.skill == .listening })
                precondition(steps[(matchIndex + 1)...].allSatisfy { $0.skill == .writing || $0.skill == .speaking })
                for card in cards {
                    let bundled = FileManager.default.fileExists(atPath: url.deletingLastPathComponent().appendingPathComponent("Assets.xcassets/\(card.imageName).imageset/Contents.json").path)
                    precondition(card.face != nil || bundled, "Missing lesson card artwork: \(card.id)")
                }
                var round = PictureMatch(words: cards)
                for card in cards { _ = round.choose(card.id + ":picture"); _ = round.choose(card.id + ":word") }
                precondition(round.complete)
            }
        }
        precondition(A1Expansion.lessons.count == 42)
        precondition(Set(A1Expansion.lessons.map(\.id)).count == 42)
        for lesson in A1Expansion.lessons {
            precondition(lesson.phrases.count == 3)
            precondition(lesson.level == .a1)
            precondition(LessonCards.topic(for: lesson) != nil)
            let cards = LessonCards.words(for: lesson)
            let deckIDs = LessonCards.deckIDs(for: lesson) ?? []
            precondition(cards.count >= 3 && deckIDs.count >= cards.count)
            precondition(Set(deckIDs).isSubset(of: Set(PictureWords.all.map(\.id))))
            precondition(Set(cards.map(\.id)).isSubset(of: Set(deckIDs)))
            precondition(Set(cards.map(\.id)) == Set(deckIDs), "Lesson matching omits linked vocabulary")
            let rounds = LessonCards.rounds(for: cards)
            precondition(rounds.flatMap { $0 }.map(\.id) == cards.map(\.id))
            precondition(rounds.allSatisfy { !$0.isEmpty && $0.count <= 5 })
            for words in rounds {
                var round = PictureMatch(words: words)
                for word in words { _ = round.choose(word.id + ":picture"); _ = round.choose(word.id + ":word") }
                precondition(round.complete)
            }
            for phrase in lesson.phrases {
                precondition(phrase.visual?.illustration != nil || phrase.visual?.face != nil)
                if let artwork = phrase.visual?.illustration {
                    let catalog = url.deletingLastPathComponent().appendingPathComponent("Assets.xcassets/\(artwork).imageset")
                    let manifest = try JSONSerialization.jsonObject(with: Data(contentsOf: catalog.appendingPathComponent("Contents.json"))) as! [String: Any]
                    let filename = (manifest["images"] as! [[String: Any]]).first!["filename"] as! String
                    precondition(FileManager.default.fileExists(atPath: catalog.appendingPathComponent(filename).path))
                }
            }
            precondition(lesson.practiceSteps.filter { $0.skill == nil }.count == 1)
        }
        precondition(LessonCards.rounds(for: []).isEmpty)
        for count in 1...25 {
            let words = Array(PictureWords.deck(.a1).prefix(count))
            let rounds = LessonCards.rounds(for: words)
            precondition(rounds.flatMap { $0 }.map(\.id) == words.map(\.id))
            precondition(rounds.allSatisfy { (1...5).contains($0.count) })
        }
        // Every A1 card must be reachable from a lesson in each language.
        let requiredCardIDs = Set(PictureWords.deck(.a1).map(\.id))
        for language in LearningLanguage.allCases {
            let a1Lessons = (lessons + A1Expansion.lessons + A1Foundations.lessons).filter { $0.level == .a1 && $0.language == language }
            let linkedIDs = Set(a1Lessons.flatMap { (LessonCards.deckIDs(for: $0) ?? []) + LessonCards.words(for: $0).map(\.id) })
            let missing = requiredCardIDs.subtracting(linkedIDs)
            precondition(missing.isEmpty, "Unlinked A1 cards in \(language): \(missing.sorted())")
            for lesson in a1Lessons {
                if let ids = LessonCards.deckIDs(for: lesson) {
                    precondition(ids.count == Set(ids).count, "Duplicate lesson card links")
                    precondition(Set(ids).isSubset(of: requiredCardIDs), "Invalid A1 lesson card link")
                }
            }
        }
        // Speech recognizers emit digits and symbols even when the learner speaks words.
        for language in LearningLanguage.allCases {
            for number in 1...100 {
                let target = A1Vocabulary.number(number, language: language == .dutch ? "nl" : "en")
                let phrase = Phrase(target: target, turkish: "", tip: "", alternatives: [])
                precondition(AnswerChecker.acceptsSpoken(String(number), phrase: phrase, language: language))
                precondition(!AnswerChecker.acceptsSpoken(String(number + 1), phrase: phrase, language: language))
            }
            let equations = A1Expansion.lessons.filter { $0.language == language && $0.id.contains("-a1-maths-") }.flatMap(\.phrases)
            let transcripts = ["2+3=5", "7-2=5", "4×3=12", "12/3=4", "8>5", "3<9"]
            for (phrase, transcript) in zip(equations, transcripts) {
                precondition(AnswerChecker.acceptsSpoken(transcript, phrase: phrase, language: language), "Rejected equation: \(transcript)")
                precondition(AnswerChecker.acceptsSpoken(phrase.target, phrase: phrase, language: language))
                precondition(!AnswerChecker.acceptsSpoken("2-3=5", phrase: phrase, language: language))
                precondition(!AnswerChecker.acceptsSpoken("", phrase: phrase, language: language))
            }
            for word in A1Vocabulary.maths {
                let phrase = Phrase(target: word.word(language), turkish: "", tip: "", alternatives: [])
                precondition(AnswerChecker.acceptsSpoken(word.face!, phrase: phrase, language: language), "Rejected math symbol \(word.id)")
            }
            let addition = equations[0]
            for wrong in ["2+3=6", "2-3=5", "2+3", "2+3≠5", "3+2=5"] {
                precondition(!AnswerChecker.acceptsSpoken(wrong, phrase: addition, language: language), "Incorrect equation accepted")
            }
            let numberLesson = A1Expansion.lessons.first { $0.language == language && $0.id.hasSuffix("-a1-numbers-1") }!
            precondition(AnswerChecker.acceptsSpoken(language == .dutch ? "Ik tel van 1 tot 20" : "I count from 1 to 20", phrase: numberLesson.phrases[0], language: language))
            let twelve = Phrase(target: language == .dutch ? "Ik heb twaalf appels." : "I have twelve apples.", turkish: "", tip: "", alternatives: [])
            precondition(AnswerChecker.acceptsSpoken(language == .dutch ? "Ik heb 12 appels" : "I have 12 apples", phrase: twelve, language: language))
            precondition(!AnswerChecker.acceptsSpoken("12", phrase: twelve, language: language))
            precondition(!AnswerChecker.accepts(language == .dutch ? "Ik heb 12 appels" : "I have 12 apples", phrase: twelve))
        }
        // Reordering uses token indices, including duplicate-spelling tokens.
        precondition(SentenceTokens.moving(2, before: 0, in: [0, 1, 2], wordCount: 3) == [2, 0, 1])
        precondition(SentenceTokens.moving(0, before: nil, in: [0, 1, 2], wordCount: 3) == [1, 2, 0])
        precondition(SentenceTokens.moving(1, before: 1, in: [0, 1], wordCount: 3) == [0, 1])
        precondition(SentenceTokens.moving(9, before: nil, in: [0], wordCount: 3) == [0])
        precondition(SentenceTokens.moving(1, before: nil, in: [0], wordCount: 3) == [0, 1])
        for language in LearningLanguage.allCases {
            let plans = ReviewPlan.a1(language: language, curriculum: lessons)
            precondition(plans.count == 5)
            precondition(plans.dropLast().allSatisfy { $0.questionCount == 6 })
            precondition(plans.last!.questionCount == 24)
            precondition(!plans[0].available(completed: []))
            precondition(!plans[0].available(completed: Set(plans[0].lessons.dropLast().map(\.id))))
            precondition(plans[0].available(completed: Set(plans[0].lessons.map(\.id))))
            for plan in plans {
                let questions = plan.questions()
                precondition(questions.count == plan.questionCount)
                precondition(Set(questions.map(\.id)).count == questions.count)
                precondition(Set(questions.map { $0.kind.rawValue }) == Set(["reading", "listening", "writing"]))
                precondition(questions.allSatisfy { $0.lesson.language == language && $0.lesson.level == .a1 })
                for lesson in plan.lessons { precondition(questions.filter { $0.lesson.id == lesson.id }.count == 2) }
            }
            let family = lessons.first { $0.language == language && $0.id.hasSuffix("-a1-family") }!
            precondition(Set(LessonCards.words(for: family).map(\.imageName)).count == 3)
        }
        let review = ReviewResult(planID: "nl-NL:mini:0", date: Date(), correct: 4, total: 6, missedLessonIDs: ["nl-NL-0"])
        let decodedReview = try JSONDecoder().decode(ReviewResult.self, from: JSONEncoder().encode(review))
        precondition(decodedReview.correct == 4 && decodedReview.missedLessonIDs == review.missedLessonIDs)
        precondition(PictureWords.all.count == 1265)
        precondition(Set(PictureWords.all.map(\.id)).count == 1265)
        for level in CEFR.allCases {
            let expected = level == .a1 ? 1219 : (level == .a2 ? 6 : 10)
            precondition(PictureWords.deck(level).count == expected)
            for language in LearningLanguage.allCases {
                precondition(Set(PictureWords.deck(level).map { $0.word(language) }).count == expected)
            }
        }
        // Every photo-backed concept must resolve to an actual bundled image.
        for word in PictureWords.all where word.face == nil {
            let catalog = url.deletingLastPathComponent().appendingPathComponent("Assets.xcassets/\(word.imageName).imageset")
            let data = try Data(contentsOf: catalog.appendingPathComponent("Contents.json"))
            let manifest = try JSONSerialization.jsonObject(with: data) as! [String: Any]
            let images = manifest["images"] as! [[String: Any]]
            let filename = images.first!["filename"] as! String
            precondition(FileManager.default.fileExists(atPath: catalog.appendingPathComponent(filename).path), "Missing card image: \(word.id)")
        }
        precondition(A1Vocabulary.numbers.count == 100)
        precondition(Set(A1Vocabulary.numbers.compactMap(\.face)) == Set((1...100).map(String.init)))
        precondition(A1Vocabulary.number(22, language: "nl") == "tweeëntwintig")
        precondition(A1Vocabulary.number(33, language: "nl") == "drieëndertig")
        precondition(A1Vocabulary.number(81, language: "nl") == "eenentachtig")
        precondition(A1Vocabulary.number(40, language: "en") == "forty")
        precondition(A1Vocabulary.number(99, language: "tr") == "doksan dokuz")
        precondition(A1Vocabulary.number(100, language: "en") == "one hundred")
        for group in 1...10 {
            let numbers = A1Vocabulary.deck(topic: "numbers", numberGroup: group)
            precondition(numbers.count == 10)
            precondition(numbers.first?.face == String((group - 1) * 10 + 1))
            precondition(numbers.last?.face == String(group * 10))
        }
        precondition(A1Vocabulary.deck(topic: "all").count == 1219)
        precondition(A1Vocabulary.deck(topic: "calendar").count == 23)
        for topic in A1Vocabulary.topics where topic.id != "all" {
            let deck = PictureWords.deck(.a1).filter { A1Vocabulary.topic(of: $0) == topic.id }
            precondition(deck.count >= 8)
            let words = Array(deck.prefix(8))
            var game = PictureMatch(words: words)
            precondition(game.tiles.count == 16)
            for word in words { _ = game.choose(word.id + ":picture"); precondition(game.choose(word.id + ":word") == word.id) }
            precondition(game.complete)
        }
        precondition(A1Vocabulary.maths.count == 9)
        let pool = A1Vocabulary.numbers
        for size in [3, 5, 8] {
            let first = PictureRounds.next(from: pool, count: size, excluding: [], remembered: [])
            let second = PictureRounds.next(from: pool, count: size, excluding: Set(first.map(\.id)), remembered: Set(first.map(\.id)))
            precondition(second.count == size && Set(second.map(\.id)).count == size)
            precondition(Set(first.map(\.id)).isDisjoint(with: Set(second.map(\.id))))
        }
        let smallPool = Array(pool.prefix(10))
        let next = PictureRounds.next(from: smallPool, count: 8, excluding: Set(smallPool.prefix(8).map(\.id)), remembered: [])
        precondition(next.count == 8 && Set(next.map(\.id)).count == 8)
        precondition(Set(smallPool.suffix(2).map(\.id)).isSubset(of: Set(next.map(\.id))))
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
        let name = Phrase(target: "Ik heet Katya", turkish: "Benim adım Katya", tip: "", alternatives: [])
        precondition(AnswerChecker.accepts("ik heet katya", phrase: name))
        precondition(!AnswerChecker.accepts("ik heet fatma", phrase: name))
        precondition(AnswerChecker.spokenWordHighlights("", target: "I see Filiz.", language: .english).isEmpty)
        precondition(AnswerChecker.spokenWordHighlights("I see", target: "I see Filiz.", language: .english) == [0, 1])
        precondition(AnswerChecker.spokenWordHighlights("I see Phyllis", target: "I see Filiz.", language: .english) == [0, 1, 2])
        precondition(AnswerChecker.spokenWordHighlights("I hear Filiz", target: "I see Filiz.", language: .english) == [0, 2])
        precondition(AnswerChecker.spokenWordHighlights("I", target: "I think I can.", language: .english).count == 1)
        precondition(AnswerChecker.spokenWordHighlights("Ik zie Jon", target: "Ik zie John.", language: .dutch) == [0, 1, 2])
        precondition(AnswerChecker.spokenWordHighlights("21", target: "twenty one", language: .english) == [0, 1], "A numeric transcript must highlight both number words")
        precondition(AnswerChecker.spokenWordHighlights("6 ÷ 2", target: "six divided by two", language: .english) == [0, 1, 2, 3])
        precondition(AnswerChecker.spokenWordHighlights("6 ÷ 2", target: "zes gedeeld door twee", language: .dutch) == [0, 1, 2, 3])
        precondition(AnswerChecker.spokenWordHighlights("22", target: "twenty one", language: .english).isEmpty)
        precondition(AnswerChecker.recognitionNames(for: "Ik zie Katya.") == ["Katya"], "Katya must be supplied as a recognition hint")
        precondition(StoryCharacter.allCases.contains { $0.name == "Katya" })
        precondition(!StoryCharacter.allCases.contains { $0.name == "Ayşe" })
        let namedSpeech = Phrase(target: "John cooked dinner.", turkish: "", tip: "", alternatives: [])
        precondition(AnswerChecker.acceptsSpoken("Jon cooked dinner", phrase: namedSpeech, language: .english))
        precondition(!AnswerChecker.acceptsSpoken("cooked dinner", phrase: namedSpeech, language: .english))
        precondition(!AnswerChecker.acceptsSpoken("Filiz cooked dinner", phrase: namedSpeech, language: .english))
        precondition(!AnswerChecker.acceptsSpoken("Jon cooks dinner", phrase: namedSpeech, language: .english))
        precondition(!AnswerChecker.accepts("Jon cooked dinner", phrase: namedSpeech))
        precondition(AnswerChecker.assessSpoken(["cooked dinner"], phrase: namedSpeech, language: .english) == .uncertainName)
        precondition(AnswerChecker.assessSpoken(["Alan cooked dinner"], phrase: namedSpeech, language: .english) == .uncertainName)
        precondition(AnswerChecker.assessSpoken(["Alan cooked dinner", "John cooked dinner"], phrase: namedSpeech, language: .english) == .accepted)
        precondition(AnswerChecker.assessSpoken(["John cooks dinner"], phrase: namedSpeech, language: .english) == .mismatch)
        precondition(AnswerChecker.assessSpoken([], phrase: namedSpeech, language: .english) == .mismatch)
        let twoNames = Phrase(target: "Filiz asks John.", turkish: "", tip: "", alternatives: [])
        precondition(AnswerChecker.assessSpoken(["Phyllis asks Alan"], phrase: twoNames, language: .english) == .uncertainName)
        precondition(AnswerChecker.assessSpoken(["Filiz helps John"], phrase: twoNames, language: .english) == .mismatch)
        for language in LearningLanguage.allCases {
            for name in ["Filiz", "John", "Katya", "Misket"] {
                let targets = language == .english
                    ? ["\(name) is here.", "I see \(name) today.", "I see \(name)."]
                    : ["\(name) is hier.", "Ik zie \(name) vandaag.", "Ik zie \(name)."]
                for target in targets {
                    let phrase = Phrase(target: target, turkish: "", tip: "", alternatives: [])
                    precondition(AnswerChecker.assessSpoken([target], phrase: phrase, language: language) == .accepted)
                    let omitted = target.replacingOccurrences(of: name, with: "")
                    precondition(AnswerChecker.assessSpoken([omitted], phrase: phrase, language: language) == .uncertainName)
                    precondition(AnswerChecker.assessSpoken(["unrelated words"], phrase: phrase, language: language) == .mismatch)
                }
            }
        }
        precondition(AnswerChecker.spokenFeedback("", phrase: namedSpeech, language: .english).contains("duyulmadı"))
        precondition(AnswerChecker.spokenFeedback("John dinner", phrase: namedSpeech, language: .english).contains("cooked"))
        precondition(AnswerChecker.spokenFeedback("John cooks dinner", phrase: namedSpeech, language: .english).contains("fiilin"))
        let dutchName = Phrase(target: "Ik vraag het aan Filiz.", turkish: "", tip: "", alternatives: [])
        precondition(AnswerChecker.acceptsSpoken("Ik vraag het aan Phyllis", phrase: dutchName, language: .dutch))
        precondition(AnswerChecker.recognitionNames(for: "Ik zie Katya en John.") == ["John", "Katya"])
        let mixed = SpeechText.parts("Hello, my name is Katya.", locale: "en-GB")
        precondition(mixed.map(\.text).joined() == "Hello, my name is Katya.")
        precondition(mixed.allSatisfy { $0.locale == "en-GB" })
        precondition(SpeechText.parts("Katyan", locale: "en-GB").allSatisfy { $0.locale == "en-GB" })
        precondition(SpeechText.parts("Merhaba Katya", locale: "tr-TR").count == 1)
        precondition(SpeechText.parts("Ik heet Katya", locale: "nl-NL").allSatisfy { $0.locale == "nl-NL" })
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
        let sentence = "Örneğimiz: Ik heet Katya. Şimdi sen dene."
        let segments = SpeechText.guidance(sentence, phrase: namePhrase, locale: "nl-NL")
        precondition(segments.map(\.text).joined() == sentence)
        precondition(segments.contains { $0.text.contains("Katya") && $0.locale == "nl-NL" })
        var progress = ProgressRecord()
        progress.completed.insert(lessons[0].id); progress.completed.insert(lessons[0].id)
        precondition(progress.completed.count == 1)
        let restored = try JSONDecoder().decode(ProgressRecord.self, from: JSONEncoder().encode(progress))
        precondition(restored.completed == progress.completed)
        let skippedSpeaking = LessonPracticeStep(phraseIndex: 2, skill: .speaking).replacement
        precondition(skippedSpeaking.phraseIndex == 2 && skippedSpeaking.skill == .writing)
        for skill in [ExerciseKind.reading, .listening, .writing] {
            precondition(LessonPracticeStep(phraseIndex: 1, skill: skill).replacement.skill == skill)
        }
        // The first external-review batch must have cards and introductory lessons in both languages.
        let communicationIDs = Set(["question", "ask", "answer", "say", "tell", "know", "think", "need", "help-verb", "use", "find", "learn", "listen", "speak", "wait", "open", "close", "wash", "start", "finish", "pay"].map { "foundation-" + $0 })
        precondition(communicationIDs.count == 21)
        for language in LearningLanguage.allCases {
            let batch = A1Foundations.lessons.filter { $0.language == language && ($0.id.contains("-foundation-communication-") || $0.id.contains("-foundation-daily-actions-")) }
            precondition(batch.count == 7)
            precondition(Set(batch.flatMap { LessonCards.words(for: $0).map(\.id) }) == communicationIDs)
            precondition(batch.allSatisfy { $0.practiceSteps.first?.skill == nil })
        }
        precondition(PictureWords.all.first { $0.id == "help" }?.dutch == "de hulp")
        precondition(PictureWords.all.first { $0.id == "foundation-help-verb" }?.dutch == "helpen")
        let secondBatchGroups = Set(["day-parts", "time-basics", "frequency-1", "frequency-2", "describe-1", "feelings-1", "feelings-2"])
        for language in LearningLanguage.allCases {
            let batch = A1Foundations.lessons.filter { secondBatchGroups.contains($0.id.replacingOccurrences(of: language.rawValue + "-foundation-", with: "")) && $0.language == language }
            precondition(batch.count == 7)
            precondition(Set(batch.flatMap { LessonCards.words(for: $0).map(\.id) }).count == 21)
            precondition(batch.allSatisfy { $0.practiceSteps.first?.skill == nil })
        }
        let needsLesson = A1Foundations.lessons.first { $0.id == "nl-NL-foundation-feelings-2" }!
        precondition(AnswerChecker.acceptsSpoken("Ik heb honger", phrase: needsLesson.phrases[1], language: .dutch))
        precondition(AnswerChecker.acceptsSpoken("Ik heb dorst", phrase: needsLesson.phrases[2], language: .dutch))
        precondition(!AnswerChecker.acceptsSpoken("Ik heb dorst", phrase: needsLesson.phrases[1], language: .dutch))
        let thirdBatchGroups = Set(["people-everyday", "family-children", "family-adults", "body-face", "body-more", "health-basic", "places-basic", "places-details", "meals-basic", "home-spaces", "questions-more", "links-basic", "links-time"])
        for language in LearningLanguage.allCases {
            let batch = A1Foundations.lessons.filter { $0.language == language && thirdBatchGroups.contains($0.id.replacingOccurrences(of: language.rawValue + "-foundation-", with: "")) }
            precondition(batch.count == 13)
            precondition(Set(batch.flatMap { LessonCards.words(for: $0).map(\.id) }).count == 43)
            precondition(batch.allSatisfy { $0.practiceSteps.first?.skill == nil })
        }
        let healthLesson = A1Foundations.lessons.first { $0.id == "en-GB-foundation-health-basic" }!
        precondition(AnswerChecker.accepts("I am sick", phrase: healthLesson.phrases[2]))
        for language in LearningLanguage.allCases {
            let batch = A1Foundations.lessons.filter { $0.language == language && ["greetings-more", "colours-neutral", "numbers-order"].contains($0.id.replacingOccurrences(of: language.rawValue + "-foundation-", with: "")) }
            precondition(batch.count == 3)
            precondition(Set(batch.flatMap { LessonCards.words(for: $0).map(\.id) }).count == 9)
            precondition(batch.allSatisfy { $0.practiceSteps.first?.skill == nil })
        }
        let greyLesson = A1Foundations.lessons.first { $0.id == "en-GB-foundation-colours-neutral" }!
        precondition(AnswerChecker.accepts("The coat is gray", phrase: greyLesson.phrases[2]))
        precondition(!AnswerChecker.accepts("The coat is white", phrase: greyLesson.phrases[2]))
        for language in LearningLanguage.allCases {
            let batch = A1Foundations.lessons.filter { $0.language == language && ["shopping-basics", "school-basics", "work-basics", "health-places", "health-appointments"].contains($0.id.replacingOccurrences(of: language.rawValue + "-foundation-", with: "")) }
            precondition(batch.count == 5)
            let ids = Set(batch.flatMap { LessonCards.words(for: $0).map(\.id) })
            precondition(ids.count == 15 && ids.contains("medicine") && ids.contains("appointment"))
            precondition(batch.allSatisfy { $0.practiceSteps.first?.skill == nil })
        }
        precondition(PictureWords.all.first { $0.id == "medicine" }?.level == .a1)
        precondition(PictureWords.all.first { $0.id == "appointment" }?.level == .a1)
        for language in LearningLanguage.allCases {
            let batch = A1Foundations.lessons.filter { $0.language == language && ["transport-actions", "personal-details", "contact-details", "nature-basics"].contains($0.id.replacingOccurrences(of: language.rawValue + "-foundation-", with: "")) }
            precondition(batch.count == 4)
            precondition(Set(batch.flatMap { LessonCards.words(for: $0).map(\.id) }).count == 12)
            precondition(batch.allSatisfy { $0.practiceSteps.first?.skill == nil })
        }
        precondition(PictureWords.all.first { $0.id == "foundation-travel" }?.dutch == "reizen")
        precondition(A1Foundations.lessons.count == 640)
        for foundation in A1Foundations.lessons {
            precondition(foundation.practiceSteps.first?.skill == nil)
            precondition(LessonCards.words(for: foundation).count == foundation.phrases.count)
            precondition(foundation.phrases.allSatisfy { !$0.tip.isEmpty })
        }
        precondition(StoryCharacter.allCases.count == 4)
        precondition(StoryCharacter.allCases.first == .filiz)
        for character in StoryCharacter.allCases where character != .filiz {
            precondition(FileManager.default.fileExists(atPath: url.deletingLastPathComponent().appendingPathComponent("Assets.xcassets/character-\(character.rawValue).imageset/avatar.png").path))
        }
        precondition(A1Foundations.cards.count == 962)
        precondition(A1Vocabulary.deck(topic: "foundations").count == 949)
        precondition(A1Vocabulary.deck(topic: "family").count == 16)
        precondition(Set(FamilyVocabulary.cards.map(\.id)) == ["lesson-family", "lesson-mother", "lesson-brother"])
        for language in LearningLanguage.allCases {
            let lessonsForLanguage = A1Foundations.lessons.filter { $0.language == language }
            precondition(Set(lessonsForLanguage.map(\.id)).count == 320)
            for lesson in lessonsForLanguage {
                precondition(LessonCards.topic(for: lesson) != nil)
                precondition(Set(lesson.phrases.map(\.target)).count == lesson.phrases.count, "Duplicate target: \(lesson.id)")
                precondition(Set(lesson.phrases.map(\.turkish)).count == lesson.phrases.count, "Ambiguous translation choices: \(lesson.id)")
            }
        }
        var history = PracticeHistory()
        let evidence = PracticeEvidence(id: "nl:apple", language: .dutch, label: "de appel", translation: "elma", wordID: "apple", lessonID: nil, skill: nil)
        precondition(evidence.strength == .learning)
        for index in 0..<3 {
            history.record(evidence, correct: false, independent: true, session: "mistake-\(index)")
            if index < 2 { precondition(history.items[evidence.id]?.strength == .learning) }
        }
        precondition(history.items[evidence.id]?.strength == .needsPractice)
        history.record(evidence, correct: true, independent: true, session: "mistake-2")
        precondition(history.items[evidence.id]?.attempts.count == 3)
        precondition(history.entries(language: .english, strength: .needsPractice).isEmpty)
        for index in 0..<3 {
            history.record(evidence, correct: true, independent: false, session: "hint-\(index)")
        }
        precondition(history.items[evidence.id]?.strength == .learning)
        for index in 0..<3 {
            history.record(evidence, correct: true, independent: true, session: "success-\(index)")
        }
        precondition(history.items[evidence.id]?.strength == .strong)
        let savedHistory = try JSONDecoder().decode(PracticeHistory.self, from: JSONEncoder().encode(history))
        precondition(savedHistory.entries(language: .dutch, strength: .strong).count == 1)
        for index in 0..<30 {
            history.record(evidence, correct: true, independent: true, session: "extra-\(index)")
        }
        precondition(history.items[evidence.id]?.attempts.count == 20)
        print("Practice history checks passed: repeated mistakes, session deduplication, hints, recovery, language separation, persistence and bounded storage.")
        print("Core checks passed: 54 base lessons, 42 expanded A1 lessons, all CEFR levels, answer normalization, alternatives, progress round-trip, Turkish speech segments, memory cues, non-repeating shuffle and offline help.")
    }
}
