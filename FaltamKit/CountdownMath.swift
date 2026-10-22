import Foundation

public enum DisplayUnit: String, Codable, CaseIterable, Identifiable, Sendable {
    case days
    case weeks
    case hours

    public var id: String { rawValue }
}

public enum Recurrence: String, Codable, CaseIterable, Identifiable, Sendable {
    case none
    case yearly
    case monthly

    public var id: String { rawValue }
}

public enum CountdownPhase: String, Codable, Equatable, Sendable {
    case upcoming
    case today
    case past
}

public enum WidgetStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    case classic
    case ring
    case minimal
    case photo
    case bold

    public var id: String { rawValue }

    public var feature: Feature {
        switch self {
        case .classic: .classicStyle
        case .ring: .ringStyle
        case .minimal: .minimalStyle
        case .photo: .photoStyle
        case .bold: .boldStyle
        }
    }

    public var isFree: Bool { !feature.isPro }
}

public enum CountdownTheme: String, Codable, CaseIterable, Identifiable, Sendable {
    case system
    case serif
    case mono

    public var id: String { rawValue }
    public var isFree: Bool { self == .system }
}

public struct CountdownInput: Equatable, Sendable {
    public var scheduledDate: Date
    public var createdAt: Date
    public var hasTime: Bool
    public var month: Int
    public var day: Int
    public var hour: Int
    public var minute: Int
    public var anchorYear: Int
    public var recurrence: Recurrence

    public init(
        scheduledDate: Date,
        createdAt: Date,
        hasTime: Bool,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
        anchorYear: Int,
        recurrence: Recurrence
    ) {
        self.scheduledDate = scheduledDate
        self.createdAt = createdAt
        self.hasTime = hasTime
        self.month = month
        self.day = day
        self.hour = hour
        self.minute = minute
        self.anchorYear = anchorYear
        self.recurrence = recurrence
    }
}

public struct CountdownReading: Equatable, Sendable {
    public var phase: CountdownPhase
    public var days: Int
    public var weeks: Int
    public var hours: Int
    /// Minute remainder beside `hours`. Zero unless the target is still ahead.
    public var minutes: Int
    /// Timed event still in the future and at most 24 hours away.
    public var usesClock: Bool
    public var progress: Double
    public var target: Date
    public var showsLiveActivity: Bool

    public func count(for unit: DisplayUnit) -> Int {
        switch unit {
        case .days: days
        case .weeks: weeks
        case .hours: hours
        }
    }
}

public struct MilestoneFire: Equatable, Sendable {
    public var daysBefore: Int
    public var fireAt: Date

    public init(daysBefore: Int, fireAt: Date) {
        self.daysBefore = daysBefore
        self.fireAt = fireAt
    }
}

public enum CountdownMath {
    /// Calendar-day distance using each instant's start of day. DST does not add or drop a day.
    public static func calendarDays(from start: Date, to end: Date, calendar: Calendar) -> Int {
        let startDay = calendar.startOfDay(for: start)
        let endDay = calendar.startOfDay(for: end)
        return calendar.dateComponents([.day], from: startDay, to: endDay).day ?? 0
    }

    /// Elapsed hours in the calendar. An hour is a clock hour, so a 23-hour DST day counts as 23.
    public static func hourCount(from start: Date, to end: Date, calendar: Calendar) -> Int {
        calendar.dateComponents([.hour], from: start, to: end).hour ?? 0
    }

    public static func weekCount(days: Int) -> Int {
        days / 7
    }

    /// Builds a civil date and clamps the day to the last valid day of that month (31 → 28/30).
    public static func civilDate(
        year: Int,
        month: Int,
        day: Int,
        hour: Int = 0,
        minute: Int = 0,
        calendar: Calendar
    ) -> Date {
        var components = DateComponents()
        components.calendar = calendar
        components.timeZone = calendar.timeZone
        components.year = year
        components.month = month
        components.day = 1
        components.hour = hour
        components.minute = minute
        components.second = 0
        let first = calendar.date(from: components) ?? Date(timeIntervalSinceReferenceDate: 0)
        let lastDay = calendar.range(of: .day, in: .month, for: first)?.count ?? day
        components.day = min(max(day, 1), lastDay)
        return calendar.date(from: components) ?? first
    }

