import SwiftUI
import UIKit
import RingdayKit

enum PaywallReason: String, Identifiable {
    case limit
    case style
    case photo
    case theme
    case live
    case milestones
    case recurrence
    case upcoming
    case checklist
    case generic
    case screenshot

    var id: String { rawValue }

    var intro: String {
        switch self {
        case .limit: L10n.reasonLimit
        case .style: L10n.reasonStyle
        case .upcoming: L10n.reasonUpcoming
        default: L10n.reasonGeneric
        }
    }
}

struct PaywallView: View {
    @Environment(EntitlementStore.self) private var entitlements
    @Environment(\.dismiss) private var dismiss
    var intro: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                stylePreview
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: "hourglass")
                        .font(.system(size: 40))
                        .foregroundStyle(Color.accentColor)
                        .accessibilityHidden(true)
                    Text(L10n.paywallTitle)
                        .font(.largeTitle.bold())
                    Text(intro)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 14) {
                    benefit("infinity", L10n.pitchEvents)
                    benefit("applewatch", L10n.pitchWatch)
                    benefit("square.grid.2x2", L10n.pitchWidgets)
                    benefit("photo", L10n.pitchPhoto)
                    benefit("textformat", L10n.pitchThemes)
                    benefit("platter.filled.bottom.iphone", L10n.pitchLive)
                    benefit("bell.badge", L10n.pitchMilestones)
                    benefit("checklist", L10n.pitchChecklist)
                    benefit("list.bullet", L10n.pitchUpcoming)
                    benefit("square.and.arrow.up", L10n.pitchShare)
                }

                lifetimeCard

                RingdayGlassGroup(spacing: 8) {
                    VStack(spacing: 16) {
                        Button {
                            Task { await entitlements.purchase() }
                        } label: {
                            Text(L10n.unlock)
                                .frame(maxWidth: .infinity)
                        }
                        .ringdayGlassButton(prominent: true)
                        .controlSize(.extraLarge)
                        .accessibilityIdentifier("paywall.unlock")

                        Button {
                            Task { await entitlements.restore() }
                        } label: {
                            Text(L10n.restore)
                                .frame(maxWidth: .infinity)
                        }
                        .ringdayGlassButton()
                        .controlSize(.large)
                        .accessibilityIdentifier("paywall.restore")
                    }
                }
                .disabled(entitlements.isBusy)

                if entitlements.isBusy {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                }

                if let error = entitlements.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Text(L10n.oneTime)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
            .padding(24)
        }
        .navigationTitle(L10n.paywallTitle)
        .navigationBarTitleDisplayMode(.inline)
        .ringdayScrollToolbar()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(L10n.notNow) { dismiss() }
                    .accessibilityIdentifier("paywall.close")
            }
        }
        .onChange(of: entitlements.hasAccess) { _, unlocked in
            if unlocked { dismiss() }
        }
    }

    private let previewStyles: [WidgetStyle] = [.minimal, .photo, .bold]

    private var stylePreview: some View {
        GeometryReader { geo in
            let gap: CGFloat = 10
            let side = min(112, (geo.size.width - gap * 2) / 3)
            HStack(spacing: gap) {
                ForEach(previewStyles) { style in
                    VStack(spacing: 6) {
                        widgetFace(style)
                            .scaleEffect(side / 158)
                            .frame(width: side, height: side)
                            .clipped()
                        Text(L10n.styleName(style))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(L10n.styleName(style))
                }
            }
        }
        .frame(height: 136)
        .accessibilityElement(children: .contain)
    }

    private func widgetFace(_ style: WidgetStyle) -> some View {
        var model = CountdownFaceModel.placeholder()
        model.style = style
        model.isUnlocked = true
        let photo = style == .photo ? Self.previewPhoto : nil
        return CountdownFace(model: model, family: .small, photo: photo)
            .padding(8)
            .frame(width: 158, height: 158)
            .background { CountdownWidgetBackdrop(model: model, vibrant: false, photo: photo) }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .allowsHitTesting(false)
    }

    private static let previewPhoto: Image = {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 80, height: 80))
        let image = renderer.image { context in
            let colors = [
                UIColor(red: 0.18, green: 0.42, blue: 0.48, alpha: 1).cgColor,
                UIColor(red: 0.93, green: 0.62, blue: 0.38, alpha: 1).cgColor
            ] as CFArray
            guard let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors,
                locations: [0, 1]
            ) else { return }
            context.cgContext.drawLinearGradient(
                gradient,
                start: .zero,
                end: CGPoint(x: 80, y: 80),
                options: []
            )
        }
        return Image(uiImage: image)
    }()

    private var lifetimeCard: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(L10n.lifetimeTitle)
                    .font(.headline)
                Text(L10n.lifetimeDetail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if let price = entitlements.product?.displayPrice {
                Text(price)
                    .font(.headline)
                    .monospacedDigit()
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.accentColor, lineWidth: 1.5)
        }
        .accessibilityElement(children: .combine)
    }

    private func benefit(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: symbol)
                .frame(width: 24)
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
            Text(text)
                .font(.body)
        }
    }
}
