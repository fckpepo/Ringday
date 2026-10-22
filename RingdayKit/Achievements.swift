import Foundation

/// Stable ids. Accessibility uses `achievement.<id>`. Per-event ids embed the event UUID.
public enum AchievementID {
    public static let countUpDayMarks = [1, 7, 30, 100, 180, 365]
    public static let remainingThresholds = [100, 30, 10, 1, 0]
    public static let planningMarks = [100, 365, 1000]
    public static let streakGoal = 7

    public static let firstCreated = "countdown.firstCreated"
    public static let firstReached = "countdown.firstReached"
    public static let completed5 = "countdown.completed.5"
    public static let completed10 = "countdown.completed.10"
    public static let recurringYear = "countdown.recurringYear"
    public static let widget = "general.widget"
    public static let share = "general.share"
    public static let streak7 = "general.streak7"

    public static let globals = [firstCreated, firstReached, completed5, completed10, recurringYear, widget, share, streak7]

    public static func countUpDay(_ event: UUID, _ days: Int) -> String {
        "countup.\(event.uuidString).day.\(days)"
    }

    public static func countUpYear(_ event: UUID, _ years: Int) -> String {
        "countup.\(event.uuidString).year.\(years)"
    }

    public static func remaining(_ event: UUID, _ days: Int) -> String {
        "countdown.\(event.uuidString).remaining.\(days)"
    }

    public static func ahead(_ event: UUID, _ days: Int) -> String {
        "countdown.\(event.uuidString).ahead.\(days)"
    }

    /// Count-up milestones, the event day, and the 10-day mark are free. Everything else is Pro.
    public static func isFree(_ id: String) -> Bool {
        if id.hasPrefix("countup.") { return true }
        guard let mark = component(id, named: "remaining") else { return false }
        return mark == "0" || mark == "10"
    }

    public static func eventID(in id: String) -> UUID? {
        let parts = id.split(separator: ".")
        guard parts.count >= 2 else { return nil }
        return UUID(uuidString: String(parts[1]))
    }

    /// One spelling for ids that embed an event UUID, so a second write cannot duplicate a badge.
    public static func canonical(_ id: String) -> String {
        var parts = id.split(separator: ".").map(String.init)
        guard parts.count >= 2, let event = UUID(uuidString: parts[1]) else { return id }
        parts[1] = event.uuidString
        return parts.joined(separator: ".")
    }

    public static func countUpDayValue(_ id: String) -> Int? { intComponent(id, named: "day") }
    public static func countUpYearValue(_ id: String) -> Int? { intComponent(id, named: "year") }
    public static func remainingValue(_ id: String) -> Int? { intComponent(id, named: "remaining") }
    public static func aheadValue(_ id: String) -> Int? { intComponent(id, named: "ahead") }

    /// Higher means more worth celebrating when several unlock together.
    public static func significance(_ id: String) -> Int {
        if let years = countUpYearValue(id) { return 3_000_000 + years }
        if let days = countUpDayValue(id) { return 2_000_000 + days }
        if let days = remainingValue(id) {
            switch days {
            case 0: return 1_900_000
            case 1: return 1_800_000
            case 10: return 1_700_000
            case 30: return 1_600_000
            case 100: return 1_500_000
            default: return 1_400_000 - days
            }
        }
        if let days = aheadValue(id) { return 1_200_000 + days }
        switch id {
        case completed10: return 1_100_000
        case completed5: return 1_000_000
        case firstReached: return 900_000
        case recurringYear: return 800_000
        case firstCreated: return 700_000
        case streak7: return 600_000
        case widget: return 500_000
        case share: return 400_000
        default: return 0
        }
    }

    public static func mostSignificant(among ids: [String]) -> String? {
        ids.max { lhs, rhs in
            let left = significance(lhs)
            let right = significance(rhs)
            if left != right { return left < right }
            return lhs > rhs
        }
    }

    private static func component(_ id: String, named name: String) -> String? {
        let parts = id.split(separator: ".").map(String.init)
        guard let index = parts.firstIndex(of: name), index + 1 < parts.count else { return nil }
        return parts[index + 1]
    }

    private static func intComponent(_ id: String, named name: String) -> Int? {
        component(id, named: name).flatMap(Int.init)
    }
}

public struct AchievementEvent: Equatable, Sendable, Identifiable {
    public var id: UUID
    public var kind: EventKind
    public var scheduledDate: Date
    /// Nil when the stored event has no creation date. Planning-ahead and the recurring-year badge skip it.
    public var createdAt: Date?
    public var recurrence: Recurrence

