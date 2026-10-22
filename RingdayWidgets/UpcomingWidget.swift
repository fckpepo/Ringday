import RingdayKit
import SwiftUI
import WidgetKit

struct UpcomingEntry: TimelineEntry {
    var date: Date
    var rows: [CountdownFaceModel]
    var isUnlocked: Bool
}

struct UpcomingProvider: TimelineProvider {
    func placeholder(in context: Context) -> UpcomingEntry {
        UpcomingEntry(date: .now, rows: [.placeholder()], isUnlocked: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (UpcomingEntry) -> Void) {
        completion(entry(date: .now, preview: context.isPreview))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UpcomingEntry>) -> Void) {
        let calendar = Calendar.current
        let now = Date()
        if !context.isPreview {
            AchievementRefresh.evaluateWidgetSnapshot(WidgetSnapshot.load(), now: now, calendar: calendar)
        }
        let entries = (0..<48).compactMap { hour -> UpcomingEntry? in
            guard let date = calendar.date(byAdding: .hour, value: hour, to: now) else { return nil }
            return entry(date: date, preview: false)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func entry(date: Date, preview: Bool) -> UpcomingEntry {
        if preview {
            return UpcomingEntry(date: date, rows: [.placeholder(), .placeholder(), .placeholder()], isUnlocked: true)
        }
        let snapshot = WidgetSnapshot.load()
        let unlocked = Entitlement.allows(.upcomingWidget, isUnlocked: snapshot.isUnlocked)
        let rows = unlocked ? snapshot.upcoming(limit: 3, now: date) : []
        return UpcomingEntry(date: date, rows: rows, isUnlocked: unlocked)
    }
}

struct UpcomingWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: UpcomingEntry

    var body: some View {
        UpcomingFace(rows: entry.rows, locked: !entry.isUnlocked)
            .padding(family == .systemLarge ? 8 : 4)
            .containerBackground(for: .widget) {
                if let first = entry.rows.first, entry.isUnlocked {
                    EventPalette.named(first.paletteID).gradient
                } else {
                    Color.clear
                }
            }
            .widgetURL(url)
    }

    private var url: URL? {
        if !entry.isUnlocked { return URL(string: "ringday://unlock") }
        guard let id = entry.rows.first?.eventID else { return nil }
        return URL(string: "ringday://event/\(id.uuidString)")
    }
}

struct UpcomingWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "io.mietto.ringday.upcoming", provider: UpcomingProvider()) { entry in
            UpcomingWidgetView(entry: entry)
        }
        .configurationDisplayName(LocalizedStringResource("widget.upcoming.name", defaultValue: "Próximas"))
        .description(LocalizedStringResource("widget.upcoming.description", defaultValue: "As 3 próximas contagens."))
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
