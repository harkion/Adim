import Foundation

/// Stable semantic groups. IDs are independent of presentation order and lesson completion.
struct TopicUnit: Identifiable {
    let id: String
    let title: String
    let language: LearningLanguage
    let level: CEFR
    let lessons: [Lesson]
    private static let groups: [(String, String, [String])] = [
        ("introductions", "Tanışalım", ["0", "unit-introductions", "foundation-greetings", "foundation-greetings-more", "foundation-people", "foundation-together", "foundation-being", "foundation-grammar-pronouns", "foundation-personal-details", "foundation-contact-details"]),
        ("needs", "İstekler ve iletişim", ["foundation-having", "foundation-requests", "foundation-grammar-requests", "foundation-communication-1", "foundation-communication-2", "foundation-communication-3"]),
        ("daily", "Günlük işler", ["foundation-actions-learning", "foundation-actions-day", "foundation-verbs-1", "foundation-verbs-2", "foundation-verbs-3", "foundation-verbs-4", "foundation-verbs-5", "foundation-daily-actions-1", "foundation-daily-actions-2", "foundation-daily-actions-3", "foundation-daily-actions-4", "a1-routine"]),
        ("family", "Aile ve yakınlarımız", ["foundation-family-1", "foundation-family-2", "foundation-family-children", "foundation-family-adults", "foundation-people-everyday", "a1-family"]),
        ("home", "Evde yaşam", ["foundation-places", "foundation-home-spaces", "foundation-verbs-7", "a1-home", "a1-household-1", "a1-household-2", "a1-household-3", "a1-household-4"]),
        ("food", "Yemek ve alışveriş", ["foundation-actions-food", "foundation-meals-basic", "1", "unit-cafe-order", "foundation-verbs-8", "foundation-shopping-basics", "a1-shopping", "a1-produce-1", "a1-produce-2", "a1-everyday-2"]),
        ("descriptions", "Çevremizi anlatalım", ["foundation-description-1", "foundation-description-2", "foundation-description-3", "foundation-description-4", "foundation-describe-1", "foundation-colours-neutral", "foundation-feelings-1", "foundation-feelings-2", "foundation-nature-basics", "a1-everyday-1", "a1-everyday-5", "a1-weather"]),
        ("time", "Zaman ve alışkanlıklar", ["foundation-time-1", "foundation-time-2", "foundation-time-3", "foundation-time-4", "foundation-time-5", "foundation-day-parts", "foundation-time-basics", "foundation-frequency-1", "foundation-frequency-2", "foundation-grammar-time", "a1-time", "a1-calendar-1", "a1-calendar-2", "a1-calendar-3"]),
        ("numbers", "Sayılar ve miktarlar", ["foundation-nouns-2", "foundation-numbers-order", "a1-numbers-1", "a1-numbers-2", "a1-numbers-3", "a1-numbers-4", "a1-numbers-5", "a1-maths-1", "a1-maths-2", "foundation-grammar-comparison"]),
        ("places", "Mahalle ve yolculuk", ["foundation-location", "foundation-location-2", "foundation-location-3", "foundation-grammar-position", "foundation-nouns-1", "foundation-places-basic", "foundation-places-details", "foundation-verbs-6", "foundation-transport-actions", "2", "a1-directions", "a1-everyday-3"]),
        ("health", "Vücut ve sağlık", ["foundation-body-face", "foundation-body-more", "foundation-health-basic", "foundation-health-places", "foundation-health-appointments"]),
        ("school-work", "Okul ve iş", ["foundation-school-basics", "foundation-work-basics", "a1-everyday-4"]),
        ("sentences", "Cümleleri geliştirelim", ["foundation-grammar-articles", "foundation-grammar-questions", "foundation-questions-more", "foundation-grammar-demonstratives", "foundation-grammar-negative", "foundation-grammar-links", "foundation-links-basic", "foundation-links-time", "foundation-grammar-future", "foundation-grammar-extra-pronouns", "foundation-grammar-final"]),
        ("clothes", "Giyim alışverişi", ["foundation-clothes-pick", "foundation-clothes-try", "foundation-clothes-decide"]),
        ("rail", "Trenle yolculuk", ["foundation-rail-ticket", "foundation-rail-board", "foundation-rail-ride"]),
        ("orchids", "Hava ve bahçe", ["foundation-garden-weather", "foundation-garden-pot", "foundation-garden-care"]),
        ("housing", "Ev ve tamirat", ["foundation-housing-entry", "foundation-housing-leak", "foundation-housing-help"]),
        ("post", "Postane ve kargo", ["foundation-post-letter", "foundation-post-send", "foundation-post-delivery"]),
        ("dining", "Restoranda", ["foundation-dining-arrive", "foundation-dining-order", "foundation-dining-end"]),
        ("booking", "Randevu planlama", ["foundation-booking-call", "foundation-booking-change", "foundation-booking-arrival"]),
        ("neighbourhood", "Komşularla sohbet", ["foundation-neighbour-door", "foundation-neighbour-tea", "foundation-neighbour-garden"]),
        ("lost", "Kayıp eşya", ["foundation-lost-1", "foundation-lost-2", "foundation-lost-3"]),
        ("returns", "Ürün iadesi", ["foundation-returns-1", "foundation-returns-2", "foundation-returns-3"]),
        ("municipal", "Belediye ve formlar", ["foundation-municipal-1", "foundation-municipal-2", "foundation-municipal-3"]),
        ("payment", "Kartla ödeme", ["foundation-payment-1", "foundation-payment-2", "foundation-payment-3"]),
        ("digital", "Telefonda günlük işler", ["foundation-digital-1", "foundation-digital-2", "foundation-digital-3"]),
        ("hotel", "Otelde", ["foundation-hotel-1", "foundation-hotel-2", "foundation-hotel-3"]),
        ("airport", "Havalimanında", ["foundation-airport-1", "foundation-airport-2", "foundation-airport-3"]),
        ("library", "Kütüphanede", ["foundation-library-1", "foundation-library-2", "foundation-library-3"]),
        ("recycle", "Atık ayrıştırma", ["foundation-recycle-1", "foundation-recycle-2", "foundation-recycle-3"]),
        ("haircut", "Kuaförde", ["foundation-haircut-1", "foundation-haircut-2", "foundation-haircut-3"]),
        ("museum", "Müzede", ["foundation-museum-1", "foundation-museum-2", "foundation-museum-3"]),
        ("picnic", "Piknik hazırlığı", ["foundation-picnic-1", "foundation-picnic-2", "foundation-picnic-3"]),
        ("cycle", "Bisikletçide", ["foundation-cycle-1", "foundation-cycle-2", "foundation-cycle-3"]),
        ("florist", "Çiçekçide", ["foundation-florist-1", "foundation-florist-2", "foundation-florist-3"]),
        ("bakery", "Fırında", ["foundation-bakery-1", "foundation-bakery-2", "foundation-bakery-3"]),
        ("weigh", "Pazarda tartıyla alışveriş", ["foundation-weigh-1", "foundation-weigh-2", "foundation-weigh-3"]),
        ("tram", "Otobüs ve tramvay", ["foundation-tram-1", "foundation-tram-2", "foundation-tram-3"]),
        ("pickup", "Eczaneden teslim alma", ["foundation-pickup-1", "foundation-pickup-2", "foundation-pickup-3"]),
        ("optics", "Gözlükçüde", ["foundation-optics-1", "foundation-optics-2", "foundation-optics-3"]),
        ("laundry", "Çamaşırhanede", ["foundation-laundry-1", "foundation-laundry-2", "foundation-laundry-3"]),
        ("vet", "Veterinerde Misket", ["foundation-vet-1", "foundation-vet-2", "foundation-vet-3"]),
        ("cinema", "Sinemada", ["foundation-cinema-1", "foundation-cinema-2", "foundation-cinema-3"]),
        ("party", "Doğum günü daveti", ["foundation-party-1", "foundation-party-2", "foundation-party-3"]),
        ("pool", "Yüzme havuzunda", ["foundation-pool-1", "foundation-pool-2", "foundation-pool-3"]),
        ("patterns", "Cümle atölyesi", ["foundation-patterns-1", "foundation-patterns-2", "foundation-patterns-3", "foundation-patterns-4", "foundation-patterns-5"]),
    ]
    static func make(_ lessons: [Lesson]) -> [TopicUnit] {
        LearningLanguage.allCases.flatMap { language in
            CEFR.allCases.flatMap { level -> [TopicUnit] in
                let pool = lessons.filter { $0.language == language && $0.level == level }
                var used = Set<String>()
                var result: [TopicUnit] = []
                if level == .a1 {
                    for (key, title, suffixes) in groups {
                        let practice = A1Foundations.practiceGroups.filter { $0.id.hasPrefix("extra-" + key + "-") }
                        let members = (suffixes + practice.map { "foundation-" + $0.id }).compactMap { suffix in pool.first { $0.id == language.rawValue + "-" + suffix } }
                        guard !members.isEmpty else { continue }
                        used.formUnion(members.map(\.id))
                        result.append(TopicUnit(id: "\(language.rawValue):\(level.rawValue):\(key)", title: title, language: language, level: level, lessons: members))
                    }
                }
                // Advanced lessons each teach a specific topic. Keep those topics intact.
                for lesson in pool where !used.contains(lesson.id) {
                    result.append(TopicUnit(id: "topic:" + lesson.id, title: lesson.title, language: language, level: level, lessons: [lesson]))
                }
                return result
            }
        }
    }
}

