import Foundation

public struct CountdownPresentation: Equatable, Sendable {
    public var kicker: String
    public var number: Int?
    public var unit: String
    public var sentence: String
    public var showsToday: Bool
    public var progress: Double
    public var phase: CountdownPhase
}

public enum CountdownPresentationBuilder {
    public static func make(
        reading: CountdownReading,
        unit: DisplayUnit,
        name: String,
        locale: Locale = .current
    ) -> CountdownPresentation {
        let count = reading.count(for: unit)
        let showsToday = reading.phase == .today && !(unit == .hours && count > 0)
        let kicker = L10n.kicker(phase: reading.phase, unit: unit, count: count, locale: locale)
        let unitLabel = showsToday
            ? L10n.todaySubtitle
            : L10n.unitLabel(phase: reading.phase, unit: unit, count: count, locale: locale)
        return CountdownPresentation(
            kicker: showsToday ? kicker : kicker,
            number: showsToday ? nil : count,
            unit: unitLabel,
            sentence: L10n.sentence(phase: reading.phase, unit: unit, count: count, name: name, locale: locale),
            showsToday: showsToday,
            progress: reading.progress,
            phase: reading.phase
        )
    }
}

public struct CountdownFaceModel: Equatable, Sendable {
    public var name: String
    public var symbolRaw: String
    public var paletteID: String
    public var presentation: CountdownPresentation
    public var photoRelativePath: String?
    public var checklistDone: Int
    public var checklistTotal: Int
    public var style: WidgetStyle
    public var theme: CountdownTheme
    public var isEmpty: Bool
    public var isUnlocked: Bool
    public var eventID: UUID? = nil

    public static func placeholder(locale: Locale = .current) -> CountdownFaceModel {
        let target = Calendar.current.date(byAdding: .day, value: 72, to: .now) ?? .now
        let created = Calendar.current.date(byAdding: .day, value: -20, to: .now) ?? .now
        let reading = CountdownMath.reading(
            anchor: target,
            createdAt: created,
            hasTime: false,
            recurrence: .none,
            now: .now,
            calendar: .current
        )
        return CountdownFaceModel(
            name: L10n.suggestionChristmas,
            symbolRaw: "emoji:🎄",
            paletteID: "forest",
            presentation: CountdownPresentationBuilder.make(reading: reading, unit: .days, name: L10n.suggestionChristmas, locale: locale),
            photoRelativePath: nil,
            checklistDone: 1,
            checklistTotal: 3,
            style: .classic,
            theme: .system,
            isEmpty: false,
            isUnlocked: false
        )
    }
}
