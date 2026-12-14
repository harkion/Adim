import AVFoundation
import SwiftUI

struct TopicPathView: View {
    @EnvironmentObject private var store: LearningStore
    let openLesson: (Lesson) -> Void
    let openChallenge: (Lesson) -> Void
    @State private var constructionSession: ListeningConstructionSession?
    @State private var recapSession: TopicRecapSession?
    @State private var expanded: Set<String> = []
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(store.currentUnits) { unit in
                let open = store.isOpen(unit)
                let passed = store.topicProgress.passed[unit.id] != nil
                let completed = unit.lessons.filter { store.progress.completed.contains($0.id) }.count
                DisclosureGroup(isExpanded: Binding(get: { expanded.contains(unit.id) }, set: { if $0 { expanded.insert(unit.id) } else { expanded.remove(unit.id) } })) {
                    VStack(spacing: 12) {
                        ForEach(unit.lessons) { lesson in
                            let done = store.progress.completed.contains(lesson.id)
                            Button { openLesson(lesson) } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: done ? "checkmark.circle.fill" : open ? "circle" : "lock.fill")
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(lesson.title).font(.headline)
                                        Text(done ? "Tamamlandı · tekrar çalış" : lesson.id == store.nextLesson?.id ? "Sıradaki ders" : open ? "Çalışmaya hazır" : "Önceki konuyu tekrar et").font(.subheadline)
                                    }
                                    Spacer(); Image(systemName: "chevron.right")
                                }.frame(minHeight: 44)
                            }.buttonStyle(SecondaryButton(fill: done ? Palette.green : nil, foreground: done ? .white : nil)).disabled(!open && !done)
                            if done {
                                Button { openChallenge(lesson) } label: {
                                    Label("Kendini dene · \(lesson.title)", systemImage: "sparkles")
                                }.buttonStyle(SecondaryButton(fill: Color(red: 228.0 / 255, green: 235.0 / 255, blue: 221.0 / 255), foreground: Palette.green))
                                    .environment(\.lessonColor, Palette.green)
                                Button("Dinle ve cümleyi kur") { constructionSession = ListeningConstructionSession(lesson: lesson) }.buttonStyle(SecondaryButton())
                            }
                        }
                        if open, store.readyForStory(unit), let story = ReadingStory(unit) {
                            StoryLink(story: story)
                        }
                        Button { recapSession = TopicRecapSession(unit: unit) } label: {
                            Label("Konu tekrarı", systemImage: "checkmark.seal")
                        }.buttonStyle(PrimaryButton()).disabled(!open || !store.readyForStory(unit) || store.needsStory(unit))
                        Text(store.topicProgress.passed[unit.id] != nil ? "Konu tekrarı geçildi." : store.readyForStory(unit) ? (store.needsStory(unit) ? "Konu tekrarından önce hikâyeyi tamamla." : "Dersler tamam. Konu tekrarına hazırsın.") : "Konu tekrarı için bu konunun derslerini tamamla.")
                            .font(.footnote).foregroundStyle(Palette.muted)
                    }.padding(.top, 16)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: passed ? "checkmark.seal.fill" : open ? "leaf" : "lock.fill")
                            .font(passed ? .title : .body).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(unit.title).font(.headline)
                            Text("\(completed)/\(unit.lessons.count) ders · \(passed ? (completed == unit.lessons.count ? "Tamamlandı" : "Konu geçildi · Yeni dersler var") : open ? "Açık" : "Kilitli")")
                                .font(.subheadline.weight(passed ? .semibold : .regular))
                                .foregroundStyle(passed ? Palette.green : Palette.muted)
                        }
                    }.frame(minHeight: 44)
                    .foregroundStyle(passed ? Palette.green : Palette.ink)
                }.padding(18)
                    .background(passed ? Palette.mint : Color.white, in: RoundedRectangle(cornerRadius: 22))
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(Palette.green.opacity(passed ? 0.35 : 0)).allowsHitTesting(false))
            }
        }.onAppear { if let current = store.currentUnit { expanded.insert(current.id) } }
        .onChange(of: store.level) { _, _ in expanded = Set(store.currentUnit.map { [$0.id] } ?? []) }
        .onChange(of: store.currentUnit?.id) { _, id in expanded = Set(id.map { [$0] } ?? []) }
        .sheet(item: $recapSession) { TopicRecapView(session: $0) }
        .fullScreenCover(item: $constructionSession) { ListeningConstructionPractice(session: $0) }
    }
}