struct TopicProgress: Codable {
    var grandfathered: Set<String> = []
    var passed: [String: Date] = [:]
    static func migrating(progress: ProgressRecord, history: PracticeHistory, units: [TopicUnit]) -> TopicProgress {
        let historyIDs = Set(history.items.values.compactMap(\.lessonID))
        let skillIDs = progress.skills.values.flatMap { $0 }
        let started = units.filter { unit in unit.lessons.contains { lesson in
            progress.completed.contains(lesson.id) || historyIDs.contains(lesson.id) || skillIDs.contains { $0.hasPrefix(lesson.id + ":") }
        } }.map(\.id)
        return TopicProgress(grandfathered: Set(started))
    }
    func isOpen(_ unit: TopicUnit, among units: [TopicUnit]) -> Bool {
        if grandfathered.contains(unit.id) || passed[unit.id] != nil { return true }
        let course = units.filter { $0.language == unit.language && $0.level == unit.level }
        guard let index = course.firstIndex(where: { $0.id == unit.id }) else { return false }
        return index == 0 || passed[course[index - 1].id] != nil
    }
}

struct TopicRecap {
    struct Question { let lesson: Lesson; let phrase: Phrase; let skill: ExerciseKind }
    let session: String
    let unitID: String
    let questions: [Question]
    var index = 0
    var assisted = false
    var substituted = false
    private(set) var scores: [Bool] = []
    var question: Question? { questions.indices.contains(index) ? questions[index] : nil }
    var submitted: Bool { scores.count > index }
    var finished: Bool { index >= questions.count }
    var independentCount: Int { scores.filter { $0 }.count }
    var passed: Bool { finished && questions.count == 6 && independentCount >= 5 }
    init(unit: TopicUnit, session: String = UUID().uuidString) {
        self.session = session
        self.unitID = unit.id
        let pool = unit.lessons.flatMap { lesson in lesson.phrases.map { (lesson, $0) } }
        // Rotate within one stable session. Six spaced lessons give every lesson a turn across attempts.
        let rotation = session.utf8.reduce(0) { ($0 * 31 + Int($1)) % 1000003 }
        let lessons = unit.lessons.filter { !$0.phrases.isEmpty }
        questions = pool.isEmpty ? [] : (0..<6).map { n in
            var pair = pool[n * pool.count / 6]
            if lessons.count >= 6 {
                let lesson = lessons[(rotation + n * lessons.count / 6) % lessons.count]
                pair = (lesson, lesson.phrases[(rotation / lessons.count + n) % lesson.phrases.count])
            }
            return Question(lesson: pair.0, phrase: pair.1, skill: [.reading, .listening, .writing][n % 3])
        }
    }
    mutating func submit(correct: Bool) {
        guard !finished, !submitted else { return }
        scores.append(correct && !assisted)
    }
    mutating func advance() {
        guard submitted else { return }
        index += 1; assisted = false; substituted = false
    }
}

enum OrchidStage {
    static let days = [0, 3, 7, 14, 21, 30]
    static let titles = ["Küçük yapraklar", "Büyüyen yapraklar", "Çiçek sapı", "Tomurcuklar", "İlk çiçek", "Çiçek açan orkide"]
    static func forDays(_ count: Int) -> Int { days.lastIndex(where: { count >= $0 }) ?? 0 }
}

struct AchievementAward: Codable { let date: Date? }
struct MotivationRecord: Codable {
    var awards: [String: AchievementAward] = [:]
    var spokenWords: [String: Int]?
    var lastSpeechEvent: [String: String]?
    /// Nil dates represent supported historical milestones with no known event time.
    mutating func award(_ id: String, date: Date?) {
        guard awards[id] == nil else { return }
        awards[id] = AchievementAward(date: date)
    }
}

