import SwiftUI

struct GuidedLessonView: View {
    @State var lesson: Lesson
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    @StateObject private var speech = SpeechService()
    @State private var index = 0
    @State private var stage = 0
    @State private var selected: [Int] = []
    @State private var wordOrder: [Int] = []
    @State private var draft = ""
    @State private var feedback: String?
    @State private var passed = false
    @State private var finished = false
    @State private var leave = false
    @State private var help = false
    @State private var cards = false
    @State private var hint = false
    @State private var listened = false
    private var phrase: Phrase { lesson.phrases[index] }
    private var words: [String] { phrase.target.split(separator: " ").map(String.init) }
    private var color: Color { lesson.level.color }
    private var phase: String { ["Önce öğrenelim", "Birlikte kuralım", "Şimdi hatırlayalım"][stage] }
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
                        ProgressView(value: Double(index * 3 + stage), total: Double(lesson.phrases.count * 3))
                        if stage == 0 { teach }
                        else if stage == 1 { buildSentence }
                        else { recall }
                        if let feedback { Text(feedback).padding(18).frame(maxWidth: .infinity, alignment: .leading).background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 18)) }
                        if let message = speech.message { Text(message).font(.subheadline).foregroundStyle(Palette.muted) }
                        if stage > 0 {
                            Button(passed ? "Devam edelim" : "Birlikte kontrol edelim") {
                                if passed { advance() }
                                else {
                                    let answer = stage == 1 ? selected.map { words[$0] }.joined(separator: " ") : draft
                                    passed = AnswerChecker.accepts(answer, phrase: phrase)
                                    feedback = passed ? "Çok güzel! Bu ifade artık biraz daha tanıdık." : "Bir daha bakalım. Acelemiz yok; istersen ipucunu aç."
                                    if passed { speech.stop(); FeedbackSound.shared.play(.correct); if stage == 2 { store.markSkill(lesson: lesson, phrase: phrase, kind: .writing) } }
                                }
                            }.buttonStyle(PrimaryButton()).disabled(stage == 1 ? selected.isEmpty : draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                    Button { speech.stop(); cards = true } label: { Label("Resimli kelime molası", systemImage: "rectangle.on.rectangle") }
                    Text("Bu seviyeden kelimeleri eşleştir; sonra dersine dön.").font(.caption).foregroundStyle(Palette.muted)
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
                .sheet(isPresented: $cards) { FlashcardsView(lessonLevel: lesson.level, lessonLanguage: lesson.language, presented: true).environmentObject(store) }
                .sheet(isPresented: $help) { TutorView(context: phrase, contextLanguage: lesson.language, contextLevel: lesson.level) }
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
            Text("Kelimelere sırayla dokun.").font(.title2.bold())
            Text(phrase.turkish).font(.title3)
            Text(selected.isEmpty ? "Cümlen burada oluşacak…" : selected.map { words[$0] }.joined(separator: " "))
                .font(.title3.bold()).padding(20).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 20))
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))], spacing: 12) {
                ForEach(wordOrder, id: \.self) { id in
                    Button(words[id]) { selected.append(id); feedback = nil }.font(.headline).padding(16).frame(maxWidth: .infinity).background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 16)).disabled(selected.contains(id) || passed)
                }
            }
            Button("Son kelimeyi geri al") { if !selected.isEmpty { selected.removeLast(); passed = false; feedback = nil } }.padding(.vertical, 8)
            Button(hint ? "Örneği gizle" : "Birlikte tekrar bakalım") { hint.toggle() }.padding(.vertical, 8)
            if hint { Text(phrase.target).font(.headline); Text(phrase.tip).foregroundStyle(Palette.muted) }
        }
    }
    private var recall: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Bu kez sen hatırla.").font(.title2.bold())
            Text("\(lesson.language.title) yaz: \(phrase.turkish)").font(.title3)
            TextField("Hatırladığın kadarıyla…", text: $draft, axis: .vertical).lineLimit(2...6).padding(18).background(.white, in: RoundedRectangle(cornerRadius: 18)).autocorrectionDisabled().disabled(passed)
            Button(hint ? "İpucunu gizle" : "Resimli bir ipucu") { hint.toggle() }.padding(.vertical, 8)
            if hint { MemoryPicture(phrase: phrase); Text(phrase.target).font(.headline) }
        }
    }
    private func advance() {
        speech.stop(); feedback = nil; passed = false; draft = ""; selected = []; hint = false
        if stage < 2 { stage += 1 }
        else if index + 1 < lesson.phrases.count { index += 1; stage = 0; listened = false }
        else { store.complete(lesson); finished = true }
        wordOrder = PracticeOrder.next(Array(words.indices), avoiding: Array(words.indices))
    }
}
