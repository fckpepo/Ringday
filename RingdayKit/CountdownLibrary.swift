import Foundation
import Observation
import SwiftData

public struct NotificationPlanItem: Equatable, Sendable {
    public var eventID: UUID
    public var name: String
    public var daysBefore: Int
    public var fireAt: Date
    public var kind: EventKind = .countdown
    public var anniversaryYears: Int = 0

    public var identifierSuffix: String {
        switch kind {
        case .countdown:
            return "before.\(daysBefore)"
        case .countUp:
            if anniversaryYears > 0 { return "year.\(anniversaryYears)" }
            return "elapsed.\(daysBefore)"
        }
    }
}

@MainActor
@Observable
public final class CountdownLibrary {
    public private(set) var events: [CountdownEvent] = []
    public private(set) var didCompleteOnboarding = false
    public private(set) var unit: DisplayUnit = .days
    public private(set) var theme: CountdownTheme = .system
    public private(set) var widgetStyle: WidgetStyle = .classic
    public private(set) var isUnlocked = false
    public private(set) var achievements: AchievementLedger = .empty
    /// Bumps when the ledger changes so the phone can present a celebration.
    public private(set) var achievementEpoch = 0
    public let usingMemoryStore: Bool
    public var onChange: ((Bool) -> Void)?

    private let context: ModelContext
    private var settings: AppSettings

    public init(container: ModelContainer, usingMemoryStore: Bool) {
        self.context = ModelContext(container)
        self.usingMemoryStore = usingMemoryStore
        self.settings = AppSettings()
        reload()
        achievements = AchievementLedger.load()
    }

    public func reading(for event: CountdownEvent, now: Date = .now, calendar: Calendar = .current) -> CountdownReading {
        CountdownMath.reading(input: event.input, isUnlocked: isUnlocked, now: now, calendar: calendar)
    }

    public func sortedEvents(now: Date = .now, calendar: Calendar = .current) -> [CountdownEvent] {
        events.sorted { lhs, rhs in
            let left = reading(for: lhs, now: now, calendar: calendar)
            let right = reading(for: rhs, now: now, calendar: calendar)
            let leftRank = Self.listRank(kind: lhs.kind, phase: left.phase)
            let rightRank = Self.listRank(kind: rhs.kind, phase: right.phase)
            if leftRank != rightRank { return leftRank < rightRank }
            return left.days < right.days
        }
    }

    public func activeCount(now: Date = .now, calendar: Calendar = .current) -> Int {
        events.filter { event in
            let reading = reading(for: event, now: now, calendar: calendar)
            return FeatureGate.countsTowardLimit(kind: event.kind, phase: reading.phase)
        }.count
    }

    public func canCreate(now: Date = .now, calendar: Calendar = .current) -> Bool {
        FeatureGate.canCreate(activeCount: activeCount(now: now, calendar: calendar), isUnlocked: isUnlocked)
    }

    public func event(id: UUID) -> CountdownEvent? {
        events.first { $0.id == id }
    }

