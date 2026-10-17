import SwiftUI
import AVFoundation

extension CEFR {
    var color: Color {
        switch self {
        case .a1: return Palette.green
        case .a2: return Color(red: 0.05, green: 0.40, blue: 0.45)
        case .b1: return Color(red: 0.18, green: 0.34, blue: 0.64)
        case .b2: return Color(red: 0.43, green: 0.28, blue: 0.61)
        case .c1: return Color(red: 0.62, green: 0.29, blue: 0.12)
        case .c2: return Color(red: 0.61, green: 0.22, blue: 0.36)
        }
    }
}
private struct LessonColorKey: EnvironmentKey { static let defaultValue = Palette.green }
extension EnvironmentValues {
    var lessonColor: Color { get { self[LessonColorKey.self] } set { self[LessonColorKey.self] = newValue } }
}
// The bundled illustration stays the same across languages and level colors.
private enum TeacherArtwork {
    static let image: UIImage = {
        guard let url = Bundle.main.url(forResource: "filiz-teacher", withExtension: "png"),
              let data = try? Data(contentsOf: url), let image = UIImage(data: data) else {
            assertionFailure("Bundled Filiz teacher illustration could not be decoded")
            return UIImage()
        }
        return image
    }()
}
struct Mascot: View {
    var celebrating = false
    var size: CGFloat = 112
    @Environment(\.lessonColor) private var color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    @State private var greeting = false
    var body: some View {
        ZStack {
            Circle().fill(color.opacity(0.08))
            Image(uiImage: TeacherArtwork.image).resizable().scaledToFit()
                .padding(.horizontal, size * 0.045).padding(.top, size * 0.03)
                .clipShape(Circle())
                .scaleEffect(greeting && celebrating ? 1.035 : 1)
        }.frame(width: size, height: size)
            .accessibilityElement(children: .ignore).accessibilityLabel("Filiz, dil öğrenme rehberin")
            .task(id: celebrating) {
                guard celebrating, animations, !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.7).repeatCount(2, autoreverses: true)) { greeting = true }
            }
    }
}
struct CompletionCelebration: View {
    @Environment(\.lessonColor) private var color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    @State private var spread = false
    var body: some View {
        ZStack {
            ForEach(0..<12) { i in
                Image(systemName: i.isMultiple(of: 2) ? "sparkle" : "leaf.fill")
                    .font(.system(size: 14)).foregroundStyle(color.opacity(0.7))
                    .offset(x: cos(Double(i) * .pi / 6) * (spread ? 100 : 42), y: sin(Double(i) * .pi / 6) * (spread ? 70 : 30))
                    .opacity(spread ? 1 : 0).accessibilityHidden(true)
            }
            Mascot(celebrating: true)
        }.frame(maxWidth: .infinity).frame(height: 170)
            .onAppear {
                if !reduceMotion && animations { withAnimation(.spring(duration: 0.8)) { spread = true } }
                FeedbackSound.shared.play(.complete)
            }
    }
}
struct MemoryPicture: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    let phrase: Phrase
    @Environment(\.lessonColor) private var color
    private var illustration: UIImage? {
        guard let name = phrase.visual?.illustration else { return nil }
        return LessonArtwork.images[name]
    }
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 24).fill(color.opacity(0.09))
                if let illustration {
                    Image(uiImage: illustration).resizable().scaledToFit().padding(6)
                } else if let face = phrase.visual?.face {
                    Text(face).font(.system(size: 48, weight: .semibold, design: .rounded))
                        .minimumScaleFactor(0.4).lineLimit(2).multilineTextAlignment(.center)
                        .foregroundStyle(color).padding(20)
                } else {
                    Image(systemName: phrase.visualSymbol).font(.system(size: 44, weight: .medium)).foregroundStyle(color)
                }
            }.frame(maxWidth: sizeClass == .regular ? 480 : .infinity)
                .frame(height: sizeClass == .regular ? 280 : 170)
                .clipShape(RoundedRectangle(cornerRadius: 24)).accessibilityHidden(true)
            Text(phrase.memoryCue).font(.subheadline).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity).accessibilityElement(children: .combine)
    }
}
private enum LessonArtwork {
    static let images: [String: UIImage] = {
        let names = Set(Curriculum.lessons.flatMap(\.phrases).compactMap { $0.visual?.illustration })
        return Dictionary(uniqueKeysWithValues: names.compactMap { name in
            if let image = UIImage(named: name) { return (name, image) }
            guard let url = Bundle.main.url(forResource: name, withExtension: "png"),
                  let image = UIImage(contentsOfFile: url.path) else { return nil }
            return (name, image)
        })
    }()
}
@MainActor final class FeedbackSound {
    static let shared = FeedbackSound()
    enum Cue { case correct, complete, change }
    private var player: AVAudioPlayer?
    private let audioOwner = UUID()
    func stop() { player?.stop(); AudioSessionControl.deactivate(owner: audioOwner) }
    func play(_ cue: Cue) {
        guard UserDefaults.standard.object(forKey: "soundsEnabled") as? Bool ?? true else { return }
        let notes: [Double] = cue == .complete ? [523.25, 659.25, 783.99, 1046.5] : cue == .correct ? [659.25, 880] : [523.25, 659.25]
        let rate = 22050, count = Int(Double(rate) * 0.12)
        var samples = Data()
        for frequency in notes {
            for i in 0..<count {
                let t = Double(i) / Double(rate)
                let envelope = sin(.pi * Double(i) / Double(count))
                var sample = Int16(sin(2 * .pi * frequency * t) * envelope * 3800).littleEndian
                withUnsafeBytes(of: &sample) { samples.append(contentsOf: $0) }
            }
        }
        var data = Data("RIFF".utf8)
        func number<T: FixedWidthInteger>(_ value: T) { var value = value.littleEndian; withUnsafeBytes(of: &value) { data.append(contentsOf: $0) } }
        number(UInt32(36 + samples.count)); data.append(Data("WAVEfmt ".utf8)); number(UInt32(16)); number(UInt16(1)); number(UInt16(1)); number(UInt32(rate)); number(UInt32(rate * 2)); number(UInt16(2)); number(UInt16(16)); data.append(Data("data".utf8)); number(UInt32(samples.count)); data.append(samples)
        AudioSessionControl.activate(owner: audioOwner, category: .ambient, options: .mixWithOthers) { [weak self] result in
            guard let self, case .success = result else { return }
            do {
                self.player = try AVAudioPlayer(data: data); self.player?.volume = 0.45; self.player?.play()
            } catch { /* Decorative audio is optional; never interrupt learning. */ }
        }
    }
}

