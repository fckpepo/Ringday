import EventKit
import SwiftUI
import RingdayKit

struct CalendarImportView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    @Binding var paywall: PaywallReason?
    @State private var store = EKEventStore()
    @State private var events: [EKEvent] = []
    @State private var denied = false
    @State private var loaded = false

    var body: some View {
        Group {
            if !loaded {
                ProgressView()
            } else if denied {
                ContentUnavailableView {
                    Label(L10n.calendarDenied, systemImage: "calendar.badge.exclamationmark")
                } actions: {
                    Button(L10n.calendarAllow) { Task { await load() } }
                        .accessibilityIdentifier("calendar.import")
                }
            } else if events.isEmpty {
                ContentUnavailableView(L10n.calendarEmpty, systemImage: "calendar")
            } else {
                List(events, id: \.eventIdentifier) { event in
                    Button {
                        importEvent(event)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.title ?? L10n.appName)
                                .font(.headline)
                            Text(event.startDate.formatted(date: .abbreviated, time: event.isAllDay ? .omitted : .shortened))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityIdentifier("calendar.import")
                }
            }
        }
        .navigationTitle(L10n.calendarTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(L10n.cancel) { dismiss() }
            }
        }
        .task { await load() }
    }

    private func load() async {
        do {
            let granted = try await store.requestFullAccessToEvents()
            denied = !granted
            guard granted else {
                loaded = true
                return
            }
            let start = Date.now
            let end = Calendar.current.date(byAdding: .year, value: 2, to: start) ?? start
            let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
            events = store.events(matching: predicate)
                .sorted { $0.startDate < $1.startDate }
                .prefix(200)
                .map { $0 }
            loaded = true
        } catch {
            denied = true
            loaded = true
        }
    }

    private func importEvent(_ event: EKEvent) {
        guard library.canCreate() else {
            paywall = .limit
            return
        }
        let draft = EventDraft(
            name: event.title ?? L10n.appName,
            scheduledDate: event.startDate,
            hasTime: !event.isAllDay,
            symbolRaw: "emoji:📅",
            paletteID: "lagoon"
        )
        if case .saved = library.create(draft) {
            dismiss()
        }
    }
}
