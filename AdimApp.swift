import SwiftUI

@main struct AdimApp: App {
    @StateObject private var store = LearningStore()
    @Environment(\.scenePhase) private var phase
    var body: some Scene {
        WindowGroup { RootView().environmentObject(store).environment(\.lessonColor, store.level.color).tint(store.level.color).preferredColorScheme(.light)
            .task { await StudyReminderSchedule.restore() }
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in store.objectWillChange.send(); store.publishStreak() }
            .onReceive(NotificationCenter.default.publisher(for: .NSSystemTimeZoneDidChange)) { _ in store.objectWillChange.send(); store.publishStreak() }
            .onChange(of: phase) { _, value in if value == .active { store.objectWillChange.send(); store.publishStreak(); Task { await StudyReminderSchedule.restore() } } } }
    }
}
enum Palette {
    static let review = Color(red: 0.39, green: 0.29, blue: 0.61)
    static let green = Color(red: 0.18, green: 0.38, blue: 0.29)
    static let mint = Color(red: 0.88, green: 0.93, blue: 0.83)
    static let cream = Color(red: 0.98, green: 0.97, blue: 0.94)
    static let ink = Color(red: 0.16, green: 0.22, blue: 0.19)
    static let muted = Color(red: 0.39, green: 0.44, blue: 0.40)
    static let completed = Color(red: 0.89, green: 0.95, blue: 0.87)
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
/// Visible secondary actions that retain comfortable touch targets at larger text sizes.
struct SecondaryButton: ButtonStyle {
    var fill: Color? = nil
    var foreground: Color? = nil
    @Environment(\.lessonColor) private var color
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.body.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 44).padding(.horizontal, 14).padding(.vertical, 6)
            .foregroundStyle(enabled ? (foreground ?? color) : Palette.muted)
            .background(configuration.isPressed ? (fill ?? color.opacity(0.12)).opacity(0.8) : (fill ?? Color.white), in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(color.opacity(0.35), lineWidth: 1))
    }
}
struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View { content.padding(20).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 24)) }
}
struct Sprout: View { var body: some View { Mascot() } }
private enum MainTab: Int, CaseIterable, Identifiable {
    case learn, teacher, cards, stories, progress, settings
    var id: Int { rawValue }
    var title: String { ["Öğren", "Öğretmenim", "Kartlar", "Hikâyeler", "Gelişimim", "Ayarlar"][rawValue] }
}
struct RootView: View {
    @EnvironmentObject private var store: LearningStore
    @State private var selectedTab: MainTab = .learn
    @State private var navigationHeight: CGFloat = 70
    @State private var teacherScrollFocus = false
    @Namespace private var navigationSelection
    @Environment(\.lessonColor) private var accent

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
        }.onOpenURL { url in
            if url.scheme == "adim", url.host == "garden" { selectedTab = .progress }
        }.task {
            guard opening else { return }
            if animations && !reduceMotion { try? await Task.sleep(for: .milliseconds(1100)) }
            withAnimation(animations && !reduceMotion ? .easeOut(duration: 0.3) : nil) { opening = false }
        }
    }
    @ViewBuilder private var content: some View {
        if onboarded {
            ZStack(alignment: .bottom) {
                MainPages(selection: selectedTab.rawValue, store: store, navigationHeight: navigationHeight, teacherScrollFocus: $teacherScrollFocus)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                ViewThatFits(in: .horizontal) {
                    navigationButtons
                    ScrollView(.horizontal, showsIndicators: false) { navigationButtons }.fixedSize(horizontal: false, vertical: true)
                }
                .padding(5)
                .modifier(NavigationGlass())
                .padding(.horizontal, 16).padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background {
                    GeometryReader { geometry in
                        Color.clear.preference(key: NavigationHeightKey.self, value: geometry.size.height)
                    }
                }
            }
            .onPreferenceChange(NavigationHeightKey.self) { navigationHeight = $0 }
            .background(Palette.cream)

        } else { WelcomeView { onboarded = true } }
    }
    private var navigationButtons: some View {
        HStack(spacing: 4) {
                    ForEach(MainTab.allCases) { tab in
                        Button {
                            withAnimation(animations && !reduceMotion ? .spring(duration: 0.3, bounce: 0.12) : nil) { selectedTab = tab }
                        } label: {
                            Text(tab.title)
                                .font(.title3.weight(.semibold))
                                .lineLimit(1).fixedSize(horizontal: true, vertical: false)
                                .padding(.horizontal, selectedTab == .teacher && teacherScrollFocus ? 10 : 18)
                                .frame(minHeight: 44)
                                .foregroundStyle(selectedTab == tab ? Palette.green : Color.primary)
                                .background {
                                    if selectedTab == tab {
                                        Capsule().fill(Color.primary.opacity(0.065))
                                            .matchedGeometryEffect(id: "selectedTab", in: navigationSelection)
                                    }
                                }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(tab.title)
                        .accessibilityAddTraits(selectedTab == tab ? [.isSelected] : [])
                    }
                }
    }

}
private struct NavigationHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 70
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}
private struct NavigationGlass: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @ViewBuilder func body(content: Content) -> some View {
        if reduceTransparency {
            content.background(Palette.cream, in: Capsule())
                .overlay(Capsule().stroke(Palette.muted.opacity(0.25), lineWidth: 1))
        } else if #available(iOS 26.0, *) {
            content.glassEffect(.regular.interactive(), in: Capsule())
        } else {
            content.background(.regularMaterial, in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.7), lineWidth: 1))
                .shadow(color: .black.opacity(0.08), radius: 14, y: 5)
        }
    }
}

