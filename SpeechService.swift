import AVFoundation
import Speech
import SwiftUI

@MainActor final class SpeechService: ObservableObject {
    @Published var transcript = ""
    @Published var isRecording = false
    @Published var message: String?
    private let synthesizer = AVSpeechSynthesizer()
    private let engine = AVAudioEngine()
    private var recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var timer: Task<Void, Never>?
    private var hasTap = false
    private var sessionID = UUID()

    func speak(_ text: String, language: LearningLanguage) { speak(text, locale: language.rawValue) }
    func speakTurkish(_ text: String) { speak(text, locale: "tr-TR") }
    func speakGuidance(_ text: String, phrase: Phrase, language: LearningLanguage) {
        play(SpeechText.guidance(text, phrase: phrase, locale: language.rawValue))
    }
    private func speak(_ text: String, locale: String) { play(SpeechText.parts(text, locale: locale)) }
    private func play(_ parts: [SpokenPart]) {
        stop()
        FeedbackSound.shared.stop()
        message = nil
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
            try AVAudioSession.sharedInstance().setActive(true)
            let voices = parts.map { bestVoice($0.locale) }
            guard voices.allSatisfy({ $0 != nil }) else {
                let missing = zip(parts, voices).filter { $0.1 == nil }.map { $0.0.locale }
                message = "Ses bulunamadı: " + Array(Set(missing)).sorted().joined(separator: ", ") + ". Ayarlar → Ses ve hareket bölümündeki indirme adımlarını izleyebilir veya mevcut sesle devam seçeneğini açabilirsin."; return
            }
            for (part, voice) in zip(parts, voices) {
                let utterance = AVSpeechUtterance(string: part.text)
                utterance.voice = voice
                utterance.rate = Float(UserDefaults.standard.object(forKey: "speechRate") as? Double ?? 0.42)
                utterance.pitchMultiplier = 1.0
                utterance.volume = 0.9
                utterance.preUtteranceDelay = 0
                utterance.postUtteranceDelay = 0
                synthesizer.speak(utterance)
            }
        } catch { message = "Ses çalınamadı. Lütfen tekrar dene." }
    }
    static func femaleVoices(_ locale: String) -> [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices().filter { $0.language.split(separator: "-").first == locale.split(separator: "-").first && $0.gender == .female }
            .sorted { a, b in
                if (a.language == locale) != (b.language == locale) { return a.language == locale }
                return a.quality == b.quality ? a.name < b.name : a.quality.rawValue > b.quality.rawValue
            }
    }
    private func bestVoice(_ locale: String) -> AVSpeechSynthesisVoice? {
        let available = Self.femaleVoices(locale)
        if let saved = UserDefaults.standard.string(forKey: "voice:" + locale), let selected = available.first(where: { $0.identifier == saved }) { return selected }
        if let voice = available.first { return voice }
        // Never silently substitute a male voice when the requested female voice is unavailable.
        let fallback = AVSpeechSynthesisVoice(language: locale)
        if fallback?.gender == .female { return fallback }
        if UserDefaults.standard.bool(forKey: "allowAnyVoiceFallback") {
            return fallback ?? AVSpeechSynthesisVoice.speechVoices().first { $0.language == locale }
        }
        return nil
    }
    @Published var requestingPermissions = false
    func requestPermissions() async -> Bool {
        guard !requestingPermissions else { return false }
        requestingPermissions = true
        defer { requestingPermissions = false }
        let microphoneAllowed = await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { continuation.resume(returning: $0) }
        }
        let speechAllowed = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0 == .authorized) }
        }
        if microphoneAllowed && speechAllowed {
            message = "Mikrofon ve konuşma tanıma izinleri açık. Konuşma alıştırmasına başlayabilirsin."
            return true
        }
        message = "İzin gerekiyor: " + [microphoneAllowed ? nil : "Mikrofon", speechAllowed ? nil : "Konuşma Tanıma"].compactMap { $0 }.joined(separator: ", ") + ". Daha önce reddettiysen Cihaz izinlerini aç düğmesini kullan. Kısıtlama varsa Ekran Süresi ayarlarını kontrol et."
        return false
    }
    func start(language: LearningLanguage) async {
        stop()
        FeedbackSound.shared.stop()
        message = nil
        let currentID = sessionID
        guard await requestPermissions(), currentID == sessionID else { return }
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: language.rawValue)), recognizer.isAvailable else {
            #if targetEnvironment(simulator)
            message = "Simülatörde bu dilin konuşma hizmeti kullanılamıyor. Bu, mutlaka internetinin kapalı olduğu anlamına gelmez. Gerçek iPhone veya iPad’de dene; burada dinleyip sesli tekrar ederek adımı geçebilirsin."
            #else
            message = "Bu dilin konuşma hizmeti şu anda hazır değil. Bağlantını ve cihazının dil desteğini kontrol et; şimdilik dinleyip tekrar edebilirsin."
            #endif
            return
        }
        do {
            let audio = AVAudioSession.sharedInstance()
            try audio.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .duckOthers])
            try audio.setActive(true, options: .notifyOthersOnDeactivation)
            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            // Supported does not guarantee the local model is downloaded. Let Apple
            // choose the available recognition service instead of forcing local-only.
            request.requiresOnDeviceRecognition = false
            self.recognizer = recognizer
            self.request = request
            transcript = ""
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else { throw SpeechError.noInput }
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in request.append(buffer) }
            hasTap = true
            task = recognizer.recognitionTask(with: request) { [weak self] result, error in
                let text = result?.bestTranscription.formattedString
                let final = result?.isFinal ?? false
                let failed = error != nil
                let diagnostic = error.map { " (\(($0 as NSError).domain):\(($0 as NSError).code))" } ?? ""
                Task { @MainActor [weak self] in
                    guard let self, self.sessionID == currentID else { return }
                    if let text { self.transcript = text }
                    if final || failed {
                        self.stopRecording()
                        if failed && self.transcript.isEmpty { self.message = "Ses çözümlenemedi. Ayarlar → Gizlilik ve Güvenlik bölümünde Mikrofon ve Konuşma Tanıma izinlerini kontrol et. İnternet bağlantısı gerekebilir." + diagnostic }
                    }
                }
            }
            engine.prepare()
            try engine.start()
            isRecording = true
            timer = Task { [weak self] in
                try? await Task.sleep(for: .seconds(25))
                guard !Task.isCancelled else { return }
                self?.stopRecording()
            }
        } catch { stop(); message = "Mikrofon başlatılamadı. Cihaz ayarlarında Adım için mikrofon iznini kontrol et. (\((error as NSError).domain):\((error as NSError).code))" }
    }
    func stopRecording() {
        sessionID = UUID()
        timer?.cancel(); timer = nil
        engine.stop()
        if hasTap { engine.inputNode.removeTap(onBus: 0); hasTap = false }
        request?.endAudio(); request = nil
        task?.cancel(); task = nil
        recognizer = nil
        isRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
    func stop() { synthesizer.stopSpeaking(at: .immediate); stopRecording() }
    enum SpeechError: Error { case noInput }
}