struct TopicRecapView: View {
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject var session: TopicRecapSession
    private var unit: TopicUnit { session.unit }
    @StateObject private var speech = SpeechService()
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(unit.title).font(.title2.bold())
                    if session.round.finished {
                        Label(session.round.passed ? "Konu tekrarı tamam!" : "Biraz daha pekiştirelim.", systemImage: session.round.passed ? "checkmark.seal.fill" : "heart")
                            .font(.title2.bold())
                        Text("6 sorudan \(session.round.independentCount) tanesini ilk denemede yardımsız yanıtladın.")
                        Text(session.round.passed ? (store.currentUnit == nil ? "Bu seviyedeki tüm konuları tamamladın." : "Sıradaki konuya geçebilirsin.") : "Geçmek için 5 yardımsız ilk yanıt gerekiyor. Konunun derslerini yeniden çalışabilir veya tekrar deneyebilirsin.")
                        if session.round.passed, let next = store.currentUnit {
                            Text(next.title).font(.headline)
                            if store.needsStory(next), let preview = ReadingStory(next)?.preview {
                                Text(preview).foregroundStyle(Palette.muted)
                            }
                        }
                        if !session.round.passed {
                            ForEach(unit.lessons.filter { lesson in session.round.questions.enumerated().contains { index, q in q.lesson.id == lesson.id && session.round.scores.indices.contains(index) && !session.round.scores[index] } }) { lesson in
                                NavigationLink { LessonView(lesson: lesson, teacherMode: false) } label: {
                                    Label("Pekiştir: \(lesson.title)", systemImage: "book")
                                }.buttonStyle(SecondaryButton())
                            }
                        }
                        Button("Derslere dön") { dismiss() }.buttonStyle(PrimaryButton())
                        Button("Yeniden dene") { session.round = TopicRecap(unit: unit, session: session.round.session); reset() }.buttonStyle(SecondaryButton())
                    } else if let q = session.round.question {
                        ProgressView(value: Double(session.round.index), total: 6)
                        Text("\(session.round.index + 1) / 6 · Konu tekrarı").font(.subheadline).foregroundStyle(Palette.muted)
                        Text(q.skill == .writing || session.round.substituted ? "Türkçe ifadeyi öğrendiğin dilde yaz." : q.skill == .listening ? "Dinle, anlamını seç." : "İfadenin anlamını seç.").font(.title3.bold())
                        if q.skill == .listening && !session.round.substituted {
                            HStack {
                                Button { speech.speak(q.phrase.target, language: unit.language); session.heard = true } label: { Label("Dinle", systemImage: "speaker.wave.2") }.buttonStyle(SecondaryButton())
                                Button { speech.speak(q.phrase.target, language: unit.language, slower: true); session.heard = true } label: { Label("Yavaş", systemImage: "tortoise") }.buttonStyle(SecondaryButton())
                            }
                            if !session.round.submitted {
                                Button("Şu an dinleyemiyorum · yazarak dene") { speech.stop(); session.round.substituted = true; session.answer = "" }.buttonStyle(SecondaryButton())
                            }
                        } else { Text(q.skill == .writing || session.round.substituted ? q.phrase.turkish : q.phrase.target).font(.title2.bold()) }
                        if q.skill == .writing || session.round.substituted {
                            TextField("Yanıtını yaz…", text: $session.answer).textFieldStyle(.roundedBorder).autocorrectionDisabled().submitLabel(.done).onSubmit(submit)
                                .disabled(session.round.submitted)
                        } else {
                            ForEach(choices(q), id: \.self) { choice in
                                Button { if !session.round.submitted { session.answer = choice } } label: {
                                    HStack { Text(choice); Spacer(); Image(systemName: session.answer == choice ? "checkmark.circle.fill" : "circle") }
                                }.buttonStyle(SecondaryButton()).accessibilityAddTraits(session.answer == choice ? [.isSelected] : [])
                            }
                        }
                        if session.round.assisted { Text("Örnek: \(q.phrase.target) — \(q.phrase.turkish)").padding().background(Palette.peach, in: RoundedRectangle(cornerRadius: 16)) }
                        if let message = speech.message { Text(message).foregroundStyle(Palette.muted) }
                        if session.round.submitted {
                            Text(session.correct ? "Doğru. \(session.round.assisted ? "Yardımla tamamladın." : "")" : "Birlikte bakalım: \(q.phrase.target) — \(q.phrase.turkish)").font(.headline)
                            Button("Devam et") {
                                session.round.advance(); reset()
                                if session.round.finished { store.finishRecap(session.round, unit: unit) }
                            }.buttonStyle(PrimaryButton())
                        } else {
                            Button("Kontrol et", action: submit).buttonStyle(PrimaryButton()).disabled(!canSubmit)
                            Button("Yanıtı göster · yardım") { session.round.assisted = true }.buttonStyle(SecondaryButton())
                            Text("Yardımla verilen yanıt geçme puanına eklenmez. Süre sınırı yok.").font(.footnote).foregroundStyle(Palette.muted)
                        }
                    }
                }.padding(24).learningWidth()
            }.background(Palette.cream).navigationTitle("Konu tekrarı").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Kapat") { dismiss() } } }
                .onDisappear { speech.stop() }
                .onChange(of: scenePhase) { _, phase in if phase != .active { speech.stop() } }
        }
    }
    private var canSubmit: Bool {
        !session.round.submitted && !session.answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        (session.round.question?.skill != .listening || session.round.substituted || (session.heard && speech.playbackCompleted && speech.message == nil))
    }
    private func choices(_ q: TopicRecap.Question) -> [String] {
        let others = unit.lessons.flatMap(\.phrases).map(\.turkish).filter { $0 != q.phrase.turkish }
        return Array(Set([q.phrase.turkish] + Array(others.prefix(3)))).sorted()
    }
    private func submit() {
        guard canSubmit, let result = store.submitRecap(&session.round, answer: session.answer) else { return }
        session.correct = result
        speech.stop()
    }
    private func reset() { session.answer = ""; session.correct = false; session.heard = false; speech.stop() }
}

/// Compatibility wrapper for existing completion transitions.
struct OrchidView: View {
    let stage: Int
    var body: some View { OrchidDrawing(phase: GardenPhase(rawValue: min(6, max(1, stage + 1))) ?? .sprout) }
}

