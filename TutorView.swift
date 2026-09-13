import SwiftUI

struct ChatMessage: Codable, Identifiable {
    var id = UUID()
    let role: String
    let content: String
    enum CodingKeys: String, CodingKey { case role, content }
}
enum TutorAPI {
    struct Payload: Encodable { let language: String; let level: String; let context: String; let messages: [ChatMessage]; let mode: String }
    struct Reply: Decodable { let reply: String }
    static func ask(endpoint: String, token: String, language: LearningLanguage, level: CEFR, context: Phrase, messages: [ChatMessage], teacherMode: Bool = false) async throws -> String {
        guard let url = URL(string: endpoint), url.scheme == "https", url.host != nil, url.user == nil, url.password == nil else { throw TutorError.configuration }
        guard !token.isEmpty else { throw TutorError.configuration }
        var request = URLRequest(url: url.appendingPathComponent("chat"))
        request.httpMethod = "POST"
        request.timeoutInterval = 90
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(Payload(language: language.rawValue, level: level.rawValue, context: "\(context.target) = \(context.turkish). \(context.tip)", messages: Array(messages.suffix(8)), mode: teacherMode ? "teacher" : "help"))
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw TutorError.unavailable }
        if http.statusCode == 429 { throw TutorError.rateLimit }
        guard http.statusCode == 200 else { throw TutorError.unavailable }
        let reply = try JSONDecoder().decode(Reply.self, from: data).reply
        guard !reply.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw TutorError.unavailable }
        return reply
    }
    enum TutorError: LocalizedError {
        case configuration, unavailable, rateLimit
        var errorDescription: String? {
            switch self {
            case .configuration: return "Çevrim içi öğretmen henüz bağlanmadı. Ayarlar’dan bağlantı kurulabilir."
            case .unavailable: return "Öğretmene şu anda ulaşılamıyor. Biraz sonra yeniden deneyebilirsin."
            case .rateLimit: return "Öğretmen bugün biraz yoğun. Biraz sonra yeniden deneyelim."
            }
        }
    }
}
struct TutorView: View {
    var context: Phrase? = nil
    var contextLanguage: LearningLanguage? = nil
    var contextLevel: CEFR? = nil
    var startAsTeacher = false
    var presented = false
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("aiEnabled") private var aiEnabled = false
    @AppStorage("tutorEndpoint") private var endpoint = ""
    @State private var teacherMode = false
    @State private var lessonID = ""
    @State private var teacherPhraseIndex = 0
    @State private var awaitingAnswer = false
    @State private var extraQuestions = false
    @StateObject private var speech = SpeechService()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    @State private var messages: [ChatMessage] = []
    @State private var draft = ""
    @State private var busy = false
    @State private var failure: String?
    @State private var sendTask: Task<Void, Never>?
    @State private var requestID = UUID()
    @FocusState private var focused: Bool
    private var language: LearningLanguage { contextLanguage ?? store.language }
    private var level: CEFR { contextLevel ?? store.level }
    private var availableLessons: [Lesson] { Curriculum.lessons.filter { $0.language == language && $0.level == level } }
    private var activeLesson: Lesson { availableLessons.first { $0.id == lessonID } ?? availableLessons[0] }
    private var phrase: Phrase { context ?? activeLesson.phrases[teacherPhraseIndex % activeLesson.phrases.count] }
    private var accent: Color { level.color }
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            HStack(spacing: 14) { Sprout(); VStack(alignment: .leading, spacing: 6) { Text("Ben Filiz.").font(.title.bold()); Text(aiEnabled ? "Çevrim içi yapay zekâ öğretmeni" : "Türkçe ders rehberi · çevrim dışı").font(.subheadline).foregroundStyle(Palette.muted) } }
                            Text("\(language.flag) \(language.title) · \(level.rawValue)").font(.subheadline.bold()).foregroundStyle(accent)
                            Picker("Çalışma biçimi", selection: $teacherMode) { Text("Bir şey sor").tag(false); Text("Bana öğret").tag(true) }.pickerStyle(.segmented)
                            if context == nil {
                                Picker("Ders konusu", selection: $lessonID) {
                                    Text("İlk konu").tag("")
                                    ForEach(availableLessons) { Text($0.title).tag($0.id) }
                                }
                            }
                            if teacherMode {
                                Text(aiEnabled ? "Filiz bir konuyu anlatır, sana soru sorar ve yanıtına göre devam eder. Zorluk artmadan önce sana sorar." : "Hazır anlatım ve hatırlama sorularıyla birlikte çalışalım. Çevrim içi öğretmen açıldığında yanıtlarına göre serbestçe konuşabiliriz.").font(.subheadline).foregroundStyle(Palette.muted)
                                Button(busy ? "Filiz hazırlanıyor…" : "Derse başla") {
                                    reset(); teacherPhraseIndex = 0
                                    send("Bana bu konuda özel ders ver. Önce kısa bir açıklama yap, sonra tek bir soru sor ve yanıtımı bekle.")
                                }.buttonStyle(PrimaryButton()).disabled(busy)
                            }
                            Card { VStack(alignment: .leading, spacing: 10) {
                                Text("Birlikte bakalım").font(.headline)
                                Text(phrase.target).font(.title3.bold())
                                Text(phrase.turkish).foregroundStyle(Palette.muted)
                                MemoryPicture(phrase: phrase)
                                Button { speech.speak(phrase.target, language: language) } label: { Label("İfadeyi dinle", systemImage: "speaker.wave.2.fill") }
                                Button { speech.speakGuidance(phrase.tip, phrase: phrase, language: language) } label: { Label("Filiz’in açıklamasını dinle", systemImage: "person.wave.2.fill") }
                                if let message = speech.message { Text(message).font(.footnote) }
                                Text(aiEnabled ? "Bir kelimeyi sorabilir veya birlikte kısa bir konuşma yapabiliriz. Yanıtlar bazen yanlış olabilir." : "Hazır açıklamalarla yardımcı olabilirim. Serbest sohbet için Ayarlar’dan çevrim içi öğretmeni açabilirsin.").font(.subheadline)
                            } }
                            if !teacherMode {
                                ForEach(Array(OfflineTeacher.questions.prefix(3)), id: \.self) { suggestion in questionButton(suggestion) }
                                DisclosureGroup("Diğer sorular · 6 konu", isExpanded: $extraQuestions) {
                                    ForEach(Array(OfflineTeacher.questions.dropFirst(3)), id: \.self) { suggestion in questionButton(suggestion) }
                                }.padding(14).background(.white, in: RoundedRectangle(cornerRadius: 16))
                            }
                            ForEach(messages) { message in
                                Text(message.content).textSelection(.enabled).padding(18)
                                    .frame(maxWidth: .infinity, alignment: message.role == "user" ? .trailing : .leading)
                                    .background(message.role == "user" ? accent.opacity(0.13) : .white, in: RoundedRectangle(cornerRadius: 20))
                                    .accessibilityLabel("\(message.role == "user" ? "Sen" : "Rehber"): \(message.content)")
                            }
                            if busy { ProgressView("Filiz düşünüyor… İlk bağlantı biraz sürebilir.").padding() }
                            if let failure { Text(failure + " Hazır ders açıklaması: " + phrase.tip).font(.subheadline).foregroundStyle(accent).padding(16).background(Palette.peach, in: RoundedRectangle(cornerRadius: 18)) }
                            Color.clear.frame(height: 1).id("bottom")
                        }.padding(24).frame(maxWidth: 650)
                    }.onChange(of: messages.count) { _, _ in withAnimation(animations && !reduceMotion ? .easeOut(duration: 0.2) : nil) { proxy.scrollTo("bottom", anchor: .bottom) } }
                        .onChange(of: busy) { _, _ in withAnimation(animations && !reduceMotion ? .easeOut(duration: 0.2) : nil) { proxy.scrollTo("bottom", anchor: .bottom) } }
                }
                HStack(alignment: .bottom, spacing: 12) {
                    TextField("Türkçe sorabilirsin…", text: $draft, axis: .vertical).lineLimit(1...4).padding(14).background(.white, in: RoundedRectangle(cornerRadius: 18)).focused($focused)
                        .onChange(of: draft) { _, value in if value.count > 2000 { draft = String(value.prefix(2000)) } }
                    Button { send(draft) } label: { Image(systemName: "arrow.up").font(.title3.bold()).foregroundStyle(.white).frame(width: 50, height: 50).background(accent, in: Circle()) }.accessibilityLabel("Gönder").disabled(busy || draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }.padding(16)
            }.background(Palette.cream).navigationTitle("Öğretmenim").navigationBarTitleDisplayMode(.inline)
                .toolbar { if context != nil || presented { ToolbarItem(placement: .topBarTrailing) { Button("Kapat") { dismiss() } } } }
                .onAppear { if startAsTeacher { teacherMode = true } }
                .onDisappear { cancel(); speech.stop() }
                .onChange(of: teacherMode) { _, _ in reset() }
                .onChange(of: lessonID) { _, _ in teacherPhraseIndex = 0; reset() }
                .onChange(of: store.language) { _, _ in teacherPhraseIndex = 0; reset() }
                .onChange(of: store.level) { _, _ in teacherPhraseIndex = 0; reset() }
                .onChange(of: aiEnabled) { _, _ in reset() }
        }
    }
    private func questionButton(_ question: String) -> some View {
        Button(question) { awaitingAnswer = false; send(question) }.font(.subheadline.bold()).padding(14).frame(maxWidth: .infinity, alignment: .leading).background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 16)).disabled(busy)
    }
    private func cancel() { requestID = UUID(); sendTask?.cancel(); busy = false }
    private func reset() { cancel(); messages = []; failure = nil; awaitingAnswer = false; speech.stop() }
    private func send(_ text: String) {
        let text = String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(2000))
        guard !text.isEmpty, !busy else { return }
        focused = false; draft = ""; failure = nil
        messages.append(ChatMessage(role: "user", content: text))
        if !aiEnabled {
            let reply: String
            if awaitingAnswer {
                let correct = AnswerChecker.accepts(text, phrase: phrase)
                if correct {
                    if let matching = Curriculum.lessons.first(where: { $0.language == language && $0.phrases.contains(where: { $0.target == phrase.target }) }) {
                        store.markSkill(lesson: matching, phrase: phrase, kind: .writing)
                    }
                    speech.stop()
                    FeedbackSound.shared.play(.correct)
                    if teacherMode && context == nil && teacherPhraseIndex + 1 >= activeLesson.phrases.count {
                        awaitingAnswer = false
                        reply = "Bugünkü üç ifadeyi birlikte çalıştık. Çok güzel! Bir mola verebilir veya yukarıdan başka bir konu seçip yeni bir ders başlatabilirsin. Zorluğu kendiliğimden artırmayacağım."
                    } else if teacherMode && context == nil {
                        teacherPhraseIndex += 1
                        reply = "Çok güzel! Aynı seviyede yeni bir ifadeye bakalım.\n\n\(phrase.target) → \(phrase.turkish)\n\n\(phrase.tip)\n\nŞimdi sen dene: ‘\(phrase.turkish)’ nasıl yazılır?"
                    } else { awaitingAnswer = false; reply = "Evet, doğru hatırladın! İstersen başka bir soru seçebiliriz." }
                } else { reply = "Bir daha deneyelim. Resimdeki durumu hatırla. Örnek ifade: \(phrase.target). Bunu kendi başına bir kez yazabilir misin?" }
            } else if text == "Bana küçük bir soru sor" || teacherMode {
                awaitingAnswer = true
                reply = teacherMode ? "Bugünkü küçük hedefimiz: \(activeLesson.subtitle).\n\n\(phrase.target) → \(phrase.turkish)\n\n\(phrase.tip)\n\nŞimdi sana bir soru: ‘\(phrase.turkish)’ \(language.title) nasıl yazılır?" : "Küçük bir hatırlama sorusu: ‘\(phrase.turkish)’ \(language.title) nasıl yazılır? Yanıtını aşağıya yaz."
            } else { reply = OfflineTeacher.reply(to: text, phrase: phrase, language: language) }
            messages.append(ChatMessage(role: "assistant", content: reply)); return
        }
        busy = true
        requestID = UUID()
        let id = requestID
        let history = messages
        let currentLanguage = language, currentLevel = level, currentPhrase = phrase
        sendTask = Task {
            do {
                let reply = try await TutorAPI.ask(endpoint: endpoint, token: SecureToken.read(), language: currentLanguage, level: currentLevel, context: currentPhrase, messages: history, teacherMode: teacherMode)
                guard !Task.isCancelled, id == requestID else { return }
                messages.append(ChatMessage(role: "assistant", content: reply))
            } catch {
                guard !Task.isCancelled, id == requestID else { return }
                failure = (error as? TutorAPI.TutorError)?.errorDescription ?? "Bağlantı kurulamadı. İnternetini kontrol edip tekrar deneyebilirsin."
            }
            busy = false
        }
    }
}
struct SettingsView: View {
    @EnvironmentObject private var store: LearningStore
    @AppStorage("aiEnabled") private var aiEnabled = false
    @AppStorage("tutorEndpoint") private var endpoint = ""
    @State private var endpointDraft = ""
    @State private var token = ""
    @AppStorage("soundsEnabled") private var sounds = true
    @AppStorage("animationsEnabled") private var animations = true
    @AppStorage("speechRate") private var speechRate = 0.42
    @AppStorage("voice:tr-TR") private var turkishVoice = ""
    @AppStorage("voice:nl-NL") private var dutchVoice = ""
    @AppStorage("voice:en-GB") private var englishVoice = ""
    @StateObject private var speech = SpeechService()
    @State private var saved: String?
    var body: some View {
        NavigationStack {
            Form {
                Section("Öğrenme dili") { Picker("Dil", selection: $store.language) { ForEach(LearningLanguage.allCases) { Text("\($0.flag) \($0.title)").tag($0) } } }
                Section {
                    Toggle("Çevrim içi öğretmen", isOn: $aiEnabled)
                    Text("Açtığında gönderdiğin mesajlar ve çalıştığın ifade, uygulamanın sunucusuna ve Groq’a gönderilir. Mikrofon kayıtları bu sunucuya gönderilmez. Kişisel veya hassas bilgilerini yazma. Kapatınca hazır Türkçe açıklamalar kullanılabilir.").font(.footnote)
                } header: { Text("İsteğe bağlı yapay zekâ") }
                Section("Ses ve hareket") {
                    Toggle("Küçük başarı sesleri", isOn: $sounds)
                    Toggle("Filiz ve geçiş animasyonları", isOn: $animations)
                    Text("Telefonun Hareketi Azalt ayarına da uyulur. Başarı sesleri sessiz modda çalmaz.").font(.footnote)
                    Text("Filiz sakin bir kadın sesiyle konuşur. Her dildeki mevcut kadın sesleri arasından en yüksek kaliteli olanı seçilir.").font(.footnote)
                    Picker("Türkçe rehber sesi", selection: $turkishVoice) {
                        Text("Otomatik kadın sesi").tag("")
                        ForEach(SpeechService.femaleVoices("tr-TR"), id: \.identifier) { Text($0.name).tag($0.identifier) }
                    }
                    Picker("Hollandaca sesi", selection: $dutchVoice) {
                        Text("Otomatik kadın sesi").tag("")
                        ForEach(SpeechService.femaleVoices("nl-NL"), id: \.identifier) { Text($0.name).tag($0.identifier) }
                    }
                    Picker("İngilizce sesi", selection: $englishVoice) {
                        Text("Otomatik kadın sesi").tag("")
                        ForEach(SpeechService.femaleVoices("en-GB"), id: \.identifier) { Text($0.name).tag($0.identifier) }
                    }
                    Button("Filiz’in sesini dinle") { speech.speakTurkish("Merhaba, ben Filiz. Bugün birlikte küçük bir adım atalım. Acelemiz yok. Hazır olduğunda başlayabiliriz.") }
                    Slider(value: $speechRate, in: 0.35...0.5, step: 0.01) { Text("Okuma hızı") }
                    Text("Okuma hızı: \(speechRate < 0.4 ? "Yavaş" : speechRate < 0.47 ? "Rahat" : "Doğal")").font(.subheadline)
                    Button("Ses örneğini dinle") { speech.speak(store.language == .dutch ? "Hallo, ik heet Ayşe" : "Hello, my name is Ayşe", language: store.language) }
                    Text("Varsa indirilmiş yüksek kaliteli kadın sesi kullanılır. Türkçe isimler Türkçe sesle okunur. Daha doğal sesler için iPhone’un erişilebilirlik ayarlarından Türkçe ve öğrendiğin dilin geliştirilmiş seslerini indirebilirsin.").font(.footnote)
                    if let message = speech.message { Text(message).font(.footnote) }
                }
                Section("Ses ve gizlilik") {
                    Text("Sesli okuma iPhone’un seslerini kullanır. Konuşma tanıma Apple’ın hizmetini ve internet bağlantısını gerektirebilir. Mikrofon yalnızca ‘Söylemeyi dene’ düğmesine bastığında açılır.")
                    Button("iPhone izinlerini aç") { if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) } }
                    Text("Ders ilerlemen bu cihazda saklanır. Uygulama hesap, reklam veya ücretli ders içermez.").font(.footnote)
                }
                Section {
                    DisclosureGroup("Kurulum · uygulamayı yöneten kişi için") {
                        TextField("Sunucu adresi (https://…)", text: $endpointDraft).keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                        SecureField("Uygulama erişim anahtarı", text: $token).textInputAutocapitalization(.never).autocorrectionDisabled()
                        Text("Buraya Groq API anahtarını yazmayın. Sunucunun uygulama erişim anahtarını kullanın.").font(.footnote)
                        Button("Bağlantı ayarlarını kaydet") {
                            let value = endpointDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard value.isEmpty || (URL(string: value)?.scheme == "https" && URL(string: value)?.host != nil && URL(string: value)?.user == nil && URL(string: value)?.password == nil) else { saved = "Geçerli bir HTTPS adresi girin."; return }
                            guard SecureToken.save(token.trimmingCharacters(in: .whitespacesAndNewlines)) else { saved = "Erişim anahtarı kaydedilemedi. Tekrar deneyin."; return }
                            endpoint = value
                            saved = "Bağlantı ayarları kaydedildi."
                        }
                        if let saved { Text(saved).font(.footnote) }
                    }
                }
                Section("Adım hakkında") {
                    Text("Küçük adımlar. Yeni dünyalar.").font(.headline)
                    Text("İlk sürüm · Hollandaca ve İngilizce. A1–C2 için örnek içerik; tam kurs veya resmî seviye belgesi değildir.").font(.footnote)
                }
            }.navigationTitle("Ayarlar").onDisappear { speech.stop() }.onAppear { endpointDraft = endpoint; token = SecureToken.read() }
        }
    }
}
