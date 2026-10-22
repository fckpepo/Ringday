import RingdayKit
import SwiftUI
import UIKit
import WidgetKit

struct CountdownEntry: TimelineEntry {
    var date: Date
    var model: CountdownFaceModel
    var isUnlocked: Bool
}

struct CountdownProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> CountdownEntry {
        CountdownEntry(date: .now, model: .placeholder(), isUnlocked: true)
    }

    func recommendations() -> [AppIntentRecommendation<CountdownWidgetIntent>] {
        [
            AppIntentRecommendation(
                intent: CountdownWidgetIntent(),
                description: LocalizedStringResource("widget.description", defaultValue: "Quantos dias faltam para o que importa.")
            )
        ]
    }

    func snapshot(for configuration: CountdownWidgetIntent, in context: Context) async -> CountdownEntry {
        entry(for: configuration, date: .now, preview: context.isPreview)
    }

    func timeline(for configuration: CountdownWidgetIntent, in context: Context) async -> Timeline<CountdownEntry> {
        let calendar = Calendar.current
        let now = Date()
        let entries = (0..<48).compactMap { hour -> CountdownEntry? in
            guard let date = calendar.date(byAdding: .hour, value: hour, to: now) else { return nil }
            return entry(for: configuration, date: date, preview: false)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }

    private func entry(for configuration: CountdownWidgetIntent, date: Date, preview: Bool) -> CountdownEntry {
        if preview {
            return CountdownEntry(date: date, model: .placeholder(), isUnlocked: true)
        }
        let snapshot = WidgetSnapshot.load()
        let id = configuration.event.flatMap { UUID(uuidString: $0.id) }
        let model = snapshot.model(eventID: id, requestedStyle: configuration.style, now: date)
        return CountdownEntry(date: date, model: model, isUnlocked: snapshot.isUnlocked)
    }
}

struct CountdownWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode
    var entry: CountdownEntry

    private var vibrant: Bool { renderingMode != .fullColor }

    var body: some View {
        face
            .containerBackground(for: .widget) { background }
            .widgetURL(widgetURL)
    }

    @ViewBuilder
    private var face: some View {
        CountdownFace(model: entry.model, family: faceFamily, vibrant: vibrant, photo: photo)
            .padding(family == .accessoryInline ? 0 : 4)
    }

    private var faceFamily: CountdownFaceFamily {
        switch family {
        case .systemMedium: .medium
        case .systemLarge: .large
        case .accessoryCircular: .circular
        case .accessoryRectangular: .rectangular
        case .accessoryInline: .inline
        default: .small
        }
    }

    @ViewBuilder
    private var background: some View {
        if vibrant {
            Color.clear
        } else if entry.model.style == .photo, let photo {
            photo.resizable().scaledToFill()
        } else if entry.model.isEmpty {
            Color.clear
        } else {
            EventPalette.named(entry.model.paletteID).gradient
        }
    }

    private var photo: Image? {
        guard entry.isUnlocked, entry.model.style == .photo else { return nil }
        guard let data = PhotoStore.data(relativePath: entry.model.photoRelativePath),
              let image = UIImage(data: data) else { return nil }
        return Image(uiImage: image)
    }

    private var widgetURL: URL? {
        guard let id = entry.model.eventID else { return nil }
        return URL(string: "ringday://event/\(id.uuidString)")
    }
}

struct CountdownWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "io.mietto.ringday.countdown", intent: CountdownWidgetIntent.self, provider: CountdownProvider()) { entry in
            CountdownWidgetView(entry: entry)
        }
        .configurationDisplayName(LocalizedStringResource("widget.name", defaultValue: "Contagem"))
        .description(LocalizedStringResource("widget.description", defaultValue: "Quantos dias faltam para o que importa."))
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}
