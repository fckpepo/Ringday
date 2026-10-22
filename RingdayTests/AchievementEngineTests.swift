import XCTest
import RingdayKit

final class AchievementEngineTests: XCTestCase {
    private var calendar: Calendar!

    override func setUp() {
        super.setUp()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        self.calendar = calendar
    }

    func testCountUpDayBoundariesAndDayZero() {
        let id = UUID()
        let start = day(2025, 1, 1)
        XCTAssertTrue(unlocked(countUp: id, start: start, now: start).isEmpty)

        let one = shift(start, days: 1)
        XCTAssertEqual(unlocked(countUp: id, start: start, now: one), [AchievementID.countUpDay(id, 1)])
        XCTAssertEqual(unlockDate(countUp: id, start: start, now: one, id: AchievementID.countUpDay(id, 1)), one)

        XCTAssertFalse(unlocked(countUp: id, start: start, now: shift(start, days: 6)).contains(AchievementID.countUpDay(id, 7)))
        XCTAssertTrue(unlocked(countUp: id, start: start, now: shift(start, days: 7)).contains(AchievementID.countUpDay(id, 7)))

        for mark in [30, 100, 180, 365] {
            let before = shift(start, days: mark - 1)
            let on = shift(start, days: mark)
            XCTAssertFalse(unlocked(countUp: id, start: start, now: before).contains(AchievementID.countUpDay(id, mark)), "\(mark)")
            XCTAssertTrue(unlocked(countUp: id, start: start, now: on).contains(AchievementID.countUpDay(id, mark)), "\(mark)")
            XCTAssertEqual(unlockDate(countUp: id, start: start, now: shift(start, days: mark + 3), id: AchievementID.countUpDay(id, mark)), on)
        }
    }

    func testYearlyMilestonesStartAtTwoYears() {
        let id = UUID()
        let start = day(2024, 1, 1)
        let oneYear = day(2025, 1, 1)
        let almostTwo = day(2025, 12, 31)
        let twoYears = day(2026, 1, 1)
        let threeYears = day(2027, 1, 1)

        XCTAssertFalse(unlocked(countUp: id, start: start, now: oneYear).contains(AchievementID.countUpYear(id, 2)))
        XCTAssertFalse(unlocked(countUp: id, start: start, now: oneYear).contains(AchievementID.countUpYear(id, 1)))
        XCTAssertTrue(unlocked(countUp: id, start: start, now: oneYear).contains(AchievementID.countUpDay(id, 365)))
        XCTAssertFalse(unlocked(countUp: id, start: start, now: almostTwo).contains(AchievementID.countUpYear(id, 2)))

        let atTwo = unlocked(countUp: id, start: start, now: twoYears)
        XCTAssertTrue(atTwo.contains(AchievementID.countUpYear(id, 2)))
        XCTAssertFalse(atTwo.contains(AchievementID.countUpYear(id, 3)))
        XCTAssertEqual(unlockDate(countUp: id, start: start, now: threeYears, id: AchievementID.countUpYear(id, 2)), twoYears)

        let atThree = unlocked(countUp: id, start: start, now: threeYears)
        XCTAssertTrue(atThree.contains(AchievementID.countUpYear(id, 2)))
        XCTAssertTrue(atThree.contains(AchievementID.countUpYear(id, 3)))
        XCTAssertEqual(unlockDate(countUp: id, start: start, now: threeYears, id: AchievementID.countUpYear(id, 3)), threeYears)
    }

    func testLeapDayAnniversaryUsesTheClampedCalendarDay() {
        let id = UUID()
        let start = day(2024, 2, 29)
        let before = day(2026, 2, 27)
        let on = day(2026, 2, 28)
        XCTAssertFalse(unlocked(countUp: id, start: start, now: before).contains(AchievementID.countUpYear(id, 2)))
        XCTAssertTrue(unlocked(countUp: id, start: start, now: on).contains(AchievementID.countUpYear(id, 2)))
        XCTAssertEqual(unlockDate(countUp: id, start: start, now: on, id: AchievementID.countUpYear(id, 2)), on)
    }

