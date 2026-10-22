import XCTest
import FaltamKit

final class FeatureGateTests: XCTestCase {
    func testFreeTierCountsOnlyActiveEvents() {
        XCTAssertTrue(FeatureGate.countsTowardLimit(.upcoming))
        XCTAssertTrue(FeatureGate.countsTowardLimit(.today))
        XCTAssertFalse(FeatureGate.countsTowardLimit(.past))
        XCTAssertEqual(FeatureGate.freeEventLimit, 3)
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 2, isUnlocked: false))
        XCTAssertFalse(FeatureGate.canCreate(activeCount: 3, isUnlocked: false))
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 3, isUnlocked: true))
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 40, isUnlocked: true))
    }

    func testEntitlementGatesPremiumBehavior() {
        XCTAssertEqual(FeatureGate.resolvedRecurrence(.yearly, isUnlocked: false), .none)
        XCTAssertEqual(FeatureGate.resolvedRecurrence(.monthly, isUnlocked: false), .none)
        XCTAssertEqual(FeatureGate.resolvedRecurrence(.yearly, isUnlocked: true), .yearly)
        XCTAssertEqual(FeatureGate.resolvedStyle(.photo, isUnlocked: false), .classic)
        XCTAssertEqual(FeatureGate.resolvedStyle(.bold, isUnlocked: false), .classic)
        XCTAssertEqual(FeatureGate.resolvedStyle(.photo, isUnlocked: true), .photo)
        XCTAssertEqual(FeatureGate.resolvedStyle(.classic, isUnlocked: false), .classic)
        XCTAssertEqual(FeatureGate.resolvedTheme(.serif, isUnlocked: false), .system)
        XCTAssertEqual(FeatureGate.resolvedTheme(.mono, isUnlocked: true), .mono)
        XCTAssertEqual(FeatureGate.milestones(custom: [3, 1, 0], isUnlocked: false), FeatureGate.defaultMilestones)
        XCTAssertEqual(FeatureGate.milestones(custom: [3, 1, 0, 3], isUnlocked: true), [3, 1, 0])
        XCTAssertEqual(FeatureGate.milestones(custom: nil, isUnlocked: true), FeatureGate.defaultMilestones)
        XCTAssertTrue(FeatureGate.showsWatermark(isUnlocked: false))
        XCTAssertFalse(FeatureGate.showsWatermark(isUnlocked: true))
        for feature in PremiumFeature.allCases {
            XCTAssertFalse(FeatureGate.allows(feature, isUnlocked: false))
            XCTAssertTrue(FeatureGate.allows(feature, isUnlocked: true))
        }
    }

    func testLockedRecurrenceDoesNotRollAPastAnchor() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let anchor = CountdownMath.civilDate(year: 2024, month: 2, day: 29, calendar: calendar)
        let now = CountdownMath.civilDate(year: 2025, month: 1, day: 1, calendar: calendar)
        let input = CountdownInput(
            scheduledDate: anchor,
            createdAt: anchor,
            hasTime: false,
            month: 2,
            day: 29,
            hour: 0,
            minute: 0,
            anchorYear: 2024,
            recurrence: .yearly
        )
        let locked = CountdownMath.reading(input: input, isUnlocked: false, now: now, calendar: calendar)
        XCTAssertEqual(locked.phase, .past)
        let unlocked = CountdownMath.reading(input: input, isUnlocked: true, now: now, calendar: calendar)
        XCTAssertEqual(unlocked.phase, .upcoming)
        let parts = calendar.dateComponents([.year, .month, .day], from: unlocked.target)
        XCTAssertEqual(parts.year, 2025)
        XCTAssertEqual(parts.month, 2)
        XCTAssertEqual(parts.day, 28)
    }
}
