import SwiftUI
import FaltamKit

struct EventListView: View {
    @Environment(CountdownLibrary.self) private var library
    @Binding var path: [UUID]
    @Binding var showEditor: Bool
    @Binding var paywall: PaywallReason?
    @State private var editorID: UUID?

    private var showOnboarding: Bool {
        if let screen = LaunchFlags.screen,
           ["list", "detail", "editor", "checklist", "share", "settings", "paywall"].contains(screen) {
            return false
        }
        return !library.didCompleteOnboarding
    }

    var body: some View {
        Group {
            if showOnboarding {
                OnboardingView(paywall: $paywall, onCreate: { id in
                    editorID = nil
                    showEditor = false
                    open(id)
                }, onCreateBlank: { showEditor = true })
            } else {
                list
            }
        }
        .navigationTitle(L10n.appName)
        .faltamScrollToolbar()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if library.canCreate() {
                        editorID = nil
                        showEditor = true
                    } else {
                        paywall = .limit
                    }
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityIdentifier("event.add")
                .accessibilityLabel(L10n.add)
            }
        }
        .sheet(isPresented: $showEditor) {
            NavigationStack {
                EventEditorView(eventID: editorID, paywall: $paywall)
            }
        }
    }

    private var list: some View {
        let events = library.sortedEvents()
        return List {
            if library.usingMemoryStore {
                Text(L10n.storeWarning)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            if events.isEmpty {
                Section {
                    Text(L10n.listEmptyTitle)
                        .font(.headline)
                    Text(L10n.listEmptyBody)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    ForEach(EventSuggestion.all) { suggestion in
                        Button(suggestion.title) {
                            addSuggestion(suggestion)
                        }
                        .accessibilityIdentifier("suggestion.\(suggestion.id)")
                    }
                }
            } else {
                section(.today, title: L10n.sectionToday, events: events)
                section(.upcoming, title: L10n.sectionUpcoming, events: events)
                section(.past, title: L10n.sectionPast, events: events)
            }
        }
    }

    @ViewBuilder
    private func section(_ phase: CountdownPhase, title: String, events: [CountdownEvent]) -> some View {
        let rows = events.filter { library.reading(for: $0).phase == phase }
        if !rows.isEmpty {
            Section(title) {
                ForEach(rows, id: \.id) { event in
                    NavigationLink(value: event.id) {
                        row(event)
                    }
                    .accessibilityIdentifier("event.row")
                }
            }
        }
    }

    private func row(_ event: CountdownEvent) -> some View {
        let reading = library.reading(for: event)
        let presentation = CountdownPresentationBuilder.make(reading: reading, unit: library.unit, name: event.name)
        return HStack(spacing: 12) {
            SymbolBadge(symbolRaw: event.symbolRaw)
                .frame(width: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(event.name)
                    .font(.headline)
                Text(presentation.sentence)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            ProgressRing(progress: reading.progress, color: EventPalette.named(event.paletteID).color, lineWidth: 3)
                .frame(width: 28, height: 28)
        }
        .padding(.vertical, 4)
    }

    private func addSuggestion(_ suggestion: EventSuggestion) {
        guard library.canCreate() else {
            paywall = .limit
            return
        }
        let draft = suggestion.draft(yearlyIfUnlocked: false)
        if case .saved(let id) = library.create(draft) {
            open(id)
        }
    }

    private func open(_ id: UUID) {
        path = [id]
    }
}
