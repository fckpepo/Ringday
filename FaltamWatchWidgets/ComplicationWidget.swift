import FaltamKit
import SwiftUI
import WidgetKit

struct WatchCountdownEntry: TimelineEntry {
    var date: Date
    var model: CountdownFaceModel
    var isUnlocked: Bool
}

struct WatchCountdownProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> WatchCountdownEntry {
        WatchCountdownEntry(date: .now, model: .placeholder(), isUnlocked: true)
    }

    func recommendations() -> [AppIntentRecommendation<CountdownWidgetIntent>] {
        [
            AppIntentRecommendation(
                intent: CountdownWidgetIntent(),
                description: LocalizedStringResource("widget.description", defaultValue: "Quantos dias faltam para o que importa.")
            )
        ]
    }

    func snapshot(for configuration: CountdownWidgetIntent, in context: Context) async -> WatchCountdownEntry {
        make(configuration, date: .now, preview: context.isPreview)
    }

    func timeline(for configuration: CountdownWidgetIntent, in context: Context) async -> Timeline<WatchCountdownEntry> {
        let calendar = Calendar.current
        let now = Date()
        let entries = (0..<48).compactMap { hour -> WatchCountdownEntry? in
            guard let date = calendar.date(byAdding: .hour, value: hour, to: now) else { return nil }
            return make(configuration, date: date, preview: false)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }

    private func make(_ configuration: CountdownWidgetIntent, date: Date, preview: Bool) -> WatchCountdownEntry {
        if preview {
            return WatchCountdownEntry(date: date, model: .placeholder(), isUnlocked: true)
        }
        let snapshot = WidgetSnapshot.load()
        let id = configuration.event.flatMap { UUID(uuidString: $0.id) }
        let model = snapshot.model(eventID: id, requestedStyle: configuration.style, now: date)
        return WatchCountdownEntry(date: date, model: model, isUnlocked: snapshot.isUnlocked)
    }
}

struct WatchCountdownView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode
    var entry: WatchCountdownEntry

    var body: some View {
        content
            .containerBackground(for: .widget) {
                if renderingMode == .fullColor && entry.isUnlocked && !entry.model.isEmpty {
                    EventPalette.named(entry.model.paletteID).gradient
                } else {
                    Color.clear
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if !entry.isUnlocked {
            VStack(spacing: 2) {
                Image(systemName: "lock.fill")
                if family == .accessoryRectangular || family == .accessoryInline {
                    Text(L10n.unlockOnIPhone)
                        .font(.caption2)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }
            }
            .accessibilityIdentifier("watch.locked")
        } else {
            CountdownFace(
                model: entry.model,
                family: faceFamily,
                vibrant: renderingMode != .fullColor
            )
        }
    }

    private var faceFamily: CountdownFaceFamily {
        switch family {
        case .accessoryRectangular: .rectangular
        case .accessoryInline: .inline
        case .accessoryCorner: .corner
        default: .circular
        }
    }
}

struct WatchCountdownWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: "io.mietto.faltam.watch.countdown",
            intent: CountdownWidgetIntent.self,
            provider: WatchCountdownProvider()
        ) { entry in
            WatchCountdownView(entry: entry)
        }
        .configurationDisplayName(LocalizedStringResource("widget.name", defaultValue: "Contagem"))
        .description(LocalizedStringResource("widget.description", defaultValue: "Quantos dias faltam para o que importa."))
        .supportedFamilies([
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline,
            .accessoryCorner
        ])
    }
}