struct CompletionGrowthView: View {
    let previousStage: Int
    let stage: Int
    let newAwards: Int
    @State private var growth: CGFloat = 0.15
    @EnvironmentObject private var store: LearningStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    init(previousStage: Int, stage: Int, newAwards: Int) {
        self.previousStage = previousStage; self.stage = stage; self.newAwards = newAwards
    }
    var body: some View {
        HStack(spacing: 16) {
            OrchidDrawing(phase: store.gardenProgress.phase, growth: growth, previousPhase: GardenPhase(rawValue: previousStage + 1)).frame(width: 90, height: 108)
            VStack(alignment: .leading, spacing: 6) {
                Text("Bugün de çiçeğine emek verdin.").font(.headline)
                Text(store.gardenProgress.phase.title).foregroundStyle(Palette.muted)
                if store.gardenProgress.cycleDay == 30 { Text("Orkiden bahçene katıldı.").font(.subheadline) }
                if newAwards > 0 { Text("\(newAwards) yeni başarı · Gelişimim’de görebilirsin.").font(.subheadline) }
            }
        }.task {
            if animations && !reduceMotion && stage != previousStage {
                withAnimation(.easeInOut(duration: 0.8)) { growth = 1 }
            } else { growth = 1 }
        }
    }
}

struct MotivationView: View {
    @EnvironmentObject private var store: LearningStore
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    OrchidDrawing(phase: store.gardenProgress.phase).frame(height: 210)
                    Text(store.gardenProgress.phase.title).font(.title2.bold())
                    NavigationLink { PracticeMonthView() } label: { Label("\(store.progress.practiceDays.count) çalışma günü · \(store.streak) günlük seri", systemImage: "calendar").frame(minHeight: 44) }
                    Text("Orkiden İngilizce ve Hollandaca çalışmalarınla birlikte büyür. Ara verdiğinde büyümesi kaybolmaz.").font(.subheadline).foregroundStyle(Palette.muted)
                    Text("\(store.gardenProgress.plantNumber). orkide · sıradaki aşama: toplam \(store.gardenProgress.nextMilestone) çalışma günü.").font(.subheadline)
                }
            }
            GardenCollectionView()
            let week = PracticeWeek(containing: Date(), days: store.progress.practiceDays)
            NavigationLink {
                PracticeMonthView()
            } label: {
                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Bu hafta").font(.headline)
                            Spacer()
                            Label("Ayı gör", systemImage: "calendar").font(.subheadline)
                        }
                        LazyVGrid(columns: weekColumns, spacing: 6) {
                            ForEach(week.dates, id: \.self) { date in
                                PracticeDayMark(date: date, active: week.studied.contains(date), weekly: true)
                            }
                        }
                        HStack {
                            WeekOrchid(week: week)
                            Text("Haftanın orkidesi · \(week.studied.count)/7 gün")
                        }
                        Text("Dolu orkideler çalıştığın günleri gösterir.").font(.footnote)
                    }
                }
            }.buttonStyle(.plain).foregroundStyle(Palette.green)
            AchievementList()
        }
    }
}

struct AchievementMedal: View {
    let badge: Achievement
    let size: CGFloat
    var body: some View {
        let violet = ["stories", "speech", "levels", "orchids", "night"].contains(badge.artKey)
        let tone = violet ? Color(red: 0.39, green: 0.29, blue: 0.61) : Palette.green
        ZStack {
            Circle().fill(tone.opacity(0.10))
            Circle().strokeBorder(tone, lineWidth: 1.5)
            if badge.family == .hours {
                Image(systemName: badge.target == 1 ? "sun.max.fill" : "moon.stars.fill")
                    .font(.system(size: size * 0.19)).foregroundStyle(tone)
                    .offset(x: size * (badge.target == 1 ? 0.32 : -0.32), y: -size * 0.31)
            }
            Image("badge-" + badge.artKey).resizable().scaledToFit()
                .frame(width: size * 0.91, height: size * 0.91).offset(y: -size * 0.045)
            if size >= 72 {
                Text(badge.ribbon).font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white).padding(.horizontal, 10).frame(minWidth: 38, minHeight: 25)
                    .background(tone, in: Capsule()).overlay(Capsule().stroke(.white, lineWidth: 2))
                    .offset(y: size * 0.49)
            }
        }.frame(width: size, height: size).padding(.bottom, size >= 72 ? 12 : 0)
            .accessibilityHidden(true)
    }
}

