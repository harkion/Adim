import SwiftUI

struct GuidedLessonView: View {
    @State var lesson: Lesson
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    @StateObject private var speech = SpeechService()
    @State private var practiceSession = UUID().uuidString
    @State private var index = 0
    @State private var stage = 0
    @State private var selected: [Int] = []
    @State private var dragSession = UUID().uuidString
    @State private var wordOrder: [Int] = []
    @State private var draft = ""
    @State private var feedback: String?
    @State private var passed = false
    @State private var finished = false
    @State private var leave = false
    @State private var help = false
    @State private var hint = false
    @State private var usedHint = false
    @State private var listened = false
    @State private var matchingDone = false
    @State private var showLessonCards = false
    private var lessonWords: [PictureWord] { LessonCards.words(for: lesson) }
    private var matchingNow: Bool { index == 0 && stage == (lesson.id.contains("-foundation-") ? 0 : 1) && !matchingDone && !lessonWords.isEmpty }
    private var phrase: Phrase { lesson.phrases[index] }
    private var words: [String] { phrase.target.split(separator: " ").map(String.init) }
    private var color: Color { lesson.level.color }
    private var phase: String { matchingNow ? "Anlamları eşleştirelim" : ["Önce öğrenelim", "Birlikte kuralım", "Şimdi hatırlayalım"][stage] }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    if finished {
                        CompletionCelebration()
                        Text("Birlikte başardık!").font(.largeTitle.bold())
                        Text("Bu derste anlamı öğrendin, cümle kurdun ve hafızandan yazdın. Konuşma pratiğine alıştırma modunda devam edebilirsin.").foregroundStyle(Palette.muted)
                        Button("Derslere dön") { dismiss() }.buttonStyle(PrimaryButton())
                    } else {
                        HStack(spacing: 16) { Mascot(); VStack(alignment: .leading, spacing: 8) { Text("Filiz’le ders").font(.title2.bold()); Text("\(lesson.level.rawValue) · \(phase)").foregroundStyle(color); Text("İfade \(index + 1) / \(lesson.phrases.count)").font(.subheadline) } }
                        LessonCastIntro(lesson: lesson)
                        ProgressView(value: Double(index * 3 + stage + (matchingDone ? 1 : 0)), total: Double(lesson.phrases.count * 3 + (lessonWords.isEmpty ? 0 : 1)))
                        if LessonCards.topic(for: lesson) != nil {
                            Button { speech.stop(); showLessonCards = true } label: {
                                Label("Kartlarla konuyu pekiştir", systemImage: "rectangle.on.rectangle")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }.padding(16).background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
                        }
                        if matchingNow {
                            LessonMatchingStep(words: lessonWords, language: lesson.language) { matchingDone = true }
                        } else if stage == 0 { teach }
                        else if stage == 1 { buildSentence }
                        else { recall }
                        if let feedback { Text(feedback).padding(18).frame(maxWidth: .infinity, alignment: .leading).background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 18)) }
                        if let message = speech.message { Text(message).font(.subheadline).foregroundStyle(Palette.muted) }
                        if stage > 0 && !matchingNow {
                            Button(passed ? "Devam edelim" : "Birlikte kontrol edelim") {
                                submitAnswer()
                            }.buttonStyle(PrimaryButton()).disabled(stage == 1 ? selected.isEmpty : draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                }.padding(24).learningWidth()
                    .animation(animations && !reduceMotion ? .easeInOut(duration: 0.25) : nil, value: stage)
            }.frame(maxWidth: .infinity).background(Palette.cream).tint(color).environment(\.lessonColor, color)
                .navigationTitle(lesson.title).navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(Palette.cream, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Kapat") { if finished { dismiss() } else { leave = true } } }
                    ToolbarItem(placement: .topBarTrailing) { if !finished { Button("Filiz’e sor") { speech.stop(); help = true } } }
                }
                .alert("Derse ara verelim mi?", isPresented: $leave) {
                    Button("Ara ver") { dismiss() }; Button("Devam et", role: .cancel) {}
                } message: { Text("Çalışılan beceriler saklanır. Bu ders yeniden açıldığında baştan başlar.") }
                .sheet(isPresented: $help) { TutorView(context: phrase, contextLanguage: lesson.language, contextLevel: lesson.level) }
                .sheet(isPresented: $showLessonCards) {
                    FlashcardsView(lessonLevel: lesson.level, lessonLanguage: lesson.language, presented: true, lessonTopic: LessonCards.topic(for: lesson), lessonCardIDs: LessonCards.deckIDs(for: lesson))
                }
                .onDisappear { speech.stop() }
                .onChange(of: scenePhase) { _, phase in if phase != .active { speech.stop() } }
        }
    }
    private var teach: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Bugün bu ifadeyi günlük hayatına bağlayalım.").font(.title3.bold())
            MemoryPicture(phrase: phrase)
            Card { VStack(alignment: .leading, spacing: 16) {
                Text(phrase.target).font(.title.bold())
                Text(phrase.turkish).font(.title3)
                Text(phrase.tip).foregroundStyle(Palette.muted)
                Button { speech.speakGuidance(phrase.tip, phrase: phrase, language: lesson.language) } label: { Label("Türkçe açıklamayı dinle", systemImage: "speaker.wave.2") }
                Button { speech.speak(phrase.target, language: lesson.language); listened = true } label: { Label("İfadeyi dinle", systemImage: "headphones") }.padding(.vertical, 8)
            } }
            Button("Anladım, birlikte kuralım") {
                store.markSkill(lesson: lesson, phrase: phrase, kind: .reading)
                if listened { store.markSkill(lesson: lesson, phrase: phrase, kind: .listening) }
                advance()
            }.buttonStyle(PrimaryButton())
        }
    }
    private var buildSentence: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Kelimelere dokun veya sürükle.").font(.title2.bold())
            Text(phrase.turkish).font(.title3)
            VStack(alignment: .leading, spacing: 12) {
                if selected.isEmpty { Text("Kelimeleri buraya bırak…").foregroundStyle(Palette.muted) }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))], spacing: 12) {
                    ForEach(selected, id: \.self) { id in
                        Button(words[id]) { removeWord(id) }
                            .font(.headline).padding(14).frame(maxWidth: .infinity)
                            .background(color.opacity(0.13), in: RoundedRectangle(cornerRadius: 14))
                            .draggable(dragSession + ":" + String(id))
                            .dropDestination(for: String.self) { items, _ in acceptDrop(items, before: id) }
                            .accessibilityHint("Kelimeyi geri almak için dokun. Yerini değiştirmek için sürükle.")
                            .accessibilityAction(named: "Sola taşı") {
                                if let i = selected.firstIndex(of: id), i > 0 { placeWord(id, before: selected[i - 1]) }
                            }
                            .accessibilityAction(named: "Sağa taşı") {
                                if let i = selected.firstIndex(of: id), i + 1 < selected.count {
                                    placeWord(id, before: i + 2 < selected.count ? selected[i + 2] : nil)
                                }
                            }
                            .disabled(passed)
                    }
                }
                Text("Sona eklemek için buraya bırak").font(.caption).foregroundStyle(Palette.muted).frame(maxWidth: .infinity, minHeight: 35)
                    .contentShape(Rectangle()).dropDestination(for: String.self) { items, _ in acceptDrop(items, before: nil) }
            }.padding(20).frame(maxWidth: .infinity, minHeight: 110, alignment: .leading)
                .background(.white, in: RoundedRectangle(cornerRadius: 20))
                .dropDestination(for: String.self) { items, _ in acceptDrop(items, before: nil) }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))], spacing: 12) {
                ForEach(wordOrder, id: \.self) { id in
                    Button(words[id]) { placeWord(id, before: nil) }
                        .font(.headline).padding(16).frame(maxWidth: .infinity)
                        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                        .draggable(dragSession + ":" + String(id))
                        .disabled(selected.contains(id) || passed)
                }
            }.padding(.vertical, 8).contentShape(Rectangle())
                .dropDestination(for: String.self) { items, _ in
                    guard !passed, let id = droppedID(items), selected.contains(id) else { return false }
                    removeWord(id); return true
                }
            Text("Cümledeki kelimeye dokunarak veya aşağı sürükleyerek geri alabilirsin.").font(.footnote).foregroundStyle(Palette.muted)
            Button("Son kelimeyi geri al") { if !selected.isEmpty { selected.removeLast(); passed = false; feedback = nil } }.padding(.vertical, 8)
            Button(hint ? "Örneği gizle" : "Birlikte tekrar bakalım") { hint.toggle(); if hint { usedHint = true } }.padding(.vertical, 8)
            if hint { Text(phrase.target).font(.headline); Text(phrase.tip).foregroundStyle(Palette.muted) }
        }
    }
    private var recall: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Bu kez sen hatırla.").font(.title2.bold())
            Text("\(lesson.language.title) yaz: \(phrase.turkish)").font(.title3)
            TextField("Hatırladığın kadarıyla…", text: $draft).lineLimit(2...6).padding(18).background(.white, in: RoundedRectangle(cornerRadius: 18)).autocorrectionDisabled().disabled(passed).submitLabel(.done).onSubmit(submitAnswer)
            Button(hint ? "İpucunu gizle" : "Resimli bir ipucu") { hint.toggle(); if hint { usedHint = true } }.padding(.vertical, 8)
            if hint { MemoryPicture(phrase: phrase); Text(phrase.target).font(.headline) }
        }
    }
    private func droppedID(_ items: [String]) -> Int? {
        guard items.count == 1, items[0].hasPrefix(dragSession + ":"),
              let id = Int(items[0].dropFirst(dragSession.count + 1)), words.indices.contains(id) else { return nil }
        return id
    }
    private func acceptDrop(_ items: [String], before target: Int?) -> Bool {
        guard !passed, let id = droppedID(items) else { return false }
        placeWord(id, before: target); return true
    }
    private func placeWord(_ id: Int, before target: Int?) {
        guard !passed else { return }
        selected = SentenceTokens.moving(id, before: target, in: selected, wordCount: words.count)
        feedback = nil
    }
    private func removeWord(_ id: Int) {
        guard !passed else { return }
        selected.removeAll { $0 == id }; feedback = nil
    }
    private func submitAnswer() {
        guard !(stage == 1 ? selected.isEmpty : draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) else { return }
                                if passed { advance() }
                                else {
                                    let answer = stage == 1 ? selected.map { words[$0] }.joined(separator: " ") : draft
                                    passed = AnswerChecker.accepts(answer, phrase: phrase)
                                    if stage == 2 { store.recordPhrase(lesson: lesson, phrase: phrase, skill: .writing, correct: passed, independent: !usedHint, session: practiceSession) }
                                    feedback = passed ? "Çok güzel! Bu ifade artık biraz daha tanıdık." : "Bir daha bakalım. Acelemiz yok; istersen ipucunu aç."
                                    if passed { speech.stop(); FeedbackSound.shared.play(.correct); if stage == 2 { store.markSkill(lesson: lesson, phrase: phrase, kind: .writing) } }
                                }
    }
    private func advance() {
        dragSession = UUID().uuidString
        speech.stop(); feedback = nil; passed = false; draft = ""; selected = []; hint = false; usedHint = false
        if stage < 2 { stage += 1 }
        else if index + 1 < lesson.phrases.count { index += 1; stage = 0; listened = false }
        else { store.complete(lesson); finished = true }
        wordOrder = PracticeOrder.next(Array(words.indices), avoiding: Array(words.indices))
    }
}