    @discardableResult
    public func create(_ draft: EventDraft, id: UUID = UUID(), now: Date = .now, calendar: Calendar = .current) -> SaveResult {
        let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return .invalidName }
        guard canCreate(now: now, calendar: calendar) else { return .needsUnlock }
        let event = makeEvent(id: id, draft: draft, createdAt: now, calendar: calendar, name: name)
        context.insert(event)
        attachChecklist(draft.checklistTitles, to: event, force: false)
        commit()
        return .saved(event.id)
    }

    @discardableResult
    public func update(_ id: UUID, draft: EventDraft, calendar: Calendar = .current) -> SaveResult {
        guard let event = events.first(where: { $0.id == id }) else { return .invalidName }
        let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return .invalidName }
        apply(draft, to: event, calendar: calendar, name: name)
        if isUnlocked {
            replaceChecklist(draft.checklistTitles, on: event)
        }
        commit()
        return .saved(event.id)
    }

    public func delete(id: UUID) {
        guard let event = events.first(where: { $0.id == id }) else { return }
        PhotoStore.remove(relativePath: event.photoRelativePath)
        context.delete(event)
        commit()
    }

    public func toggleChecklist(eventID: UUID, itemID: UUID) {
        guard isUnlocked else { return }
        guard let event = events.first(where: { $0.id == eventID }),
              let item = event.checklist.first(where: { $0.id == itemID }) else { return }
        item.isDone.toggle()
        commit()
    }

    public func addChecklistItem(eventID: UUID, title: String) {
        guard isUnlocked else { return }
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let event = events.first(where: { $0.id == eventID }) else { return }
        let index = (event.checklist.map(\.sortIndex).max() ?? -1) + 1
        let item = ChecklistItem(title: trimmed, sortIndex: index)
        item.event = event
        event.checklist.append(item)
        context.insert(item)
        commit()
    }

    public func setUnit(_ unit: DisplayUnit) {
        settings.unit = unit
        commit()
    }

    public func setTheme(_ theme: CountdownTheme) {
        guard theme.isFree || isUnlocked else { return }
        settings.theme = theme
        commit()
    }

    public func setWidgetStyle(_ style: WidgetStyle) {
        guard style.isFree || isUnlocked else { return }
        settings.widgetStyle = style
        commit()
    }

    public func setOnboardingComplete(_ value: Bool) {
        settings.didCompleteOnboarding = value
        commit()
    }

    public func setPhoto(eventID: UUID, relativePath: String?) {
        guard isUnlocked, let event = events.first(where: { $0.id == eventID }) else { return }
        if event.photoRelativePath != relativePath {
            PhotoStore.remove(relativePath: event.photoRelativePath)
        }
        event.photoRelativePath = relativePath
        commit()
    }

    public func setUnlocked(_ value: Bool) {
        let changed = isUnlocked != value
        isUnlocked = value
        writeSnapshot()
        if changed {
            onChange?(true)
        }
    }

    public func shouldCelebrate(_ event: CountdownEvent, now: Date = .now, calendar: Calendar = .current) -> Bool {
        let reading = reading(for: event, now: now, calendar: calendar)
        guard reading.phase == .today, !reading.usesClock else { return false }
        if event.hasTime && now < reading.target { return false }
        return event.celebratedKey != Self.dayKey(now, calendar: calendar)
    }

    public func markCelebrated(id: UUID, now: Date = .now, calendar: Calendar = .current) {
        guard let event = events.first(where: { $0.id == id }) else { return }
        event.celebratedKey = Self.dayKey(now, calendar: calendar)
        commit()
    }

    public func notificationPlan(now: Date = .now, calendar: Calendar = .current, limit: Int = 60) -> [NotificationPlanItem] {
        var items: [NotificationPlanItem] = []
        for event in events {
            if event.kind == .countUp {
                let marks = FeatureGate.countUpMarks(custom: event.milestoneList, isUnlocked: isUnlocked)
                let fires = CountdownMath.countUpMilestoneFires(
                    start: event.scheduledDate,
                    now: now,
                    dayMarks: marks,
                    calendar: calendar
                )
                for fire in fires {
                    items.append(NotificationPlanItem(
                        eventID: event.id,
                        name: event.name,
                        daysBefore: fire.elapsedDays,
                        fireAt: fire.fireAt,
                        kind: .countUp,
                        anniversaryYears: fire.anniversaryYears
                    ))
                }
                continue
            }
            let reading = reading(for: event, now: now, calendar: calendar)
            guard reading.phase != .past else { continue }
            let milestones = FeatureGate.milestones(custom: event.milestoneList, isUnlocked: isUnlocked)
            let fires = CountdownMath.milestoneFires(
                occurrenceDay: reading.target,
                now: now,
                milestones: milestones,
                calendar: calendar
            )
            for fire in fires {
                items.append(NotificationPlanItem(
                    eventID: event.id,
                    name: event.name,
                    daysBefore: fire.daysBefore,
                    fireAt: fire.fireAt,
                    kind: .countdown
                ))
            }
        }
        return Array(items.sorted { $0.fireAt < $1.fireAt }.prefix(limit))
    }

    /// Symbol that marks the seeded count-up, including after a language change.
    public static let demoCountUpSymbol = "emoji:🚭"

    /// Replaces the store with the screenshot set. A later `-demoData` launch must not keep a `-demoCountUpOnly` store.
    public func seedDemoIfEmpty(now: Date = .now, calendar: Calendar = .current) {
        clearEvents()
        let soon = now.addingTimeInterval(6 * 60 * 60)
        insertDemo(
            name: L10n.demoSoon,
            date: soon,
            hasTime: true,
            symbol: "emoji:🩺",
            palette: "lagoon",
            recurrence: .none,
            createdAt: now,
            titles: [],
            calendar: calendar
        )
        let graduation = calendar.date(byAdding: .day, value: 72, to: calendar.startOfDay(for: now)) ?? now
        insertDemo(
            name: L10n.demoGraduation,
            date: graduation,
            hasTime: false,
            symbol: "emoji:🎓",
            palette: "violet",
            recurrence: .none,
            createdAt: backdated(progress: 0.22, until: graduation, now: now),
            titles: [],
            calendar: calendar
        )
        let trip = calendar.date(byAdding: .day, value: 45, to: calendar.startOfDay(for: now)) ?? now
        insertDemo(
            name: L10n.demoTrip,
            date: trip,
            hasTime: false,
            symbol: "emoji:✈️",
            palette: "sunset",
            recurrence: .none,
            createdAt: backdated(progress: 0.60, until: trip, now: now),
            titles: [L10n.demoPassport, L10n.demoBags, L10n.demoTickets],
            calendar: calendar
        )
        let birthdayPattern = CountdownMath.civilDate(year: 2000, month: 2, day: 29, calendar: calendar)
        let birthdayNext = CountdownMath.nextOccurrence(
            anchor: birthdayPattern,
            recurrence: .yearly,
            hasTime: false,
            now: now,
            calendar: calendar
        )
        let birthday = CountdownEvent(
            name: L10n.demoBirthday,
            scheduledDate: birthdayNext,
            hasTime: false,
            month: 2,
            day: 29,
            hour: 0,
            minute: 0,
            anchorYear: 2000,
            symbolRaw: "emoji:🎂",
            paletteID: "bloom",
            recurrenceRaw: Recurrence.yearly.rawValue,
            createdAt: backdated(progress: 0.65, until: birthdayNext, now: now)
        )
        context.insert(birthday)
        var year = calendar.component(.year, from: now)
        var past = CountdownMath.civilDate(year: year, month: 12, day: 31, calendar: calendar)
        if calendar.startOfDay(for: past) >= calendar.startOfDay(for: now) {
            year -= 1
            past = CountdownMath.civilDate(year: year, month: 12, day: 31, calendar: calendar)
        }
        insertDemo(
            name: L10n.demoPast,
            date: past,
            hasTime: false,
            symbol: "emoji:🎆",
            palette: "amber",
            recurrence: .none,
            createdAt: calendar.date(byAdding: .day, value: -40, to: past) ?? past,
            titles: [],
            calendar: calendar
        )
        insertCountUpDemo(now: now, calendar: calendar)
        settings.didCompleteOnboarding = true
        commit()
    }

    /// Replaces every event with the single free-tier count-up used for screenshots.
    public func seedCountUpOnly(now: Date = .now, calendar: Calendar = .current) {
        clearEvents()
        insertCountUpDemo(now: now, calendar: calendar)
        settings.didCompleteOnboarding = true
        commit()
    }

    private func clearEvents() {
        for event in events {
            PhotoStore.remove(relativePath: event.photoRelativePath)
            context.delete(event)
        }
    }

    private func insertCountUpDemo(now: Date, calendar: Calendar) {
        let start = calendar.date(byAdding: .day, value: -12, to: calendar.startOfDay(for: now)) ?? now
        insertDemo(
            name: L10n.demoCountUp,
            date: start,
            hasTime: false,
            symbol: Self.demoCountUpSymbol,
            palette: EventPalette.defaultID,
            recurrence: .none,
            createdAt: start,
            titles: [],
            calendar: calendar,
            kind: .countUp
        )
    }

    /// Rewrites the seeded names in the current language. Demo rows are recognized by their symbol.
    public func localizeDemoNames() {
        let names = Self.demoSymbols
        let checklist = [L10n.demoPassport, L10n.demoBags, L10n.demoTickets]
        var changed = false
        for event in events {
            if let name = names[event.symbolRaw], event.name != name {
                event.name = name
                changed = true
            }
            if event.symbolRaw == "emoji:✈️" {
                let items = event.checklistSorted
                if items.count == checklist.count {
                    for (item, title) in zip(items, checklist) where item.title != title {
                        item.title = title
                        changed = true
                    }
                }
            }
        }
        if changed { commit() }
    }

    public func envelope(origin: SyncOrigin) -> SyncEnvelope {
        SyncEnvelope(
            origin: origin,
            sentAt: .now,
            isUnlocked: isUnlocked,
            themeID: theme.rawValue,
            unitRaw: unit.rawValue,
            styleRaw: widgetStyle.rawValue,
            didCompleteOnboarding: didCompleteOnboarding,
            events: events.map { event in
                EventPayload(
                    id: event.id,
                    name: event.name,
                    scheduledDate: event.scheduledDate,
                    hasTime: event.hasTime,
                    month: event.month,
                    day: event.day,
                    hour: event.hour,
                    minute: event.minute,
                    anchorYear: event.anchorYear,
                    symbolRaw: event.symbolRaw,
                    paletteID: event.paletteID,
                    recurrenceRaw: event.recurrenceRaw,
                    kindRaw: event.kindRaw,
                    createdAt: event.createdAt,
                    customMilestonesRaw: event.customMilestonesRaw,
                    celebratedKey: event.celebratedKey,
                    checklist: event.checklistSorted.map {
                        ChecklistPayload(id: $0.id, title: $0.title, isDone: $0.isDone, sortIndex: $0.sortIndex)
                    }
                )
            },
            achievements: achievements.records
        )
    }

    /// Replaces local events. Photos stay on the iPhone; the watch only needs the countdown.
    public func apply(envelope: SyncEnvelope, keepUnlock: Bool) {
        if keepUnlock {
            if envelope.isUnlocked { isUnlocked = true }
        } else {
            isUnlocked = envelope.isUnlocked
        }
        let existing = (try? context.fetch(FetchDescriptor<CountdownEvent>())) ?? []
        for event in existing {
            context.delete(event)
        }
        let leftover = (try? context.fetch(FetchDescriptor<ChecklistItem>())) ?? []
        for item in leftover {
            context.delete(item)
        }
        for payload in envelope.events {
            let event = CountdownEvent(
                id: payload.id,
                name: payload.name,
                scheduledDate: payload.scheduledDate,
                hasTime: payload.hasTime,
                month: payload.month,
                day: payload.day,
                hour: payload.hour,
                minute: payload.minute,
                anchorYear: payload.anchorYear,
                symbolRaw: payload.symbolRaw,
                paletteID: payload.paletteID,
                recurrenceRaw: payload.recurrenceRaw,
                kindRaw: payload.kindRaw,
                createdAt: payload.createdAt,
                customMilestonesRaw: payload.customMilestonesRaw,
                photoRelativePath: nil,
                celebratedKey: payload.celebratedKey
            )
            context.insert(event)
            for item in payload.checklist {
                let checklist = ChecklistItem(id: item.id, title: item.title, isDone: item.isDone, sortIndex: item.sortIndex)
                checklist.event = event
                event.checklist.append(checklist)
                context.insert(checklist)
            }
        }
        settings.themeID = envelope.themeID
        settings.unitRaw = envelope.unitRaw
        settings.widgetStyleRaw = envelope.styleRaw
        settings.didCompleteOnboarding = envelope.didCompleteOnboarding
        achievements.records = envelope.achievements
        achievements.dedupe()
        achievements.save()
        achievementEpoch += 1
        commit()
    }

    public func faceModel(for event: CountdownEvent, now: Date = .now, calendar: Calendar = .current) -> CountdownFaceModel {
        let reading = reading(for: event, now: now, calendar: calendar)
        let done = event.checklist.filter(\.isDone).count
        return CountdownFaceModel(
            name: event.name,
            symbolRaw: event.symbolRaw,
            paletteID: event.paletteID,
            presentation: CountdownPresentationBuilder.make(reading: reading, unit: unit, name: event.name),
            photoRelativePath: isUnlocked ? event.photoRelativePath : nil,
            checklistDone: done,
            checklistTotal: event.checklist.count,
            style: FeatureGate.resolvedStyle(widgetStyle, isUnlocked: isUnlocked),
            theme: FeatureGate.resolvedTheme(theme, isUnlocked: isUnlocked),
            isEmpty: false,
            isUnlocked: isUnlocked,
            eventID: event.id
        )
    }

    /// Today, then the next countdown, then count-up streaks, then finished countdowns.
    private static func listRank(kind: EventKind, phase: CountdownPhase) -> Int {
        if kind == .countUp { return 2 }
        switch phase {
        case .today: return 0
        case .upcoming: return 1
        case .past: return 3
        }
    }

    public static func dayKey(_ date: Date, calendar: Calendar) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    private static var demoSymbols: [String: String] {
        [
            "emoji:🩺": L10n.demoSoon,
            "emoji:🎓": L10n.demoGraduation,
            "emoji:✈️": L10n.demoTrip,
            "emoji:🎂": L10n.demoBirthday,
            "emoji:🎆": L10n.demoPast,
            demoCountUpSymbol: L10n.demoCountUp
        ]
    }

    /// Places `createdAt` so a one-off wait is `progress` of the way to `target`.
    private func backdated(progress: Double, until target: Date, now: Date) -> Date {
        let remaining = target.timeIntervalSince(now)
        guard remaining > 0, progress > 0, progress < 1 else { return now }
        return now.addingTimeInterval(-(remaining * progress / (1 - progress)))
    }

    private func insertDemo(
        name: String,
        date: Date,
        hasTime: Bool,
        symbol: String,
        palette: String,
        recurrence: Recurrence,
        createdAt: Date,
        titles: [String],
        calendar: Calendar,
        kind: EventKind = .countdown
    ) {
        let draft = EventDraft(
            name: name,
            scheduledDate: date,
            hasTime: hasTime,
            symbolRaw: symbol,
            paletteID: palette,
            recurrence: recurrence,
            checklistTitles: titles,
            kind: kind
        )
        let event = makeEvent(id: UUID(), draft: draft, createdAt: createdAt, calendar: calendar, name: name)
        context.insert(event)
        attachChecklist(titles, to: event, force: true)
    }

    private func makeEvent(id: UUID, draft: EventDraft, createdAt: Date, calendar: Calendar, name: String) -> CountdownEvent {
        let stored = Self.storedSchedule(draft, calendar: calendar)
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: stored.date)
        let milestones = isUnlocked ? FeatureGate.sanitize(draft.milestones ?? []) : []
        return CountdownEvent(
            id: id,
            name: name,
            scheduledDate: stored.date,
            hasTime: stored.hasTime,
            month: parts.month ?? 1,
            day: parts.day ?? 1,
            hour: stored.hasTime ? (parts.hour ?? 0) : 0,
            minute: stored.hasTime ? (parts.minute ?? 0) : 0,
            anchorYear: parts.year ?? calendar.component(.year, from: stored.date),
            symbolRaw: draft.symbolRaw,
            paletteID: draft.paletteID,
            recurrenceRaw: stored.recurrence.rawValue,
            kindRaw: draft.kind.rawValue,
            createdAt: createdAt,
            customMilestonesRaw: milestones.isEmpty ? nil : milestones.map(String.init).joined(separator: ","),
            photoRelativePath: isUnlocked ? draft.photoRelativePath : nil
        )
    }

    /// Count-up starts on a calendar day that is today or earlier, without a clock time or a repeat rule.
    private static func storedSchedule(_ draft: EventDraft, calendar: Calendar) -> (date: Date, hasTime: Bool, recurrence: Recurrence) {
        guard draft.kind == .countUp else {
            return (draft.scheduledDate, draft.hasTime, draft.recurrence)
        }
        let today = calendar.startOfDay(for: .now)
        let chosen = calendar.startOfDay(for: draft.scheduledDate)
        return (min(chosen, today), false, .none)
    }

    private func apply(_ draft: EventDraft, to event: CountdownEvent, calendar: Calendar, name: String) {
        let stored = Self.storedSchedule(draft, calendar: calendar)
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: stored.date)
        event.name = name
        event.scheduledDate = stored.date
        event.hasTime = stored.hasTime
        event.month = parts.month ?? 1
        event.day = parts.day ?? 1
        event.hour = stored.hasTime ? (parts.hour ?? 0) : 0
        event.minute = stored.hasTime ? (parts.minute ?? 0) : 0
        event.anchorYear = parts.year ?? event.anchorYear
        event.symbolRaw = draft.symbolRaw
        event.paletteID = draft.paletteID
        event.recurrenceRaw = stored.recurrence.rawValue
        event.kindRaw = draft.kind.rawValue
        if isUnlocked {
            let milestones = FeatureGate.sanitize(draft.milestones ?? [])
            event.customMilestonesRaw = milestones.isEmpty ? nil : milestones.map(String.init).joined(separator: ",")
            event.photoRelativePath = draft.photoRelativePath
        }
    }

    private func attachChecklist(_ titles: [String], to event: CountdownEvent, force: Bool) {
        guard force || isUnlocked else { return }
        for (index, title) in titles.enumerated() {
            let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            let item = ChecklistItem(title: trimmed, sortIndex: index)
            item.event = event
            event.checklist.append(item)
            context.insert(item)
        }
    }

    private func replaceChecklist(_ titles: [String], on event: CountdownEvent) {
        for item in event.checklist {
            context.delete(item)
        }
        event.checklist.removeAll()
        attachChecklist(titles, to: event, force: true)
    }

    /// Ledger the gallery can paint. Includes badges the engine would award at `now`, before a later `onAppear` save.
    public func achievementsForDisplay(
        now: Date = .now,
        calendar: Calendar = .current,
        recordOpen: Bool = false
    ) -> AchievementLedger {
        AchievementRefresh.merging(
            achievements,
            events: achievementEvents(),
            now: now,
            calendar: calendar,
            recordOpen: recordOpen
        )
    }

    /// Recomputes badges and stores them. `recordOpen` counts a local calendar day toward the 7-day streak.
    public func refreshAchievements(
        now: Date = .now,
        calendar: Calendar = .current,
        recordOpen: Bool = false,
        widgetInstalled: Bool? = nil,
        push: Bool = true
    ) {
        var base = achievements
        if widgetInstalled == true {
            base.widgetInstalled = true
        }
        let ledger = AchievementRefresh.merging(
            base,
            events: achievementEvents(),
            now: now,
            calendar: calendar,
            recordOpen: recordOpen
        )
        guard ledger != achievements else { return }
        achievements = ledger
        achievements.save()
        achievementEpoch += 1
        if push { onChange?(true) }
    }

    private func achievementEvents() -> [AchievementEvent] {
        events.map {
            AchievementEvent(
                id: $0.id,
                kind: $0.kind,
                scheduledDate: $0.scheduledDate,
                createdAt: $0.createdAt,
                recurrence: $0.recurrence
            )
        }
    }

    public func noteShare(now: Date = .now, calendar: Calendar = .current) {
        guard !achievements.didShare else { return }
        achievements.didShare = true
        refreshAchievements(now: now, calendar: calendar)
    }

    public func markAchievementsCelebrated(_ ids: [String]) {
        let before = achievements
        achievements.markCelebrated(ids)
        guard achievements != before else { return }
        achievements.save()
        achievementEpoch += 1
        onChange?(true)
    }

    /// Screenshot seed. Earned badges are marked celebrated so the gallery opens without a sheet.
    /// Replaces the ledger so a second `-demoData` launch cannot keep badges for deleted event ids.
    public func seedDemoAchievements(now: Date = .now, calendar: Calendar = .current) {
        achievements = .empty
        refreshAchievements(now: now, calendar: calendar, push: false)
        for index in achievements.records.indices {
            achievements.records[index].celebrated = true
        }
        func grant(_ id: String, _ daysAgo: Int) {
            guard !achievements.records.contains(where: { $0.id == id }) else { return }
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: now)) ?? now
            achievements.records.append(AchievementRecord(id: id, unlockedAt: date, celebrated: true))
        }
        grant(AchievementID.firstCreated, 4)
        grant(AchievementID.share, 1)
        if let countUp = events.first(where: { $0.kind == .countUp }) {
            grant(AchievementID.countUpDay(countUp.id, 1), 11)
            grant(AchievementID.countUpDay(countUp.id, 7), 5)
        }
        if let past = events.first(where: {
            $0.kind == .countdown && calendar.startOfDay(for: $0.scheduledDate) < calendar.startOfDay(for: now)
        }) {
            grant(AchievementID.remaining(past.id, 0), 1)
            grant(AchievementID.remaining(past.id, 10), 11)
        }
        achievements.didShare = true
        achievements.dedupe()
        achievements.save()
        achievementEpoch += 1
        onChange?(true)
    }

    private func commit() {
        try? context.save()
        reload()
        writeSnapshot()
        refreshAchievements(push: false)
        onChange?(true)
    }

    private func reload() {
        if let stored = try? context.fetch(FetchDescriptor<AppSettings>()).first {
            settings = stored
        } else {
            let created = AppSettings()
            context.insert(created)
            try? context.save()
            settings = created
        }
        events = (try? context.fetch(FetchDescriptor<CountdownEvent>())) ?? []
        didCompleteOnboarding = settings.didCompleteOnboarding
        unit = settings.unit
        theme = settings.theme
        widgetStyle = settings.widgetStyle
    }

    private func writeSnapshot() {
        let snapshot = WidgetSnapshot(
            events: events.map { event in
                WidgetEvent(
                    id: event.id,
                    name: event.name,
                    symbolRaw: event.symbolRaw,
                    paletteID: event.paletteID,
                    scheduledDate: event.scheduledDate,
                    createdAt: event.createdAt,
                    hasTime: event.hasTime,
                    month: event.month,
                    day: event.day,
                    hour: event.hour,
                    minute: event.minute,
                    anchorYear: event.anchorYear,
                    recurrenceRaw: event.recurrenceRaw,
                    kindRaw: event.kindRaw,
                    photoRelativePath: event.photoRelativePath,
                    checklistDone: event.checklist.filter(\.isDone).count,
                    checklistTotal: event.checklist.count
                )
            },
            isUnlocked: isUnlocked,
            themeID: theme.rawValue,
            unitRaw: unit.rawValue,
            styleRaw: widgetStyle.rawValue,
            updatedAt: .now
        )
        snapshot.save()
    }
}
