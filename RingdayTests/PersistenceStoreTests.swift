import XCTest
import RingdayKit

@MainActor
final class PersistenceStoreTests: XCTestCase {
    func testFileStoreSavesAndReloadsEventsSettingsAndChecklist() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("ringday-store-\(UUID().uuidString)", isDirectory: true)
        let url = folder.appendingPathComponent("Ringday.store")
        defer { try? FileManager.default.removeItem(at: folder) }

        let kept = UUID()
        let removed = UUID()
        try writeStore(at: url, kept: kept, removed: removed)
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))

        let loaded = try readStore(at: url)
        XCTAssertEqual(loaded.names, ["Formatura", "sem fumar"])
        XCTAssertFalse(loaded.ids.contains(removed))
        XCTAssertEqual(loaded.ids.first, kept)
        XCTAssertEqual(loaded.kinds, [.countdown, .countUp])
        XCTAssertEqual(loaded.unit, .weeks)
        XCTAssertEqual(loaded.theme, .serif)
        XCTAssertEqual(loaded.style, .bold)
        XCTAssertTrue(loaded.onboarding)
        XCTAssertFalse(loaded.unlocked)
        XCTAssertEqual(loaded.checklist, ["Passaporte", "Mala"])
        XCTAssertEqual(loaded.milestones, [7, 1, 0])
        XCTAssertFalse(loaded.countUpHasTime)
        XCTAssertEqual(loaded.countUpRecurrence, .none)
        XCTAssertEqual(loaded.countUpDay, DateComponents(year: 2020, month: 1, day: 10))
    }

    private func writeStore(at url: URL, kept: UUID, removed: UUID) throws {
        let calendar = utcCalendar()
        let container = try SharedDatabase.makeContainer(at: url)
        let library = CountdownLibrary(container: container, usingMemoryStore: false)
        library.setUnlocked(true)
        library.setUnit(.weeks)
        library.setTheme(.serif)
        library.setWidgetStyle(.bold)
        library.setOnboardingComplete(true)

        let countdown = EventDraft(
            name: "Formatura",
            scheduledDate: calendar.date(from: DateComponents(year: 2027, month: 6, day: 1, hour: 18, minute: 30))!,
            hasTime: true,
            symbolRaw: "emoji:🎓",
            paletteID: "sunset",
            recurrence: .yearly,
            milestones: [1, 7, 0, 7],
            checklistTitles: ["Passaporte", "Mala"]
        )
        let countUp = EventDraft(
            name: "sem fumar",
            scheduledDate: calendar.date(from: DateComponents(year: 2020, month: 1, day: 10, hour: 23))!,
            symbolRaw: "emoji:🚭",
            paletteID: EventPalette.defaultID,
            recurrence: .monthly,
            kind: .countUp
        )
        let extra = EventDraft(name: "Extra", scheduledDate: calendar.date(from: DateComponents(year: 2028, month: 1, day: 1))!)
        XCTAssertEqual(library.create(countdown, id: kept, calendar: calendar), .saved(kept))
        guard case .saved = library.create(countUp, calendar: calendar) else {
            XCTFail("count-up was not saved")
            return
        }
        let extraID = try XCTUnwrap(savedID(library.create(extra, id: removed, calendar: calendar)))
        XCTAssertEqual(extraID, removed)
        library.delete(id: removed)
        XCTAssertNil(library.event(id: removed))
    }

    private func readStore(at url: URL) throws -> LoadedStore {
        let calendar = utcCalendar()
        let container = try SharedDatabase.makeContainer(at: url)
        let library = CountdownLibrary(container: container, usingMemoryStore: false)
        let events = library.events.sorted { $0.name < $1.name }
        let countdown = try XCTUnwrap(events.first { $0.kind == .countdown })
        let countUp = try XCTUnwrap(events.first { $0.kind == .countUp })
        let parts = calendar.dateComponents([.year, .month, .day], from: countUp.scheduledDate)
        return LoadedStore(
            names: events.map(\.name),
            ids: events.map(\.id),
            kinds: events.map(\.kind),
            unit: library.unit,
            theme: library.theme,
            style: library.widgetStyle,
            onboarding: library.didCompleteOnboarding,
            unlocked: library.isUnlocked,
            checklist: countdown.checklistSorted.map(\.title),
            milestones: countdown.milestoneList ?? [],
            countUpHasTime: countUp.hasTime,
            countUpRecurrence: countUp.recurrence,
            countUpDay: parts
        )
    }

    private func savedID(_ result: SaveResult) -> UUID? {
        if case .saved(let id) = result { return id }
        return nil
    }

    private func utcCalendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }
}

private struct LoadedStore {
    var names: [String]
    var ids: [UUID]
    var kinds: [EventKind]
    var unit: DisplayUnit
    var theme: CountdownTheme
    var style: WidgetStyle
    var onboarding: Bool
    var unlocked: Bool
    var checklist: [String]
    var milestones: [Int]
    var countUpHasTime: Bool
    var countUpRecurrence: Recurrence
    var countUpDay: DateComponents
}
