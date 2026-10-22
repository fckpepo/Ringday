import SwiftUI
import RingdayKit

struct SettingsView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(EntitlementStore.self) private var entitlements
    @Binding var paywall: PaywallReason?
    @Binding var showImporter: Bool

    var body: some View {
        Form {
            Section(L10n.defaultUnit) {
                Picker(L10n.unitToggle, selection: unitBinding) {
                    ForEach(DisplayUnit.allCases) { unit in
                        Text(L10n.unitName(unit)).tag(unit)
                    }
                }
                .accessibilityIdentifier("unit.toggle")
            }

            Section(L10n.appearance) {
                ForEach(CountdownTheme.allCases) { theme in
                    choiceRow(
                        title: L10n.themeName(theme),
                        locked: !theme.isFree && !entitlements.hasAccess,
                        selected: library.theme == theme,
                        identifier: "theme.\(theme.rawValue)"
                    ) {
                        if theme.isFree || entitlements.hasAccess {
                            library.setTheme(theme)
                        } else {
                            paywall = .theme
                        }
                    }
                }
                if !entitlements.hasAccess {
                    Text(L10n.themeLocked)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                ForEach(WidgetStyle.allCases) { style in
                    styleRow(style)
                }
            } header: {
                Text(L10n.widgetSection)
            } footer: {
                Text(L10n.styleFreeNote)
            }

            Section {
                Button(L10n.calendarImport) { showImporter = true }
                    .accessibilityIdentifier("calendar.import")
            }

            Section {
                NavigationLink {
                    AchievementsView(paywall: $paywall)
                } label: {
                    Label(L10n.achievements, systemImage: "medal.fill")
                }
                .accessibilityIdentifier("achievements.open")
            }

            Section {
                Button {
                    if entitlements.hasAccess {
                        // Live Activity starts on its own inside the last day.
                    } else {
                        paywall = .live
                    }
                } label: {
                    HStack {
                        Text(L10n.liveActivity)
                        Spacer()
                        if !entitlements.hasAccess {
                            Image(systemName: "lock.fill")
                        } else {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .accessibilityIdentifier("feature.live")
            } footer: {
                Text(L10n.liveFooter)
            }

            Section(L10n.notifications) {
                Text(L10n.notificationsFooter)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section(L10n.unlockSection) {
                LabeledContent(L10n.unlockSection, value: entitlements.hasAccess ? L10n.entitlementOn : L10n.entitlementOff)
                if !entitlements.hasAccess {
                    Button(L10n.unlock) { paywall = .generic }
                        .accessibilityIdentifier("paywall.unlock")
                }
                Button(L10n.restore) {
                    Task { await entitlements.restore() }
                }
                .accessibilityIdentifier("paywall.restore")
                if let error = entitlements.errorMessage {
                    Text(error)
                        .font(.footnote)
                }
            }

            Section(L10n.siriSection) {
                Text(L10n.siriHint)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section(L10n.about) {
                LabeledContent(L10n.version, value: version)
            }
        }
        .navigationTitle(L10n.tabSettings)
        .ringdayScrollToolbar()
    }

    private func styleRow(_ style: WidgetStyle) -> some View {
        let locked = !style.isFree && !entitlements.hasAccess
        let selected = library.widgetStyle == style
        let title = L10n.styleName(style)
        return Button {
            if style.isFree || entitlements.hasAccess {
                library.setWidgetStyle(style)
            } else {
                paywall = .style
            }
        } label: {
            HStack(spacing: 12) {
                styleThumbnail(style)
                Text(title)
                Spacer(minLength: 8)
                if locked {
                    Image(systemName: "lock.fill")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                } else if selected {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.accentColor)
                        .accessibilityHidden(true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("widget.style.\(style.rawValue)")
        .accessibilityLabel(title)
        .accessibilityValue(locked ? L10n.locked : "")
    }

    private func styleThumbnail(_ style: WidgetStyle) -> some View {
        let model = WidgetStylePreview.model(for: style)
        return WidgetStylePreview.tile(
            model: model,
            family: .small,
            photo: WidgetStylePreview.photo(for: model),
            cornerRadius: 10
        )
        .frame(width: 52, height: 52)
        .accessibilityHidden(true)
    }

    private func choiceRow(title: String, locked: Bool, selected: Bool, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(title)
                Spacer(minLength: 8)
                if locked {
                    Image(systemName: "lock.fill")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                } else if selected {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.accentColor)
                        .accessibilityHidden(true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
        .accessibilityLabel(title)
        .accessibilityValue(locked ? L10n.locked : "")
    }

    private var unitBinding: Binding<DisplayUnit> {
        Binding(get: { library.unit }, set: { library.setUnit($0) })
    }

    private var version: String {
        let short = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.1.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(short) (\(build))"
    }
}