struct AchievementList: View {
    @Environment(\.dynamicTypeSize) private var textSize
    @EnvironmentObject private var store: LearningStore
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Başarılarım").font(.title2.bold())
            Text(store.language.title).font(.headline)
            ForEach(Achievement.Family.allCases.filter { !$0.shared }, id: \.self) { family in
                group(family)
            }
            Text("İki dil birlikte").font(.headline)
            Text("Aynı gün içinde tamamladığın dersler, ders tekrarları ve hikâyeler bir gün sayılır.").font(.subheadline)
            ForEach(Achievement.Family.allCases.filter { $0.shared }, id: \.self) { family in
                group(family)
            }
        }
    }
    private func group(_ family: Achievement.Family) -> some View {
        let badges = Achievement.catalogue.filter { $0.family == family && ($0.language == nil || $0.language == store.language) }
        let earned = badges.filter { store.motivation.awards[$0.id] != nil }.count
        return Card {
            DisclosureGroup {
                if family == .levels {
                    Text("Geçtiğin konu tekrarlarını gösterir. Dil yeterlilik belgesi değildir.").font(.subheadline)
                }
                if family == .speech {
                    Text("Bu özellik açıldıktan sonra kabul edilen sesli yanıtlar sayılır. Yazılı yanıtlar sayılmaz.").font(.subheadline)
                }
                if family == .cards {
                    Text("Doğru ya da yanlış, eşleştirmeyi denediğin her farklı kart bir kez sayılır.").font(.subheadline)
                }
                if family == .recaps {
                    Text("6 sorudan en az 5’ini ilk denemede yardımsız doğru yanıtla.").font(.subheadline)
                }
                if family == .streak {
                    Text("En uzun serin sayılır. Ara verdiğinde kazandığın rozetler sende kalır.").font(.subheadline)
                }
                ForEach(badges) { badge in
                    Divider()
                    row(badge)
                }
            } label: {
                HStack(spacing: 14) {
                    if let first = badges.first {
                        AchievementMedal(badge: first, size: 44)
                    }
                    VStack(alignment: .leading, spacing: 5) {
                        Text(family.rawValue).font(.headline)
                        Text("\(earned) / \(badges.count) rozet").font(.subheadline)
                    }
                }.frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
        }
    }
    private func row(_ badge: Achievement) -> some View {
        let award = store.motivation.awards[badge.id]
        let count = store.achievementCounts[badge.id] ?? 0
        let layout = textSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading)) : AnyLayout(HStackLayout(spacing: 16))
        return layout {
            AchievementMedal(badge: badge, size: 86)
                .saturation(award == nil && count == 0 ? 0.25 : 1)
            VStack(alignment: .leading, spacing: 5) {
                Label(badge.title, systemImage: award != nil ? "seal.fill" : count > 0 ? "leaf" : "lock.circle").font(.headline)
                Text(badge.criteria).font(.subheadline)
                if badge.family == .levels {
                    let total = store.topicUnits.filter { $0.language == store.language && $0.level == badge.level }.count
                    Text("\(count) / \(total) konu tekrarı geçildi")
                }
                if let award {
                    if let date = award.date {
                        Text("Kazanıldı · " + date.formatted(.dateTime.day().month(.abbreviated).year().locale(Locale(identifier: "tr_TR"))))
                    } else { Text("Kazanıldı · önceki çalışmalarından") }
                } else if badge.family != .levels {
                    Text("\(count) / \(badge.goal) · " + (count > 0 ? "Devam ediyor" : "Henüz kazanılmadı"))
                }
            }.font(.subheadline).frame(maxWidth: .infinity, alignment: .leading)
        }
            .padding(.vertical, 8).accessibilityElement(children: .combine)
    }
}

struct GardenCollectionView: View {
    @EnvironmentObject private var store: LearningStore
    private var awards: [GardenAward] { store.garden.collection.values.sorted { $0.id.localizedStandardCompare($1.id) == .orderedAscending } }
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Çiçek bahçen").font(.title2.bold())
            if awards.isEmpty { Text("İlk orkiden 30 çalışma gününde bahçene katılacak. Kazandığın çiçekler hep seninle kalır.").foregroundStyle(Palette.muted) }
            else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 16) {
                    ForEach(awards) { award in
                        Card {
                            VStack(spacing: 8) {
                                if let flower = award.flower { SpecialFlowerDrawing(flower: flower).frame(height: 130) }
                                else { OrchidDrawing(phase: .full).frame(height: 130) }
                                Text(award.flower?.title ?? "Orkide").font(.headline)
                                if let date = award.date { Text(date, format: .dateTime.day().month(.abbreviated).year().locale(Locale(identifier: "tr_TR"))).font(.caption) }
                                else { Text("Önceki çalışmalarından").font(.caption) }
                            }.frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            Text("İstersen küçük bir hedef seç").font(.headline)
            if store.garden.challengesEnabledAt == nil {
                Text("Haftada 3, ayda 12 farklı gün çalışarak özel çiçekler kazanabilirsin. Katıldıktan sonraki tamamlanan dersler sayılır. Kaçırdığın çiçekler ileride yeniden gelir.").font(.subheadline)
                Button("Çiçek hedeflerine katıl") { store.enableFlowerChallenges() }.buttonStyle(SecondaryButton())
            } else {
                ForEach([GardenPeriod.week, .month], id: \.rawValue) { period in
                    let status = store.garden.challenge(period, on: Date())
                    Card {
                        HStack(spacing: 16) {
                            SpecialFlowerDrawing(flower: status.flower).frame(width: 65, height: 90)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(period == .week ? "Bu hafta · \(status.flower.title)" : "Bu ay · \(status.flower.title)").font(.headline)
                                Text(status.earned ? "Çiçeğin bahçene katıldı ✓" : "\(min(status.days, status.required)) / \(status.required) farklı çalışma günü")
                                Text("Son gün: \(status.end.addingTimeInterval(-1).formatted(.dateTime.day().month(.abbreviated).locale(Locale(identifier: "tr_TR"))))").font(.caption)
                            }
                        }
                    }
                }
                Text("Aynı gün tekrar çalışmak hedefe fazladan gün eklemez. Yeni dönemde hedef yenilenir; kazanılan çiçekler kalır.").font(.footnote).foregroundStyle(Palette.muted)
            }
        }
    }
}

