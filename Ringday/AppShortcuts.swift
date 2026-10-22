import AppIntents
import RingdayKit

struct RingdayShortcuts: AppShortcutsProvider {
    static var shortcutTileColor: ShortcutTileColor = .orange

    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: DaysRemainingIntent(),
            phrases: [
                "Quantos dias faltam para \(\.$event) no \(.applicationName)",
                "Quantos dias faltam para \(\.$event) em \(.applicationName)"
            ],
            shortTitle: LocalizedStringResource("intent.shortcut.title", defaultValue: "Quantos dias faltam"),
            systemImageName: "hourglass"
        )
        AppShortcut(
            intent: SoonestCountdownIntent(),
            phrases: [
                "Quantos dias faltam no \(.applicationName)",
                "Qual a próxima contagem no \(.applicationName)"
            ],
            shortTitle: LocalizedStringResource("intent.soonest.title", defaultValue: "Próxima contagem"),
            systemImageName: "calendar"
        )
    }
}
