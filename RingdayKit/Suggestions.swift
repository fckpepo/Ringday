import Foundation

public struct EventSuggestion: Identifiable, Equatable, Sendable {
    public var id: String
    public var symbolRaw: String
    public var paletteID: String
    public var schedule: Schedule
    public var kind: EventKind = .countdown

    public enum Schedule: Equatable, Sendable {
        case days(Int)
        case months(Int)
        case annual(month: Int, day: Int)
    }

    public static let all: [EventSuggestion] = [
        EventSuggestion(id: "trip", symbolRaw: "emoji:✈️", paletteID: "lagoon", schedule: .days(30)),
        EventSuggestion(id: "christmas", symbolRaw: "emoji:🎄", paletteID: EventPalette.defaultID, schedule: .annual(month: 12, day: 25)),
        EventSuggestion(id: "birthday", symbolRaw: "emoji:🎂", paletteID: "bloom", schedule: .months(1)),
        EventSuggestion(id: "newyear", symbolRaw: "emoji:🎆", paletteID: "violet", schedule: .annual(month: 12, day: 31)),
        EventSuggestion(id: "smokefree", symbolRaw: "emoji:🚭", paletteID: EventPalette.defaultID, schedule: .days(0), kind: .countUp)
    ]

    public var title: String {
        switch id {
        case "trip": L10n.suggestionTrip
        case "christmas": L10n.suggestionChristmas
        case "birthday": L10n.suggestionBirthday
        case "newyear": L10n.suggestionNewYear
        case "smokefree": L10n.suggestionCountUp
        default: id
        }
    }

    public func date(now: Date = .now, calendar: Calendar = .current) -> Date {
        switch schedule {
        case .days(let count):
            return calendar.date(byAdding: .day, value: count, to: calendar.startOfDay(for: now)) ?? now
        case .months(let count):
            let shifted = calendar.date(byAdding: .month, value: count, to: calendar.startOfDay(for: now)) ?? now
            let parts = calendar.dateComponents([.year, .month, .day], from: shifted)
            return CountdownMath.civilDate(
                year: parts.year ?? calendar.component(.year, from: now),
                month: parts.month ?? 1,
                day: parts.day ?? 1,
                calendar: calendar
            )
        case .annual(let month, let day):
            return CountdownMath.nextAnnual(month: month, day: day, now: now, calendar: calendar)
        }
    }

    public func draft(now: Date = .now, calendar: Calendar = .current) -> EventDraft {
        let when = date(now: now, calendar: calendar)
        let recurrence: Recurrence
        switch schedule {
        case .annual:
            recurrence = .yearly
        default:
            recurrence = .none
        }
        return EventDraft(
            name: title,
            scheduledDate: when,
            hasTime: false,
            symbolRaw: symbolRaw,
            paletteID: paletteID,
            recurrence: kind == .countUp ? .none : recurrence,
            kind: kind
        )
    }
}
