import SwiftData
import SwiftUI
import RingdayKit

@main
struct RingdayApp: App {
    @State private var library: CountdownLibrary
    @State private var entitlements: EntitlementStore

    init() {
        let database = SharedDatabase.shared
        let library = database.library
        let entitlements = EntitlementStore()
        entitlements.forceUnlocked = LaunchFlags.unlocked
        if LaunchFlags.demoCountUpOnly {
            library.seedCountUpOnly()
        } else if LaunchFlags.demoData {
            library.seedDemoIfEmpty()
            library.localizeDemoNames()
        }
        if LaunchFlags.demoAchievements {
            library.seedDemoAchievements()
        }
        if LaunchFlags.skipOnboarding {
            library.setOnboardingComplete(true)
        }
        if LaunchFlags.forceOnboarding {
            library.setOnboardingComplete(false)
        }
        library.setUnlocked(entitlements.hasAccess)
        PhoneSync.shared.attach(library)
        library.refreshAchievements(recordOpen: true)
        _library = State(initialValue: library)
        _entitlements = State(initialValue: entitlements)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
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
