import XCTest
import RingdayKit

final class FeatureGateTests: XCTestCase {
    func testFreeTierCountsOnlyActiveEvents() {
        XCTAssertTrue(FeatureGate.countsTowardLimit(.upcoming))
        XCTAssertTrue(FeatureGate.countsTowardLimit(.today))
        XCTAssertFalse(FeatureGate.countsTowardLimit(.past))
        XCTAssertEqual(FeatureGate.freeEventLimit, 1)
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 0, isUnlocked: false))
        XCTAssertFalse(FeatureGate.canCreate(activeCount: 1, isUnlocked: false))
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 1, isUnlocked: true))
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 40, isUnlocked: true))
    }

    func testEntitlementGatesPremiumBehavior() {
        XCTAssertEqual(FeatureGate.resolvedRecurrence(.yearly, isUnlocked: false), .yearly)
        XCTAssertEqual(FeatureGate.resolvedRecurrence(.monthly, isUnlocked: false), .monthly)
        XCTAssertEqual(FeatureGate.resolvedRecurrence(.yearly, isUnlocked: true), .yearly)
        XCTAssertEqual(FeatureGate.resolvedStyle(.ring, isUnlocked: false), .ring)
        XCTAssertEqual(FeatureGate.resolvedStyle(.classic, isUnlocked: false), .classic)
        XCTAssertEqual(FeatureGate.resolvedStyle(.minimal, isUnlocked: false), .classic)
        XCTAssertEqual(FeatureGate.resolvedStyle(.photo, isUnlocked: false), .classic)
        XCTAssertEqual(FeatureGate.resolvedStyle(.bold, isUnlocked: false), .classic)
        XCTAssertEqual(FeatureGate.resolvedStyle(.photo, isUnlocked: true), .photo)
        XCTAssertEqual(FeatureGate.resolvedStyle(.minimal, isUnlocked: true), .minimal)
        XCTAssertEqual(FeatureGate.resolvedTheme(.serif, isUnlocked: false), .system)
        XCTAssertEqual(FeatureGate.resolvedTheme(.mono, isUnlocked: true), .mono)
        XCTAssertEqual(FeatureGate.milestones(custom: [3, 1, 0], isUnlocked: false), FeatureGate.defaultMilestones)
        XCTAssertEqual(FeatureGate.milestones(custom: [3, 1, 0, 3], isUnlocked: true), [3, 1, 0])
        XCTAssertEqual(FeatureGate.milestones(custom: nil, isUnlocked: true), FeatureGate.defaultMilestones)
        XCTAssertEqual(FeatureGate.countUpMarks(custom: [10, 0, 10], isUnlocked: false), FeatureGate.countUpMilestones)
        XCTAssertEqual(FeatureGate.countUpMarks(custom: [10, 0, 10], isUnlocked: true), [10])
        XCTAssertEqual(FeatureGate.countUpMarks(custom: [], isUnlocked: true), FeatureGate.countUpMilestones)
        XCTAssertEqual(FeatureGate.countUpMarks(custom: nil, isUnlocked: true), FeatureGate.countUpMilestones)
        XCTAssertTrue(FeatureGate.showsWatermark(isUnlocked: false))
        XCTAssertFalse(FeatureGate.showsWatermark(isUnlocked: true))
        XCTAssertTrue(WidgetStyle.ring.isFree)
        XCTAssertTrue(WidgetStyle.classic.isFree)
        XCTAssertFalse(WidgetStyle.minimal.isFree)
        XCTAssertFalse(WidgetStyle.photo.isFree)
        XCTAssertFalse(WidgetStyle.bold.isFree)
        for feature in Feature.allCases where feature.isPro {
            XCTAssertFalse(Entitlement.allows(feature, isUnlocked: false))
            XCTAssertTrue(Entitlement.allows(feature, isUnlocked: true))
        }
        for feature in Feature.allCases where !feature.isPro {
            XCTAssertTrue(Entitlement.allows(feature, isUnlocked: false))
            XCTAssertTrue(Entitlement.allows(feature, isUnlocked: true))
        }
    }

    func testSecondActiveItemIsBlockedAndCountUpCounts() {
        XCTAssertEqual(FeatureGate.freeEventLimit, 1)
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 0, isUnlocked: false))
        XCTAssertFalse(FeatureGate.canCreate(activeCount: 1, isUnlocked: false))
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 1, isUnlocked: true))
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 40, isUnlocked: true))
        XCTAssertTrue(FeatureGate.countsTowardLimit(kind: .countUp, phase: .past))
        XCTAssertTrue(FeatureGate.countsTowardLimit(kind: .countUp, phase: .today))
        XCTAssertTrue(FeatureGate.countsTowardLimit(kind: .countUp, phase: .upcoming))
        XCTAssertFalse(FeatureGate.countsTowardLimit(kind: .countdown, phase: .past))
        XCTAssertTrue(FeatureGate.countsTowardLimit(kind: .countdown, phase: .today))
        XCTAssertEqual(FeatureGate.countUpMilestones, [7, 30, 100, 365])
    }

    func testFourthActiveCountdownAndListedFeatures() {
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 0, isUnlocked: false))
        XCTAssertFalse(FeatureGate.canCreate(activeCount: 1, isUnlocked: false))
        XCTAssertTrue(FeatureGate.canCreate(activeCount: 1, isUnlocked: true))
        XCTAssertFalse(FeatureGate.countsTowardLimit(.past))
        XCTAssertTrue(FeatureGate.countsTowardLimit(.today))
        XCTAssertTrue(FeatureGate.countsTowardLimit(.upcoming))

        let pro: Set<Feature> = [
            .unlimitedEvents, .watch, .minimalStyle, .photoStyle, .boldStyle,
            .photoBackground, .themes, .liveActivity, .customMilestones,
            .checklists, .upcomingWidget, .cleanShare
        ]
        XCTAssertEqual(Set(Feature.allCases.filter(\.isPro)), pro)
        for feature in pro {
            XCTAssertFalse(Entitlement.allows(feature, isUnlocked: false))
            XCTAssertFalse(FeatureGate.allows(feature, isUnlocked: false))
            XCTAssertTrue(Entitlement.allows(feature, isUnlocked: true))
            XCTAssertTrue(FeatureGate.allows(feature, isUnlocked: true))
        }
        XCTAssertFalse(Feature.classicStyle.isPro)
        XCTAssertFalse(Feature.ringStyle.isPro)
        XCTAssertTrue(Entitlement.allows(.classicStyle, isUnlocked: false))
        XCTAssertTrue(Entitlement.allows(.ringStyle, isUnlocked: false))
        XCTAssertTrue(WidgetStyle.classic.isFree)
        XCTAssertTrue(WidgetStyle.ring.isFree)
        XCTAssertFalse(WidgetStyle.minimal.isFree)
        XCTAssertFalse(WidgetStyle.photo.isFree)
        XCTAssertFalse(WidgetStyle.bold.isFree)
    }

    func testRecurrenceRollsWithoutUnlock() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let anchor = CountdownMath.civilDate(year: 2024, month: 2, day: 29, calendar: calendar)
        let now = CountdownMath.civilDate(year: 2025, month: 1, day: 1, calendar: calendar)
        let input = CountdownInput(
            scheduledDate: anchor,
            createdAt: anchor,
            hasTime: false,
            month: 2,
            day: 29,
            hour: 0,
            minute: 0,
            anchorYear: 2024,
            recurrence: .yearly
        )
        let locked = CountdownMath.reading(input: input, isUnlocked: false, now: now, calendar: calendar)
        XCTAssertEqual(locked.phase, .upcoming)
        let unlocked = CountdownMath.reading(input: input, isUnlocked: true, now: now, calendar: calendar)
        XCTAssertEqual(unlocked.phase, .upcoming)
        XCTAssertEqual(locked.target, unlocked.target)
        let parts = calendar.dateComponents([.year, .month, .day], from: unlocked.target)
        XCTAssertEqual(parts.year, 2025)
        XCTAssertEqual(parts.month, 2)
        XCTAssertEqual(parts.day, 28)
    }

    func testCountUpPhrasesUseCatalogPlurals() {
        let pt = Locale(identifier: "pt-BR")
        XCTAssertEqual(L10n.countUpElapsed(1, locale: pt), "1 dia")
        XCTAssertEqual(L10n.countUpElapsed(2, locale: pt), "2 dias")
        XCTAssertEqual(L10n.countUpUnit(1, locale: pt), "dia")
        XCTAssertEqual(L10n.countUpUnit(2, locale: pt), "dias")
        XCTAssertEqual(L10n.countUpPhrase(3, name: "sem fumar", locale: pt), "3 dias sem fumar")
        XCTAssertEqual(L10n.countUpPhraseToday(locale: pt), "Começa hoje")
        XCTAssertEqual(L10n.countUpYearPhrase(1, name: "sem fumar", locale: pt), "1 ano sem fumar")
        XCTAssertEqual(L10n.countUpYearPhrase(2, name: "sem fumar", locale: pt), "2 anos sem fumar")
        XCTAssertEqual(L10n.countUpNotification(7, name: "sem fumar", locale: pt), "7 dias sem fumar.")
        XCTAssertEqual(L10n.countUpYearNotification(1, name: "sem fumar", locale: pt), "1 ano sem fumar.")

        let en = Locale(identifier: "en")
        XCTAssertEqual(L10n.countUpElapsed(1, locale: en), "1 day")
        XCTAssertEqual(L10n.countUpElapsed(2, locale: en), "2 days")
        XCTAssertEqual(L10n.countUpPhrase(3, name: "smoke-free", locale: en), "3 days smoke-free")

        let fr = Locale(identifier: "fr")
        XCTAssertEqual(L10n.countUpElapsed(1, locale: fr), "1 jour")
        XCTAssertEqual(L10n.countUpElapsed(2, locale: fr), "2 jours")
        let de = Locale(identifier: "de")
        XCTAssertEqual(L10n.countUpElapsed(1, locale: de), "1 Tag")
        XCTAssertEqual(L10n.countUpElapsed(3, locale: de), "3 Tage")
        XCTAssertEqual(L10n.countUpElapsed(3, locale: Locale(identifier: "zh-Hans")), "3天")
        XCTAssertEqual(L10n.countUpElapsed(3, locale: Locale(identifier: "ja")), "3日")
        XCTAssertEqual(L10n.countUpElapsed(1, locale: Locale(identifier: "es")), "1 día")
        XCTAssertEqual(L10n.countUpElapsed(2, locale: Locale(identifier: "es")), "2 días")
        assertCountUpSinceDate(on: 2026, 10, 10)
        XCTAssertEqual(L10n.countUpNamePlaceholder(locale: pt), "Ex.: sem fumar")
        XCTAssertEqual(L10n.countUpNamePlaceholder(locale: en), "Ex.: smoke-free")
        XCTAssertEqual(L10n.countUpNamePlaceholder(locale: Locale(identifier: "es")), "Ej.: sin fumar")
        XCTAssertEqual(L10n.countUpNamePlaceholder(locale: Locale(identifier: "zh-Hans")), "例如：戒烟")
        XCTAssertEqual(L10n.countUpNamePlaceholder(locale: Locale(identifier: "ja")), "例：禁煙")
        XCTAssertEqual(L10n.countUpNamePlaceholder(locale: Locale(identifier: "de")), "z. B. rauchfrei")
        XCTAssertEqual(L10n.countUpNamePlaceholder(locale: Locale(identifier: "fr")), "p. ex. sans fumer")
    }

    func testLegacyPayloadsDefaultToCountdown() throws {
        let event = WidgetEvent(
            id: UUID(),
            name: "Viagem",
            symbolRaw: "emoji:✈️",
            paletteID: "sunset",
            scheduledDate: Date(timeIntervalSince1970: 1_700_000_000),
            createdAt: Date(timeIntervalSince1970: 1_699_000_000),
            hasTime: false,
            month: 6,
            day: 1,
            hour: 0,
            minute: 0,
            anchorYear: 2026,
            recurrenceRaw: Recurrence.none.rawValue,
            kindRaw: EventKind.countUp.rawValue,
            photoRelativePath: nil,
            checklistDone: 0,
            checklistTotal: 0
        )
        let decoded = try decodeWithoutKind(event)
        XCTAssertEqual(decoded.kind, .countdown)

        let payload = EventPayload(
            id: event.id,
            name: event.name,
            scheduledDate: event.scheduledDate,
            hasTime: false,
            month: 6,
            day: 1,
            hour: 0,
            minute: 0,
            anchorYear: 2026,
            symbolRaw: event.symbolRaw,
            paletteID: event.paletteID,
            recurrenceRaw: Recurrence.none.rawValue,
            kindRaw: EventKind.countUp.rawValue,
            createdAt: event.createdAt,
            customMilestonesRaw: nil,
            celebratedKey: nil,
            checklist: []
        )
        var object = try jsonObject(payload)
        object.removeValue(forKey: "kindRaw")
        let payloadData = try JSONSerialization.data(withJSONObject: object)
        let decoder = jsonDecoder()
        let legacy = try decoder.decode(EventPayload.self, from: payloadData)
        XCTAssertEqual(legacy.kind, .countdown)

        let roundTrip = try decoder.decode(EventPayload.self, from: try jsonEncoder().encode(payload))
        XCTAssertEqual(roundTrip.kind, .countUp)
    }

    @MainActor
    func testCountUpConsumesTheSingleFreeSlot() throws {
        let library = CountdownLibrary(container: try SharedDatabase.makeContainer(inMemory: true), usingMemoryStore: true)
        let past = EventDraft(name: "Réveillon", scheduledDate: Date().addingTimeInterval(-20 * 86_400))
        assertSaved(library.create(past))
        let older = EventDraft(name: "Ano novo", scheduledDate: Date().addingTimeInterval(-400 * 86_400))
        assertSaved(library.create(older))
        XCTAssertEqual(library.events.count, 2)
        XCTAssertEqual(library.activeCount(), 0)
        XCTAssertTrue(library.canCreate())
        XCTAssertEqual(library.events.first?.kind, .countdown)

        let streak = EventDraft(name: "sem fumar", scheduledDate: Date().addingTimeInterval(-86_400), kind: .countUp)
        assertSaved(library.create(streak))
        XCTAssertEqual(library.activeCount(), 1)
        XCTAssertEqual(library.events.first { $0.name == "sem fumar" }?.kind, .countUp)
        XCTAssertFalse(library.canCreate())
        XCTAssertEqual(
            library.create(EventDraft(name: "Outra", scheduledDate: Date().addingTimeInterval(10 * 86_400))),
            .needsUnlock
        )

        library.setUnlocked(true)
        assertSaved(library.create(EventDraft(name: "Outra", scheduledDate: Date().addingTimeInterval(10 * 86_400))))
        XCTAssertTrue(library.canCreate())
    }

    @MainActor
    func testDemoDataIncludesTwelveDayCountUp() throws {
        let library = CountdownLibrary(container: try SharedDatabase.makeContainer(inMemory: true), usingMemoryStore: true)
        library.seedDemoIfEmpty()
        XCTAssertEqual(library.events.count, 6)
        let streak = try XCTUnwrap(library.events.first { $0.kind == .countUp })
        XCTAssertEqual(streak.name, L10n.demoCountUp)
        XCTAssertEqual(streak.symbolRaw, CountdownLibrary.demoCountUpSymbol)
        XCTAssertEqual(library.reading(for: streak).days, 12)

        library.delete(id: streak.id)
        library.seedDemoIfEmpty()
        XCTAssertEqual(library.events.filter { $0.kind == .countUp }.count, 1)
        XCTAssertEqual(library.events.count, 6)
    }

    @MainActor
    func testDemoCountUpOnlyFillsTheFreeSlot() throws {
        let library = CountdownLibrary(container: try SharedDatabase.makeContainer(inMemory: true), usingMemoryStore: true)
        library.seedDemoIfEmpty()
        library.seedCountUpOnly()
        XCTAssertEqual(library.events.count, 1)
        library.seedDemoIfEmpty()
        XCTAssertEqual(library.events.count, 6)
        XCTAssertEqual(library.events.filter { $0.kind == .countUp }.count, 1)
        library.seedCountUpOnly()
        XCTAssertEqual(library.events.count, 1)
        XCTAssertEqual(library.events.first?.kind, .countUp)
        XCTAssertEqual(library.events.first?.name, L10n.demoCountUp)
        XCTAssertEqual(library.activeCount(), 1)
        XCTAssertFalse(library.isUnlocked)
        XCTAssertFalse(library.canCreate())
        XCTAssertEqual(
            library.create(EventDraft(name: "Outra", scheduledDate: .now)),
            .needsUnlock
        )
    }

    func testCountUpSampleIsTwelveDays() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let now = calendar.date(from: DateComponents(year: 2026, month: 10, day: 22, hour: 15))!
        let model = CountdownFaceModel.countUpSample(locale: Locale(identifier: "pt-BR"), now: now, calendar: calendar)
        XCTAssertEqual(model.presentation.kind, .countUp)
        XCTAssertEqual(model.presentation.number, 12)
        XCTAssertEqual(model.name, "sem fumar")
        XCTAssertEqual(model.presentation.phrase, "12 dias sem fumar")
        XCTAssertTrue(model.presentation.sinceLine.hasPrefix("Desde "))
        XCTAssertEqual(model.style, .bold)
        XCTAssertEqual(model.paletteID, EventPalette.defaultID)
    }

    func testCountUpPhraseLowercasesSentenceCaseOnly() {
        XCTAssertEqual(L10n.phraseTitle("Smoke-free"), "smoke-free")
        XCTAssertEqual(L10n.phraseTitle("sem fumar"), "sem fumar")
        XCTAssertEqual(L10n.phraseTitle("NASA"), "NASA")
        XCTAssertEqual(L10n.phraseTitle("iPhone"), "iPhone")
        XCTAssertEqual(L10n.phraseTitle("A"), "a")
        let english = Locale(identifier: "en")
        XCTAssertEqual(L10n.countUpPhrase(7, name: "Smoke-free", locale: english), "7 days smoke-free")
        XCTAssertEqual(L10n.countUpPhrase(1, name: "NASA", locale: english), "1 day NASA")
        XCTAssertEqual(L10n.countUpPhraseToday(locale: english), "Starts today")
        XCTAssertEqual(L10n.countUpPhraseToday(locale: Locale(identifier: "de")), "Ab heute")
        XCTAssertEqual(L10n.countUpPhraseToday(locale: Locale(identifier: "es")), "Empieza hoy")
        XCTAssertEqual(L10n.countUpPhraseToday(locale: Locale(identifier: "fr")), "Commence aujourd’hui")
        XCTAssertEqual(L10n.countUpPhraseToday(locale: Locale(identifier: "ja")), "今日から")
        XCTAssertEqual(L10n.countUpPhraseToday(locale: Locale(identifier: "zh-Hans")), "今天开始")
        let portuguese = Locale(identifier: "pt-BR")
        XCTAssertEqual(L10n.t("editor.title.new.countUp", "Nova contagem crescente", locale: portuguese), "Nova contagem crescente")
        XCTAssertEqual(L10n.t("editor.title.edit.countUp", "Editar contagem crescente", locale: portuguese), "Editar contagem crescente")
        XCTAssertEqual(L10n.t("editor.title.new.countUp", "Nova contagem crescente", locale: english), "New count-up")
        XCTAssertEqual(L10n.t("editor.title.edit.countUp", "Editar contagem crescente", locale: english), "Edit count-up")
        let german = Locale(identifier: "de")
        XCTAssertEqual(L10n.t("editor.title.new", "Nova contagem", locale: german), "Neuer Countdown")
        XCTAssertEqual(L10n.t("editor.title.new.countUp", "Nova contagem crescente", locale: german), "Neuer Zähler")
        XCTAssertEqual(L10n.t("editor.title.edit.countUp", "Editar contagem crescente", locale: german), "Zähler ändern")
        XCTAssertEqual(L10n.t("editor.title.new.countUp", "Nova contagem crescente", locale: Locale(identifier: "es")), "Nueva cuenta progresiva")
        XCTAssertEqual(L10n.t("editor.title.edit.countUp", "Editar contagem crescente", locale: Locale(identifier: "es")), "Editar cuenta progresiva")
        XCTAssertEqual(L10n.t("editor.title.new.countUp", "Nova contagem crescente", locale: Locale(identifier: "fr")), "Nouveau compteur")
        XCTAssertEqual(L10n.t("editor.title.edit.countUp", "Editar contagem crescente", locale: Locale(identifier: "fr")), "Modifier le compteur")
        XCTAssertEqual(L10n.t("editor.title.new.countUp", "Nova contagem crescente", locale: Locale(identifier: "ja")), "新しいカウントアップ")
        XCTAssertEqual(L10n.t("editor.title.edit.countUp", "Editar contagem crescente", locale: Locale(identifier: "ja")), "カウントアップを編集")
        XCTAssertEqual(L10n.t("editor.title.new.countUp", "Nova contagem crescente", locale: Locale(identifier: "zh-Hans")), "新建正计时")
    }

    func testCountUpDayZeroPhraseReachesListAccessibilityLabels() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let start = calendar.date(from: DateComponents(year: 2026, month: 10, day: 22, hour: 15))!
        let reading = CountdownMath.countUpReading(start: start, now: start, calendar: calendar)
        XCTAssertEqual(reading.days, 0)

        let english = Locale(identifier: "en")
        let englishPresentation = CountdownPresentationBuilder.make(
            reading: reading,
            unit: .days,
            name: "smoke-free",
            locale: english
        )
        XCTAssertEqual(englishPresentation.phrase, "Starts today")
        XCTAssertEqual(englishPresentation.sentence, "Starts today")
        XCTAssertEqual(englishPresentation.listAccessibilityLabel(name: "smoke-free"), "smoke-free, Starts today")
        XCTAssertEqual(englishPresentation.compactCount, "Today")

        let german = Locale(identifier: "de")
        let germanPresentation = CountdownPresentationBuilder.make(
            reading: reading,
            unit: .days,
            name: "rauchfrei",
            locale: german
        )
        XCTAssertEqual(germanPresentation.phrase, "Ab heute")
        XCTAssertEqual(germanPresentation.sentence, "Ab heute")
        XCTAssertEqual(germanPresentation.listAccessibilityLabel(name: "rauchfrei"), "rauchfrei, Ab heute")
        XCTAssertEqual(germanPresentation.compactCount, "Heute")

        let later = calendar.date(byAdding: .day, value: 3, to: calendar.startOfDay(for: start))!
        let elapsed = CountdownMath.countUpReading(start: start, now: later, calendar: calendar)
        let elapsedPresentation = CountdownPresentationBuilder.make(
            reading: elapsed,
            unit: .days,
            name: "smoke-free",
            locale: english
        )
        XCTAssertEqual(elapsedPresentation.phrase, "3 days smoke-free")
        XCTAssertEqual(elapsedPresentation.listAccessibilityLabel(name: "smoke-free"), "3 days smoke-free")
    }

    func testSmokeFreeSuggestionStartsTodayAsCountUp() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let now = calendar.date(from: DateComponents(year: 2026, month: 10, day: 22, hour: 18))!
        guard let suggestion = EventSuggestion.all.first(where: { $0.id == "smokefree" }) else {
            XCTFail("Missing smoke-free suggestion")
            return
        }
        XCTAssertEqual(suggestion.kind, .countUp)
        let draft = suggestion.draft(now: now, calendar: calendar)
        XCTAssertEqual(draft.kind, .countUp)
        XCTAssertEqual(draft.recurrence, .none)
        XCTAssertFalse(draft.hasTime)
        XCTAssertEqual(draft.scheduledDate, calendar.startOfDay(for: now))
        XCTAssertEqual(draft.symbolRaw, "emoji:🚭")
        XCTAssertEqual(draft.paletteID, EventPalette.defaultID)
    }

    private func assertCountUpSinceDate(on year: Int, _ month: Int, _ day: Int) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let start = calendar.date(from: DateComponents(year: year, month: month, day: day))!
        let later = calendar.date(byAdding: .day, value: 12, to: start)!
        let reading = CountdownMath.countUpReading(start: start, now: later, calendar: calendar)
        let pt = Locale(identifier: "pt-BR")
        let presentation = CountdownPresentationBuilder.make(
            reading: reading,
            unit: .days,
            name: "sem fumar",
            locale: pt
        )
        XCTAssertEqual(presentation.phrase, "12 dias sem fumar")
        XCTAssertFalse(presentation.sinceLine.contains("sem fumar"))
        let formatted = reading.target.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(pt))
        XCTAssertEqual(presentation.sinceLine, "Desde \(formatted)")

        let expected: [(String, String)] = [
            ("pt-BR", "Desde \(start.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(pt)))"),
            ("en", "Since \(start.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(Locale(identifier: "en"))))"),
            ("es", "Desde \(start.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(Locale(identifier: "es"))))"),
            ("de", "Seit \(start.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(Locale(identifier: "de"))))"),
            ("fr", "Depuis \(start.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(Locale(identifier: "fr"))))"),
            ("zh-Hans", "自\(start.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(Locale(identifier: "zh-Hans"))))起"),
            ("ja", "\(start.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(Locale(identifier: "ja"))))から")
        ]
        for (identifier, line) in expected {
            XCTAssertEqual(L10n.countUpSinceDate(start, locale: Locale(identifier: identifier)), line, identifier)
        }
    }

    private func assertSaved(_ result: SaveResult, file: StaticString = #filePath, line: UInt = #line) {
        guard case .saved = result else {
            XCTFail("expected saved, got \(result)", file: file, line: line)
            return
        }
    }

    private func decodeWithoutKind(_ event: WidgetEvent) throws -> WidgetEvent {
        var object = try jsonObject(event)
        object.removeValue(forKey: "kindRaw")
        let data = try JSONSerialization.data(withJSONObject: object)
        return try jsonDecoder().decode(WidgetEvent.self, from: data)
    }

    private func jsonObject<T: Encodable>(_ value: T) throws -> [String: Any] {
        let data = try jsonEncoder().encode(value)
        return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
    }

    private func jsonEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        return encoder
    }

    private func jsonDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        return decoder
    }
}
