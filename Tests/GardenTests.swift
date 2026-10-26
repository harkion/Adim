import Foundation
@main struct GardenTests {
    static func main() throws {
        for (days, count, phase) in [(30,1,GardenPhase.full),(37,1,.leaves),(40,1,.leaves),(60,2,.full),(100,3,.leaves)] {
            let garden = GardenProgress(totalDays: days)
            precondition(garden.completedPlants == count && garden.phase == phase)
        }
        precondition(GardenProgress(totalDays: 31).phase == .seed)
        precondition(GardenProgress(totalDays: 3).phase == .leaves)
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam")!
        func date(_ day: Int) -> Date { calendar.date(from: DateComponents(year: 2026, month: 10, day: day, hour: 12))! }
        var record = GardenRecord(); record.reconcile(totalDays: 60)
        precondition(record.collection.count == 2 && record.collection.values.allSatisfy { $0.date == nil })
        record.recordPractice(on: date(19), calendar: calendar)
        precondition(record.challengeDays.isEmpty)
        record.enableChallenges(at: date(20))
        record.recordPractice(on: date(19), calendar: calendar)
        for day in 20...22 { record.recordPractice(on: date(day), calendar: calendar) }
        let week = record.challenge(.week, on: date(22), calendar: calendar)
        precondition(week.earned && week.days == 3 && record.collection.count == 3)
        let earned = record.collection[week.id]!.date
        record.recordPractice(on: date(22), calendar: calendar)
        precondition(record.collection[week.id]!.date == earned && record.challengeDays.count == 3)
        precondition(record.challenge(.week, on: date(26), calendar: calendar).days == 0)
        for day in 23...31 { record.recordPractice(on: date(day), calendar: calendar) }
        precondition(record.challenge(.month, on: date(31), calendar: calendar).earned)
        let restored = try JSONDecoder().decode(GardenRecord.self, from: JSONEncoder().encode(record))
        precondition(restored.collection.count == record.collection.count && restored.challengeDays == record.challengeDays)
        let nextMonth = calendar.date(from: DateComponents(year: 2026, month: 11, day: 1))!
        precondition(restored.challenge(.month, on: nextMonth, calendar: calendar).days == 0)
        precondition(restored.collection["orchid:1"] != nil)
        // DST ends on 25 October; three distinct local dates still count once each.
        precondition(record.challenge(.week, on: date(25), calendar: calendar).days == 6)
        print("Garden checks passed: approved milestones, migration, opt-in, duplicate days, week/month rollover, DST and persistence.")
    }
}
