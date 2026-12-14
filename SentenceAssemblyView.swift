import SwiftUI

/// Shared by optional lesson practice and stories. Supplied words remain distinct from spelling evidence.
struct SentenceAssemblyExercise: View {
    var storyTopic: String? = nil
    var storyTurn: Int? = nil
    var storySpeaker: String? = nil
    @AppStorage("storyAutoplay") private var autoplay = true
    @Binding var round: SentenceAssembly
    let language: LearningLanguage
    let onResult: (SentenceAssembly.Result) -> Void
    let onContinue: () -> Void
    @State private var reordering = false
    @StateObject private var speech = SpeechService()
    @Environment(\.scenePhase) private var scenePhase
    private var passed: Bool { round.lastCorrect == true }
    private var feedback: String? {
        round.lastCorrect.map { $0 ? "Cümleyi doğru kurdun." : "Birlikte bakalım. Kelimelerin sırasını değiştirip yeniden deneyebilirsin." }
    }
    private var canCheck: Bool { !round.selected.isEmpty && (round.assisted || speech.playbackCompleted) }
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Dinlediğin cümleyi kur.").font(.title2.bold())
            ViewThatFits(in: .horizontal) {
                HStack { playbackButtons }
                VStack { playbackButtons }
            }
            Text("Kelimelere dokunarak ekle veya geri al. İstersen sürükleyerek sıralayabilirsin.").font(.subheadline)
            if round.readingAlternative { Text("Bu kez okuyarak cümle kuruyorsun. Dinleme başarısı olarak kaydedilmez.") }
            if round.assisted { Text(round.phrase.target).font(.title3.bold()) }
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Cümlen").font(.headline)
                    Spacer()
                    if round.selected.count > 1 && !passed {
                        Button(reordering ? "Bitti" : "Sırayı değiştir") { reordering.toggle() }
                            .frame(minHeight: 44).font(.subheadline.bold())
                    }
                }
                if round.selected.isEmpty { Text("Kelimeleri aşağıdan seç.").foregroundStyle(Palette.muted) }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 130))], spacing: 12) {
                    ForEach(round.selected, id: \.self) { id in
                        let word = round.tokens[id].text
                        VStack(spacing: 6) {
                            Button(word) { round.remove(id); round.clearFeedback() }.buttonStyle(SecondaryButton())
                                .accessibilityLabel("\(word), cümleden çıkar")
                                .draggable(round.session + ":" + String(id))
                                .dropDestination(for: String.self) { items, _ in drop(items, before: id) }
                                .accessibilityAction(named: "Öne taşı") { round.move(id, offset: -1) }
                                .accessibilityAction(named: "Arkaya taşı") { round.move(id, offset: 1) }
                            if reordering {
                                HStack {
                                    Button { round.move(id, offset: -1) } label: { Image(systemName: "arrow.left").frame(minWidth: 44, minHeight: 44) }.accessibilityLabel("\(word): öne taşı").disabled(round.selected.first == id)
                                    Button { round.move(id, offset: 1) } label: { Image(systemName: "arrow.right").frame(minWidth: 44, minHeight: 44) }.accessibilityLabel("\(word): arkaya taşı").disabled(round.selected.last == id)
                                }.buttonStyle(.bordered)
                            }
                        }.disabled(passed)
                    }
                }
                if reordering {
                    Text("Sona bırak").font(.subheadline).frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle()).dropDestination(for: String.self) { items, _ in drop(items, before: nil) }
                }
            }.padding(16).background(Palette.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
            Text("Kelimeler").font(.headline)
                .onChange(of: round.selected.count) { _, count in
                    if count < 2 { reordering = false }
                }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 130))], spacing: 12) {
                ForEach(round.bank, id: \.self) { id in
                    Button(round.tokens[id].text) { round.place(id); round.clearFeedback() }
                        .buttonStyle(SecondaryButton()).disabled(round.selected.contains(id) || passed)
                        .draggable(round.session + ":" + String(id))
                        .accessibilityHint("Cümlenin sonuna ekler.")
                }
            }
            if let message = speech.message { Text(message).foregroundStyle(Palette.muted) }
            if let feedback { Label(feedback, systemImage: passed ? "checkmark.circle.fill" : "arrow.clockwise").font(.headline) }
            if passed {
                Button("Devam et") { speech.stop(); onContinue() }.buttonStyle(PrimaryButton())
            } else {
                Button("Kontrol et", action: check).buttonStyle(PrimaryButton()).disabled(!canCheck)
                Button("Cümleyi göster · yardım") { round.revealTranscript() }.buttonStyle(SecondaryButton())
                Button("Şu an dinleyemiyorum · okuyarak kur") { speech.stop(); round.useReadingAlternative() }.buttonStyle(SecondaryButton())
            }
            Text("Sesi yeniden dinlemek yardım sayılmaz. Metni görmek yardımlı çalışma olarak kaydedilir. Kelime seçmek, yardımsız yazma değildir.").font(.footnote).foregroundStyle(Palette.muted)
        }.onAppear {
            if storySpeaker != nil, autoplay, !round.readingAlternative, !passed, scenePhase == .active { listen() }
        }.onDisappear { speech.stop() }
            .onChange(of: scenePhase) { _, phase in if phase != .active { speech.stop() } }
    }
    private func listen(slower: Bool = false) {
        if let storySpeaker {
            speech.speakStory(round.phrase.target, speaker: storySpeaker, language: language, slower: slower, topic: storyTopic, turn: storyTurn)
        } else { speech.speak(round.phrase.target, language: language, slower: slower) }
    }
    private var playbackButtons: some View {
        Group {
            Button { listen() } label: { Label("Dinle", systemImage: "speaker.wave.2") }.buttonStyle(SecondaryButton())
            Button { listen(slower: true) } label: { Label("Yavaş dinle", systemImage: "tortoise") }.buttonStyle(SecondaryButton())
        }
    }
    private func drop(_ items: [String], before id: Int?) -> Bool {
        guard !passed, items.count == 1, let value = items.first else { return false }
        return round.acceptDrop(value, before: id)
    }
    private func check() {
        guard !passed, let result = round.submit(audioCompleted: speech.playbackCompleted) else { return }
        onResult(result)
        if !result.correct { round.revealTranscript() }
    }
}

