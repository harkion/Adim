import Foundation
@main struct SentenceAssemblyTests {
 static func main() throws {
  let phrase = Phrase(target: "We know that they know.", turkish: "Onların bildiğini biliyoruz.", tip: "", alternatives: [])
  var round = SentenceAssembly(phrase: phrase)
  precondition(Set(round.tokens.map(\.id)).count == 5)
  for id in [0, 2, 1, 3, 4] { round.place(id) }
  precondition(!round.isCorrect)
  precondition(round.submit(audioCompleted: false) == nil)
  precondition(round.submit(audioCompleted: true)?.correct == false)
  round.place(1, before: 2)
  let retry = round.submit(audioCompleted: true)!
  precondition(retry.correct && !retry.independent && !retry.firstAttempt)
  round.remove(4); round.place(4); precondition(round.selected.count == 5)
  round.place(99); precondition(round.selected.count == 5)
  precondition(!round.acceptDrop("other:1", before: nil))
  var helped = SentenceAssembly(phrase: phrase)
  helped.revealTranscript()
  for id in 0..<5 { helped.place(id) }
  precondition(helped.submit(audioCompleted: false)?.independent == false)
  var fallback = SentenceAssembly(phrase: phrase); fallback.useReadingAlternative()
  for id in 0..<5 { fallback.place(id) }
  precondition(fallback.submit(audioCompleted: false)?.evidence == .readingWordBank)
  let restored = try JSONDecoder().decode(SentenceAssembly.self, from: JSONEncoder().encode(fallback))
  precondition(restored.lastCorrect == true)
  fallback.clearFeedback(); precondition(fallback.lastCorrect == nil && fallback.attempts == 1)
  precondition(restored.session == fallback.session && restored.selected == fallback.selected && restored.attempts == 1)
  for target in ["I'm here, aren't I?", "Ece heeft een boek.", "Ik heb thee en thee."] {
   var r = SentenceAssembly(phrase: Phrase(target: target, turkish: "", tip: "", alternatives: []))
   for token in r.tokens { r.place(token.id) }
   precondition(r.isCorrect && r.submit(audioCompleted: true)?.independent == true)
  }
  print("Sentence assembly checks passed: duplicates, order, retries, assistance, audio gate, fallback, contractions and restoration.")
 }
}