private let storyScripts = """
#introductions|İlk merhaba|hello,name,here
Katya|Hallo! Mijn naam is Katya.|Hello! My name is Katya.|Merhaba! Benim adım Katya.
John|Hallo, Katya. Ik ben John. Woon je hier?|Hello, Katya. I am John. Do you live here?|Merhaba Katya. Ben John. Burada mı oturuyorsun?
Katya|Ja. En jij?|Yes. And you?|Evet. Ya sen?
?Katya burada mı oturuyor?|Evet ✓|Hayır
!John|Ik woon hier ook.|I live here too.|Ben de burada oturuyorum.
Katya|Kijk, daar is Filiz!|Look, there is Filiz!|Bak, Filiz orada!
Filiz|Goedemorgen, buren!|Good morning, neighbours!|Günaydın komşular!
#needs|Küçük bir rica|can,please,question
John|Filiz, mag ik iets vragen?|Filiz, may I ask a question?|Filiz, bir şey sorabilir miyim?
Filiz|Ja, natuurlijk. Wat heb je nodig?|Yes, of course. What do you need?|Tabii. Neye ihtiyacın var?
John|Mijn tas is zwaar. Kun je me helpen?|My bag is heavy. Can you help me?|Çantam ağır. Bana yardım eder misin?
?John neden yardım istiyor?|Yolu bilmiyor|Çantası ağır ✓|Anahtarı yok
!Filiz|Geef me de tas, alsjeblieft.|Give me the bag, please.|Çantayı bana verir misin lütfen?
Filiz|Wat zit erin?|What is inside?|İçinde ne var?
John|Mijn boeken. En Misket!|My books. And Misket!|Kitaplarım. Bir de Misket!
#daily|Sessiz bir sabah|read,sleep,play
Katya|Wil je spelen, John?|Do you want to play, John?|Oyun oynamak ister misin John?
John|Straks. Ik lees nu een boek.|Later. I am reading a book now.|Sonra. Şimdi kitap okuyorum.
Katya|En Misket?|And Misket?|Peki ya Misket?
?John şu an ne yapıyor?|Yüzüyor|Uyuyor|Kitap okuyor ✓
!John|Misket slaapt nog.|Misket is still sleeping.|Misket hâlâ uyuyor.
Katya|Waar dan?|Where?|Nerede?
John|Op mijn boek!|On my book!|Kitabımın üstünde!
#family|Fotoğraftaki bebek|sister,grandmother,baby
Filiz|Wie is dat op de foto?|Who is that in the photo?|Fotoğraftaki kim?
Katya|Mijn oma. En dit is mijn zus.|My grandmother. And this is my sister.|Büyükannem. Bu da kız kardeşim.
Filiz|Is die baby je broer?|Is that baby your brother?|Şu bebek erkek kardeşin mi?
Katya|Nee, dat ben ik!|No, that is me!|Hayır, o benim!
?Fotoğraftaki bebek kim?|Katya ✓|Katya’nın kardeşi|Filiz
!Filiz|Je hebt dezelfde ogen.|You have the same eyes.|Gözleriniz aynı.
Katya|En dezelfde glimlach!|And the same smile!|Gülüşümüz de!
#home|Bahçede kahvaltı|kitchen,garden,table
John|Is het ontbijt in de keuken?|Is breakfast in the kitchen?|Kahvaltı mutfakta mı?
Filiz|Nee, vandaag eten we in de tuin.|No, today we are eating in the garden.|Hayır, bugün bahçede yiyoruz.
John|Waar is de tafel?|Where is the table?|Masa nerede?
?Bugün kahvaltı nerede?|Mutfakta|Bahçede ✓|Yatak odasında
!Filiz|De tafel staat bij de deur.|The table is by the door.|Masa kapının yanında.
John|Ik zie maar één stoel.|I can only see one chair.|Sadece bir sandalye görüyorum.
Filiz|En Misket zit erop!|And Misket is sitting on it!|Onda da Misket oturuyor!
#food|İki fincan|tea,sugar,without
Katya|Wil je thee, John?|Would you like tea, John?|Çay ister misin John?
John|Ja, zonder suiker, graag.|Yes, without sugar, please.|Evet, şekersiz lütfen.
Katya|En jij, Filiz?|And you, Filiz?|Ya sen Filiz?
?John çayını nasıl istiyor?|Şekerli|Sütsüz|Şekersiz ✓
!Filiz|Voor mij ook zonder suiker.|No sugar for me either.|Benimki de şekersiz olsun.
Katya|Twee kopjes thee. En de suiker?|Two cups of tea. And the sugar?|İki fincan çay. Peki ya şeker?
Filiz|Voor de taart!|For the cake!|Kek için!
#descriptions|Hangi kutu?|red,small,blue
Filiz|Mijn cadeau zit in een kleine doos.|My present is in a small box.|Hediyem küçük bir kutuda.
John|In de rode doos?|In the red box?|Kırmızı kutuda mı?
Filiz|Nee, in de blauwe.|No, in the blue one.|Hayır, mavi olanda.
?Hediye hangi kutuda?|Küçük mavi kutuda ✓|Büyük kırmızı kutuda|Küçük kırmızı kutuda
!John|De rode doos is leeg.|The red box is empty.|Kırmızı kutu boş.
Filiz|Kijk nog eens!|Look again!|Bir daha bak!
John|O, een klein kaartje!|Oh, a little card!|Aa, küçük bir kart!
#time|Bugün mü, yarın mı?|today,birthday,morning
John|Gefeliciteerd, Katya!|Happy birthday, Katya!|Doğum günün kutlu olsun Katya!
Katya|Vandaag? Mijn verjaardag is morgen!|Today? My birthday is tomorrow!|Bugün mü? Doğum günüm yarın!
John|O, ik ben te vroeg.|Oh, I am early.|Aa, erken gelmişim.
?Katya’nın doğum günü ne zaman?|Bugün|Yarın ✓|Dün
!Katya|Kom morgen in de ochtend.|Come tomorrow morning.|Yarın sabah gel.
John|En de taart?|And the cake?|Peki ya pasta?
Katya|Die eten we vandaag!|We can eat that today!|Onu bugün yiyebiliriz!
#numbers|Üç elma|number-1,number-2,number-3
Katya|Ik heb drie appels.|I have three apples.|Üç elmam var.
John|Eén voor jou en één voor mij.|One for you and one for me.|Biri sana, biri bana.
Katya|Dat zijn er twee.|That makes two.|İki etti.
?Başlangıçta kaç elma var?|Bir|İki|Üç ✓
!John|Voor wie is de derde appel?|Who is the third apple for?|Üçüncü elma kimin için?
Filiz|Voor mij, hoop ik!|For me, I hope!|Umarım benim içindir!
Katya|Precies!|Exactly!|Aynen öyle!
#places|Yanlış dükkân|supermarket,school,street
John|Waar is de supermarkt?|Where is the supermarket?|Süpermarket nerede?
Filiz|In deze straat, naast de school.|In this street, next to the school.|Bu sokakta, okulun yanında.
John|Is het die winkel daar?|Is it that shop over there?|Şuradaki dükkân mı?
?Market neyin yanında?|Okulun ✓|Evin|Hastanenin
!Filiz|Nee, dat is de bakker.|No, that is the bakery.|Hayır, orası fırın.
John|Dan koop ik eerst brood!|Then I will buy bread first!|O zaman önce ekmek alayım!
#health|Doğru randevu|tooth,dentist,appointment
Filiz|Heb je pijn, John?|Are you in pain, John?|Bir yerin mi ağrıyor John?
John|Ja, mijn tand doet pijn.|Yes, my tooth hurts.|Evet, dişim ağrıyor.
Filiz|Heb je al een afspraak?|Do you have an appointment yet?|Randevu aldın mı?
?John’un neresi ağrıyor?|Kulağı|Dişi ✓|Ayağı
!John|Ik ga naar de tandarts.|I am going to the dentist.|Dişçiye gidiyorum.
Filiz|Wanneer?|When?|Ne zaman?
John|Om tien uur. Dat is over vijf minuten!|At ten. That is in five minutes!|Saat onda. Yani beş dakika sonra!
#school-work|Kalem nerede?|homework,pen,notebook
Katya|Ik wil mijn huiswerk maken.|I want to do my homework.|Ödevimi yapmak istiyorum.
John|Hier is je schrift.|Here is your notebook.|İşte defterin.
Katya|Dank je. Waar is mijn pen?|Thank you. Where is my pen?|Teşekkürler. Kalemim nerede?
?Katya ne arıyor?|Bilgisayarını|Defterini|Kalemini ✓
!John|Kijk achter je oor.|Look behind your ear.|Kulağının arkasına bak.
Katya|O! Daar is hij!|Oh! There it is!|Aa! İşte burada!
#sentences|Çay mı kahve mi?|or,with,and
Filiz|Thee of koffie, Katya?|Tea or coffee, Katya?|Çay mı, kahve mi Katya?
Katya|Koffie met melk, graag.|Coffee with milk, please.|Sütlü kahve lütfen.
Filiz|En jij, John?|And you, John?|Ya sen John?
?Katya ne istedi?|Sütlü kahve ✓|Sade kahve|Çay
!John|Ik wil thee en een koekje.|I want tea and a biscuit.|Çay ve bir bisküvi istiyorum.
Katya|En ik wil ook een koekje!|And I want a biscuit too!|Ben de bir bisküvi istiyorum!
#clothes|Katya’nın kazağı|jumper,fitting-room,tight,larger
Katya|Ik zoek een trui.|I am looking for a sweater.|Bir kazak arıyorum.
Filiz|Welke maat heb je?|What size are you?|Kaç beden giyiyorsunuz?
Katya|Ik draag maat M.|I wear size M.|M beden giyiyorum.
Katya|Mag ik deze trui passen?|Can I try on this sweater?|Bu kazağı deneyebilir miyim?
Filiz|Ja, de paskamer is hier.|Yes, the fitting room is here.|Evet, deneme kabini burada.
?Katya ne denemek istiyor?|Kazak ✓|Elbise|Gömlek
!Katya|Deze trui is te strak.|This sweater is too tight.|Bu kazak çok dar.
Katya|Heeft u een grotere maat?|Do you have a larger size?|Daha büyük bedeni var mı?
Filiz|Ja, hier is maat L.|Yes, here is size L.|Evet, işte L beden.
Katya|Deze trui is comfortabel. Ik neem deze.|This sweater is comfortable. I will take this one.|Bu kazak rahat. Bunu alacağım.
#rail|John’un treni|counter,one-way,delay,change-trains
John|Waar is het loket?|Where is the ticket counter?|Bilet gişesi nerede?
Katya|Daar, naast de winkel.|There, next to the shop.|Şurada, dükkânın yanında.
John|Een enkeltje naar Utrecht, alstublieft.|A single ticket to Utrecht, please.|Utrecht’e tek yön bilet lütfen.
Katya|Ik ga ook naar Utrecht.|I am going to Utrecht too.|Ben de Utrecht’e gidiyorum.
?John gidiş dönüş bileti istiyor.|Yanlış ✓|Doğru
!Katya|De trein heeft tien minuten vertraging.|The train is ten minutes late.|Tren on dakika gecikti.
John|Moet ik overstappen?|Do I need to change trains?|Aktarma yapmam gerekiyor mu?
Katya|Nee, deze trein gaat naar Utrecht.|No, this train goes to Utrecht.|Hayır, bu tren Utrecht’e gidiyor.
#orchids|Filiz’in yeni yaprağı|orchid,soil,water-plant,leaf,bloom
Katya|Het is vandaag zonnig.|It is sunny today.|Bugün hava güneşli.
Filiz|Kom naar de tuin!|Come to the garden!|Bahçeye gel!
Katya|Wat een mooie orchidee!|What a beautiful orchid!|Ne güzel bir orkide!
Filiz|Kijk! De grond is droog.|Look! The soil is dry.|Bak! Toprak kuru.
?Toprak nasıl?|Kuru ✓|Islak|Soğuk
!Filiz|Ik geef de orchidee water.|I water the orchid.|Orkideyi suluyorum.
Katya|Ik zie een nieuw blad!|I see a new leaf!|Yeni bir yaprak görüyorum!
Filiz|En de orchidee bloeit!|And the orchid is blooming!|Orkide de çiçek açıyor!
#housing|Mutfaktan gelen ses|tap,leak,landlord,plumber
Katya|John, hoor je dat? Tik, tik, tik…|John, can you hear that? Drip, drip, drip…|John, duyuyor musun? Şıp, şıp, şıp…
John|Is de wasmachine kapot?|Is the washing machine broken?|Çamaşır makinesi mi bozuk?
Katya|Nee, kijk! De kraan lekt.|No, look! The tap is leaking.|Hayır, bak! Musluk damlatıyor.
John|Ik bel de verhuurder.|I am calling the landlord.|Ev sahibini arıyorum.
?Mutfakta ne oluyor?|Musluk su sızdırıyor ✓|Çamaşır makinesi çalışmıyor|Kapı zili çalıyor
!John|De loodgieter komt morgen.|The plumber is coming tomorrow.|Tesisatçı yarın geliyor.
John|Hoor je nog iets?|Can you hear anything now?|Şimdi bir şey duyuyor musun?
Katya|Ja. De klok!|Yes. The clock!|Evet. Saati!
#post|Kutuda ne var?|post-office,letter-mail,parcel,send,deliver
Filiz|Ik ga naar het postkantoor.|I am going to the post office.|Postaneye gidiyorum.
John|Wil je een brief versturen?|Do you want to send a letter?|Mektup mu göndermek istiyorsun?
Filiz|Nee, dit pakket is voor Katya.|No, this parcel is for Katya.|Hayır, bu paket Katya için.
John|Wat zit erin?|What is inside?|İçinde ne var?
Filiz|Een boek over orchideeën!|A book about orchids!|Orkideler hakkında bir kitap!
?Filiz, Katya’ya bir çiçek gönderiyor.|Yanlış ✓|Doğru
!Görevli|Wij bezorgen het pakket morgen|We will deliver the parcel tomorrow|Paketi yarın teslim edeceğiz.
Katya|Dank je, Filiz! Nu heb ik een orchidee én een boek!|Thank you, Filiz! Now I have an orchid and a book!|Teşekkürler Filiz! Artık hem bir orkidem hem de bir kitabım var!
#dining|Tatlıya yer var mı?|menu,salad,meat,dessert
Katya|Een tafel voor twee personen, graag.|A table for two, please.|İki kişilik bir masa lütfen.
John|Mag ik de menukaart?|May I see the menu?|Menüyü görebilir miyim?
Garson|Natuurlijk. De soep is vandaag zonder vlees.|Of course. Today’s soup is made without meat.|Tabii. Bugünkü çorba etsiz.
Katya|Dan neem ik de soep.|I will have the soup then.|O zaman çorba alayım.
John|Ik wil graag een salade.|I would like a salad.|Ben salata istiyorum.
?John ne sipariş ediyor?|Salata ✓|Çorba|Tatlı
!Garson|Wilt u een nagerecht?|Would you like a dessert?|Tatlı ister misiniz?
Katya|Eén nagerecht, graag.|One dessert, please.|Bir tatlı lütfen.
John|En twee lepels!|And two spoons!|Bir de iki kaşık!
#booking|Saat on olmaz|book-appointment,available,later,on-time
John|Goedemorgen. Ik wil graag een afspraak maken.|Good morning. I would like to make an appointment.|Günaydın. Randevu almak istiyorum.
Görevli|Bent u morgen om tien uur beschikbaar?|Are you available tomorrow at ten?|Yarın saat onda müsait misiniz?
John|Om tien uur werk ik. Kan het later?|I work at ten. Can we do it later?|Saat onda çalışıyorum. Daha geç olabilir mi?
?John saat onda neden gelemiyor?|Çalışıyor ✓|Trende olacak|Doktora gidecek
!Görevli|Kan het om twee uur?|Is two o’clock possible?|Saat iki olur mu?
John|Ja, dank u. Tot morgen!|Yes, thank you. See you tomorrow!|Evet, teşekkürler. Yarın görüşürüz!
John|Ben ik op tijd?|Am I on time?|Zamanında geldim mi?
Görevli|Ja, u hebt nog vijf minuten.|Yes, you have five minutes.|Evet, beş dakikanız var.
#neighbourhood|İki balkon|doorbell,live-next-door,welcome,come-in,balcony
Filiz|Ik hoor de deurbel.|I hear the doorbell.|Kapı zili çalıyor.
Katya|Hallo, ik ben Katya. Ik woon hiernaast.|Hello, I am Katya. I live next door.|Merhaba, ben Katya. Yan dairede oturuyorum.
Filiz|Welkom! Kom binnen. Wil je thee?|Welcome! Come in. Would you like some tea?|Hoş geldin! İçeri gel. Çay ister misin?
Katya|Ja, graag. Wat een mooie bloemen!|Yes, please. What lovely flowers!|Evet, lütfen. Ne güzel çiçekler!
?Katya yan dairede oturuyor.|Doğru ✓|Yanlış
!Filiz|De bloemen staan op het balkon.|The flowers are on the balcony.|Çiçekler balkonda.
Katya|Ik heb ook een balkon. Maar ik heb geen bloemen.|I have a balcony too. But I have no flowers.|Benim de balkonum var. Ama çiçeğim yok.
Filiz|Ik heb twee orchideeën. Eén is voor jou!|I have two orchids. One is for you!|İki orkidem var. Biri senin!
Katya|Dank je! Morgen drinken we thee op mijn balkon.|Thank you! Tomorrow we can have tea on my balcony.|Teşekkürler! Yarın benim balkonumda çay içebiliriz.
#lost|Sarı fermuar|backpack,zip,stop-bus,bench
Katya|Ik ben mijn rugzak kwijt!|I lost my backpack!|Sırt çantamı kaybettim!
John|Welke kleur heeft hij?|What colour is it?|Ne renk?
Katya|Blauw, met een gele rits.|Blue, with a yellow zip.|Mavi, sarı fermuarlı.
?Çantanın fermuarı ne renk?|Mavi|Siyah|Sarı ✓
!John|Kijk bij de bushalte.|Look at the bus stop.|Otobüs durağına bak.
Katya|Daar, op het parkbankje! Die is van mij!|There, on the park bench! That one is mine!|Şurada, parktaki bankın üstünde! O benimki!
John|En je bus is er ook!|And your bus is here too!|Otobüsün de geldi!
#returns|Bir numara büyük|too-small,exchange,receipt,box
John|Deze schoenen zijn te klein. Kan ik ze ruilen?|These shoes are too small. Can I exchange them?|Bu ayakkabılar çok küçük. Değiştirebilir miyim?
Görevli|Heeft u de kassabon?|Do you have the receipt?|Fişiniz var mı?
John|Ja, hier in de doos.|Yes, here in the box.|Evet, burada, kutunun içinde.
?John fişi evde bıraktı.|Yanlış ✓|Doğru
!Görevli|We hebben een grotere maat.|We have a larger size.|Daha büyük numarası var.
John|Ook in het zwart?|In black too?|Siyahı da var mı?
Görevli|Ja. Hier, probeer deze eens.|Yes. Here, try these on.|Evet. Buyurun, bunları deneyin.
John|Ze passen!|They fit!|Tam oldu!
#municipal|On iki numara|queue-ticket,identity-card,form,signature
Filiz|Mijn volgnummer is twaalf. Welk nummer is nu aan de beurt?|My queue number is twelve. Whose turn is it now?|Sıra numaram on iki. Şimdi sıra kimde?
Katya|Elf. Jij bent de volgende!|Eleven. You are next!|On birde. Sıradaki sizsiniz!
Görevli|Nummer twaalf, alstublieft!|Number twelve, please!|On iki numara lütfen!
?Şimdi kimin sırası?|Filiz’in ✓|Katya’nın|On bir numaranın
!Görevli|Mag ik uw identiteitskaart zien?|May I see your identity card?|Kimliğinizi görebilir miyim?
Filiz|Hier is mijn kaart. Is dit mijn formulier?|Here is my card. Is this my form?|Buyurun, kimliğim. Bu benim formum mu?
Görevli|Ja, uw handtekening hier, graag.|Yes, your signature here, please.|Evet, lütfen burayı imzalayın.
#payment|Bir kez daha|card-pay,terminal,failed-pay,again-pay
Görevli|Dat is acht euro, alstublieft.|That is eight euros, please.|Sekiz avro tuttu.
Katya|Kan ik pinnen?|Can I pay by card?|Kartla ödeyebilir miyim?
Görevli|Ja, het pinapparaat staat hier.|Yes, the card machine is here.|Evet, kart cihazı burada.
?Katya ne kadarlık alışveriş yaptı?|On avro|Altı avro|Sekiz avro ✓
!Görevli|Het is niet gelukt.|It did not work.|Olmadı.
Katya|Nog een keer?|One more time?|Bir daha mı?
Görevli|Ja… Nu is het gelukt! Hier is uw kassabon.|Yes… It worked this time! Here is your receipt.|Evet… Bu sefer oldu! İşte fişiniz.
#digital|Misket’in fotoğrafı|photo,battery,charger
John|Kijk, Misket slaapt in mijn tas!|Look, Misket is asleep in my bag!|Bak, Misket çantamda uyuyor!
Katya|Maak een foto voor Filiz!|Take a photo for Filiz!|Filiz için bir fotoğraf çek!
John|O nee, mijn batterij is leeg.|Oh no, my battery is flat.|Eyvah, şarjım bitmiş.
?John’un telefonu neden çalışmıyor?|Ekran kırıldı|Şarjı bitti ✓|Şifreyi unuttu
!Katya|Ik heb een oplader.|I have a charger.|Bende şarj aleti var.
John|Dank je. Waar is Misket nu?|Thank you. Where is Misket now?|Teşekkürler. Misket şimdi nerede?
Katya|In mijn tas!|In my bag!|Benim çantamda!
#hotel|İki gece, iki kahvaltı|reservation,two-nights,key-card,included,downstairs
Filiz|Ik heb een reservering voor twee nachten.|I have a reservation for two nights.|İki gecelik rezervasyonum var.
Görevli|Welkom! Hier is uw kamerpas.|Welcome! Here is your key card.|Hoş geldiniz! İşte oda kartınız.
Filiz|Is het ontbijt inbegrepen?|Is breakfast included?|Kahvaltı dahil mi?
Görevli|Ja, vanaf zeven uur.|Yes, from seven.|Evet, saat yediden itibaren.
?Filiz otelde yalnızca bir gece kalacak.|Yanlış ✓|Doğru
!Görevli|Het ontbijt is beneden.|Breakfast is downstairs.|Kahvaltı alt katta.
Filiz|En waar is de lift?|And where is the lift?|Peki asansör nerede?
Görevli|Hier, naast de receptie.|Here, next to reception.|Burada, resepsiyonun yanında.
#airport|Doğru kapı|passport,boarding-pass,hand-luggage,gate,board-plane
John|Ik heb mijn paspoort. Waar is mijn instapkaart?|I have my passport. Where is my boarding pass?|Pasaportum yanımda. Biniş kartım nerede?
Katya|Kijk in je handbagage.|Look in your hand luggage.|El bagajına bak.
John|Gevonden! Bij welke gate moeten we zijn?|Found it! Which gate do we need?|Buldum! Hangi kapıya gitmeliyiz?
?John neyi arıyordu?|Pasaportunu|Bavulunu|Biniş kartını ✓
!Katya|We moeten naar gate vier.|We need to go to gate four.|Dört numaralı kapıya gitmeliyiz.
John|Maar dit is gate vijf!|But this is gate five!|Ama burası beş numaralı kapı!
Katya|Kijk, vier is hiernaast. We kunnen nu instappen!|Look, four is next door. We can board now!|Bak, dört hemen yanda. Artık uçağa binebiliriz!
#library|Küçük okur|storybook,borrow,two-weeks,library-card
Katya|Ik zoek een kinderboek over katten.|I am looking for a children’s book about cats.|Kedilerle ilgili bir çocuk kitabı arıyorum.
Görevli|Hier is een boek over een kleine kat.|Here is a book about a little cat.|İşte küçük bir kedi hakkında bir kitap.
Katya|Die kat lijkt op Misket! Mag ik dit boek lenen?|That cat looks like Misket! Can I borrow this book?|Bu kedi Misket’e benziyor! Bu kitabı ödünç alabilir miyim?
?Katya hangi konuda kitap istiyor?|Trenler|Kediler ✓|Çiçekler
!Görevli|U mag het twee weken houden.|You can keep it for two weeks.|Kitap iki hafta sizde kalabilir.
Katya|Hier is mijn bibliotheekpas.|Here is my library card.|İşte kütüphane kartım.
Görevli|Veel leesplezier!|Enjoy the book!|İyi okumalar!
#recycle|İki ayrı kutu|bottle,plastic-trash,glass-trash,glass-bin,paper-bin
John|Ik heb een lege fles en een krant.|I have an empty bottle and a newspaper.|Boş bir şişem ve bir gazetem var.
Filiz|Is de fles van plastic?|Is the bottle made of plastic?|Şişe plastik mi?
John|Nee, van glas. Waar is de glasbak?|No, it is made of glass. Where is the glass recycling bin?|Hayır, cam. Cam atık kutusu nerede?
?John’un şişesi plastik.|Doğru|Yanlış ✓
!Filiz|De glasbak staat daar.|The glass recycling bin is over there.|Cam atık kutusu şurada.
John|En de krant?|And the newspaper?|Peki ya gazete?
Filiz|Die gaat in de papierbak ernaast.|That goes in the paper recycling bin next to it.|O da yanındaki kâğıt atık kutusuna.
#haircut|Sadece uçları|shorter,ends-hair,centimetre,mirror-hair,just-right
Kuaför|Hoe wilt u uw haar?|How would you like your hair?|Saçınızı nasıl istersiniz?
Filiz|Een beetje korter. Alleen de punten, graag.|A little shorter. Just the ends, please.|Biraz daha kısa. Sadece uçlarından lütfen.
Kuaför|Drie centimeter?|Three centimetres?|Üç santim mi?
Filiz|Nee, twee centimeter.|No, two centimetres.|Hayır, iki santim.
?Filiz saçını ne kadar kısaltmak istiyor?|Üç santimetre|Bir santimetre|İki santimetre ✓
!Filiz|Mag ik de achterkant zien?|Can I see the back?|Arkasını görebilir miyim?
Kuaför|Natuurlijk. Hier is de handspiegel.|Of course. Here is the hand mirror.|Tabii. Buyurun, el aynası.
Filiz|Zo is het precies goed!|That is just right!|Tam istediğim gibi!
#museum|Tablodaki orkideler|exhibition,hall-art,painting,allowed-photo,flash
Katya|Waar is de tentoonstelling met bloemen?|Where is the flower exhibition?|Çiçek sergisi nerede?
Görevli|In zaal drie.|In hall three.|Üçüncü salonda.
Filiz|Kijk, een schilderij met witte orchideeën!|Look, a painting of white orchids!|Bak, beyaz orkidelerin olduğu bir tablo!
Katya|Mag ik hier een foto maken?|Can I take a photo here?|Burada fotoğraf çekebilir miyim?
?Çiçek sergisi hangi salonda?|İki|Üç ✓|Bir
!Görevli|Ja, zonder flits graag.|Yes, no flash please.|Evet, lütfen flaş kullanmayın.
Katya|Filiz, ga eens naast het schilderij staan.|Filiz, stand next to the painting.|Filiz, tablonun yanında dur.
Filiz|Nu staan we samen op de foto, de orchideeën en ik!|Now we are in the photo together, the orchids and me!|Şimdi orkidelerle aynı fotoğraftayız!
#picnic|Sepetteki sürpriz|park-green,bring-food,sandwich,juice,basket
Filiz|Morgen gaan we naar het park. Wat neem je mee?|We are going to the park tomorrow. What are you bringing?|Yarın parka gidiyoruz. Sen ne getiriyorsun?
John|Ik neem sandwiches mee. En jij?|I am bringing sandwiches. And you?|Sandviç getiriyorum. Ya sen?
Filiz|Vruchtensap en appels. Waar spreken we af?|Fruit juice and apples. Where shall we meet?|Meyve suyu ve elma. Nerede buluşalım?
?Sandviçleri kim getiriyor?|John ✓|Filiz|Katya
!John|Bij de ingang van het park.|At the entrance to the park.|Parkın girişinde.
Filiz|Mijn mand is zo zwaar!|My basket is so heavy!|Sepetim çok ağır!
John|Kijk eens in de mand. Misket wil ook mee!|Look in the basket. Misket wants to come too!|Sepete bak. Misket de gelmek istiyor!
#cycle|Lastik neden iniyor?|cycle-1-1,cycle-1-2,cycle-2-2,cycle-3-2
Katya|Mijn band is lek. Heeft u een pomp?|My tyre is flat. Do you have a pump?|Lastiğim inmiş. Pompanız var mı?
Tamirci|Kijk, hier zit een klein gat.|Look, there is a small hole here.|Bakın, burada küçük bir delik var.
?Bisikletin nesi patlak?|Freni|Zili|Lastiği ✓
!Tamirci|U hebt een nieuwe binnenband nodig.|You need a new inner tube.|Yeni bir iç lastik gerekiyor.
Katya|Wanneer is mijn fiets klaar?|When will my bike be ready?|Bisikletim ne zaman hazır olur?
Tamirci|Om twaalf uur. En de rem werkt goed!|At noon. And the brake works well!|Öğlen. Fren de iyi çalışıyor!
#florist|Filiz’e bir hediye|florist-1-2,florist-2-1,florist-3-1,florist-3-3
John|Ik zoek een cadeau voor Filiz.|I am looking for a gift for Filiz.|Filiz için bir hediye arıyorum.
Çiçekçi|Een plant of een boeket?|A plant or a bouquet?|Saksı çiçeği mi, buket mi?
?Hediye kimin için?|Katya|Filiz ✓|John
!John|Ik wil graag een boeket.|I would like a bouquet.|Bir buket istiyorum.
Çiçekçi|Deze tulpen zijn mooi. Zal ik ze inpakken?|These tulips are beautiful. Shall I wrap them?|Bu laleler çok güzel. Paketleyeyim mi?
John|Ja, met een groen lint, graag!|Yes, with a green ribbon, please!|Evet, yeşil kurdeleyle lütfen!
#bakery|Son ekmek|bakery-1-2,bakery-1-3,bakery-2-2,bakery-3-1
Filiz|Heeft u volkorenbrood?|Do you have wholemeal bread?|Tam buğday ekmeğiniz var mı?
Fırıncı|We hebben alleen witbrood.|We only have white bread.|Sadece beyaz ekmeğimiz var.
?Fırında hangi ekmek kalmış?|Beyaz ekmek ✓|Tam buğday ekmeği|Çavdar ekmeği
!Filiz|Een half brood, graag.|Half a loaf, please.|Yarım ekmek lütfen.
Fırıncı|Gesneden?|Sliced?|Dilimleyeyim mi?
Filiz|Ja, en een croissant voor Katya!|Yes, and a croissant for Katya!|Evet, bir de Katya için kruvasan!
#weigh|Bir elma daha|weigh-1-2,weigh-1-3,weigh-2-1,weigh-3-1
Katya|Zijn deze peren rijp?|Are these pears ripe?|Bu armutlar olgun mu?
Satıcı|Ja, twee euro per kilo.|Yes, two euros per kilo.|Evet, kilosu iki avro.
?Armutların kilosu kaç avro?|Üç|Dört|İki ✓
!Katya|Een halve kilo peren, graag.|Half a kilo of pears, please.|Yarım kilo armut lütfen.
Satıcı|En hoeveel appels?|And how many apples?|Peki kaç elma?
Katya|Twee. Nee, nog eentje voor John!|Two. No, one more for John!|İki. Yok, John için bir tane daha!
#tram|Denize giden hat|tram-1-1,tram-1-2,tram-2-1,tram-2-2,tram-2-3
John|Welke tram gaat naar het strand?|Which tram goes to the beach?|Hangi tramvay plaja gidiyor?
Filiz|Neem lijn drie. Heb je je ov-chipkaart?|Take line three. Do you have your travel card?|Üç numaraya binin. Ulaşım kartınız yanınızda mı?
?Plaja hangi hat gidiyor?|Altı|Üç ✓|İki
!John|Waar kan ik inchecken?|Where can I tap in?|Binerken kartımı nerede okutabilirim?
Filiz|De kaartlezer is hier.|The card reader is here.|Kart okuyucu burada.
John|Kijk, de zee! We zijn er!|Look, the sea! We are here!|Bak, deniz! Geldik!
#pickup|İsim benzerliği|pickup-1-1,pickup-1-3,pickup-2-1,pickup-2-3,pickup-3-3
Filiz|Ik heb een recept.|I have a prescription.|Reçetem var.
Filiz|Het recept staat op mijn naam.|The prescription is in my name.|Reçete benim adıma.
?Reçete kimin adına?|Konuşan kişinin ✓|Komşusunun|Eczacının
!Eczacı|Wat is uw voornaam?|What is your first name?|Adınız nedir?
Filiz|Filiz. Mijn zus en ik hebben dezelfde achternaam.|Filiz. My sister and I have the same surname.|Filiz. Kız kardeşimle soyadımız aynı.
Eczacı|Dank u, Filiz. Hier is uw gesloten zak.|Thank you, Filiz. Here is your sealed bag.|Teşekkürler Filiz. İşte ağzı kapalı poşetiniz.
#optics|Mavi çerçeve|optics-1-1,optics-1-2,optics-2-1,optics-3-2,optics-3-3
Katya|Ik zoek een ronde bril.|I am looking for round glasses.|Yuvarlak gözlük arıyorum.
Gözlükçü|Dit montuur is blauw.|This frame is blue.|Bu çerçeve mavi.
?Çerçeve ne renk?|Sarı|Yeşil|Mavi ✓
!Katya|Deze bril is licht.|These glasses are light.|Bu gözlük hafif.
Gözlükçü|Uw bril is volgende week klaar.|Your glasses will be ready next week.|Gözlüğünüz gelecek hafta hazır olacak.
Katya|Dan kom ik op vrijdag!|Then I will come on Friday!|O zaman cuma günü gelirim!
#laundry|Kırmızı çorap|laundry-1-2,laundry-2-1,laundry-3-1
John|Is er een machine vrij?|Is there a machine free?|Boş makine var mı?
Katya|Ja, machine drie is vrij.|Yes, machine three is free.|Evet, üç numaralı makine boş.
?Hangi makine boş?|Bir|Üç ✓|Dört
!John|Waar is het wasmiddel?|Where is the detergent?|Deterjan nerede?
Katya|Naast de droger. Is die rode sok van jou?|Next to the dryer. Is that red sock yours?|Kurutma makinesinin yanında. Şu kırmızı çorap senin mi?
John|Ja! Nu heb ik weer twee sokken!|Yes! Now I have two socks again!|Evet! Şimdi yine iki çorabım var!
#vet|Misket’in patisi|vet-1-1,vet-1-3,vet-2-1,vet-3-1,vet-3-2
Filiz|Mijn kat loopt mank.|My cat is limping.|Kedim topallıyor.
Filiz|Misket is drie jaar oud.|Misket is three years old.|Misket üç yaşında.
?Misket kaç yaşında?|Üç ✓|Beş|İki
!Veteriner|Welke poot doet pijn?|Which paw hurts?|Hangi patisi ağrıyor?
Filiz|Deze. Wanneer is de controle?|This one. When is the check-up?|Bu. Kontrol ne zaman?
Veteriner|Kom maandag terug. Dag, Misket!|Come back on Monday. Bye, Misket!|Pazartesi tekrar gelin. Hoşça kal Misket!
#cinema|Yan yana iki koltuk|cinema-1-2,cinema-2-1,cinema-2-2,cinema-3-1
Katya|Hoe laat begint de film?|What time does the film start?|Film saat kaçta başlıyor?
John|De film begint om acht uur.|The film starts at eight.|Film sekizde başlıyor.
?Film saat kaçta başlıyor?|Altıda|Onda|Sekizde ✓
!Katya|Heeft de film ondertiteling?|Does the film have subtitles?|Filmde altyazı var mı?
John|Ja, in het Turks. We zitten op rij vier.|Yes, in Turkish. We are in row four.|Evet, Türkçe. Dördüncü sıradayız.
Katya|En we zitten naast elkaar!|And we are sitting side by side!|Üstelik yan yana oturuyoruz!
#party|Küçük bir sürpriz|party-1-1,party-2-1,party-3-1,party-3-2,party-3-3
John|Mijn feest is op zaterdag. Kom je ook?|My party is on Saturday. Will you come too?|Partim cumartesi günü. Sen de gelir misin?
Katya|Ja, met plezier!|Yes, with pleasure!|Evet, seve seve!
?Parti hangi gün?|Salı|Cumartesi ✓|Pazar
!Filiz|Ik maak een taart.|I am making a cake.|Pasta yapıyorum.
Katya|Hier zijn de kaarsen!|Here are the candles!|İşte mumlar!
Filiz|Gefeliciteerd met je verjaardag, John!|Happy birthday, John!|Doğum günün kutlu olsun John!
#pool|Havlumu unuttum|pool-1-1,pool-2-2,pool-2-3,pool-3-1
Filiz|Hoe laat gaat het zwembad open?|What time does the swimming pool open?|Yüzme havuzu saat kaçta açılıyor?
Görevli|We gaan om negen uur open.|We open at nine.|Dokuzda açıyoruz.
?Havuz kaçta açılıyor?|Dokuzda ✓|Altıda|On ikide
!Filiz|Kan ik een handdoek huren?|Can I rent a towel?|Havlu kiralayabilir miyim?
Görevli|Ja, hier is uw handdoek. En uw polsbandje.|Yes, here is your towel. And your wristband.|Evet, işte havlunuz. Bir de bilekliğiniz.
Filiz|Dank u! Waar is de kleedkamer?|Thank you! Where is the changing room?|Teşekkürler! Soyunma odası nerede?
#patterns|Bu kimin çantası?|patterns-1-1,patterns-1-2,patterns-2-1,patterns-4-1,patterns-4-3
Katya|Waar is mijn tas?|Where is my bag?|Çantam nerede?
John|Hier, onder de tafel.|Here, under the table.|Burada, masanın altında.
?Çantanın sahibi kim?|Filiz|John|Katya ✓
!Katya|Ja, dit is mijn tas!|Yes, this is my bag!|Evet, bu benim çantam!
John|Is dit jouw sleutel?|Is this your key?|Bu senin anahtarın mı?
Katya|Nee, mijn sleutel zit in de tas.|No, my key is in the bag.|Hayır, anahtarım çantada.
"""

