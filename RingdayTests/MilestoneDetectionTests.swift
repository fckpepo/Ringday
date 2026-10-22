import XCTest
import RingdayKit

final class MilestoneDetectionTests: XCTestCase {
    private var utc: Calendar { calendar(secondsFromGMT: 0) }

    func testCountdownNextMarkDropsPassedMorningsAndKeepsTheEventDay() {
        let eventDay = civil(2026, 6, 20, 0, 0, calendar: utc)
        let beforeSeven = civil(2026, 6, 13, 8, 0, calendar: utc)
        let upcoming = CountdownMath.milestoneFires(
            occurrenceDay: eventDay,
            now: beforeSeven,
            milestones: FeatureGate.defaultMilestones,
            calendar: utc
        )
        XCTAssertEqual(upcoming.map(\.daysBefore), [7, 1, 0])
        assertCivil(upcoming[0].fireAt, 2026, 6, 13, hour: 9, calendar: utc)

        let afterSeven = civil(2026, 6, 13, 10, 0, calendar: utc)
        let later = CountdownMath.milestoneFires(
            occurrenceDay: eventDay,
            now: afterSeven,
            milestones: FeatureGate.defaultMilestones,
            calendar: utc
        )
        XCTAssertEqual(later.map(\.daysBefore), [1, 0])

        let eventMorning = civil(2026, 6, 20, 8, 30, calendar: utc)
        let onTheDay = CountdownMath.milestoneFires(
            occurrenceDay: eventDay,
            now: eventMorning,
            milestones: [0],
            calendar: utc
        )
        XCTAssertEqual(onTheDay.map(\.daysBefore), [0])
        assertCivil(onTheDay[0].fireAt, 2026, 6, 20, hour: 9, calendar: utc)
    }

    func testCountdownReadingDoesNotInventACountUpMark() {
        let reading = CountdownMath.reading(
            anchor: civil(2026, 8, 2, 0, 0, calendar: utc),
            createdAt: civil(2026, 7, 1, 0, 0, calendar: utc),
            hasTime: false,
            recurrence: .none,
            now: civil(2026, 7, 20, 12, 0, calendar: utc),
            calendar: utc
        )
        XCTAssertEqual(reading.kind, .countdown)
        XCTAssertEqual(reading.nextMilestoneElapsed, 0)
        XCTAssertEqual(reading.nextMilestoneYears, 0)
        XCTAssertNil(reading.nextMilestoneDate)
        XCTAssertFalse(reading.showsLiveActivity)
    }

    func testCountUpNextMarkAndLiveActivityFollowTheDay() {
        let start = civil(2026, 1, 1, 23, 40, calendar: utc)
        let daySix = CountdownMath.countUpReading(start: start, now: civil(2026, 1, 7, 18, 0, calendar: utc), calendar: utc)
        XCTAssertEqual(daySix.days, 6)
        XCTAssertEqual(daySix.nextMilestoneElapsed, 7)
        XCTAssertEqual(daySix.nextMilestoneYears, 0)
        assertCivil(daySix.nextMilestoneDate ?? .distantPast, 2026, 1, 8, calendar: utc)
        XCTAssertFalse(daySix.showsLiveActivity)

        let daySeven = CountdownMath.countUpReading(start: start, now: civil(2026, 1, 8, 8, 0, calendar: utc), calendar: utc)
        XCTAssertEqual(daySeven.days, 7)
        XCTAssertTrue(daySeven.showsLiveActivity)
        XCTAssertEqual(daySeven.nextMilestoneElapsed, 30)
        XCTAssertEqual(daySeven.nextMilestoneYears, 0)
        assertCivil(daySeven.nextMilestoneDate ?? .distantPast, 2026, 1, 31, calendar: utc)
    }

    func testCountUpAnniversaryIsTheMarkAndTheNextOneFollowsIt() {
        let start = civil(2026, 1, 1, 12, 0, calendar: utc)
        let anniversary = CountdownMath.countUpReading(start: start, now: civil(2027, 1, 1, 8, 0, calendar: utc), calendar: utc)
        XCTAssertEqual(anniversary.days, 365)
        XCTAssertEqual(CountdownMath.countUpAnniversaryYears(start: start, now: civil(2027, 1, 1, 8, 0, calendar: utc), calendar: utc), 1)
        XCTAssertTrue(anniversary.showsLiveActivity)
        XCTAssertEqual(anniversary.nextMilestoneYears, 2)
        assertCivil(anniversary.nextMilestoneDate ?? .distantPast, 2028, 1, 1, calendar: utc)

        let fires = CountdownMath.countUpMilestoneFires(start: start, now: civil(2027, 1, 1, 8, 0, calendar: utc), calendar: utc, anniversaryLimit: 2)
        let today = fires.filter { fire in
            let parts = utc.dateComponents([.year, .month, .day], from: fire.fireAt)
            return parts.year == 2027 && parts.month == 1 && parts.day == 1
        }
        XCTAssertEqual(today.count, 1)
        XCTAssertEqual(today.first?.anniversaryYears, 1)

        let leapStart = civil(2024, 2, 29, 18, 0, calendar: utc)
        let leapDay = civil(2025, 2, 28, 15, 0, calendar: utc)
        XCTAssertEqual(CountdownMath.elapsedDays(from: leapStart, to: leapDay, calendar: utc), 365)
        XCTAssertEqual(CountdownMath.countUpAnniversaryYears(start: leapStart, now: leapDay, calendar: utc), 1)
        let leapReading = CountdownMath.countUpReading(start: leapStart, now: leapDay, calendar: utc)
        XCTAssertTrue(leapReading.showsLiveActivity)
        XCTAssertEqual(leapReading.nextMilestoneYears, 2)
        assertCivil(leapReading.nextMilestoneDate ?? .distantPast, 2026, 2, 28, calendar: utc)
    }

    private func calendar(secondsFromGMT: Int) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: secondsFromGMT)!
        calendar.locale = Locale(identifier: "en_US_POSIX")
        return calendar
    }

    private func civil(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int, calendar: Calendar) -> Date {
        CountdownMath.civilDate(year: year, month: month, day: day, hour: hour, minute: minute, calendar: calendar)
    }

    private func assertCivil(_ date: Date, _ year: Int, _ month: Int, _ day: Int, hour: Int? = nil, calendar: Calendar, file: StaticString = #filePath, line: UInt = #line) {
        let parts = calendar.dateComponents([.year, .month, .day, .hour], from: date)
        XCTAssertEqual(parts.year, year, file: file, line: line)
        XCTAssertEqual(parts.month, month, file: file, line: line)
        XCTAssertEqual(parts.day, day, file: file, line: line)
        if let hour {
            XCTAssertEqual(parts.hour, hour, file: file, line: line)
        }
    }
}
