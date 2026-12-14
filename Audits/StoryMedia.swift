import Foundation

// Produce review queues from the shipped curriculum, without any account or network access.
@main struct StoryMedia {
    static func main() throws {
        let path = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: path, withIntermediateDirectories: true)
        let base = try JSONDecoder().decode([Lesson].self, from: Data(contentsOf: URL(fileURLWithPath: "curriculum.json")))
        let units = TopicUnit.make(A1Foundations.lessons + base + A1Expansion.lessons)
        // See CHARACTER_GUIDE.md for the learner's bilingual audition selections.
        let cast: [LearningLanguage: [String: String]] = [
            .english: ["Filiz": "F1", "Katya": "F4", "John": "M1"],
            .dutch: ["Filiz": "F3", "Katya": "F2", "John": "M2"]
        ]
        // Guest presets are distinct from the three leads in each course.
        let guests = ["Görevli": "F5", "Eczacı": "F5", "Kuaför": "F5",
                      "Gözlükçü": "F5", "Çiçekçi": "F5", "Veteriner": "F5",
                      "Fırıncı": "M3", "Garson": "M3", "Satıcı": "M3", "Tamirci": "M3"]
        var lines = [["topic", "turn", "speaker", "language", "text", "kind", "supertonic3_voice"]]
        var art = [["lesson", "phrase", "target", "turkish", "cue", "asset"]]
        for unit in units where unit.level == .a1 {
            guard let story = ReadingStory(unit) else { fatalError(unit.id) }
            for (index, row) in story.lines.enumerated() where !row[0].hasPrefix("?") {
                let hidden = row[0].hasPrefix("!")
                let speaker = hidden ? String(row[0].dropFirst()) : row[0]
                lines.append([unit.id, String(index), speaker,
                              unit.language.rawValue, row[1], hidden ? "listening" : "dialogue",
                              cast[unit.language]?[speaker] ?? guests[speaker] ?? ""])
            }
            for lesson in unit.lessons {
                for (i, phrase) in lesson.phrases.enumerated() {
                    let name = phrase.visual?.illustration ?? ""
                    let cue = name.isEmpty ? (phrase.visual?.face == nil ? "symbol" : "text") : "illustration"
                    art.append([lesson.id, String(i), phrase.target, phrase.turkish, cue, name])
                }
            }
        }
        for (name, rows) in [("story-voices", lines), ("lesson-visuals", art)] {
            let text = rows.map { row in row.map { value in
                value.replacingOccurrences(of: "\t", with: " ").replacingOccurrences(of: "\n", with: " ")
            }.joined(separator: "\t") }.joined(separator: "\n")
            try (text + "\n").write(to: path.appendingPathComponent(name + ".tsv"), atomically: true, encoding: .utf8)
        }
        print("Story clips", lines.count - 1, "Lesson cues", art.count - 1)
        for cue in ["illustration", "text", "symbol"] { print(cue, art.filter { $0[4] == cue }.count) }
    }
}