struct ReadingStory: Identifiable {
    func dialogue(at index: Int) -> (speaker: String, text: String)? {
        guard lines.indices.contains(index), lines[index].count >= 2 else { return nil }
        let row = lines[index]
        guard !row[0].hasPrefix("?"), !row[0].hasPrefix("!") else { return nil }
        return (row[0], row[1])
    }

    let unit: TopicUnit
    var id: String { unit.id }
    let title: String
    let words: [PictureWord]
    let lines: [[String]]
    private static let scripts = Dictionary(uniqueKeysWithValues: storyScripts.split(separator: "#").map { block in
        let rows = block.split(separator: "\n").map { $0.split(separator: "|").map(String.init) }
        return (rows[0][0], rows)
    })
    init?(_ unit: TopicUnit) {
        guard unit.level == .a1, let key = unit.id.split(separator: ":").last,
              let rows = Self.scripts[String(key)] else { return nil }
        self.unit = unit
        title = rows[0][1]
        let deck = unit.lessons.flatMap { LessonCards.words(for: $0) }
        words = rows[0][2].split(separator: ",").compactMap { suffix in
            deck.first { $0.id == "foundation-" + suffix } ?? deck.first { $0.id == String(suffix) }
        }
        lines = rows.dropFirst().map { row in
            row[0].hasPrefix("?") ? row : [row[0], row[unit.language == .dutch ? 1 : 2], row[3]]
        }
    }
}

