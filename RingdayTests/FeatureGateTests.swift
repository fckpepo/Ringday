import XCTest
import RingdayKit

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
        XCTAssertEqual(FeatureGate.resolvedRecurrence(.yearly, isUnlocked: false), .yearly)
        XCTAssertEqual(FeatureGate.resolvedRecurrence(.monthly, isUnlocked: false), .monthly)
        XCTAssertEqual(FeatureGate.resolvedRecurrence(.yearly, isUnlocked: true), .yearly)
        XCTAssertEqual(FeatureGate.resolvedStyle(.ring, isUnlocked: false), .ring)
        XCTAssertEqual(FeatureGate.resolvedStyle(.classic, isUnlocked: false), .classic)
        XCTAssertEqual(FeatureGate.resolvedStyle(.minimal, isUnlocked: false), .classic)
        XCTAssertEqual(FeatureGate.resolvedStyle(.photo, isUnlocked: false), .classic)
        XCTAssertEqual(FeatureGate.resolvedStyle(.bold, isUnlocked: false), .classic)
        XCTAssertEqual(FeatureGate.resolvedStyle(.photo, isUnlocked: true), .photo)
        XCTAssertEqual(FeatureGate.resolvedStyle(.minimal, isUnlocked: true), .minimal)
        XCTAssertEqual(FeatureGate.resolvedTheme(.serif, isUnlocked: false), .system)
        XCTAssertEqual(FeatureGate.resolvedTheme(.mono, isUnlocked: true), .mono)
        XCTAssertEqual(FeatureGate.milestones(custom: [3, 1, 0], isUnlocked: false), FeatureGate.defaultMilestones)
        XCTAssertEqual(FeatureGate.milestones(custom: [3, 1, 0, 3], isUnlocked: true), [3, 1, 0])
        XCTAssertEqual(FeatureGate.milestones(custom: nil, isUnlocked: true), FeatureGate.defaultMilestones)
        XCTAssertTrue(FeatureGate.showsWatermark(isUnlocked: false))
        XCTAssertFalse(FeatureGate.showsWatermark(isUnlocked: true))
        XCTAssertTrue(WidgetStyle.ring.isFree)
        XCTAssertTrue(WidgetStyle.classic.isFree)
        XCTAssertFalse(WidgetStyle.minimal.isFree)
        XCTAssertFalse(WidgetStyle.photo.isFree)
        XCTAssertFalse(WidgetStyle.bold.isFree)
        for feature in Feature.allCases where feature.isPro {
            XCTAssertFalse(Entitlement.allows(feature, isUnlocked: false))
            XCTAssertTrue(Entitlement.allows(feature, isUnlocked: true))
        }
        for feature in Feature.allCases where !feature.isPro {
            XCTAssertTrue(Entitlement.allows(feature, isUnlocked: false))
            XCTAssertTrue(Entitlement.allows(feature, isUnlocked: true))
        }
    }

    func testFourthActiveCountdownAndListedFeatures() {
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 2, isUnlocked: false))
        XCTAssertFalse(FeatureGate.canCreate(activeCount: 3, isUnlocked: false))
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 3, isUnlocked: true))
        XCTAssertFalse(FeatureGate.countsTowardLimit(.past))
        XCTAssertTrue(FeatureGate.countsTowardLimit(.today))
        XCTAssertTrue(FeatureGate.countsTowardLimit(.upcoming))

        let pro: Set<Feature> = [
            .unlimitedEvents, .watch, .minimalStyle, .photoStyle, .boldStyle,
            .photoBackground, .themes, .liveActivity, .customMilestones,
            .checklists, .upcomingWidget, .cleanShare
        ]
        XCTAssertEqual(Set(Feature.allCases.filter(\.isPro)), pro)
        for feature in pro {
            XCTAssertFalse(Entitlement.allows(feature, isUnlocked: false))
            XCTAssertFalse(FeatureGate.allows(feature, isUnlocked: false))
            XCTAssertTrue(Entitlement.allows(feature, isUnlocked: true))
            XCTAssertTrue(FeatureGate.allows(feature, isUnlocked: true))
        }
        XCTAssertFalse(Feature.classicStyle.isPro)
        XCTAssertFalse(Feature.ringStyle.isPro)
        XCTAssertTrue(Entitlement.allows(.classicStyle, isUnlocked: false))
        XCTAssertTrue(Entitlement.allows(.ringStyle, isUnlocked: false))
        XCTAssertTrue(WidgetStyle.classic.isFree)
        XCTAssertTrue(WidgetStyle.ring.isFree)
        XCTAssertFalse(WidgetStyle.minimal.isFree)
        XCTAssertFalse(WidgetStyle.photo.isFree)
        XCTAssertFalse(WidgetStyle.bold.isFree)
    }

    func testRecurrenceRollsWithoutUnlock() {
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
        XCTAssertEqual(locked.phase, .upcoming)
        let unlocked = CountdownMath.reading(input: input, isUnlocked: true, now: now, calendar: calendar)
        XCTAssertEqual(unlocked.phase, .upcoming)
        XCTAssertEqual(locked.target, unlocked.target)
        let parts = calendar.dateComponents([.year, .month, .day], from: unlocked.target)
        XCTAssertEqual(parts.year, 2025)
        XCTAssertEqual(parts.month, 2)
        XCTAssertEqual(parts.day, 28)
    }
}
