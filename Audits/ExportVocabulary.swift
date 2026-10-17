import Foundation
@main struct Export {
 static func main() throws {
 let base = try JSONDecoder().decode([Lesson].self, from: Data(contentsOf: URL(fileURLWithPath: "curriculum.json")))
 let lessons = A1Foundations.lessons + base + A1Expansion.lessons
 var cards = PictureWords.all
 for lesson in lessons { for word in LessonCards.words(for: lesson) where !cards.contains(where: {$0.id == word.id}) { cards.append(word) } }
 let payload: [String: Any] = [
 "lessons": lessons.map { l in ["id": l.id, "language": l.language.rawValue, "level": l.level.rawValue, "title": l.title, "phrases": l.phrases.map { ["target": $0.target, "alternatives": $0.alternatives, "tip": $0.tip] as [String:Any] }, "linked": LessonCards.words(for: l).map(\.id)] as [String: Any] },
 "cards": cards.map { card in ["id": card.id, "level": card.level.rawValue, "en-GB": card.english, "nl-NL": card.dutch, "standalone": PictureWords.all.contains(where: {$0.id == card.id})] as [String:Any] }]
 try JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted,.sortedKeys]).write(to: URL(fileURLWithPath:"Audits/vocabulary-inventory.json"))
 }
}
