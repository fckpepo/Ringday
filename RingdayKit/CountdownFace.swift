import SwiftUI

public enum CountdownFaceFamily: Sendable {
    case inline
    case circular
    case rectangular
    case corner
    case small
    case medium
    case large
    case hero
    case watch
}

public struct SymbolBadge: View {
    public var symbolRaw: String
    public var font: Font = .title2

    public init(symbolRaw: String, font: Font = .title2) {
        self.symbolRaw = symbolRaw
        self.font = font
    }

    public var body: some View {
        switch EventSymbol(storage: symbolRaw) {
        case .emoji(let value):
            Text(value.isEmpty ? "✨" : value)
                .font(font)
        case .system(let name):
            Image(systemName: name)
                .font(font)
        }
    }
}

public struct ProgressRing: View {
    public var progress: Double
    public var color: Color
    public var lineWidth: CGFloat

    public init(progress: Double, color: Color, lineWidth: CGFloat) {
        self.progress = progress
        self.color = color
        self.lineWidth = lineWidth
    }

    public var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.22), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(1, max(0, progress)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L10n.progressLabel)
        .accessibilityValue(L10n.progressPercent(Int((min(1, max(0, progress)) * 100).rounded())))
    }
}

public struct CountdownFace: View {
    public var model: CountdownFaceModel
    public var family: CountdownFaceFamily
    public var vibrant: Bool
    public var photo: Image?

    public init(model: CountdownFaceModel, family: CountdownFaceFamily, vibrant: Bool = false, photo: Image? = nil) {
        self.model = model
        self.family = family
        self.vibrant = vibrant
        self.photo = photo
    }

    public var body: some View {
        Group {
            if model.isEmpty {
                empty
            } else {
                switch family {
                case .inline: inline
                case .circular, .corner: circular
                case .rectangular: rectangular
                case .small: small
                case .medium: medium
                case .large: large
                case .hero: hero
                case .watch: watch
                }
            }
        }
        .foregroundStyle(foreground)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(model.presentation.sentence)
    }

    private var palette: EventPalette { EventPalette.named(model.paletteID) }
    private var foreground: Color { vibrant ? .primary : (usesLightText ? .white : .primary) }
    private var usesLightText: Bool {
        if vibrant { return false }
        if model.style == .photo && photo != nil { return true }
        return family != .hero && family != .watch
    }

    private var accent: Color { vibrant ? .primary : palette.color }
    private var presentation: CountdownPresentation { model.presentation }
    private var design: Font.Design { model.theme.fontDesign }

