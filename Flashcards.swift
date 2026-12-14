import SwiftUI

struct FlashcardsView: View {
    private enum RoundDifficulty: String, CaseIterable, Identifiable {
        case easy, medium, hard
        var id: String { rawValue }
        var title: String {
            switch self {
            case .easy: return "Kolay · 3 çift"
            case .medium: return "Orta · 5 çift"
            case .hard: return "Zor · 8 çift"
            }
        }
        var pairCount: Int { switch self { case .easy: return 3; case .medium: return 5; case .hard: return 8 } }
    }
    var lessonLevel: CEFR? = nil
    var lessonLanguage: LearningLanguage? = nil
    var presented = false
    var lessonTopic: String? = nil
    var lessonCardIDs: [String]? = nil
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    @State private var round: [PictureWord]?
    @State private var roundID = UUID()
    @State private var hidden = false
    @State private var topic = "all"
    @State private var numberGroup = 0
    @State private var difficulty: RoundDifficulty = .easy
    @AppStorage("pictureCardPractice") private var practice = ""
    @StateObject private var speech = SpeechService()
    private var level: CEFR { lessonLevel ?? store.level }
    private var language: LearningLanguage { lessonLanguage ?? store.language }
    private var deck: [PictureWord] {
        let base = level == .a1 ? A1Vocabulary.deck(topic: topic, numberGroup: numberGroup) : PictureWords.deck(level)
        guard let lessonCardIDs, topic == lessonTopic else { return base }
        let selected = Set(lessonCardIDs)
        return PictureWords.deck(level).filter { selected.contains($0.id) }
    }

    private var ready: [PictureWord] { deck.filter { $0.face != nil || CardArtwork.image($0) != nil } }
    private var playable: [PictureWord] { ready }
    private var remembered: Set<String> { Set(practice.split(separator: "|").map(String.init)) }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    HStack { Mascot(size: 90); VStack(alignment: .leading, spacing: 6) {
                        Text("Resimle hatırla").font(.largeTitle.bold())
                        Text("Bak, dinle, eşleştir. Acelemiz yok.").foregroundStyle(Palette.muted)
                    } }
                    if !presented {
                        Picker("Öğrenme dili", selection: $store.language) { ForEach(LearningLanguage.allCases) { Text($0.flag + " " + $0.title).tag($0) } }
                        Picker("Seviye", selection: $store.level) { ForEach(CEFR.allCases) { Text($0.rawValue).tag($0) } }.pickerStyle(.segmented)
                    }
                    Text("\(language.flag) \(language.title) · \(level.rawValue)").font(.headline).foregroundStyle(level.color)
                    if let lessonTopic, let title = A1Vocabulary.topics.first(where: { $0.id == lessonTopic })?.title {
                        Label("Bu dersin kelimeleri · \(title)", systemImage: "link").font(.subheadline.bold()).foregroundStyle(level.color)
                    }
                    Text("Kartı ve ona ait kelimeyi seç. Yanlış eşleşmede yeniden deneyebilirsin; süre ve can sınırı yok.")
                    Toggle("Kartları kapat · hafızamı deneyeyim", isOn: $hidden)
                    Text(hidden ? "Kartları çevirerek anlam ve kelime çiftini bul." : "Önce açık kartlarla anlamı öğrenelim.").font(.subheadline).foregroundStyle(Palette.muted)
                    Picker("Zorluk", selection: $difficulty) {
                        ForEach(RoundDifficulty.allCases) { level in
                            Text(level.title).tag(level)
                                .disabled(playable.count < level.pairCount)
                        }
                    }.pickerStyle(.segmented)
                    Button("Eşleştirmeye başla") { startRound() }.buttonStyle(PrimaryButton()).disabled(playable.count < difficulty.pairCount)
                    if playable.count < difficulty.pairCount { Text("Bu konuda \(playable.count) çift var. Daha küçük bir tur seç.").font(.footnote) }
                    if level == .a1 { topicFilters }
                    Text("Kelime kartları · \(deck.count)").font(.title2.bold())
                    Text("Kartlar çevrim dışı kullanılabilir. İki dilde aynı görseller kullanılır. Seviyeler pratik gruplarıdır; tam CEFR kursu değildir.").font(.footnote).foregroundStyle(Palette.muted)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 16)], spacing: 16) {
                        ForEach(deck) { word in
                            VStack(alignment: .leading, spacing: 12) {
                                VocabularyFace(word: word, height: 170).accessibilityHidden(true)
                                Text(word.word(language)).font(.title3.bold())
                                Text(word.turkish).foregroundStyle(Palette.muted)
                                Text(word.guidance(language)).font(.subheadline)
                                Button { speech.speak(word.word(language), language: language) } label: { Label("Kelimeyi dinle", systemImage: "speaker.wave.2") }
                                if remembered.contains(language.rawValue + ":" + word.id) { Label("Eşleştirdin", systemImage: "checkmark.circle.fill").font(.caption).foregroundStyle(level.color) }
                            }.padding(18).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 22))
                        }
                    }
                    NavigationLink("Resim kaynakları ve lisanslar") { CardCreditsView() }
                    if let message = speech.message { Text(message).font(.footnote) }
                }.padding(24).learningWidth()
            }.background(Palette.cream).navigationTitle("Kartlar").navigationBarTitleDisplayMode(.inline)
                .environment(\.lessonColor, level.color).tint(level.color)
                .toolbar { if presented { ToolbarItem(placement: .topBarTrailing) { Button("Kapat") { dismiss() } } } }
                .sheet(isPresented: Binding(get: { round != nil }, set: { if !$0 { round = nil } })) {
                    if let round {
                        PictureMatchView(words: round, language: language, level: level, hidden: hidden, onNextRound: { startRound() })
                            .id(roundID)
                            .contentMargins(.bottom, 0, for: .scrollContent)
                            .modifier(MatchingSheetSize())
                    }
                }
                .onChange(of: level) { _, _ in speech.stop(); round = nil; topic = "all"; numberGroup = 0 }
                .onChange(of: topic) { _, _ in speech.stop(); round = nil; if playable.count < difficulty.pairCount { difficulty = .easy } }
                .onChange(of: numberGroup) { _, _ in speech.stop(); round = nil }
                .onChange(of: language) { _, _ in speech.stop(); round = nil }
                .onAppear { if let lessonTopic { topic = lessonTopic } }
                .onDisappear { speech.stop() }
        }
    }
    private var topicFilters: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Kartları konuya göre seç", systemImage: "line.3.horizontal.decrease").font(.headline)
            Text("Seçtiğin konu hem kart listesini hem de sonraki turları belirler.")
                .font(.subheadline).foregroundStyle(Palette.muted)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 10)], spacing: 10) {
                ForEach(A1Vocabulary.topics, id: \.id) { item in
                    Button { topic = item.id } label: {
                        HStack(spacing: 6) {
                            Text(item.title).font(.subheadline.weight(.semibold))
                            if topic == item.id { Image(systemName: "checkmark.circle.fill") }
                        }.frame(maxWidth: .infinity, minHeight: 44).padding(.horizontal, 10)
                            .foregroundStyle(topic == item.id ? Color.white : Palette.green)
                            .background(topic == item.id ? Palette.green : Color.white, in: RoundedRectangle(cornerRadius: 14))
                    }.buttonStyle(.plain)
                        .accessibilityAddTraits(topic == item.id ? .isSelected : [])
                }
            }
            if topic == "numbers" {
                HStack {
                    Text("Sayı grubu").font(.subheadline.bold())
                    Spacer()
                    Picker("Sayı grubu", selection: $numberGroup) {
                        Text("1–100 · tümü").tag(0)
                        ForEach(1...10, id: \.self) { group in
                            Text("\((group - 1) * 10 + 1)–\(group * 10)").tag(group)
                        }
                    }.pickerStyle(.menu)
                }.padding(10).background(.white, in: RoundedRectangle(cornerRadius: 14))
            }
        }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.green.opacity(0.09), in: RoundedRectangle(cornerRadius: 22))
    }
    private func startRound() {
        speech.stop()
        round = PictureRounds.next(from: playable, count: difficulty.pairCount,
            excluding: Set((round ?? []).map(\.id)),
            remembered: Set(playable.filter { remembered.contains(language.rawValue + ":" + $0.id) }.map(\.id)))
        roundID = UUID()
    }

}

