import SwiftUI
import WidgetKit
import RingdayKit

private struct AchievementCelebrationModel: Identifiable {
    var featuredID: String
    var unlockedAt: Date
    var more: Int
    var markIDs: [String]
    var id: String { featuredID }
}

struct RootView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(EntitlementStore.self) private var entitlements
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = LaunchFlags.tab ?? (LaunchFlags.screen == "settings" ? 1 : 0)
    @State private var path: [UUID] = []
    @State private var showEditor = LaunchFlags.screen == "editor"
    @State private var paywall: PaywallReason? = LaunchFlags.showsLimitPaywall ? .limit : nil
    @State private var showImporter = false
    @State private var celebration: AchievementCelebrationModel?

    private var highlightShare: Bool { LaunchFlags.screen == "share" }

    private var presentsOnboarding: Bool {
        if let screen = LaunchFlags.screen, screen != "onboarding" { return false }
        return !library.didCompleteOnboarding
    }

    var body: some View {
        Group {
            if LaunchFlags.screen == "widgets" {
                NavigationStack {
                    WidgetGalleryView()
                }
            } else if LaunchFlags.screen == "achievements" {
                NavigationStack {
                    AchievementsView(paywall: $paywall)
                }
            } else {
                tabs
            }
        }
        .overlay {
            if let celebration {
                AchievementCelebration(
                    id: celebration.featuredID,
                    unlockedAt: celebration.unlockedAt,
                    more: celebration.more,
                    onDismiss: {
                        library.markAchievementsCelebrated(celebration.markIDs)
                        self.celebration = nil
                    }
                )
            }
        }
        .fullScreenCover(isPresented: Binding(
            get: { presentsOnboarding },
            set: { if !$0 { library.setOnboardingComplete(true) } }
        )) {
            NavigationStack {
                OnboardingView(
                    paywall: $paywall,
                    onCreate: { id in
                        path = [id]
                    },
                    onCreateBlank: {
                        DispatchQueue.main.async { showEditor = true }
                    }
                )
            }
            .sheet(item: $paywall) { reason in
                NavigationStack {
                    PaywallView(intro: reason.intro)
                }
            }
        }
        .sheet(item: $paywall) { reason in
            NavigationStack {
                PaywallView(intro: reason.intro)
            }
        }
        .sheet(isPresented: $showImporter) {
            NavigationStack {
                CalendarImportView(paywall: $paywall)
            }
        }
        .onAppear {
            routeLaunchScreen()
            library.refreshAchievements(recordOpen: true)
            noteWidgetIfInstalled()
            presentLaunchCelebration()
        }
        .onOpenURL { url in
            guard url.scheme == "ringday" else { return }
            if url.host == "unlock" {
                paywall = .upcoming
                return
            }
            guard url.host == "event" else { return }
            let token = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            guard let id = UUID(uuidString: token) else { return }
            tab = 0
            path = [id]
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                library.refreshAchievements(recordOpen: true)
                noteWidgetIfInstalled()
                queueCelebration()
                PhoneSync.shared.push()
                Task { await LiveCountdown.sync(library: library) }
            }
        }
        .onChange(of: library.achievementEpoch) { _, _ in
            queueCelebration()
        }
        .onChange(of: entitlements.hasAccess) { _, unlocked in
            if unlocked { queueCelebration() }
        }
        .onChange(of: library.didCompleteOnboarding) { _, done in
            if done { queueCelebration() }
        }
    }

    private func presentLaunchCelebration() {
        if let id = LaunchFlags.celebrate {
            celebration = AchievementCelebrationModel(
                featuredID: id,
                unlockedAt: library.achievements.record(id)?.unlockedAt ?? .now,
                more: 0,
                markIDs: library.achievements.record(id) == nil ? [] : [id]
            )
            return
        }
        queueCelebration()
    }

    private func queueCelebration() {
        guard LaunchFlags.celebrate == nil else { return }
        guard LaunchFlags.screen == nil else { return }
        guard library.didCompleteOnboarding else { return }
        guard celebration == nil else { return }
        let pending = library.achievements.pendingIDs(isEntitled: entitlements.hasAccess)
        guard let featured = AchievementID.mostSignificant(among: pending) else { return }
        celebration = AchievementCelebrationModel(
            featuredID: featured,
            unlockedAt: library.achievements.record(featured)?.unlockedAt ?? .now,
            more: max(0, pending.count - 1),
            markIDs: pending
        )
    }

    private func noteWidgetIfInstalled() {
        WidgetCenter.shared.getCurrentConfigurations { result in
            guard case .success(let configs) = result, !configs.isEmpty else { return }
            Task { @MainActor in
                library.refreshAchievements(widgetInstalled: true)
            }
        }
    }

    private var tabs: some View {
        TabView(selection: $tab) {
            Tab(L10n.tabEvents, systemImage: "hourglass", value: 0) {
                NavigationStack(path: $path) {
                    EventListView(showEditor: $showEditor, paywall: $paywall)
                        .navigationDestination(for: UUID.self) { id in
                            EventDetailView(eventID: id, paywall: $paywall, highlightShare: highlightShare)
                        }
                }
            }
            Tab(L10n.tabSettings, systemImage: "gearshape", value: 1) {
                NavigationStack {
                    SettingsView(paywall: $paywall, showImporter: $showImporter)
                }
            }
        }
        .ringdayTabBarMinimizes()
    }

    private func routeLaunchScreen() {
        switch LaunchFlags.screen {
        case "detail":
            let preferred = library.sortedEvents().first { $0.kind == .countUp } ?? library.sortedEvents().first
            if let id = preferred?.id {
                path = [id]
            }
        case "share":
            if let id = library.sortedEvents().first?.id {
                path = [id]
            }
        case "checklist":
            let match = library.events.first { !$0.checklist.isEmpty } ?? library.sortedEvents().first
            if let id = match?.id {
                path = [id]
            }
        case "onboarding":
            library.setOnboardingComplete(false)
        default:
            break
        }
    }
}
