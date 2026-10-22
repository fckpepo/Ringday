import XCTest
import RingdayKit

final class CountdownMathTests: XCTestCase {
    private var utc: Calendar!
    private var newYork: Calendar!

    override func setUp() {
        super.setUp()
        utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(secondsFromGMT: 0)!
        utc.locale = Locale(identifier: "en_US_POSIX")
        newYork = Calendar(identifier: .gregorian)
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        newYork.locale = Locale(identifier: "en_US")
    }

    func testCalendarDaysIgnoreDSTWhileRawSecondsDoNot() {
        let start = civil(2026, 3, 8, 1, 30, calendar: newYork)
        let end = civil(2026, 3, 10, 1, 30, calendar: newYork)
        let naiveDays = Int(end.timeIntervalSince(start) / 86_400)
        XCTAssertEqual(naiveDays, 1)
        XCTAssertEqual(CountdownMath.calendarDays(from: start, to: end, calendar: newYork), 2)
        XCTAssertEqual(CountdownMath.hourCount(from: start, to: end, calendar: newYork), 47)
    }

    func testUpcomingDaysWeeksAndHours() {
        let now = civil(2026, 5, 1, 9, 0, calendar: utc)
        let target = civil(2026, 5, 16, 9, 0, calendar: utc)
        let reading = CountdownMath.reading(
            anchor: target,
            createdAt: now,
            hasTime: true,
            recurrence: .none,
            now: now,
            calendar: utc
        )
        XCTAssertEqual(reading.phase, .upcoming)
        XCTAssertEqual(reading.days, 15)
        XCTAssertEqual(reading.weeks, 2)
        XCTAssertEqual(reading.hours, 15 * 24)
        XCTAssertEqual(reading.count(for: .weeks), 2)
    }

    func testSixDaysIsZeroWeeks() {
        XCTAssertEqual(CountdownMath.weekCount(days: 6), 0)
        XCTAssertEqual(CountdownMath.weekCount(days: 7), 1)
        XCTAssertEqual(CountdownMath.weekCount(days: 14), 2)
    }

    func testTodayIsNotPast() {
        let morning = civil(2026, 6, 20, 8, 0, calendar: utc)
        let evening = civil(2026, 6, 20, 18, 0, calendar: utc)
        let reading = CountdownMath.reading(
            anchor: evening,
            createdAt: morning,
            hasTime: true,
            recurrence: .none,
            now: morning,
            calendar: utc
        )
        XCTAssertEqual(reading.phase, .today)
        XCTAssertEqual(reading.days, 0)
        XCTAssertEqual(reading.hours, 10)
    }

    func testPastCountsUp() {
        let event = civil(2026, 3, 1, 0, 0, calendar: utc)
        let now = civil(2026, 3, 11, 15, 0, calendar: utc)
        let reading = CountdownMath.reading(
            anchor: event,
            createdAt: event,
            hasTime: false,
            recurrence: .none,
            now: now,
            calendar: utc
        )
        XCTAssertEqual(reading.phase, .past)
        XCTAssertEqual(reading.days, 10)
        XCTAssertEqual(reading.weeks, 1)
        XCTAssertGreaterThan(reading.hours, 0)
        XCTAssertFalse(reading.showsLiveActivity)
    }

    func testHoursAcrossDSTAreNotDaysTimesTwentyFour() {
        let start = civil(2026, 3, 8, 1, 30, calendar: newYork)
        let end = civil(2026, 3, 10, 1, 30, calendar: newYork)
        let reading = CountdownMath.reading(
            anchor: end,
            createdAt: start,
            hasTime: true,
            recurrence: .none,
            now: start,
            calendar: newYork
        )
        XCTAssertEqual(reading.days, 2)
        XCTAssertEqual(reading.hours, 47)
        XCTAssertNotEqual(reading.hours, reading.days * 24)
    }