private struct LearningWidth: ViewModifier {
    @Environment(\.horizontalSizeClass) private var sizeClass
    func body(content: Content) -> some View {
        content.frame(maxWidth: sizeClass == .regular ? 960 : 650)
            .frame(maxWidth: .infinity)
    }
}
extension View {
    func learningWidth() -> some View { modifier(LearningWidth()) }
}


struct CharacterAvatar: View {
    let character: StoryCharacter
    var size: CGFloat = 76
    var body: some View {
        Group {
            if character == .filiz { Mascot(size: size) }
            else {
                Image("character-" + character.rawValue).resizable().scaledToFit()
                    .padding(4).frame(width: size, height: size)
                    .background(Palette.green.opacity(0.08), in: Circle()).clipShape(Circle())
            }
        }.accessibilityLabel(character.name)
    }
}
struct StoryCastView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("Filiz ve arkadaşları").font(.largeTitle.bold())
                Text("Filiz’le öğrenirken aynı mahallede küçük hikâyelere katılacağız. Her derste yeni bir kelime, tanıdık bir yüz.").foregroundStyle(Palette.muted)
                ForEach(StoryCharacter.allCases) { character in
                    Card {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                CharacterAvatar(character: character)
                                VStack(alignment: .leading) {
                                    Text(character.name).font(.title2.bold())
                                    Text(character.role).foregroundStyle(Palette.green)
                                }
                            }
                            Text(character.story)
                        }
                    }
                }
                Text("Filiz her zaman öğretmenin. Arkadaşlarımız örneklerde yer alır; yeni bir konuyu öğrenmek için hikâyeyi ezberlemen gerekmez.").font(.footnote).foregroundStyle(Palette.muted)
            }.padding(24).learningWidth()
        }.background(Palette.cream).navigationTitle("Arkadaşlarımız").navigationBarTitleDisplayMode(.inline)
    }
}
struct LessonCastIntro: View {
    let lesson: Lesson
    @State private var showingCast = false
    var body: some View {
        if !StoryCharacter.guests(for: lesson).isEmpty {
            Button { showingCast = true } label: {
                HStack(spacing: 12) {
                    ForEach(StoryCharacter.guests(for: lesson)) { character in
                        CharacterAvatar(character: character, size: 44)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bu derste Filiz’le birlikte").font(.caption).foregroundStyle(Palette.muted)
                        Text(StoryCharacter.guests(for: lesson).map(\.name).joined(separator: ", ")).font(.headline)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                }.padding(12).background(Palette.green.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
            }.buttonStyle(.plain)
            .sheet(isPresented: $showingCast) {
                NavigationStack {
                    StoryCastView().toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Kapat") { showingCast = false } } }
                }
            }
        }
    }
}