private enum CardArtwork {
    static func image(_ word: PictureWord) -> UIImage? {
        UIImage(named: word.imageName)
    }
}

// Numerals, symbols and calendar labels stay crisp at every device size.
private struct VocabularyFace: View {
    let word: PictureWord
    let height: CGFloat
    var body: some View {
        Group {
            if let face = word.face {
                VStack(spacing: 8) {
                    if word.topicID == "calendar" {
                        Image(systemName: "calendar").font(.title2).foregroundStyle(Palette.green)
                    }
                    Text(face).font(.system(size: word.topicID == "calendar" || face.count > 9 ? 26 : 56, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center).minimumScaleFactor(0.65)
                        .fixedSize(horizontal: false, vertical: true).foregroundStyle(Palette.ink)
                }.padding(12).frame(maxWidth: .infinity, minHeight: height)
                    .background(Palette.cream, in: RoundedRectangle(cornerRadius: 16))
            } else if let image = CardArtwork.image(word) {
                Image(uiImage: image).resizable().scaledToFit().frame(height: height).frame(maxWidth: .infinity)
            } else { Text("Resim hazırlanıyor").font(.caption).frame(height: height) }
        }
    }
}

struct PictureMatchView: View {
    @EnvironmentObject private var store: LearningStore
    @State private var practiceSession = UUID().uuidString
    let words: [PictureWord]
    let language: LearningLanguage
    let level: CEFR
    let hidden: Bool
    @State private var game: PictureMatch
    @State private var feedback = "Önce bir kart seç. Sonra eşini bul."
    @State private var hint = false
    @State private var usedHint = false
    @StateObject private var speech = SpeechService()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    @AppStorage("pictureCardPractice") private var practice = ""
    let onNextRound: (() -> Void)?
    init(words: [PictureWord], language: LearningLanguage, level: CEFR, hidden: Bool, onNextRound: (() -> Void)? = nil) {
        self.onNextRound = onNextRound
        self.words = words; self.language = language; self.level = level; self.hidden = hidden
        _game = State(initialValue: PictureMatch(words: words))
    }
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 20) {
                    Text("\(game.matched.count) / \(words.count) çift").font(.headline)
                    ProgressView(value: Double(game.matched.count), total: Double(max(1, words.count)))
                    if game.complete {
                        CompletionCelebration()
                        Text("Hepsini buldun!").font(.largeTitle.bold())
                        Text("Bugün bu kelimelere bir kez daha dokundun. İstersen ara ver, istersen başka kartlar seç.").multilineTextAlignment(.center)
                        if let onNextRound {
                            Button("Sonraki tur · \(words.count) çift") { speech.stop(); onNextRound() }.buttonStyle(PrimaryButton())
                            Button("Kartlara dön") { dismiss() }
                        } else {
                            Button("Kartlara dön") { dismiss() }.buttonStyle(PrimaryButton())
                        }
                    } else {
                        Text(feedback).font(.headline).frame(maxWidth: .infinity, alignment: .leading).accessibilityAddTraits(.updatesFrequently)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: geometry.size.width >= 650 && words.count >= 8 ? 4 : geometry.size.width >= 1000 && words.count == 5 ? 5 : geometry.size.width >= 650 ? 3 : 2), spacing: 16) {
                            ForEach(game.tiles) { tile in
                                if let word = words.first(where: { $0.id == tile.concept }) { tileButton(tile, word: word) }
                            }
                        }
                        Toggle("Türkçe ipuçlarını göster", isOn: $hint)
                            .onChange(of: hint) { _, value in if value { usedHint = true } }
                    }
                    if let message = speech.message { Text(message).font(.footnote).foregroundStyle(Palette.muted) }
                }.padding(24).frame(maxWidth: 1200).frame(maxWidth: .infinity)
            }
            }.background(Palette.cream).navigationTitle("Eşini bul").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Ara ver") { dismiss() } } }
                .environment(\.lessonColor, level.color).tint(level.color)
                .onDisappear { speech.stop() }
                .onChange(of: scenePhase) { _, phase in if phase != .active { speech.stop() } }
                .task(id: game.mismatch) {
                    guard game.mismatch else { return }
                    do { try await Task.sleep(for: .milliseconds(800)) } catch { return }
                    guard !Task.isCancelled else { return }
                    game.retry()
                    feedback = "Kartı ve kelimeyi yeniden seç."
                }
        }
    }
    private func tileButton(_ tile: PictureMatch.Tile, word: PictureWord) -> some View {
        let matched = game.matched.contains(word.id)
        let selected = game.selected.contains(tile.id)
        let visible = !hidden || selected || matched || hint
        return Button {
            withAnimation(animations && !reduceMotion ? .easeInOut(duration: 0.25) : nil) {
                let match = game.choose(tile.id)
                store.recordMatch(game, match: match, words: words, language: language, independent: !usedHint, session: practiceSession)
                if let match {
                    var saved = Set(practice.split(separator: "|").map(String.init)); saved.insert(language.rawValue + ":" + match); practice = saved.sorted().joined(separator: "|")
                    feedback = "Doğru! \(word.word(language)) · \(word.turkish)"
                    if tile.picture && !speech.isPlaying { FeedbackSound.shared.play(game.complete ? .complete : .correct) }
                } else if game.mismatch { feedback = "Bu ikisi eş değil. Tekrar deneyelim." }
                else { feedback = "Şimdi bu kartın eşini seç." }
            }
            if !tile.picture { speech.speak(word.word(language), language: language) }
        } label: {
            VStack(spacing: 8) {
                if visible {
                    if tile.picture { VocabularyFace(word: word, height: 140).accessibilityHidden(true) }
                    else { Text(word.word(language)).font(.headline).multilineTextAlignment(.center).frame(minHeight: 105) }
                    if hint || matched { Text(word.turkish).font(.caption).foregroundStyle(Palette.muted) }
                    if matched { Label("Eşleşti", systemImage: "checkmark.circle.fill").font(.caption) }
                } else { Image(systemName: "leaf.fill").font(.largeTitle).frame(height: 140); Text("Çevir").font(.caption) }
            }.padding(10).frame(maxWidth: .infinity, minHeight: 170)
                .background(matched ? level.color.opacity(0.16) : .white, in: RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(selected ? (game.mismatch ? .orange : level.color) : .clear, lineWidth: 3))
                .foregroundStyle(Palette.ink)
                .scaleEffect(selected && animations && !reduceMotion ? 1.025 : 1)
        }.buttonStyle(.plain).disabled(matched || game.mismatch || selected)
            .accessibilityLabel(visible ? (tile.picture ? "Resim: " + word.turkish : word.word(language)) + (matched ? ", eşleşti" : "") : "Kapalı kart \(game.tiles.firstIndex(of: tile).map { $0 + 1 } ?? 1)")
    }
}