    func testFebruary29RollsToLastDayThenBackToLeapDay() {
        let anchor = civil(2024, 2, 29, 0, 0, calendar: utc)
        let in2025 = CountdownMath.nextOccurrence(
            anchor: anchor,
            recurrence: .yearly,
            hasTime: false,
            now: civil(2025, 1, 1, 0, 0, calendar: utc),
            calendar: utc
        )
        assertCivil(in2025, 2025, 2, 28, calendar: utc)

        let onTheDay = CountdownMath.nextOccurrence(
            anchor: anchor,
            recurrence: .yearly,
            hasTime: false,
            now: civil(2025, 2, 28, 15, 0, calendar: utc),
            calendar: utc
        )
        assertCivil(onTheDay, 2025, 2, 28, calendar: utc)

        let after = CountdownMath.nextOccurrence(
            anchor: anchor,
            recurrence: .yearly,
            hasTime: false,
            now: civil(2025, 3, 1, 0, 0, calendar: utc),
            calendar: utc
        )
        assertCivil(after, 2026, 2, 28, calendar: utc)

        let leap = CountdownMath.nextOccurrence(
            anchor: anchor,
            recurrence: .yearly,
            hasTime: false,
            now: civil(2028, 1, 1, 0, 0, calendar: utc),
            calendar: utc
        )
        assertCivil(leap, 2028, 2, 29, calendar: utc)
    }

    func testMonthEndPaydayClampsAndRestores() {
        let anchor = civil(2026, 1, 31, 9, 0, calendar: utc)
        let february = CountdownMath.nextOccurrence(
            anchor: anchor,
            recurrence: .monthly,
            hasTime: true,
            now: civil(2026, 2, 1, 0, 0, calendar: utc),
            calendar: utc
        )
        assertCivil(february, 2026, 2, 28, hour: 9, calendar: utc)

        let march = CountdownMath.nextOccurrence(
            anchor: anchor,
            recurrence: .monthly,
            hasTime: true,
            now: civil(2026, 3, 1, 0, 0, calendar: utc),
            calendar: utc
        )
        assertCivil(march, 2026, 3, 31, hour: 9, calendar: utc)

        let april = CountdownMath.nextOccurrence(
            anchor: anchor,
            recurrence: .monthly,
            hasTime: true,
            now: civil(2026, 4, 1, 0, 0, calendar: utc),
            calendar: utc
        )
        assertCivil(april, 2026, 4, 30, hour: 9, calendar: utc)

        let staysToday = CountdownMath.nextOccurrence(
            anchor: anchor,
            recurrence: .monthly,
            hasTime: true,
            now: civil(2026, 1, 31, 18, 0, calendar: utc),
            calendar: utc
        )
        assertCivil(staysToday, 2026, 1, 31, hour: 9, calendar: utc)
    }

    func testProgressHalfClampAndRecurringWindow() {
        let created = civil(2026, 1, 1, 0, 0, calendar: utc)
        let target = civil(2026, 1, 11, 0, 0, calendar: utc)
        let midpoint = civil(2026, 1, 6, 0, 0, calendar: utc)
        XCTAssertEqual(
            CountdownMath.progress(createdAt: created, target: target, recurrence: .none, anchor: target, hasTime: false, now: created, calendar: utc),
            0,
            accuracy: 0.001
        )
        XCTAssertEqual(
            CountdownMath.progress(createdAt: created, target: target, recurrence: .none, anchor: target, hasTime: false, now: midpoint, calendar: utc),
            0.5,
            accuracy: 0.001
        )
        XCTAssertEqual(
            CountdownMath.progress(createdAt: created, target: target, recurrence: .none, anchor: target, hasTime: false, now: target, calendar: utc),
            1,
            accuracy: 0.001
        )
        XCTAssertEqual(
            CountdownMath.progress(createdAt: created, target: target, recurrence: .none, anchor: target, hasTime: false, now: civil(2026, 2, 1, 0, 0, calendar: utc), calendar: utc),
            1,
            accuracy: 0.001
        )

        let anchor = civil(2024, 2, 29, 0, 0, calendar: utc)
        let now = Date(timeInterval: civil(2025, 2, 28, 0, 0, calendar: utc).timeIntervalSince(civil(2024, 2, 29, 0, 0, calendar: utc)) / 2, since: civil(2024, 2, 29, 0, 0, calendar: utc))
        let reading = CountdownMath.reading(
            anchor: anchor,
            createdAt: civil(2020, 1, 1, 0, 0, calendar: utc),
            hasTime: false,
            recurrence: .yearly,
            now: now,
            calendar: utc
        )
        XCTAssertEqual(reading.progress, 0.5, accuracy: 0.02)
        XCTAssertEqual(reading.phase, .upcoming)
    }

