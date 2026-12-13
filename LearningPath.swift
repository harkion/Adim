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
                        let members = suffixes.compactMap { suffix in pool.first { $0.id == language.rawValue + "-" + suffix } }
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
        // Spread across the entire unit rather than sampling only its opening lesson.
        questions = pool.isEmpty ? [] : (0..<6).map { n in
            let pair = pool[(n * pool.count / 6) % pool.count]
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
    /// Nil dates represent supported historical milestones with no known event time.
    mutating func award(_ id: String, date: Date?) {
        guard awards[id] == nil else { return }
        awards[id] = AchievementAward(date: date)
    }
}

private let storyScripts = """
#introductions|İlk merhaba|hello,name,here
Katya|Hallo! Mijn naam is Katya.|Hello! My name is Katya.
John|Hallo, Katya. Ik ben John. Woon je hier?|Hello, Katya. I am John. Do you live here?
Katya|Ja. En jij?|Yes. And you?
?Katya burada mı oturuyor?|Evet ✓|Hayır
!John|Ik woon hier ook.|I live here too.
Katya|Kijk, daar is Filiz!|Look, there is Filiz!
Filiz|Goedemorgen, buren!|Good morning, neighbours!
#needs|Küçük bir rica|can,please,question
John|Filiz, mag ik iets vragen?|Filiz, may I ask a question?
Filiz|Ja, natuurlijk. Wat heb je nodig?|Yes, of course. What do you need?
John|Mijn tas is zwaar. Kun je me helpen?|My bag is heavy. Can you help me?
?John neden yardım istiyor?|Yolu bilmiyor|Çantası ağır ✓|Anahtarı yok
!Filiz|Geef me de tas, alsjeblieft.|Give me the bag, please.
Filiz|Wat zit erin?|What is inside?
John|Mijn boeken. En Misket!|My books. And Misket!
#daily|Sessiz bir sabah|read,sleep,play
Katya|Wil je spelen, John?|Do you want to play, John?
John|Straks. Ik lees nu een boek.|Later. I am reading a book now.
Katya|En Misket?|And Misket?
?John şu an ne yapıyor?|Yüzüyor|Uyuyor|Kitap okuyor ✓
!John|Misket slaapt nog.|Misket is still sleeping.
Katya|Waar dan?|Where?
John|Op mijn boek!|On my book!
#family|Fotoğraftaki bebek|sister,grandmother,baby
Filiz|Wie is dat op de foto?|Who is that in the photo?
Katya|Mijn oma. En dit is mijn zus.|My grandmother. And this is my sister.
Filiz|Is die baby je broer?|Is that baby your brother?
Katya|Nee, dat ben ik!|No, that is me!
?Fotoğraftaki bebek kim?|Katya ✓|Katya’nın kardeşi|Filiz
!Filiz|Je hebt dezelfde ogen.|You have the same eyes.
Katya|En dezelfde glimlach!|And the same smile!
#home|Bahçede kahvaltı|kitchen,garden,table
John|Is het ontbijt in de keuken?|Is breakfast in the kitchen?
Filiz|Nee, vandaag eten we in de tuin.|No, today we are eating in the garden.
John|Waar is de tafel?|Where is the table?
?Bugün kahvaltı nerede?|Mutfakta|Bahçede ✓|Yatak odasında
!Filiz|De tafel staat bij de deur.|The table is by the door.
John|Ik zie maar één stoel.|I can only see one chair.
Filiz|En Misket zit erop!|And Misket is sitting on it!
#food|İki fincan|tea,sugar,without
Katya|Wil je thee, John?|Would you like tea, John?
John|Ja, zonder suiker, graag.|Yes, without sugar, please.
Katya|En jij, Filiz?|And you, Filiz?
?John çayını nasıl istiyor?|Şekerli|Sütsüz|Şekersiz ✓
!Filiz|Voor mij ook zonder suiker.|No sugar for me either.
Katya|Twee kopjes thee. En de suiker?|Two cups of tea. And the sugar?
Filiz|Voor de taart!|For the cake!
#descriptions|Hangi kutu?|red,small,blue
Filiz|Mijn cadeau zit in een kleine doos.|My present is in a small box.
John|In de rode doos?|In the red box?
Filiz|Nee, in de blauwe.|No, in the blue one.
?Hediye hangi kutuda?|Küçük mavi kutuda ✓|Büyük kırmızı kutuda|Küçük kırmızı kutuda
!John|De rode doos is leeg.|The red box is empty.
Filiz|Kijk nog eens!|Look again!
John|O, een klein kaartje!|Oh, a little card!
#time|Bugün mü, yarın mı?|today,birthday,morning
John|Gefeliciteerd, Katya!|Happy birthday, Katya!
Katya|Vandaag? Mijn verjaardag is morgen!|Today? My birthday is tomorrow!
John|O, ik ben te vroeg.|Oh, I am early.
?Katya’nın doğum günü ne zaman?|Bugün|Yarın ✓|Dün
!Katya|Kom morgen in de ochtend.|Come tomorrow morning.
John|En de taart?|And the cake?
Katya|Die eten we vandaag!|We can eat that today!
#numbers|Üç elma|number-1,number-2,number-3
Katya|Ik heb drie appels.|I have three apples.
John|Eén voor jou en één voor mij.|One for you and one for me.
Katya|Dat zijn er twee.|That makes two.
?Başlangıçta kaç elma var?|Bir|İki|Üç ✓
!John|Voor wie is de derde appel?|Who is the third apple for?
Filiz|Voor mij, hoop ik!|For me, I hope!
Katya|Precies!|Exactly!
#places|Yanlış dükkân|supermarket,school,street
John|Waar is de supermarkt?|Where is the supermarket?
Filiz|In deze straat, naast de school.|In this street, next to the school.
John|Is het die winkel daar?|Is it that shop over there?
?Market neyin yanında?|Okulun ✓|Evin|Hastanenin
!Filiz|Nee, dat is de bakker.|No, that is the bakery.
John|Dan koop ik eerst brood!|Then I will buy bread first!
#health|Doğru randevu|tooth,dentist,appointment
Filiz|Heb je pijn, John?|Are you in pain, John?
John|Ja, mijn tand doet pijn.|Yes, my tooth hurts.
Filiz|Heb je al een afspraak?|Do you have an appointment yet?
?John’un neresi ağrıyor?|Kulağı|Dişi ✓|Ayağı
!John|Ik ga naar de tandarts.|I am going to the dentist.
Filiz|Wanneer?|When?
John|Om tien uur. Dat is over vijf minuten!|At ten. That is in five minutes!
#school-work|Kalem nerede?|homework,pen,notebook
Katya|Ik wil mijn huiswerk maken.|I want to do my homework.
John|Hier is je schrift.|Here is your notebook.
Katya|Dank je. Waar is mijn pen?|Thank you. Where is my pen?
?Katya ne arıyor?|Bilgisayarını|Defterini|Kalemini ✓
!John|Kijk achter je oor.|Look behind your ear.
Katya|O! Daar is hij!|Oh! There it is!
#sentences|Çay mı kahve mi?|or,with,and
Filiz|Thee of koffie, Katya?|Tea or coffee, Katya?
Katya|Koffie met melk, graag.|Coffee with milk, please.
Filiz|En jij, John?|And you, John?
?Katya ne istedi?|Sütlü kahve ✓|Sade kahve|Çay
!John|Ik wil thee en een koekje.|I want tea and a biscuit.
Katya|En ik wil ook een koekje!|And I want a biscuit too!
#clothes|Katya’nın kazağı|jumper,fitting-room,tight,larger
Katya|Ik zoek een trui.|I am looking for a sweater.
Filiz|Welke maat heb je?|What size are you?
Katya|Ik draag maat M.|I wear size M.
Katya|Mag ik deze trui passen?|Can I try on this sweater?
Filiz|Ja, de paskamer is hier.|Yes, the fitting room is here.
?Katya ne denemek istiyor?|Kazak ✓|Elbise|Gömlek
!Katya|Deze trui is te strak.|This sweater is too tight.
Katya|Heeft u een grotere maat?|Do you have a larger size?
Filiz|Ja, hier is maat L.|Yes, here is size L.
Katya|Deze trui is comfortabel. Ik neem deze.|This sweater is comfortable. I will take this one.
#rail|John’un treni|counter,one-way,delay,change-trains
John|Waar is het loket?|Where is the ticket counter?
Katya|Daar, naast de winkel.|There, next to the shop.
John|Een enkeltje naar Utrecht, alstublieft.|A single ticket to Utrecht, please.
Katya|Ik ga ook naar Utrecht.|I am going to Utrecht too.
?John gidiş dönüş bileti istiyor.|Yanlış ✓|Doğru
!Katya|De trein heeft tien minuten vertraging.|The train is ten minutes late.
John|Moet ik overstappen?|Do I need to change trains?
Katya|Nee, deze trein gaat naar Utrecht.|No, this train goes to Utrecht.
#orchids|Filiz’in yeni yaprağı|orchid,soil,water-plant,leaf,bloom
Katya|Het is vandaag zonnig.|It is sunny today.
Filiz|Kom naar de tuin!|Come to the garden!
Katya|Wat een mooie orchidee!|What a beautiful orchid!
Filiz|Kijk! De grond is droog.|Look! The soil is dry.
?Toprak nasıl?|Kuru ✓|Islak|Soğuk
!Filiz|Ik geef de orchidee water.|I water the orchid.
Katya|Ik zie een nieuw blad!|I see a new leaf!
Filiz|En de orchidee bloeit!|And the orchid is blooming!
#housing|Mutfaktan gelen ses|tap,leak,landlord,plumber
Katya|John, hoor je dat? Tik, tik, tik…|John, can you hear that? Drip, drip, drip…
John|Is de wasmachine kapot?|Is the washing machine broken?
Katya|Nee, kijk! De kraan lekt.|No, look! The tap is leaking.
John|Ik bel de verhuurder.|I am calling the landlord.
?Mutfakta ne oluyor?|Musluk su sızdırıyor ✓|Çamaşır makinesi çalışmıyor|Kapı zili çalıyor
!John|De loodgieter komt morgen.|The plumber is coming tomorrow.
John|Hoor je nog iets?|Can you hear anything now?
Katya|Ja. De klok!|Yes. The clock!
#post|Kutuda ne var?|post-office,letter-mail,parcel,send,deliver
Filiz|Ik ga naar het postkantoor.|I am going to the post office.
John|Wil je een brief versturen?|Do you want to send a letter?
Filiz|Nee, dit pakket is voor Katya.|No, this parcel is for Katya.
John|Wat zit erin?|What is inside?
Filiz|Een boek over orchideeën!|A book about orchids!
?Filiz, Katya’ya bir çiçek gönderiyor.|Yanlış ✓|Doğru
!Görevli|Wij bezorgen het pakket morgen|We will deliver the parcel tomorrow
Katya|Dank je, Filiz! Nu heb ik een orchidee én een boek!|Thank you, Filiz! Now I have an orchid and a book!
#dining|Tatlıya yer var mı?|menu,salad,meat,dessert
Katya|Een tafel voor twee personen, graag.|A table for two, please.
John|Mag ik de menukaart?|May I see the menu?
Garson|Natuurlijk. De soep is vandaag zonder vlees.|Of course. Today’s soup is made without meat.
Katya|Dan neem ik de soep.|I will have the soup then.
John|Ik wil graag een salade.|I would like a salad.
?John ne sipariş ediyor?|Salata ✓|Çorba|Tatlı
!Garson|Wilt u een nagerecht?|Would you like a dessert?
Katya|Eén nagerecht, graag.|One dessert, please.
John|En twee lepels!|And two spoons!
#booking|Saat on olmaz|book-appointment,available,later,on-time
John|Goedemorgen. Ik wil graag een afspraak maken.|Good morning. I would like to make an appointment.
Görevli|Bent u morgen om tien uur beschikbaar?|Are you available tomorrow at ten?
John|Om tien uur werk ik. Kan het later?|I work at ten. Can we do it later?
?John saat onda neden gelemiyor?|Çalışıyor ✓|Trende olacak|Doktora gidecek
!Görevli|Kan het om twee uur?|Is two o’clock possible?
John|Ja, dank u. Tot morgen!|Yes, thank you. See you tomorrow!
John|Ben ik op tijd?|Am I on time?
Görevli|Ja, u hebt nog vijf minuten.|Yes, you have five minutes.
#neighbourhood|İki balkon|doorbell,live-next-door,welcome,come-in,balcony
Filiz|Ik hoor de deurbel.|I hear the doorbell.
Katya|Hallo, ik ben Katya. Ik woon hiernaast.|Hello, I am Katya. I live next door.
Filiz|Welkom! Kom binnen. Wil je thee?|Welcome! Come in. Would you like some tea?
Katya|Ja, graag. Wat een mooie bloemen!|Yes, please. What lovely flowers!
?Katya yan dairede oturuyor.|Doğru ✓|Yanlış
!Filiz|De bloemen staan op het balkon.|The flowers are on the balcony.
Katya|Ik heb ook een balkon. Maar ik heb geen bloemen.|I have a balcony too. But I have no flowers.
Filiz|Ik heb twee orchideeën. Eén is voor jou!|I have two orchids. One is for you!
Katya|Dank je! Morgen drinken we thee op mijn balkon.|Thank you! Tomorrow we can have tea on my balcony.
#lost|Sarı fermuar|backpack,zip,stop-bus,bench
Katya|Ik ben mijn rugzak kwijt!|I lost my backpack!
John|Welke kleur heeft hij?|What colour is it?
Katya|Blauw, met een gele rits.|Blue, with a yellow zip.
?Çantanın fermuarı ne renk?|Mavi|Siyah|Sarı ✓
!John|Kijk bij de bushalte.|Look at the bus stop.
Katya|Daar, op het parkbankje! Die is van mij!|There, on the park bench! That one is mine!
John|En je bus is er ook!|And your bus is here too!
#returns|Bir numara büyük|too-small,exchange,receipt,box
John|Deze schoenen zijn te klein. Kan ik ze ruilen?|These shoes are too small. Can I exchange them?
Görevli|Heeft u de kassabon?|Do you have the receipt?
John|Ja, hier in de doos.|Yes, here in the box.
?John fişi evde bıraktı.|Yanlış ✓|Doğru
!Görevli|We hebben een grotere maat.|We have a larger size.
John|Ook in het zwart?|In black too?
Görevli|Ja. Hier, probeer deze eens.|Yes. Here, try these on.
John|Ze passen!|They fit!
#municipal|On iki numara|queue-ticket,identity-card,form,signature
Filiz|Mijn volgnummer is twaalf. Welk nummer is nu aan de beurt?|My queue number is twelve. Whose turn is it now?
Katya|Elf. Jij bent de volgende!|Eleven. You are next!
Görevli|Nummer twaalf, alstublieft!|Number twelve, please!
?Şimdi kimin sırası?|Filiz’in ✓|Katya’nın|On bir numaranın
!Görevli|Mag ik uw identiteitskaart zien?|May I see your identity card?
Filiz|Hier is mijn kaart. Is dit mijn formulier?|Here is my card. Is this my form?
Görevli|Ja, uw handtekening hier, graag.|Yes, your signature here, please.
#payment|Bir kez daha|card-pay,terminal,failed-pay,again-pay
Görevli|Dat is acht euro, alstublieft.|That is eight euros, please.
Katya|Kan ik pinnen?|Can I pay by card?
Görevli|Ja, het pinapparaat staat hier.|Yes, the card machine is here.
?Katya ne kadarlık alışveriş yaptı?|On avro|Altı avro|Sekiz avro ✓
!Görevli|Het is niet gelukt.|It did not work.
Katya|Nog een keer?|One more time?
Görevli|Ja… Nu is het gelukt! Hier is uw kassabon.|Yes… It worked this time! Here is your receipt.
#digital|Misket’in fotoğrafı|photo,battery,charger
John|Kijk, Misket slaapt in mijn tas!|Look, Misket is asleep in my bag!
Katya|Maak een foto voor Filiz!|Take a photo for Filiz!
John|O nee, mijn batterij is leeg.|Oh no, my battery is flat.
?John’un telefonu neden çalışmıyor?|Ekran kırıldı|Şarjı bitti ✓|Şifreyi unuttu
!Katya|Ik heb een oplader.|I have a charger.
John|Dank je. Waar is Misket nu?|Thank you. Where is Misket now?
Katya|In mijn tas!|In my bag!
#hotel|İki gece, iki kahvaltı|reservation,two-nights,key-card,included,downstairs
Filiz|Ik heb een reservering voor twee nachten.|I have a reservation for two nights.
Görevli|Welkom! Hier is uw kamerpas.|Welcome! Here is your key card.
Filiz|Is het ontbijt inbegrepen?|Is breakfast included?
Görevli|Ja, vanaf zeven uur.|Yes, from seven.
?Filiz otelde yalnızca bir gece kalacak.|Yanlış ✓|Doğru
!Görevli|Het ontbijt is beneden.|Breakfast is downstairs.
Filiz|En waar is de lift?|And where is the lift?
Görevli|Hier, naast de receptie.|Here, next to reception.
#airport|Doğru kapı|passport,boarding-pass,hand-luggage,gate,board-plane
John|Ik heb mijn paspoort. Waar is mijn instapkaart?|I have my passport. Where is my boarding pass?
Katya|Kijk in je handbagage.|Look in your hand luggage.
John|Gevonden! Bij welke gate moeten we zijn?|Found it! Which gate do we need?
?John neyi arıyordu?|Pasaportunu|Bavulunu|Biniş kartını ✓
!Katya|We moeten naar gate vier.|We need to go to gate four.
John|Maar dit is gate vijf!|But this is gate five!
Katya|Kijk, vier is hiernaast. We kunnen nu instappen!|Look, four is next door. We can board now!
#library|Küçük okur|storybook,borrow,two-weeks,library-card
Katya|Ik zoek een kinderboek over katten.|I am looking for a children’s book about cats.
Görevli|Hier is een boek over een kleine kat.|Here is a book about a little cat.
Katya|Die kat lijkt op Misket! Mag ik dit boek lenen?|That cat looks like Misket! Can I borrow this book?
?Katya hangi konuda kitap istiyor?|Trenler|Kediler ✓|Çiçekler
!Görevli|U mag het twee weken houden.|You can keep it for two weeks.
Katya|Hier is mijn bibliotheekpas.|Here is my library card.
Görevli|Veel leesplezier!|Enjoy the book!
#recycle|İki ayrı kutu|bottle,plastic-trash,glass-trash,glass-bin,paper-bin
John|Ik heb een lege fles en een krant.|I have an empty bottle and a newspaper.
Filiz|Is de fles van plastic?|Is the bottle made of plastic?
John|Nee, van glas. Waar is de glasbak?|No, it is made of glass. Where is the glass recycling bin?
?John’un şişesi plastik.|Doğru|Yanlış ✓
!Filiz|De glasbak staat daar.|The glass recycling bin is over there.
John|En de krant?|And the newspaper?
Filiz|Die gaat in de papierbak ernaast.|That goes in the paper recycling bin next to it.
#haircut|Sadece uçları|shorter,ends-hair,centimetre,mirror-hair,just-right
Kuaför|Hoe wilt u uw haar?|How would you like your hair?
Filiz|Een beetje korter. Alleen de punten, graag.|A little shorter. Just the ends, please.
Kuaför|Drie centimeter?|Three centimetres?
Filiz|Nee, twee centimeter.|No, two centimetres.
?Filiz saçını ne kadar kısaltmak istiyor?|Üç santimetre|Bir santimetre|İki santimetre ✓
!Filiz|Mag ik de achterkant zien?|Can I see the back?
Kuaför|Natuurlijk. Hier is de handspiegel.|Of course. Here is the hand mirror.
Filiz|Zo is het precies goed!|That is just right!
#museum|Tablodaki orkideler|exhibition,hall-art,painting,allowed-photo,flash
Katya|Waar is de tentoonstelling met bloemen?|Where is the flower exhibition?
Görevli|In zaal drie.|In hall three.
Filiz|Kijk, een schilderij met witte orchideeën!|Look, a painting of white orchids!
Katya|Mag ik hier een foto maken?|Can I take a photo here?
?Çiçek sergisi hangi salonda?|İki|Üç ✓|Bir
!Görevli|Ja, zonder flits graag.|Yes, no flash please.
Katya|Filiz, ga eens naast het schilderij staan.|Filiz, stand next to the painting.
Filiz|Nu staan we samen op de foto, de orchideeën en ik!|Now we are in the photo together, the orchids and me!
#picnic|Sepetteki sürpriz|park-green,bring-food,sandwich,juice,basket
Filiz|Morgen gaan we naar het park. Wat neem je mee?|We are going to the park tomorrow. What are you bringing?
John|Ik neem sandwiches mee. En jij?|I am bringing sandwiches. And you?
Filiz|Vruchtensap en appels. Waar spreken we af?|Fruit juice and apples. Where shall we meet?
?Sandviçleri kim getiriyor?|John ✓|Filiz|Katya
!John|Bij de ingang van het park.|At the entrance to the park.
Filiz|Mijn mand is zo zwaar!|My basket is so heavy!
John|Kijk eens in de mand. Misket wil ook mee!|Look in the basket. Misket wants to come too!
#cycle|Lastik neden iniyor?|cycle-1-1,cycle-1-2,cycle-2-2,cycle-3-2
Katya|Mijn band is lek. Heeft u een pomp?|My tyre is flat. Do you have a pump?
Tamirci|Kijk, hier zit een klein gat.|Look, there is a small hole here.
?Bisikletin nesi patlak?|Freni|Zili|Lastiği ✓
!Tamirci|U hebt een nieuwe binnenband nodig.|You need a new inner tube.
Katya|Wanneer is mijn fiets klaar?|When will my bike be ready?
Tamirci|Om twaalf uur. En de rem werkt goed!|At noon. And the brake works well!
#florist|Filiz’e bir hediye|florist-1-2,florist-2-1,florist-3-1,florist-3-3
John|Ik zoek een cadeau voor Filiz.|I am looking for a gift for Filiz.
Çiçekçi|Een plant of een boeket?|A plant or a bouquet?
?Hediye kimin için?|Katya|Filiz ✓|John
!John|Ik wil graag een boeket.|I would like a bouquet.
Çiçekçi|Deze tulpen zijn mooi. Zal ik ze inpakken?|These tulips are beautiful. Shall I wrap them?
John|Ja, met een groen lint, graag!|Yes, with a green ribbon, please!
#bakery|Son ekmek|bakery-1-2,bakery-1-3,bakery-2-2,bakery-3-1
Filiz|Heeft u volkorenbrood?|Do you have wholemeal bread?
Fırıncı|We hebben alleen witbrood.|We only have white bread.
?Fırında hangi ekmek kalmış?|Beyaz ekmek ✓|Tam buğday ekmeği|Çavdar ekmeği
!Filiz|Een half brood, graag.|Half a loaf, please.
Fırıncı|Gesneden?|Sliced?
Filiz|Ja, en een croissant voor Katya!|Yes, and a croissant for Katya!
#weigh|Bir elma daha|weigh-1-2,weigh-1-3,weigh-2-1,weigh-3-1
Katya|Zijn deze peren rijp?|Are these pears ripe?
Satıcı|Ja, twee euro per kilo.|Yes, two euros per kilo.
?Armutların kilosu kaç avro?|Üç|Dört|İki ✓
!Katya|Een halve kilo peren, graag.|Half a kilo of pears, please.
Satıcı|En hoeveel appels?|And how many apples?
Katya|Twee. Nee, nog eentje voor John!|Two. No, one more for John!
#tram|Denize giden hat|tram-1-1,tram-1-2,tram-2-1,tram-2-2,tram-2-3
John|Welke tram gaat naar het strand?|Which tram goes to the beach?
Filiz|Neem lijn drie. Heb je je ov-chipkaart?|Take line three. Do you have your travel card?
?Plaja hangi hat gidiyor?|Altı|Üç ✓|İki
!John|Waar kan ik inchecken?|Where can I tap in?
Filiz|De kaartlezer is hier.|The card reader is here.
John|Kijk, de zee! We zijn er!|Look, the sea! We are here!
#pickup|İsim benzerliği|pickup-1-1,pickup-1-3,pickup-2-1,pickup-2-3,pickup-3-3
Filiz|Ik heb een recept.|I have a prescription.
Filiz|Het recept staat op mijn naam.|The prescription is in my name.
?Reçete kimin adına?|Konuşan kişinin ✓|Komşusunun|Eczacının
!Eczacı|Wat is uw voornaam?|What is your first name?
Filiz|Filiz. Mijn zus en ik hebben dezelfde achternaam.|Filiz. My sister and I have the same surname.
Eczacı|Dank u, Filiz. Hier is uw gesloten zak.|Thank you, Filiz. Here is your sealed bag.
#optics|Mavi çerçeve|optics-1-1,optics-1-2,optics-2-1,optics-3-2,optics-3-3
Katya|Ik zoek een ronde bril.|I am looking for round glasses.
Gözlükçü|Dit montuur is blauw.|This frame is blue.
?Çerçeve ne renk?|Sarı|Yeşil|Mavi ✓
!Katya|Deze bril is licht.|These glasses are light.
Gözlükçü|Uw bril is volgende week klaar.|Your glasses will be ready next week.
Katya|Dan kom ik op vrijdag!|Then I will come on Friday!
#laundry|Kırmızı çorap|laundry-1-2,laundry-2-1,laundry-3-1
John|Is er een machine vrij?|Is there a machine free?
Katya|Ja, machine drie is vrij.|Yes, machine three is free.
?Hangi makine boş?|Bir|Üç ✓|Dört
!John|Waar is het wasmiddel?|Where is the detergent?
Katya|Naast de droger. Is die rode sok van jou?|Next to the dryer. Is that red sock yours?
John|Ja! Nu heb ik weer twee sokken!|Yes! Now I have two socks again!
#vet|Misket’in patisi|vet-1-1,vet-1-3,vet-2-1,vet-3-1,vet-3-2
Filiz|Mijn kat loopt mank.|My cat is limping.
Filiz|Misket is drie jaar oud.|Misket is three years old.
?Misket kaç yaşında?|Üç ✓|Beş|İki
!Veteriner|Welke poot doet pijn?|Which paw hurts?
Filiz|Deze. Wanneer is de controle?|This one. When is the check-up?
Veteriner|Kom maandag terug. Dag, Misket!|Come back on Monday. Bye, Misket!
#cinema|Yan yana iki koltuk|cinema-1-2,cinema-2-1,cinema-2-2,cinema-3-1
Katya|Hoe laat begint de film?|What time does the film start?
John|De film begint om acht uur.|The film starts at eight.
?Film saat kaçta başlıyor?|Altıda|Onda|Sekizde ✓
!Katya|Heeft de film ondertiteling?|Does the film have subtitles?
John|Ja, in het Turks. We zitten op rij vier.|Yes, in Turkish. We are in row four.
Katya|En we zitten naast elkaar!|And we are sitting side by side!
#party|Küçük bir sürpriz|party-1-1,party-2-1,party-3-1,party-3-2,party-3-3
John|Mijn feest is op zaterdag. Kom je ook?|My party is on Saturday. Will you come too?
Katya|Ja, met plezier!|Yes, with pleasure!
?Parti hangi gün?|Salı|Cumartesi ✓|Pazar
!Filiz|Ik maak een taart.|I am making a cake.
Katya|Hier zijn de kaarsen!|Here are the candles!
Filiz|Gefeliciteerd met je verjaardag, John!|Happy birthday, John!
#pool|Havlumu unuttum|pool-1-1,pool-2-2,pool-2-3,pool-3-1
Filiz|Hoe laat gaat het zwembad open?|What time does the swimming pool open?
Görevli|We gaan om negen uur open.|We open at nine.
?Havuz kaçta açılıyor?|Dokuzda ✓|Altıda|On ikide
!Filiz|Kan ik een handdoek huren?|Can I rent a towel?
Görevli|Ja, hier is uw handdoek. En uw polsbandje.|Yes, here is your towel. And your wristband.
Filiz|Dank u! Waar is de kleedkamer?|Thank you! Where is the changing room?
#patterns|Bu kimin çantası?|patterns-1-1,patterns-1-2,patterns-2-1,patterns-4-1,patterns-4-3
Katya|Waar is mijn tas?|Where is my bag?
John|Hier, onder de tafel.|Here, under the table.
?Çantanın sahibi kim?|Filiz|John|Katya ✓
!Katya|Ja, dit is mijn tas!|Yes, this is my bag!
John|Is dit jouw sleutel?|Is this your key?
Katya|Nee, mijn sleutel zit in de tas.|No, my key is in the bag.
"""

struct ReadingStory: Identifiable {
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
            row[0].hasPrefix("?") ? row : [row[0], row[unit.language == .dutch ? 1 : 2]]
        }
    }
}
