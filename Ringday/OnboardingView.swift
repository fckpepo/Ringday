import SwiftUI
import RingdayKit

struct OnboardingView: View {
    @Environment(CountdownLibrary.self) private var library
    @Binding var paywall: PaywallReason?
    var onCreate: (UUID) -> Void
    var onCreateBlank: () -> Void = {}

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                appMark
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
                Text(L10n.suggestionTitle)
                    .font(.largeTitle.bold())
                Text(L10n.suggestionSubtitle)
                    .font(.body)
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(EventSuggestion.all) { suggestion in
                        Button {
                            create(suggestion)
                        } label: {
                            suggestionCard(suggestion)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("suggestion.\(suggestion.id)")
                    }
                }

                Button(L10n.createBlank) {
                    library.setOnboardingComplete(true)
                    onCreateBlank()
                }
                .ringdayGlassButton(prominent: true)
                .accessibilityIdentifier("onboarding.custom")

                Button(L10n.notNow) {
                    library.setOnboardingComplete(true)
                }
                .ringdayGlassButton()
                .accessibilityIdentifier("onboarding.skip")
            }
            .padding(24)
            .padding(.bottom, 12)
        }
        .safeAreaPadding(.bottom, 8)
    }

    private var appMark: some View {
        ZStack {
            Circle()
                .trim(from: 0.08, to: 0.78)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .frame(width: 92, height: 92)
                .rotationEffect(.degrees(-90))
            Image(systemName: "calendar")
                .font(.system(size: 40, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
        }
        .frame(width: 96, height: 96)
    }

    private func suggestionCard(_ suggestion: EventSuggestion) -> some View {
        let when = suggestion.date()
        let palette = EventPalette.named(suggestion.paletteID)
        return VStack(alignment: .leading, spacing: 10) {
            SymbolBadge(symbolRaw: suggestion.symbolRaw, font: .title2)
                .frame(width: 48, height: 48)
                .background(palette.color, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
            Text(suggestion.title)
                .font(.headline)
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .multilineTextAlignment(.leading)
            Text(when.formatted(date: .abbreviated, time: .omitted))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            Image(systemName: "plus.circle.fill")
                .font(.body)
                .foregroundStyle(palette.color)
                .accessibilityHidden(true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 148, alignment: .topLeading)
        .ringdayGlass(in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func create(_ suggestion: EventSuggestion) {
        guard library.canCreate() else {
            paywall = .limit
            return
        }
        let draft = suggestion.draft()
        switch library.create(draft) {
        case .saved(let id):
            library.setOnboardingComplete(true)
            onCreate(id)
        case .needsUnlock:
            paywall = .limit
        case .invalidName:
            break
        }
    }
}
