import SwiftUI

struct LessonView: View {
    @State var lesson: Lesson
    let teacherMode: Bool
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var speech = SpeechService()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    @State private var choiceOrders: [[String]] = []
    private var accent: Color { lesson.level.color }
    @State private var step = 0
    @State private var answer = ""
    @State private var checked = false
    @State private var correct = false
    @State private var showTip = false
    @State private var introduced = false
    @State private var finished = false
    @State private var skipped = 0
    @State private var leave = false
    @State private var help = false
    @State private var cards = false
    @State private var challenge = false
    @State private var requestingMicrophone = false
    @FocusState private var inputFocused: Bool
    private var phrase: Phrase { lesson.phrases[min(step / 4, lesson.phrases.count - 1)] }
    private var kind: ExerciseKind { ExerciseKind.allCases[step % 4] }
    private var introduction: Bool { teacherMode && !introduced }
    private var total: Int { lesson.phrases.count * 4 }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if finished { completion }
                    else {
                        HStack { Text("\(lesson.level.rawValue) · \(lesson.title)").font(.subheadline); Spacer(); Text("\(step + 1) / \(total)").monospacedDigit() }.foregroundStyle(Palette.muted)
                        ProgressView(value: Double(step), total: Double(total)).tint(accent)
                        if introduction { introductionCard }
                        else { exercise.id(step).transition(.opacity.combined(with: .move(edge: .trailing))) }
                    }
                    Button { speech.stop(); cards = true } label: { Label("Resimli kelime molası", systemImage: "rectangle.on.rectangle") }
                    Text("Bu seviyeden kelimeleri eşleştir; sonra dersine dön.").font(.caption).foregroundStyle(Palette.muted)
                }.padding(24).learningWidth()
            }.frame(maxWidth: .infinity).background(Palette.cream).tint(accent).environment(\.lessonColor, accent)
                .navigationTitle(teacherMode ? "Bire bir ders" : "Küçük adımlar").navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(Palette.cream, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button { if finished { dismiss() } else { leave = true } } label: { Image(systemName: "xmark") }.accessibilityLabel("Dersi kapat") }
                    ToolbarItem(placement: .topBarTrailing) { if !finished { Button { speech.stop(); help = true } label: { Label("Yardım", systemImage: "questionmark.circle") } } }
                }
                .alert("Derse ara vermek ister misin?", isPresented: $leave) {
                    Button("Ara ver") { dismiss() }
                    Button("Devam et", role: .cancel) {}
                } message: { Text("Çalıştığın beceriler saklanır. Dersin kendisi bir sonraki açılışta baştan başlar.") }
                .sheet(isPresented: $cards) { FlashcardsView(lessonLevel: lesson.level, lessonLanguage: lesson.language, presented: true).environmentObject(store) }
                .sheet(isPresented: $help) { TutorView(context: phrase, contextLanguage: lesson.language, contextLevel: lesson.level) }
                .sheet(isPresented: $challenge) { BonusView(phrase: lesson.phrases.last!, language: lesson.language) }
                .onAppear { reshuffleChoices() }
                .animation(animations && !reduceMotion ? .easeInOut(duration: 0.25) : nil, value: step)
                .animation(animations && !reduceMotion ? .spring(duration: 0.4) : nil, value: checked)
                .onDisappear { speech.stop() }
                .onChange(of: scenePhase) { _, phase in if phase != .active { speech.stop() } }
        }
    }
    private var introductionCard: some View {
        VStack(alignment: .leading, spacing: 22) {
            Label("Birlikte öğrenelim", systemImage: "bubble.left.and.bubble.right").font(.headline).foregroundStyle(accent)
            Text("Önce bu ifadeyi tanıyalım.").font(.largeTitle.bold())
            Card {
                VStack(alignment: .leading, spacing: 16) {
                    Text(phrase.target).font(.title.bold())
                    Text(phrase.turkish).font(.title3).foregroundStyle(Palette.muted)
                    Divider()
                    Text(phrase.tip).font(.body)
                    Button { speech.speak(phrase.target, language: lesson.language) } label: { Label("Birlikte dinleyelim", systemImage: "speaker.wave.2.fill") }.padding(.vertical, 10)
                }
            }
            Text("Hazır olduğunda önce anlamını seçelim. Sonra dinleyecek, yazacak ve söyleyeceğiz.").foregroundStyle(Palette.muted)
            if let message = speech.message { Text(message).font(.subheadline).foregroundStyle(Palette.muted) }
            Button("Hazırım, deneyelim") { introduced = true }.buttonStyle(PrimaryButton())
        }
    }
    private var exercise: some View {
        VStack(alignment: .leading, spacing: 20) {
            Label(kind.title, systemImage: kind.icon).font(.headline).foregroundStyle(accent)
            Text(prompt).font(.system(.title, design: .rounded, weight: .bold))
            if kind == .reading || kind == .speaking { MemoryPicture(phrase: phrase) }
            Card {
                VStack(alignment: .leading, spacing: 18) {
                    if kind == .listening {
                        Button { speech.speak(phrase.target, language: lesson.language) } label: {
                            Label("Yavaşça dinle", systemImage: "speaker.wave.2.fill").font(.title3.bold()).frame(maxWidth: .infinity).padding(24).background(accent.opacity(0.13), in: RoundedRectangle(cornerRadius: 20))
                        }
                        if checked { Text(phrase.target).font(.title3) }
                    } else {
                        Text(kind == .writing ? phrase.turkish : phrase.target).font(.title2.bold())
                        if kind == .speaking {
                            Text(phrase.turkish).foregroundStyle(Palette.muted)
                            Button { speech.speak(phrase.target, language: lesson.language) } label: { Label("Önce dinle", systemImage: "speaker.wave.2") }.padding(.vertical, 10)
                        }
                    }
                    if kind == .reading || kind == .listening {
                        ForEach(choices, id: \.self) { choice in
                            Button { answer = choice } label: {
                                HStack { Text(choice).multilineTextAlignment(.leading); Spacer(); Image(systemName: answer == choice ? "checkmark.circle.fill" : "circle") }
                                    .padding(16).frame(maxWidth: .infinity, alignment: .leading).background(answer == choice ? accent.opacity(0.13) : Palette.cream, in: RoundedRectangle(cornerRadius: 16))
                            }.disabled(checked && correct).accessibilityAddTraits(answer == choice ? [.isSelected] : [])
                        }
                    } else if kind == .writing {
                        TextField("\(lesson.language.title) yaz…", text: $answer, axis: .vertical)
                            .lineLimit(2...6).padding(16).background(Palette.cream, in: RoundedRectangle(cornerRadius: 16))
                            .autocorrectionDisabled().textInputAutocapitalization(.sentences).focused($inputFocused).disabled(checked && correct)
                    } else {
                        Text("Mikrofon ve konuşma tanıma izni gerekir. Sesin, tanıma için Apple’a gönderilebilir.").font(.footnote).foregroundStyle(Palette.muted)
                        Button {
                            if speech.isRecording { speech.stopRecording() }
                            else {
                                requestingMicrophone = true
                                Task { await speech.start(language: lesson.language); requestingMicrophone = false }
                            }
                        } label: { Label(speech.isRecording ? "Kaydı bitir" : "Söylemeyi dene", systemImage: speech.isRecording ? "stop.circle.fill" : "mic.fill").frame(maxWidth: .infinity).padding(18).background(Palette.peach, in: RoundedRectangle(cornerRadius: 18)) }
                            .disabled(requestingMicrophone || (checked && correct))
                        if !speech.transcript.isEmpty { Text("Duyduğum: \(speech.transcript)").font(.title3) }
                        Text("Bu bir telaffuz puanı değil; yalnızca duyulan kelimeleri karşılaştırıyoruz.").font(.footnote).foregroundStyle(Palette.muted)
                    }
                }
            }
            if let message = speech.message { Text(message).font(.subheadline).foregroundStyle(Palette.muted) }
            if showTip { MemoryPicture(phrase: phrase); Text(phrase.tip).padding(18).frame(maxWidth: .infinity, alignment: .leading).background(Palette.peach, in: RoundedRectangle(cornerRadius: 18)) }
            if checked {
                VStack(alignment: .leading, spacing: 8) {
                    Label(correct ? "Çok güzel, bir adım daha!" : "Birlikte tekrar bakalım.", systemImage: correct ? "checkmark.circle.fill" : "heart.fill").font(.headline)
                    if !correct { Text(kind == .speaking ? "Telefon farklı duymuş olabilir. Örneği dinleyip tekrar dene." : "Örnek cevap: \(kind == .writing ? phrase.target : phrase.turkish)"); Text(phrase.tip) }
                }.foregroundStyle(accent).padding(18).frame(maxWidth: .infinity, alignment: .leading).background(accent.opacity(0.13), in: RoundedRectangle(cornerRadius: 20))
            }
            Button(checked && correct ? "Devam et" : "Kontrol et") {
                if checked && correct { advance() }
                else {
                    inputFocused = false
                    speech.stop()
                    correct = kind == .reading || kind == .listening ? answer == phrase.turkish : AnswerChecker.accepts(kind == .speaking ? speech.transcript : answer, phrase: phrase)
                    checked = true
                    if correct { store.markSkill(lesson: lesson, phrase: phrase, kind: kind); FeedbackSound.shared.play(.correct) }
                }
            }.buttonStyle(PrimaryButton()).disabled((kind == .speaking ? speech.transcript : answer).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || speech.isRecording || requestingMicrophone)
            HStack {
                Button(showTip ? "İpucunu gizle" : "Bir ipucu al") { showTip.toggle() }.padding(.vertical, 12)
                Spacer()
                Button("Şimdilik geç") { skipped += 1; advance() }.padding(.vertical, 12)
            }.font(.subheadline)
        }
    }
    private var choices: [String] { choiceOrders.indices.contains(step) ? choiceOrders[step] : lesson.phrases.map(\.turkish) }
    private func reshuffleChoices() {
        let values = lesson.phrases.map(\.turkish)
        choiceOrders = (0..<total).map { _ in values.shuffled() }
    }
    private var prompt: String {
        switch kind { case .reading: return "Bu ifade ne demek?"; case .listening: return "Dinle, anlamını seç."; case .writing: return "Bunu nasıl yazarsın?"; case .speaking: return "Şimdi sesli söyleyelim." }
    }
    private func advance() {
        speech.stop(); answer = ""; speech.transcript = ""; checked = false; correct = false; showTip = false
        if step + 1 == total {
            if skipped == 0 { store.complete(lesson) }
            finished = true
        } else { step += 1; if step % 4 == 0 { introduced = false } }
    }
    private var completion: some View {
        VStack(alignment: .leading, spacing: 24) {
            CompletionCelebration()
            Text(skipped == 0 ? "Bugünkü adımın\ntamam!" : "Güzel bir çalışma oldu.").font(.system(.largeTitle, design: .rounded, weight: .bold))
            Text(skipped == 0 ? "Kendine zaman ayırdın. Öğrendiğin her ifade yeni bir kapı açar." : "\(skipped) adımı geçtin. Çalıştığın beceriler kaydedildi; dersi tamamlamak için daha sonra yeniden deneyebilirsin.").foregroundStyle(Palette.muted)
            Card { VStack(alignment: .leading, spacing: 14) {
                Text("Harika gidiyorsun.").font(.headline)
                Text("İpuçları olmadan bir ifade yazmayı denemek ister misin? Biraz daha zor olabilir.")
                Button("Evet, deneyelim") { challenge = true }.buttonStyle(PrimaryButton())
                Button("Bugünlük bu kadar") { dismiss() }.frame(maxWidth: .infinity).padding(12)
            } }
            Button("Karışık tekrar yap") { lesson = lesson.reordered(); reshuffleChoices(); step = 0; skipped = 0; finished = false; introduced = false }.frame(maxWidth: .infinity).padding(12)
        }
    }
}
struct BonusView: View {
    @Environment(\.lessonColor) private var accent
    let phrase: Phrase
    let language: LearningLanguage
    @Environment(\.dismiss) private var dismiss
    @State private var answer = ""
    @State private var result: Bool?
    var body: some View {
        NavigationStack {
            ScrollView { VStack(alignment: .leading, spacing: 24) {
                Text("Küçük bir meydan okuma").font(.largeTitle.bold())
                Text("\(language.title) yaz: \(phrase.turkish)").font(.title2)
                TextField("Hatırladığın kadarıyla…", text: $answer, axis: .vertical).lineLimit(3...6).padding().background(.white, in: RoundedRectangle(cornerRadius: 20)).autocorrectionDisabled()
                Button("Kontrol et") { result = AnswerChecker.accepts(answer, phrase: phrase) }.buttonStyle(PrimaryButton()).disabled(answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                if let result { Text(result ? "Harika! Yardımsız hatırladın." : "Bir daha deneyebilirsin. İstersen ara verip derse geri dön.").foregroundStyle(accent) }
                Button("Bu kadar yeter") { dismiss() }.frame(maxWidth: .infinity).padding()
            }.padding(24) }.background(Palette.cream).toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Kapat") { dismiss() } } }
        }
    }
}
