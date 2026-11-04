import Foundation

// Developer audit executable, deliberately excluded from app targets.
// swiftc Models.swift Tests/VisualAssetAudit.swift -o /tmp/adim-visual-audit
// /tmp/adim-visual-audit <repository root> > Audits/visual-assets/inventory.tsv
@main struct VisualAssetAudit {
    static func main() throws {
        guard CommandLine.arguments.count == 2 else {
            throw NSError(domain: "VisualAssetAudit: expected repository root", code: 1)
        }
        let root = URL(fileURLWithPath: CommandLine.arguments[1])
        let bundled = try JSONDecoder().decode([Lesson].self, from: Data(contentsOf: root.appendingPathComponent("curriculum.json")))
        let lessons = A1Foundations.lessons + bundled + A1Expansion.lessons
        precondition(Set(lessons.map(\.id)).count == lessons.count, "Duplicate curriculum IDs")
        precondition(Set(PictureWords.all.map(\.id)).count == PictureWords.all.count, "Duplicate concept IDs")
        var uses: [String: Set<String>] = [:]
        for lesson in lessons {
            for word in LessonCards.words(for: lesson) { uses[word.id, default: []].insert(lesson.id) }
        }
        let words = PictureWords.all.sorted {
            if $0.level != $1.level { return $0.level.rawValue < $1.level.rawValue }
            let left = uses[$0.id, default: []].count, right = uses[$1.id, default: []].count
            return left == right ? $0.id < $1.id : left > right
        }
        print("concept_id\tlevel\tturkish\tdutch\tenglish\tlesson_deck_count\timage_name\timage_files\ttext_face\tcurrent_visual\tissue\tproposed_review")
        for word in words {
            let directory = root.appendingPathComponent("Assets.xcassets/\(word.imageName).imageset")
            var files: [String] = []
            if let data = try? Data(contentsOf: directory.appendingPathComponent("Contents.json")),
               let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let images = json["images"] as? [[String: Any]] {
                files = images.compactMap { $0["filename"] as? String }
            }
            let existing = files.filter { FileManager.default.fileExists(atPath: directory.appendingPathComponent($0).path) }
            let hasImage = !existing.isEmpty
            let issue: String
            let review: String
            if word.face != nil {
                issue = hasImage ? "text_overrides_image" : "text_face_no_image"
                review = word.topicID == "calendar" || word.id.hasPrefix("number-")
                    ? "Retain readable symbol/calendar cue; inspect meaning and clipping"
                    : "Review text cue; prefer a contextual scene for actions/relationships, a diagram for abstract meaning"
            } else if hasImage {
                issue = "image_present_not_visually_reviewed"
                review = "Inspect teaching clarity and accessibility; file presence does not establish quality"
            } else {
                issue = "missing_image"
                review = "Provide original object/action illustration or intentional meaningful text/diagram"
            }
            let columns = [word.id, word.level.rawValue, word.turkish, word.dutch, word.english,
                           String(uses[word.id, default: []].count), word.imageName, existing.joined(separator: ";"),
                           word.face ?? "", word.face != nil ? "text" : hasImage ? "image" : "placeholder", issue, review]
            print(columns.map { $0.replacingOccurrences(of: "\t", with: " ").replacingOccurrences(of: "\n", with: " ") }.joined(separator: "\t"))
        }
    }
}
