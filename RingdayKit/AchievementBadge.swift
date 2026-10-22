import SwiftUI

/// Earned, pending, and locked achievement marks. Gallery, celebration, and Watch share this view.
public struct AchievementBadge: View {
    public enum Style: Equatable, Sendable {
        case earned
        case pending
        case locked
    }

    public var id: String
    public var style: Style
    public var diameter: CGFloat
    public var symbolFont: Font
    public var outlineWidth: CGFloat

    public init(
        id: String,
        style: Style,
        diameter: CGFloat,
        symbolFont: Font = .title2,
        outlineWidth: CGFloat = 2
    ) {
        self.id = id
        self.style = style
        self.diameter = diameter
        self.symbolFont = symbolFont
        self.outlineWidth = outlineWidth
    }

    /// Count-up fills with coral. Countdown and general fill with blue.
    /// Both pass WCAG AA under a white symbol. The lighter coral does not.
    public static func fill(for id: String) -> BrandColor {
        L10n.achievementUsesBlue(id) ? Brand.blue : Brand.coralFill
    }

    public var body: some View {
        let earned = style == .earned
        ZStack {
            if earned {
                Circle()
                    .fill(Self.fill(for: id).color)
            } else {
                Circle()
                    .strokeBorder(Color.secondary, lineWidth: outlineWidth)
            }
            Image(systemName: L10n.achievementSymbol(id))
                .font(symbolFont)
                .foregroundStyle(earned ? Color.white : Color.secondary)
                .accessibilityHidden(true)
        }
        .frame(width: diameter, height: diameter)
        .overlay(alignment: .bottomTrailing) {
            if style == .locked {
                Image(systemName: "lock.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Brand.blue.color)
                    .padding(5)
                    .background(Circle().fill(.background))
                    .accessibilityHidden(true)
            }
        }
        .accessibilityHidden(true)
    }
}
