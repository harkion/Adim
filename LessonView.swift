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
    @State private var practiceSession = UUID().uuidString
    @State private var choiceOrders: [[String]] = []
    private var accent: Color { lesson.level.color }
    @State private var step = 0
    @State private var answer = ""
    @State private var checked = false
    @State private var correct = false
    @State private var showTip = false
    @State private var usedHint = false
    @State private var introduced = false
    @State private var finished = false
    @State private var skipped = 0
    @State private var replacements: [LessonPracticeStep] = []
    @State private var leave = false
    @State private var help = false
    @State private var challenge = false
    @State private var requestingMicrophone = false
    @State private var speakingAttempts = 0
    @State private var writingFallback = false
    @State private var showLessonCards = false
    @FocusState private var inputFocused: Bool
    private var phrase: Phrase { lesson.phrases[steps[min(step, total - 1)].phraseIndex] }
    private var kind: ExerciseKind { writingFallback ? .writing : (steps[min(step, total - 1)].skill ?? .reading) }
    private var introduction: Bool { teacherMode && !introduced }
    private var steps: [LessonPracticeStep] { lesson.practiceSteps + replacements }
    private var total: Int { steps.count }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if finished { completion }
                    else {
                        LessonCastIntro(lesson: lesson)
                        HStack { Text("\(lesson.level.rawValue) · \(lesson.title)").font(.subheadline); Spacer(); Text("\(step + 1) / \(total)").monospacedDigit() }.foregroundStyle(Palette.muted)
                        ProgressView(value: Double(step), total: Double(total)).tint(accent)
                        if step >= lesson.practiceSteps.count { Text("Atladığın etkinliği tamamlayalım. Konuşma yerine yazmayı da çalışabilirsin.").font(.subheadline).foregroundStyle(Palette.muted) }
                        if LessonCards.topic(for: lesson) != nil {
                            Button { speech.stop(); showLessonCards = true } label: {
                                Label("Kartlarla konuyu pekiştir", systemImage: "rectangle.on.rectangle")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }.padding(16).background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
                        }
                        if steps[step].skill == nil {
                            LessonMatchingStep(words: LessonCards.words(for: lesson), language: lesson.language, onContinue: advance)
                        } else if introduction { introductionCard }
                        else { exercise.id(step).transition(.opacity.combined(with: .move(edge: .trailing))) }
                    }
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
                .sheet(isPresented: $help) { TutorView(context: phrase, contextLanguage: lesson.language, contextLevel: lesson.level) }
                .sheet(isPresented: $challenge) { BonusView(phrase: lesson.phrases.last!, language: lesson.language) }
                .sheet(isPresented: $showLessonCards) {
                    FlashcardsView(lessonLevel: lesson.level, lessonLanguage: lesson.language, presented: true, lessonTopic: LessonCards.topic(for: lesson), lessonCardIDs: LessonCards.deckIDs(for: lesson))
                }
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
                        if kind == .speaking {
                            highlightedSentence.font(.title2.bold())
                            Text("Duyulan kelimeler renklenir; bu bir telaffuz puanı değildir.")
                                .font(.caption).foregroundStyle(Palette.muted)
                        } else { Text(kind == .writing ? phrase.turkish : phrase.target).font(.title2.bold()) }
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
                        TextField("\(lesson.language.title) yaz…", text: $answer)
                            .lineLimit(2...6).padding(16).background(Palette.cream, in: RoundedRectangle(cornerRadius: 16))
                            .autocorrectionDisabled().textInputAutocapitalization(.sentences).focused($inputFocused).disabled(checked && correct)
                            .submitLabel(.done).onSubmit(submitAnswer)
                    } else {
                        Text("Mikrofon ve konuşma tanıma izni gerekir. Sesin, tanıma için Apple’a gönderilebilir.").font(.footnote).foregroundStyle(Palette.muted)
                        Button {
                            if speech.isRecording { speech.finishRecording() }
                            else {
                                speakingAttempts += 1
                                checked = false; correct = false
                                requestingMicrophone = true
                                Task { await speech.start(language: lesson.language, expectedText: phrase.target); requestingMicrophone = false }
                            }
                        } label: { Label(speech.isRecording ? "Kaydı bitir" : "Söylemeyi dene", systemImage: speech.isRecording ? "stop.circle.fill" : "mic.fill").frame(maxWidth: .infinity).padding(18).background(Palette.peach, in: RoundedRectangle(cornerRadius: 18)) }
                            .disabled(requestingMicrophone || speech.isProcessing || (checked && correct))
                        if speech.isProcessing { ProgressView("Konuşman çözümleniyor…") }
                        if !speech.transcript.isEmpty { Text("Duyduğum: \(speech.transcript)").font(.title3) }
                        Text("Bu bir telaffuz puanı değil; yalnızca duyulan kelimeleri karşılaştırıyoruz.").font(.footnote).foregroundStyle(Palette.muted)
                    }
                }
            }
            if let message = speech.message { Text(message).font(.subheadline).foregroundStyle(Palette.muted) }
            if kind == .speaking && speakingAttempts >= 2 && !speech.isRecording && !speech.isProcessing && !requestingMicrophone && !(checked && correct) {
                Button("Ses tanıma zorlanıyor · yazarak tamamla") {
                    speech.stop(); speech.message = nil
                    writingFallback = true; answer = ""; checked = false; correct = false
                    inputFocused = true
                }.padding(.vertical, 12)
            }
            if writingFallback { Text("Bu adımı yazarak tamamlıyorsun. Yazma çalışması kaydedilir; konuşma başarısı olarak sayılmaz.").font(.footnote).foregroundStyle(Palette.muted) }
            if showTip { MemoryPicture(phrase: phrase); Text(phrase.tip).padding(18).frame(maxWidth: .infinity, alignment: .leading).background(Palette.peach, in: RoundedRectangle(cornerRadius: 18)) }
            if checked {
                VStack(alignment: .leading, spacing: 8) {
                    Label(correct ? "Çok güzel, bir adım daha!" : "Birlikte tekrar bakalım.", systemImage: correct ? "checkmark.circle.fill" : "heart.fill").font(.headline)
                    if !correct { Text(kind == .speaking ? AnswerChecker.spokenFeedback(speech.transcript, phrase: phrase, language: lesson.language) : "Örnek cevap: \(kind == .writing ? phrase.target : phrase.turkish)"); Text(phrase.tip) }
                }.foregroundStyle(accent).padding(18).frame(maxWidth: .infinity, alignment: .leading).background(accent.opacity(0.13), in: RoundedRectangle(cornerRadius: 20))
            }
            Button(checked && correct ? "Devam et" : "Kontrol et", action: submitAnswer)
                .buttonStyle(PrimaryButton()).disabled(!canSubmit)
            HStack {
                Button(showTip ? "İpucunu gizle" : "Bir ipucu al") { showTip.toggle(); if showTip { usedHint = true } }.padding(.vertical, 12)
                Spacer()
                Button("Sonra tamamla") { if checked && correct { advance() } else { skipped += 1; replacements.append(steps[step].replacement); choiceOrders.append(lesson.phrases.map(\.turkish).shuffled()); advance() } }.padding(.vertical, 12)
            }.font(.subheadline)
        }
    }
    private var highlightedSentence: Text {
        let words = phrase.target.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        let highlighted = AnswerChecker.spokenWordHighlights(speech.transcript, target: phrase.target, language: lesson.language)
        return words.enumerated().reduce(Text("")) { result, item in
            result + Text((item.offset == 0 ? "" : " ") + item.element)
                .foregroundColor(highlighted.contains(item.offset) ? Palette.green : Palette.ink)
                .underline(highlighted.contains(item.offset), color: Palette.green)
        }
    }

    private var canSubmit: Bool {
        !(kind == .speaking ? speech.transcript : answer).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !speech.isRecording && !speech.isProcessing && !requestingMicrophone && (kind != .speaking || speech.finalResultReady)
    }
    private func submitAnswer() {
        guard canSubmit, !finished else { return }
                if checked && correct { advance() }
                else {
                    inputFocused = false
                    speech.stop()
                    if kind == .speaking {
                        let assessment = AnswerChecker.assessSpoken([speech.transcript] + speech.alternatives.filter { $0 != speech.transcript }, phrase: phrase, language: lesson.language)
                        if assessment == .uncertainName {
                            checked = false; correct = false
                            speech.message = "Cümlenin diğer kelimeleri eşleşiyor, ancak kişi adını net duyamadım. Bu deneme hata olarak kaydedilmedi. İsmi belirgin söyleyerek cümleyi tekrar dene."
                            return
                        }
                        correct = assessment == .accepted
                    } else {
                        correct = kind == .reading || kind == .listening ? answer == phrase.turkish : AnswerChecker.accepts(answer, phrase: phrase)
                    }
                    store.recordPhrase(lesson: lesson, phrase: phrase, skill: kind, correct: correct, independent: !usedHint, session: practiceSession)
                    checked = true
                    if correct { store.markSkill(lesson: lesson, phrase: phrase, kind: kind); FeedbackSound.shared.play(.correct) }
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
        writingFallback = false; speakingAttempts = 0
        speech.stop(); answer = ""; speech.transcript = ""; checked = false; correct = false; showTip = false; usedHint = false
        if step + 1 == total {
            store.finish(lesson)
            finished = true
        } else { step += 1; if kind == .reading { introduced = false } }
    }
    private var completion: some View {
        VStack(alignment: .leading, spacing: 24) {
            CompletionCelebration()
            Text(skipped == 0 ? "Bugünkü adımın\ntamam!" : "Güzel bir çalışma oldu.").font(.system(.largeTitle, design: .rounded, weight: .bold))
            Text(skipped == 0 ? "Kendine zaman ayırdın. Öğrendiğin her ifade yeni bir kapı açar." : "\(skipped) adımı geçtin. Bu adımların yerine ek etkinlikleri tamamladın. Ders ve çalıştığın beceriler kaydedildi.").foregroundStyle(Palette.muted)
            Card { VStack(alignment: .leading, spacing: 14) {
                Text("Harika gidiyorsun.").font(.headline)
                Text("İpuçları olmadan bir ifade yazmayı denemek ister misin? Biraz daha zor olabilir.")
                Button("Evet, deneyelim") { challenge = true }.buttonStyle(PrimaryButton())
                Button("Bugünlük bu kadar") { dismiss() }.frame(maxWidth: .infinity).padding(12)
            } }
            Button("Karışık tekrar yap") { lesson = lesson.reordered(); replacements = []; reshuffleChoices(); step = 0; skipped = 0; finished = false; introduced = false }.frame(maxWidth: .infinity).padding(12)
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
                TextField("Hatırladığın kadarıyla…", text: $answer).lineLimit(3...6).padding().background(.white, in: RoundedRectangle(cornerRadius: 20)).autocorrectionDisabled()
                    .submitLabel(.done).onSubmit { if !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { result = AnswerChecker.accepts(answer, phrase: phrase) } }
                Button("Kontrol et") { result = AnswerChecker.accepts(answer, phrase: phrase) }.buttonStyle(PrimaryButton()).disabled(answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                if let result { Text(result ? "Harika! Yardımsız hatırladın." : "Bir daha deneyebilirsin. İstersen ara verip derse geri dön.").foregroundStyle(accent) }
                Button("Bu kadar yeter") { dismiss() }.frame(maxWidth: .infinity).padding()
            }.padding(24) }.background(Palette.cream).toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Kapat") { dismiss() } } }
        }
    }
}

