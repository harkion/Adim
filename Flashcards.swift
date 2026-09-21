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
    @EnvironmentObject private var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    @State private var round: [PictureWord]?
    @State private var hidden = false
    @State private var difficulty: RoundDifficulty = .easy
    @AppStorage("pictureCardPractice") private var practice = ""
    @StateObject private var speech = SpeechService()
    private var level: CEFR { lessonLevel ?? store.level }
    private var language: LearningLanguage { lessonLanguage ?? store.language }
    private var deck: [PictureWord] { PictureWords.deck(level) }
    private var ready: [PictureWord] { deck.filter { CardArtwork.image($0) != nil } }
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
                    Text("Resmi ve ona ait kelimeyi seç. Yanlış eşleşmede yeniden deneyebilirsin; süre ve can sınırı yok.")
                    Toggle("Kartları kapat · hafızamı deneyeyim", isOn: $hidden)
                    Text(hidden ? "Kartları çevirerek resim ve kelime çiftini bul." : "Önce açık kartlarla anlamı öğrenelim.").font(.subheadline).foregroundStyle(Palette.muted)
                    Picker("Zorluk", selection: $difficulty) {
                        ForEach(RoundDifficulty.allCases) { level in
                            Text(level.title).tag(level)
                        }
                    }.pickerStyle(.segmented)
                    Button("Eşleştirmeye başla") { startRound() }.buttonStyle(PrimaryButton())
                    Text("Kelime kartları · \(deck.count)").font(.title2.bold())
                    Text("Resimler çevrim dışı kullanılabilir. Kelimeler iki dilde aynı resmi kullanır. Seviyeler pratik gruplarıdır; tam CEFR kursu değildir.").font(.footnote).foregroundStyle(Palette.muted)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 16)], spacing: 16) {
                        ForEach(deck) { word in
                            VStack(alignment: .leading, spacing: 12) {
                                if let image = CardArtwork.image(word) {
                                    Image(uiImage: image).resizable().scaledToFit().frame(height: 170).frame(maxWidth: .infinity).accessibilityHidden(true)
                                } else { Text("Resim hazırlanıyor").font(.caption).foregroundStyle(Palette.muted) }
                                Text(word.word(language)).font(.title3.bold())
                                Text(word.turkish).foregroundStyle(Palette.muted)
                                Text(word.cue).font(.subheadline)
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
                        PictureMatchView(words: round, language: language, level: level, hidden: hidden)
                            .contentMargins(.bottom, 0, for: .scrollContent)
                            .modifier(MatchingSheetSize())
                    }
                }
                .onChange(of: level) { _, _ in speech.stop(); round = nil }
                .onChange(of: language) { _, _ in speech.stop(); round = nil }
                .onDisappear { speech.stop() }
        }
    }
    private func startRound() {
        speech.stop()
        // Prioritize concepts not yet matched, randomize within both groups.
        let unseen = playable.filter { !remembered.contains(language.rawValue + ":" + $0.id) }.shuffled()
        let seen = playable.filter { remembered.contains(language.rawValue + ":" + $0.id) }.shuffled()
        round = Array((unseen + seen).prefix(difficulty.pairCount))
    }
}

private enum CardArtwork {
    static func image(_ word: PictureWord) -> UIImage? {
        UIImage(named: word.imageName)
    }
}