    public init(id: UUID, kind: EventKind, scheduledDate: Date, createdAt: Date?, recurrence: Recurrence) {
        self.id = id
        self.kind = kind
        self.scheduledDate = scheduledDate
        self.createdAt = createdAt
        self.recurrence = recurrence
    }
}

public struct AchievementState: Equatable, Sendable {
    public var events: [AchievementEvent]
    public var openDays: [Date]
    public var didShare: Bool
    public var widgetInstalled: Bool
    public var unlockedIDs: Set<String>

    public init(
        events: [AchievementEvent],
        openDays: [Date] = [],
        didShare: Bool = false,
        widgetInstalled: Bool = false,
        unlockedIDs: Set<String> = []
    ) {
        self.events = events
        self.openDays = openDays
        self.didShare = didShare
        self.widgetInstalled = widgetInstalled
        self.unlockedIDs = unlockedIDs
    }
}

public struct AchievementUnlock: Equatable, Sendable, Identifiable {
    public var id: String
    public var unlockedAt: Date

    public init(id: String, unlockedAt: Date) {
        self.id = id
        self.unlockedAt = unlockedAt
    }
}

public enum AchievementEngine {
    /// Newly unlocked badges. Already stored ids are omitted. Unlock dates are the day the condition became true.
    public static func evaluate(_ state: AchievementState, now: Date, calendar: Calendar = .current) -> [AchievementUnlock] {
        let today = calendar.startOfDay(for: now)
        var found: [String: Date] = [:]

        func propose(_ id: String, at date: Date) {
            guard !state.unlockedIDs.contains(id) else { return }
            let day = calendar.startOfDay(for: date)
            guard day <= today else { return }
            if let existing = found[id], existing <= day { return }
            found[id] = day
        }

        for event in state.events where event.kind == .countUp {
            let start = calendar.startOfDay(for: event.scheduledDate)
            let elapsed = CountdownMath.elapsedDays(from: start, to: now, calendar: calendar)
            for mark in AchievementID.countUpDayMarks where elapsed >= mark {
                guard let day = calendar.date(byAdding: .day, value: mark, to: start) else { continue }
                propose(AchievementID.countUpDay(event.id, mark), at: day)
            }
            var year = 2
            while year < 120 {
                let anniversary = CountdownMath.anniversaryDate(start: start, years: year, calendar: calendar)
                let day = calendar.startOfDay(for: anniversary)
                if day > today { break }
                propose(AchievementID.countUpYear(event.id, year), at: day)
                year += 1
            }
        }

        let countdowns = state.events.filter { $0.kind == .countdown }
        for event in countdowns {
            let target = calendar.startOfDay(for: event.scheduledDate)
            let createdDay = event.createdAt.map { calendar.startOfDay(for: $0) }
            for threshold in AchievementID.remainingThresholds {
                guard let raw = calendar.date(byAdding: .day, value: -threshold, to: target) else { continue }
                let cross = calendar.startOfDay(for: raw)
                if let createdDay, createdDay > cross { continue }
                propose(AchievementID.remaining(event.id, threshold), at: cross)
            }
            if let createdAt = event.createdAt {
                let lead = CountdownMath.calendarDays(from: createdAt, to: event.scheduledDate, calendar: calendar)
                let created = calendar.startOfDay(for: createdAt)
                for mark in AchievementID.planningMarks where lead >= mark {
                    propose(AchievementID.ahead(event.id, mark), at: created)
                }
            }
        }

        if !countdowns.isEmpty {
            let known = countdowns.compactMap(\.createdAt).map { calendar.startOfDay(for: $0) }
            propose(AchievementID.firstCreated, at: known.min() ?? today)
        }

        let reached = countdowns
            .map { calendar.startOfDay(for: $0.scheduledDate) }
            .filter { $0 <= today }
            .sorted()
        if let first = reached.first {
            propose(AchievementID.firstReached, at: first)
        }
        if reached.count >= 5 {
            propose(AchievementID.completed5, at: reached[4])
        }
        if reached.count >= 10 {
            propose(AchievementID.completed10, at: reached[9])
        }

        var earliestYear: Date?
        for event in countdowns where event.recurrence != .none {
            guard let createdAt = event.createdAt else { continue }
            let anniversary = CountdownMath.anniversaryDate(start: createdAt, years: 1, calendar: calendar)
            let day = calendar.startOfDay(for: anniversary)
            guard day <= today else { continue }
            if earliestYear == nil || day < earliestYear! {
                earliestYear = day
            }
        }
        if let earliestYear {
            propose(AchievementID.recurringYear, at: earliestYear)
        }

        if let streak = firstStreakDate(openDays: state.openDays, length: AchievementID.streakGoal, calendar: calendar) {
            propose(AchievementID.streak7, at: streak)
        }
        if state.widgetInstalled {
            propose(AchievementID.widget, at: today)
        }
        if state.didShare {
            propose(AchievementID.share, at: today)
        }

        return found
            .map { AchievementUnlock(id: $0.key, unlockedAt: $0.value) }
            .sorted { $0.id < $1.id }
    }

