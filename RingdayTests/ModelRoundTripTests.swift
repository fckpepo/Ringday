import XCTest
import RingdayKit

final class ModelRoundTripTests: XCTestCase {
    func testWidgetEventRoundTripKeepsCountUpAndLegacyKindIsCountdown() throws {
        let event = sampleWidget(kind: .countUp)
        let decoder = jsonDecoder()
        let encoded = try jsonEncoder().encode(event)
        let decoded = try decoder.decode(WidgetEvent.self, from: encoded)
        XCTAssertEqual(decoded, event)
        XCTAssertEqual(decoded.kind, .countUp)

        let legacy = try decoder.decode(WidgetEvent.self, from: try removing(key: "kindRaw", from: encoded))
        XCTAssertEqual(legacy.kind, .countdown)
        XCTAssertEqual(legacy.name, event.name)
        XCTAssertEqual(legacy.id, event.id)
        XCTAssertEqual(legacy.recurrence, .yearly)
        XCTAssertEqual(legacy.checklistDone, 1)
        XCTAssertEqual(legacy.checklistTotal, 3)

        var unknown = event
        unknown.kindRaw = "streak"
        let stored = try decoder.decode(WidgetEvent.self, from: try jsonEncoder().encode(unknown))
        XCTAssertEqual(stored.kindRaw, "streak")
        XCTAssertEqual(stored.kind, .countdown)
    }

    func testEventPayloadRoundTripKeepsChecklistAndLegacyKindIsCountdown() throws {
        let payload = EventPayload(
            id: UUID(),
            name: "Viagem",
            scheduledDate: Date(timeIntervalSince1970: 1_800_000_000),
            hasTime: true,
            month: 6,
            day: 2,
            hour: 9,
            minute: 30,
            anchorYear: 2027,
            symbolRaw: "emoji:✈️",
            paletteID: "sunset",
            recurrenceRaw: Recurrence.monthly.rawValue,
            kindRaw: EventKind.countUp.rawValue,
            createdAt: Date(timeIntervalSince1970: 1_700_000_000),
            customMilestonesRaw: "30,7,1",
            celebratedKey: "2026-10-22",
            checklist: [
                ChecklistPayload(id: UUID(), title: "Passaporte", isDone: true, sortIndex: 0),
                ChecklistPayload(id: UUID(), title: "Mala", isDone: false, sortIndex: 1)
            ]
        )
        let decoder = jsonDecoder()
        let encoded = try jsonEncoder().encode(payload)
        let decoded = try decoder.decode(EventPayload.self, from: encoded)
        XCTAssertEqual(decoded, payload)
        XCTAssertEqual(decoded.kind, .countUp)
        XCTAssertEqual(decoded.checklist.map(\.title), ["Passaporte", "Mala"])

        let legacy = try decoder.decode(EventPayload.self, from: try removing(key: "kindRaw", from: encoded))
        XCTAssertEqual(legacy.kind, .countdown)
        XCTAssertEqual(legacy.checklist, payload.checklist)
        XCTAssertEqual(legacy.customMilestonesRaw, "30,7,1")
        XCTAssertEqual(legacy.celebratedKey, payload.celebratedKey)
    }

    func testContentStateRoundTripAndLegacyHeadline() throws {
        let state = CountdownActivityAttributes.ContentState(
            days: 12,
            hours: 0,
            minutes: 5,
            phaseRaw: CountdownPhase.upcoming.rawValue,
            target: Date(timeIntervalSince1970: 1_800_000_000),
            name: "sem fumar",
            headlineText: "12 dias"
        )
        let decoder = jsonDecoder()
        let encoded = try jsonEncoder().encode(state)
        let decoded = try decoder.decode(CountdownActivityAttributes.ContentState.self, from: encoded)
        XCTAssertEqual(decoded, state)

        let legacy = try decoder.decode(
            CountdownActivityAttributes.ContentState.self,
            from: try removing(keys: ["headlineText", "minutes"], from: encoded)
        )
        XCTAssertEqual(legacy.headlineText, "")
        XCTAssertEqual(legacy.minutes, 0)
        XCTAssertEqual(legacy.days, 12)
        XCTAssertEqual(legacy.name, "sem fumar")
        XCTAssertEqual(legacy.phase, .upcoming)
    }