struct PictureMatchView: View {
    let words: [PictureWord]
    let language: LearningLanguage
    let level: CEFR
    let hidden: Bool
    @State private var game: PictureMatch
    @State private var feedback = "Önce bir kart seç. Sonra eşini bul."
    @State private var hint = false
    @StateObject private var speech = SpeechService()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled") private var animations = true
    @AppStorage("pictureCardPractice") private var practice = ""
    init(words: [PictureWord], language: LearningLanguage, level: CEFR, hidden: Bool) {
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
                        Button("Kartlara dön") { dismiss() }.buttonStyle(PrimaryButton())
                    } else {
                        Text(feedback).font(.headline).frame(maxWidth: .infinity, alignment: .leading).accessibilityAddTraits(.updatesFrequently)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: geometry.size.width >= 650 && words.count >= 8 ? 4 : geometry.size.width >= 1000 && words.count == 5 ? 5 : geometry.size.width >= 650 ? 3 : 2), spacing: 16) {
                            ForEach(game.tiles) { tile in
                                if let word = words.first(where: { $0.id == tile.concept }) { tileButton(tile, word: word) }
                            }
                        }
                        Toggle("Türkçe ipuçlarını göster", isOn: $hint)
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
                    feedback = "Resmi ve kelimeyi yeniden seç."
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
                if let match {
                    var saved = Set(practice.split(separator: "|").map(String.init)); saved.insert(language.rawValue + ":" + match); practice = saved.sorted().joined(separator: "|")
                    feedback = "Doğru! \(word.word(language)) · \(word.turkish)"
                    speech.stop(); FeedbackSound.shared.play(game.complete ? .complete : .correct)
                } else if game.mismatch { feedback = "Bu ikisi eş değil. Tekrar deneyelim." }
                else { feedback = "Şimdi bu kartın eşini seç." }
            }
            if !tile.picture && !game.matched.contains(word.id) { speech.speak(word.word(language), language: language) }
        } label: {
            VStack(spacing: 8) {
                if visible {
                    if tile.picture, let image = CardArtwork.image(word) { Image(uiImage: image).resizable().scaledToFit().frame(height: 140).accessibilityHidden(true) }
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
    CardCredit(id: "tomato", title: "File:Organic home-grown tomatoes - unripe to ripe.jpg", author: "Wikimedia Commons contributor", license: "CC BY-SA 4.0", source: "https://commons.wikimedia.org/wiki/File:Organic_home-grown_tomatoes_-_unripe_to_ripe.jpg", licenseURL: "https://creativecommons.org/licenses/by-sa/4.0"),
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
    let words: [PictureWord]
    let language: LearningLanguage
    let onContinue: () -> Void
    @State private var studying = true
    @State private var game: PictureMatch
    @StateObject private var speech = SpeechService()
    @Environment(\.lessonColor) private var accent
    init(words: [PictureWord], language: LearningLanguage, onContinue: @escaping () -> Void) {
        self.words = words; self.language = language; self.onContinue = onContinue
        _game = State(initialValue: PictureMatch(words: words))
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Label("Eşleştir", systemImage: "rectangle.on.rectangle").font(.headline).foregroundStyle(accent)
            Text(studying ? "Önce bu konunun kelimelerini tanıyalım." : "Resmi ve kelimeyi eşleştir.").font(.title2.bold())
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 180), spacing: 16)], spacing: 16) {
                if studying {
                    ForEach(words) { word in
                        VStack(spacing: 10) {
                            picture(word)
                            Text(word.word(language)).font(.headline)
                            Text(word.turkish).foregroundStyle(Palette.muted)
                            Button("Dinle") { speech.speak(word.word(language), language: language) }
                        }.padding(16).frame(maxWidth: .infinity).background(.white, in: RoundedRectangle(cornerRadius: 20))
                    }
                } else {
                    ForEach(game.tiles) { tile in
                        if let word = words.first(where: { $0.id == tile.concept }) {
                            Button {
                                speech.stop()
                                if game.choose(tile.id) != nil { FeedbackSound.shared.play(game.complete ? .complete : .correct) }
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
                Text("\(game.matched.count) / \(words.count) çift").monospacedDigit()
                if game.mismatch {
                    Text("Bu ikisi eş değil. Tekrar deneyelim.").accessibilityAddTraits(.updatesFrequently)
                }
                if game.complete {
                    Label("Hepsini eşleştirdin!", systemImage: "checkmark.circle.fill").foregroundStyle(accent)
                    Button("Derse devam et") { speech.stop(); onContinue() }.buttonStyle(PrimaryButton())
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
        if let image = UIImage(named: word.imageName) {
            Image(uiImage: image).resizable().scaledToFit().frame(height: 130).accessibilityHidden(true)
        }
    }
}