    public static func phase(of occurrence: Date, now: Date, calendar: Calendar) -> CountdownPhase {
        let eventDay = calendar.startOfDay(for: occurrence)
        let today = calendar.startOfDay(for: now)
        if eventDay == today { return .today }
        if eventDay > today { return .upcoming }
        return .past
    }

    public static func nextOccurrence(
        anchor: Date,
        recurrence: Recurrence,
        hasTime: Bool,
        now: Date,
        calendar: Calendar
    ) -> Date {
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: anchor)
        let month = parts.month ?? 1
        let day = parts.day ?? 1
        let hour = hasTime ? (parts.hour ?? 0) : 0
        let minute = hasTime ? (parts.minute ?? 0) : 0
        guard recurrence != .none else {
            return civilDate(
                year: parts.year ?? calendar.component(.year, from: anchor),
                month: month,
                day: day,
                hour: hour,
                minute: minute,
                calendar: calendar
            )
        }

        let today = calendar.startOfDay(for: now)
        switch recurrence {
        case .none:
            break
        case .yearly:
            let year = calendar.component(.year, from: now)
            for offset in 0...8 {
                let candidate = civilDate(
                    year: year - 1 + offset,
                    month: month,
                    day: day,
                    hour: hour,
                    minute: minute,
                    calendar: calendar
                )
                if calendar.startOfDay(for: candidate) >= today {
                    return candidate
                }
            }
        case .monthly:
            let cursor = calendar.dateComponents([.year, .month], from: now)
            guard let monthStart = calendar.date(from: cursor) else { break }
            let origin = calendar.date(byAdding: .month, value: -1, to: monthStart) ?? monthStart
            for offset in 0...18 {
                guard let monthDate = calendar.date(byAdding: .month, value: offset, to: origin) else { continue }
                let yearMonth = calendar.dateComponents([.year, .month], from: monthDate)
                guard let year = yearMonth.year, let month = yearMonth.month else { continue }
                let candidate = civilDate(
                    year: year,
                    month: month,
                    day: day,
                    hour: hour,
                    minute: minute,
                    calendar: calendar
                )
                if calendar.startOfDay(for: candidate) >= today {
                    return candidate
                }
            }
        }
        return anchor
    }

    public static func nextAnnual(month: Int, day: Int, now: Date, calendar: Calendar) -> Date {
        let pattern = civilDate(year: 2000, month: month, day: day, calendar: calendar)
        return nextOccurrence(anchor: pattern, recurrence: .yearly, hasTime: false, now: now, calendar: calendar)
    }

    public static func reading(
        anchor: Date,
        createdAt: Date,
        hasTime: Bool,
        recurrence: Recurrence,
        now: Date,
        calendar: Calendar
    ) -> CountdownReading {
        let target = nextOccurrence(
            anchor: anchor,
            recurrence: recurrence,
            hasTime: hasTime,
            now: now,
            calendar: calendar
        )
        let phase = phase(of: target, now: now, calendar: calendar)
        let days = abs(calendarDays(from: now, to: target, calendar: calendar))
        let hours: Int
        switch phase {
        case .upcoming:
            hours = max(0, hourCount(from: now, to: target, calendar: calendar))
        case .today:
            hours = now < target ? max(0, hourCount(from: now, to: target, calendar: calendar)) : 0
        case .past:
            hours = max(0, hourCount(from: target, to: now, calendar: calendar))
        }
        let remaining = target.timeIntervalSince(now)
        let withinDay = remaining <= 24 * 60 * 60 && remaining > 0
        let minuteRemainder: Int
        if hasTime && remaining > 0 {
            let parts = calendar.dateComponents([.hour, .minute], from: now, to: target)
            minuteRemainder = max(0, parts.minute ?? 0)
        } else {
            minuteRemainder = 0
        }
        return CountdownReading(
            phase: phase,
            days: days,
            weeks: weekCount(days: days),
            hours: hours,
            minutes: minuteRemainder,
            usesClock: hasTime && withinDay,
            progress: progress(createdAt: createdAt, target: target, recurrence: recurrence, anchor: anchor, hasTime: hasTime, now: now, calendar: calendar),
            target: target,
            showsLiveActivity: phase == .today || (phase == .upcoming && withinDay)
        )
    }

    public static func reading(
        input: CountdownInput,
        isUnlocked: Bool,
        now: Date,
        calendar: Calendar
    ) -> CountdownReading {
        let recurrence = FeatureGate.resolvedRecurrence(input.recurrence, isUnlocked: isUnlocked)
        let anchor: Date
        if recurrence == .none {
            anchor = input.scheduledDate
        } else {
            anchor = civilDate(
                year: input.anchorYear,
                month: input.month,
                day: input.day,
                hour: input.hasTime ? input.hour : 0,
                minute: input.hasTime ? input.minute : 0,
                calendar: calendar
            )
        }
        return reading(
            anchor: anchor,
            createdAt: input.createdAt,
            hasTime: input.hasTime,
            recurrence: recurrence,
            now: now,
            calendar: calendar
        )
    }

    /// First wait starts when the countdown was created. A later cycle starts at the previous occurrence.
    public static func progress(
        createdAt: Date,
        target: Date,
        recurrence: Recurrence,
        anchor: Date,
        hasTime: Bool,
        now: Date,
        calendar: Calendar
    ) -> Double {
        let start: Date
        switch recurrence {
        case .none:
            start = createdAt
        case .yearly, .monthly:
            let previous = previousOccurrence(
                anchor: anchor,
                recurrence: recurrence,
                hasTime: hasTime,
                target: target,
                calendar: calendar
            )
            start = max(createdAt, previous)
        }
        let total = target.timeIntervalSince(start)
        if total <= 0 { return 1 }
        let elapsed = now.timeIntervalSince(start)
        return min(1, max(0, elapsed / total))
    }

    public static func previousOccurrence(
        anchor: Date,
        recurrence: Recurrence,
        hasTime: Bool,
        target: Date,
        calendar: Calendar
    ) -> Date {
        let parts = calendar.dateComponents([.month, .day, .hour, .minute], from: anchor)
        let day = parts.day ?? 1
        let hour = hasTime ? (parts.hour ?? 0) : 0
        let minute = hasTime ? (parts.minute ?? 0) : 0
        switch recurrence {
        case .none:
            return target
        case .yearly:
            let year = calendar.component(.year, from: target) - 1
            return civilDate(year: year, month: parts.month ?? 1, day: day, hour: hour, minute: minute, calendar: calendar)
        case .monthly:
            let current = calendar.dateComponents([.year, .month], from: target)
            guard let monthStart = calendar.date(from: current),
                  let back = calendar.date(byAdding: .month, value: -1, to: monthStart) else {
                return target
            }
            let yearMonth = calendar.dateComponents([.year, .month], from: back)
            return civilDate(
                year: yearMonth.year ?? calendar.component(.year, from: back),
                month: yearMonth.month ?? 1,
                day: day,
                hour: hour,
                minute: minute,
                calendar: calendar
            )
        }
    }

    /// Future milestone mornings (09:00) that have not passed. Day 0 is the event day.
    public static func milestoneFires(
        occurrenceDay: Date,
        now: Date,
        milestones: [Int],
        calendar: Calendar,
        hour: Int = 9,
        minute: Int = 0
    ) -> [MilestoneFire] {
        let eventDay = calendar.startOfDay(for: occurrenceDay)
        var seen = Set<Int>()
        var result: [MilestoneFire] = []
        for raw in milestones {
            let days = min(max(raw, 0), 999)
            guard seen.insert(days).inserted else { continue }
            guard let day = calendar.date(byAdding: .day, value: -days, to: eventDay) else { continue }
            var components = calendar.dateComponents([.year, .month, .day], from: day)
            components.hour = hour
            components.minute = minute
            components.second = 0
            guard let fire = calendar.date(from: components), fire > now else { continue }
            result.append(MilestoneFire(daysBefore: days, fireAt: fire))
        }
        return result.sorted { $0.fireAt < $1.fireAt }
    }
}