private let weekColumns = Array(repeating: GridItem(.flexible(minimum: 0), spacing: 2), count: 7)
private let practiceLocale = Locale(identifier: "tr_TR")

private struct PracticeDayMark: View {
    let date: Date
    let active: Bool
    var weekly = false
    var body: some View {
        VStack(spacing: 5) {
            if weekly { Text(date.formatted(.dateTime.weekday(.abbreviated).locale(practiceLocale))).font(.caption) }
            Text(date.formatted(.dateTime.day()))
                .font(.body.monospacedDigit())
                .fontWeight(active ? .bold : .regular)
                .foregroundStyle(active ? Palette.green : Palette.ink)
            DayOrchid(filled: active)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(date.formatted(.dateTime.day().month(.wide).locale(practiceLocale))), \(active ? "çalıştın" : date > Date() ? "gelecek gün" : "çalışma kaydı yok")")
    }
}

private struct DayOrchid: View {
    let filled: Bool
    @ScaledMetric(relativeTo: .subheadline) private var size: CGFloat = 22

    var body: some View {
        Canvas { context, bounds in
            context.scaleBy(x: bounds.width / 24, y: bounds.height / 24)
            // A moth orchid seen head-on: broad paired wings, a top sepal and a lip.
            var flower = Path()
            flower.move(to: CGPoint(x: 12, y: 5))
            flower.addQuadCurve(to: CGPoint(x: 16, y: 7), control: CGPoint(x: 16, y: 0))
            flower.addCurve(to: CGPoint(x: 17, y: 15), control1: CGPoint(x: 25, y: 0), control2: CGPoint(x: 25, y: 16))
            flower.addQuadCurve(to: CGPoint(x: 14, y: 19), control: CGPoint(x: 20, y: 22))
            flower.addQuadCurve(to: CGPoint(x: 10, y: 19), control: CGPoint(x: 12, y: 25))
            flower.addQuadCurve(to: CGPoint(x: 7, y: 15), control: CGPoint(x: 4, y: 22))
            flower.addCurve(to: CGPoint(x: 8, y: 7), control1: CGPoint(x: -1, y: 16), control2: CGPoint(x: -1, y: 0))
            flower.addQuadCurve(to: CGPoint(x: 12, y: 5), control: CGPoint(x: 8, y: 0))
            flower.closeSubpath()
            if filled { context.fill(flower, with: .color(Color(red: 0.77, green: 0.60, blue: 0.80))) }
            context.stroke(flower, with: .color(filled ? Palette.review : Palette.muted), lineWidth: 1.25)
            var lip = Path()
            lip.move(to: CGPoint(x: 8, y: 11))
            lip.addQuadCurve(to: CGPoint(x: 16, y: 11), control: CGPoint(x: 12, y: 21))
            context.stroke(lip, with: .color(filled ? Palette.review : Palette.muted), lineWidth: 1.3)
        }.frame(width: size, height: size).accessibilityHidden(true)
    }
}

private struct WeekOrchid: View {
    let week: PracticeWeek
    var size: CGFloat = 44
    var body: some View {
        Group {
            if let phase = week.phase {
                OrchidDrawing(phase: phase)
            } else {
                Image(systemName: "leaf").foregroundStyle(Palette.muted)
            }
        }.frame(width: size, height: size * 52 / 44)
    }
}

struct PracticeMonthView: View {
    @EnvironmentObject private var store: LearningStore
    @State private var offset = 0
    @State private var expandedWeek: Date?
    private let calendar = Calendar.current
    private let columns = [GridItem(.fixed(44), spacing: 2)] + weekColumns
    var body: some View {
        let current = calendar.dateInterval(of: .month, for: Date())!.start
        let start = calendar.date(byAdding: .month, value: offset, to: current)!
        let month = calendar.dateInterval(of: .month, for: start)!
        let weeks = PracticeWeek.inMonth(month, days: store.progress.practiceDays, calendar: calendar)
        let counts = weeks.map { $0.daysStudied(in: month) }
        let activeWeeks = counts.filter { $0 > 0 }.count
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Button { offset -= 1 } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }.accessibilityLabel("Önceki ay")
                    Spacer()
                    Text(start.formatted(.dateTime.month(.wide).year().locale(practiceLocale))).font(.headline)
                    Spacer()
                    Button { offset += 1 } label: { Image(systemName: "chevron.right").frame(width: 44, height: 44) }.disabled(offset >= 0).accessibilityLabel("Sonraki ay")
                }
                HStack {
                    if activeWeeks >= 4 {
                        OrchidDrawing(phase: .full).frame(width: 68, height: 82)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(activeWeeks >= 4 ? "Bu ay dört farklı hafta çalıştın. Orkiden açtı!" : "Aylık orkide için 4 farklı hafta çalış.")
                        Text("\(counts.reduce(0, +)) çalışma günü · \(activeWeeks) aktif hafta").font(.subheadline)
                    }
                }
                Card {
                    VStack(spacing: 8) {
                        LazyVGrid(columns: columns) {
                            Text("Hafta").font(.caption)
                            ForEach(["Pzt","Sal","Çar","Per","Cum","Cmt","Paz"], id: \.self) { Text($0).font(.caption.bold()) }
                        }
                        ForEach(weeks) { week in
                            LazyVGrid(columns: columns) {
                                Button {
                                    expandedWeek = expandedWeek == week.id ? nil : week.id
                                } label: {
                                    WeekOrchid(week: week)
                                }.accessibilityLabel("Haftanın orkidesi, \(week.studied.count) çalışma günü")
                                ForEach(week.dates, id: \.self) { date in
                                    if date >= month.start && date < month.end {
                                        PracticeDayMark(date: date, active: week.studied.contains(date))
                                    } else {
                                        Color.clear.frame(height: 1).accessibilityHidden(true)
                                    }
                                }
                            }
                            if expandedWeek == week.id {
                                HStack {
                                    WeekOrchid(week: week, size: 60)
                                    Text("\(week.id.formatted(.dateTime.day().month(.abbreviated).locale(practiceLocale))) – \(week.dates[6].formatted(.dateTime.day().month(.abbreviated).locale(practiceLocale))) · \(week.studied.count) çalışma günü")
                                }.font(.subheadline)
                            }
                        }
                    }
                }
                Text("Dolu orkideler çalıştığın günleri gösterir.").font(.subheadline)
                Label("Güncel seri: \(store.streak) gün", systemImage: "leaf")
            }.padding().frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }.background(Palette.cream).foregroundStyle(Palette.green).navigationTitle("Çalışma takvimin")
    }
}

