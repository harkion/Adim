import Foundation

@main enum StreakTests {
    static func main() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam")!
        func date(_ day: Int, month: Int = 9) -> Date { calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))! }
        func snapshot(_ dates: [Date]) -> StreakSnapshot { StreakSnapshot(days: Set(dates.map { StreakSnapshot.dayKey($0, calendar: calendar) })) }
        let s = snapshot([date(18), date(19)])
        precondition(s.count(on: date(19), calendar: calendar) == 2)
        precondition(s.count(on: date(20), calendar: calendar) == 2) // Keep yesterday's streak until today ends.
        precondition(!s.practiced(on: date(20), calendar: calendar))
        precondition(s.count(on: date(21), calendar: calendar) == 0)
        precondition(snapshot([date(18), date(20)]).count(on: date(20), calendar: calendar) == 1)
        precondition(snapshot([date(24, month: 10), date(25, month: 10), date(26, month: 10)]).count(on: date(26, month: 10), calendar: calendar) == 3) // DST change.
        precondition(snapshot([]).count(on: date(20), calendar: calendar) == 0)
        let midnight = calendar.date(from: DateComponents(year: 2026, month: 10, day: 23))!
        precondition(StreakSnapshot.dayKey(midnight.addingTimeInterval(-1), calendar: calendar) == "2026-10-22")
        precondition(StreakSnapshot.dayKey(midnight, calendar: calendar) == "2026-10-23")
        var west = calendar; west.timeZone = TimeZone(identifier: "America/New_York")!
        precondition(StreakSnapshot.dayKey(midnight, calendar: west) == "2026-10-22")
        let recorded = Set([StreakSnapshot.dayKey(midnight, calendar: calendar), StreakSnapshot.dayKey(midnight, calendar: calendar)])
        precondition(recorded.count == 1) // Repeats never add another growth day.
        precondition(StreakSnapshot(days: recorded).days == recorded) // Stored local dates are not reinterpreted after travel.
        print("Streak checks passed: today, yesterday, lapse, gap, DST and empty history.")
    }
}
