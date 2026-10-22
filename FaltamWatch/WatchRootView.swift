import SwiftUI
import FaltamKit

struct WatchRootView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(EntitlementStore.self) private var entitlements

    var body: some View {
        if LaunchFlags.screen == "watchgallery" {
            NavigationStack {
                WatchGalleryView()
            }
        } else {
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
    }

    private var locked: some View {
        ScrollView {
            VStack(spacing: 6) {
                Image(systemName: "lock.fill")
                    .font(.title3)
                    .accessibilityHidden(true)
                Text(L10n.unlockOnIPhone)
                    .font(.headline)
                    .minimumScaleFactor(0.6)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                Text(L10n.watchLockedBody)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .minimumScaleFactor(0.6)
                    .lineLimit(4)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity)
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
                        Text(library.faceModel(for: event).presentation.countLine)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                .accessibilityElement(children: .combine)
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

    @State private var clockTick = Date.now

    var body: some View {
        if let event = library.event(id: eventID) {
            ViewThatFits(in: .vertical) {
                column(event, checklistLimit: 3)
                column(event, checklistLimit: 0)
            }
            .navigationTitle(event.name)
            .sensoryFeedback(.selection, trigger: library.unit)
            .task(id: event.id) {
                while !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: 30 * 1_000_000_000)
                    if Task.isCancelled { return }
                    clockTick = .now
                }
            }
        } else {
            Text(L10n.widgetEmpty)
        }
    }

    private func column(_ event: CountdownEvent, checklistLimit: Int) -> some View {
        let _ = clockTick
        return VStack(spacing: 4) {
            CountdownFace(model: library.faceModel(for: event), family: .watch)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .frame(minHeight: 64)
            HStack(spacing: 4) {
                ForEach(DisplayUnit.allCases) { unit in
                    Button {
                        library.setUnit(unit)
                    } label: {
                        Text(L10n.unitName(unit))
                            .font(.system(size: 11, weight: library.unit == unit ? .bold : .regular))
                            .minimumScaleFactor(0.4)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, 4)
                    .background(
                        library.unit == unit ? Color.accentColor.opacity(0.28) : Color.gray.opacity(0.18),
                        in: Capsule()
                    )
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("unit.toggle")
            .accessibilityLabel(L10n.unitToggle)
            if entitlements.hasAccess, checklistLimit > 0 {
                ForEach(event.checklistSorted.prefix(checklistLimit), id: \.id) { item in
                    Button {
                        library.toggleChecklist(eventID: event.id, itemID: item.id)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                                .font(.caption2)
                            Text(item.title)
                                .font(.caption2)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("checklist.toggle")
                }
            }
        }
        .padding(.horizontal, 4)
    }
}
