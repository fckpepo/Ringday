import SwiftUI
import FaltamKit

struct RootView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(EntitlementStore.self) private var entitlements
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = LaunchFlags.tab ?? (LaunchFlags.screen == "settings" ? 1 : 0)
    @State private var path: [UUID] = []
    @State private var showEditor = LaunchFlags.screen == "editor"
    @State private var paywall: PaywallReason? = LaunchFlags.screen == "paywall" ? .screenshot : nil
    @State private var showImporter = false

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
            } else {
                tabs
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
        .onAppear(perform: routeLaunchScreen)
        .onOpenURL { url in
            guard url.scheme == "faltam" else { return }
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
                PhoneSync.shared.push()
                Task { await LiveCountdown.sync(library: library) }
            }
        }
    }

    private var tabs: some View {
        TabView(selection: $tab) {
            Tab(L10n.tabEvents, systemImage: "hourglass", value: 0) {
                NavigationStack(path: $path) {
                    EventListView(path: $path, showEditor: $showEditor, paywall: $paywall)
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
        .faltamTabBarMinimizes()
    }

    private func routeLaunchScreen() {
        switch LaunchFlags.screen {
        case "detail", "share":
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