    func testStreakGapResetsTheRun() {
        let start = day(2026, 3, 1)
        let broken = (0..<4).map { shift(start, days: $0) } + (5..<9).map { shift(start, days: $0) }
        XCTAssertNil(AchievementEngine.firstStreakDate(openDays: broken, length: 7, calendar: calendar))
        XCTAssertTrue(evaluate(events: [], openDays: broken, now: shift(start, days: 10)).isEmpty)

        let week = (0..<7).map { shift(start, days: $0) }
        let earned = AchievementEngine.firstStreakDate(openDays: week, length: 7, calendar: calendar)
        XCTAssertEqual(earned, shift(start, days: 6))
        let unlocks = evaluate(events: [], openDays: week, now: shift(start, days: 20))
        XCTAssertEqual(unlocks.map(\.id), [AchievementID.streak7])
        XCTAssertEqual(unlocks.first?.unlockedAt, shift(start, days: 6))

        let later = week + [shift(start, days: 10), shift(start, days: 11)]
        let again = evaluate(events: [], openDays: later, now: shift(start, days: 11), unlocked: [AchievementID.streak7])
        XCTAssertTrue(again.isEmpty)
    }

    func testCompletedCountsIgnoreCountUpsAndUseTheNthReachedDay() {
        let targets = (0..<4).map { shift(day(2026, 1, 1), days: $0 * 3) }
        var events = targets.map { countdown(UUID(), target: $0, created: shift($0, days: -10)) }
        events.append(AchievementEvent(id: UUID(), kind: .countUp, scheduledDate: day(2020, 1, 1), createdAt: day(2020, 1, 1), recurrence: .none))
        let now = day(2026, 2, 1)
        XCTAssertFalse(evaluate(events: events, now: now).map(\.id).contains(AchievementID.completed5))

        events.append(countdown(UUID(), target: day(2026, 1, 20), created: day(2025, 12, 1)))
        let five = evaluate(events: events, now: now)
        XCTAssertTrue(five.map(\.id).contains(AchievementID.completed5))
        XCTAssertFalse(five.map(\.id).contains(AchievementID.completed10))
        XCTAssertEqual(five.first { $0.id == AchievementID.completed5 }?.unlockedAt, day(2026, 1, 20))

        let more = (0..<6).map { countdown(UUID(), target: shift(day(2025, 6, 1), days: $0), created: day(2025, 1, 1)) }
        let ten = evaluate(events: events + more, now: now)
        XCTAssertTrue(ten.map(\.id).contains(AchievementID.completed10))
        XCTAssertEqual(ten.first { $0.id == AchievementID.firstReached }?.unlockedAt, day(2025, 6, 1))
    }

    func testRecurringYearNeedsAFullCalendarYearAndAStoredCreationDate() {
        let created = day(2024, 3, 1)
        let event = countdown(UUID(), target: day(2026, 3, 1), created: created, recurrence: .yearly)
        XCTAssertFalse(evaluate(events: [event], now: day(2025, 2, 28)).map(\.id).contains(AchievementID.recurringYear))
        let unlocked = evaluate(events: [event], now: day(2025, 3, 1))
        XCTAssertEqual(unlocked.first { $0.id == AchievementID.recurringYear }?.unlockedAt, day(2025, 3, 1))

        let once = countdown(UUID(), target: day(2026, 3, 1), created: created, recurrence: .none)
        XCTAssertFalse(evaluate(events: [once], now: day(2026, 3, 2)).map(\.id).contains(AchievementID.recurringYear))

        let unknown = AchievementEvent(id: UUID(), kind: .countdown, scheduledDate: day(2026, 3, 1), createdAt: nil, recurrence: .yearly)
        XCTAssertFalse(evaluate(events: [unknown], now: day(2026, 4, 1)).map(\.id).contains(AchievementID.recurringYear))
    }

    func testThresholdBoundariesAndBackfillDates() {
        let id = UUID()
        let target = day(2026, 6, 1)
        let created = shift(target, days: -400)
        let event = countdown(id, target: target, created: created)

        let eleven = shift(target, days: -11)
        let atEleven = Set(evaluate(events: [event], now: eleven).map(\.id))
        XCTAssertTrue(atEleven.contains(AchievementID.remaining(id, 100)))
        XCTAssertTrue(atEleven.contains(AchievementID.remaining(id, 30)))
        XCTAssertFalse(atEleven.contains(AchievementID.remaining(id, 10)))
        XCTAssertFalse(atEleven.contains(AchievementID.remaining(id, 1)))
        XCTAssertFalse(atEleven.contains(AchievementID.remaining(id, 0)))

        let ten = shift(target, days: -10)
        let atTen = Set(evaluate(events: [event], now: ten).map(\.id))
        XCTAssertTrue(atTen.contains(AchievementID.remaining(id, 10)))
        XCTAssertFalse(atTen.contains(AchievementID.remaining(id, 1)))

        let skipped = shift(target, days: 15)
        let backfill = evaluate(events: [event], now: skipped)
        for threshold in AchievementID.remainingThresholds {
            let expected = shift(target, days: -threshold)
            XCTAssertEqual(
                backfill.first { $0.id == AchievementID.remaining(id, threshold) }?.unlockedAt,
                expected,
                "threshold \(threshold)"
            )
            XCTAssertNotEqual(backfill.first { $0.id == AchievementID.remaining(id, threshold) }?.unlockedAt, skipped)
        }
        let ids = backfill.map(\.id).filter { AchievementID.remainingValue($0) != nil }
        XCTAssertEqual(AchievementID.mostSignificant(among: ids), AchievementID.remaining(id, 0))
    }