struct StoryLibrary: View {
    @EnvironmentObject private var store: LearningStore
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    Text("A1 · " + (store.language == .dutch ? "Hollandaca" : "İngilizce")).font(.headline)
                    Text("İstediğin hikâyeyi seç. Kaldığın yer kaydedilir. Konu tekrarını açmak için dersleri ve hikâyeyi tamamla.").foregroundStyle(Palette.muted)
                    ForEach(store.topicUnits.filter { $0.language == store.language }.compactMap(ReadingStory.init)) { story in
                        StoryLink(story: story)
                    }
                }.frame(maxWidth: 760).padding()
            }.frame(maxWidth: .infinity).background(Palette.cream).navigationTitle("Hikâyeler")
        }
    }
}

struct StoryLink: View {
    let story: ReadingStory
    @State private var showing = false
    @AppStorage private var saved: Data
    init(story: ReadingStory) {
        self.story = story
        _saved = AppStorage(wrappedValue: Data(), "story.v1." + story.id)
    }
    var body: some View {
        let state = StoryState.load(saved)
        Button { showing = true } label: {
            HStack {
                Image(systemName: state.completed ? "checkmark.seal.fill" : "book.fill")
                VStack(alignment: .leading) {
                    Text(story.title).font(.headline)
                    Text(story.unit.title + " · " + (state.index > story.lines.count ? "Tekrar oku" : state.index > 0 ? "Devam et" : "Hikâyeyi oku")).font(.subheadline)
                }
                Spacer()
                Image(systemName: "chevron.right")
            }
        }.buttonStyle(SecondaryButton())
        .accessibilityIdentifier("story-" + story.id)
        .fullScreenCover(isPresented: $showing) { StoryReader(story: story, saved: $saved) }
    }
}

// Keep the cover attached even when completing the story changes the Home action.
struct StoryPresentation: View {
    let story: ReadingStory
    @AppStorage private var saved: Data
    init(story: ReadingStory) {
        self.story = story
        _saved = AppStorage(wrappedValue: Data(), "story.v1." + story.id)
    }
    var body: some View { StoryReader(story: story, saved: $saved) }
}

