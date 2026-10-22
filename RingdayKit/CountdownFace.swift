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
    /// Share card paints the hero with white type on the palette fill.
    public var prefersLightText: Bool

    public init(
        model: CountdownFaceModel,
        family: CountdownFaceFamily,
        vibrant: Bool = false,
        photo: Image? = nil,
        prefersLightText: Bool = false
    ) {
        self.model = model
        self.family = family
        self.vibrant = vibrant
        self.photo = photo
        self.prefersLightText = prefersLightText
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
        if prefersLightText { return true }
        if family == .hero || family == .watch { return false }
        switch model.style {
        case .minimal:
            return false
        case .classic, .ring, .photo, .bold:
            return true
        }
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
            if showsComplicationRing {
                ProgressRing(
                    progress: presentation.progress,
                    color: model.style == .ring && usesLightText ? .white : accent,
                    lineWidth: model.style == .ring ? 6 : 3
                )
                .padding(model.style == .ring ? 1 : 4)
            }
            VStack(spacing: 0) {
                Text(numberText)
                    .font(.system(size: family == .corner ? 16 : 20, weight: model.style == .bold ? .black : .bold, design: design))
                    .monospacedDigit()
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                if !presentation.showsToday, !presentation.unit.isEmpty {
                    Text(shortUnit)
                        .font(.system(size: 9, weight: model.style == .bold ? .bold : .semibold, design: design))
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                }
            }
            .padding(6)
        }
    }

    private var showsComplicationRing: Bool {
        switch model.style {
        case .minimal, .photo, .bold:
            return false
        case .ring:
            return true
        case .classic:
            return family == .circular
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

    @ViewBuilder
    private var small: some View {
        switch model.style {
        case .classic:
            classicSmall
        case .ring:
            ringCentered(numberSize: 34, unitSize: 11)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .minimal:
            typeStack(numberSize: 36, weight: .medium, showsName: true, alignment: .leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        case .photo:
            typeStack(numberSize: 40, weight: .semibold, showsName: true, alignment: .leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        case .bold:
            typeStack(numberSize: 52, weight: .black, showsName: true, alignment: .center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var classicSmall: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                SymbolBadge(symbolRaw: model.symbolRaw, font: .body)
                Spacer()
                ProgressRing(progress: presentation.progress, color: accent, lineWidth: 3)
                    .frame(width: 22, height: 22)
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
                    .font(.system(size: 22, weight: .bold, design: design))
                    .minimumScaleFactor(0.4)
                    .lineLimit(3)
            } else {
                if !presentation.kicker.isEmpty {
                    Text(presentation.kicker)
                        .font(.caption.weight(.semibold))
                        .lineLimit(1)
                }
                Text(numberText)
                    .font(.system(size: 40, weight: .bold, design: design))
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

    @ViewBuilder
    private var medium: some View {
        switch model.style {
        case .classic:
            classicMedium
        case .ring:
            HStack(spacing: 12) {
                ringCentered(numberSize: 28, unitSize: 12)
                    .frame(width: 118, height: 118)
                VStack(alignment: .leading, spacing: 4) {
                    Text(model.name)
                        .font(.headline)
                        .lineLimit(2)
                    if presentation.kind == .countUp, !presentation.sinceLine.isEmpty {
                        Text(presentation.sinceLine)
                            .font(.caption)
                            .lineLimit(2)
                    } else if !presentation.showsToday {
                        Text(presentation.countLine)
                            .font(.subheadline)
                            .lineLimit(2)
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        case .minimal:
            typeStack(numberSize: 48, weight: .medium, showsName: true, alignment: .leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        case .photo:
            typeStack(numberSize: 56, weight: .semibold, showsName: true, alignment: .leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        case .bold:
            typeStack(numberSize: 64, weight: .black, showsName: true, alignment: .center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var classicMedium: some View {
        HStack(spacing: 12) {
            ProgressRing(progress: presentation.progress, color: accent, lineWidth: 6)
                .frame(width: 68, height: 68)
                .overlay {
                    SymbolBadge(symbolRaw: model.symbolRaw, font: .title2)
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
                        .font(.system(size: 28, weight: .bold, design: design))
                        .minimumScaleFactor(0.4)
                        .lineLimit(2)
                } else {
                    if !presentation.kicker.isEmpty {
                        Text(presentation.kicker)
                            .font(.subheadline)
                            .lineLimit(1)
                    }
                    Text(numberText)
                        .font(.system(size: 42, weight: .bold, design: design))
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

    @ViewBuilder
    private var large: some View {
        switch model.style {
        case .classic:
            classicLarge
        case .ring:
            VStack(alignment: .leading, spacing: 12) {
                Text(model.name)
                    .font(.title3.weight(.semibold))
                    .lineLimit(2)
                ringCentered(numberSize: 48, unitSize: 16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                checklistLine
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        case .minimal:
            typeStack(numberSize: 72, weight: .medium, showsName: true, alignment: .leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        case .photo:
            VStack(alignment: .leading, spacing: 6) {
                Text(model.name)
                    .font(.title2.weight(.semibold))
                    .lineLimit(2)
                Spacer(minLength: 0)
                countBody(numberSize: 72, weight: .semibold, showsKicker: false)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        case .bold:
            VStack(spacing: 4) {
                countBody(numberSize: 88, weight: .black, showsKicker: false)
                Text(model.name)
                    .font(.title2.weight(.bold))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                checklistLine
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var classicLarge: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                SymbolBadge(symbolRaw: model.symbolRaw, font: .title)
                Text(model.name)
                    .font(.title3.weight(.semibold))
                    .lineLimit(2)
                Spacer()
            }
            HStack(alignment: .center, spacing: 16) {
                ProgressRing(progress: presentation.progress, color: accent, lineWidth: 8)
                    .frame(width: 92, height: 92)
                VStack(alignment: .leading, spacing: 0) {
                    if presentation.showsToday {
                        Text(presentation.kicker)
                            .font(.system(size: 36, weight: .bold, design: design))
                            .minimumScaleFactor(0.4)
                            .lineLimit(3)
                    } else if presentation.clockText != nil {
                        clockCaption
                        Text(presentation.compactCount)
                            .font(.system(size: 40, weight: .bold, design: design))
                            .minimumScaleFactor(0.35)
                            .lineLimit(2)
                    } else {
                        if !presentation.kicker.isEmpty {
                            Text(presentation.kicker)
                                .font(.title3.weight(.medium))
                        }
                        Text(numberText)
                            .font(.system(size: 60, weight: .bold, design: design))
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
            checklistLine
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private var checklistLine: some View {
        if model.isUnlocked && model.checklistTotal > 0 {
            Text(L10n.checklistProgress(done: model.checklistDone, total: model.checklistTotal))
                .font(.subheadline)
        }
    }

    private func ringCentered(numberSize: CGFloat, unitSize: CGFloat) -> some View {
        ZStack {
            ProgressRing(
                progress: presentation.progress,
                color: usesLightText ? .white : accent,
                lineWidth: max(6, numberSize * 0.16)
            )
            .padding(2)
            VStack(spacing: 0) {
                if presentation.showsToday {
                    Text(presentation.kicker)
                        .font(.system(size: numberSize * 0.42, weight: .bold, design: design))
                        .minimumScaleFactor(0.3)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .padding(.horizontal, 10)
                } else if presentation.clockText != nil {
                    Text(presentation.compactCount)
                        .font(.system(size: numberSize * 0.42, weight: .bold, design: design))
                        .minimumScaleFactor(0.3)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .padding(.horizontal, 10)
                } else {
                    Text(numberText)
                        .font(.system(size: numberSize, weight: .bold, design: design))
                        .monospacedDigit()
                        .minimumScaleFactor(0.3)
                        .lineLimit(1)
                    if !presentation.unit.isEmpty {
                        Text(presentation.unit)
                            .font(.system(size: unitSize, weight: .semibold, design: design))
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                    }
                }
            }
            .padding(numberSize * 0.28)
        }
    }

    private func typeStack(
        numberSize: CGFloat,
        weight: Font.Weight,
        showsName: Bool,
        alignment: HorizontalAlignment
    ) -> some View {
        VStack(alignment: alignment, spacing: 1) {
            if showsName && model.style == .photo {
                Text(model.name)
                    .font(.caption.weight(.semibold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            countBody(numberSize: numberSize, weight: weight, showsKicker: false)
            if showsName && model.style != .photo {
                Text(model.name)
                    .font(.caption.weight(model.style == .bold ? .semibold : .regular))
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }
        }
        .multilineTextAlignment(alignment == .center ? .center : .leading)
    }

    @ViewBuilder
    private func countBody(numberSize: CGFloat, weight: Font.Weight, showsKicker: Bool) -> some View {
        if presentation.showsToday {
            Text(presentation.kicker)
                .font(.system(size: numberSize * 0.42, weight: weight, design: design))
                .minimumScaleFactor(0.4)
                .lineLimit(3)
        } else if presentation.clockText != nil {
            Text(presentation.compactCount)
                .font(.system(size: max(16, numberSize * 0.48), weight: weight, design: design))
                .minimumScaleFactor(0.35)
                .lineLimit(3)
        } else {
            if showsKicker, !presentation.kicker.isEmpty {
                Text(presentation.kicker)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
            }
            Text(numberText)
                .font(.system(size: numberSize, weight: weight, design: design))
                .monospacedDigit()
                .minimumScaleFactor(0.3)
                .lineLimit(1)
            if !presentation.unit.isEmpty {
                Text(presentation.unit)
                    .font(.system(size: max(11, numberSize * 0.28), weight: model.style == .bold ? .bold : .semibold, design: design))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
    }

    private var hero: some View {
        VStack(spacing: 4) {
            SymbolBadge(symbolRaw: model.symbolRaw, font: .system(size: 44))
                .padding(.bottom, 8)
            if presentation.showsToday {
                Text(presentation.kicker)
                    .font(.system(size: 40, weight: .bold, design: design))
                    .foregroundStyle(heroPrimary)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.45)
                    .lineLimit(3)
            } else if let target = presentation.timerTarget {
                if !presentation.kicker.isEmpty {
                    Text(presentation.kicker)
                        .font(.system(size: 28, weight: .semibold, design: design))
                        .foregroundStyle(heroPrimary)
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                }
                Text(target, style: .timer)
                    .font(.system(size: 56, weight: .bold, design: design))
                    .foregroundStyle(heroPrimary)
                    .monospacedDigit()
                    .minimumScaleFactor(0.35)
                    .lineLimit(1)
            } else {
                if !presentation.kicker.isEmpty {
                    Text(presentation.kicker)
                        .font(.system(size: 28, weight: .semibold, design: design))
                        .foregroundStyle(heroPrimary)
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                }
                Text(numberText)
                    .font(.system(size: numberSize, weight: .bold, design: design))
                    .foregroundStyle(heroPrimary)
                    .monospacedDigit()
                    .minimumScaleFactor(0.3)
                    .lineLimit(1)
                    .contentTransition(.numericText(value: Double(presentation.number ?? 0)))
                    .animation(.snappy, value: presentation.number)
                if !presentation.unit.isEmpty {
                    Text(presentation.unit)
                        .font(.system(size: 28, weight: .medium, design: design))
                        .foregroundStyle(heroUnit)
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

    /// Share cards sit on the palette fill, so the count is white. Detail keeps primary type.
    private var heroPrimary: AnyShapeStyle {
        usesLightText ? AnyShapeStyle(.white) : AnyShapeStyle(.primary)
    }

    private var heroUnit: AnyShapeStyle {
        usesLightText ? AnyShapeStyle(.white) : AnyShapeStyle(.secondary)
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
