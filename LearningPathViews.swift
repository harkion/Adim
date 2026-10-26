import SwiftUI

struct TopicPathView: View {
    @EnvironmentObject private var store: LearningStore
    let openLesson: (Lesson) -> Void
    let openChallenge: (Lesson) -> Void
    @State private var constructionSession: ListeningConstructionSession?
    @State private var recapUnit: TopicUnit?
    @State private var expanded: Set<String> = []
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(store.currentUnits) { unit in
                let open = store.isOpen(unit)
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
                            }.buttonStyle(SecondaryButton()).disabled(!open && !done)
                            if done {
                                Button("Kendini dene · \(lesson.title)") { openChallenge(lesson) }.buttonStyle(SecondaryButton())
                                Button("Dinle ve cümleyi kur") { constructionSession = ListeningConstructionSession(lesson: lesson) }.buttonStyle(SecondaryButton())
                            }
                        }
                        Button { recapUnit = unit } label: {
                            Label("Konu tekrarı", systemImage: "checkmark.seal")
                        }.buttonStyle(PrimaryButton()).disabled(!open || completed != unit.lessons.count)
                        Text(store.topicProgress.passed[unit.id] != nil ? "Konu tekrarı geçildi." : completed == unit.lessons.count ? "Dersler tamam. Yeni konu tekrarı henüz geçilmedi." : "Konu tekrarı için bu konunun derslerini tamamla.")
                            .font(.footnote).foregroundStyle(Palette.muted)
                    }.padding(.top, 16)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: store.topicProgress.passed[unit.id] != nil ? "checkmark.seal.fill" : open ? "leaf" : "lock.fill")
                        VStack(alignment: .leading, spacing: 4) {
                            Text(unit.title).font(.headline)
                            Text("\(completed)/\(unit.lessons.count) ders · \(open ? "Açık" : "Kilitli")").font(.subheadline).foregroundStyle(Palette.muted)
                        }
                    }.frame(minHeight: 44)
                }.padding(18).background(.white, in: RoundedRectangle(cornerRadius: 22))
            }
        }.onAppear { if let current = store.currentUnit { expanded.insert(current.id) } }
        .onChange(of: store.level) { _, _ in expanded = Set(store.currentUnit.map { [$0.id] } ?? []) }
        .onChange(of: store.currentUnit?.id) { _, id in expanded = Set(id.map { [$0] } ?? []) }
        .sheet(item: $recapUnit) { TopicRecapView(unit: $0) }
        .fullScreenCover(item: $constructionSession) { ListeningConstructionPractice(session: $0) }
    }
}

