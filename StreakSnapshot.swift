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
