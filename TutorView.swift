import UserNotifications
import SwiftUI
import AVFoundation

struct ChatMessage: Codable, Identifiable {
    var id = UUID()
    let role: String
    let content: String
    enum CodingKeys: String, CodingKey { case role, content }
}
enum TutorAPI {
    struct Payload: Encodable { let language: String; let level: String; let context: String; let messages: [ChatMessage]; let mode: String }
    struct Reply: Decodable { let reply: String }
    struct ServerFailure: Decodable { let error: String }
    static func describe(_ error: Error) -> String {
        if let error = error as? TutorError { return error.errorDescription ?? "Bağlantı hatası." }
        if let error = error as? URLError {
            switch error.code {
            case .timedOut: return "Sunucu zamanında yanıt vermedi. Render uyku modundan açılıyor olabilir; bir dakika sonra yeniden dene."
            case .notConnectedToInternet: return "İnternet bağlantısı yok. Wi-Fi bağlantını kontrol et."
            case .cannotFindHost, .cannotConnectToHost: return "Sunucu adresine ulaşılamıyor. Render adresini ve sunucunun çalıştığını kontrol et."
            default: return "Ağ bağlantısı kurulamadı (kod: \(error.code.rawValue)). HTTPS adresini kontrol et."
            }
        }
        return "Sunucudan beklenen yanıt alınamadı. Sunucu sürümünü kontrol et."
    }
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
        if http.statusCode == 401 { throw TutorError.unauthorized }
        if http.statusCode == 404 { throw TutorError.route }
        if http.statusCode == 503 { throw TutorError.serverConfiguration }
        if let failure = try? JSONDecoder().decode(ServerFailure.self, from: data) {
            switch failure.error {
            case "groq_auth": throw TutorError.groqAuthentication
            case "groq_key": throw TutorError.groqKey
            case "groq_forbidden": throw TutorError.groqForbidden
            case "groq_model": throw TutorError.groqModel
            case "empty_reply": throw TutorError.emptyReply
            default: break
            }
        }
        if http.statusCode == 429 { throw TutorError.rateLimit }
        guard http.statusCode == 200 else { throw TutorError.unavailable }
        let reply = try JSONDecoder().decode(Reply.self, from: data).reply
        guard !reply.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw TutorError.unavailable }
        return reply
    }
    enum TutorError: LocalizedError {
        case configuration, unavailable, rateLimit, unauthorized, route, serverConfiguration, groqAuthentication, groqKey, groqForbidden, groqModel, emptyReply
        var errorDescription: String? {
            switch self {
            case .configuration: return "Çevrim içi öğretmen henüz bağlanmadı. Ayarlar’dan bağlantı kurulabilir."
            case .unauthorized: return "Sunucu erişim anahtarını kabul etmedi (401). Bu cihazdaki anahtar Render’daki ADIM_APP_TOKEN ile aynı olmalı; Groq anahtarını buraya yazma."
            case .route: return "Sunucu yolu bulunamadı (404). Adres yalnızca https://…onrender.com olmalı; sonuna /health veya /chat ekleme."
            case .serverConfiguration: return "Sunucu ayarları eksik (503). Render’da GROQ_API_KEY ve GROQ_MODEL değerlerini kontrol et."
            case .groqAuthentication: return "Render’a ulaşıldı, ancak Groq anahtarı veya model erişimi kabul edilmedi. Render’daki GROQ_API_KEY ve Groq izinlerini kontrol et."
            case .groqKey: return "Groq API anahtarını reddetti (401). Render’daki GROQ_API_KEY değerini Groq Console’dan alınan geçerli anahtarla güncelle ve yeniden dağıt. ADIM_APP_TOKEN değişmez."
            case .groqForbidden: return "Groq isteği engellendi (403). Groq organizasyon/proje model izinlerini kontrol et. İzinler açıksa sağlayıcı erişim engeli olabilir; yalnızca anahtarı değiştirmek çözmeyebilir."
            case .groqModel: return "Groq model isteğini kabul etmedi. Render’daki GROQ_MODEL kimliğini ve model desteğini kontrol et."
            case .emptyReply: return "Groq boş yanıt verdi. Sunucuyu güncelle veya farklı bir sohbet modeli dene."
            case .unavailable: return "Sunucuya ulaşıldı ancak öğretmen yanıtı alınamadı. Render’daki Groq anahtarını, model kimliğini ve kota durumunu kontrol et."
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
    var bottomNavigationClearance: CGFloat = 0
    var onScrollFocusChange: (Bool) -> Void = { _ in }
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("readTeacherReplies") private var readReplies = true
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
    @State private var composerHeight: CGFloat = 120
    @State private var scrollFocus = false
    @Namespace private var conversationSpace
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    private var language: LearningLanguage { contextLanguage ?? store.language }
    private var level: CEFR { contextLevel ?? store.level }
    private var availableLessons: [Lesson] { Curriculum.lessons.filter { $0.language == language && $0.level == level } }
    private var activeLesson: Lesson {
        availableLessons.first { $0.id == lessonID }
            ?? availableLessons.first { $0.id == language.rawValue + "-0" }
            ?? availableLessons[0]
    }
    private var phrase: Phrase { context ?? activeLesson.phrases[teacherPhraseIndex % activeLesson.phrases.count] }
    private var accent: Color { level.color }
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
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
                                HStack(spacing: 14) {
                                    Mascot(size: 84)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Filiz’le birlikte bakalım").font(.headline)
                                        Text("Öğretmenin ve rehberin").font(.subheadline).foregroundStyle(Palette.muted)
                                    }
                                }
                                Text(phrase.target).font(.title3.bold())
                                Text(phrase.turkish).foregroundStyle(Palette.muted)
                                if let guest = StoryCharacter.allCases.first(where: { phrase.visual?.illustration == "character-" + $0.rawValue }) {
                                    HStack(spacing: 12) {
                                        CharacterAvatar(character: guest, size: 48)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Bu örnekte: " + guest.name).font(.subheadline.bold())
                                            Text("Filiz bu cümlede " + guest.name + "’i tanıtıyor.").font(.caption).foregroundStyle(Palette.muted)
                                        }
                                    }.frame(maxWidth: .infinity, alignment: .leading).padding(12)
                                        .background(Palette.green.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
                                    Text(phrase.memoryCue).font(.subheadline).foregroundStyle(Palette.muted)
                                } else {
                                    MemoryPicture(phrase: phrase)
                                }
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
                                VStack(alignment: .leading, spacing: 12) {
                                    Text((try? AttributedString(markdown: message.content, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(message.content)).textSelection(.enabled)
                                    if message.role == "assistant" {
                                        HStack {
                                            Button { speech.speakReply(message.content, language: language) } label: { Label("Yanıtı dinle", systemImage: "speaker.wave.2") }
                                            Button("Sesi durdur") { speech.stop() }
                                        }.font(.subheadline)
                                    }
                                }.padding(18)
                                    .frame(maxWidth: .infinity, alignment: message.role == "user" ? .trailing : .leading)
                                    .background(message.role == "user" ? accent.opacity(0.13) : .white, in: RoundedRectangle(cornerRadius: 20))
                                    .accessibilityLabel("\(message.role == "user" ? "Sen" : "Rehber"): \(message.content)")
                            }
                            if busy { ProgressView("Filiz düşünüyor… İlk bağlantı biraz sürebilir.").padding() }
                            if let failure { Text(failure + " Hazır ders açıklaması: " + phrase.tip).font(.subheadline).foregroundStyle(accent).padding(16).background(Palette.peach, in: RoundedRectangle(cornerRadius: 18)) }
                            Color.clear.frame(height: 1).id("bottom")
                        }.padding(24).learningWidth()
                            .background {
                                GeometryReader { geometry in
                                    Color.clear.preference(key: TutorScrollOffsetKey.self,
                                        value: geometry.frame(in: .named(conversationSpace)).minY)
                                }
                            }
                    }.coordinateSpace(name: conversationSpace)
                        .onPreferenceChange(TutorScrollOffsetKey.self) { offset in
                            // Separate thresholds prevent flicker near the transition.
                            let next = scrollFocus ? offset < -40 : offset < -100
                            guard next != scrollFocus else { return }
                            withAnimation(animations && !reduceMotion ? .easeInOut(duration: 0.25) : nil) {
                                scrollFocus = next
                                onScrollFocusChange(next)
                            }
                        }
                        .contentMargins(.bottom, composerHeight + bottomNavigationClearance + 8, for: .scrollContent)
                        .onChange(of: messages.count) { _, _ in withAnimation(animations && !reduceMotion ? .easeOut(duration: 0.2) : nil) { proxy.scrollTo("bottom", anchor: .bottom) } }
                        .onChange(of: busy) { _, _ in withAnimation(animations && !reduceMotion ? .easeOut(duration: 0.2) : nil) { proxy.scrollTo("bottom", anchor: .bottom) } }
                }
                VStack(spacing: 8) {
                    Toggle("Filiz yanıtları sesli okusun", isOn: $readReplies)
                        .font(.subheadline)
                        .onChange(of: readReplies) { _, enabled in if !enabled { speech.stop() } }
                    HStack(alignment: .bottom, spacing: 10) {
                        TextField("Türkçe sorabilirsin…", text: $draft)
                            .lineLimit(1...4).padding(.horizontal, 14).padding(.vertical, 10)
                            .frame(minHeight: scrollFocus ? 64 : 44)
                            .background(.white.opacity(reduceTransparency ? 1 : 0.45), in: RoundedRectangle(cornerRadius: 18))
                            .focused($focused).autocorrectionDisabled()
                            .submitLabel(.send).onSubmit { if !busy && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { send(draft) } }
                            .onChange(of: draft) { _, value in if value.count > 2000 { draft = String(value.prefix(2000)) } }
                        Button { send(draft) } label: {
                            Image(systemName: "arrow.up").font(.title3.bold()).foregroundStyle(.white)
                                .frame(width: 44, height: 44).background(accent, in: Circle())
                        }.accessibilityLabel("Gönder").disabled(busy || draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .padding(12)
                .background {
                    if reduceTransparency {
                        RoundedRectangle(cornerRadius: 24).fill(Palette.cream)
                    } else {
                        RoundedRectangle(cornerRadius: 24).fill(.ultraThinMaterial)
                    }
                }
                .overlay(RoundedRectangle(cornerRadius: 24).stroke(accent.opacity(0.12), lineWidth: 1))
                .padding(.horizontal, 16).padding(.vertical, 6).learningWidth()
                .background {
                    GeometryReader { geometry in
                        Color.clear.preference(key: TutorComposerHeightKey.self, value: geometry.size.height)
                    }
                }
                .padding(.bottom, bottomNavigationClearance)
            }.onPreferenceChange(TutorComposerHeightKey.self) { composerHeight = $0 }
                .background(Palette.cream).navigationTitle("Öğretmenim").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        NavigationLink { StoryCastView() } label: { Label("Filiz ve arkadaşları", systemImage: "person.2") }
                    }
                    if context != nil || presented { ToolbarItem(placement: .topBarTrailing) { Button("Kapat") { dismiss() } } }
                }
                .onAppear {
                    onScrollFocusChange(scrollFocus)
                    if startAsTeacher { teacherMode = true }
                }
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
        speech.stop()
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
            messages.append(ChatMessage(role: "assistant", content: reply))
            if readReplies { speech.speakReply(reply, language: language) }; return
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
                if readReplies { speech.speakReply(reply, language: currentLanguage) }
            } catch {
                guard !Task.isCancelled, id == requestID else { return }
                failure = TutorAPI.describe(error)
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
    @State private var testing = false
    @State private var testTask: Task<Void, Never>?
    @State private var voiceList: [String: [AVSpeechSynthesisVoice]] = [:]
    @AppStorage("storyAutoplay") private var storyAutoplay = true
    @AppStorage("storyPilot") private var storyPilot = true
    @AppStorage("storyCast") private var storyCast = true
    @AppStorage("allowAnyVoiceFallback") private var allowAnyVoice = false
    @Environment(\.scenePhase) private var scenePhase
    private func refreshVoices() {
        voiceList = Dictionary(uniqueKeysWithValues: ["tr-TR", "nl-NL", "en-GB"].map { ($0, SpeechService.femaleVoices($0)) })
    }
    var body: some View {
        NavigationStack {
            Form {
                Section("Öğrenme dili") { Picker("Dil", selection: $store.language) { ForEach(LearningLanguage.allCases) { Text("\($0.flag) \($0.title)").tag($0) } } }
                Section {
                    Toggle("Çevrim içi öğretmen", isOn: $aiEnabled)
                    Text("Açtığında gönderdiğin mesajlar ve çalıştığın ifade, uygulamanın sunucusuna ve Groq’a gönderilir. Mikrofon kayıtları bu sunucuya gönderilmez. Kişisel veya hassas bilgilerini yazma. Kapatınca hazır Türkçe açıklamalar kullanılabilir.").font(.footnote)
                } header: { Text("İsteğe bağlı yapay zekâ") }
                StudyReminderSettings()
                Section("Görünüm ve erişilebilirlik") {
                    Toggle("Geçiş animasyonları", isOn: $animations)
                    Text("Cihazın Hareketi Azalt ayarına uyulur. Yazı boyutunu cihazın erişilebilirlik ayarlarından değiştirebilirsin.").font(.footnote)
                }
                Section("Ses ve konuşma") {
                    Toggle("Küçük başarı sesleri", isOn: $sounds)
                    Text("Başarı sesleri sessiz modda çalmaz.").font(.footnote)
                    Text("Filiz sakin bir kadın sesiyle konuşur. Her dildeki mevcut kadın sesleri arasından en yüksek kaliteli olanı seçilir.").font(.footnote)
                    Picker("Türkçe rehber sesi", selection: $turkishVoice) {
                        Text("Otomatik kadın sesi").tag("")
                        ForEach(voiceList["tr-TR"] ?? [], id: \.identifier) { Text("\($0.name) · \($0.language)").tag($0.identifier) }
                    }
                    Picker("Hollandaca sesi", selection: $dutchVoice) {
                        Text("Otomatik kadın sesi").tag("")
                        ForEach(voiceList["nl-NL"] ?? [], id: \.identifier) { Text("\($0.name) · \($0.language)").tag($0.identifier) }
                    }
                    Picker("İngilizce sesi", selection: $englishVoice) {
                        Text("Otomatik kadın sesi").tag("")
                        ForEach(voiceList["en-GB"] ?? [], id: \.identifier) { Text("\($0.name) · \($0.language)").tag($0.identifier) }
                    }
                    Toggle("Hikâyeleri otomatik oku", isOn: $storyAutoplay)
                    Toggle("Hikâyelerde farklı karakter sesleri kullan", isOn: $storyCast)
                    Toggle("İlk iki hikâyede Supertonic seslerini kullan", isOn: $storyPilot).disabled(!storyCast)
                    Text("İlk merhaba ve Küçük bir rica için yapay zekâ ile üretilen sesler cihazda saklanır. Apple sesleriyle karşılaştırmak için bu seçeneği kapat.").font(.footnote)
                    Text("Cihazda varsa John için erkek sesi, Katya için farklı bir kadın sesi kullanılır.").font(.footnote)
                    Toggle("Kadın sesi yoksa mevcut sesle devam et", isOn: $allowAnyVoice)
                    Text("Bu seçenek kapalıyken karakter sesleri dışında yalnızca kadın sesleri kullanılır. Açarsan cihazın mevcut sesi kullanılabilir; kadın sesi olduğu garanti edilmez.").font(.footnote)
                    DisclosureGroup("Ses nasıl indirilir?") {
                        Text("1. iPad veya iPhone Ayarları’nı aç.\n2. Erişilebilirlik → Oku ve Seslendir (eski sürümlerde Seslendirilen İçerik) → Sesler bölümüne git.\n3. Türkçe, Hollandaca ve İngilizce için bir ses seç; varsa indirme simgesine dokun.\n4. İndirme bitince Adım’a dön ve ses listesini yenile.").font(.subheadline)
                    }
                    Text("Sesini bu uygulamadaki listeden seç. İngilizce listesi farklı aksanları da içerir. Cihaz Ayarları’ndaki seçim Adım’ın seçimini değiştirmez; burada Apple’ın uygulamaya sunduğu kadın sesleri görünür.").font(.footnote)
                    Button("Ses listesini yenile") { refreshVoices() }
                    Button("Filiz’in sesini dinle") { speech.speakTurkish("Merhaba, ben Filiz. Bugün birlikte küçük bir adım atalım. Acelemiz yok. Hazır olduğunda başlayabiliriz.") }
                    Text("Sesli okuma hızı").font(.headline)
                    Slider(value: $speechRate, in: 0.35...0.5, step: 0.01) { Text("Okuma hızı") }
                    HStack { Text("Yavaş"); Spacer(); Text("Doğal") }.font(.caption).foregroundStyle(Palette.muted)
                    Text("Okuma hızı: \(speechRate < 0.4 ? "Yavaş" : speechRate < 0.47 ? "Rahat" : "Doğal")").font(.subheadline)
                    Button("Ses örneğini dinle") { speech.speak(store.language == .dutch ? "Hallo, ik heet Katya" : "Hello, my name is Katya", language: store.language) }
                    Text("Varsa indirilmiş yüksek kaliteli kadın sesi kullanılır. Türkçe isimler Türkçe sesle okunur. Daha doğal sesler için cihazının erişilebilirlik ayarlarından Türkçe ve öğrendiğin dilin geliştirilmiş seslerini indirebilirsin.").font(.footnote)
                    if let message = speech.message { Text(message).font(.footnote) }
                }
                Section("Ses ve gizlilik") {
                    Button(speech.requestingPermissions ? "İzinler bekleniyor…" : "Mikrofon ve konuşma izni iste") {
                        Task { _ = await speech.requestPermissions() }
                    }.disabled(speech.requestingPermissions)
                    Text("Bu düğme yalnızca izin ister; kayıt başlatmaz. İlk kullanımda cihazın izin pencerelerini onayla.").font(.footnote)
                    if let message = speech.message { Text(message).font(.footnote) }

                    Text("Mikrofon ve Konuşma Tanıma izinleri ayrıdır. Cihaz Ayarları → Gizlilik ve Güvenlik bölümünde ikisi için de Adım’a izin ver. Kayıtlar Groq’a gönderilmez.").font(.footnote)
                    Text("Sesli okuma cihazının seslerini kullanır. Konuşma tanıma Apple’ın hizmetini ve internet bağlantısını gerektirebilir. Mikrofon yalnızca ‘Söylemeyi dene’ düğmesine bastığında açılır.")
                    Button("Cihaz izinlerini aç") { if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) } }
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
                        Button(testing ? "Bağlantı deneniyor…" : "Groq bağlantısını test et") {
                            testing = true; saved = nil
                            let address = endpointDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                            let access = token.trimmingCharacters(in: .whitespacesAndNewlines)
                            testTask = Task {
                                defer { testing = false }
                                do {
                                    let sample = Phrase(target: "Hello", turkish: "Merhaba", tip: "Selamlaşma", alternatives: [])
                                    let reply = try await TutorAPI.ask(endpoint: address, token: access, language: .english, level: .a1, context: sample, messages: [ChatMessage(role: "user", content: "Hello ne demek? Kısaca Türkçe açıkla.")])
                                    guard !Task.isCancelled else { return }
                                    saved = "Bağlantı başarılı. Groq yanıtı: " + reply
                                } catch { if !Task.isCancelled { saved = TutorAPI.describe(error) } }
                            }
                        }.disabled(testing)
                        Text("Test, sunucuya kısa bir örnek soru gönderir ve Groq yanıtını kontrol eder. Başarılıysa ayarları kaydet ve çevrim içi öğretmeni aç.").font(.footnote)
                        if let saved { Text(saved).font(.footnote).textSelection(.enabled) }
                    }
                }
                Section("Adım hakkında") {
                    LabeledContent("Sürüm", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—")
                    LabeledContent("Derleme", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—")
                    NavigationLink("Yenilikler") {
                        List {
                            Text("Derslere daha hızlı ulaş: ana ekranda belirgin Devam et düğmesi.")
                            Text("Daha sade ders ekranları, görünür yardım düğmeleri ve kısa tamamlama ekranı.")
                            Text("Konulara ayrılmış dersler ve sonraki konuya hazırlayan kısa konu tekrarları.")
                            Text("Çalıştığın günlerle büyüyen orkide, haftalık etkinlik görünümü ve küçük başarılar.")
                            Text("Dinleme etkinliklerinde normal ve yavaş ses, metin yardımı ve okuma seçeneği.")
                        }.scrollContentBackground(.hidden).background(Palette.cream)
                            .navigationTitle("Yenilikler").navigationBarTitleDisplayMode(.inline)
                    }
                    NavigationLink("Ders ve kart görsellerinin kaynakları") { CardCreditsView() }
                    Text("Küçük adımlar. Yeni dünyalar.").font(.headline)
                    Text("Hollandaca ve İngilizce. A1–C2 için örnek içerik; tam kurs veya resmî seviye belgesi değildir.").font(.footnote)
                }
            }.scrollContentBackground(.hidden).learningWidth().background(Palette.cream)
                .navigationTitle("Ayarlar").navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(Palette.cream, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar).onDisappear { speech.stop(); testTask?.cancel() }.onAppear { endpointDraft = endpoint; token = SecureToken.read(); refreshVoices() }.onChange(of: scenePhase) { _, phase in if phase == .active { refreshVoices() } }
        }
    }
}

