import XCTest
import RingdayKit

final class WatchLaunchTests: XCTestCase {
    func testScreenshotScreensBypassTheLockAndRouteGalleryOrDetail() {
        XCTAssertEqual(WatchLaunch.route(screen: "watchgallery", hasAccess: false, didCheck: false), .gallery)
        XCTAssertEqual(WatchLaunch.route(screen: "widgets", hasAccess: false, didCheck: true), .gallery)
        XCTAssertEqual(WatchLaunch.route(screen: "detail", hasAccess: false, didCheck: false), .detail)
        XCTAssertEqual(WatchLaunch.route(screen: "achievements", hasAccess: false, didCheck: false), .achievements)
        XCTAssertEqual(WatchLaunch.route(screen: "list", hasAccess: false, didCheck: false), .list)
        XCTAssertEqual(WatchLaunch.route(screen: "settings", hasAccess: false, didCheck: false), .list)
        XCTAssertEqual(WatchLaunch.route(screen: nil, hasAccess: false, didCheck: false), .checking)
        XCTAssertEqual(WatchLaunch.route(screen: nil, hasAccess: false, didCheck: true), .locked)
        XCTAssertEqual(WatchLaunch.route(screen: nil, hasAccess: true, didCheck: false), .list)
        XCTAssertEqual(WatchLaunch.route(screen: "", hasAccess: false, didCheck: true), .locked)
    }

    func testEmptyScreenshotStoreNeedsLocalizedDemoData() {
        XCTAssertFalse(WatchLaunch.needsDemoSeed(screen: "watchgallery", eventCount: 2, demoData: false, demoCountUpOnly: false))
        XCTAssertTrue(WatchLaunch.needsDemoSeed(screen: "watchgallery", eventCount: 0, demoData: false, demoCountUpOnly: false))
        XCTAssertTrue(WatchLaunch.needsDemoSeed(screen: "detail", eventCount: 0, demoData: false, demoCountUpOnly: false))
        XCTAssertFalse(WatchLaunch.needsDemoSeed(screen: "detail", eventCount: 0, demoData: true, demoCountUpOnly: false))
        XCTAssertFalse(WatchLaunch.needsDemoSeed(screen: "detail", eventCount: 0, demoData: false, demoCountUpOnly: true))
        XCTAssertFalse(WatchLaunch.needsDemoSeed(screen: nil, eventCount: 0, demoData: false, demoCountUpOnly: false))
        XCTAssertFalse(WatchLaunch.needsDemoSeed(screen: "", eventCount: 0, demoData: false, demoCountUpOnly: false))
    }

    func testCountUpFollowsTheNextEventUnlessAskedToLead() {
        XCTAssertFalse(LaunchFlags.watchCountUpFirst)
        let events = ["soon", "trip", "streak", "past"]
        let isStreak: (String) -> Bool = { $0 == "streak" }
        XCTAssertEqual(
            WatchLaunch.orderedEvents(events, isCountUp: isStreak, countUpFirst: false),
            ["soon", "streak", "trip", "past"]
        )
        XCTAssertEqual(
            WatchLaunch.orderedEvents(events, isCountUp: isStreak, countUpFirst: true),
            ["streak", "soon", "trip", "past"]
        )
        XCTAssertEqual(
            WatchLaunch.orderedEvents(["streak"], isCountUp: isStreak, countUpFirst: false),
            ["streak"]
        )
    }
}
