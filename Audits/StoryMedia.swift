import Foundation

// Produce review queues from the shipped curriculum, without any account or network access.
@main struct StoryMedia {
    static func main() throws {
        let path = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: path, withIntermediateDirectories: true)
        let base = try JSONDecoder().decode([Lesson].self, from: Data(contentsOf: URL(fileURLWithPath: "curriculum.json")))
        let units = TopicUnit.make(A1Foundations.lessons + base + A1Expansion.lessons)
        var lines = [["topic", "turn", "speaker", "language", "text", "kind"]]
        var art = [["lesson", "phrase", "target", "turkish", "cue", "asset"]]
        for unit in units where unit.level == .a1 {
            guard let story = ReadingStory(unit) else { fatalError(unit.id) }
            for (index, row) in story.lines.enumerated() where !row[0].hasPrefix("?") {
                let hidden = row[0].hasPrefix("!")
                lines.append([unit.id, String(index), hidden ? String(row[0].dropFirst()) : row[0],
                              unit.language.rawValue, row[1], hidden ? "listening" : "dialogue"])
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