private struct TutorComposerHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 120
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

private struct TutorScrollOffsetKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

// Daily reminders are scheduled on the device, so they also work offline.
struct StudyReminderSettings: View {
    @AppStorage("studyReminderEnabled") private var enabled = false
    @AppStorage("studyMorningHour") private var hour = 9
    @AppStorage("studyMorningMinute") private var minute = 30
    @AppStorage("studyEveningHour") private var eveningHour = 17
    @AppStorage("studyEveningMinute") private var eveningMinute = 30
    @Environment(\.scenePhase) private var phase
    @State private var busy = false
    @State private var denied = false
    @State private var message: String?
    private let center = UNUserNotificationCenter.current()
    private static let testID = "adim.study-test"
    private var time: Binding<Date> {
        Binding(get: {
            Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? Date()
        }, set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            hour = parts.hour ?? 9; minute = parts.minute ?? 30
        })
    }
    private var eveningTime: Binding<Date> {
        Binding(get: { Calendar.current.date(from: DateComponents(hour: eveningHour, minute: eveningMinute)) ?? Date() }, set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            eveningHour = parts.hour ?? 17; eveningMinute = parts.minute ?? 30
        })
    }
    var body: some View {
        Section("Çalışma hatırlatıcısı") {
            Toggle("Sabah ve akşam hatırlat", isOn: Binding(get: { enabled }, set: { value in
                Task { await setEnabled(value) }
            })).disabled(busy)
            DatePicker("Sabah", selection: time, displayedComponents: .hourAndMinute)
                .disabled(busy)
                .onChange(of: hour * 60 + minute) { _, _ in
                    if enabled { Task { await setEnabled(true) } }
                }
            DatePicker("Akşam", selection: eveningTime, displayedComponents: .hourAndMinute)
                .disabled(busy)
                .onChange(of: eveningHour * 60 + eveningMinute) { _, _ in
                    if enabled { Task { await setEnabled(true) } }
                }
            Text("Filiz sabah ve akşam kısa bir çalışma molasını hatırlatır. İnternet gerekmez.").font(.footnote)
            if denied {
                Button("Bildirim iznini ayarlardan aç") {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) { UIApplication.shared.open(url) }
                }
            }
            if enabled && !denied {
                Button("10 saniye sonra deneme bildirimi") { Task { await sendTest() } }.disabled(busy)
            }
            if let message { Text(message).font(.footnote).foregroundStyle(Palette.muted) }
        }
        .task { await refresh() }
        .onChange(of: phase) { _, value in if value == .active { Task { await refresh() } } }
    }
    @MainActor private func refresh() async {
        let settings = await center.notificationSettings()
        denied = settings.authorizationStatus == .denied
        if denied {
            center.removePendingNotificationRequests(withIdentifiers: StudyReminderSchedule.ids + [Self.testID])
            message = "Bildirim izni kapalı. Hatırlatıcı için cihaz ayarlarından izin verebilirsin."
        } else if enabled && !busy { await setEnabled(true, requestPermission: false) }
    }
    @MainActor private func setEnabled(_ value: Bool, requestPermission: Bool = true) async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        if !value {
            center.removePendingNotificationRequests(withIdentifiers: StudyReminderSchedule.ids + [Self.testID])
            center.removeDeliveredNotifications(withIdentifiers: StudyReminderSchedule.ids + [Self.testID])
            enabled = false; message = "Hatırlatıcı kapatıldı."
            return
        }
        do {
            var status = await center.notificationSettings().authorizationStatus
            if status == .notDetermined && requestPermission {
                _ = try await center.requestAuthorization(options: [.alert, .sound])
                status = await center.notificationSettings().authorizationStatus
            }
            denied = status == .denied
            guard status == .authorized || status == .provisional || status == .ephemeral else {
                enabled = false
                message = "Hatırlatıcı için bildirim izni gerekiyor."
                return
            }
            try await StudyReminderSchedule.schedule()
            enabled = true
            message = String(format: "Her gün %02d:%02d ve %02d:%02d için hatırlatıcılar hazır.", hour, minute, eveningHour, eveningMinute)
        } catch {
            message = "Hatırlatıcı kaydedilemedi. Lütfen yeniden dene."
        }
    }
    @MainActor private func sendTest() async {
        busy = true
        defer { busy = false }
        let content = UNMutableNotificationContent()
        content.title = "Adım · deneme hatırlatıcısı"
        content.body = "Birlikte öğrenmek için küçük bir mola verelim."
        content.sound = .default
        do {
            try await center.add(UNNotificationRequest(identifier: Self.testID, content: content,
                trigger: UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)))
            message = "Deneme bildirimi 10 saniye sonra gelecek. Görmek için uygulamayı arka plana al."
        } catch { message = "Deneme bildirimi gönderilemedi. Lütfen yeniden dene." }
    }
}

