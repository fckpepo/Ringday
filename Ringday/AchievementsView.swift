import SwiftUI
import UIKit
import RingdayKit

struct AchievementsView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(EntitlementStore.self) private var entitlements
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorSchemeContrast) private var contrast
    @Binding var paywall: PaywallReason?
    @ScaledMetric(relativeTo: .title2) private var badgeDiameter: CGFloat = 72

    var body: some View {
        let ledger = library.achievementsForDisplay(recordOpen: true)
        let gallery = galleryIDs(ledger)
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                section(L10n.achievementSectionCountUp, ids: gallery.filter { $0.hasPrefix("countup.") }, ledger: ledger)
                section(L10n.achievementSectionCountdown, ids: gallery.filter { $0.hasPrefix("countdown.") }, ledger: ledger)
                section(L10n.achievementSectionGeneral, ids: gallery.filter { $0.hasPrefix("general.") }, ledger: ledger)
                Text(L10n.achievementFooter)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(L10n.achievements)
        .navigationBarTitleDisplayMode(.inline)
        .ringdayScrollToolbar()
        .onAppear { library.refreshAchievements(recordOpen: true) }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                library.refreshAchievements(recordOpen: true)
            }
        }
    }

    private func galleryIDs(_ ledger: AchievementLedger) -> [String] {
        AchievementEngine.galleryIDs(
            events: library.events.map {
                AchievementEvent(
                    id: $0.id,
                    kind: $0.kind,
                    scheduledDate: $0.scheduledDate,
                    createdAt: $0.createdAt,
                    recurrence: $0.recurrence
                )
            },
            unlocked: Set(ledger.records.map(\.id)),
            now: .now
        )
    }

    @ViewBuilder
    private func section(_ title: String, ids: [String], ledger: AchievementLedger) -> some View {
        if !ids.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.headline)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 12)], spacing: 12) {
                    ForEach(ids, id: \.self) { id in
                        badge(id, ledger: ledger)
                    }
                }
            }
        }
    }

    private func badge(_ id: String, ledger: AchievementLedger) -> some View {
        let earned = ledger.record(id) != nil
        let locked = !AchievementID.isFree(id) && !entitlements.hasAccess
        let filled = earned && !locked
        let title = L10n.achievementTitle(id)
        let accent = L10n.achievementUsesBlue(id) ? Brand.blue.color : Brand.coralFill.color
        return Button {
            if locked { paywall = .achievements }
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    if filled {
                        Circle()
                            .fill(accent)
                    } else {
                        Circle()
                            .strokeBorder(Color.secondary, lineWidth: contrast == .increased ? 2.5 : 2)
                    }
                    Image(systemName: L10n.achievementSymbol(id))
                        .font(.title2)
                        .foregroundStyle(filled ? Color.white : Color.secondary)
                        .accessibilityHidden(true)
                }
                .frame(width: badgeDiameter, height: badgeDiameter)
                .overlay(alignment: .bottomTrailing) {
                    if locked {
                        Image(systemName: "lock.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Brand.blue.color)
                            .padding(5)
                            .background(Circle().fill(Color(.systemBackground)))
                            .accessibilityHidden(true)
                    }
                }
                Text(title)
                    .font(.caption.weight(filled ? .bold : .regular))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(filled ? Color.primary : Color.secondary)
                if let name = eventName(id) {
                    Text(name)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 148, alignment: .top)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("achievement.\(id)")
        .accessibilityLabel(title)
        .accessibilityValue(locked ? L10n.achievementLocked : (earned ? L10n.achievementEarned : L10n.achievementPending))
    }

    private func eventName(_ id: String) -> String? {
        guard let eventID = AchievementID.eventID(in: id) else { return nil }
        return library.event(id: eventID)?.name
    }
}

struct AchievementCelebration: View {
    var id: String
    var unlockedAt: Date
    var more: Int
    var onDismiss: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @State private var shown = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)
            VStack(spacing: 16) {
                Text(L10n.achievementCelebrate)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.18))
                        .frame(width: 96, height: 96)
                    Image(systemName: L10n.achievementSymbol(id))
                        .font(.largeTitle)
                        .foregroundStyle(accent)
                        .accessibilityHidden(true)
                }
                Text(L10n.achievementTitle(id))
                    .font(.title2.weight(.bold))
                    .multilineTextAlignment(.center)
                Text(unlockedAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if more > 0 {
                    Text(L10n.achievementMore(more))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Button(action: onDismiss) {
                    Text(L10n.achievementContinue)
                        .frame(maxWidth: .infinity)
                }
                .accessibilityIdentifier("achievement.celebration.dismiss")
                .ringdayGlassButton(prominent: true)
            }
            .padding(24)
            .frame(maxWidth: 360)
            .background {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color(.systemBackground))
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("achievement.celebration")
            .padding(24)
            .opacity(shown ? 1 : 0)
            .scaleEffect(reduceMotion ? 1 : (shown ? 1 : 0.92))
        }
        .onAppear {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            if reduceMotion {
                withAnimation(.easeOut(duration: 0.2)) { shown = true }
            } else {
                withAnimation(.spring(duration: 0.4, bounce: 0.25)) { shown = true }
            }
        }
    }

    private var accent: Color {
        if L10n.achievementUsesBlue(id) { return Brand.blue.color }
        return colorScheme == .dark ? Brand.lightCoral.color : Brand.coralFill.color
    }
}
