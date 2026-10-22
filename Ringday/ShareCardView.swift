import SwiftUI
import UIKit
import RingdayKit

struct ShareCardView: View {
    var model: CountdownFaceModel
    var showsWatermark: Bool

    var body: some View {
        let palette = EventPalette.named(model.paletteID)
        VStack(spacing: 16) {
            Spacer(minLength: 0)
            CountdownFace(model: model, family: .hero)
                .foregroundStyle(.white)
            Text(model.name)
                .font(.title.weight(.semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
            Text(model.presentation.kind == .countUp ? model.presentation.phrase : model.presentation.countLine)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.9))
            if model.presentation.kind == .countUp, !model.presentation.sinceLine.isEmpty {
                Text(model.presentation.sinceLine)
                    .font(.callout)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.85))
            }
            Spacer(minLength: 0)
            if showsWatermark {
                Text(L10n.watermark)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .padding(28)
        .frame(width: 360, height: 640)
        .background(palette.gradient)
    }
}

struct ShareExportButton: View {
    var model: CountdownFaceModel
    var showsWatermark: Bool
    @State private var image: Image?

    var body: some View {
        Group {
            if let image {
                ShareLink(item: image, preview: SharePreview(model.name, image: image)) {
                    Label(L10n.share, systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .ringdayGlassButton(prominent: true)
                .accessibilityIdentifier("share.card")
            } else {
                ProgressView()
            }
        }
        .task(id: taskKey) {
            image = render()
        }
    }

    private var taskKey: String {
        "\(model.name)-\(model.presentation.sentence)-\(showsWatermark)"
    }

    @MainActor
    private func render() -> Image? {
        let renderer = ImageRenderer(content: ShareCardView(model: model, showsWatermark: showsWatermark))
        renderer.scale = 3
        guard let uiImage = renderer.uiImage else { return nil }
        return Image(uiImage: uiImage)
    }
}
