import SwiftUI
import UIKit
import RingdayKit

struct EventListView: View {
    @Environment(CountdownLibrary.self) private var library
    @Binding var showEditor: Bool
    @Binding var paywall: PaywallReason?
    @State private var editorID: UUID?
    @State private var showAchievements = false
    @ScaledMetric(relativeTo: .title) private var heroCountSize: CGFloat = 52
    @ScaledMetric(relativeTo: .title2) private var rowCountSize: CGFloat = 28

    var body: some View {
        list
            .navigationTitle(L10n.appName)
            .ringdayScrollToolbar()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showAchievements = true
                    } label: {
                        Image(systemName: "medal.fill")
                    }
                    .accessibilityIdentifier("achievements.open")
                    .accessibilityLabel(L10n.achievementOpen)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        beginCreate()
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityIdentifier("event.add")
                    .accessibilityLabel(L10n.add)
                }
            }
            .navigationDestination(isPresented: $showAchievements) {
                AchievementsView(paywall: $paywall)
            }
            .sheet(isPresented: $showEditor) {
                NavigationStack {
                    EventEditorView(eventID: editorID, paywall: $paywall)
                }
            }
    }

    private var list: some View {
        let events = library.sortedEvents()
        let hero = events.first { event in
            event.kind == .countUp || library.reading(for: event).phase != .past
        }
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                if library.usingMemoryStore {
                    Text(L10n.storeWarning)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                if events.isEmpty {
                    ContentUnavailableView {
                        Label(L10n.listEmptyTitle, systemImage: "calendar.badge.plus")
                    } description: {
                        Text(L10n.listEmptyBody)
                    } actions: {
                        Button(L10n.add) { beginCreate() }
                            .ringdayGlassButton(prominent: true)
                    }
                    .frame(maxWidth: .infinity, minHeight: 420)
                } else {
                    if let hero {
                        sectionHeader(hero.kind == .countUp ? L10n.countUpSection : L10n.listNext)
                        NavigationLink(value: hero.id) {
                            heroCard(hero)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("event.row")
                    }
                    section(.today, title: L10n.sectionToday, events: events, skipping: hero?.id)
                    section(.upcoming, title: L10n.sectionUpcoming, events: events, skipping: hero?.id)
                    countUpSection(events: events, skipping: hero?.id)
                    section(.past, title: L10n.sectionPast, events: events, skipping: hero?.id)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 8)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private func section(_ phase: CountdownPhase, title: String, events: [CountdownEvent], skipping skipped: UUID?) -> some View {
        let rows = events.filter { event in
            event.id != skipped && event.kind == .countdown && library.reading(for: event).phase == phase
        }
        if !rows.isEmpty {
            sectionHeader(title)
            ForEach(rows, id: \.id) { event in
                NavigationLink(value: event.id) {
                    compactCard(event)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("event.row")
            }
        }
    }

    @ViewBuilder
    private func countUpSection(events: [CountdownEvent], skipping skipped: UUID?) -> some View {
        let rows = events.filter { $0.kind == .countUp && $0.id != skipped }
        if !rows.isEmpty {
            sectionHeader(L10n.countUpSection)
            ForEach(rows, id: \.id) { event in
                NavigationLink(value: event.id) {
                    compactCard(event)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("event.row")
            }
        }
    }

    private func heroCard(_ event: CountdownEvent) -> some View {
        let reading = library.reading(for: event)
        let presentation = CountdownPresentationBuilder.make(reading: reading, unit: library.unit, name: event.name)
        let pair = countPair(presentation)
        let palette = EventPalette.named(event.paletteID)
        return HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                SymbolBadge(symbolRaw: event.symbolRaw, font: .largeTitle)
                    .accessibilityHidden(true)
                Text(event.name)
                    .font(.title2.bold())
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(pair.primary)
                    .font(.system(size: pair.primary.count > 4 ? heroCountSize * 0.62 : heroCountSize, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                    .contentTransition(.numericText())
                    .animation(.snappy, value: pair.primary)
                if !pair.secondary.isEmpty {
                    Text(pair.secondary)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                if !presentation.sinceLine.isEmpty {
                    Text(presentation.sinceLine)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                }
            }
            Spacer(minLength: 0)
            ProgressRing(progress: reading.progress, color: palette.color, lineWidth: 8)
                .frame(width: 92, height: 92)
                .accessibilityHidden(true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            LinearGradient(
                colors: [palette.color.opacity(0.32), palette.secondary.opacity(0.14)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(presentation.listAccessibilityLabel(name: event.name))
    }

    private func compactCard(_ event: CountdownEvent) -> some View {
        let reading = library.reading(for: event)
        let presentation = CountdownPresentationBuilder.make(reading: reading, unit: library.unit, name: event.name)
        let pair = countPair(presentation)
        let palette = EventPalette.named(event.paletteID)
        return HStack(spacing: 12) {
            SymbolBadge(symbolRaw: event.symbolRaw, font: .title3)
                .frame(width: 48, height: 48)
                .background(palette.color, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
            Text(event.name)
                .font(.headline)
                .foregroundStyle(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 0) {
                Text(pair.primary)
                    .font(.system(size: pair.primary.count > 4 ? rowCountSize * 0.68 : rowCountSize, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .contentTransition(.numericText())
                if !pair.secondary.isEmpty {
                    Text(pair.secondary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(presentation.listAccessibilityLabel(name: event.name))
    }

    /// Big digits plus a short unit. Clock readouts stay one labeled string so the minutes are not dropped.
    private func countPair(_ presentation: CountdownPresentation) -> (primary: String, secondary: String) {
        if presentation.showsToday {
            return (L10n.todayCompact, "")
        }
        if presentation.clockText != nil {
            return (presentation.compactCount, "")
        }
        return (String(presentation.number ?? 0), presentation.unit)
    }

    private func beginCreate() {
        guard library.canCreate() else {
            paywall = .limit
            return
        }
        editorID = nil
        showEditor = true
    }
}
