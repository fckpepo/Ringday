import SwiftUI
import FaltamKit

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
                    Button {
                        if theme.isFree || entitlements.hasAccess {
                            library.setTheme(theme)
                        } else {
                            paywall = .theme
                        }
                    } label: {
                        HStack {
                            Text(L10n.themeName(theme))
                            Spacer()
                            if !theme.isFree && !entitlements.hasAccess {
                                Image(systemName: "lock.fill")
                            } else if library.theme == theme {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                    .accessibilityIdentifier("theme.\(theme.rawValue)")
                }
                if !entitlements.hasAccess {
                    Text(L10n.themeLocked)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                ForEach(WidgetStyle.allCases) { style in
                    Button {
                        if style.isFree || entitlements.hasAccess {
                            library.setWidgetStyle(style)
                        } else {
                            paywall = .style
                        }
                    } label: {
                        HStack {
                            Text(L10n.styleName(style))
                            Spacer()
                            if !style.isFree && !entitlements.hasAccess {
                                Image(systemName: "lock.fill")
                            } else if library.widgetStyle == style {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                    .accessibilityIdentifier("widget.style.\(style.rawValue)")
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
        .faltamScrollToolbar()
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