    /// Adds today once. A later call on the same local day leaves the list unchanged.
    public static func recordOpenDay(_ days: [Date], now: Date, calendar: Calendar = .current) -> [Date] {
        let today = calendar.startOfDay(for: now)
        if days.contains(where: { calendar.startOfDay(for: $0) == today }) { return days }
        return days + [today]
    }

    /// The day a contiguous run first reaches `length`. A gap starts the run over.
    public static func firstStreakDate(openDays: [Date], length: Int, calendar: Calendar = .current) -> Date? {
        let sorted = Array(Set(openDays.map { calendar.startOfDay(for: $0) })).sorted()
        guard length > 0, var cursor = sorted.first else { return nil }
        var run = 1
        if run >= length { return cursor }
        for day in sorted.dropFirst() {
            let delta = calendar.dateComponents([.day], from: cursor, to: day).day ?? 0
            if delta == 1 {
                run += 1
                if run >= length { return day }
            } else if delta > 1 {
                run = 1
            }
            cursor = day
        }
        return nil
    }

    /// Ids the gallery shows: earned marks, the next unearned count-up year, every countdown threshold, and the globals.
    public static func galleryIDs(events: [AchievementEvent], unlocked: Set<String>, now: Date, calendar: Calendar = .current) -> [String] {
        var ids: [String] = []
        let today = calendar.startOfDay(for: now)
        let ordered = events.sorted { lhs, rhs in
            let leftPast = calendar.startOfDay(for: lhs.scheduledDate) < today
            let rightPast = calendar.startOfDay(for: rhs.scheduledDate) < today
            if leftPast != rightPast { return !leftPast }
            if lhs.scheduledDate != rhs.scheduledDate {
                return leftPast ? lhs.scheduledDate > rhs.scheduledDate : lhs.scheduledDate < rhs.scheduledDate
            }
            return lhs.id.uuidString < rhs.id.uuidString
        }
        for event in ordered where event.kind == .countUp {
            for mark in AchievementID.countUpDayMarks {
                ids.append(AchievementID.countUpDay(event.id, mark))
            }
            let start = calendar.startOfDay(for: event.scheduledDate)
            var year = 2
            while year < 80 {
                let day = calendar.startOfDay(for: CountdownMath.anniversaryDate(start: start, years: year, calendar: calendar))
                let id = AchievementID.countUpYear(event.id, year)
                ids.append(id)
                let reached = unlocked.contains(id) || day <= today
                if !reached { break }
                year += 1
            }
        }
        for event in ordered where event.kind == .countdown {
            for threshold in AchievementID.remainingThresholds {
                ids.append(AchievementID.remaining(event.id, threshold))
            }
            for mark in AchievementID.planningMarks {
                ids.append(AchievementID.ahead(event.id, mark))
            }
        }
        ids.append(contentsOf: AchievementID.globals)
        return ids
    }
}

public struct AchievementRecord: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var unlockedAt: Date
    public var celebrated: Bool

    public init(id: String, unlockedAt: Date, celebrated: Bool) {
        self.id = id
        self.unlockedAt = unlockedAt
        self.celebrated = celebrated
    }
}

public struct AchievementLedger: Codable, Equatable, Sendable {
    public var records: [AchievementRecord]
    public var openDays: [Date]
    public var didShare: Bool
    public var widgetInstalled: Bool

    public static let storageKey = "achievements.v1"
    public static let empty = AchievementLedger(records: [], openDays: [], didShare: false, widgetInstalled: false)

    public init(records: [AchievementRecord], openDays: [Date], didShare: Bool, widgetInstalled: Bool) {
        self.records = records
        self.openDays = openDays
        self.didShare = didShare
        self.widgetInstalled = widgetInstalled
    }

