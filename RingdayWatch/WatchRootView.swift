import SwiftUI
import RingdayKit

struct WatchRootView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(EntitlementStore.self) private var entitlements

    var body: some View {
        NavigationStack {
            switch WatchLaunch.route(
                screen: LaunchFlags.screen,
                hasAccess: entitlements.hasAccess,
                didCheck: entitlements.didCheck
            ) {
            case .gallery:
                WatchGalleryView()
            case .detail:
                if let id = screenshotEventID {
                    WatchDetail(eventID: id)
                } else {
                    list
                }
            case .achievements:
                WatchAchievementsView()
            case .list:
                list
            case .locked:
                locked
            case .checking:
                ProgressView()
            }
        }
    }

    private var screenshotEventID: UUID? {
        let events = library.sortedEvents()
        let preferred = events.first { $0.kind == .countUp }
            ?? events.first { library.reading(for: $0).phase != .past }
            ?? events.first
        return preferred?.id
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
        let ordered = WatchLaunch.orderedEvents(
            library.sortedEvents(),
            isCountUp: { $0.kind == .countUp },
            countUpFirst: LaunchFlags.watchCountUpFirst
        )
        let lead = ordered.prefix { $0.kind != .countUp }
        let afterLead = ordered.dropFirst(lead.count)
        let countUps = afterLead.prefix { $0.kind == .countUp }
        let tail = afterLead.dropFirst(countUps.count)
        return List {
            Section {
                NavigationLink {
                    WatchAchievementsView()
                } label: {
                    Label(L10n.achievements, systemImage: "medal.fill")
                }
                .accessibilityIdentifier("watch.achievements.open")
            }
            if ordered.isEmpty {
                Text(L10n.widgetEmpty)
                    .font(.caption)
            } else {
                ForEach(Array(lead), id: \.id) { event in
                    eventRow(event)
                }
                if !countUps.isEmpty {
                    Section(L10n.countUpSection) {
                        ForEach(Array(countUps), id: \.id) { event in
                            eventRow(event)
                        }
                    }
                }
                ForEach(Array(tail), id: \.id) { event in
                    eventRow(event)
                }
            }
        }
        .navigationTitle(L10n.appName)
    }

    private func eventRow(_ event: CountdownEvent) -> some View {
        let presentation = library.faceModel(for: event).presentation
        let pair = watchCount(presentation)
        let label = presentation.listAccessibilityLabel(name: event.name)
        return NavigationLink {
            WatchDetail(eventID: event.id)
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(event.name)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 6)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(pair.primary)
                        .font(.system(size: pair.primary.count > 4 ? 15 : 22, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                        .contentTransition(.numericText())
                    if !pair.secondary.isEmpty {
                        Text(pair.secondary)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                .layoutPriority(1)
            }
        }
        .accessibilityLabel(label)
        .accessibilityIdentifier("watch.event")
    }

    private func watchCount(_ presentation: CountdownPresentation) -> (primary: String, secondary: String) {
        if presentation.showsToday {
            return (L10n.todayCompact, "")
        }
        if presentation.clockText != nil {
            return (presentation.compactCount, "")
        }
        return (String(presentation.number ?? 0), presentation.unit)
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
            if event.kind == .countUp {
                let presentation = library.faceModel(for: event).presentation
                Text(presentation.sinceLine.isEmpty ? presentation.phrase : presentation.sinceLine)
                    .font(.caption2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .lineLimit(2)
            }
            if event.kind == .countdown {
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
            }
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