struct TopicRecapView: View {
    @Environment(\.scenePhase) private var scenePhase
    let unit: TopicUnit
    @State private var round: TopicRecap
    @State private var answer = ""
    @State private var correct = false
    @State private var heard = false
    @StateObject private var speech = SpeechService()
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    init(unit: TopicUnit) { self.unit = unit; _round = State(initialValue: TopicRecap(unit: unit)) }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(unit.title).font(.title2.bold())
                    if round.finished {
                        Label(round.passed ? "Konu tekrarı tamam!" : "Biraz daha pekiştirelim.", systemImage: round.passed ? "checkmark.seal.fill" : "heart")
                            .font(.title2.bold())
                        Text("6 sorudan \(round.independentCount) tanesini ilk denemede yardımsız yanıtladın.")
                        Text(round.passed ? "Sıradaki konuya geçebilirsin." : "Geçmek için 5 yardımsız ilk yanıt gerekiyor. Konunun derslerini yeniden çalışabilir veya tekrar deneyebilirsin.")
                        if !round.passed {
                            ForEach(unit.lessons.filter { lesson in round.questions.enumerated().contains { index, q in q.lesson.id == lesson.id && round.scores.indices.contains(index) && !round.scores[index] } }) { lesson in
                                NavigationLink { LessonView(lesson: lesson, teacherMode: false) } label: {
                                    Label("Pekiştir: \(lesson.title)", systemImage: "book")
                                }.buttonStyle(SecondaryButton())
                            }
                        }
                        Button("Derslere dön") { dismiss() }.buttonStyle(PrimaryButton())
                        Button("Yeniden dene") { round = TopicRecap(unit: unit, session: round.session); reset() }.buttonStyle(SecondaryButton())
                    } else if let q = round.question {
                        ProgressView(value: Double(round.index), total: 6)
                        Text("\(round.index + 1) / 6 · Konu tekrarı").font(.subheadline).foregroundStyle(Palette.muted)
                        Text(q.skill == .writing || round.substituted ? "Türkçe ifadeyi öğrendiğin dilde yaz." : q.skill == .listening ? "Dinle, anlamını seç." : "İfadenin anlamını seç.").font(.title3.bold())
                        if q.skill == .listening && !round.substituted {
                            HStack {
                                Button { speech.speak(q.phrase.target, language: unit.language); heard = true } label: { Label("Dinle", systemImage: "speaker.wave.2") }.buttonStyle(SecondaryButton())
                                Button { speech.speak(q.phrase.target, language: unit.language, slower: true); heard = true } label: { Label("Yavaş", systemImage: "tortoise") }.buttonStyle(SecondaryButton())
                            }
                            if !round.submitted {
                                Button("Şu an dinleyemiyorum · yazarak dene") { speech.stop(); round.substituted = true; answer = "" }.buttonStyle(SecondaryButton())
                            }
                        } else { Text(q.skill == .writing || round.substituted ? q.phrase.turkish : q.phrase.target).font(.title2.bold()) }
                        if q.skill == .writing || round.substituted {
                            TextField("Yanıtını yaz…", text: $answer).textFieldStyle(.roundedBorder).autocorrectionDisabled().submitLabel(.done).onSubmit(submit)
                                .disabled(round.submitted)
                        } else {
                            ForEach(choices(q), id: \.self) { choice in
                                Button { if !round.submitted { answer = choice } } label: {
                                    HStack { Text(choice); Spacer(); Image(systemName: answer == choice ? "checkmark.circle.fill" : "circle") }
                                }.buttonStyle(SecondaryButton()).accessibilityAddTraits(answer == choice ? [.isSelected] : [])
                            }
                        }
                        if round.assisted { Text("Örnek: \(q.phrase.target) — \(q.phrase.turkish)").padding().background(Palette.peach, in: RoundedRectangle(cornerRadius: 16)) }
                        if let message = speech.message { Text(message).foregroundStyle(Palette.muted) }
                        if round.submitted {
                            Text(correct ? "Doğru. \(round.assisted ? "Yardımla tamamladın." : "")" : "Birlikte bakalım: \(q.phrase.target) — \(q.phrase.turkish)").font(.headline)
                            Button("Devam et") {
                                round.advance(); reset()
                                if round.finished { store.finishRecap(round, unit: unit) }
                            }.buttonStyle(PrimaryButton())
                        } else {
                            Button("Kontrol et", action: submit).buttonStyle(PrimaryButton()).disabled(!canSubmit)
                            Button("Yanıtı göster · yardım") { round.assisted = true }.buttonStyle(SecondaryButton())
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
        !round.submitted && !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        (round.question?.skill != .listening || round.substituted || (heard && speech.playbackCompleted && speech.message == nil))
    }
    private func choices(_ q: TopicRecap.Question) -> [String] {
        let others = unit.lessons.flatMap(\.phrases).map(\.turkish).filter { $0 != q.phrase.turkish }
        return Array(Set([q.phrase.turkish] + Array(others.prefix(3)))).sorted()
    }
    private func submit() {
        guard canSubmit, let result = store.submitRecap(&round, answer: answer) else { return }
        correct = result
        speech.stop()
    }
    private func reset() { answer = ""; correct = false; heard = false; speech.stop() }
}

/// Original orchid drawing; only healthy stages, with no dependency on image assets.
struct OrchidView: View {
    let stage: Int
    var body: some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / 200, geometry.size.height / 240)
            ZStack {
                Ellipse().fill(Palette.green.opacity(0.08)).frame(width: 130, height: 18).offset(y: 105)
                if stage >= 2 {
                    Path { path in
                        path.move(to: CGPoint(x: 100, y: 190))
                        path.addCurve(to: CGPoint(x: 157, y: 40), control1: CGPoint(x: 78, y: 96), control2: CGPoint(x: 104, y: 15))
                    }.stroke(Palette.green, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                }
                ForEach(0..<(stage == 0 ? 2 : 4), id: \.self) { n in
                    Ellipse().fill(n % 2 == 0 ? Palette.green : Color(red: 0.40, green: 0.57, blue: 0.35))
                        .frame(width: 29, height: n < 2 ? 78 : 62)
                        .rotationEffect(.degrees(n % 2 == 0 ? -55 : 55))
                        .offset(x: n % 2 == 0 ? -23 : 23, y: n < 2 ? 48 : 65)
                }
                if stage >= 3 {
                    ForEach(0..<3, id: \.self) { n in
                        if stage == 5 || (stage == 4 && n == 0) {
                            OrchidBlossom().frame(width: 57, height: 57).transition(.scale(scale: 0.2).combined(with: .opacity)).position(x: [111.0, 145, 158][n], y: [48.0, 35, 64][n])
                        } else {
                            Ellipse().fill(Color(red: 0.69, green: 0.58, blue: 0.72)).frame(width: 14, height: 20)
                                .rotationEffect(.degrees(25)).position(x: [111.0, 145, 158][n], y: [48.0, 35, 64][n])
                        }
                    }
                }
                Path { p in
                    p.move(to: CGPoint(x: 64, y: 185)); p.addLine(to: CGPoint(x: 136, y: 185))
                    p.addLine(to: CGPoint(x: 127, y: 222)); p.addQuadCurve(to: CGPoint(x: 73, y: 222), control: CGPoint(x: 100, y: 233)); p.closeSubpath()
                }.fill(Color(red: 0.84, green: 0.72, blue: 0.68))
                Capsule().fill(Color(red: 0.89, green: 0.79, blue: 0.74)).frame(width: 82, height: 13).offset(y: 68)
            }.frame(width: 200, height: 240).scaleEffect(scale, anchor: .topLeading)
                .frame(width: 200 * scale, height: 240 * scale, alignment: .topLeading)
                .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
        }.accessibilityElement(children: .ignore).accessibilityLabel("Orkiden: \(OrchidStage.titles[stage])")
    }
}
private struct OrchidBlossom: View {
    var body: some View {
        ZStack {
            ForEach(0..<5) { petal in
                Ellipse().fill(petal % 2 == 0 ? Color(red: 0.86, green: 0.72, blue: 0.88) : Color(red: 0.95, green: 0.86, blue: 0.94))
                    .frame(width: 23, height: 34).offset(y: -11).rotationEffect(.degrees(Double(petal) * 72))
            }
            Ellipse().fill(Color(red: 0.65, green: 0.36, blue: 0.61)).frame(width: 14, height: 18).offset(y: 6)
            Circle().fill(Color(red: 0.95, green: 0.79, blue: 0.41)).frame(width: 8, height: 8)
        }
    }
}