    func testLateCreationDoesNotAwardThresholdsCrossedBeforeTheEventExisted() {
        let id = UUID()
        let today = day(2026, 5, 1)
        let event = countdown(id, target: shift(today, days: 10), created: today)
        let ids = Set(evaluate(events: [event], now: today).map(\.id))
        XCTAssertTrue(ids.contains(AchievementID.remaining(id, 10)))
        XCTAssertFalse(ids.contains(AchievementID.remaining(id, 30)))
        XCTAssertFalse(ids.contains(AchievementID.remaining(id, 100)))
        XCTAssertFalse(ids.contains(AchievementID.remaining(id, 1)))
        XCTAssertEqual(unlocks(events: [event], now: today).first { $0.id == AchievementID.remaining(id, 10) }?.unlockedAt, today)
    }

    func testPlanningAheadBoundaries() {
        let id = UUID()
        let created = day(2026, 1, 1)
        func planned(_ lead: Int, now: Date? = nil) -> Set<String> {
            let event = countdown(id, target: shift(created, days: lead), created: created)
            return Set(evaluate(events: [event], now: now ?? created).map(\.id))
        }
        XCTAssertFalse(planned(99).contains(AchievementID.ahead(id, 100)))
        XCTAssertTrue(planned(100).contains(AchievementID.ahead(id, 100)))
        XCTAssertFalse(planned(100).contains(AchievementID.ahead(id, 365)))
        XCTAssertFalse(planned(364).contains(AchievementID.ahead(id, 365)))
        XCTAssertTrue(planned(365).contains(AchievementID.ahead(id, 365)))
        XCTAssertFalse(planned(999).contains(AchievementID.ahead(id, 1000)))
        XCTAssertTrue(planned(1000).contains(AchievementID.ahead(id, 1000)))
        XCTAssertEqual(
            evaluate(events: [countdown(id, target: shift(created, days: 1000), created: created)], now: shift(created, days: 50))
                .first { $0.id == AchievementID.ahead(id, 1000) }?.unlockedAt,
            created
        )

        let missing = AchievementEvent(id: id, kind: .countdown, scheduledDate: shift(created, days: 1000), createdAt: nil, recurrence: .none)
        XCTAssertFalse(evaluate(events: [missing], now: created).map(\.id).contains(AchievementID.ahead(id, 100)))
    }

    func testFreeProSplitAndCelebrationCoalescing() {
        let event = UUID()
        for mark in AchievementID.countUpDayMarks {
            XCTAssertTrue(AchievementID.isFree(AchievementID.countUpDay(event, mark)))
        }
        XCTAssertTrue(AchievementID.isFree(AchievementID.countUpYear(event, 2)))
        XCTAssertTrue(AchievementID.isFree(AchievementID.countUpYear(event, 8)))
        XCTAssertTrue(AchievementID.isFree(AchievementID.remaining(event, 0)))
        XCTAssertTrue(AchievementID.isFree(AchievementID.remaining(event, 10)))
        for days in [100, 30, 1] {
            XCTAssertFalse(AchievementID.isFree(AchievementID.remaining(event, days)))
        }
        for days in AchievementID.planningMarks {
            XCTAssertFalse(AchievementID.isFree(AchievementID.ahead(event, days)))
        }
        for id in AchievementID.globals {
            XCTAssertFalse(AchievementID.isFree(id))
        }

        let target = day(2026, 8, 1)
        let countdownEvent = countdown(event, target: target, created: shift(target, days: -400))
        let unlocks = evaluate(events: [countdownEvent], now: shift(target, days: 2))
        var ledger = AchievementLedger.empty
        XCTAssertEqual(ledger.merge(unlocks).count, unlocks.count)
        let visible = Set(ledger.pendingIDs(isEntitled: false))
        XCTAssertEqual(visible, [AchievementID.remaining(event, 0), AchievementID.remaining(event, 10)])
        XCTAssertEqual(AchievementID.mostSignificant(among: Array(visible)), AchievementID.remaining(event, 0))
        ledger.markCelebrated(Array(visible))
        XCTAssertTrue(ledger.pendingIDs(isEntitled: false).isEmpty)
        XCTAssertFalse(ledger.pendingIDs(isEntitled: true).isEmpty)
        XCTAssertTrue(ledger.record(AchievementID.remaining(event, 100))?.celebrated == false)
    }

