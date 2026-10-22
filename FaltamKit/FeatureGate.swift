import Foundation

public enum PremiumFeature: String, CaseIterable, Sendable {
    case unlimitedEvents
    case watch
    case widgetStyles
    case photoBackground
    case themes
    case liveActivity
    case customMilestones
    case recurrence
    case checklists
    case cleanShare
}

public enum FeatureGate {
    public static let freeEventLimit = 3
    public static let defaultMilestones = [100, 50, 30, 7, 1, 0]
    public static let freeWidgetStyle = WidgetStyle.classic
    public static let freeTheme = CountdownTheme.system

    public static func allows(_ feature: PremiumFeature, isUnlocked: Bool) -> Bool {
        isUnlocked
    }

    /// Past countdowns stay on the list and do not consume a free slot.
    public static func countsTowardLimit(_ phase: CountdownPhase) -> Bool {
        phase != .past
    }

    public static func canCreate(activeCount: Int, isUnlocked: Bool) -> Bool {
        isUnlocked || activeCount < freeEventLimit
    }

    public static func resolvedRecurrence(_ recurrence: Recurrence, isUnlocked: Bool) -> Recurrence {
        allows(.recurrence, isUnlocked: isUnlocked) ? recurrence : .none
    }

    public static func resolvedStyle(_ style: WidgetStyle, isUnlocked: Bool) -> WidgetStyle {
        allows(.widgetStyles, isUnlocked: isUnlocked) ? style : freeWidgetStyle
    }

    public static func resolvedTheme(_ theme: CountdownTheme, isUnlocked: Bool) -> CountdownTheme {
        allows(.themes, isUnlocked: isUnlocked) ? theme : freeTheme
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
