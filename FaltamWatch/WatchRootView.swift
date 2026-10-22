import SwiftUI
import FaltamKit

struct WatchRootView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(EntitlementStore.self) private var entitlements

    var body: some View {
        NavigationStack {
            Group {
                if !entitlements.didCheck && !entitlements.forceUnlocked {
                    ProgressView()
                } else if entitlements.hasAccess {
                    list
                } else {
                    locked
                }
            }
        }
    }

    private var locked: some View {
        ScrollView {
            VStack(spacing: 8) {
                Image(systemName: "lock.fill")
                    .font(.title2)
                    .accessibilityHidden(true)
                Text(L10n.unlockOnIPhone)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                Text(L10n.watchLockedBody)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
        .accessibilityIdentifier("watch.locked")
    }

    private var list: some View {
        let events = library.sortedEvents()
        return List {
            if events.isEmpty {
                Text(L10n.widgetEmpty)
                    .font(.caption)
            }
            ForEach(events, id: \.id) { event in
                NavigationLink {
                    WatchDetail(eventID: event.id)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(event.name)
                            .lineLimit(1)
                        Text(library.faceModel(for: event).presentation.sentence)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                .accessibilityIdentifier("watch.event")
            }
        }
        .navigationTitle(L10n.appName)
    }
}

private struct WatchDetail: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(EntitlementStore.self) private var entitlements
    var eventID: UUID

    var body: some View {
        if let event = library.event(id: eventID) {
            let model = library.faceModel(for: event)
            ScrollView {
                VStack(spacing: 8) {
                    CountdownFace(model: model, family: .hero)
                    Picker(L10n.unitToggle, selection: unitBinding) {
                        ForEach(DisplayUnit.allCases) { unit in
                            Text(L10n.unitName(unit)).tag(unit)
                        }
                    }
                    .accessibilityIdentifier("unit.toggle")
                    if entitlements.hasAccess {
                        ForEach(event.checklistSorted, id: \.id) { item in
                            Button {
                                library.toggleChecklist(eventID: event.id, itemID: item.id)
                            } label: {
                                HStack {
                                    Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                                    Text(item.title)
                                        .lineLimit(2)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("checklist.toggle")
                        }
                    }
                }
                .padding(.horizontal, 4)
            }
            .navigationTitle(event.name)
            .sensoryFeedback(.selection, trigger: library.unit)
        } else {
            Text(L10n.widgetEmpty)
        }
    }

    private var unitBinding: Binding<DisplayUnit> {
        Binding(get: { library.unit }, set: { library.setUnit($0) })
    }
}