private struct StoryReader: View {
    let story: ReadingStory
    @Binding var saved: Data
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: LearningStore
    @StateObject private var speech = SpeechService()
    @State private var state: StoryState
    @Environment(\.scenePhase) private var storyPhase
    @AppStorage("storyAutoplay") private var autoplay = true
    @State private var reading = false
    @State private var translations = Set<Int>()
    init(story: ReadingStory, saved: Binding<Data>) {
        self.story = story
        _saved = saved
        _state = State(initialValue: StoryState.load(saved.wrappedValue))
    }
    private func persist() {
        if let data = try? JSONEncoder().encode(state) { saved = data }
    }
    private func advance() {
        if story.dialogue(at: state.index + 1) != nil { speech.cancelNarration() }
        else { speech.stop() }
        translations.removeAll()
        state.index += 1
        persist()
    }
    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if SpeechService.narrationEnabled && SpeechService.hasNarration(story.id) {
                        Label("Yapay zekâ ile seslendirildi · Supertonic", systemImage: "waveform")
                            .font(.footnote).foregroundStyle(Palette.muted)
                    }
                    if reading || state.index < story.lines.count {
                        ForEach(story.lines.indices, id: \.self) { i in
                            let line = story.lines[i]
                            if !line[0].hasPrefix("?") && (reading || i < state.index || (i == state.index && !line[0].hasPrefix("!"))) {
                                bubble(line, index: i, current: i == state.index && !reading)
                            }
                        }
                    }
                    if reading {
                        Button("Geri dön") { speech.stop(); translations.removeAll(); reading = false }.buttonStyle(SecondaryButton())
                    } else if state.index < story.lines.count {
                        step(story.lines[state.index]).id(state.index)
                    } else if state.index == story.lines.count {
                        matching
                    } else {
                        Label("Hikâye tamam!", systemImage: "checkmark.seal.fill").font(.title.bold())
                        Text("1 anlama sorusu · 1 cümle · \(story.words.count) eşleşme")
                        if store.isOpen(story.unit), store.topicProgress.passed[story.id] == nil,
                           store.readyForStory(story.unit) {
                            Text("Sıradaki adım · Konu tekrarı").font(.headline)
                        }
                        Button("Bitir") { dismiss() }.buttonStyle(PrimaryButton())
                        Button("Metni tekrar oku") { reading = true }.buttonStyle(SecondaryButton())
                        Button("Yeniden çalış") { state = StoryState(completed: true); persist() }.buttonStyle(SecondaryButton())
                        if let exchange = story.unit.lessons.last, exchange.id.contains("-foundation-extra-") {
                            DisclosureGroup("Bir konuşma daha · " + exchange.title) {
                                ForEach(exchange.phrases, id: \.target) { phrase in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(phrase.target).font(.headline)
                                        Text(phrase.turkish).foregroundStyle(Palette.muted)
                                    }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 4)
                                }
                            }
                        }
                        ForEach(story.words) { word in
                            Text(word.word(story.unit.language) + " — " + word.turkish)
                        }
                    }
                    Color.clear.frame(height: 1).id("end")
                }.frame(maxWidth: 720).padding(24)
            }.frame(maxWidth: .infinity).background(Palette.cream)
            .onChange(of: state.index, initial: true) { _, index in
                if autoplay, !reading, storyPhase == .active, let turn = story.dialogue(at: index) {
                    speech.speakStory(turn.text, speaker: turn.speaker, language: story.unit.language, topic: story.id, turn: state.index)
                }
                if index < story.lines.count {
                    if story.lines[index][0].hasPrefix("!") {
                        proxy.scrollTo(index, anchor: .top)
                    } else {
                        proxy.scrollTo("end", anchor: .bottom)
                    }
                }
            }
            }
            .safeAreaInset(edge: .top) {
                ProgressView(value: Double(min(state.index, story.lines.count + 1)), total: Double(story.lines.count + 1))
                    .padding(.horizontal).padding(.vertical, 8).background(Palette.cream)
            }
            .navigationTitle(story.title).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        autoplay.toggle()
                        if !autoplay { speech.stop() }
                        else if !reading, let turn = story.dialogue(at: state.index) {
                            speech.speakStory(turn.text, speaker: turn.speaker, language: story.unit.language, topic: story.id, turn: state.index)
                        }
                    } label: { Image(systemName: autoplay ? "speaker.wave.2.fill" : "speaker.slash") }
                    .accessibilityLabel(autoplay ? "Otomatik okumayı kapat" : "Otomatik okumayı aç")
                }
                ToolbarItem(placement: .confirmationAction) { Button("Kapat") { dismiss() } }
            }
        }.onDisappear { speech.stop() }
        .onChange(of: storyPhase) { _, phase in if phase != .active { speech.stop() } }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { _ in speech.stop() }
    }
    @ViewBuilder private var matching: some View {
        if let game = state.match {
            Text("Kelimeleri Türkçe anlamlarıyla eşleştir.").font(.title2.bold())
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(game.tiles) { tile in
                    if let word = story.words.first(where: { $0.id == tile.concept }) {
                        let done = game.matched.contains(tile.concept)
                        let selected = game.selected.contains(tile.id)
                        Button {
                            guard var current = state.match else { return }
                            _ = current.choose(tile.id)
                            state.match = current
                            persist()
                            if !tile.picture { speech.speak(word.word(story.unit.language), language: story.unit.language) }
                        } label: {
                            HStack {
                                if done || selected { Image(systemName: done ? "checkmark" : "hand.tap") }
                                Text(tile.picture ? word.turkish : word.word(story.unit.language))
                            }.frame(minHeight: 55)
                        }.buttonStyle(SecondaryButton(fill: selected ? Palette.peach : nil))
                            .disabled(done || game.mismatch)
                    }
                }
            }
            Text("\(game.matched.count) / \(story.words.count) çift")
            if game.mismatch {
                Button("Eşleşmedi · Tekrar dene") { state.match?.retry(); persist() }.buttonStyle(PrimaryButton())
            }
            if game.complete {
                Button("Hikâyeyi tamamla") {
                    guard state.index == story.lines.count else { return }
                    state.completed = true
                    advance()
                    store.recordPracticeDay()
                }.buttonStyle(PrimaryButton())
            }
        } else {
            ProgressView().onAppear { state.match = PictureMatch(words: story.words); persist() }
        }
    }
    private func bubble(_ line: [String], index: Int, current: Bool) -> some View {
        let name = line[0].replacingOccurrences(of: "!", with: "")
        return HStack(alignment: .top, spacing: 12) {
            Group {
                if let character = StoryCharacter.allCases.first(where: { $0.name == name }) {
                    CharacterAvatar(character: character, size: 52)
                } else {
                    Text(String(name.prefix(1))).font(.title2.bold()).foregroundStyle(Palette.green)
                        .frame(width: 48, height: 48).background(Palette.green.opacity(0.1), in: Circle())
                }
            }.accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(name).font(.headline)
                    Spacer()
                    if reading || story.lines.indices.contains(state.index) && !story.lines[state.index][0].hasPrefix("!") {
                    Button { speech.speakStory(line[1], speaker: name, language: story.unit.language, topic: story.id, turn: index) } label: {
                        Image(systemName: "speaker.wave.2.fill").frame(width: 44, height: 44)
                    }.accessibilityLabel("Dinle · " + name)
                    Button { speech.speakStory(line[1], speaker: name, language: story.unit.language, slower: true, topic: story.id, turn: index) } label: {
                        Image(systemName: "tortoise.fill").frame(width: 44, height: 44)
                    }.accessibilityLabel("Yavaş dinle · " + name)
                    }
                }.foregroundStyle(Palette.green)
                if current, let message = speech.message { Text(message).foregroundStyle(Palette.muted) }
                if current {
                    FirstEncounter(text: line[1], words: story.unit.lessons.flatMap { LessonCards.words(for: $0) }, language: story.unit.language, context: "story").font(.title2)
                } else { Text(line[1]).font(.title2) }
                if reading || (story.lines.indices.contains(state.index) &&
                    !story.lines[state.index][0].hasPrefix("!") &&
                    !story.lines[state.index][0].hasPrefix("?")) {
                    let shown = translations.contains(index)
                    Button {
                        if shown {
                            translations.remove(index)
                        } else {
                            translations.insert(index)
                            if !reading {
                                state.translatedLines = (state.translatedLines ?? []).union([index])
                                persist()
                            }
                        }
                    } label: {
                        Label(shown ? "Türkçeyi gizle" : "Türkçesini göster",
                              systemImage: shown ? "chevron.up" : "translate")
                            .font(.subheadline.weight(.semibold)).frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("translation-\(index)")
                    .accessibilityHint(name + " · " + line[1])
                    if shown {
                        Text(line[2]).font(.body).foregroundStyle(Palette.ink)
                    }
                }
            }.padding(.horizontal, 16).padding(.bottom, 16).padding(.top, 4)
                .background(.white, in: UnevenRoundedRectangle(topLeadingRadius: 4, bottomLeadingRadius: 20, bottomTrailingRadius: 20, topTrailingRadius: 20))
        }
    }

    @ViewBuilder private func step(_ line: [String]) -> some View {
        if line[0].hasPrefix("?") {
            Text(String(line[0].dropFirst())).font(.title2.bold())
            let options = line.dropFirst().map { $0.replacingOccurrences(of: " ✓", with: "") }
            let correct = line.dropFirst().firstIndex { $0.contains("✓") } ?? 1
            let passed = state.answers.last == options[correct - 1]
            ForEach(options, id: \.self) { answer in
                Button(answer) { state.answers.append(answer); persist() }.buttonStyle(SecondaryButton()).disabled(passed)
            }
            if passed {
                Text("Doğru!").font(.headline)
                Button("Devam et", action: advance).buttonStyle(PrimaryButton())
            } else if !state.answers.isEmpty { Text("Bir daha düşün. Tekrar deneyebilirsin.") }
        } else if line[0].hasPrefix("!") {
            Text(String(line[0].dropFirst())).font(.headline)
            if let bank = state.bank {
                SentenceAssemblyExercise(storyTopic: story.id, storyTurn: state.index, storySpeaker: String(line[0].dropFirst()), round: Binding(get: { state.bank ?? bank }, set: { state.bank = $0; persist() }), language: story.unit.language, onResult: { _ in persist() }, onContinue: advance)
            } else {
                ProgressView().onAppear {
                    state.bank = SentenceAssembly(phrase: Phrase(target: line[1], turkish: "", tip: "", alternatives: []))
                    persist()
                }
            }
        } else {
            Button("Devam et", action: advance).buttonStyle(PrimaryButton())
        }
    }
}

