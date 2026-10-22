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
    public static var unlocked: Bool { flag("-unlocked") }
    public static var skipOnboarding: Bool { flag("-skipOnboarding") }
    public static var forceOnboarding: Bool { flag("-onboarding") }

    public static var tab: Int? {
        #if DEBUG
        value(after: "-tab").flatMap(Int.init)
        #else
        nil
        #endif
    }

    /// Screenshot routing: list, detail, editor, paywall, addSecond, settings, onboarding, checklist, share, widgets.
    /// `paywall` and `addSecond` open the paywall for a second free item. The Watch app also accepts `watchgallery`.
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
