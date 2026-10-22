import Foundation

/// What the app can do. Pro cases need the one-time unlock. Everything else is free.
public enum Feature: String, CaseIterable, Sendable {
    case limitedActiveCountdowns
    case unlimitedPast
    case widgetSizes
    case classicStyle
    case ringStyle
    case defaultMilestones
    case confetti
    case recurrence
    case calendarImport
    case siri
    case unitToggle
    case progressRing
    case watermarkedShare
    case suggestions

    case unlimitedEvents
    case watch
    case minimalStyle
    case photoStyle
    case boldStyle
    case photoBackground
    case themes
    case liveActivity
    case customMilestones
    case checklists
    case upcomingWidget
    case cleanShare

    public var isPro: Bool {
        switch self {
        case .unlimitedEvents, .watch, .minimalStyle, .photoStyle, .boldStyle,
             .photoBackground, .themes, .liveActivity, .customMilestones,
             .checklists, .upcomingWidget, .cleanShare:
            return true
        case .limitedActiveCountdowns, .unlimitedPast, .widgetSizes, .classicStyle, .ringStyle,
             .defaultMilestones, .confetti, .recurrence, .calendarImport, .siri,
             .unitToggle, .progressRing, .watermarkedShare, .suggestions:
            return false
        }
    }
}

public enum Entitlement {
    public static func allows(_ feature: Feature, isUnlocked: Bool) -> Bool {
        isUnlocked || !feature.isPro
    }
}

public enum FeatureGate {
    public static let freeEventLimit = 1
    public static let defaultMilestones = [100, 50, 30, 7, 1, 0]
    /// Elapsed-day marks for a count-up. Yearly anniversaries are scheduled beside these.
    public static let countUpMilestones = [7, 30, 100, 365]

    public static func allows(_ feature: Feature, isUnlocked: Bool) -> Bool {
        Entitlement.allows(feature, isUnlocked: isUnlocked)
    }

    /// Past countdowns stay on the list and do not consume a free slot.
    public static func countsTowardLimit(_ phase: CountdownPhase) -> Bool {
        phase != .past
    }

    /// Count-up items always consume a free slot. A finished countdown does not.
    public static func countsTowardLimit(kind: EventKind, phase: CountdownPhase) -> Bool {
        kind == .countUp || countsTowardLimit(phase)
    }

    public static func countUpMarks(custom: [Int]?, isUnlocked: Bool) -> [Int] {
        if allows(.customMilestones, isUnlocked: isUnlocked), let custom, !custom.isEmpty {
            let cleaned = sanitize(custom).filter { $0 > 0 }
            if !cleaned.isEmpty { return cleaned }
        }
        return countUpMilestones
    }

    public static func canCreate(activeCount: Int, isUnlocked: Bool) -> Bool {
        allows(.unlimitedEvents, isUnlocked: isUnlocked) || activeCount < freeEventLimit
    }

    public static func resolvedRecurrence(_ recurrence: Recurrence, isUnlocked: Bool) -> Recurrence {
        allows(.recurrence, isUnlocked: isUnlocked) ? recurrence : .none
    }

    public static func resolvedStyle(_ style: WidgetStyle, isUnlocked: Bool) -> WidgetStyle {
        allows(style.feature, isUnlocked: isUnlocked) ? style : .classic
    }

    public static func resolvedTheme(_ theme: CountdownTheme, isUnlocked: Bool) -> CountdownTheme {
        allows(.themes, isUnlocked: isUnlocked) || theme == .system ? theme : .system
    }

    public static func milestones(custom: [Int]?, isUnlocked: Bool) -> [Int] {
        if allows(.customMilestones, isUnlocked: isUnlocked), let custom, !custom.isEmpty {
            return sanitize(custom)
        }
        return defaultMilestones
    }

    public static func showsWatermark(isUnlocked: Bool) -> Bool {
        !allows(.cleanShare, isUnlocked: isUnlocked)
    }

    public static func sanitize(_ days: [Int]) -> [Int] {
        var seen = Set<Int>()
        var result: [Int] = []
        for value in days where (0...999).contains(value) {
            if seen.insert(value).inserted {
                result.append(value)
            }
            if result.count == 12 { break }
        }
        return result.sorted(by: >)
    }
}
