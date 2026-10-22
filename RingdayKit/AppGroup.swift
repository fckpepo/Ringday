import Foundation

public enum AppGroup {
    public static let identifier = "group.io.mietto.ringday"

    public static func containerURL(fileManager: FileManager = .default) -> URL {
        if let url = fileManager.containerURL(forSecurityApplicationGroupIdentifier: identifier) {
            return url
        }
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return base.appendingPathComponent("RingdayFallback", isDirectory: true)
    }

    public static func storeURL(fileManager: FileManager = .default) -> URL {
        containerURL(fileManager: fileManager).appendingPathComponent("Ringday.store")
    }

    public static func defaults(fileManager: FileManager = .default) -> UserDefaults {
        if fileManager.containerURL(forSecurityApplicationGroupIdentifier: identifier) != nil,
           let suite = UserDefaults(suiteName: identifier) {
            return suite
        }
        return .standard
    }
}

public enum LaunchFlags {
    public static var demoData: Bool { flag("-demoData") }
    /// One count-up, 12 days in, on the free tier. Replaces whatever is stored.
    public static var demoCountUpOnly: Bool { flag("-demoCountUpOnly") }
    /// Watch list leads with count-up rows so a short screen can reach them.
    public static var watchCountUpFirst: Bool { flag("-watchCountUpFirst") }
    public static var unlocked: Bool { flag("-unlocked") }
    public static var skipOnboarding: Bool { flag("-skipOnboarding") }
    public static var forceOnboarding: Bool { flag("-onboarding") }
    /// Unlocks a mixed set of badges for screenshots. They are stored as already celebrated.
    public static var demoAchievements: Bool { flag("-demoAchievements") }
    /// Shows the celebration overlay for one badge id, such as `-celebrate general.streak7`.
    public static var celebrate: String? {
        #if DEBUG
        value(after: "-celebrate")
        #else
        nil
        #endif
    }

    public static var tab: Int? {
        #if DEBUG
        value(after: "-tab").flatMap(Int.init)
        #else
        nil
        #endif
    }

    /// Screenshot routing: list, detail, editor, paywall, addSecond, settings, onboarding, checklist, share, widgets, achievements.
    /// `paywall` and `addSecond` open the paywall for a second free item.
    /// The Watch app accepts `watchgallery`, `detail`, and `achievements`. Any other screen opens the event list.
    public static var screen: String? {
        #if DEBUG
        value(after: "-screen")
        #else
        nil
        #endif
    }

    /// `countdown` or `countUp`. Used with `-screen editor`.
    public static var editorKind: EventKind? {
        #if DEBUG
        value(after: "-editorKind").flatMap(EventKind.init(rawValue:))
        #else
        nil
        #endif
    }

    /// `-screen paywall` and `-screen addSecond` show the free-tier limit.
    public static var showsLimitPaywall: Bool {
        screen == "paywall" || screen == "addSecond"
    }

    private static func flag(_ name: String) -> Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains(name)
        #else
        false
        #endif
    }

    private static func value(after name: String) -> String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: name), index + 1 < arguments.count else { return nil }
        return arguments[index + 1]
    }
}

public enum WatchLaunchRoute: Equatable, Sendable {
    case gallery
    case detail
    case achievements
    case list
    case locked
    case checking
}

public enum WatchLaunch {
    /// Drops a bare `-screen` with no name. Screenshot routing treats that as a normal launch.
    public static func screen(_ raw: String?) -> String? {
        guard let raw, !raw.isEmpty else { return nil }
        return raw
    }

    /// `watchgallery` and `widgets` show complications. `detail` opens an event.
    /// `achievements` lists earned badges. Any other screenshot screen shows the list, including while the watch is locked.
    public static func route(screen raw: String?, hasAccess: Bool, didCheck: Bool) -> WatchLaunchRoute {
        if let screen = screen(raw) {
            switch screen {
            case "watchgallery", "widgets":
                return .gallery
            case "detail":
                return .detail
            case "achievements":
                return .achievements
            default:
                return .list
            }
        }
        if !didCheck && !hasAccess {
            return .checking
        }
        return hasAccess ? .list : .locked
    }

    /// An empty watch store still needs localized demo events when a screenshot screen is set.
    /// Explicit `-demoData` and `-demoCountUpOnly` seed on their own.
    public static func needsDemoSeed(screen raw: String?, eventCount: Int, demoData: Bool, demoCountUpOnly: Bool) -> Bool {
        if demoData || demoCountUpOnly { return false }
        guard screen(raw) != nil else { return false }
        return eventCount == 0
    }

    /// Count-up rows sit in their own run, just after the next countdown.
    /// `countUpFirst` puts that run at the top for a short Watch screen.
    public static func orderedEvents<T>(_ events: [T], isCountUp: (T) -> Bool, countUpFirst: Bool) -> [T] {
        let countUps = events.filter(isCountUp)
        let others = events.filter { !isCountUp($0) }
        if countUpFirst { return countUps + others }
        guard let next = others.first else { return countUps }
        return [next] + countUps + Array(others.dropFirst())
    }
}