struct FirstEncounter: View {
    let text: String
    let words: [PictureWord]
    let language: LearningLanguage
    let context: String
    @State private var display: AttributedString?
    var body: some View {
        Text(display ?? AttributedString(text)).onAppear {
            guard display == nil else { return }
            var value = AttributedString(text)
            for word in words {
                let key = "seen.v1." + context + "." + language.rawValue + "." + word.id
                guard !UserDefaults.standard.bool(forKey: key) else { continue }
                let term = word.word(language).replacingOccurrences(of: "^(the|het|de|to) ", with: "", options: .regularExpression)
                let pattern = "(?i)\\b" + NSRegularExpression.escapedPattern(for: term) + "\\b"
                guard let match = text.range(of: pattern, options: .regularExpression),
                      let range = value.range(of: String(text[match])) else { continue }
                value[range].foregroundColor = Color(red: 0.43, green: 0.22, blue: 0.58)
                value[range].inlinePresentationIntent = .stronglyEmphasized
                UserDefaults.standard.set(true, forKey: key)
            }
            display = value
        }
    }
}

struct LessonContinuation: View {
    let lesson: Lesson
    let proceed: ((PathAction) -> Void)?
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if let proceed, let unit = store.currentUnits.first(where: { unit in
            unit.lessons.contains { $0.id == lesson.id }
        }), store.isOpen(unit), store.topicProgress.passed[unit.id] == nil {
            let action = unit.continuation(completed: store.progress.completed, needsStory: store.needsStory(unit), readyForStory: store.readyForStory(unit))
            if case .story(let story) = action, let preview = story.preview {
                Text(preview).foregroundStyle(Palette.ink)
            }
            Button(action.title) {
                proceed(action)
                dismiss()
            }.buttonStyle(PrimaryButton())
            Button("Derslere dön") { dismiss() }.buttonStyle(SecondaryButton())
        } else {
            Button("Derslere dön", action: { dismiss() }).buttonStyle(PrimaryButton())
        }
    }
}
