import SwiftUI

@main struct AdimApp: App {
    @StateObject private var store = LearningStore()
    var body: some Scene {
        WindowGroup { RootView().environmentObject(store).environment(\.lessonColor, store.level.color).tint(store.level.color).preferredColorScheme(.light) }
    }
}
enum Palette {
    static let green = Color(red: 0.18, green: 0.38, blue: 0.29)
    static let mint = Color(red: 0.88, green: 0.93, blue: 0.83)
    static let cream = Color(red: 0.98, green: 0.97, blue: 0.94)
    static let ink = Color(red: 0.16, green: 0.22, blue: 0.19)
    static let muted = Color(red: 0.39, green: 0.44, blue: 0.40)
    static let peach = Color(red: 0.98, green: 0.88, blue: 0.78)
}
struct PrimaryButton: ButtonStyle {
    @Environment(\.lessonColor) private var color
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline).frame(maxWidth: .infinity).padding(18)
            .foregroundStyle(.white).background(color.opacity(!enabled ? 0.4 : configuration.isPressed ? 0.75 : 1), in: RoundedRectangle(cornerRadius: 20))
    }
}
struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View { content.padding(20).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 24)) }
}
struct Sprout: View { var body: some View { Mascot() } }
struct RootView: View {
    @AppStorage("onboarded") private var onboarded = false
    @State private var opening = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    var body: some View {
        ZStack {
            content
            if opening {
                VStack(spacing: 24) {
                    Mascot(celebrating: true, size: 190)
                    Text("adım").font(.system(size: 42, weight: .bold, design: .rounded)).foregroundStyle(Palette.green)
                    Text("Ben Filiz. Birlikte öğrenelim.").font(.title3)
                }.frame(maxWidth: .infinity, maxHeight: .infinity).background(Palette.cream).transition(.opacity)
            }
        }.task {
            guard opening else { return }
            if animations && !reduceMotion { try? await Task.sleep(for: .milliseconds(1100)) }
            withAnimation(animations && !reduceMotion ? .easeOut(duration: 0.3) : nil) { opening = false }
        }
    }
    @ViewBuilder private var content: some View {
        if onboarded {
            TabView {
                HomeView().tabItem { Label("Öğren", systemImage: "house.fill") }
                TutorView().tabItem { Label("Öğretmenim", systemImage: "bubble.left.and.bubble.right.fill") }
                FlashcardsView().tabItem { Label("Kartlar", systemImage: "rectangle.on.rectangle") }
                ProgressScreen().tabItem { Label("Gelişimim", systemImage: "chart.bar.fill") }
                SettingsView().tabItem { Label("Ayarlar", systemImage: "gearshape.fill") }
            }
        } else { WelcomeView { onboarded = true } }
    }
}
struct WelcomeView: View {
    @EnvironmentObject private var store: LearningStore
    let start: () -> Void
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text("adım").font(.system(size: 34, weight: .bold, design: .rounded)).foregroundStyle(Palette.green)
                Sprout().padding(.top, 24)
                Text("Yeni bir dil,\nküçük bir adım.").font(.system(.largeTitle, design: .rounded, weight: .bold)).foregroundStyle(Palette.ink)
                Text("Her şey Türkçe anlatılır. Kendi hızında dinle, yaz ve konuş. Hata yapmak öğrenmenin bir parçası.").font(.title3).foregroundStyle(Palette.muted)
                Text("Hangi dille başlayalım?").font(.headline)
                ForEach(LearningLanguage.allCases) { language in
                    Button { store.language = language } label: {
                        HStack { Text(language.flag).font(.largeTitle); Text(language.title).font(.headline); Spacer(); Image(systemName: store.language == language ? "checkmark.circle.fill" : "circle") }
                            .padding(20).background(store.language == language ? Palette.mint : .white, in: RoundedRectangle(cornerRadius: 20))
                    }.accessibilityAddTraits(store.language == language ? [.isSelected] : [])
                }
                Button("Birlikte başlayalım", action: start).buttonStyle(PrimaryButton())
                Text("Günde birkaç dakika yeter. Acelemiz yok.").font(.subheadline).foregroundStyle(Palette.muted).frame(maxWidth: .infinity)
            }.padding(28).learningWidth()
        }.frame(maxWidth: .infinity).background(Palette.cream)
    }
}
struct HomeView: View {
    @EnvironmentObject private var store: LearningStore
    @State private var selectedLesson: Lesson?
    @State private var teacherMode = false
    @State private var aiTeacher = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    private var accent: Color { store.level.color }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HStack {
                        Text("adım").font(.system(size: 32, weight: .bold, design: .rounded)).foregroundStyle(accent)
                        Spacer()
                        Menu {
                            ForEach(LearningLanguage.allCases) { language in Button("\(language.flag) \(language.title)") { store.language = language } }
                        } label: { HStack { Text(store.language.flag); Text(store.language.title); Image(systemName: "chevron.down").font(.caption) }.font(.subheadline.bold()).padding(12).background(.white, in: Capsule()) }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Bugün kendin için\nbir adım at.").font(.system(.largeTitle, design: .rounded, weight: .bold)).foregroundStyle(Palette.ink)
                        Text("Az az, her gün. Senin hızında.").foregroundStyle(Palette.muted)
                    }
                    HStack(spacing: 12) {
                        Label("\(store.streak) gün", systemImage: "sun.max.fill").foregroundStyle(accent)
                        Spacer()
                        Text(store.practicedToday ? "Bugünkü adım tamam ✓" : "Bugünkü hedef: 1 ders").foregroundStyle(Palette.muted)
                    }.font(.subheadline).padding(16).background(accent.opacity(0.13).opacity(0.55), in: RoundedRectangle(cornerRadius: 18))
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Nasıl öğrenmek istersin?").font(.headline)
                        Picker("Öğrenme biçimi", selection: $teacherMode) { Text("Alıştırma").tag(false); Text("Filiz’le ders").tag(true) }.pickerStyle(.segmented)
                        Text(teacherMode ? "Filiz önce anlatır. Birlikte kelimelerden cümle kurar, sonra hafızandan yazarsın." : "Küçük sorularla oku, dinle, yaz ve konuş. Yanlış cevapta can kaybetmezsin.").font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    Button { aiTeacher = true } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "sparkles").font(.title2)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Kişisel öğretmenle çalış").font(.headline)
                                Text("Sana soru soran, yanıtına göre ilerleyen ders").font(.subheadline)
                            }
                            Spacer(); Image(systemName: "chevron.right")
                        }.padding(18).background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 20))
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(CEFR.allCases) { level in
                                Button { store.level = level; FeedbackSound.shared.play(.change) } label: {
                                    Text(level.rawValue).font(.headline).padding(.horizontal, 20).padding(.vertical, 13)
                                        .foregroundStyle(store.level == level ? .white : level.color)
                                        .background(store.level == level ? level.color : .white, in: Capsule())
                                }.accessibilityLabel("\(level.rawValue), \(level.title)").accessibilityAddTraits(store.level == level ? [.isSelected] : [])
                            }
                        }
                    }
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("\(store.level.rawValue) · \(store.level.title)").font(.title2.bold())
                            Text(store.level == .a1 ? "Temelden başlayalım" : "Bu seviyeden bir örnek").font(.subheadline).foregroundStyle(Palette.muted)
                        }
                        Spacer()
                        Image(systemName: "leaf").font(.title).foregroundStyle(accent)
                    }
                    ForEach(Array(store.lessons.enumerated()), id: \.element.id) { index, lesson in
                        Button { selectedLesson = store.sessionLesson(lesson) } label: {
                            HStack(spacing: 16) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 18).fill(index == 0 ? accent.opacity(0.13) : Palette.cream).frame(width: 58, height: 58)
                                    Image(systemName: store.progress.completed.contains(lesson.id) ? "checkmark" : lesson.icon).font(.title2).foregroundStyle(accent)
                                }
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(lesson.title).font(.headline).foregroundStyle(Palette.ink)
                                    Text(lesson.subtitle).font(.subheadline).foregroundStyle(Palette.muted)
                                    Text(store.progress.completed.contains(lesson.id) ? "Karışık tekrar · 5–10 dk" : teacherMode ? "Anlatım · cümle kurma · hatırlama" : "12 küçük adım · 5–10 dk").font(.caption).foregroundStyle(accent)
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "chevron.right").foregroundStyle(accent)
                            }.padding(18).background(.white, in: RoundedRectangle(cornerRadius: 24))
                        }.buttonStyle(.plain)
                    }
                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: "heart.fill").foregroundStyle(accent)
                        Text("Dün çalışmadıysan sorun değil. Bugün kaldığın yerden devam edebilirsin.").font(.subheadline).foregroundStyle(Palette.muted)
                    }.padding(4)
                }.padding(24).learningWidth()
                    .id(store.language)
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            }.frame(maxWidth: .infinity).background(Palette.cream).toolbar(.hidden, for: .navigationBar)
                .animation(animations && !reduceMotion ? .easeInOut(duration: 0.3) : nil, value: store.language)
                .animation(animations && !reduceMotion ? .easeInOut(duration: 0.25) : nil, value: store.level)
                .onChange(of: store.language) { _, _ in FeedbackSound.shared.play(.change) }
                .fullScreenCover(item: $selectedLesson) { lesson in
                    if teacherMode { GuidedLessonView(lesson: lesson).environmentObject(store) }
                    else { LessonView(lesson: lesson, teacherMode: false).environmentObject(store) }
                }
                .sheet(isPresented: $aiTeacher) { TutorView(startAsTeacher: true, presented: true).environmentObject(store) }
        }
    }
}
struct ProgressScreen: View {
    @EnvironmentObject private var store: LearningStore
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Her adımın değerli.").font(.system(.largeTitle, design: .rounded, weight: .bold))
                    Text("\(store.language.flag) \(store.language.title)").font(.headline).foregroundStyle(Palette.green)
                    Card {
                        HStack { Sprout(); Spacer(); VStack(alignment: .leading, spacing: 8) { Text("\(store.languageCompleted) ders").font(.title.bold()); Text("tamamladın").foregroundStyle(Palette.muted) }; Spacer() }
                    }
                    Text("Çalıştığın beceriler").font(.title2.bold())
                    ForEach(ExerciseKind.allCases, id: \.self) { kind in
                        Card { HStack { Label(kind.title, systemImage: kind.icon).font(.headline); Spacer(); Text("\(store.skillCount(kind)) ifade").foregroundStyle(Palette.muted) } }
                    }
                    Text("Seviye yolculuğun").font(.title2.bold())
                    ForEach(CEFR.allCases) { level in
                        Card { VStack(alignment: .leading, spacing: 10) {
                            Text("\(level.rawValue) · \(level.title)").font(.headline).foregroundStyle(level.color)
                            Text(level.goal).foregroundStyle(Palette.muted)
                        } }
                    }
                    Text("Bu sürümde seviyelere göre örnek alıştırmalar bulunur. Ders sayısı ve çalışılan ifadeler, CEFR yeterlilik ölçümü veya sertifika değildir. Tam bir seviye değerlendirmesi daha geniş okuma, dinleme, yazma ve karşılıklı konuşma görevleri gerektirir.").font(.footnote).foregroundStyle(Palette.muted)
                }.padding(24).learningWidth()
            }.frame(maxWidth: .infinity).background(Palette.cream).navigationTitle("Gelişimim").navigationBarTitleDisplayMode(.inline)
        }
    }
}
