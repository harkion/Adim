import AVFoundation
import Speech
import NaturalLanguage
import SwiftUI
import UIKit

// Publish level changes separately so text highlighting does not rerun per audio buffer.
@MainActor final class InputMeter: ObservableObject {
    @Published var value = 0.0
}

@MainActor final class SpeechService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate, AVAudioPlayerDelegate {
    @Published private(set) var playbackCompleted = false
    @Published private(set) var isPlaying = false
    private var pendingUtterances = Set<ObjectIdentifier>()
    override init() { super.init(); synthesizer.delegate = self }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor [weak self] in
            guard let self, self.pendingUtterances.remove(id) != nil else { return }
            if self.pendingUtterances.isEmpty { self.playbackCompleted = true; self.isPlaying = false }
        }
    }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor [weak self] in
            guard let self, self.pendingUtterances.contains(id) else { return }
            // One cancelled part invalidates the entire prompt.
            self.stop()
        }
    }
    @Published var transcript = ""
    let meter = InputMeter()
    private var lastSound: TimeInterval = 0
    private var matchSince: TimeInterval?
    @Published var isRecording = false
    @Published var isProcessing = false
    @Published var finalResultReady = false
    @Published var alternatives: [String] = []
    var rankedTranscripts: [String] {
        Array(([transcript] + alternatives.filter { $0 != transcript }).prefix(5))
    }
    private var matchedTranscript: String?
    @Published var message: String?
    private let synthesizer = AVSpeechSynthesizer()
    private let engine = AVAudioEngine()
    private var recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var timer: Task<Void, Never>?
    private var hasTap = false
    private var sessionID = UUID()
    private let audioOwner = UUID()

    func speak(_ text: String, language: LearningLanguage, slower: Bool = false) {
        play(SpeechText.parts(text, locale: language.rawValue), rateMultiplier: slower ? 0.40 : 1)
    }
    func speakTurkish(_ text: String) { speak(text, locale: "tr-TR") }
    func speakGuidance(_ text: String, phrase: Phrase, language: LearningLanguage) {
        play(SpeechText.guidance(text, phrase: phrase, locale: language.rawValue))
    }
    func speakReply(_ text: String, language: LearningLanguage) {
        let plain = (try? AttributedString(markdown: text, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))).map { String($0.characters) } ?? text
        let tokenizer = NLTokenizer(unit: .sentence)
        tokenizer.string = plain
        var segments: [SpokenPart] = []
        tokenizer.enumerateTokens(in: plain.startIndex..<plain.endIndex) { range, _ in
            let sentence = String(plain[range])
            let detector = NLLanguageRecognizer()
            detector.processString(sentence)
            let locale: String
            switch detector.dominantLanguage {
            case .english where language == .english: locale = "en-GB"
            case .dutch where language == .dutch: locale = "nl-NL"
            default: locale = "tr-TR"
            }
            segments.append(contentsOf: SpeechText.parts(sentence, locale: locale))
            return true
        }
        play(segments.isEmpty ? [SpokenPart(text: plain, locale: "tr-TR")] : segments)
    }
    private func speak(_ text: String, locale: String) { play(SpeechText.parts(text, locale: locale)) }
    private var storyVoices: [AVSpeechSynthesisVoice]?
    private var clipPlayer: AVAudioPlayer?
    private var clipFallback: (() -> Void)?

    private struct Clip: Decodable {
        let topic, turn, speaker, language, text, asset: String
    }
    private static let clips: [Clip] = {
        guard let data = NSDataAsset(name: "story-pilot")?.data else { return [] }
        return (try? JSONDecoder().decode([Clip].self, from: data)) ?? []
    }()
    static func hasNarration(_ topic: String) -> Bool { clips.contains { $0.topic == topic } }
    static var narrationEnabled: Bool {
        (UserDefaults.standard.object(forKey: "storyPilot") as? Bool ?? true) &&
        (UserDefaults.standard.object(forKey: "storyCast") as? Bool ?? true)
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        let id = ObjectIdentifier(player)
        Task { @MainActor [weak self] in
            guard let self, let active = self.clipPlayer, ObjectIdentifier(active) == id else { return }
            self.clipPlayer = nil
            let fallback = self.clipFallback
            self.clipFallback = nil
            if flag {
                self.playbackCompleted = true
                self.isPlaying = false
            } else { fallback?() }
        }
    }
    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        audioPlayerDidFinishPlaying(player, successfully: false)
    }
    func speakStory(_ text: String, speaker: String, language: LearningLanguage, slower: Bool = false,
                    topic: String? = nil, turn: Int? = nil) {
        if Self.narrationEnabled, let topic, let turn,
           let clip = Self.clips.first(where: { $0.topic == topic && $0.turn == String(turn) &&
               $0.language == language.rawValue && $0.speaker == speaker && $0.text == text }),
           let data = NSDataAsset(name: clip.asset)?.data,
           let player = try? AVAudioPlayer(data: data) {
            play(SpeechText.parts(text, locale: language.rawValue), rateMultiplier: slower ? 0.40 : 1,
                 speaker: speaker, player: player)
            return
        }
        play(SpeechText.parts(text, locale: language.rawValue), rateMultiplier: slower ? 0.40 : 1, speaker: speaker)
    }

    private func castVoice(_ speaker: String, locale: String) -> AVSpeechSynthesisVoice? {
        if storyVoices == nil { storyVoices = AVSpeechSynthesisVoice.speechVoices() }
        let candidates = (storyVoices ?? []).filter { $0.language == locale }
            .sorted { a, b in
                a.quality == b.quality ? a.identifier < b.identifier : a.quality.rawValue > b.quality.rawValue
            }
        let women = candidates.filter { $0.gender == .female }
        let selected = UserDefaults.standard.string(forKey: "voice:" + locale)
        if UserDefaults.standard.object(forKey: "storyCast") as? Bool ?? true {
            if speaker == "John", let voice = candidates.first(where: { $0.gender == .male }) { return voice }
            if speaker != "Filiz" {
                let base = selected.flatMap { id in women.first { $0.identifier == id } } ?? women.first
                let others = women.filter { $0.identifier != base?.identifier }
                if let voice = speaker == "Katya" ? others.first : others.last { return voice }
            }
        }
        if let selected, !selected.isEmpty { return bestVoice(locale) }
        return women.first ?? bestVoice(locale)
    }

    private func play(_ parts: [SpokenPart], rateMultiplier: Float = 1, speaker: String? = nil, player: AVAudioPlayer? = nil) {
        if speaker != nil && !isRecording && !isProcessing {
            cancelNarration()
        } else { stop() }
        FeedbackSound.shared.stop()
        message = nil
        let currentID = sessionID
        isPlaying = true
        AudioSessionControl.activate(owner: audioOwner, category: .playback, mode: .spokenAudio) { [weak self] result in
            guard let self, currentID == self.sessionID else { return }
            guard case .success = result else { self.isPlaying = false; self.message = "Ses çalınamadı. Lütfen tekrar dene."; return }
            if let player {
                player.delegate = self
                player.enableRate = true
                let speed = UserDefaults.standard.object(forKey: "speechRate") as? Double ?? 0.42
                player.rate = Float(speed / 0.42) * (rateMultiplier < 1 ? 0.85 : 1)
                self.clipPlayer = player
                self.clipFallback = { [weak self] in
                    self?.enqueueSpeech(parts, rateMultiplier: rateMultiplier, speaker: speaker)
                }
                if player.play() { return }
                self.clipPlayer = nil
                self.clipFallback = nil
            }
            self.enqueueSpeech(parts, rateMultiplier: rateMultiplier, speaker: speaker)
        }
    }
    private func enqueueSpeech(_ parts: [SpokenPart], rateMultiplier: Float, speaker: String?) {
        guard !parts.isEmpty else {
            isPlaying = false
            message = "Okunacak metin yok."
            return
        }
        let voices = parts.map { part -> AVSpeechSynthesisVoice? in
            if let speaker { return castVoice(speaker, locale: part.locale) }
            return bestVoice(part.locale)
        }
        guard voices.allSatisfy({ $0 != nil }) else {
            isPlaying = false
            let missing = zip(parts, voices).filter { $0.1 == nil }.map { $0.0.locale }
            message = "Ses bulunamadı: " + Array(Set(missing)).sorted().joined(separator: ", ") + ". Ayarlar → Ses ve konuşma bölümündeki indirme adımlarını izleyebilir veya mevcut sesle devam seçeneğini açabilirsin."; return
        }
        for (part, voice) in zip(parts, voices) {
            let utterance = AVSpeechUtterance(string: part.text)
            utterance.voice = voice
            utterance.rate = Float(UserDefaults.standard.object(forKey: "speechRate") as? Double ?? 0.42) * rateMultiplier
            utterance.pitchMultiplier = 1.0
            utterance.volume = 0.9
            utterance.preUtteranceDelay = 0
            utterance.postUtteranceDelay = 0
            pendingUtterances.insert(ObjectIdentifier(utterance))
            synthesizer.speak(utterance)
        }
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
    @Published private(set) var permissionDenied = false
    @Published var requestingPermissions = false
    func requestPermissions() async -> Bool {
        guard !requestingPermissions else { return false }
        requestingPermissions = true
        defer { requestingPermissions = false }
        let microphoneAllowed = await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { continuation.resume(returning: $0) }
        }
        permissionDenied = !microphoneAllowed
        guard microphoneAllowed else {
            message = "Mikrofon izni gerekiyor. Ayarlar’dan mikrofon iznini açabilir veya yazarak devam edebilirsin."
            return false
        }
        let speechAllowed = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0 == .authorized) }
        }
        permissionDenied = !speechAllowed
        if speechAllowed {
            message = "Mikrofon ve konuşma tanıma izinleri açık. Konuşma alıştırmasına başlayabilirsin."
            return true
        }
        message = "Konuşma tanıma izni gerekiyor. Ayarlar’dan izni açabilir veya yazarak devam edebilirsin."
        return false
    }
    func start(language: LearningLanguage, phrase: Phrase) async {
        stop()
        transcript = ""; alternatives = []; finalResultReady = false
        FeedbackSound.shared.stop()
        message = nil
        let currentID = sessionID
        guard await requestPermissions(), currentID == sessionID else { return }
        // A system permission dialog temporarily makes the scene inactive.
        for _ in 0..<20 where UIApplication.shared.applicationState == .inactive {
            do { try await Task.sleep(for: .milliseconds(100)) } catch { return }
        }
        guard currentID == sessionID, !Task.isCancelled else { return }
        guard UIApplication.shared.applicationState == .active else {
            message = "Mikrofon hazır değil. Uygulamaya dönünce tekrar dene."
            return
        }
        message = nil
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: language.rawValue)), recognizer.isAvailable else {
            message = "Ses tanıma şu anda kullanılamıyor. İstersen yazarak devam et."
            return
        }
        do {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                AudioSessionControl.activate(owner: audioOwner, category: .playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .duckOthers]) { continuation.resume(with: $0) }
            }
            guard currentID == sessionID else { return }
            guard !Task.isCancelled else { stop(); return }
            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            request.contextualStrings = AnswerChecker.recognitionNames(for: phrase.target)
            // Supported does not guarantee the local model is downloaded. Let Apple
            // choose the available recognition service instead of forcing local-only.
            request.requiresOnDeviceRecognition = false
            self.recognizer = recognizer
            self.request = request
            transcript = ""
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else { throw SpeechError.noInput }
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
                request.append(buffer)
                guard let channel = buffer.floatChannelData?[0], buffer.frameLength > 0 else { return }
                var energy: Float = 0
                for i in 0..<Int(buffer.frameLength) { energy += channel[i] * channel[i] }
                let rms = Double((energy / Float(buffer.frameLength)).squareRoot())
                let now = ProcessInfo.processInfo.systemUptime
                Task { @MainActor [weak self] in
                    guard let self, self.sessionID == currentID, self.isRecording else { return }
                    if rms > 0.008 { self.lastSound = now }
                    self.meter.value = min(1, rms * 14)
                }
            }
            hasTap = true
            task = recognizer.recognitionTask(with: request) { [weak self] result, error in
                let text = result?.bestTranscription.formattedString
                let candidates = result?.transcriptions.prefix(5).map(\.formattedString) ?? []
                let final = result?.isFinal ?? false
                let failed = error != nil
                Task { @MainActor [weak self] in
                    self?.receive(text: text, candidates: candidates, final: final, failed: failed,
                                  currentID: currentID, phrase: phrase, language: language)
                }
            }
            engine.prepare()
            try engine.start()
            isRecording = true
            let started = ProcessInfo.processInfo.systemUptime
            lastSound = started
            timer = Task { [weak self] in
                while !Task.isCancelled {
                    do { try await Task.sleep(for: .milliseconds(150)) } catch { return }
                    guard let self, self.sessionID == currentID, self.isRecording else { return }
                    let now = ProcessInfo.processInfo.systemUptime
                    if SpeakingTiming.shouldFinish(elapsed: now - started, quiet: now - self.lastSound,
                                                  stableMatch: self.matchSince.map { now - $0 }) {
                        self.finishRecording()
                        return
                    }
                }
            }
        } catch { guard currentID == sessionID else { return }; stop(); message = "Mikrofon başlatılamadı. Cihaz ayarlarında Adım için mikrofon iznini kontrol et. (\((error as NSError).domain):\((error as NSError).code))" }
    }
    private func receive(text: String?, candidates: [String], final: Bool, failed: Bool,
                         currentID: UUID, phrase: Phrase, language: LearningLanguage) {
        guard self.sessionID == currentID else { return }
        if let text {
            if transcript != text || alternatives != candidates {
                let revised = transcript != text
                transcript = text
                alternatives = candidates
                let match = rankedTranscripts.first {
                    AnswerChecker.acceptsSpoken($0, phrase: phrase, language: language)
                }
                // A revised partial can start or revoke the silence timer, never award credit.
                if revised || match != matchedTranscript {
                    matchedTranscript = match
                    matchSince = match == nil ? nil : ProcessInfo.processInfo.systemUptime
                }
            }
        }
        guard final || failed else { return }
        self.finalResultReady = final && !failed && !(text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if !self.finalResultReady {
            self.message = "Sesini net alamadım. Bu deneme sayılmadı. Tekrar deneyebilir ya da yazarak devam edebilirsin."
        }
        self.stopRecording()
    }

    func finishRecording() {
        guard isRecording else { return }
        timer?.cancel()
        if engine.isRunning { engine.stop() }
        if hasTap { engine.inputNode.removeTap(onBus: 0); hasTap = false }
        request?.endAudio()
        isRecording = false
        meter.value = 0
        isProcessing = true
        let finishingID = sessionID
        timer = Task { [weak self] in
            try? await Task.sleep(for: .seconds(6))
            guard !Task.isCancelled, let self, self.sessionID == finishingID else { return }
            self.message = "Ses tanıma zamanında tamamlanmadı. Bu deneme hata olarak kaydedilmedi; tekrar deneyebilirsin."
            self.stopRecording()
        }
    }
    func stopRecording() {
        sessionID = UUID()
        matchSince = nil
        matchedTranscript = nil
        meter.value = 0
        timer?.cancel(); timer = nil
        if engine.isRunning { engine.stop() }
        if hasTap { engine.inputNode.removeTap(onBus: 0); hasTap = false }
        request?.endAudio(); request = nil
        task?.cancel(); task = nil
        recognizer = nil
        isRecording = false
        isProcessing = false
        AudioSessionControl.deactivate(owner: audioOwner)
    }
    func cancelNarration() {
        clipPlayer?.delegate = nil
        clipPlayer?.stop()
        clipPlayer = nil
        clipFallback = nil
        sessionID = UUID()
        pendingUtterances.removeAll()
        playbackCompleted = false
        isPlaying = false
        if synthesizer.isSpeaking || synthesizer.isPaused { synthesizer.stopSpeaking(at: .immediate) }
    }
    func stop() {
        cancelNarration()
        stopRecording()
    }
    enum SpeechError: Error { case noInput }
}

