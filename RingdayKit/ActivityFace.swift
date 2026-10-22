import SwiftUI

public enum ActivityCopy {
    public static func headline(phase: CountdownPhase, days: Int, hours: Int, minutes: Int) -> String {
        if phase == .today && hours == 0 && minutes == 0 {
            return L10n.todayKicker
        }
        if hours > 0 && minutes > 0 && hours < 24 {
            return String(format: "%d:%02d", hours, minutes)
        }
        if hours > 0 && days == 0 {
            return String(hours)
        }
        if phase == .today {
            return L10n.todayKicker
        }
        return String(max(days, 0))
    }

    public static func showsTimer(phase: CountdownPhase, hours: Int, minutes: Int) -> Bool {
        if phase == .today && hours == 0 && minutes == 0 { return false }
        return true
    }
}

#if os(iOS)
public struct CountdownActivityPreview: View {
    public enum Kind: Sendable {
        case lock
        case expanded
        case compact
    }

    public var name: String
    public var symbolRaw: String
    public var paletteID: String
    public var headline: String
    public var target: Date
    public var showsTimer: Bool
    public var kind: Kind
    public var painted: Bool

    public init(
        name: String,
        symbolRaw: String,
        paletteID: String,
        headline: String,
        target: Date,
        showsTimer: Bool,
        kind: Kind,
        painted: Bool = true
    ) {
        self.name = name
        self.symbolRaw = symbolRaw
        self.paletteID = paletteID
        self.headline = headline
        self.target = target
        self.showsTimer = showsTimer
        self.kind = kind
        self.painted = painted
    }

    public var body: some View {
        switch kind {
        case .lock: lock
        case .expanded: expanded
        case .compact: compact
        }
    }

    private var tint: Color { EventPalette.named(paletteID).color }

    private var lock: some View {
        HStack(spacing: 12) {
            SymbolBadge(symbolRaw: symbolRaw, font: .title2)
                .foregroundStyle(tint)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.headline)
                    .lineLimit(1)
                Text(headline)
                    .font(.title2.weight(.bold))
                    .monospacedDigit()
                if showsTimer {
                    Text(target, style: .timer)
                        .font(.caption)
                        .monospacedDigit()
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
        .background {
            if painted {
                RoundedRectangle(cornerRadius: 20, style: .continuous).fill(tint.opacity(0.25))
            }
        }
    }

    private var expanded: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                SymbolBadge(symbolRaw: symbolRaw)
                Spacer(minLength: 0)
                Text(headline)
                    .font(.headline)
                    .monospacedDigit()
                    .lineLimit(1)
            }
            Text(name)
                .font(.caption)
                .lineLimit(1)
            if showsTimer {
                Text(target, style: .timer)
                    .font(.caption2)
                    .monospacedDigit()
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.black.opacity(0.88), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .foregroundStyle(.white)
    }

    private var compact: some View {
        HStack(spacing: 6) {
            SymbolBadge(symbolRaw: symbolRaw, font: .caption)
            Text(headline)
                .font(.caption.weight(.bold))
                .monospacedDigit()
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.black.opacity(0.88), in: Capsule())
        .foregroundStyle(.white)
    }
}
#endif

public struct CountdownWidgetBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme
    public var model: CountdownFaceModel
    public var vibrant: Bool
    public var photo: Image?

    public init(model: CountdownFaceModel, vibrant: Bool, photo: Image? = nil) {
        self.model = model
        self.vibrant = vibrant
        self.photo = photo
    }

    public var body: some View {
        if vibrant || model.isEmpty {
            Color.clear
        } else {
            switch model.style {
            case .photo:
                ZStack {
                    if let photo {
                        photo.resizable().scaledToFill()
                    } else {
                        Color.black
                    }
                    LinearGradient(
                        colors: [.black.opacity(0.05), .black.opacity(0.5)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
            case .minimal:
                colorScheme == .dark ? Color.black : Color.white
            case .bold:
                EventPalette.named(model.paletteID).color
            case .classic, .ring:
                EventPalette.named(model.paletteID).gradient
            }
        }
    }
}

public struct WatchComplicationChrome: View {
    public var model: CountdownFaceModel
    public var family: CountdownFaceFamily
    public var vibrant: Bool
    public var isUnlocked: Bool

    public init(model: CountdownFaceModel, family: CountdownFaceFamily, vibrant: Bool, isUnlocked: Bool) {
        self.model = model
        self.family = family
        self.vibrant = vibrant
        self.isUnlocked = isUnlocked
    }

    public var body: some View {
        Group {
            if !isUnlocked {
                VStack(spacing: 2) {
                    Image(systemName: "lock.fill")
                    if family == .rectangular || family == .inline {
                        Text(L10n.unlockOnIPhone)
                            .font(.caption2)
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                    }
                }
                .accessibilityIdentifier("watch.locked")
            } else {
                CountdownFace(model: model, family: family, vibrant: vibrant)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
