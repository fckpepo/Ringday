import Foundation

public struct WidgetEvent: Codable, Equatable, Sendable, Identifiable {
    public var id: UUID
    public var name: String
    public var symbolRaw: String
    public var paletteID: String
    public var scheduledDate: Date
    public var createdAt: Date
    public var hasTime: Bool
    public var month: Int
    public var day: Int
    public var hour: Int
    public var minute: Int
    public var anchorYear: Int
    public var recurrenceRaw: String
    public var photoRelativePath: String?
    public var checklistDone: Int
    public var checklistTotal: Int

    public var recurrence: Recurrence { Recurrence(rawValue: recurrenceRaw) ?? .none }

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
            recurrence: recurrence
        )
    }
}

public struct WidgetSnapshot: Codable, Equatable, Sendable {
    public var events: [WidgetEvent]
    public var isUnlocked: Bool
    public var themeID: String
    public var unitRaw: String
    public var styleRaw: String
    public var updatedAt: Date

    public static let storageKey = "widget.snapshot.v1"

    public static var empty: WidgetSnapshot {
        WidgetSnapshot(
            events: [],
            isUnlocked: false,
            themeID: CountdownTheme.system.rawValue,
            unitRaw: DisplayUnit.days.rawValue,
            styleRaw: WidgetStyle.classic.rawValue,
            updatedAt: .now
        )
    }

    public var theme: CountdownTheme { CountdownTheme(rawValue: themeID) ?? .system }
    public var unit: DisplayUnit { DisplayUnit(rawValue: unitRaw) ?? .days }
    public var style: WidgetStyle { WidgetStyle(rawValue: styleRaw) ?? .classic }

    public static func load(defaults: UserDefaults = AppGroup.defaults()) -> WidgetSnapshot {
        guard let data = defaults.data(forKey: storageKey) else { return .empty }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        return (try? decoder.decode(WidgetSnapshot.self, from: data)) ?? .empty
    }

    public func save(defaults: UserDefaults = AppGroup.defaults()) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        guard let data = try? encoder.encode(self) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }

    public func model(
        eventID: UUID?,
        requestedStyle: WidgetStyle?,
        now: Date,
        calendar: Calendar = .current,
        locale: Locale = .current
    ) -> CountdownFaceModel {
        guard let event = pick(eventID: eventID, now: now, calendar: calendar) else {
            return CountdownFaceModel(
                name: L10n.widgetEmpty,
                symbolRaw: "sf:calendar",
                paletteID: "ink",
                presentation: CountdownPresentation(
                    kicker: "",
                    number: nil,
                    unit: "",
                    sentence: L10n.widgetEmpty,
                    countLine: L10n.widgetEmpty,
                    compactCount: L10n.widgetEmpty,
                    showsToday: false,
                    progress: 0,
                    phase: .upcoming
                ),
                photoRelativePath: nil,
                checklistDone: 0,
                checklistTotal: 0,
                style: .classic,
                theme: FeatureGate.resolvedTheme(theme, isUnlocked: isUnlocked),
                isEmpty: true,
                isUnlocked: isUnlocked
            )
        }
        let reading = CountdownMath.reading(input: event.input, isUnlocked: isUnlocked, now: now, calendar: calendar)
        let style = FeatureGate.resolvedStyle(requestedStyle ?? self.style, isUnlocked: isUnlocked)
        return CountdownFaceModel(
            name: event.name,
            symbolRaw: event.symbolRaw,
            paletteID: event.paletteID,
            presentation: CountdownPresentationBuilder.make(reading: reading, unit: unit, name: event.name, locale: locale),
            photoRelativePath: isUnlocked ? event.photoRelativePath : nil,
            checklistDone: event.checklistDone,
            checklistTotal: event.checklistTotal,
            style: style,
            theme: FeatureGate.resolvedTheme(theme, isUnlocked: isUnlocked),
            isEmpty: false,
            isUnlocked: isUnlocked,
            eventID: event.id
        )
    }

    /// The next active countdowns, soonest first. Past events are left out.
    public func upcoming(limit: Int = 3, now: Date = .now, calendar: Calendar = .current, locale: Locale = .current) -> [CountdownFaceModel] {
        let ranked = events.compactMap { event -> (WidgetEvent, CountdownReading)? in
            let reading = CountdownMath.reading(input: event.input, isUnlocked: isUnlocked, now: now, calendar: calendar)
            guard FeatureGate.countsTowardLimit(reading.phase) else { return nil }
            return (event, reading)
        }.sorted { lhs, rhs in
            func rank(_ phase: CountdownPhase) -> Int {
                switch phase {
                case .today: 0
                case .upcoming: 1
                case .past: 2
                }
            }
            let leftRank = rank(lhs.1.phase)
            let rightRank = rank(rhs.1.phase)
            if leftRank != rightRank { return leftRank < rightRank }
            return lhs.1.days < rhs.1.days
        }
        return ranked.prefix(limit).map { pair in
            model(eventID: pair.0.id, requestedStyle: .classic, now: now, calendar: calendar, locale: locale)
        }
    }

    private func pick(eventID: UUID?, now: Date, calendar: Calendar) -> WidgetEvent? {
        if let eventID, let match = events.first(where: { $0.id == eventID }) {
            return match
        }
        return events.min { lhs, rhs in
            let left = CountdownMath.reading(input: lhs.input, isUnlocked: isUnlocked, now: now, calendar: calendar)
            let right = CountdownMath.reading(input: rhs.input, isUnlocked: isUnlocked, now: now, calendar: calendar)
            func rank(_ phase: CountdownPhase) -> Int {
                switch phase {
                case .today: 0
                case .upcoming: 1
                case .past: 2
                }
            }
            let leftRank = rank(left.phase)
            let rightRank = rank(right.phase)
            if leftRank != rightRank { return leftRank < rightRank }
            return left.days < right.days
        }
    }
}


