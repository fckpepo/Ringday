import SwiftUI
import RingdayKit

struct WidgetGalleryView: View {
    @Environment(CountdownLibrary.self) private var library

    private let families: [(String, CountdownFaceFamily, CGFloat, CGFloat, Bool)] = [
        ("small", .small, 158, 158, false),
        ("medium", .medium, 338, 158, false),
        ("large", .large, 338, 354, false),
        ("circular", .circular, 76, 76, false),
        ("rectangular", .rectangular, 172, 76, false),
        ("inline", .inline, 320, 36, false),
        ("standby", .large, 320, 360, true)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ForEach(Array(WidgetStyle.allCases.enumerated()), id: \.element.id) { index, style in
                    styleSection(style, index: index)
                }
                upcomingSection
                liveSection
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .navigationTitle(L10n.galleryTitle)
        .accessibilityIdentifier("gallery.widgets")
    }

    private func styleSection(_ style: WidgetStyle, index: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.styleName(style))
                .font(.title2.bold())
            ForEach(Array(families.enumerated()), id: \.offset) { offset, item in
                let model = sample(index: index + offset, style: style)
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.4 ? L10n.galleryStandBy : L10n.galleryFamily(item.0))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    widget(model: model, family: item.1, width: item.2, height: item.3, standby: item.4)
                }
            }
        }
    }

    private func widget(model: CountdownFaceModel, family: CountdownFaceFamily, width: CGFloat, height: CGFloat, standby: Bool) -> some View {
        CountdownFace(model: model, family: family, vibrant: standby, photo: nil)
            .padding(family == .inline ? 4 : 8)
            .frame(width: width, height: height)
            .background {
                if standby {
                    Color.black
                } else {
                    CountdownWidgetBackdrop(model: model, vibrant: false)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: family == .inline ? 8 : 22, style: .continuous))
            .environment(\.colorScheme, standby ? .dark : .light)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var upcomingSection: some View {
        let rows = library.sortedEvents().filter { library.reading(for: $0).phase != .past }.prefix(3).map { event in
            var model = library.faceModel(for: event)
            model.style = .classic
            return model
        }
        return VStack(alignment: .leading, spacing: 12) {
            Text(L10n.upcomingWidgetName)
                .font(.title2.bold())
            UpcomingFace(rows: Array(rows), locked: false)
                .padding(8)
                .frame(width: 338, height: 158)
                .background { paletteBackdrop(rows.first) }
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            UpcomingFace(rows: Array(rows), locked: false)
                .padding(8)
                .frame(width: 338, height: 354)
                .background { paletteBackdrop(rows.first) }
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            UpcomingFace(rows: [], locked: true)
                .padding(8)
                .frame(width: 338, height: 158)
                .background(Color.gray.opacity(0.15), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    private func paletteBackdrop(_ model: CountdownFaceModel?) -> some View {
        Group {
            if let model {
                EventPalette.named(model.paletteID).gradient
            } else {
                Color.gray.opacity(0.2)
            }
        }
    }

    private var liveSection: some View {
        let model = liveModel
        let countUp = model.presentation.kind == .countUp
        let headline = countUp
            ? model.presentation.compactCount
            : ActivityCopy.headline(
                phase: model.presentation.phase,
                days: model.presentation.showsToday ? 0 : (model.presentation.number ?? 0),
                hours: model.presentation.timerTarget == nil ? 0 : (model.presentation.number ?? 0),
                minutes: 0
            )
        let timer = !countUp && model.presentation.timerTarget != nil
        let lockHeadline = countUp
            ? model.presentation.compactCount
            : (model.presentation.showsToday ? L10n.todayKicker : (model.presentation.clockText ?? headline))
        return VStack(alignment: .leading, spacing: 12) {
            Text(L10n.galleryLive)
                .font(.title2.bold())
            labeled(L10n.galleryLock) {
                CountdownActivityPreview(
                    name: model.name,
                    symbolRaw: model.symbolRaw,
                    paletteID: model.paletteID,
                    headline: lockHeadline,
                    target: model.presentation.timerTarget ?? .now,
                    showsTimer: timer,
                    kind: .lock
                )
            }
            labeled(L10n.galleryCompact) {
                CountdownActivityPreview(
                    name: model.name,
                    symbolRaw: model.symbolRaw,
                    paletteID: model.paletteID,
                    headline: countUp ? model.presentation.compactCount : (model.presentation.clockText ?? headline),
                    target: model.presentation.timerTarget ?? .now,
                    showsTimer: timer,
                    kind: .compact
                )
            }
            labeled(L10n.galleryExpanded) {
                CountdownActivityPreview(
                    name: model.name,
                    symbolRaw: model.symbolRaw,
                    paletteID: model.paletteID,
                    headline: countUp ? model.presentation.phrase : (model.presentation.clockText ?? headline),
                    target: model.presentation.timerTarget ?? .now,
                    showsTimer: timer,
                    kind: .expanded
                )
                .frame(maxWidth: 360)
            }
        }
    }

    private func labeled(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            content()
        }
    }

    private var liveModel: CountdownFaceModel {
        let events = library.sortedEvents()
        if let soon = events.first(where: { library.reading(for: $0).usesClock }) {
            return library.faceModel(for: soon)
        }
        if let first = events.first {
            return library.faceModel(for: first)
        }
        return .placeholder()
    }

    private func sample(index: Int, style: WidgetStyle) -> CountdownFaceModel {
        let events = library.sortedEvents()
        var model: CountdownFaceModel
        if events.isEmpty {
            model = .placeholder()
        } else {
            model = library.faceModel(for: events[index % events.count])
        }
        model.style = style
        return model
    }
}
