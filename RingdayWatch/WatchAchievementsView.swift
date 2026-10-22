import SwiftUI
import RingdayKit

struct WatchAchievementsView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let records = library.achievementsForDisplay(recordOpen: false)
            .records
            .sorted { $0.unlockedAt > $1.unlockedAt }
        List {
            if records.isEmpty {
                Text(L10n.achievementWatchEmpty)
                    .font(.caption)
            } else {
                ForEach(records) { record in
                    let accent = L10n.achievementUsesBlue(record.id)
                        ? Brand.blue.color
                        : (colorScheme == .dark ? Brand.lightCoral.color : Brand.coralFill.color)
                    HStack(spacing: 8) {
                        Image(systemName: L10n.achievementSymbol(record.id))
                            .foregroundStyle(accent)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.achievementTitle(record.id))
                                .font(.caption.weight(.semibold))
                                .lineLimit(2)
                                .minimumScaleFactor(0.7)
                            Text(detail(record))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .accessibilityIdentifier("achievement.\(record.id)")
                }
            }
        }
        .navigationTitle(L10n.achievements)
        .accessibilityIdentifier("watch.achievements")
        .onAppear { library.refreshAchievements(recordOpen: false) }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                library.refreshAchievements(recordOpen: false)
            }
        }
    }

    private func detail(_ record: AchievementRecord) -> String {
        let date = record.unlockedAt.formatted(date: .abbreviated, time: .omitted)
        guard let eventID = AchievementID.eventID(in: record.id),
              let name = library.event(id: eventID)?.name,
              name.isEmpty == false else {
            return date
        }
        return "\(name) · \(date)"
    }
}
