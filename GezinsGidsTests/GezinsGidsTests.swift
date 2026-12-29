import XCTest
@testable import GezinsGids

final class GezinsGidsTests: XCTestCase {
    private let cal = Calendar.dutchMondayFirst

    func testDutchWeekStartsOnMonday() {
        // 28 december 2026 is een maandag
        let comps = DateComponents(year: 2026, month: 12, day: 28)
        let date = cal.date(from: comps)!
        let week = DutchDateFormatter.weekDays(containing: date)

        XCTAssertEqual(week.count, 7)
        XCTAssertEqual(cal.component(.weekday, from: week[0]), 2, "Eerste dag moet maandag zijn")
        XCTAssertEqual(cal.component(.weekday, from: week[6]), 1, "Laatste dag moet zondag zijn")
    }

    func testMonthGridIsMultipleOfSevenAndStartsOnMonday() {
        let comps = DateComponents(year: 2026, month: 12, day: 15)
        let date = cal.date(from: comps)!
        let grid = DutchDateFormatter.monthGridDates(for: date)

        XCTAssertEqual(grid.count % 7, 0)
        XCTAssertGreaterThanOrEqual(grid.count, 28)
        XCTAssertEqual(cal.component(.weekday, from: grid[0]), 2)
    }

    func testWeeklyRecurrenceMatchesFutureWeeksOnly() {
        let start = cal.date(from: DateComponents(year: 2026, month: 12, day: 28, hour: 16, minute: 45))!
        let end = start.addingTimeInterval(4500)
        let event = CalendarEvent(
            title: "Handbaltraining",
            startDate: start,
            endDate: end,
            category: .sport,
            recurrence: .weekly
        )

        let nextWeek = cal.date(byAdding: .day, value: 7, to: start)!
        let prevWeek = cal.date(byAdding: .day, value: -7, to: start)!
        let wrongDay = cal.date(byAdding: .day, value: 3, to: start)!

        XCTAssertNotNil(EventScheduleEngine.occurs(event, on: start, calendar: cal))
        XCTAssertNotNil(EventScheduleEngine.occurs(event, on: nextWeek, calendar: cal))
        XCTAssertNil(EventScheduleEngine.occurs(event, on: prevWeek, calendar: cal))
        XCTAssertNil(EventScheduleEngine.occurs(event, on: wrongDay, calendar: cal))
    }

    func testMemberFilteringPreservesWholeFamilyEvents() {
        let papaID = UUID()
        let lotteID = UUID()
        let day = cal.date(from: DateComponents(year: 2026, month: 12, day: 28, hour: 18, minute: 0))!

        let papaEvent = CalendarEvent(
            title: "Borrel Bram",
            startDate: day,
            endDate: day.addingTimeInterval(3600),
            memberIDs: [papaID]
        )
        let familyEvent = CalendarEvent(
            title: "Gezins-filmavond",
            startDate: day.addingTimeInterval(3600),
            endDate: day.addingTimeInterval(7200),
            memberIDs: [] // Hele gezin
        )

        let lotteFilter = EventScheduleEngine.occurrences(
            for: day,
            from: [papaEvent, familyEvent],
            selectedMemberIDs: [lotteID],
            calendar: cal
        )

        XCTAssertEqual(lotteFilter.count, 1)
        XCTAssertEqual(lotteFilter.first?.event.title, "Gezins-filmavond")
    }
}