    func testPersistenceRoundTripKeepsUnlockDates() {
        let suite = "ringday-achievements-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let when = day(2026, 4, 2)
        let ledger = AchievementLedger(
            records: [AchievementRecord(id: AchievementID.streak7, unlockedAt: when, celebrated: false)],
            openDays: [day(2026, 4, 1), when],
            didShare: true,
            widgetInstalled: false
        )
        ledger.save(defaults: defaults)
        let loaded = AchievementLedger.load(defaults: defaults)
        XCTAssertEqual(loaded, ledger)
        XCTAssertEqual(loaded.records.first?.unlockedAt, when)
    }

    func testWidgetUnlocksMergeWithoutDuplicates() {
        let suite = "ringday-widget-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let eventID = UUID()
        let target = day(2026, 6, 1)
        let created = shift(target, days: -400)
        let snapshot = WidgetSnapshot(
            events: [
                WidgetEvent(
                    id: eventID,
                    name: "Viagem",
                    symbolRaw: "sf:airplane",
                    paletteID: "sunset",
                    scheduledDate: target,
                    createdAt: created,
                    hasTime: false,
                    month: 6,
                    day: 1,
                    hour: 0,
                    minute: 0,
                    anchorYear: 2026,
                    recurrenceRaw: Recurrence.none.rawValue,
                    photoRelativePath: nil,
                    checklistDone: 0,
                    checklistTotal: 0
                )
            ],
            isUnlocked: false,
            themeID: CountdownTheme.system.rawValue,
            unitRaw: DisplayUnit.days.rawValue,
            styleRaw: WidgetStyle.classic.rawValue,
            updatedAt: target
        )
        AchievementRefresh.evaluateWidgetSnapshot(snapshot, now: shift(target, days: 4), defaults: defaults, calendar: calendar)
        let first = AchievementLedger.load(defaults: defaults)
        let arrived = first.record(AchievementID.remaining(eventID, 0))
        XCTAssertEqual(arrived?.unlockedAt, target)
        XCTAssertEqual(arrived?.celebrated, false)
        let count = first.records.count
        AchievementRefresh.evaluateWidgetSnapshot(snapshot, now: shift(target, days: 20), defaults: defaults, calendar: calendar)
        let second = AchievementLedger.load(defaults: defaults)
        XCTAssertEqual(second.records.count, count)
        XCTAssertEqual(second.record(AchievementID.remaining(eventID, 0))?.unlockedAt, target)

        var merged = second
        let again = merged.merge([AchievementUnlock(id: AchievementID.remaining(eventID, 0), unlockedAt: shift(target, days: 20))])
        XCTAssertTrue(again.isEmpty)
        XCTAssertEqual(merged.records.count, count)
    }

    func testOldSyncPayloadWithoutAchievementsDecodesEmpty() throws {
        let payload = """
        {"didCompleteOnboarding":true,"events":[],"isUnlocked":false,"origin":"iphone","sentAt":0,"styleRaw":"classic","themeID":"system","unitRaw":"days"}
        """.data(using: .utf8)!
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        let envelope = try decoder.decode(SyncEnvelope.self, from: payload)
        XCTAssertEqual(envelope.achievements, [])
    }

    func testFirstEvaluationAwardsTenDaysAndStaysStable() {
        let id = UUID()
        let today = day(2026, 10, 22)
        let event = countdown(id, target: shift(today, days: 10), created: today)
        let badge = AchievementID.remaining(id, 10)
        let first = AchievementRefresh.merging(
            .empty,
            events: [event],
            now: today,
            calendar: calendar,
            recordOpen: true
        )
        XCTAssertEqual(first.records.filter { $0.id == badge }.count, 1)
        XCTAssertEqual(first.record(badge)?.unlockedAt, today)
        let second = AchievementRefresh.merging(
            first,
            events: [event],
            now: today,
            calendar: calendar,
            recordOpen: true
        )
        XCTAssertEqual(second, first)
        XCTAssertEqual(second.record(badge)?.unlockedAt, today)
    }

