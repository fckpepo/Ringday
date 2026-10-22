import SwiftData
import SwiftUI
import RingdayKit

@main
struct RingdayWatchApp: App {
    @State private var library: CountdownLibrary
    @State private var entitlements: EntitlementStore

    init() {
        let database = SharedDatabase.shared
        let library = database.library
        let entitlements = EntitlementStore()
        entitlements.forceUnlocked = LaunchFlags.unlocked || WatchLaunch.screen(LaunchFlags.screen) != nil
        if LaunchFlags.demoCountUpOnly {
            library.seedCountUpOnly()
        } else if LaunchFlags.demoData || WatchLaunch.needsDemoSeed(
            screen: LaunchFlags.screen,
            eventCount: library.events.count,
            demoData: LaunchFlags.demoData,
            demoCountUpOnly: LaunchFlags.demoCountUpOnly
        ) {
            library.seedDemoIfEmpty()
            library.localizeDemoNames()
        }
        if LaunchFlags.demoAchievements {
            library.seedDemoAchievements()
        }
        library.setUnlocked(entitlements.hasAccess)
        WatchSync.shared.attach(library, entitlements: entitlements)
        library.refreshAchievements(recordOpen: false)
        _library = State(initialValue: library)
        _entitlements = State(initialValue: entitlements)
    }

    var body: some Scene {
        WindowGroup {
            WatchRootView()
                .environment(library)
                .environment(entitlements)
                .task {
                    await entitlements.start()
                }
                .onChange(of: entitlements.hasAccess) { _, value in
                    library.setUnlocked(value)
                }
        }
        .modelContainer(SharedDatabase.shared.container)
    }
}