// Every session change, including feedback sounds, uses one serial worker.
// An older completion or disappearing view must not stop a newer audio owner.
@MainActor enum AudioSessionControl {
    private static let queue = DispatchQueue(label: "adim.audio-session", qos: .userInitiated)
    private static var owner: UUID?
    private static var revision = UUID()
    private static var activeNarration: UUID?

    static func activate(owner requestedOwner: UUID, category: AVAudioSession.Category,
                         mode: AVAudioSession.Mode = .default,
                         options: AVAudioSession.CategoryOptions = [],
                         completion: @escaping @MainActor (Result<Void, Error>) -> Void) {
        let narration = category == .playback && mode == .spokenAudio && options.isEmpty
        if narration && activeNarration == requestedOwner {
            completion(.success(()))
            return
        }
        activeNarration = nil
        owner = requestedOwner
        let ticket = UUID()
        revision = ticket
        queue.async {
            let result: Result<Void, Error> = Result {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(category, mode: mode, options: options)
                try session.setActive(true)
            }
            Task { @MainActor in
                guard revision == ticket else { completion(.failure(CancellationError())); return }
                if narration, case .success = result { activeNarration = requestedOwner }
                completion(result)
            }
        }
    }

    static func deactivate(owner requestedOwner: UUID) {
        guard owner == requestedOwner else { return }
        activeNarration = nil
        owner = nil
        revision = UUID()
        queue.async {
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }
}