struct ListeningConstructionPractice: View {
    @ObservedObject var session: ListeningConstructionSession
    private var lesson: Lesson { session.lesson }
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(lesson.title).font(.headline)
                    if session.index < lesson.phrases.count {
                        Text("\(session.index + 1) / \(lesson.phrases.count)").foregroundStyle(Palette.muted)
                        SentenceAssemblyExercise(round: $session.round, language: lesson.language, onResult: { result in
                            if result.firstAttempt { store.recordReconstruction(lesson: lesson, phrase: session.round.phrase, result: result, session: session.round.session) }
                        }, onContinue: {
                            session.index += 1
                            if session.index < lesson.phrases.count { session.round = SentenceAssembly(phrase: lesson.phrases[session.index], session: session.round.session) }
                        }).id(session.index)
                    } else {
                        Label("Cümle kurma çalışman tamamlandı.", systemImage: "checkmark.circle.fill").font(.title2)
                        Text("Bu çalışma kelime bankasıyla cümle kurma olarak kaydedildi. Ders tamamlanma durumun değişmedi.")
                        Button("Derslere dön") { dismiss() }.buttonStyle(PrimaryButton())
                    }
                }.padding(24).learningWidth()
            }.background(Palette.cream).navigationTitle("Dinle ve kur").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Kapat") { dismiss() } } }
        }
    }
}

/// The presenting topic owns this session, so history-driven modal updates cannot reset answers.
@MainActor final class ListeningConstructionSession: ObservableObject, Identifiable {
    let id = UUID()
    let lesson: Lesson
    @Published var index = 0
    @Published var round: SentenceAssembly
    init(lesson: Lesson) {
        self.lesson = lesson
        round = SentenceAssembly(phrase: lesson.phrases[0])
    }
}