private struct CardCredit: Identifiable {
    let id, title, author, license, source, licenseURL: String
}
struct CardCreditsView: View {
    var body: some View {
        List {
            Text("Ders ve kart görselleri Wikimedia Commons ve Pexels’ten alınmış, yeniden kullanıma izin veren fotoğraf ve çizimlerdir. Kaynak ve lisans bilgileri aşağıdadır. Küçük önizlemeler kullanılır; resimler kesilmeden gösterilir. Fotoğraflardaki kişiler uygulamayı destekliyor anlamına gelmez.")
            ForEach(cardCredits) { credit in
                VStack(alignment: .leading, spacing: 8) {
                    Text(PictureWords.all.first(where: { $0.id == credit.id })?.turkish ?? credit.id).font(.headline)
                    Text(credit.title).font(.caption)
                    Text(credit.author).font(.caption)
                    Text(credit.license).font(.caption)
                    if let url = URL(string: credit.source) { Link("Kaynak resmi aç", destination: url) }
                    if !credit.licenseURL.isEmpty, let url = URL(string: credit.licenseURL) { Link("Lisansı oku", destination: url) }
                }
            }
        }.navigationTitle("Resim kaynakları")
    }
}
private let cardCredits: [CardCredit] = [
    CardCredit(id: "strawberry", title: "File:FraiseFruitPhoto.jpg", author: "FoeNyx , France", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:FraiseFruitPhoto.jpg", licenseURL: "http://creativecommons.org/licenses/by-sa/3.0/"),
    CardCredit(id: "orange", title: "File:Orange-Fruit-Pieces.jpg", author: "Evan-Amos", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Orange-Fruit-Pieces.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "lemon", title: "File:Lemon.jpg", author: "André Karwath aka Aka", license: "CC BY-SA 2.5", source: "https://commons.wikimedia.org/wiki/File:Lemon.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.5"),
    CardCredit(id: "pear", title: "File:Four pears.jpg", author: "Rhododendrites", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Four_pears.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "peach", title: "File:Autumn Red peaches.jpg", author: "Jack Dykinga, USDA", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Autumn_Red_peaches.jpg", licenseURL: ""),
    CardCredit(id: "apricot", title: "File:Apricots.jpg", author: "Fir0002", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Apricots.jpg", licenseURL: "http://creativecommons.org/licenses/by-sa/3.0/"),
    CardCredit(id: "plum", title: "File:Plum - fruit x1.jpg", author: "Unuplusunu", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Plum_-_fruit_x1.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "cherry", title: "File:Cherry Stella444.jpg", author: "Benjamint444 , edited by Fir0002", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Cherry_Stella444.jpg", licenseURL: "http://creativecommons.org/licenses/by-sa/3.0/"),
    CardCredit(id: "pineapple", title: "File:കൈതച്ചക്ക.jpg", author: "Suniltg at Malayalam Wikipedia", license: "CC BY 3.0", source: "https://commons.wikimedia.org/wiki/File:%E0%B4%95%E0%B5%88%E0%B4%A4%E0%B4%9A%E0%B5%8D%E0%B4%9A%E0%B4%95%E0%B5%8D%E0%B4%95.jpg", licenseURL: "https://creativecommons.org/licenses/by/3.0"),
    CardCredit(id: "watermelon", title: "File:Sliced Watermelon.jpg", author: "Harsha K R", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Sliced_Watermelon.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "melon", title: "File:Nationalist product labeling of a cantaloupe 2024.jpg", author: "Bartleby08", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:Nationalist_product_labeling_of_a_cantaloupe_2024.jpg", licenseURL: "https://creativecommons.org/licenses/by/4.0"),
    CardCredit(id: "kiwi", title: "File:A half cut kiwifruit in West Bengal, India.jpg", author: "Billjones94", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:A_half_cut_kiwifruit_in_West_Bengal,_India.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "mango", title: "File:Mangos - single and halved.jpg", author: "Ivar Leidus", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Mangos_-_single_and_halved.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "avocado", title: "File:Avocado cut into two.jpg", author: "Denis kasozi", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Avocado_cut_into_two.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "pomegranate", title: "File:Pomegranate (opened).jpg", author: "Ivar Leidus", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Pomegranate_(opened).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "mandarin", title: "File:Mandarin Oranges (Citrus Reticulata).jpg", author: "Joe Ravi", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Mandarin_Oranges_(Citrus_Reticulata).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "fig", title: "File:Fig (Ficus carica) fruit halved.jpg", author: "Ivar Leidus", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Fig_(Ficus_carica)_fruit_halved.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "coconut", title: "File:Raw and freshly cut coconut (27814).jpg", author: "Fredericknoronha", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Raw_and_freshly_cut_coconut_(27814).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "raspberry", title: "File:Raspberry - halved (Rubus idaeus).jpg", author: "Ivar Leidus", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Raspberry_-_halved_(Rubus_idaeus).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "blueberry", title: "File:Dish of blueberries.jpg", author: "Petar Milošević", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Dish_of_blueberries.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "potato", title: "File:Four Maris Piper potatoes, one halved.jpg", author: "Ben Harris", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Four_Maris_Piper_potatoes,_one_halved.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "onion", title: "File:BlueOnionCut.png", author: "Attys", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:BlueOnionCut.png", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "cucumber", title: "File:Ryerson Market cucumbers on sale.jpg", author: "Jason Zhang", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Ryerson_Market_cucumbers_on_sale.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "pepper", title: "File:Red bell pepper.jpg", author: "AntanO", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Red_bell_pepper.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "eggplant", title: "File:Aubergine-Varianten.JPG", author: "Grey Geezer", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Aubergine-Varianten.JPG", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "courgette", title: "File:Calabacín, Múnich, Alemania, 2013-03-30, DD 01.JPG", author: "Diego Delso", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Calabac%C3%ADn,_M%C3%BAnich,_Alemania,_2013-03-30,_DD_01.JPG", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "broccoli", title: "File:Fire-Tuscarora Organic Growers - Broccoli head.jpg", author: "U.S. Department of Agriculture", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Fire-Tuscarora_Organic_Growers_-_Broccoli_head.jpg", licenseURL: ""),
    CardCredit(id: "cauliflower", title: "File:Brassica oleracea var. botrytis (Coliflor).jpg", author: "Rjcastillo", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Brassica_oleracea_var._botrytis_(Coliflor).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "cabbage", title: "File:Fresh green cabbage heads.jpg", author: "CharlesPoterai", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Fresh_green_cabbage_heads.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "lettuce", title: "File:Iceberg lettuce in SB.jpg", author: "en:User:Geographer", license: "CC BY 1.0", source: "https://commons.wikimedia.org/wiki/File:Iceberg_lettuce_in_SB.jpg", licenseURL: "https://creativecommons.org/licenses/by/1.0"),
    CardCredit(id: "pumpkin", title: "File:FrenchMarketPumpkinsB.jpg", author: "Infrogmation of New Orleans", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:FrenchMarketPumpkinsB.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "window", title: "File:Window in a cafe in San Gimignano (02182)2.jpg", author: "Rhododendrites", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Window_in_a_cafe_in_San_Gimignano_(02182)2.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "sofa", title: "File:Sofa MET 1999.396.jpg", author: "John Henry Belter", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Sofa_MET_1999.396.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "lamp", title: "File:Retro desk lamp.jpg", author: "WANGYIFAN2024", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Retro_desk_lamp.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "mirror", title: "File:Mirror.jpg", author: "Cgs", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Mirror.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/"),
    CardCredit(id: "pillow", title: "File:Soft pillow on a comfortable bed.JPG", author: "PenCooper93", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Soft_pillow_on_a_comfortable_bed.JPG", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/"),
    CardCredit(id: "blanket", title: "File:Grey knitted blanket.jpg", author: "Hannah Clover", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Grey_knitted_blanket.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "wardrobe", title: "File:Empty wooden wardrobe closeup.jpg", author: "Shixart1985", license: "CC BY 2.0", source: "https://commons.wikimedia.org/wiki/File:Empty_wooden_wardrobe_closeup.jpg", licenseURL: "https://creativecommons.org/licenses/by/2.0"),
    CardCredit(id: "shelf", title: "File:Carl Keksi, Wall Shelf, c. 1937, NGA 17803.jpg", author: "Carl Keksi", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Carl_Keksi,_Wall_Shelf,_c._1937,_NGA_17803.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "carpet", title: "File:EB1911 Carpet - Fig. 4.—Persian rug using tapestry weave.jpg", author: "Anonymous Unknown author", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:EB1911_Carpet_-_Fig._4.%E2%80%94Persian_rug_using_tapestry_weave.jpg", licenseURL: ""),
    CardCredit(id: "curtain", title: "File:Gordijnen aan venster.JPG", author: "Nieuw~commonswiki", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Gordijnen_aan_venster.JPG", licenseURL: "http://creativecommons.org/licenses/by-sa/3.0/"),
    CardCredit(id: "plate", title: "File:Obama china service dinner plate 2015.jpeg", author: "The White House", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Obama_china_service_dinner_plate_2015.jpeg", licenseURL: ""),
    CardCredit(id: "bowl", title: "File:Light green ceramic bowl 1.jpg", author: "W.carter", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Light_green_ceramic_bowl_1.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "cup", title: "File:Cup of tea isolated on white background - Petr Kratochvil.jpg", author: "Petr Kratochvil", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Cup_of_tea_isolated_on_white_background_-_Petr_Kratochvil.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "glass", title: "File:Water Glass (6579974749).jpg", author: "Kurt Bauschardt", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Water_Glass_(6579974749).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "spoon", title: "File:Soup Spoon.jpg", author: "Donovan Govan.", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Soup_Spoon.jpg", licenseURL: "http://creativecommons.org/licenses/by-sa/3.0/"),
    CardCredit(id: "fork", title: "File:Assorted forks.jpg", author: "Mark A. Taff — www.MarkTaff.com", license: "CC BY-SA 3.0 us", source: "https://commons.wikimedia.org/wiki/File:Assorted_forks.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/us/deed.en"),
    CardCredit(id: "knife", title: "File:Cucina 012.jpg", author: "Kagor", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Cucina_012.jpg", licenseURL: "http://creativecommons.org/licenses/by-sa/3.0/"),
    CardCredit(id: "pan", title: "File:Pfanne (Edelstahl).jpg", author: "Suricata; crop and brightness by Soerfm", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Pfanne_(Edelstahl).jpg", licenseURL: ""),
    CardCredit(id: "pot", title: "File:All-Clad Copper Core pots.jpeg", author: "Didriks from Cambridge, MA, USA", license: "CC BY 2.0", source: "https://commons.wikimedia.org/wiki/File:All-Clad_Copper_Core_pots.jpeg", licenseURL: "https://creativecommons.org/licenses/by/2.0"),
    CardCredit(id: "fridge", title: "File:US Domestic Refrigerator - Frigidaire.jpg", author: "Infrogmation of New Orleans", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:US_Domestic_Refrigerator_-_Frigidaire.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "oven", title: "File:Grilled chicken in electric oven, Rostov-on-Don, Russia.jpg", author: "Vyacheslav Argenberg", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:Grilled_chicken_in_electric_oven,_Rostov-on-Don,_Russia.jpg", licenseURL: "https://creativecommons.org/licenses/by/4.0"),
    CardCredit(id: "kettle", title: "File:2023 Czajnik elektryczny N'OVEEN.jpg", author: "Jacek Halicki", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:2023_Czajnik_elektryczny_N%27OVEEN.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "washing-machine", title: "File:Washing machine LG.png", author: "washing", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Washing_machine_LG.png", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"),
    CardCredit(id: "vacuum", title: "File:Numatic Henry vacuum cleaner (3308986870) (cropped).jpg", author: "Tnarik Innael from London", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Numatic_Henry_vacuum_cleaner_(3308986870)_(cropped).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "broom", title: "File:Hue Vietnam Broom-in-Càn-Thành-Palace-01.jpg", author: "CEphoto, Uwe Aranas", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Hue_Vietnam_Broom-in-C%C3%A0n-Th%C3%A0nh-Palace-01.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "bucket", title: "File:Brass bucket 05.jpg", author: "Gurnoor ghuman", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Brass_bucket_05.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"),
    CardCredit(id: "soap", title: "File:Aleppo soap 01.jpg", author: "Bernard Gagnon", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Aleppo_soap_01.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "towel", title: "File:Good morning towels.jpg", author: "ProjectManhattan", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Good_morning_towels.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "toothbrush", title: "File:Toothbrush x3 20050716 002.jpg", author: "Jonas Bergsten", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Toothbrush_x3_20050716_002.jpg", licenseURL: ""),
    CardCredit(id: "toothpaste", title: "File:Vitis Dentaid toothpaste tube, Hillegersberg, Rotterdam (2021) 01.jpg", author: "Donald Trung Quoc Don (Chữ Hán: 徵國單) - Wikimedia Commons - © CC BY-SA 4.0 International . ( Want to use this image? ) Original publication 📤: -- Donald Trung 『徵國單』 ( No Fake News 💬 ) ( WikiProject Numismatics 💴) ( Articles 📚 ) 19:35, 9 August 2021 (UTC)", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Vitis_Dentaid_toothpaste_tube,_Hillegersberg,_Rotterdam_(2021)_01.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "napkin", title: "File:Napkin ring.jpg", author: "Neeta Lind", license: "CC BY 2.0", source: "https://commons.wikimedia.org/wiki/File:Napkin_ring.jpg", licenseURL: "https://creativecommons.org/licenses/by/2.0"),
    CardCredit(id: "bin", title: "File:Waste container, Herzliya.jpg", author: "דוד שי", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Waste_container,_Herzliya.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "shirt", title: "File:Camisade puño doble.jpg", author: "Incal", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Camisade_pu%C3%B1o_doble.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "trousers", title: "File:Jeans.jpg", author: "Oktaeder", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Jeans.jpg", licenseURL: ""),
    CardCredit(id: "dress", title: "File:Afternoon ensemble MET 63.212a-b CP4.jpg", author: "Lea Christiano / The Metropolitan Museum of Art", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Afternoon_ensemble_MET_63.212a-b_CP4.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "coat", title: "File:Coat, child's (AM 2017.93.11-1).jpg", author: "Unknown author Unknown author", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:Coat,_child%27s_(AM_2017.93.11-1).jpg", licenseURL: "https://creativecommons.org/licenses/by/4.0"),
    CardCredit(id: "hat", title: "File:PilgrimsHat.jpg", author: "BrittonWesley", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:PilgrimsHat.jpg", licenseURL: ""),
    CardCredit(id: "sock", title: "File:Villased sokid, STM 1998.jpg", author: "Venemaa; Petseri rajoon, Põrste küla; valmistaja: Helü, Linda; fotograaf: Tuul, Toomas", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Villased_sokid,_STM_1998.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "scarf", title: "File:Scarf, Victoria and Albert museum.jpg", author: "Robert-brook", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Scarf,_Victoria_and_Albert_museum.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "phone", title: "File:Smart phone device.jpg", author: "Bisasco baby", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:Smart_phone_device.jpg", licenseURL: "https://creativecommons.org/licenses/by/4.0/"),
    CardCredit(id: "computer", title: "File:Laptop computer.jpeg", author: "George Chernilevsky", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Laptop_computer.jpeg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"),
    CardCredit(id: "pen", title: "File:Macro Biro writing2.jpg", author: "Daniel Schwen", license: "CC BY-SA 2.5", source: "https://commons.wikimedia.org/wiki/File:Macro_Biro_writing2.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.5"),
    CardCredit(id: "pencil", title: "File:Pencils hb.jpg", author: "Original uploader was Dmgerman at en.wikipedia", license: "CC BY 3.0", source: "https://commons.wikimedia.org/wiki/File:Pencils_hb.jpg", licenseURL: "https://creativecommons.org/licenses/by/3.0"),
    CardCredit(id: "eraser", title: "File:Eraser shreddings.jpg", author: "Pixabay", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Eraser_shreddings.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "notebook", title: "File:Working on a planning session with stationery items, notebook, and colorful pencils on a wooden desk.jpg", author: "Shixart1985", license: "CC BY 2.0", source: "https://commons.wikimedia.org/wiki/File:Working_on_a_planning_session_with_stationery_items,_notebook,_and_colorful_pencils_on_a_wooden_desk.jpg", licenseURL: "https://creativecommons.org/licenses/by/2.0"),
    CardCredit(id: "scissors", title: "File:Pair of scissors with black handle, 2015-06-07.jpg", author: "Crisco 1492", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Pair_of_scissors_with_black_handle,_2015-06-07.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "wallet", title: "File:I-CLIP Slim Wallet 03.jpg", author: "www.kartenetui.info", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:I-CLIP_Slim_Wallet_03.jpg", licenseURL: "https://creativecommons.org/licenses/by/4.0"),
    CardCredit(id: "car", title: "File:VW Golf R, Berlin (1X7A3939).jpg", author: "Matti Blume", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:VW_Golf_R,_Berlin_(1X7A3939).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "train", title: "File:SNCB Desiro ML (Class AM08 08197) at Antwerp Central Station level -2 platform 22 looking towards the main hall (DSCF4782).jpg", author: "Trougnouf", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:SNCB_Desiro_ML_(Class_AM08_08197)_at_Antwerp_Central_Station_level_-2_platform_22_looking_towards_the_main_hall_(DSCF4782).jpg", licenseURL: "https://creativecommons.org/licenses/by/4.0"),
    CardCredit(id: "boat", title: "File:Rowing boat on a house roof - Fira - Santorini - Greece - 02.jpg", author: "Norbert Nagel", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Rowing_boat_on_a_house_roof_-_Fira_-_Santorini_-_Greece_-_02.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "plane", title: "File:United A320 N405UA at BOS (33787222465).jpg", author: "G B_NZ", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:United_A320_N405UA_at_BOS_(33787222465).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "road", title: "File:Road CS-240 at Coll d'Ordino (2).jpg", author: "Krzysztof Golik", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Road_CS-240_at_Coll_d%27Ordino_(2).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "bridge", title: "File:Indian River Inlet Bridge DE1.jpg", author: "Acroterion", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Indian_River_Inlet_Bridge_DE1.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "tea", title: "File:Cup of black tea.JPG", author: "AntanO", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Cup_of_black_tea.JPG", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "rice", title: "File:Thai jasmine rice uncooked periodic.jpg", author: "Seb35", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Thai_jasmine_rice_uncooked_periodic.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "pasta", title: "File:A plate of red sauce pasta.jpg", author: "Rocky Masum This work was made by Masum-al-Hasan Rocky and released under the license(s) stated below. Please feel free to use it for any purpose as long as you credit Masum-al-Hasan Rocky as author and follow the terms of the chosen license. If you use this work outside of the Wikimedia projects, I would very much like to get a note from you. Thanks!", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:A_plate_of_red_sauce_pasta.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "soup", title: "File:Asparagus soup (spargelsuppe).jpg", author: "Petar Milošević", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Asparagus_soup_(spargelsuppe).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "butter", title: "File:Švédský koláč naruby 904 (cropped).JPG", author: "Matěj Baťha", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:%C5%A0v%C3%A9dsk%C3%BD_kol%C3%A1%C4%8D_naruby_904_(cropped).JPG", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "honey", title: "File:Three French monofloral honey jars.jpg", author: "Hayden Soloviev", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:Three_French_monofloral_honey_jars.jpg", licenseURL: "https://creativecommons.org/licenses/by/4.0"),
    CardCredit(id: "salt", title: "File:Salt shaker on white background.jpg", author: "Dubravko Sorić SoraZG on Flickr", license: "CC BY 2.0", source: "https://commons.wikimedia.org/wiki/File:Salt_shaker_on_white_background.jpg", licenseURL: "https://creativecommons.org/licenses/by/2.0"),
    CardCredit(id: "sugar", title: "File:Würfelzucker -- 2018 -- 3564.jpg", author: "Dietmar Rabich", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:W%C3%BCrfelzucker_--_2018_--_3564.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "bread-roll", title: "File:Almtaler Zwieballen Mittermair Scharnstein-3374.jpg", author: "Isiwal", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Almtaler_Zwieballen_Mittermair_Scharnstein-3374.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "spring", title: "File:Spring cherry blossoms in Hagley Park.jpg", author: "Bernard Spragg. NZ from Christchurch, New Zealand", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Spring_cherry_blossoms_in_Hagley_Park.jpg", licenseURL: ""),
    CardCredit(id: "summer", title: "File:The empty beach of Sunny Beach in 2020.jpg", author: "Ivano Giambattista", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:The_empty_beach_of_Sunny_Beach_in_2020.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "autumn", title: "File:Red aspen leaves by Myrstigen 1.jpg", author: "W.carter", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Red_aspen_leaves_by_Myrstigen_1.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "winter", title: "File:New snow on young oaks in Tuntorp.jpg", author: "W.carter", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:New_snow_on_young_oaks_in_Tuntorp.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "lesson-photo-mother", title: "Mother and Son Hugging", author: "Ivan S", license: "Pexels License", source: "https://www.pexels.com/photo/mother-and-son-hugging-4624970/", licenseURL: "https://www.pexels.com/license/"),
    CardCredit(id: "lesson-photo-brother", title: "Boys Playing with Rocks", author: "Sides Imagery", license: "Pexels License", source: "https://www.pexels.com/photo/boys-playing-with-rocks-3613900/", licenseURL: "https://www.pexels.com/license/"),
    CardCredit(id: "lesson-photo-family", title: "Family Picnic (52842627487).jpg", author: "Reba Spike", license: "CC BY 2.0", source: "https://commons.wikimedia.org/wiki/File:Family_Picnic_%2852842627487%29.jpg", licenseURL: "https://creativecommons.org/licenses/by/2.0/"),
    CardCredit(id: "lesson-photo-kitchen", title: "Kitchen (Unsplash).jpg", author: "Naomi Hébert", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Kitchen_%28Unsplash%29.jpg", licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"),
    CardCredit(id: "lesson-photo-bathroom", title: "Villeroy & Boch Colani bathroom.jpg", author: "CheminduCret", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Villeroy_%26_Boch_Colani_bathroom.jpg", licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"),
    CardCredit(id: "lesson-photo-supermarket", title: "Shopping Cart Supermarket.jpg", author: "safaritravelplus", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Shopping_Cart_Supermarket.jpg", licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"),
    CardCredit(id: "lesson-photo-sunny", title: "On a sunny day.jpg", author: "Vsatinet", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:On_a_sunny_day.jpg", licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/"),
    CardCredit(id: "lesson-photo-alarm", title: "Seiko alarm clock.jpg", author: "Jon Sullivan", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Seiko_alarm_clock.jpg", licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"),
    CardCredit(id: "banana", title: "File:Banana-Sitia-Crete.jpg", author: "Wikimedia Commons contributor", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Banana-Sitia-Crete.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "milk", title: "File:Milk glass1.jpg", author: "Stefan Kühn", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Milk_glass1.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "egg", title: "File:Chicken Egg without Eggshell 5859.jpg", author: "Wikimedia Commons contributor", license: "CC BY 3.0", source: "https://commons.wikimedia.org/wiki/File:Chicken_Egg_without_Eggshell_5859.jpg", licenseURL: "https://creativecommons.org/licenses/by/3.0"),
    CardCredit(id: "cheese", title: "File:Cheese.jpg", author: "Renee Comet / National Cancer Institute", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Cheese.jpg", licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"),
    CardCredit(id: "tomato", title: "File:Red Tomato with red background.jpg", author: "Deepakfly", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Red_Tomato_with_red_background.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/"),
    CardCredit(id: "carrot", title: "File:Preparing and slicing carrots.jpg", author: "Wikimedia Commons contributor", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Preparing_and_slicing_carrots.jpg", licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "dog", title: "File:DSC09611a Search and Rescue Dog.jpg", author: "Wikimedia Commons contributor", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:DSC09611a_Search_and_Rescue_Dog,_Austrian_Red_Cross_Perchtoldsdorf,_2024-10.jpg", licenseURL: "https://creativecommons.org/licenses/by/4.0"),
    CardCredit(id: "table", title: "File:Wooden table with two chairs.jpg", author: "JesusisGreat7", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Wooden_table_with_two_chairs.jpg", licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "door", title: "File:Houten deur van een woonhuis in Guarda.jpg", author: "Agnes Monkelbaan", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Houten_deur_van_een_woonhuis_in_Guarda._20-09-2019._(actm.).jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "key", title: "File:Photo of a key.jpg", author: "Mikael Häggström", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Photo_of_a_key.jpg", licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "bed", title: "File:Gfp-bed.jpg", author: "Yinan Chen", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Gfp-bed.jpg", licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"),
    CardCredit(id: "bag", title: "File:Yellow handbag.jpg", author: "Waqar Enterprises (Wakazmi)", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Yellow_handbag.jpg", licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"),
    CardCredit(id: "shoe", title: "File:Platform shoe.jpg", author: "Bernd Ebersberger", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Platform_shoe.jpg", licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"),
    CardCredit(id: "bus", title: "File:London bus.jpg", author: "Ypsilonatshared", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:London_bus.jpg", licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "clock", title: "File:Wall Clock.JPG", author: "Ricce", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Wall_Clock.JPG", licenseURL: "https://creativecommons.org/publicdomain/mark/1.0/"),
    CardCredit(id: "adaptability", title: "File:Willow tree in the wind, Brynleaze Farm - geograph.org.uk - 2628327.jpg", author: "Robin Stott", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Willow_tree_in_the_wind,_Brynleaze_Farm_-_geograph.org.uk_-_2628327.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "advantage", title: "File:A backpack with trekking poles and shoes.jpg", author: "SGrabarczuk (WMF)", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:A_backpack_with_trekking_poles_and_shoes.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "ambiguity", title: "File:PSM V54 D328 Optical illusion of a duck or a rabbit head (cropped).png", author: "Unknown authorUnknown author", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:PSM_V54_D328_Optical_illusion_of_a_duck_or_a_rabbit_head_(cropped).png", licenseURL: ""),
    CardCredit(id: "appointment", title: "File:Desk calendar 2022 July 11 - 03-53PM.jpeg", author: "Nesnad", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:Desk_calendar_2022_July_11_-_03-53PM.jpeg", licenseURL: "https://creativecommons.org/licenses/by/4.0"),
    CardCredit(id: "assumption", title: "File:Total Blackout Cassette Roller Blind With Curtains.jpg", author: "Cirosantilli2", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Total_Blackout_Cassette_Roller_Blind_With_Curtains.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "bicycle", title: "File:Azor Oma Oklahoma R3D Violet Matt.jpg", author: "Andrej Shadura", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:Azor_Oma_Oklahoma_R3D_Violet_Matt.jpg", licenseURL: "https://creativecommons.org/licenses/by/4.0"),
    CardCredit(id: "book", title: "top view of an open book", author: "Nisha Official", license: "Pexels License", source: "https://www.pexels.com/photo/top-view-of-an-open-book-8636268/", licenseURL: "https://www.pexels.com/license/"),
    CardCredit(id: "bread", title: "File:Home made sour dough bread.jpg", author: "Tomascastelazo", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Home_made_sour_dough_bread.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "cat", title: "File:Orange cat PHOTO.jpg", author: "stefygo54", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Orange_cat_PHOTO.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "celebrate", title: "File:Italy - birthday cake with candles 5.jpg", author: "Francesca Cesa Bianchi, Milano", license: "CC BY-SA 3.0 it", source: "https://commons.wikimedia.org/wiki/File:Italy_-_birthday_cake_with_candles_5.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0/it/deed.en"),
    CardCredit(id: "chair", title: "a brown wooden chair on a white surface", author: "Ksenia Chernaya", license: "Pexels License", source: "https://www.pexels.com/photo/a-brown-wooden-chair-on-a-white-surface-11112728/", licenseURL: "https://www.pexels.com/license/"),
    CardCredit(id: "choice", title: "File:Path fork - geograph.org.uk - 8039746.jpg", author: "David Lally", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Path_fork_-_geograph.org.uk_-_8039746.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "coffee", title: "File:A small cup of coffee.JPG", author: "Julius Schorzman", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:A_small_cup_of_coffee.JPG", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "coherence", title: "File:Jigsaw puzzle solving 2.jpg", author: "kallerna", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Jigsaw_puzzle_solving_2.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "compare", title: "File:Two apples.jpg", author: "Damodar lal gurjar", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Two_apples.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "compromise", title: "File:Hermandad - friendship.jpg", author: "Rufino", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Hermandad_-_friendship.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "consequence", title: "File:Dominoes falling.jpg", author: "Kurt:S", license: "CC BY 2.0", source: "https://commons.wikimedia.org/wiki/File:Dominoes_falling.jpg", licenseURL: "https://creativecommons.org/licenses/by/2.0"),
    CardCredit(id: "contradiction", title: "File:Traffic lights showing red, amber and green in Pershore - geograph.org.uk - 4248772.jpg", author: "Jaggery", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Traffic_lights_showing_red,_amber_and_green_in_Pershore_-_geograph.org.uk_-_4248772.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "cook", title: "File:Vegetable soup 2.jpg", author: "Tiia Monto", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Vegetable_soup_2.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "cooperation", title: "File:WRJCH 2018-08-11 JM2x Semi CD (Martin Rulsch) 68.jpg", author: "Martin Rulsch, Wikimedia Commons", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:WRJCH_2018-08-11_JM2x_Semi_CD_(Martin_Rulsch)_68.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "credibility", title: "File:Stone Bridge in Prizren (by Pudelek).JPG", author: "Pudelek", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Stone_Bridge_in_Prizren_(by_Pudelek).JPG", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "eloquence", title: "File:Lecture with two speakers on stage, Quebec City.jpg", author: "Wilfredor", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Lecture_with_two_speakers_on_stage,_Quebec_City.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "evidence", title: "File:Human footprint.jpg", author: "Kritzolina", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Human_footprint.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "flower", title: "File:Pink and yellow flower vase (Unsplash).jpg", author: "NordWood Themes nordwood", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Pink_and_yellow_flower_vase_(Unsplash).jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "goal", title: "File:Scioto Grove - Archery Range Target 1.jpg", author: "Sixflashphoto", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Scioto_Grove_-_Archery_Range_Target_1.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "help", title: "black and white image of hands reaching together", author: "Gerzon Piñata", license: "Pexels License", source: "https://www.pexels.com/photo/black-and-white-image-of-hands-reaching-together-32074709/", licenseURL: "https://www.pexels.com/license/"),
    CardCredit(id: "house", title: "File:Small brick house (198196673).jpg", author: "Till Krech from Berlin, Germany", license: "CC BY 2.0", source: "https://commons.wikimedia.org/wiki/File:Small_brick_house_(198196673).jpg", licenseURL: "https://creativecommons.org/licenses/by/2.0"),
    CardCredit(id: "impartiality", title: "File:Balance scale IMGP9755.jpg", author: "Nikodem Nijaki", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Balance_scale_IMGP9755.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "incentive", title: "File:Sunlight Beginnings.jpg", author: "DINESH KARTHIK GUDE", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Sunlight_Beginnings.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "inference", title: "File:Wet Footprint on stone floor beside wet pebbles.jpg", author: "Bhavabhuthi", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Wet_Footprint_on_stone_floor_beside_wet_pebbles.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "interdependence", title: "File:Gear mechanism - geograph.org.uk - 7678364.jpg", author: "Alan Hughes", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Gear_mechanism_-_geograph.org.uk_-_7678364.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "interpretation", title: "File:Rorschach like inkblot 2.jpg", author: "G ambrus", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Rorschach_like_inkblot_2.jpg", licenseURL: ""),
    CardCredit(id: "invite", title: "File:Formal Place Setting 12 Course Dinner.jpg", author: "Hopefulromntic", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Formal_Place_Setting_12_Course_Dinner.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "journey", title: "File:Look Through The Window (101411899).jpeg", author: "Guilherme Moreira", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Look_Through_The_Window_(101411899).jpeg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "market", title: "File:Fruit Stall in Barcelona Market.jpg", author: "By en:User:Daderot.", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Fruit_Stall_in_Barcelona_Market.jpg", licenseURL: "http://creativecommons.org/licenses/by-sa/3.0/"),
    CardCredit(id: "medicine", title: "File:Pills in blister pack.jpg", author: "Unknown", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Pills_in_blister_pack.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "memory", title: "File:Luxus - Photo Album - Holzdeckel gefertigt aus über 350 Jahre altem Baum - Bild 002.jpg", author: "Lupus in Saxonia", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Luxus_-_Photo_Album_-_Holzdeckel_gefertigt_aus_%C3%BCber_350_Jahre_altem_Baum_-_Bild_002.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "negotiate", title: "File:President Barack Obama holds a round table discussion with local small business owners.jpg", author: "The White House", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:President_Barack_Obama_holds_a_round_table_discussion_with_local_small_business_owners.jpg", licenseURL: ""),
    CardCredit(id: "neighbor", title: "File:Houses in Isca Road - geograph.org.uk - 749465.jpg", author: "Robin Drayton", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Houses_in_Isca_Road_-_geograph.org.uk_-_749465.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "nuance", title: "File:CSIRO ScienceImage 1853 Fabric Swatches.jpg", author: "Textile and Fibre Technology, CSIRO", license: "CC BY 3.0", source: "https://commons.wikimedia.org/wiki/File:CSIRO_ScienceImage_1853_Fabric_Swatches.jpg", licenseURL: "https://creativecommons.org/licenses/by/3.0"),
    CardCredit(id: "obstacle", title: "File:Fallen tree blocking the path, by the Esk - geograph.org.uk - 1333466.jpg", author: "Nigel Chadwick", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Fallen_tree_blocking_the_path,_by_the_Esk_-_geograph.org.uk_-_1333466.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "paradox", title: "File:Perth Impossible Triangle.jpg", author: "Bjørn Christian Tørrissen", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Perth_Impossible_Triangle.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "perspective", title: "File:One-point perspective of the Dresser Subdivision railway.jpg", author: "PinchyCC", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:One-point_perspective_of_the_Dresser_Subdivision_railway.jpg", licenseURL: "https://creativecommons.org/licenses/by/4.0"),
    CardCredit(id: "qualify", title: "File:Abstract large painting 'no. 4.106' - in acrylic diagonal brush strokes on canvas, by Dutch artist Fons Heijnsbroek, 2006; free download art image CC0; photo in high resolutions.jpg", author: "Fons Heijnsbroek", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Abstract_large_painting_%27no._4.106%27_-_in_acrylic_diagonal_brush_strokes_on_canvas,_by_Dutch_artist_Fons_Heijnsbroek,_2006;_free_download_art_image_CC0;_photo_in_high_resolutions.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "reconciliation", title: "File:Bridge over Two Mile Bank Drain - geograph.org.uk - 1010232.jpg", author: "Simon Huguet", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Bridge_over_Two_Mile_Bank_Drain_-_geograph.org.uk_-_1010232.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "repair", title: "File:A Bicycle repair man in Alappuzha.jpg", author: "Ganesh Mohan T", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:A_Bicycle_repair_man_in_Alappuzha.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "resilience", title: "File:Plant growing on a rock face by the Claerwen Reservoir track - geograph.org.uk - 4102789.jpg", author: "Andrew Hill", license: "CC BY-SA 2.0", source: "https://commons.wikimedia.org/wiki/File:Plant_growing_on_a_rock_face_by_the_Claerwen_Reservoir_track_-_geograph.org.uk_-_4102789.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/2.0"),
    CardCredit(id: "responsibility", title: "File:Woman with watering can, Dent de Man.jpg", author: "FBilula", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Woman_with_watering_can,_Dent_de_Man.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "station", title: "File:Bykovo railway station - Platform 2 West.jpg", author: "Voltmetro", license: "CC BY 4.0", source: "https://commons.wikimedia.org/wiki/File:Bykovo_railway_station_-_Platform_2_West.jpg", licenseURL: "https://creativecommons.org/licenses/by/4.0"),
    CardCredit(id: "suitcase", title: "File:Suitcase (drawing).jpg", author: "David Ring", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Suitcase_(drawing).jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
    CardCredit(id: "sustainability", title: "File:Solar panels on house roof.jpg", author: "Gray Watson User:E090", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Solar_panels_on_house_roof.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "ticket", title: "File:TRA Local Train ticket Luodong-Yilan 20100911.jpg", author: "Solomon203", license: "CC BY 3.0", source: "https://commons.wikimedia.org/wiki/File:TRA_Local_Train_ticket_Luodong-Yilan_20100911.jpg", licenseURL: "https://creativecommons.org/licenses/by/3.0"),
    CardCredit(id: "umbrella", title: "File:A man walks through heavy rain under an umbrella in Kigali, Rwanda. Emmanuel Kwizera.jpg", author: "Emmanuelkwizera", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:A_man_walks_through_heavy_rain_under_an_umbrella_in_Kigali,_Rwanda._Emmanuel_Kwizera.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "uncertainty", title: "File:Green Timbers path in a raising fog (10170343885).jpg", author: "waferboard", license: "CC BY 2.0", source: "https://commons.wikimedia.org/wiki/File:Green_Timbers_path_in_a_raising_fog_(10170343885).jpg", licenseURL: "https://creativecommons.org/licenses/by/2.0"),
    CardCredit(id: "understatement", title: "File:Hiking Jablanica Mountain, January 2020 07.jpg", author: "Liridon", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Hiking_Jablanica_Mountain,_January_2020_07.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
    CardCredit(id: "walk", title: "woman walking in a park", author: "Israel Torres", license: "Pexels License", source: "https://www.pexels.com/photo/woman-walking-in-a-park-20094549/", licenseURL: "https://www.pexels.com/license/"),
    CardCredit(id: "water", title: "File:Bubbles in glass of water.jpg", author: "Paolo Neo", license: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Bubbles_in_glass_of_water.jpg", licenseURL: ""),
    CardCredit(id: "weigh", title: "File:Simple balance scales-02.jpg", author: "Lilly_M", license: "CC BY-SA 3.0", source: "https://commons.wikimedia.org/wiki/File:Simple_balance_scales-02.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/3.0"),
    CardCredit(id: "worry", title: "File:Thunder cloud over Gåseberg.jpg", author: "W.carter", license: "CC0", source: "https://commons.wikimedia.org/wiki/File:Thunder_cloud_over_G%C3%A5seberg.jpg", licenseURL: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
]

// Size the presentation itself; a content maxWidth cannot widen an iPad form sheet.
struct MatchingSheetSize: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.presentationSizing(MatchingPresentationSize())
        } else {
            content.presentationDetents([.large])
        }
    }
}
@available(iOS 18.0, *)
private struct MatchingPresentationSize: PresentationSizing {
    func proposedSize(for root: PresentationSizingRoot, context: PresentationSizingContext) -> ProposedViewSize {
        ProposedViewSize(width: 1100, height: 760)
    }
}

// Embedded in the lesson: completing all pairs unlocks the next counted step.
struct LessonMatchingStep: View {
    @EnvironmentObject private var store: LearningStore
    @State private var practiceSession = UUID().uuidString
    let words: [PictureWord]
    let language: LearningLanguage
    let onContinue: () -> Void
    @State private var roundIndex = 0
    private var rounds: [[PictureWord]] { LessonCards.rounds(for: words) }
    private var currentWords: [PictureWord] { rounds.isEmpty ? [] : rounds[roundIndex] }
    @State private var studying = true
    @State private var game: PictureMatch
    @StateObject private var speech = SpeechService()
    @Environment(\.lessonColor) private var accent
    let finishTitle: String
    init(words: [PictureWord], language: LearningLanguage, finishTitle: String = "Derse devam et", onContinue: @escaping () -> Void) {
        self.finishTitle = finishTitle
        self.words = words; self.language = language; self.onContinue = onContinue
        _game = State(initialValue: PictureMatch(words: LessonCards.rounds(for: words).first ?? []))
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Label("Eşleştir", systemImage: "rectangle.on.rectangle").font(.headline).foregroundStyle(accent)
            if rounds.count > 1 {
                Text("Kelime grubu \(roundIndex + 1) / \(rounds.count)").font(.subheadline).foregroundStyle(Palette.muted)
            }
            Text(studying ? "Önce bu konunun kelimelerini tanıyalım." : "Görseli veya anlamı kelimeyle eşleştir.").font(.title2.bold())
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 180), spacing: 16)], spacing: 16) {
                if studying {
                    ForEach(currentWords) { word in
                        VStack(spacing: 10) {
                            picture(word)
                            Text(word.word(language)).font(.headline)
                            Text(word.turkish).foregroundStyle(Palette.muted)
                            if word.id.hasPrefix("foundation-") { Text(word.guidance(language)).font(.footnote).foregroundStyle(Palette.muted) }
                            Button("Dinle") { speech.speak(word.word(language), language: language) }
                        }.padding(16).frame(maxWidth: .infinity).background(.white, in: RoundedRectangle(cornerRadius: 20))
                    }
                } else {
                    ForEach(game.tiles) { tile in
                        if let word = currentWords.first(where: { $0.id == tile.concept }) {
                            Button {
                                let match = game.choose(tile.id)
                                store.recordMatch(game, match: match, words: currentWords, language: language, independent: true, session: practiceSession)
                                if !tile.picture { speech.speak(word.word(language), language: language) }
                                else if match != nil && !speech.isPlaying { FeedbackSound.shared.play(game.complete ? .complete : .correct) }
                            } label: {
                                Group {
                                    if tile.picture { picture(word) }
                                    else { Text(word.word(language)).font(.headline).multilineTextAlignment(.center).frame(height: 130) }
                                }.padding(14).frame(maxWidth: .infinity)
                                    .background(game.matched.contains(word.id) ? accent.opacity(0.15) : .white, in: RoundedRectangle(cornerRadius: 20))
                                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(game.selected.contains(tile.id) ? (game.mismatch ? .orange : accent) : .clear, lineWidth: 3))
                            }.buttonStyle(.plain)
                                .disabled(game.matched.contains(word.id) || game.mismatch)
                                .accessibilityLabel(tile.picture ? "Resim: " + word.turkish : word.word(language))
                                .accessibilityValue(game.matched.contains(word.id) ? "Eşleşti" : "")
                        }
                    }
                }
            }
            if studying {
                Button("Hazırım, eşleştirelim") { speech.stop(); studying = false }.buttonStyle(PrimaryButton())
            } else {
                Text("\(game.matched.count) / \(currentWords.count) çift").monospacedDigit()
                if game.mismatch {
                    Text("Bu ikisi eş değil. Tekrar deneyelim.").accessibilityAddTraits(.updatesFrequently)
                }
                if game.complete {
                    Label("Hepsini eşleştirdin!", systemImage: "checkmark.circle.fill").foregroundStyle(accent)
                    Button(roundIndex + 1 < rounds.count ? "Sonraki kelimeler" : finishTitle) {
                        speech.stop()
                        if roundIndex + 1 < rounds.count {
                            roundIndex += 1
                            game = PictureMatch(words: rounds[roundIndex])
                            studying = true
                        } else { onContinue() }
                    }.buttonStyle(PrimaryButton())
                }
            }
        }.onDisappear { speech.stop() }
            .task(id: game.mismatch) {
                guard game.mismatch else { return }
                do { try await Task.sleep(for: .milliseconds(800)) } catch { return }
                guard !Task.isCancelled else { return }
                game.retry()
            }
    }
    @ViewBuilder private func picture(_ word: PictureWord) -> some View {
        VocabularyFace(word: word, height: 130).accessibilityHidden(true)
    }
}
