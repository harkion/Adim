import Foundation

// Shared by the application and WidgetKit extension. No account or learning text is shared.
struct StreakSnapshot {
    static let group = "group.com.adim.language"
    static let key = "streakPracticeDays"
    let days: Set<String>
    static func dayKey(_ date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(c.year!)-\(c.month!)-\(c.day!)"
    }
    func practiced(on date: Date, calendar: Calendar = .current) -> Bool {
        days.contains(Self.dayKey(date, calendar: calendar))
    }
    func count(on date: Date, calendar: Calendar = .current) -> Int {
        var day = calendar.startOfDay(for: date)
        if !practiced(on: day, calendar: calendar) { day = calendar.date(byAdding: .day, value: -1, to: day)! }
        var count = 0
        while practiced(on: day, calendar: calendar) {
            count += 1
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
        return count
    }
    static func load() -> Self {
        Self(days: Set(UserDefaults(suiteName: group)?.stringArray(forKey: key) ?? []))
    }
}

/// Shared growth arithmetic for the app and its existing widget. Days never expire.
struct GardenProgress {
    let totalDays: Int
    var completedPlants: Int { max(0, totalDays) / 30 }
    var plantNumber: Int { max(0, totalDays - 1) / 30 + 1 }
    var cycleDay: Int { totalDays <= 0 ? 0 : (totalDays - 1) % 30 + 1 }
    var phase: GardenPhase {
        if plantNumber == 1 {
            switch cycleDay {
            case 30...: return .full
            case 21...: return .bloom
            case 14...: return .buds
            case 7...: return .stem
            case 3...: return .leaves
            default: return .sprout
            }
        }
        switch cycleDay {
        case 30...: return .full
        case 26...: return .bloom
        case 21...: return .buds
        case 14...: return .stem
        case 7...: return .leaves
        case 3...: return .sprout
        default: return .seed
        }
    }
    var nextMilestone: Int {
        let milestones = plantNumber == 1 ? [3, 7, 14, 21, 30] : [3, 7, 14, 21, 26, 30]
        return milestones.first { $0 > cycleDay }.map { (plantNumber - 1) * 30 + $0 } ?? totalDays + 1
    }
}
enum GardenPhase: Int, Codable, CaseIterable {
    case seed, sprout, leaves, stem, buds, bloom, full
    var title: String { ["Yeni bir tohum", "İlk yapraklar", "Büyüyen yapraklar", "Çiçek sapı", "Tomurcuklar", "İlk çiçek", "Çiçek açan orkide"][rawValue] }
}
enum SpecialFlower: String, Codable, CaseIterable {
    case tulip, daisy, sunflower, lavender, rose
    var title: String {
        switch self { case .tulip: return "Lale"; case .daisy: return "Papatya"; case .sunflower: return "Ayçiçeği"; case .lavender: return "Lavanta"; case .rose: return "Gül" }
    }
}
struct GardenAward: Codable, Identifiable {
    let id: String
    let flower: SpecialFlower?
    let date: Date?
}
struct GardenRecord: Codable {
    var collection: [String: GardenAward] = [:]
    var challengesEnabledAt: Date?
    var challengeDays: Set<String> = []
    /// Existing practice supports the count, but not a historical award timestamp.
    mutating func reconcile(totalDays: Int, earnedAt: Date? = nil) {
        let count = GardenProgress(totalDays: totalDays).completedPlants
        guard count > 0 else { return }
        for number in 1...count {
            let id = "orchid:\(number)"
            if collection[id] == nil { collection[id] = GardenAward(id: id, flower: nil, date: earnedAt) }
        }
    }
    mutating func enableChallenges(at date: Date) {
        if challengesEnabledAt == nil { challengesEnabledAt = date }
    }
    mutating func recordPractice(on date: Date, calendar: Calendar = .current) {
        guard let start = challengesEnabledAt, date >= start else { return }
        challengeDays.insert(StreakSnapshot.dayKey(date, calendar: calendar))
        for period in [GardenPeriod.week, .month] {
            let status = challenge(period, on: date, calendar: calendar)
            guard status.days >= status.required, collection[status.id] == nil else { continue }
            collection[status.id] = GardenAward(id: status.id, flower: status.flower, date: date)
        }
    }
    func challenge(_ period: GardenPeriod, on date: Date, calendar source: Calendar = .current) -> GardenChallenge {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = source.timeZone; calendar.firstWeekday = 2; calendar.minimumDaysInFirstWeek = 4
        let interval = calendar.dateInterval(of: period == .week ? .weekOfYear : .month, for: date)!
        var dateKeys = Set<String>()
        var day = interval.start
        while day < interval.end {
            dateKeys.insert(StreakSnapshot.dayKey(day, calendar: calendar))
            day = calendar.date(byAdding: .day, value: 1, to: day)!
        }
        let id = "\(period.rawValue):\(StreakSnapshot.dayKey(interval.start, calendar: calendar))"
        // A documented, repeating calendar rotation makes every flower available again.
        let ordinal: Int
        if period == .week { ordinal = calendar.dateComponents([.weekOfYear], from: calendar.date(from: DateComponents(year: 1970, month: 1, day: 5))!, to: interval.start).weekOfYear ?? 0 }
        else { let c = calendar.dateComponents([.year, .month], from: date); ordinal = (c.year ?? 1970) * 12 + (c.month ?? 1) - 1 }
        let flowers = SpecialFlower.allCases
        let flower = flowers[(ordinal % flowers.count + flowers.count) % flowers.count]
        return GardenChallenge(id: id, period: period, days: challengeDays.intersection(dateKeys).count,
            required: period == .week ? 3 : 12, start: interval.start, end: interval.end, flower: flower, earned: collection[id] != nil)
    }
}
enum GardenPeriod: String { case week, month }
struct GardenChallenge {
    let id: String
    let period: GardenPeriod
    let days: Int
    let required: Int
    let start: Date
    let end: Date
    let flower: SpecialFlower
    let earned: Bool
}

struct PracticeWeek: Identifiable {
    let dates: [Date]
    let studied: Set<Date>
    var id: Date { dates[0] }

    init(containing date: Date, days: Set<String>, calendar: Calendar = .current) {
        let day = calendar.startOfDay(for: date)
        let sinceMonday = (calendar.component(.weekday, from: day) + 5) % 7
        dates = (0..<7).map { calendar.date(byAdding: .day, value: $0 - sinceMonday, to: day)! }
        studied = Set(dates.filter { days.contains(StreakSnapshot.dayKey($0, calendar: calendar)) })
    }

    var phase: GardenPhase? {
        switch studied.count {
        case 0: return nil
        case 1: return .seed
        case 2: return .sprout
        case 3, 4: return .leaves
        case 5: return .stem
        case 6: return .buds
        default: return .full
        }
    }

    static func inMonth(_ month: DateInterval, days: Set<String>, calendar: Calendar = .current) -> [Self] {
        var weeks = [Self]()
        var date = month.start
        while date < month.end {
            let week = Self(containing: date, days: days, calendar: calendar)
            weeks.append(week)
            date = calendar.date(byAdding: .day, value: 7, to: week.id)!
        }
        return weeks
    }

    func daysStudied(in month: DateInterval) -> Int {
        studied.filter { $0 >= month.start && $0 < month.end }.count
    }
}