    func testMilestoneSetDropsDatesAlreadyPassed() {
        let eventDay = civil(2026, 6, 20, 0, 0, calendar: utc)
        let now = civil(2026, 5, 11, 10, 0, calendar: utc)
        let fires = CountdownMath.milestoneFires(
            occurrenceDay: eventDay,
            now: now,
            milestones: FeatureGate.defaultMilestones,
            calendar: utc
        )
        XCTAssertEqual(fires.map(\.daysBefore), [30, 7, 1, 0])
        assertCivil(fires[0].fireAt, 2026, 5, 21, hour: 9, calendar: utc)
        assertCivil(fires[1].fireAt, 2026, 6, 13, hour: 9, calendar: utc)
        assertCivil(fires[2].fireAt, 2026, 6, 19, hour: 9, calendar: utc)
        assertCivil(fires[3].fireAt, 2026, 6, 20, hour: 9, calendar: utc)
    }

    func testMilestoneAfterNineDropsThatMorning() {
        let eventDay = civil(2026, 6, 20, 0, 0, calendar: utc)
        let now = civil(2026, 5, 21, 10, 0, calendar: utc)
        let fires = CountdownMath.milestoneFires(
            occurrenceDay: eventDay,
            now: now,
            milestones: [30, 7, 0],
            calendar: utc
        )
        XCTAssertEqual(fires.map(\.daysBefore), [7, 0])
    }

    func testLiveActivityWindowIsFinalDayAndTheDayItself() {
        let target = civil(2026, 8, 2, 0, 0, calendar: utc)
        let inside = CountdownMath.reading(
            anchor: target,
            createdAt: civil(2026, 7, 1, 0, 0, calendar: utc),
            hasTime: false,
            recurrence: .none,
            now: civil(2026, 8, 1, 12, 0, calendar: utc),
            calendar: utc
        )
        XCTAssertTrue(inside.showsLiveActivity)
        let early = CountdownMath.reading(
            anchor: target,
            createdAt: civil(2026, 7, 1, 0, 0, calendar: utc),
            hasTime: false,
            recurrence: .none,
            now: civil(2026, 7, 20, 12, 0, calendar: utc),
            calendar: utc
        )
        XCTAssertFalse(early.showsLiveActivity)
        let onTheDay = CountdownMath.reading(
            anchor: target,
            createdAt: civil(2026, 7, 1, 0, 0, calendar: utc),
            hasTime: false,
            recurrence: .none,
            now: civil(2026, 8, 2, 18, 0, calendar: utc),
            calendar: utc
        )
        XCTAssertEqual(onTheDay.phase, .today)
        XCTAssertTrue(onTheDay.showsLiveActivity)
    }

    private func civil(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int, calendar: Calendar) -> Date {
        CountdownMath.civilDate(year: year, month: month, day: day, hour: hour, minute: minute, calendar: calendar)
    }

    private func assertCivil(
        _ date: Date,
        _ year: Int,
        _ month: Int,
        _ day: Int,
        hour: Int = 0,
        minute: Int = 0,
        calendar: Calendar,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        XCTAssertEqual(parts.year, year, file: file, line: line)
        XCTAssertEqual(parts.month, month, file: file, line: line)
        XCTAssertEqual(parts.day, day, file: file, line: line)
        XCTAssertEqual(parts.hour, hour, file: file, line: line)
        XCTAssertEqual(parts.minute, minute, file: file, line: line)
    }
}
