import Foundation
import SwiftData

@Model
public final class ChecklistItem {
    public var id: UUID
    public var title: String
    public var isDone: Bool
    public var sortIndex: Int
    public var event: CountdownEvent?

    public init(id: UUID = UUID(), title: String, isDone: Bool = false, sortIndex: Int = 0) {
        self.id = id
        self.title = title
        self.isDone = isDone
        self.sortIndex = sortIndex
    }
}

@Model
public final class CountdownEvent {
    @Attribute(.unique) public var id: UUID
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
    /// Events saved before 0.5.0 have no kind. SwiftData fills this default, which is countdown.
    public var kindRaw: String = EventKind.countdown.rawValue
    public var createdAt: Date
    public var customMilestonesRaw: String?
    public var photoRelativePath: String?
    public var celebratedKey: String?
    @Relationship(deleteRule: .cascade, inverse: \ChecklistItem.event)
    public var checklist: [ChecklistItem]

    public init(
        id: UUID = UUID(),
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
        createdAt: Date = .now,
        customMilestonesRaw: String? = nil,
        photoRelativePath: String? = nil,
        celebratedKey: String? = nil,
        checklist: [ChecklistItem] = []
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
        self.photoRelativePath = photoRelativePath
        self.celebratedKey = celebratedKey
        self.checklist = checklist
    }

    public var recurrence: Recurrence {
        get { Recurrence(rawValue: recurrenceRaw) ?? .none }
        set { recurrenceRaw = newValue.rawValue }
    }

    public var kind: EventKind {
        get { EventKind(rawValue: kindRaw) ?? .countdown }
        set { kindRaw = newValue.rawValue }
    }

    public var symbol: EventSymbol {
        get { EventSymbol(storage: symbolRaw) }
        set { symbolRaw = newValue.storage }
    }

    public var milestoneList: [Int]? {
        guard let customMilestonesRaw, !customMilestonesRaw.isEmpty else { return nil }
        let values = customMilestonesRaw.split(separator: ",").compactMap { Int($0) }
        return values.isEmpty ? nil : values
    }

    public var checklistSorted: [ChecklistItem] {
        checklist.sorted { $0.sortIndex < $1.sortIndex }
    }

    public var input: CountdownInput {
        CountdownInput(
            scheduledDate: scheduledDate,
            createdAt: createdAt,
            hasTime: hasTime,
            month: month,
            day: day,
            hour: hour,
            minute: minute,
            anchorYear: anchorYear,
            recurrence: recurrence,
            kind: kind
        )
    }
}

@Model
public final class AppSettings {
    public var id: UUID
    public var themeID: String
    public var unitRaw: String
    public var widgetStyleRaw: String
    public var didCompleteOnboarding: Bool

    public init(
        id: UUID = UUID(),
        themeID: String = CountdownTheme.system.rawValue,
        unitRaw: String = DisplayUnit.days.rawValue,
        widgetStyleRaw: String = WidgetStyle.classic.rawValue,
        didCompleteOnboarding: Bool = false
    ) {
        self.id = id
        self.themeID = themeID
        self.unitRaw = unitRaw
        self.widgetStyleRaw = widgetStyleRaw
        self.didCompleteOnboarding = didCompleteOnboarding
    }

    public var theme: CountdownTheme {
        get { CountdownTheme(rawValue: themeID) ?? .system }
        set { themeID = newValue.rawValue }
    }

    public var unit: DisplayUnit {
        get { DisplayUnit(rawValue: unitRaw) ?? .days }
        set { unitRaw = newValue.rawValue }
    }

    public var widgetStyle: WidgetStyle {
        get { WidgetStyle(rawValue: widgetStyleRaw) ?? .classic }
        set { widgetStyleRaw = newValue.rawValue }
    }
}

public struct EventDraft: Equatable, Sendable {
    public var name: String
    public var scheduledDate: Date
    public var hasTime: Bool
    public var symbolRaw: String
    public var paletteID: String
    public var recurrence: Recurrence
    public var milestones: [Int]?
    public var checklistTitles: [String]
    public var photoRelativePath: String?
    public var kind: EventKind

    public init(
        name: String = "",
        scheduledDate: Date = .now,
        hasTime: Bool = false,
        symbolRaw: String = "emoji:✨",
        paletteID: String = EventPalette.defaultID,
        recurrence: Recurrence = .none,
        milestones: [Int]? = nil,
        checklistTitles: [String] = [],
        photoRelativePath: String? = nil,
        kind: EventKind = .countdown
    ) {
        self.name = name
        self.scheduledDate = scheduledDate
        self.hasTime = hasTime
        self.symbolRaw = symbolRaw
        self.paletteID = paletteID
        self.recurrence = recurrence
        self.milestones = milestones
        self.checklistTitles = checklistTitles
        self.photoRelativePath = photoRelativePath
        self.kind = kind
    }
}

public enum SaveResult: Equatable, Sendable {
    case saved(UUID)
    case needsUnlock
    case invalidName
}
