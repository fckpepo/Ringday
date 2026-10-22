import Foundation

public struct CountdownPresentation: Equatable, Sendable {
    public var kicker: String
    public var number: Int?
    public var unit: String
    public var sentence: String
    /// Count without the event name. List rows use this under the title.
    public var countLine: String
    /// Symbol row and inline widgets: "45 dias" or "5 h 28 min", without the event name or the kicker.
    public var compactCount: String = ""
    /// Static "6:12" for widgets. Nil when the face shows a day count or "Hoje é o dia".
    public var clockText: String? = nil
    /// Live timer on the detail hero while a timed event is inside the next 24 hours.
    public var timerTarget: Date? = nil
    public var showsToday: Bool
    public var progress: Double
    public var phase: CountdownPhase
    /// Count-up sentence that uses the title as phrasing, such as "3 dias sem fumar".
    public var phrase: String = ""
    /// Count-up secondary line: the start date, such as "Desde 10 de out. de 2026".
    public var sinceLine: String = ""
    public var kind: EventKind = .countdown

    /// VoiceOver label for a list row. Day 0 count-up phrases omit the title, so the name is included here.
    public func listAccessibilityLabel(name: String) -> String {
        if kind == .countUp {
            return showsToday ? "\(name), \(phrase)" : phrase
        }
        return "\(name), \(countLine)"
    }
}

public enum CountdownPresentationBuilder {
    public static func make(
        reading: CountdownReading,
        unit: DisplayUnit,
        name: String,
        locale: Locale = .current
    ) -> CountdownPresentation {
        if reading.kind == .countUp {
            return countUp(reading: reading, name: name, locale: locale)
        }
        if reading.usesClock {
            let hours = max(0, reading.hours)
            let minutes = max(0, reading.minutes)
            let singular = (hours == 0 && minutes == 1) || (hours == 1 && minutes == 0)
            let kicker = L10n.kicker(phase: .upcoming, unit: .hours, count: singular ? 1 : 2, locale: locale)
            let clockText: String
            let unitLabel: String
            if hours > 0 && minutes > 0 {
                clockText = String(format: "%d:%02d", hours, minutes)
                unitLabel = L10n.hoursAbbrev(locale)
            } else if hours > 0 {
                clockText = String(hours)
                unitLabel = L10n.hoursAbbrev(locale)
            } else {
                clockText = String(minutes)
                unitLabel = L10n.minutesAbbrev(locale)
            }
            let line = L10n.clockCount(hours: hours, minutes: minutes, locale: locale)
            let compact = L10n.clockBody(hours: hours, minutes: minutes, locale: locale)
            return CountdownPresentation(
                kicker: kicker,
                number: hours > 0 ? hours : minutes,
                unit: unitLabel,
                sentence: "\(line) · \(name)",
                countLine: line,
                compactCount: compact,
                clockText: clockText,
                timerTarget: reading.target,
                showsToday: false,
                progress: reading.progress,
                phase: reading.phase
            )
        }
        let count = reading.count(for: unit)
        let showsToday = reading.phase == .today
        let kicker = showsToday
            ? L10n.todayKicker
            : L10n.kicker(phase: reading.phase, unit: unit, count: count, locale: locale)
        let unitLabel = showsToday
            ? ""
            : L10n.unitLabel(phase: reading.phase, unit: unit, count: count, locale: locale)
        let line = L10n.countLine(showsToday: showsToday, phase: reading.phase, unit: unit, count: count, locale: locale)
        let compact = showsToday
            ? L10n.todayCompact(locale)
            : (unitLabel.isEmpty ? String(count) : "\(count) \(unitLabel)")
        return CountdownPresentation(
            kicker: kicker,
            number: showsToday ? nil : count,
            unit: unitLabel,
            sentence: showsToday
                ? L10n.sentence(phase: .today, unit: .days, count: 0, name: name, locale: locale)
                : L10n.sentence(phase: reading.phase, unit: unit, count: count, name: name, locale: locale),
            countLine: line,
            compactCount: compact,
            showsToday: showsToday,
            progress: reading.progress,
            phase: reading.phase
        )
    }

    private static func countUp(reading: CountdownReading, name: String, locale: Locale) -> CountdownPresentation {
        if reading.days <= 0 {
            let phrase = L10n.countUpPhraseToday(locale: locale)
            let today = L10n.todayCompact(locale)
            return CountdownPresentation(
                kicker: today,
                number: nil,
                unit: "",
                sentence: phrase,
                countLine: today,
                compactCount: today,
                showsToday: true,
                progress: reading.progress,
                phase: reading.phase,
                phrase: phrase,
                sinceLine: "",
                kind: .countUp
            )
        }
        let since = L10n.countUpSinceDate(reading.target, locale: locale)
        let elapsed = L10n.countUpElapsed(reading.days, locale: locale)
        let phrase = L10n.countUpPhrase(reading.days, name: name, locale: locale)
        return CountdownPresentation(
            kicker: "",
            number: reading.days,
            unit: L10n.countUpUnit(reading.days, locale: locale),
            sentence: phrase,
            countLine: elapsed,
            compactCount: elapsed,
            showsToday: false,
            progress: reading.progress,
            phase: reading.phase,
            phrase: phrase,
            sinceLine: since,
            kind: .countUp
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
            paletteID: EventPalette.defaultID,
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

    /// Twelve days into the seeded count-up, for style previews such as the paywall.
    public static func countUpSample(
        daysAgo: Int = 12,
        locale: Locale = .current,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> CountdownFaceModel {
        let start = calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: now)) ?? now
        let reading = CountdownMath.countUpReading(start: start, now: now, calendar: calendar)
        let name = L10n.t("demo.countup", "sem fumar", locale: locale)
        return CountdownFaceModel(
            name: name,
            symbolRaw: "emoji:🚭",
            paletteID: EventPalette.defaultID,
            presentation: CountdownPresentationBuilder.make(reading: reading, unit: .days, name: name, locale: locale),
            photoRelativePath: nil,
            checklistDone: 0,
            checklistTotal: 0,
            style: .bold,
            theme: .system,
            isEmpty: false,
            isUnlocked: true
        )
    }
}
