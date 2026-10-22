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

public struct EventPayload: Equatable, Sendable, Codable {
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
        self.createdAt = createdAt
        self.customMilestonesRaw = customMilestonesRaw
        self.celebratedKey = celebratedKey
        self.checklist = checklist
    }
}

/// iPhone is the source of truth. The watch replaces its local copy with this envelope.
public struct SyncEnvelope: Equatable, Sendable, Codable {
    public var origin: SyncOrigin
    public var sentAt: Date
    public var isUnlocked: Bool
    public var themeID: String
    public var unitRaw: String
    public var styleRaw: String
    public var didCompleteOnboarding: Bool
    public var events: [EventPayload]

    public init(
        origin: SyncOrigin,
        sentAt: Date,
        isUnlocked: Bool,
        themeID: String,
        unitRaw: String,
        styleRaw: String,
        didCompleteOnboarding: Bool,
        events: [EventPayload]
    ) {
        self.origin = origin
        self.sentAt = sentAt
        self.isUnlocked = isUnlocked
        self.themeID = themeID
        self.unitRaw = unitRaw
        self.styleRaw = styleRaw
        self.didCompleteOnboarding = didCompleteOnboarding
        self.events = events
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