struct CompletionGrowthView: View {
    let previousStage: Int
    let stage: Int
    let newAwards: Int
    @State private var displayedStage: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    init(previousStage: Int, stage: Int, newAwards: Int) {
        self.previousStage = previousStage; self.stage = stage; self.newAwards = newAwards
        _displayedStage = State(initialValue: previousStage)
    }
    var body: some View {
        HStack(spacing: 16) {
            OrchidView(stage: displayedStage).frame(width: 90, height: 108)
            VStack(alignment: .leading, spacing: 6) {
                Text("Bugün de çiçeğine emek verdin.").font(.headline)
                if stage > previousStage { Text(OrchidStage.titles[stage]).foregroundStyle(Palette.muted) }
                if newAwards > 0 { Text("\(newAwards) yeni başarı · Gelişimim’de görebilirsin.").font(.subheadline) }
            }
        }.task {
            if animations && !reduceMotion && stage > previousStage {
                withAnimation(.easeInOut(duration: 0.8)) { displayedStage = stage }
            } else { displayedStage = stage }
        }
    }
}

struct MotivationView: View {
    @EnvironmentObject private var store: LearningStore
    private let milestones = [("first", "İlk adım", "Bu dilde bir ders tamamla."), ("ten", "On farklı ders", "Bu dilde 10 farklı ders tamamla."), ("recap", "İlk konu tekrarı", "Bu dilde bir konu tekrarını geç.")]
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    OrchidView(stage: store.orchidStage).frame(height: 240)
                    Text(OrchidStage.titles[store.orchidStage]).font(.title2.bold())
                    Text("\(store.progress.practiceDays.count) çalışma günü · \(store.streak) günlük seri")
                    Text("Orkiden İngilizce ve Hollandaca çalışmalarınla birlikte büyür. Ara verdiğinde büyümesi kaybolmaz.").font(.subheadline).foregroundStyle(Palette.muted)
                    if store.orchidStage < 5 { Text("Sıradaki aşama: toplam \(OrchidStage.days[store.orchidStage + 1]) çalışma günü.").font(.subheadline) }
                }
            }
            Text("Son 7 gün").font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 75))], spacing: 12) {
                ForEach(0..<7) { offset in
                    if let date = Calendar.current.date(byAdding: .day, value: offset - 6, to: Date()) {
                        let active = store.progress.practiceDays.contains(store.dayKey(date))
                        VStack(spacing: 8) {
                            Text(date, format: .dateTime.weekday(.abbreviated).locale(Locale(identifier: "tr_TR")))
                            Image(systemName: active ? "checkmark.circle.fill" : "circle").foregroundStyle(active ? Palette.green : Palette.muted)
                        }.font(.subheadline).frame(minHeight: 58)
                            .accessibilityElement(children: .ignore).accessibilityLabel("\(date.formatted(.dateTime.day().month(.abbreviated).year().locale(Locale(identifier: "tr_TR")))): \(active ? "Çalıştın" : "Çalışma kaydı yok")")
                    }
                }
            }
            Text("Başarıların").font(.title2.bold())
            ForEach(milestones, id: \.0) { key, title, criteria in
                awardRow(id: store.language.rawValue + ":" + key, title: title, criteria: criteria)
            }
            awardRow(id: "shared:three-days", title: "Üç gün birlikte", criteria: "Herhangi bir dilde art arda 3 gün bir ders tamamla.")
        }
    }
    private func awardRow(id: String, title: String, criteria: String) -> some View {
        let award = store.motivation.awards[id]
        return Card {
            HStack(spacing: 12) {
                Image(systemName: award == nil ? "lock.circle" : "seal.fill").font(.title2).foregroundStyle(Palette.green)
                VStack(alignment: .leading, spacing: 5) {
                    Text(title).font(.headline); Text(criteria).font(.subheadline)
                    if let award {
                        if let date = award.date { Text("Kazanıldı · \(date.formatted(.dateTime.day().month(.abbreviated).year().locale(Locale(identifier: "tr_TR"))))").font(.caption) }
                        else { Text("Kazanıldı · önceki çalışmalarından").font(.caption) }
                    } else { Text("Henüz kazanılmadı").font(.caption).foregroundStyle(Palette.muted) }
                }
            }
        }
    }
}
