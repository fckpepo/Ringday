import SwiftUI
import FaltamKit

struct OnboardingView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(EntitlementStore.self) private var entitlements
    @Binding var paywall: PaywallReason?
    var onCreate: (UUID) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(L10n.suggestionTitle)
                    .font(.largeTitle.bold())
                Text(L10n.suggestionSubtitle)
                    .font(.body)
                    .foregroundStyle(.secondary)

                ForEach(EventSuggestion.all) { suggestion in
                    Button {
                        create(suggestion)
                    } label: {
                        suggestionCard(suggestion)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("suggestion.\(suggestion.id)")
                }

                Button(L10n.createBlank) {
                    library.setOnboardingComplete(true)
                    onCreateBlank()
                }
                .faltamGlassButton(prominent: true)
                .accessibilityIdentifier("onboarding.custom")

                Button(L10n.notNow) {
                    library.setOnboardingComplete(true)
                }
                .faltamGlassButton()
                .accessibilityIdentifier("onboarding.skip")
            }
            .padding(24)
            .padding(.bottom, 12)
        }
        .safeAreaPadding(.bottom, 8)
    }

    var onCreateBlank: () -> Void = {}

    private func suggestionCard(_ suggestion: EventSuggestion) -> some View {
        let when = suggestion.date()
        return HStack(spacing: 14) {
            SymbolBadge(symbolRaw: suggestion.symbolRaw, font: .largeTitle)
                .frame(width: 56, height: 56)
                .faltamGlass(in: RoundedRectangle(cornerRadius: 16, style: .continuous), interactive: true)
            VStack(alignment: .leading, spacing: 4) {
                Text(suggestion.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(when.formatted(date: .abbreviated, time: .omitted))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "plus.circle.fill")
                .font(.title2)
                .foregroundStyle(EventPalette.named(suggestion.paletteID).color)
        }
        .padding(12)
        .faltamGlass(in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func create(_ suggestion: EventSuggestion) {
        guard library.canCreate() else {
            paywall = .limit
            return
        }
        let draft = suggestion.draft(yearlyIfUnlocked: entitlements.hasAccess)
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