    func testLedgerKeepsOneRecordPerAchievementAndEvent() {
        let event = UUID()
        let other = UUID()
        let early = day(2026, 1, 1)
        let late = day(2026, 6, 1)
        let arrived = AchievementID.remaining(event, 0)
        var ledger = AchievementLedger(
            records: [
                AchievementRecord(id: arrived, unlockedAt: late, celebrated: false),
                AchievementRecord(id: arrived.lowercased(), unlockedAt: early, celebrated: true),
                AchievementRecord(id: AchievementID.remaining(other, 0), unlockedAt: early, celebrated: false)
            ],
            openDays: [],
            didShare: false,
            widgetInstalled: false
        )
        ledger.dedupe()
        XCTAssertEqual(ledger.records.count, 2)
        XCTAssertEqual(ledger.record(arrived)?.unlockedAt, early)
        XCTAssertEqual(ledger.record(arrived)?.celebrated, true)
        XCTAssertEqual(ledger.record(arrived)?.id, arrived)
        XCTAssertNotNil(ledger.record(AchievementID.remaining(other, 0)))
        ledger.merge([AchievementUnlock(id: arrived, unlockedAt: late)])
        XCTAssertEqual(ledger.records.filter { AchievementID.canonical($0.id) == arrived }.count, 1)
        XCTAssertEqual(ledger.record(arrived)?.unlockedAt, early)
    }

    func testShareAndWidgetFlagsAndFirstCountdown() {
        XCTAssertTrue(evaluate(events: [], now: day(2026, 1, 8), share: true).map(\.id).contains(AchievementID.share))
        XCTAssertFalse(evaluate(events: [], now: day(2026, 1, 8)).map(\.id).contains(AchievementID.share))
        XCTAssertTrue(evaluate(events: [], now: day(2026, 1, 8), widget: true).map(\.id).contains(AchievementID.widget))

        let created = day(2024, 5, 2)
        let event = countdown(UUID(), target: day(2026, 12, 1), created: created)
        XCTAssertEqual(evaluate(events: [event], now: day(2026, 1, 1)).first { $0.id == AchievementID.firstCreated }?.unlockedAt, created)
        XCTAssertFalse(evaluate(events: [event], now: day(2026, 1, 1)).map(\.id).contains(AchievementID.firstReached))
        let countUpOnly = AchievementEvent(id: UUID(), kind: .countUp, scheduledDate: created, createdAt: created, recurrence: .none)
        XCTAssertFalse(evaluate(events: [countUpOnly], now: day(2026, 1, 1)).map(\.id).contains(AchievementID.firstCreated))
    }

    private func unlocked(countUp id: UUID, start: Date, now: Date) -> Set<String> {
        Set(evaluate(events: [AchievementEvent(id: id, kind: .countUp, scheduledDate: start, createdAt: start, recurrence: .none)], now: now).map(\.id))
    }

    private func unlockDate(countUp id: UUID, start: Date, now: Date, id badge: String) -> Date? {
        evaluate(events: [AchievementEvent(id: id, kind: .countUp, scheduledDate: start, createdAt: start, recurrence: .none)], now: now)
            .first { $0.id == badge }?.unlockedAt
    }

    private func unlocks(events: [AchievementEvent], now: Date) -> [AchievementUnlock] {
        evaluate(events: events, now: now)
    }

    private func evaluate(
        events: [AchievementEvent],
        openDays: [Date] = [],
        now: Date,
        share: Bool = false,
        widget: Bool = false,
        unlocked: Set<String> = []
    ) -> [AchievementUnlock] {
        AchievementEngine.evaluate(
            AchievementState(
                events: events,
                openDays: openDays,
                didShare: share,
                widgetInstalled: widget,
                unlockedIDs: unlocked
            ),
            now: now,
            calendar: calendar
        )
    }

    private func countdown(_ id: UUID, target: Date, created: Date?, recurrence: Recurrence = .none) -> AchievementEvent {
        AchievementEvent(id: id, kind: .countdown, scheduledDate: target, createdAt: created, recurrence: recurrence)
    }

    private func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private func shift(_ date: Date, days: Int) -> Date {
        calendar.startOfDay(for: calendar.date(byAdding: .day, value: days, to: date)!)
    }
}