// A stable identifier per slot prevents duplicates; restore migrates the old single reminder.
@MainActor enum StudyReminderSchedule {
    static let ids = ["adim.daily-study", "adim.study-morning", "adim.study-evening"]
    static func schedule() async throws {
        let d = UserDefaults.standard, center = UNUserNotificationCenter.current()
        let morning = (d.object(forKey: "studyMorningHour") as? Int ?? 9, d.object(forKey: "studyMorningMinute") as? Int ?? 30)
        let evening = (d.object(forKey: "studyEveningHour") as? Int ?? 17, d.object(forKey: "studyEveningMinute") as? Int ?? 30)
        do {
            for (index, time) in [morning, evening].enumerated() {
                let content = UNMutableNotificationContent()
                content.title = index == 0 ? "Güne küçük bir adımla başla" : "Akşam için küçük bir öğrenme molası"
                content.body = "Filiz seni bekliyor. Bir ders ya da birkaç resimli kartla devam edelim."
                content.sound = .default
                let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: time.0, minute: time.1), repeats: true)
                try await center.add(UNNotificationRequest(identifier: ids[index + 1], content: content, trigger: trigger))
            }
            center.removePendingNotificationRequests(withIdentifiers: [ids[0]])
        } catch {
            center.removePendingNotificationRequests(withIdentifiers: Array(ids.dropFirst()))
            throw error
        }
    }
    static func restore() async {
        guard UserDefaults.standard.bool(forKey: "studyReminderEnabled") else { return }
        let center = UNUserNotificationCenter.current()
        let status = await center.notificationSettings().authorizationStatus
        guard status == .authorized || status == .provisional || status == .ephemeral else { return }
        try? await schedule()
    }
}