// Retain each page's navigation and chat state without creating a system tab bar.
private struct MainPages: UIViewControllerRepresentable {
    let selection: Int
    let store: LearningStore
    let navigationHeight: CGFloat
    @Binding var teacherScrollFocus: Bool
    private var pages: [AnyView] {
        // Scroll margins let content pass behind the floating capsule while keeping
        // the last row reachable. The teacher's fixed composer needs its own clearance.
        [AnyView(HomeView().contentMargins(.bottom, navigationHeight, for: .scrollContent)),
         AnyView(TutorView(bottomNavigationClearance: navigationHeight, onScrollFocusChange: { teacherScrollFocus = $0 })),
         AnyView(FlashcardsView().contentMargins(.bottom, navigationHeight, for: .scrollContent)),
         AnyView(StoryLibrary().contentMargins(.bottom, navigationHeight, for: .scrollContent)),
         AnyView(ProgressScreen().contentMargins(.bottom, navigationHeight, for: .scrollContent)),
         AnyView(SettingsView().contentMargins(.bottom, navigationHeight, for: .scrollContent))].map {
            AnyView($0.environmentObject(store).environment(\.lessonColor, store.level.color)
                .tint(store.level.color).preferredColorScheme(.light))
        }
    }
    func makeUIViewController(context: Context) -> MainPagesController {
        let controller = MainPagesController(pages: pages)
        controller.show(selection)
        return controller
    }
    func updateUIViewController(_ controller: MainPagesController, context: Context) {
        for (host, page) in zip(controller.hosts, pages) { host.rootView = page }
        controller.show(selection)
    }
}
private final class MainPagesController: UIViewController {
    let hosts: [UIHostingController<AnyView>]
    private var selected: Int?
    init(pages: [AnyView]) {
        hosts = pages.map { UIHostingController(rootView: $0) }
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    func show(_ index: Int) {
        guard selected != index, hosts.indices.contains(index) else { return }
        loadViewIfNeeded()
        if let selected {
            let previous = hosts[selected]
            previous.willMove(toParent: nil)
            previous.view.removeFromSuperview()
            previous.removeFromParent()
        }
        selected = index
        let next = hosts[index]
        addChild(next)
        next.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(next.view)
        NSLayoutConstraint.activate([
            next.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            next.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            next.view.topAnchor.constraint(equalTo: view.topAnchor),
            next.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        next.didMove(toParent: self)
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
    @State private var pendingAction: PathAction?
    private func continueAfterDismissal() {
        guard let action = pendingAction else { return }
        pendingAction = nil
        switch action {
        case .lesson(let next): selectedLesson = store.sessionLesson(next)
        case .story(let story): nextStory = story
        case .recap(let unit): nextRecap = TopicRecapSession(unit: unit)
        }
    }
    @State private var selectedLesson: Lesson?
    @State private var challengeLesson: Lesson?
    @State private var teacherMode = false
    @State private var aiTeacher = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    @State private var lessonQuery = ""
    @State private var showCompleted = false
    @State private var nextStory: ReadingStory?
    @State private var nextRecap: TopicRecapSession?
    private var visibleLessons: [Lesson] {
        store.lessons.filter { lesson in
            (showCompleted || !store.progress.completed.contains(lesson.id)) &&
            (lessonQuery.isEmpty || (lesson.title + " " + lesson.subtitle).localizedCaseInsensitiveContains(lessonQuery))
        }
    }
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
                    NavigationLink { PracticeMonthView() } label: {
                    HStack(spacing: 12) {
                        OrchidDrawing(phase: store.gardenProgress.phase).frame(width: 40, height: 48)
                        Label("\(store.streak) günlük seri", systemImage: "flame.fill").foregroundStyle(accent)
                        Spacer()
                        Text(store.practicedToday ? "Bugünkü adım tamam ✓" : "Bugünkü hedef: 1 ders").foregroundStyle(Palette.muted)
                    }.font(.subheadline).padding(16).background(accent.opacity(0.13).opacity(0.55), in: RoundedRectangle(cornerRadius: 18))
                    }.buttonStyle(.plain).accessibilityHint("Aylık çalışma takvimini açar")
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
                    }.contentMargins(.bottom, 0, for: .scrollContent)
                    if let next = store.nextLesson {
                        Card {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(store.currentUnit?.title ?? "Sıradaki ders").font(.subheadline).foregroundStyle(Palette.muted)
                                Text(next.title).font(.title2.bold()).foregroundStyle(Palette.ink)
                                Button { selectedLesson = store.sessionLesson(next) } label: {
                                    Label("Devam et", systemImage: "arrow.right")
                                }.buttonStyle(PrimaryButton())
                            }
                        }
                    }
                    if store.nextLesson == nil, let unit = store.currentUnit {
                        if store.needsStory(unit), let story = ReadingStory(unit) {
                            if let preview = story.preview { Text(preview).foregroundStyle(Palette.ink) }
                            Button { nextStory = story } label: {
                                Label("Hikâyeye geç · " + story.title, systemImage: "book.fill")
                            }.buttonStyle(PrimaryButton())
                        } else {
                            Button { nextRecap = TopicRecapSession(unit: unit) } label: { Label("Devam et · Konu tekrarı", systemImage: "checkmark.seal") }.buttonStyle(PrimaryButton())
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
                    ExtraPracticeInvitation()
                    TopicPathView(openLesson: { selectedLesson = store.sessionLesson($0) }, openChallenge: { challengeLesson = $0 })
                    DisclosureGroup("Tüm dersler · ara ve gözden geçir") {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Ders ara…", text: $lessonQuery)
                            .textFieldStyle(.roundedBorder).accessibilityLabel("Ders ara")
                        Toggle("Tamamladığım dersleri de göster", isOn: $showCompleted)
                        Text("\(visibleLessons.count) ders").font(.caption).foregroundStyle(Palette.muted)
                    }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 270), spacing: 16)], spacing: 16) {
                    ForEach(Array(visibleLessons.enumerated()), id: \.element.id) { index, lesson in
                        let completed = store.progress.completed.contains(lesson.id)
                        VStack(alignment: .leading, spacing: 8) {
                        Button { if store.canOpen(lesson) { selectedLesson = store.sessionLesson(lesson) } } label: {
                            HStack(spacing: 16) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 18).fill(completed ? Palette.green : index == 0 ? accent.opacity(0.13) : Palette.cream).frame(width: 58, height: 58)
                                    Image(systemName: completed ? "checkmark" : lesson.icon).font(.title2).foregroundStyle(completed ? .white : accent)
                                }
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(lesson.title).font(.headline).foregroundStyle(Palette.ink)
                                    Text(store.canOpen(lesson) ? lesson.subtitle : "Kilitli · önceki konuyu tekrar et").font(.subheadline).foregroundStyle(Palette.muted)
                                    if completed { Label("Tamamlandı", systemImage: "checkmark.seal.fill").font(.subheadline.bold()).foregroundStyle(Palette.green) }
                                    Text(completed ? "Karışık tekrar · 5–10 dk" : teacherMode ? "Anlatım · cümle kurma · hatırlama" : "\(lesson.practiceSteps.count) küçük adım · 5–10 dk").font(.caption).foregroundStyle(accent)
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "chevron.right").foregroundStyle(accent)
                            }.padding(18).background(completed ? Palette.completed : .white, in: RoundedRectangle(cornerRadius: 24))
                                .overlay(RoundedRectangle(cornerRadius: 24).stroke(completed ? Palette.green.opacity(0.45) : .clear, lineWidth: 1.5))
                        }.buttonStyle(.plain).disabled(!store.canOpen(lesson))
                        if completed {
                            Button { challengeLesson = lesson } label: {
                                Label("Kendini dene", systemImage: "pencil.and.list.clipboard")
                                    .font(.headline).frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(16)
                            }.background(Palette.green.opacity(0.1), in: RoundedRectangle(cornerRadius: 18))
                                .accessibilityLabel("Kendini dene: \(lesson.title)")
                                .accessibilityHint("Bu dersin ifadelerini yardımsız yaz ve dinleyerek yaz.")
                        }
                        }
                    }
                    }
                    if visibleLessons.isEmpty { Text("Bu seçimde ders yok. Aramayı değiştir veya tamamlanan dersleri göster.").foregroundStyle(Palette.muted) }
                    }
                    if store.level == .a1 {
                        NavigationLink { A1ReviewHub().environmentObject(store) } label: {
                            Label("A1 · Mini ve seviye tekrarları", systemImage: "checkmark.seal")
                                .font(.headline).padding(18).frame(maxWidth: .infinity, alignment: .leading)
                                .foregroundStyle(Palette.review)
                                .background(Palette.review.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
                                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Palette.review.opacity(0.3), lineWidth: 1))
                        }
                    }
                    DisclosureGroup("Öğrenme seçenekleri") {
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
                        }.padding(18).foregroundStyle(Palette.review)
                                .background(Palette.review.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
                                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Palette.review.opacity(0.3), lineWidth: 1))
                    }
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
                .fullScreenCover(item: $challengeLesson) { lesson in
                    LessonChallengeView(lesson: lesson).environmentObject(store)
                }
                .fullScreenCover(item: $selectedLesson, onDismiss: continueAfterDismissal) { lesson in
                    if teacherMode { GuidedLessonView(lesson: lesson, proceed: { pendingAction = $0 }).environmentObject(store).contentMargins(.bottom, 0, for: .scrollContent) }
                    else { LessonView(lesson: lesson, teacherMode: false, proceed: { pendingAction = $0 }).environmentObject(store).contentMargins(.bottom, 0, for: .scrollContent) }
                }
                .fullScreenCover(item: $nextStory) { StoryPresentation(story: $0) }
                .sheet(item: $nextRecap) { TopicRecapView(session: $0) }
                .sheet(isPresented: $aiTeacher) { TutorView(startAsTeacher: true, presented: true).environmentObject(store).contentMargins(.bottom, 0, for: .scrollContent) }
        }
    }
}
struct ProgressScreen: View {
    @EnvironmentObject private var store: LearningStore
    private var recommendations: [PracticeRecommendation] {
        store.practiceHistory.recommendations(language: store.language, lessons: Curriculum.lessons, words: PictureWords.all)
    }
    private var strong: [PracticeEvidence] { store.practiceHistory.entries(language: store.language, strength: .strong) }
    private var learningCount: Int { store.practiceHistory.entries(language: store.language, strength: .learning).count }