    private var empty: some View {
        VStack(spacing: 6) {
            Image(systemName: "calendar")
            Text(L10n.widgetEmpty)
                .font(.caption)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var inline: some View {
        HStack(spacing: 4) {
            SymbolBadge(symbolRaw: model.symbolRaw, font: .headline)
                .accessibilityHidden(true)
            Text(presentation.kind == .countUp ? presentation.phrase : presentation.compactCount)
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
    }

    private var circular: some View {
        ZStack {
            if model.style == .ring || family == .circular {
                ProgressRing(progress: presentation.progress, color: accent, lineWidth: 4)
                    .padding(3)
            }
            VStack(spacing: 0) {
                Text(numberText)
                    .font(.system(size: family == .corner ? 16 : 20, weight: .bold, design: design))
                    .monospacedDigit()
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                if !presentation.showsToday, !presentation.unit.isEmpty {
                    Text(shortUnit)
                        .font(.system(size: 9, weight: .semibold, design: design))
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                }
            }
            .padding(6)
        }
    }

    private var rectangular: some View {
        HStack(spacing: 8) {
            SymbolBadge(symbolRaw: model.symbolRaw, font: .title3)
            VStack(alignment: .leading, spacing: 2) {
                Text(model.name)
                    .font(.headline)
                    .lineLimit(1)
                Text(presentation.countLine)
                    .font(.caption)
                    .lineLimit(2)
                if presentation.kind == .countUp, !presentation.sinceLine.isEmpty {
                    Text(presentation.sinceLine)
                        .font(.caption2)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                SymbolBadge(symbolRaw: model.symbolRaw, font: .body)
                Spacer()
                if model.style != .minimal {
                    ProgressRing(progress: presentation.progress, color: accent, lineWidth: 3)
                        .frame(width: 22, height: 22)
                }
            }
            Spacer(minLength: 0)
            if presentation.showsToday {
                Text(presentation.kicker)
                    .font(.title3.weight(.bold))
                    .minimumScaleFactor(0.5)
                    .lineLimit(3)
                Text(model.name)
                    .font(.caption)
                    .lineLimit(1)
            } else if presentation.clockText != nil {
                clockCaption
                Text(presentation.compactCount)
                    .font(.system(size: model.style == .bold ? 28 : 22, weight: .bold, design: design))
                    .minimumScaleFactor(0.4)
                    .lineLimit(3)
            } else {
                if !presentation.kicker.isEmpty {
                    Text(presentation.kicker)
                        .font(.caption.weight(.semibold))
                        .lineLimit(1)
                }
                Text(numberText)
                    .font(.system(size: model.style == .bold ? 48 : 40, weight: .bold, design: design))
                    .monospacedDigit()
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                    .contentTransition(.numericText())
                if !presentation.unit.isEmpty {
                    Text(presentation.unit)
                        .font(.caption)
                        .lineLimit(1)
                }
                if presentation.kind == .countUp {
                    Text(model.name)
                        .font(.caption)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var medium: some View {
        HStack(spacing: 12) {
            if model.style != .minimal {
                ProgressRing(progress: presentation.progress, color: accent, lineWidth: model.style == .ring ? 8 : 6)
                    .frame(width: model.style == .ring ? 84 : 68, height: model.style == .ring ? 84 : 68)
                    .overlay {
                        SymbolBadge(symbolRaw: model.symbolRaw, font: .title2)
                    }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(model.name)
                    .font(.headline)
                    .lineLimit(1)
                if presentation.showsToday {
                    Text(presentation.kicker)
                        .font(.title2.weight(.bold))
                        .minimumScaleFactor(0.5)
                        .lineLimit(2)
                } else if presentation.clockText != nil {
                    clockCaption
                    Text(presentation.compactCount)
                        .font(.system(size: model.style == .bold ? 36 : 28, weight: .bold, design: design))
                        .minimumScaleFactor(0.4)
                        .lineLimit(2)
                } else {
                    if !presentation.kicker.isEmpty {
                        Text(presentation.kicker)
                            .font(.subheadline)
                            .lineLimit(1)
                    }
                    Text(numberText)
                        .font(.system(size: model.style == .bold ? 52 : 42, weight: .bold, design: design))
                        .monospacedDigit()
                        .minimumScaleFactor(0.4)
                        .lineLimit(1)
                        .contentTransition(.numericText())
                    if !presentation.unit.isEmpty {
                        Text(presentation.unit)
                            .font(.subheadline)
                            .lineLimit(1)
                    }
                    if presentation.kind == .countUp, !presentation.sinceLine.isEmpty {
                        Text(presentation.sinceLine)
                            .font(.caption)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var large: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                SymbolBadge(symbolRaw: model.symbolRaw, font: .title)
                Text(model.name)
                    .font(.title3.weight(.semibold))
                    .lineLimit(2)
                Spacer()
            }
            HStack(alignment: .center, spacing: 16) {
                if model.style != .minimal {
                    ProgressRing(progress: presentation.progress, color: accent, lineWidth: 8)
                        .frame(width: 92, height: 92)
                }
                VStack(alignment: .leading, spacing: 0) {
                    if presentation.showsToday {
                        Text(presentation.kicker)
                            .font(.system(size: 36, weight: .bold, design: design))
                            .minimumScaleFactor(0.4)
                            .lineLimit(3)
                    } else if presentation.clockText != nil {
                        clockCaption
                        Text(presentation.compactCount)
                            .font(.system(size: model.style == .bold ? 48 : 40, weight: .bold, design: design))
                            .minimumScaleFactor(0.35)
                            .lineLimit(2)
                    } else {
                        if !presentation.kicker.isEmpty {
                            Text(presentation.kicker)
                                .font(.title3.weight(.medium))
                        }
                        Text(numberText)
                            .font(.system(size: model.style == .bold ? 72 : 60, weight: .bold, design: design))
                            .monospacedDigit()
                            .minimumScaleFactor(0.3)
                            .lineLimit(1)
                            .contentTransition(.numericText())
                        if !presentation.unit.isEmpty {
                            Text(presentation.unit)
                                .font(.title3)
                                .lineLimit(1)
                                .minimumScaleFactor(0.5)
                        }
                        if presentation.kind == .countUp, !presentation.sinceLine.isEmpty {
                            Text(presentation.sinceLine)
                                .font(.subheadline)
                                .lineLimit(2)
                                .minimumScaleFactor(0.7)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            if model.isUnlocked && model.checklistTotal > 0 {
                Text(L10n.checklistProgress(done: model.checklistDone, total: model.checklistTotal))
                    .font(.subheadline)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var hero: some View {
        VStack(spacing: 4) {
            SymbolBadge(symbolRaw: model.symbolRaw, font: .system(size: 44))
                .padding(.bottom, 8)
            if presentation.showsToday {
                Text(presentation.kicker)
                    .font(.system(size: 40, weight: .bold, design: design))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.45)
                    .lineLimit(3)
            } else if let target = presentation.timerTarget {
                if !presentation.kicker.isEmpty {
                    Text(presentation.kicker)
                        .font(.system(size: 28, weight: .semibold, design: design))
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                }
                Text(target, style: .timer)
                    .font(.system(size: 56, weight: .bold, design: design))
                    .monospacedDigit()
                    .minimumScaleFactor(0.35)
                    .lineLimit(1)
            } else {
                if !presentation.kicker.isEmpty {
                    Text(presentation.kicker)
                        .font(.system(size: 28, weight: .semibold, design: design))
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                }
                Text(numberText)
                    .font(.system(size: numberSize, weight: .bold, design: design))
                    .monospacedDigit()
                    .minimumScaleFactor(0.3)
                    .lineLimit(1)
                    .contentTransition(.numericText(value: Double(presentation.number ?? 0)))
                    .animation(.snappy, value: presentation.number)
                if !presentation.unit.isEmpty {
                    Text(presentation.unit)
                        .font(.system(size: 28, weight: .medium, design: design))
                        .foregroundStyle(.secondary)
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background {
            ProgressRing(progress: presentation.progress, color: accent, lineWidth: 10)
                .padding(6)
                .opacity(model.style == .minimal ? 0 : 1)
        }
    }

    private var watch: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let inner = side * 0.62
            ZStack {
                if model.style != .minimal {
                    ProgressRing(progress: presentation.progress, color: accent, lineWidth: max(3, side * 0.05))
                        .padding(side * 0.02)
                }
                if presentation.showsToday {
                    Text(presentation.kicker)
                        .font(.system(size: inner * 0.28, weight: .bold, design: design))
                        .minimumScaleFactor(0.25)
                        .lineLimit(3)
                        .multilineTextAlignment(.center)
                        .frame(width: inner, height: inner)
                } else {
                    VStack(spacing: side * 0.01) {
                        Text(numberText)
                            .font(.system(size: inner * 0.52, weight: .bold, design: design))
                            .monospacedDigit()
                            .minimumScaleFactor(0.2)
                            .lineLimit(1)
                            .frame(maxWidth: inner, maxHeight: inner * 0.62)
                        if !presentation.unit.isEmpty {
                            Text(presentation.unit)
                                .font(.system(size: inner * 0.22, weight: .semibold, design: design))
                                .minimumScaleFactor(0.35)
                                .lineLimit(1)
                                .frame(maxWidth: inner, maxHeight: inner * 0.28)
                        }
                    }
                    .frame(width: inner, height: inner)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    @ViewBuilder
    private var clockCaption: some View {
        if !presentation.kicker.isEmpty {
            Text(presentation.kicker)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }

    private var numberText: String {
        if let clock = presentation.clockText { return clock }
        if presentation.showsToday { return L10n.todayCompact }
        return String(presentation.number ?? 0)
    }

    private var numberSize: CGFloat {
        let digits = numberText.count
        if digits >= 5 { return 64 }
        if digits >= 4 { return 78 }
        return 96
    }

    private var shortUnit: String {
        if presentation.showsToday { return "•" }
        let word = presentation.unit
        return String(word.prefix(3))
    }
}