enum PathAction {
    case lesson(Lesson)
    case story(ReadingStory)
    case recap(TopicUnit)

    var title: String {
        switch self {
        case .lesson(let lesson): return "Sıradaki ders · " + lesson.title
        case .story(let story): return "Hikâyeye geç · " + story.title
        case .recap: return "Konu tekrarına geç"
        }
    }
}

extension TopicUnit {
    func continuation(completed: Set<String>, needsStory: Bool, readyForStory: Bool = false) -> PathAction {
        if !readyForStory, let lesson = lessons.first(where: { !completed.contains($0.id) }) { return .lesson(lesson) }
        if needsStory, let story = ReadingStory(self) { return .story(story) }
        return .recap(self)
    }
}

extension ReadingStory {
    var preview: String? {
        switch id.split(separator: ":").last {
        case "introductions": return "Katya ve John ilk kez karşılaşıyor. Acaba komşular mı?"
        case "needs": return "John, Filiz’den yardım istiyor. Çantasında ne var?"
        case "daily": return "John kitap okumak istiyor. Peki Misket nerede?"
        default: return nil
        }
    }
}

struct Achievement: Identifiable {
    enum Family: String, CaseIterable {
        case lessons = "Öğrenme yolculuğu"
        case stories = "Hikâye tutkunu"
        case recaps = "Konu kaşifi"
        case cards = "Kelime koleksiyoncusu"
        case streak = "Düzenli çalışma"
        case orchids = "Orkide yetiştiricisi"
        case hours = "Çalışma saatleri"
        case levels = "Seviye adımları"
        case speech = "Sesli pratik"