    func testSwiftDataModelDefaultsMissingKindToCountdown() {
        let created = Date(timeIntervalSince1970: 1_700_000_000)
        let event = CountdownEvent(
            name: "Antigo",
            scheduledDate: created,
            hasTime: false,
            month: 1,
            day: 2,
            hour: 0,
            minute: 0,
            anchorYear: 2024,
            symbolRaw: "emoji:✨",
            paletteID: "ink",
            recurrenceRaw: Recurrence.none.rawValue,
            createdAt: created
        )
        XCTAssertEqual(event.kind, .countdown)
        XCTAssertEqual(event.kindRaw, EventKind.countdown.rawValue)
    }

    func testWidgetSnapshotStoreRoundTripAndLegacyKind() throws {
        let suite = "io.mietto.ringday.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }

        let event = sampleWidget(kind: .countUp)
        var snapshot = WidgetSnapshot.empty
        snapshot.events = [event]
        snapshot.isUnlocked = true
        snapshot.themeID = CountdownTheme.serif.rawValue
        snapshot.unitRaw = DisplayUnit.weeks.rawValue
        snapshot.styleRaw = WidgetStyle.bold.rawValue
        snapshot.updatedAt = Date(timeIntervalSince1970: 1_800_000_000)
        snapshot.save(defaults: defaults)
        let loaded = WidgetSnapshot.load(defaults: defaults)
        XCTAssertEqual(loaded.events, [event])
        XCTAssertEqual(loaded.style, .bold)
        XCTAssertEqual(loaded.unit, .weeks)
        XCTAssertEqual(loaded.theme, .serif)
        XCTAssertTrue(loaded.isUnlocked)

        let stripped = try removing(key: "kindRaw", fromEventAt: 0, in: try XCTUnwrap(defaults.data(forKey: WidgetSnapshot.storageKey)))
        defaults.set(stripped, forKey: WidgetSnapshot.storageKey)
        let legacy = WidgetSnapshot.load(defaults: defaults)
        XCTAssertEqual(legacy.events.count, 1)
        XCTAssertEqual(legacy.events[0].kind, .countdown)
        XCTAssertEqual(legacy.events[0].name, event.name)
        XCTAssertEqual(legacy.style, .bold)
    }

    private func sampleWidget(kind: EventKind) -> WidgetEvent {
        WidgetEvent(
            id: UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!,
            name: "Viagem",
            symbolRaw: "emoji:✈️",
            paletteID: "sunset",
            scheduledDate: Date(timeIntervalSince1970: 1_800_000_000),
            createdAt: Date(timeIntervalSince1970: 1_700_000_000),
            hasTime: false,
            month: 6,
            day: 1,
            hour: 0,
            minute: 0,
            anchorYear: 2027,
            recurrenceRaw: Recurrence.yearly.rawValue,
            kindRaw: kind.rawValue,
            photoRelativePath: "photos/trip.jpg",
            checklistDone: 1,
            checklistTotal: 3
        )
    }

    private func jsonEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }

    private func jsonDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        return decoder
    }

    private func removing(key: String, from data: Data) throws -> Data {
        try removing(keys: [key], from: data)
    }

    private func removing(keys: [String], from data: Data) throws -> Data {
        var object = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        for key in keys {
            object.removeValue(forKey: key)
        }
        return try JSONSerialization.data(withJSONObject: object)
    }

    private func removing(key: String, fromEventAt index: Int, in data: Data) throws -> Data {
        var object = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        var events = object["events"] as! [[String: Any]]
        events[index].removeValue(forKey: key)
        object["events"] = events
        return try JSONSerialization.data(withJSONObject: object)
    }
}