struct A1ReviewHub: View {
    @EnvironmentObject private var store: LearningStore
    @State private var selected: ReviewPlan?
    @AppStorage("reviewHistory") private var historyJSON = "[]"
    private var history: [ReviewResult] { (try? JSONDecoder().decode([ReviewResult].self, from: Data(historyJSON.utf8))) ?? [] }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("A1 · Bilgini dene").font(.largeTitle.bold())
                Text("Süre sınırı yok. Tekrar deneyebilirsin. Sonuçlar yalnızca uygulamada çalıştığın konuları gösterir; resmî seviye belgesi değildir.").foregroundStyle(Palette.muted)
                ForEach(ReviewPlan.a1(language: store.language, curriculum: Curriculum.lessons)) { plan in
                    let available = plan.available(completed: store.progress.completed)
                    Card {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(plan.title).font(.title2.bold())
                            Text("\(plan.questionCount) soru · okuma, dinleme ve yazma")
                            Text(plan.lessons.map(\.title).joined(separator: " · ")).font(.subheadline).foregroundStyle(Palette.muted)
                            if let last = history.last(where: { $0.planID == plan.id }) {
                                Text("Son deneme: \(last.correct) / \(last.total)").font(.headline)
                                Text(last.date, style: .date).font(.caption)
                            }
                            if available {
                                Button("Başla") { selected = plan }.buttonStyle(PrimaryButton())
                            } else {
                                Label("Önce bu bölümün derslerini tamamla: \(plan.lessons.filter { store.progress.completed.contains($0.id) }.count) / \(plan.lessons.count)", systemImage: "lock").font(.subheadline)
                            }
                        }
                    }
                }
            }.padding(24).learningWidth()
        }.background(Palette.cream).tint(Palette.review).environment(\.lessonColor, Palette.review).navigationTitle("A1 tekrarları").navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
            .fullScreenCover(item: $selected) { plan in
                A1ReviewSession(plan: plan) { result in
                    var saved = history; saved.append(result)
                    if let data = try? JSONEncoder().encode(Array(saved.suffix(100))), let text = String(data: data, encoding: .utf8) { historyJSON = text }
                }
            }
    }
}
struct A1ReviewSession: View {
    let plan: ReviewPlan
    let save: (ReviewResult) -> Void
    @Environment(\.dismiss) private var dismiss
    @StateObject private var speech = SpeechService()
    @Environment(\.scenePhase) private var scenePhase
    @State private var questions: [ReviewQuestion]
    @State private var choices: [String] = []
    @State private var index = 0
    @State private var answer = ""
    @State private var checked = false
    @State private var correct = false
    @State private var hits = 0
    @State private var missed: [ReviewQuestion] = []
    @State private var finished = false
    @State private var leaving = false
    @State private var targetedRetry = false
    @EnvironmentObject private var store: LearningStore
    @State private var practiceSession = UUID().uuidString
    @FocusState private var typing: Bool
    init(plan: ReviewPlan, save: @escaping (ReviewResult) -> Void) {
        self.plan = plan; self.save = save
        _questions = State(initialValue: plan.questions())
    }
    private var question: ReviewQuestion { questions[min(index, questions.count - 1)] }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    if finished { results }
                    else if !questions.isEmpty {
                        Text("\(index + 1) / \(questions.count)").font(.headline).monospacedDigit()
                        ProgressView(value: Double(index), total: Double(questions.count))
                        Label(question.kind.title, systemImage: question.kind.icon).foregroundStyle(Palette.green)
                        Text(question.lesson.title).font(.subheadline).foregroundStyle(Palette.muted)
                        Card {
                            VStack(alignment: .leading, spacing: 18) {
                                if question.kind == .listening {
                                    Text("Dinle ve Türkçe anlamını seç.").font(.title2.bold())
                                    Button { speech.speak(question.phrase.target, language: question.lesson.language) } label: { Label("Dinle", systemImage: "speaker.wave.2.fill").font(.title2) }
                                } else {
                                    Text(question.kind == .writing ? question.phrase.turkish : question.phrase.target).font(.title2.bold())
                                }
                                if question.kind == .writing {
                                    TextField("\(question.lesson.language.title) yaz…", text: $answer)
                                        .lineLimit(2...5).autocorrectionDisabled().textInputAutocapitalization(.sentences)
                                        .focused($typing).disabled(checked)
                                        .submitLabel(.done).onSubmit { if !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { check() } }
                                } else {
                                    ForEach(choices, id: \.self) { choice in
                                        Button { answer = choice } label: {
                                            HStack { Text(choice); Spacer(); Image(systemName: answer == choice ? "checkmark.circle.fill" : "circle") }
                                                .padding(16).background(Palette.cream, in: RoundedRectangle(cornerRadius: 16))
                                        }.disabled(checked)
                                    }
                                }
                            }
                        }
                        if let message = speech.message { Text(message).font(.footnote) }
                        if checked {
                            Text(correct ? "Doğru!" : "Bu konuyu bir daha çalışalım.").font(.headline)
                            Text(question.phrase.target + " — " + question.phrase.turkish)
                            Text(question.phrase.tip).foregroundStyle(Palette.muted)
                        }
                        Button(checked ? "Devam et" : "Kontrol et") { checked ? next() : check() }
                            .buttonStyle(PrimaryButton()).disabled(!checked && answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        if !checked { Button("Bilmiyorum, tekrar listesine ekle") { answer = ""; check() } }
                    }
                }.padding(24).learningWidth()
            }.background(Palette.cream).tint(Palette.review).environment(\.lessonColor, Palette.review)
                .navigationTitle(targetedRetry ? "Yanlışları tekrar et" : plan.title).navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Kapat") { if finished { dismiss() } else { leaving = true } } } }
                .alert("Tekrara ara verelim mi?", isPresented: $leaving) {
                    Button("Ara ver") { dismiss() }; Button("Devam et", role: .cancel) {}
                } message: { Text("Bitmemiş deneme kaydedilmez. Ders ilerlemen korunur.") }
                .onAppear { prepareChoices() }.onDisappear { speech.stop() }
                .onChange(of: scenePhase) { _, phase in if phase != .active { speech.stop() } }
        }
    }
    private var results: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Tekrar tamamlandı").font(.largeTitle.bold())
            Text("\(hits) / \(questions.count) doğru").font(.title.bold())
            Text(missed.isEmpty ? "Bu turdaki tüm soruları doğru yanıtladın." : "Şu konulara yeniden göz at:").foregroundStyle(Palette.muted)
            ForEach(plan.lessons.filter { lesson in missed.contains { $0.lesson.id == lesson.id } }) { lesson in
                Text("• " + lesson.title).font(.headline)
                ForEach(missed.filter { $0.lesson.id == lesson.id }) { item in
                    Text(item.phrase.target + " — " + item.phrase.turkish).font(.subheadline)
                }
            }
            if !missed.isEmpty { Button("Yanlışları tekrar et") { restart(questions: missed.shuffled(), targeted: true) }.buttonStyle(PrimaryButton()) }
            Button("Yeni deneme") { restart(questions: plan.questions(), targeted: false) }.buttonStyle(PrimaryButton())
            Button("Tekrarlara dön") { dismiss() }
        }
    }
    private func prepareChoices() {
        guard !questions.isEmpty else { return }
        let correct = question.phrase.turkish
        let alternatives = Array(Set(plan.lessons.flatMap(\.phrases).map(\.turkish))).filter { $0 != correct }.shuffled()
        choices = (Array(alternatives.prefix(2)) + [correct]).shuffled()
    }
    private func check() {
        guard !checked else { return }
        typing = false; speech.stop()
        correct = question.kind == .writing ? AnswerChecker.accepts(answer, phrase: question.phrase) : answer == question.phrase.turkish
        store.recordPhrase(lesson: question.lesson, phrase: question.phrase, skill: question.kind, correct: correct, independent: true, session: practiceSession)
        if correct { hits += 1 } else { missed.append(question) }
        checked = true
    }
    private func next() {
        guard checked else { return }
        if index + 1 == questions.count {
            finished = true
            save(ReviewResult(planID: plan.id + (targetedRetry ? ":retry" : ""), date: Date(), correct: hits, total: questions.count, missedLessonIDs: Array(Set(missed.map { $0.lesson.id })).sorted()))
        } else { index += 1; answer = ""; checked = false; correct = false; prepareChoices() }
    }
    private func restart(questions newQuestions: [ReviewQuestion], targeted: Bool) {
        questions = newQuestions; targetedRetry = targeted; index = 0; answer = ""; checked = false; correct = false
        hits = 0; missed = []; finished = false; prepareChoices()
    }
}