        var targets: [Int] {
            switch self {
            case .lessons: return [1, 10, 25, 50, 100, 200]
            case .stories, .recaps: return [1, 5, 10, 25, 46]
            case .cards: return [10, 25, 50, 100, 250]
            case .streak: return [3, 7, 14, 30]
            case .orchids: return [1, 3, 5, 10]
            case .hours: return [1, 2]
            case .levels: return Array(1...CEFR.allCases.count)
            case .speech: return [10, 50, 100, 500, 1000]
            }
        }
        var shared: Bool { self == .streak || self == .orchids || self == .hours }
    }
    let family: Family
    let language: LearningLanguage?
    let target: Int
    var id: String {
        let prefix = (language?.rawValue ?? "shared") + ":"
        switch (family, target) {
        case (.hours, _): return prefix + (target == 1 ? "morning" : "night")
        case (.levels, _): return prefix + "level-" + level.rawValue
        case (.speech, _): return prefix + "spoken-\(target)"
        case (.lessons, 1): return prefix + "first"
        case (.lessons, 10): return prefix + "ten"
        case (.recaps, 1): return prefix + "recap"
        case (.streak, 3): return prefix + "three-days"
        case (.lessons, _): return prefix + "lessons-\(target)"
        case (.stories, _): return prefix + "stories-\(target)"
        case (.recaps, _): return prefix + "recaps-\(target)"
        case (.cards, _): return prefix + "cards-\(target)"
        case (.streak, _): return prefix + "streak-\(target)"
        case (.orchids, _): return prefix + "orchids-\(target)"
        }
    }
    var level: CEFR { CEFR.allCases[target - 1] }
    var goal: Int { family == .levels || family == .hours ? 1 : target }
    var title: String {
        switch (family, target) {
        case (.levels, _): return level.rawValue + " · İlk konu tekrarı"
        case (.hours, _): return target == 1 ? "Sabah kuşu" : "Gece kuşu"
        case (.lessons, 1): return "İlk adım"
        case (.lessons, 10): return "On farklı ders"
        case (.recaps, 1): return "İlk konu tekrarı"
        case (.streak, 3): return "Üç gün birlikte"
        default: return family.rawValue + " · \(target)"
        }
    }
    var criteria: String {
        switch family {
        case .levels: return "\(level.rawValue) düzeyinde bir konu tekrarını geç."
        case .hours: return (target == 1 ? "05.00–09.59" : "21.00–00.59") + " arasında bir ders veya hikâye tamamla."
        case .speech: return "Mikrofonla kabul edilen yanıtlarda toplam \(target) kelime söyle."
        case .lessons: return target == 1 ? "Bir ders tamamla." : "\(target) farklı ders tamamla."
        case .stories: return target == 1 ? "Bir A1 hikâyesi tamamla." : "\(target) farklı A1 hikâyesi tamamla."
        case .recaps: return target == 1 ? "Bir konu tekrarını geç." : "\(target) farklı konu tekrarını geç."
        case .cards: return "Eşleştirmede \(target) farklı kelime kartıyla çalış."
        case .streak: return "Art arda \(target) gün bir ders veya hikâye tamamla."
        case .orchids: return "\(target * 30) farklı günde çalışarak \(target) orkide yetiştir."
        }
    }
    static let catalogue = Family.allCases.flatMap { family -> [Achievement] in
        let scopes: [LearningLanguage?] = family.shared ? [nil] : LearningLanguage.allCases.map { $0 }
        return scopes.flatMap { language in
            family.targets.map { Achievement(family: family, language: language, target: $0) }
        }
    }
}

extension Achievement {
    var artKey: String {
        switch family {
        case .lessons: return "lessons"
        case .stories: return "stories"
        case .recaps: return "recaps"
        case .cards: return "cards"
        case .streak: return "streak"
        case .orchids: return "orchids"
        case .hours: return target == 1 ? "morning" : "night"
        case .levels: return "levels"
        case .speech: return "speech"
        }
    }

    var ribbon: String {
        switch family {
        case .levels: return level.rawValue
        case .hours: return target == 1 ? "Sabah" : "Gece"
        default: return String(target)
        }
    }
}