    private var practiceFeedback: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Filiz’den çalışma önerisi").font(.title2.bold())
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Text(recommendations.isEmpty ? "Küçük adımlarla devam edelim." : "Şu kelime ve ifadeleri birlikte pekiştirelim.").font(.headline)
                    Text(recommendations.isEmpty
                        ? "Tek bir hata seni tanımlamaz. Farklı çalışmalarda tekrar eden zorlanmalar olduğunda burada öneriler göreceksin."
                        : "Bu konularda son beş çalışmanın en az üçünde zorlandın. Aşağıdaki önerilerden biriyle başlayabilirsin.")
                    Text("Öneriler bu cihazdaki yeni çalışmalarına dayanır. Önceki sonuçların değişmez.").font(.footnote).foregroundStyle(Palette.muted)
                }
            }
            if !recommendations.isEmpty {
                Text("Biraz daha çalışalım · \(recommendations.count)").font(.headline)
                ForEach(recommendations) { recommendation in
                    let entry = recommendation.evidence
                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(entry.label).font(.headline)
                            Text(entry.translation).foregroundStyle(Palette.muted)
                            Text(entry.skill?.title ?? "Kelimeyi tanıma").font(.caption).foregroundStyle(Palette.green)
                            Text("Son \(entry.attempts.suffix(5).count) ayrı çalışmanın \(entry.attempts.suffix(5).filter { !$0.correct }.count) tanesinde tekrar denedin.").font(.subheadline)
                            Text(entry.advice)
                            practiceLink(recommendation)
                        }
                    }
                }
            }
            if !strong.isEmpty {
                Text("Güçlenen kelime ve ifadeler · \(strong.count)").font(.headline)
                Text("Son üç ayrı çalışmada ilk denemede doğru yaptın. Kart eşleştirmek kelimeyi tanımayı gösterir; konuşmada kullanmak ayrı bir beceridir.").font(.subheadline).foregroundStyle(Palette.muted)
                ForEach(strong) { entry in
                    Card { VStack(alignment: .leading, spacing: 6) {
                        Text(entry.label).font(.headline)
                        Text(entry.translation).foregroundStyle(Palette.muted)
                        Text(entry.skill?.title ?? "Kelimeyi tanıma").font(.caption)
                    } }
                }
            }
            if learningCount > 0 {
                Text("\(learningCount) kelime veya beceri için çalışmaların birikiyor. Acelemiz yok.").font(.footnote).foregroundStyle(Palette.muted)
            }
        }
    }
    @ViewBuilder private func practiceLink(_ recommendation: PracticeRecommendation) -> some View {
        if let lesson = recommendation.lesson {
            NavigationLink {
                LessonView(lesson: lesson, teacherMode: false)
            } label: {
                Label("\(lesson.title) · tekrar çalış", systemImage: "book").padding(.vertical, 10)
            }
        } else if let word = recommendation.word {
            let ids = [word.id] + PictureWords.deck(word.level).filter { $0.id != word.id }.prefix(2).map(\.id)
            NavigationLink {
                FlashcardsView(lessonLevel: word.level, lessonLanguage: recommendation.evidence.language, presented: true, lessonTopic: "all", lessonCardIDs: ids)
            } label: {
                Label("\(word.turkish) · kartlarla çalış", systemImage: "rectangle.on.rectangle").padding(.vertical, 10)
            }
        }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Her adımın değerli.").font(.system(.largeTitle, design: .rounded, weight: .bold))
                    Text("\(store.language.flag) \(store.language.title)").font(.headline).foregroundStyle(Palette.green)
                    Card {
                        HStack { Sprout(); Spacer(); VStack(alignment: .leading, spacing: 8) { Text("\(store.languageCompleted) ders").font(.title.bold()); Text("tamamladın").foregroundStyle(Palette.muted) }; Spacer() }
                    }
                    MotivationView()
                    practiceFeedback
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

private struct ExtraPracticeInvitation: View {
    @EnvironmentObject private var store: LearningStore
    @State private var selection: Selection?
    private struct Selection: Identifiable {
        let id = UUID()
        let plan: ExtraPractice
        let activity: ExtraActivity
    }

    var body: some View {
        TimelineView(.everyMinute) { context in
            if let plan = store.extras(on: context.date) {
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("İstersen biraz daha çalış", systemImage: "leaf").font(.headline)
                        Text("Bugünkü hedefin tamam. İstersen “\(plan.lesson.title)” dersini pekiştirebilirsin.")
                            .foregroundStyle(Palette.muted)
                        ForEach(plan.remaining) { activity in
                            Button {
                                selection = Selection(plan: plan, activity: activity)
                            } label: {
                                if activity == .cards {
                                    Label("\(plan.words.count) kelimeyi eşleştir", systemImage: "rectangle.on.rectangle")
                                } else {
                                    Label("Bir cümle kur", systemImage: "text.word.spacing")
                                }
                            }.buttonStyle(SecondaryButton())
                        }
                        Button("Bugünlük bu kadar") {
                            store.endExtra(plan, activity: nil)
                        }.frame(minHeight: 44)
                    }
                }
            }
        }
        .sheet(item: $selection) { item in
            ExtraPracticeSheet(plan: item.plan, activity: item.activity)
        }
    }
}

private struct ExtraPracticeSheet: View {
    let plan: ExtraPractice
    let activity: ExtraActivity
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    @State private var round: SentenceAssembly?

    init(plan: ExtraPractice, activity: ExtraActivity) {
        self.plan = plan
        self.activity = activity
        _round = State(initialValue: plan.phrase.map { SentenceAssembly(phrase: $0) })
    }

    private func finish() {
        store.endExtra(plan, activity: activity)
        dismiss()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if activity == .cards {
                        LessonMatchingStep(words: plan.words, language: plan.lesson.language,
                                           finishTitle: "Bitir", onContinue: finish)
                    } else if let binding = Binding($round) {
                        SentenceAssemblyExercise(round: binding, language: plan.lesson.language, onResult: { result in
                            if result.firstAttempt {
                                store.recordReconstruction(lesson: plan.lesson, phrase: binding.wrappedValue.phrase,
                                                           result: result, session: binding.wrappedValue.session)
                            }
                        }, onContinue: finish)
                    }
                }.padding(20).learningWidth()
            }
            .background(Palette.cream)
            .navigationTitle(plan.lesson.title).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Kapat") { dismiss() } } }
        }
    }
}
