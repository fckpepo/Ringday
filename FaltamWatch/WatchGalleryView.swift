import SwiftUI
import FaltamKit

struct WatchGalleryView: View {
    @Environment(CountdownLibrary.self) private var library

    private let families: [(CountdownFaceFamily, CGFloat, CGFloat)] = [
        (.circular, 72, 72),
        (.rectangular, 152, 64),
        (.inline, 160, 28),
        (.corner, 64, 64)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(L10n.galleryComplications)
                    .font(.headline)
                ForEach(Array(families.enumerated()), id: \.offset) { _, item in
                    WatchComplicationChrome(
                        model: sample,
                        family: item.0,
                        vibrant: false,
                        isUnlocked: true
                    )
                    .frame(width: item.1, height: item.2)
                    .background {
                        CountdownWidgetBackdrop(model: sample, vibrant: false)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                WatchComplicationChrome(
                    model: sample,
                    family: .rectangular,
                    vibrant: false,
                    isUnlocked: false
                )
                .frame(maxWidth: .infinity, minHeight: 52)
            }
            .padding(.horizontal, 4)
        }
        .navigationTitle(L10n.galleryComplications)
        .accessibilityIdentifier("gallery.watch")
    }

    private var sample: CountdownFaceModel {
        let events = library.sortedEvents()
        let event = events.first { event in
            let value = library.reading(for: event)
            return !value.usesClock && value.phase != .past
        } ?? events.first
        if let event {
            var model = library.faceModel(for: event)
            model.style = .ring
            return model
        }
        var model = CountdownFaceModel.placeholder()
        model.style = .ring
        return model
    }
}