    public static func load(defaults: UserDefaults = AppGroup.defaults()) -> AchievementLedger {
        guard let data = defaults.data(forKey: storageKey) else { return .empty }
        guard var ledger = try? Self.decoder.decode(AchievementLedger.self, from: data) else { return .empty }
        let before = ledger.records
        ledger.dedupe()
        if ledger.records != before {
            ledger.save(defaults: defaults)
        }
        return ledger
    }

    public func save(defaults: UserDefaults = AppGroup.defaults()) {
        guard let data = try? Self.encoder.encode(self) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }

    /// Inserts ids that are not already stored. The first unlock date wins.
    @discardableResult
    public mutating func merge(_ unlocks: [AchievementUnlock]) -> [AchievementUnlock] {
        var known = Set(records.map { AchievementID.canonical($0.id) })
        var inserted: [AchievementUnlock] = []
        for unlock in unlocks {
            let key = AchievementID.canonical(unlock.id)
            guard known.insert(key).inserted else { continue }
            let stored = AchievementUnlock(id: key, unlockedAt: unlock.unlockedAt)
            records.append(AchievementRecord(id: key, unlockedAt: unlock.unlockedAt, celebrated: false))
            inserted.append(stored)
        }
        return inserted
    }

    /// One row per achievement id. Per-event ids already include the event, so that is one row per pair.
    /// The earlier unlock date wins. Celebrated stays on if either copy was celebrated.
    public mutating func dedupe() {
        var indexByKey: [String: Int] = [:]
        var result: [AchievementRecord] = []
        for record in records {
            let key = AchievementID.canonical(record.id)
            if let index = indexByKey[key] {
                if record.unlockedAt < result[index].unlockedAt {
                    result[index].unlockedAt = record.unlockedAt
                }
                if record.celebrated {
                    result[index].celebrated = true
                }
                result[index].id = key
            } else {
                var copy = record
                copy.id = key
                indexByKey[key] = result.count
                result.append(copy)
            }
        }
        records = result
    }

    public func pendingIDs(isEntitled: Bool) -> [String] {
        records.compactMap { record in
            guard !record.celebrated else { return nil }
            guard AchievementID.isFree(record.id) || isEntitled else { return nil }
            return record.id
        }
    }

    public mutating func markCelebrated(_ ids: [String]) {
        let wanted = Set(ids)
        for index in records.indices where wanted.contains(records[index].id) {
            records[index].celebrated = true
        }
    }

    public func record(_ id: String) -> AchievementRecord? {
        let key = AchievementID.canonical(id)
        return records.first { AchievementID.canonical($0.id) == key }
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        return decoder
    }()
}

public enum AchievementRefresh {
    /// Widget timeline refresh. Writes newly crossed badges into the App Group and does not record an app-open day.
    public static func evaluateWidgetSnapshot(
        _ snapshot: WidgetSnapshot,
        now: Date = .now,
        defaults: UserDefaults = AppGroup.defaults(),
        calendar: Calendar = .current
    ) {
        let ledger = AchievementLedger.load(defaults: defaults)
        let events = snapshot.events.map {
            AchievementEvent(
                id: $0.id,
                kind: $0.kind,
                scheduledDate: $0.scheduledDate,
                createdAt: $0.createdAt,
                recurrence: $0.recurrence
            )
        }
        let merged = AchievementRefresh.merging(
            ledger,
            events: events,
            now: now,
            calendar: calendar,
            recordOpen: false
        )
        guard merged != ledger else { return }
        merged.save(defaults: defaults)
    }

    /// Stored ledger plus badges the engine would award right now. Does not record an app-open day unless asked.
    /// Callers that paint the gallery use this so the first frame matches the ledger a later launch will load.
    public static func merging(
        _ ledger: AchievementLedger,
        events: [AchievementEvent],
        now: Date,
        calendar: Calendar = .current,
        recordOpen: Bool
    ) -> AchievementLedger {
        var ledger = ledger
        if recordOpen {
            ledger.openDays = AchievementEngine.recordOpenDay(ledger.openDays, now: now, calendar: calendar)
        }
        let state = AchievementState(
            events: events,
            openDays: ledger.openDays,
            didShare: ledger.didShare,
            widgetInstalled: ledger.widgetInstalled,
            unlockedIDs: Set(ledger.records.map { AchievementID.canonical($0.id) })
        )
        ledger.merge(AchievementEngine.evaluate(state, now: now, calendar: calendar))
        ledger.dedupe()
        return ledger
    }
}
