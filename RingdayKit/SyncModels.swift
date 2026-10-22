import Foundation

public enum SyncOrigin: String, Codable, Sendable {
    case iphone
    case watch
}

public struct ChecklistPayload: Equatable, Sendable, Codable {
    public var id: UUID
    public var title: String
    public var isDone: Bool
    public var sortIndex: Int

    public init(id: UUID, title: String, isDone: Bool, sortIndex: Int) {
        self.id = id
        self.title = title
        self.isDone = isDone
        self.sortIndex = sortIndex
    }
}

public struct EventPayload: Equatable, Sendable, Encodable {
    public var id: UUID
    public var name: String
    public var scheduledDate: Date
    public var hasTime: Bool
    public var month: Int
    public var day: Int
    public var hour: Int
    public var minute: Int
    public var anchorYear: Int
    public var symbolRaw: String
    public var paletteID: String
    public var recurrenceRaw: String
    public var kindRaw: String
    public var createdAt: Date
    public var customMilestonesRaw: String?
    public var celebratedKey: String?
    public var checklist: [ChecklistPayload]

    public init(
        id: UUID,
        name: String,
        scheduledDate: Date,
        hasTime: Bool,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
        anchorYear: Int,
        symbolRaw: String,
        paletteID: String,
        recurrenceRaw: String,
        kindRaw: String = EventKind.countdown.rawValue,
        createdAt: Date,
        customMilestonesRaw: String?,
        celebratedKey: String?,
        checklist: [ChecklistPayload]
    ) {
        self.id = id
        self.name = name
        self.scheduledDate = scheduledDate
        self.hasTime = hasTime
        self.month = month
        self.day = day
        self.hour = hour
        self.minute = minute
        self.anchorYear = anchorYear
        self.symbolRaw = symbolRaw
        self.paletteID = paletteID
        self.recurrenceRaw = recurrenceRaw
        self.kindRaw = kindRaw
        self.createdAt = createdAt
        self.customMilestonesRaw = customMilestonesRaw
        self.celebratedKey = celebratedKey
        self.checklist = checklist
    }

    public var kind: EventKind {
        get { EventKind(rawValue: kindRaw) ?? .countdown }
        set { kindRaw = newValue.rawValue }
    }
}

extension EventPayload: Decodable {
    /// Payloads from before 0.5.0 omit `kindRaw`. Those events are countdowns.
    public init(from decoder: Decoder) throws {
        let box = try Legacy(from: decoder)
        self.init(
            id: box.id,
            name: box.name,
            scheduledDate: box.scheduledDate,
            hasTime: box.hasTime,
            month: box.month,
            day: box.day,
            hour: box.hour,
            minute: box.minute,
            anchorYear: box.anchorYear,
            symbolRaw: box.symbolRaw,
            paletteID: box.paletteID,
            recurrenceRaw: box.recurrenceRaw,
            kindRaw: box.kindRaw ?? EventKind.countdown.rawValue,
            createdAt: box.createdAt,
            customMilestonesRaw: box.customMilestonesRaw,
            celebratedKey: box.celebratedKey,
            checklist: box.checklist
        )
    }

    private struct Legacy: Decodable {
        var id: UUID
        var name: String
        var scheduledDate: Date
        var hasTime: Bool
        var month: Int
        var day: Int
        var hour: Int
        var minute: Int
        var anchorYear: Int
        var symbolRaw: String
        var paletteID: String
        var recurrenceRaw: String
        var kindRaw: String?
        var createdAt: Date
        var customMilestonesRaw: String?
        var celebratedKey: String?
        var checklist: [ChecklistPayload]
    }
}

/// iPhone is the source of truth. The watch replaces its local copy with this envelope.
public struct SyncEnvelope: Equatable, Sendable, Encodable {
    public var origin: SyncOrigin
    public var sentAt: Date
    public var isUnlocked: Bool
    public var themeID: String
    public var unitRaw: String
    public var styleRaw: String
    public var didCompleteOnboarding: Bool
    public var events: [EventPayload]
    public var achievements: [AchievementRecord]

    public init(
        origin: SyncOrigin,
        sentAt: Date,
        isUnlocked: Bool,
        themeID: String,
        unitRaw: String,
        styleRaw: String,
        didCompleteOnboarding: Bool,
        events: [EventPayload],
        achievements: [AchievementRecord] = []
    ) {
        self.origin = origin
        self.sentAt = sentAt
        self.isUnlocked = isUnlocked
        self.themeID = themeID
        self.unitRaw = unitRaw
        self.styleRaw = styleRaw
        self.didCompleteOnboarding = didCompleteOnboarding
        self.events = events
        self.achievements = achievements
    }
}

extension SyncEnvelope: Decodable {
    /// Payloads from before 0.6.0 omit `achievements`.
    public init(from decoder: Decoder) throws {
        let box = try Legacy(from: decoder)
        self.init(
            origin: box.origin,
            sentAt: box.sentAt,
            isUnlocked: box.isUnlocked,
            themeID: box.themeID,
            unitRaw: box.unitRaw,
            styleRaw: box.styleRaw,
            didCompleteOnboarding: box.didCompleteOnboarding,
            events: box.events,
            achievements: box.achievements ?? []
        )
    }

    private struct Legacy: Decodable {
        var origin: SyncOrigin
        var sentAt: Date
        var isUnlocked: Bool
        var themeID: String
        var unitRaw: String
        var styleRaw: String
        var didCompleteOnboarding: Bool
        var events: [EventPayload]
        var achievements: [AchievementRecord]?
    }
}

public enum SyncCoding {
    public static let payloadKey = "payload"

    public static func encode(_ envelope: SyncEnvelope) -> Data? {
        try? encoder.encode(envelope)
    }

    public static func decode(_ data: Data) -> SyncEnvelope? {
        try? decoder.decode(SyncEnvelope.self, from: data)
    }

    public static func data(from message: [String: Any]) -> Data? {
        message[payloadKey] as? Data
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        return decoder
    }()
}
