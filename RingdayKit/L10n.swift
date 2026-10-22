import Foundation

public enum L10n {
    public static var appName: String { t("app.name", "Ringday") }
    public static var tabEvents: String { t("tab.events", "Contagens") }
    public static var tabSettings: String { t("tab.settings", "Ajustes") }
    public static var add: String { t("event.add", "Nova contagem") }
    public static var save: String { t("event.save", "Salvar") }
    public static var cancel: String { t("common.cancel", "Cancelar") }
    public static var delete: String { t("event.delete", "Apagar") }
    public static var deleteConfirm: String { t("event.delete.confirm", "Apagar esta contagem?") }
    public static var notNow: String { t("common.notNow", "Agora não") }
    public static var ok: String { t("common.ok", "OK") }
    public static var locked: String { t("common.locked", "Bloqueado") }
    public static var edit: String { t("event.edit", "Editar") }
    public static var name: String { t("editor.name", "Nome") }
    public static var namePlaceholder: String { t("editor.name.placeholder", "Ex.: Próxima viagem") }
    public static func countUpNamePlaceholder(locale: Locale = .current) -> String {
        t("editor.name.placeholder.countUp", "Ex.: sem fumar", locale: locale)
    }
    public static var date: String { t("editor.date", "Data") }
    public static var time: String { t("editor.time", "Horário") }
    public static var includeTime: String { t("editor.time.include", "Incluir horário") }
    public static var symbol: String { t("editor.symbol", "Ícone") }
    public static var emoji: String { t("editor.emoji", "Emoji") }

    public static func symbolName(_ name: String) -> String {
        switch name {
        case "airplane": t("symbol.airplane", "Avião")
        case "gift.fill": t("symbol.gift.fill", "Presente")
        case "birthday.cake.fill": t("symbol.birthday.cake.fill", "Bolo")
        case "star.fill": t("symbol.star.fill", "Estrela")
        case "heart.fill": t("symbol.heart.fill", "Coração")
        case "house.fill": t("symbol.house.fill", "Casa")
        case "car.fill": t("symbol.car.fill", "Carro")
        case "tram.fill": t("symbol.tram.fill", "Bonde")
        case "sailboat.fill": t("symbol.sailboat.fill", "Veleiro")
        case "figure.run": t("symbol.figure.run", "Corrida")
        case "book.fill": t("symbol.book.fill", "Livro")
        case "graduationcap.fill": t("symbol.graduationcap.fill", "Formatura")
        case "briefcase.fill": t("symbol.briefcase.fill", "Trabalho")
        case "stethoscope": t("symbol.stethoscope", "Saúde")
        case "leaf.fill": t("symbol.leaf.fill", "Folha")
        case "sun.max.fill": t("symbol.sun.max.fill", "Sol")
        case "moon.stars.fill": t("symbol.moon.stars.fill", "Noite")
        case "camera.fill": t("symbol.camera.fill", "Câmera")
        case "music.note": t("symbol.music.note", "Música")
        case "fork.knife": t("symbol.fork.knife", "Refeição")
        case "cup.and.saucer.fill": t("symbol.cup.and.saucer.fill", "Café")
        case "gamecontroller.fill": t("symbol.gamecontroller.fill", "Jogo")
        case "ticket.fill": t("symbol.ticket.fill", "Ingresso")
        case "mappin.and.ellipse": t("symbol.mappin.and.ellipse", "Lugar")
        case "calendar": t("symbol.calendar", "Calendário")
        case "bell.fill": t("symbol.bell.fill", "Lembrete")
        case "sparkles": t("symbol.sparkles", "Brilho")
        case "pawprint.fill": t("symbol.pawprint.fill", "Animal")
        case "globe": t("symbol.globe", "Mundo")
        case "flag.fill": t("symbol.flag.fill", "Bandeira")
        default: name
        }
    }
    public static var color: String { t("editor.color", "Cor") }
    public static var newEvent: String { t("editor.title.new", "Nova contagem") }
    public static var editEvent: String { t("editor.title.edit", "Editar") }
    public static var newCountUp: String { t("editor.title.new.countUp", "Nova contagem crescente") }
    public static var editCountUp: String { t("editor.title.edit.countUp", "Editar contagem crescente") }
    public static var recurrence: String { t("editor.recurrence", "Repetição") }
    public static var recurrenceNone: String { t("editor.recurrence.none", "Não repete") }
    public static var recurrenceYearly: String { t("editor.recurrence.yearly", "Todo ano") }
    public static var recurrenceMonthly: String { t("editor.recurrence.monthly", "Todo mês") }
    public static var recurrenceLocked: String { t("editor.recurrence.locked", "Repetir é parte do desbloqueio.") }
    public static var photo: String { t("editor.photo", "Foto de fundo") }
    public static var photoChoose: String { t("editor.photo.choose", "Escolher foto") }
    public static var photoRemove: String { t("editor.photo.remove", "Remover foto") }
    public static var photoLocked: String { t("editor.photo.locked", "Foto de fundo é parte do desbloqueio.") }
    public static var milestones: String { t("editor.milestones", "Alertas") }
    public static var milestonesCustom: String { t("editor.milestones.custom", "Personalizar alertas") }
    public static var milestonesLocked: String { t("editor.milestones.locked", "Alertas personalizados são parte do desbloqueio.") }
    public static var milestonesAdd: String { t("editor.milestones.add", "Adicionar") }
    public static var milestonesPlaceholder: String { t("editor.milestones.placeholder", "Dias antes") }
    public static var checklist: String { t("editor.checklist", "Lista de preparo") }
    public static var checklistLocked: String { t("editor.checklist.locked", "A lista de preparo é parte do desbloqueio.") }
    public static var checklistPlaceholder: String { t("editor.checklist.placeholder", "Ex.: Passaporte") }
    public static var checklistAdd: String { t("editor.checklist.add", "Adicionar item") }
    public static var checklistEmpty: String { t("checklist.empty", "Nada na lista ainda.") }
    public static var suggestionTitle: String { t("suggestion.title", "O que você está esperando?") }
    public static var suggestionSubtitle: String { t("suggestion.subtitle", "Um toque cria a contagem. Você pode editar depois.") }
    public static var suggestionTrip: String { t("suggestion.trip", "Próxima viagem") }
    public static var suggestionChristmas: String { t("suggestion.christmas", "Natal") }
    public static var suggestionBirthday: String { t("suggestion.birthday", "Aniversário") }
    public static var suggestionNewYear: String { t("suggestion.newyear", "Fim do ano") }
    public static var suggestionCountUp: String { t("suggestion.countup", "sem fumar") }
    public static var createBlank: String { t("onboarding.custom", "Criar do zero") }
    public static var listEmptyTitle: String { t("list.empty.title", "Nada no calendário ainda") }
    public static var listEmptyBody: String { t("list.empty.body", "Crie a primeira contagem.") }
    public static var listNext: String { t("list.next", "Próximo") }
    public static var sectionToday: String { t("list.today", "Hoje") }
    public static var sectionUpcoming: String { t("list.upcoming", "Em breve") }
    public static var sectionPast: String { t("list.past", "Passados") }
    public static var unitToggle: String { t("unit.toggle", "Unidade") }
    public static var todayKicker: String { t("hero.today", "Hoje é o dia") }
    public static var todaySubtitle: String { t("hero.today.subtitle", "É o dia") }
    public static var todayCompact: String { todayCompact() }

    public static func todayCompact(_ locale: Locale = .current) -> String {
        t("hero.today.compact", "Hoje", locale: locale)
    }
    public static var more: String { t("common.more", "Mais") }
    public static var galleryTitle: String { t("gallery.title", "Widgets") }
    public static var galleryStandBy: String { t("gallery.standby", "StandBy") }
    public static var galleryLive: String { t("gallery.live", "Atividade ao vivo") }
    public static var galleryCompact: String { t("gallery.island.compact", "Ilha compacta") }
    public static var galleryExpanded: String { t("gallery.island.expanded", "Ilha expandida") }
    public static var galleryComplications: String { t("gallery.complications", "Complicações") }
    public static var galleryLock: String { t("gallery.lock", "Tela bloqueada") }

    public static func galleryFamily(_ id: String) -> String {
        switch id {
        case "small": t("gallery.family.small", "Pequeno")
        case "medium": t("gallery.family.medium", "Médio")
        case "large": t("gallery.family.large", "Grande")
        case "circular": t("gallery.family.circular", "Circular")
        case "rectangular": t("gallery.family.rectangular", "Retangular")
        case "inline": t("gallery.family.inline", "Em linha")
        default: id
        }
    }
    public static var paywallTitle: String { t("pay.title", "Ringday Pro") }
    public static var lifetimeTitle: String { t("pay.lifetimeTitle", "Vitalício") }
    public static var lifetimeDetail: String { t("pay.lifetimeDetail", "Pague uma vez, use para sempre") }
    public static var unlock: String { t("pay.unlock", "Desbloquear") }
    public static var restore: String { t("pay.restore", "Restaurar compras") }
    public static var oneTime: String { t("pay.oneTime", "Compra única. Sem assinatura.") }
    public static var unlockOnIPhone: String { t("pay.watch.title", "Desbloqueie no iPhone") }
    public static var watchLockedBody: String { t("pay.watch.body", "Compre no iPhone para ver as contagens.") }
    public static var productMissing: String { t("pay.missing", "Produto indisponível no momento.") }
    public static var purchaseUnverified: String { t("pay.unverified", "Não foi possível verificar a compra.") }
    public static var purchasePending: String { t("pay.pending", "Compra pendente.") }
    public static var purchaseFailed: String { t("pay.failed", "Não foi possível concluir a compra.") }
    public static var restoreEmpty: String { t("pay.restoreEmpty", "Nenhuma compra encontrada.") }
    public static var restoreFailed: String { t("pay.restoreFailed", "Não foi possível restaurar as compras.") }
    public static var entitlementOn: String { t("pay.on", "Desbloqueado") }
    public static var entitlementOff: String { t("pay.off", "Bloqueado") }
    public static var pitchEvents: String { t("pay.pitch.events", "Contagens regressivas e crescentes sem limite.") }
    public static var pitchWatch: String { t("pay.pitch.watch", "App e complicações no Apple Watch.") }
    public static var pitchWidgets: String { t("pay.pitch.widgets", "Estilos de widget Mínimo, Foto e Grande.") }
    public static var pitchUpcoming: String { t("pay.pitch.upcoming", "Widget Próximas com as 3 próximas contagens.") }
    public static var pitchPhoto: String { t("pay.pitch.photo", "Foto de fundo nos widgets e no card.") }
    public static var pitchThemes: String { t("pay.pitch.themes", "Temas e fontes Serifado e Mono.") }
    public static var pitchLive: String { t("pay.pitch.live", "Atividade ao vivo e Dynamic Island.") }
    public static var pitchMilestones: String { t("pay.pitch.milestones", "Alertas nos dias que você escolher.") }
    public static var pitchRecurrence: String { t("pay.pitch.recurrence", "Aniversários e contas que se renovam sozinhos.") }
    public static var pitchChecklist: String { t("pay.pitch.checklist", "Lista de preparo para cada evento.") }
    public static var pitchShare: String { t("pay.pitch.share", "Card de compartilhamento sem marca d'água.") }
    public static var pitchAchievements: String { t("pay.pitch.achievements", "Conquistas: marcas da contagem crescente, o dia do evento e os 10 dias são grátis. O resto da galeria abre com o Pro.") }
    public static var reasonLimit: String { t("pay.reason.limit", "Uma contagem ativa, regressiva ou crescente, faz parte do app grátis. O desbloqueio tira o limite.") }
    public static var reasonAchievements: String { t("pay.reason.achievements", "Esta conquista faz parte do Ringday Pro. As marcas da contagem crescente, o dia do evento e os 10 dias continuam grátis.") }
    public static var reasonStyle: String { t("pay.reason.style", "Este estilo faz parte do desbloqueio.") }
    public static var reasonUpcoming: String { t("pay.reason.upcoming", "O widget Próximas faz parte do desbloqueio.") }
    public static var reasonGeneric: String { t("pay.reason.generic", "Este recurso faz parte do desbloqueio.") }
    public static var styleClassic: String { t("widget.style.classic", "Clássico") }
    public static var styleRing: String { t("widget.style.ring", "Anel") }
    public static var styleMinimal: String { t("widget.style.minimal", "Mínimo") }
    public static var stylePhoto: String { t("widget.style.photo", "Foto") }
    public static var styleBold: String { t("widget.style.bold", "Grande") }
    public static var styleFreeNote: String { t("widget.style.freeNote", "Clássico e Anel são grátis. Mínimo, Foto e Grande fazem parte do desbloqueio.") }
    public static var upcomingWidgetName: String { t("widget.upcoming.name", "Próximas") }
    public static var upcomingWidgetLocked: String { t("widget.upcoming.locked", "As próximas contagens fazem parte do desbloqueio.") }
    public static var widgetEmpty: String { t("widget.empty", "Nenhum evento") }
    public static var themeSystem: String { t("theme.system", "Padrão") }
    public static var themeSerif: String { t("theme.serif", "Serifado") }
    public static var themeMono: String { t("theme.mono", "Mono") }
    public static var themeLocked: String { t("theme.locked", "Fontes extras fazem parte do desbloqueio.") }
    public static var appearance: String { t("set.appearance", "Aparência") }
    public static var widgetSection: String { t("set.widget", "Widget") }
    public static var defaultUnit: String { t("set.unit", "Unidade padrão") }
    public static var unlockSection: String { t("set.unlock", "Desbloqueio") }
    public static var siriSection: String { t("set.siri", "Siri") }
    public static var siriHint: String { t("set.siriHint", "Diga “Quantos dias faltam para Natal no Ringday?”.") }
    public static var about: String { t("set.about", "Sobre") }
    public static var version: String { t("set.version", "Versão") }
    public static var notifications: String { t("set.notifications", "Notificações") }
    public static var notificationsFooter: String { t("set.notificationsFooter", "Avisos locais em 100, 50, 30, 7 e 1 dias, e no dia. Contagens crescentes avisam em 7, 30, 100 e 365 dias, e no aniversário.") }
    public static var kindLabel: String { t("editor.kind", "Tipo") }
    public static var kindCountdown: String { t("editor.kind.countdown", "Regressiva") }
    public static var kindCountUp: String { t("editor.kind.countUp", "Crescente") }
    public static var startDate: String { t("editor.date.start", "Data de início") }
    public static var milestonesAfter: String { t("editor.milestones.placeholder.after", "Dias depois") }
    public static var countUpMilestoneNote: String { t("editor.milestones.countUpNote", "Também no aniversário de cada ano.") }
    public static var countUpSection: String { t("list.countup", "Em andamento") }
    public static var liveActivity: String { t("set.live", "Atividade ao vivo") }
    public static var liveFooter: String { t("set.liveFooter", "Nas últimas 24 horas e no dia, com o desbloqueio ativo.") }
    public static var calendarImport: String { t("set.calendarImport", "Importar do Calendário") }
    public static var calendarTitle: String { t("calendar.title", "Eventos do Calendário") }
    public static var calendarEmpty: String { t("calendar.empty", "Nenhum evento nos próximos dois anos.") }
    public static var calendarDenied: String { t("calendar.denied", "O Ringday precisa de acesso ao Calendário para importar um evento.") }
    public static var calendarAllow: String { t("calendar.allow", "Permitir acesso") }
    public static var share: String { t("share.button", "Compartilhar") }
    public static var watermark: String { t("share.watermark", "Feito com Ringday") }
    public static var sharePreview: String { t("share.preview", "Pré-visualização") }
    public static var notificationTitle: String { t("notif.title", "Ringday") }
    public static var storeWarning: String { t("store.warning", "Não foi possível abrir a pasta compartilhada. Os dados podem não ser salvos.") }
    public static var missingEvent: String { t("intent.missing", "Não encontrei esse evento.") }
    public static var progressLabel: String { t("progress.label", "Progresso da espera") }
    public static var demoPast: String { t("demo.past", "Réveillon") }
    public static var demoSoon: String { t("demo.soon", "Consulta") }
    public static var demoBirthday: String { t("demo.birthday", "Aniversário da Ana") }
    public static var demoTrip: String { t("demo.trip", "Próxima viagem") }
    public static var demoGraduation: String { t("demo.graduation", "Formatura") }
    public static var demoPassport: String { t("demo.passport", "Passaporte") }
    public static var demoBags: String { t("demo.bags", "Malas") }
    public static var demoTickets: String { t("demo.tickets", "Passagens") }
    public static var demoCountUp: String { t("demo.countup", "sem fumar") }
    public static var unitDays: String { t("unit.days.short", "Dias") }
    public static var unitWeeks: String { t("unit.weeks.short", "Semanas") }
    public static var unitHours: String { t("unit.hours.short", "Horas") }
    public static var paletteCoral: String { t("palette.coral", "Coral") }
    public static var paletteSunset: String { t("palette.sunset", "Pôr do sol") }
    public static var paletteLagoon: String { t("palette.lagoon", "Lagoa") }
    public static var paletteBloom: String { t("palette.bloom", "Flor") }
    public static var paletteCyan: String { t("palette.cyan", "Ciano") }
    public static var paletteAmber: String { t("palette.amber", "Âmbar") }
    public static var paletteViolet: String { t("palette.violet", "Violeta") }
    public static var paletteNavy: String { t("palette.navy", "Marinho") }
    public static var paletteInk: String { t("palette.ink", "Tinta") }

    public static var missingEventDialog: LocalizedStringResource {
        LocalizedStringResource("intent.missing", defaultValue: "Não encontrei esse evento.")
    }

    public static func paletteName(_ id: String) -> String {
        switch EventPalette.canonicalID(id) {
        case "coral": paletteCoral
        case "sunset": paletteSunset
        case "lagoon": paletteLagoon
        case "bloom": paletteBloom
        case "cyan": paletteCyan
        case "amber": paletteAmber
        case "violet": paletteViolet
        case "navy": paletteNavy
        case "ink": paletteInk
        default: id
        }
    }

    public static func styleName(_ style: WidgetStyle) -> String {
        switch style {
        case .classic: styleClassic
        case .ring: styleRing
        case .minimal: styleMinimal
        case .photo: stylePhoto
        case .bold: styleBold
        }
    }

    public static func themeName(_ theme: CountdownTheme) -> String {
        switch theme {
        case .system: themeSystem
        case .serif: themeSerif
        case .mono: themeMono
        }
    }

    public static func unitName(_ unit: DisplayUnit) -> String {
        switch unit {
        case .days: unitDays
        case .weeks: unitWeeks
        case .hours: unitHours
        }
    }

    public static func recurrenceName(_ recurrence: Recurrence) -> String {
        switch recurrence {
        case .none: recurrenceNone
        case .yearly: recurrenceYearly
        case .monthly: recurrenceMonthly
        }
    }

    public static func kindName(_ kind: EventKind) -> String {
        switch kind {
        case .countdown: kindCountdown
        case .countUp: kindCountUp
        }
    }

    public static func countUpElapsed(_ count: Int, locale: Locale = .current) -> String {
        String(localized: "countup.elapsed \(count)", bundle: bundle(for: locale), locale: locale)
    }

    /// The unit word inside `countUpElapsed`, such as "dia" or "dias".
    public static func countUpUnit(_ count: Int, locale: Locale = .current) -> String {
        let full = countUpElapsed(count, locale: locale)
        let digits = String(count)
        guard let range = full.range(of: digits) else { return full }
        let stripped = full.replacingCharacters(in: range, with: "").trimmingCharacters(in: .whitespaces)
        return stripped.isEmpty ? full : stripped
    }

    /// Sentence-case titles read better inside "7 days smoke-free". Acronyms stay capped.
    public static func phraseTitle(_ name: String) -> String {
        guard let first = name.first else { return name }
        let second = name.dropFirst().first
        guard first.isUppercase, second?.isUppercase != true else { return name }
        return first.lowercased() + name.dropFirst()
    }

    public static func countUpPhrase(_ count: Int, name: String, locale: Locale = .current) -> String {
        let title = phraseTitle(name)
        return String(localized: "countup.phrase \(count) \(title)", bundle: bundle(for: locale), locale: locale)
    }

    /// Day 0 reads “Começa hoje”, not “Hoje sem fumar”. The big number stays “Hoje”.
    public static func countUpPhraseToday(locale: Locale = .current) -> String {
        t("countup.phrase.today", "Começa hoje", locale: locale)
    }

    /// Secondary line under a count-up phrase, such as "Desde 10 de out. de 2026".
    public static func countUpSinceDate(_ date: Date, locale: Locale = .current) -> String {
        let formatted = date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(locale))
        return String(format: t("countup.sinceDate", "Desde %@", locale: locale), locale: locale, formatted)
    }

    public static func countUpYears(_ count: Int, locale: Locale = .current) -> String {
        String(localized: "countup.years \(count)", bundle: bundle(for: locale), locale: locale)
    }

    public static func countUpYearPhrase(_ count: Int, name: String, locale: Locale = .current) -> String {
        let title = phraseTitle(name)
        return String(localized: "countup.year.phrase \(count) \(title)", bundle: bundle(for: locale), locale: locale)
    }

    public static func countUpNotification(_ count: Int, name: String, locale: Locale = .current) -> String {
        let title = phraseTitle(name)
        return String(localized: "countup.notif.phrase \(count) \(title)", bundle: bundle(for: locale), locale: locale)
    }

    public static func countUpYearNotification(_ count: Int, name: String, locale: Locale = .current) -> String {
        let title = phraseTitle(name)
        return String(localized: "countup.notif.year \(count) \(title)", bundle: bundle(for: locale), locale: locale)
    }

    public static var achievements: String { t("ach.title", "Conquistas") }
    public static var achievementOpen: String { t("ach.open", "Conquistas") }
    public static var achievementSectionCountUp: String { t("ach.section.countup", "Contagem crescente") }
    public static var achievementSectionCountdown: String { t("ach.section.countdown", "Contagem regressiva") }
    public static var achievementSectionGeneral: String { t("ach.section.general", "Geral") }
    public static var achievementLocked: String { t("ach.locked", "Bloqueada") }
    public static var achievementEarned: String { t("ach.earned", "Conquistada") }
    public static var achievementPending: String { t("ach.pending", "Ainda não") }
    public static var achievementFooter: String { t("ach.footer", "As marcas da contagem crescente, “Chegou o dia!” e “Faltam 10 dias” são grátis. As outras abrem com o Pro.") }
    public static var achievementCelebrate: String { t("ach.celebrate.kicker", "Nova conquista") }
    public static var achievementContinue: String { t("ach.celebrate.continue", "Continuar") }
    public static var achievementWatchEmpty: String { t("ach.watch.empty", "Nenhuma conquista ainda") }
    public static var achievementFirstCreated: String { t("ach.firstCreated", "Primeira contagem") }
    public static var achievementFirstReached: String { t("ach.firstReached", "Primeiro dia alcançado") }
    public static var achievementCompleted5: String { t("ach.completed.5", "5 eventos concluídos") }
    public static var achievementCompleted10: String { t("ach.completed.10", "10 eventos concluídos") }
    public static var achievementRecurringYear: String { t("ach.recurringYear", "Recorrente por um ano") }
    public static var achievementWidget: String { t("ach.widget", "Widget adicionado") }
    public static var achievementShare: String { t("ach.share", "Primeiro compartilhamento") }
    public static var achievementStreak: String { t("ach.streak7", "7 dias seguidos") }
    public static var achievementArrived: String { t("ach.remaining.arrived", "Chegou o dia!") }

    public static func achievementCountUpDay(_ count: Int, locale: Locale = .current) -> String {
        String(localized: "ach.countup.day \(count)", bundle: bundle(for: locale), locale: locale)
    }

    public static func achievementCountUpYear(_ count: Int, locale: Locale = .current) -> String {
        String(localized: "ach.countup.year \(count)", bundle: bundle(for: locale), locale: locale)
    }

    public static func achievementRemaining(_ count: Int, locale: Locale = .current) -> String {
        String(localized: "ach.remaining \(count)", bundle: bundle(for: locale), locale: locale)
    }

    public static func achievementAhead(_ count: Int, locale: Locale = .current) -> String {
        String(localized: "ach.ahead \(count)", bundle: bundle(for: locale), locale: locale)
    }

    public static func achievementMore(_ count: Int, locale: Locale = .current) -> String {
        String(localized: "ach.celebrate.more \(count)", bundle: bundle(for: locale), locale: locale)
    }

    public static func achievementTitle(_ id: String, locale: Locale = .current) -> String {
        if let days = AchievementID.countUpDayValue(id) {
            return achievementCountUpDay(days, locale: locale)
        }
        if let years = AchievementID.countUpYearValue(id) {
            return achievementCountUpYear(years, locale: locale)
        }
        if let days = AchievementID.remainingValue(id) {
            if days == 0 { return t("ach.remaining.arrived", "Chegou o dia!", locale: locale) }
            return achievementRemaining(days, locale: locale)
        }
        if let days = AchievementID.aheadValue(id) {
            return achievementAhead(days, locale: locale)
        }
        switch id {
        case AchievementID.firstCreated: return t("ach.firstCreated", "Primeira contagem", locale: locale)
        case AchievementID.firstReached: return t("ach.firstReached", "Primeiro dia alcançado", locale: locale)
        case AchievementID.completed5: return t("ach.completed.5", "5 eventos concluídos", locale: locale)
        case AchievementID.completed10: return t("ach.completed.10", "10 eventos concluídos", locale: locale)
        case AchievementID.recurringYear: return t("ach.recurringYear", "Recorrente por um ano", locale: locale)
        case AchievementID.widget: return t("ach.widget", "Widget adicionado", locale: locale)
        case AchievementID.share: return t("ach.share", "Primeiro compartilhamento", locale: locale)
        case AchievementID.streak7: return t("ach.streak7", "7 dias seguidos", locale: locale)
        default: return id
        }
    }

    public static func achievementSymbol(_ id: String) -> String {
        if AchievementID.countUpYearValue(id) != nil { return "medal.fill" }
        if AchievementID.countUpDayValue(id) != nil { return "calendar" }
        if let days = AchievementID.remainingValue(id) {
            return days == 0 ? "flag.fill" : "hourglass"
        }
        if AchievementID.aheadValue(id) != nil { return "calendar.badge.plus" }
        switch id {
        case AchievementID.firstCreated: return "plus.circle.fill"
        case AchievementID.firstReached: return "flag.fill"
        case AchievementID.completed5, AchievementID.completed10: return "checkmark.seal.fill"
        case AchievementID.recurringYear: return "arrow.triangle.2.circlepath"
        case AchievementID.widget: return "square.grid.2x2.fill"
        case AchievementID.share: return "square.and.arrow.up"
        case AchievementID.streak7: return "flame.fill"
        default: return "medal.fill"
        }
    }

    /// Count-up badges use coral. Countdown and general badges use blue.
    public static func achievementUsesBlue(_ id: String) -> Bool {
        !id.hasPrefix("countup.")
    }

    public static func countUpNext(_ mark: String, locale: Locale = .current) -> String {
        String(format: t("countup.next", "Próxima marca: %@", locale: locale), locale: locale, mark)
    }

    public static func countUpStarted(_ date: String, locale: Locale = .current) -> String {
        String(format: t("countup.started", "Início em %@", locale: locale), locale: locale, date)
    }

    public static func daysBefore(_ count: Int, locale: Locale = .current) -> String {
        if count == 0 { return todayKicker }
        let pattern = count == 1
            ? t("milestone.days.one", "Falta %d dia", locale: locale)
            : t("milestone.days.other", "Ringday %d dias", locale: locale)
        return String(format: pattern, locale: locale, count)
    }

    public static func checklistProgress(done: Int, total: Int, locale: Locale = .current) -> String {
        String(format: t("checklist.progress", "%1$d de %2$d", locale: locale), locale: locale, done, total)
    }

    public static func progressPercent(_ percent: Int, locale: Locale = .current) -> String {
        String(format: t("progress.percent", "%d%%", locale: locale), locale: locale, percent)
    }

    public static func createdOn(_ date: String, locale: Locale = .current) -> String {
        String(format: t("detail.created", "Criado em %@", locale: locale), locale: locale, date)
    }

    public static func waitProgress(_ percent: Int, locale: Locale = .current) -> String {
        String(format: t("detail.wait", "%d%% da espera", locale: locale), locale: locale, percent)
    }

    public static func notificationBody(
        daysBefore: Int,
        name: String,
        kind: EventKind = .countdown,
        anniversaryYears: Int = 0,
        locale: Locale = .current
    ) -> String {
        if kind == .countUp {
            if anniversaryYears > 0 {
                return countUpYearNotification(anniversaryYears, name: name, locale: locale)
            }
            return countUpNotification(max(daysBefore, 1), name: name, locale: locale)
        }
        if daysBefore <= 0 {
            return String(format: t("notif.today", "Hoje é o dia: %@.", locale: locale), locale: locale, name)
        }
        if daysBefore == 1 {
            return String(format: t("notif.tomorrow", "Amanhã é o dia: %@.", locale: locale), locale: locale, name)
        }
        return String(format: t("notif.upcoming", "Ringday %1$d dias para %2$@.", locale: locale), locale: locale, daysBefore, name)
    }

    public static func kicker(phase: CountdownPhase, unit: DisplayUnit, count: Int, locale: Locale = .current) -> String {
        if phase == .today && !(unit == .hours && count > 0) {
            return t("hero.today", "Hoje é o dia", locale: locale)
        }
        if phase == .past {
            return t("kicker.past", "Há", locale: locale)
        }
        if count == 1 {
            return t("kicker.upcoming.one", "Falta", locale: locale)
        }
        return t("kicker.upcoming.other", "Ringday", locale: locale)
    }

    public static func unitLabel(phase: CountdownPhase, unit: DisplayUnit, count: Int, locale: Locale = .current) -> String {
        let past = phase == .past
        let one = count == 1
        switch (past, unit, one) {
        case (false, .days, true): return t("unit.days.one", "dia", locale: locale)
        case (false, .days, false): return t("unit.days.other", "dias", locale: locale)
        case (false, .weeks, true): return t("unit.weeks.one", "semana", locale: locale)
        case (false, .weeks, false): return t("unit.weeks.other", "semanas", locale: locale)
        case (false, .hours, true): return t("unit.hours.one", "hora", locale: locale)
        case (false, .hours, false): return t("unit.hours.other", "horas", locale: locale)
        case (true, .days, true): return t("unit.past.days.one", "dia", locale: locale)
        case (true, .days, false): return t("unit.past.days.other", "dias", locale: locale)
        case (true, .weeks, true): return t("unit.past.weeks.one", "semana", locale: locale)
        case (true, .weeks, false): return t("unit.past.weeks.other", "semanas", locale: locale)
        case (true, .hours, true): return t("unit.past.hours.one", "hora", locale: locale)
        case (true, .hours, false): return t("unit.past.hours.other", "horas", locale: locale)
        }
    }

    public static func hoursAbbrev(_ locale: Locale = .current) -> String {
        t("unit.hours.abbrev", "h", locale: locale)
    }

    public static func minutesAbbrev(_ locale: Locale = .current) -> String {
        t("unit.minutes.abbrev", "min", locale: locale)
    }

    /// Count without the event name: "Ringday 45 dias", "Hoje é o dia", "Há 295 dias".
    public static func countLine(showsToday: Bool, phase: CountdownPhase, unit: DisplayUnit, count: Int, locale: Locale = .current) -> String {
        if showsToday { return t("hero.today", "Hoje é o dia", locale: locale) }
        let kick = kicker(phase: phase, unit: unit, count: count, locale: locale)
        let label = unitLabel(phase: phase, unit: unit, count: count, locale: locale)
        if kick.isEmpty { return "\(count) \(label)" }
        return "\(kick) \(count) \(label)"
    }

    /// "5 h 28 min", without the "Ringday" kicker.
    public static func clockBody(hours: Int, minutes: Int, locale: Locale = .current) -> String {
        if hours > 0 && minutes > 0 {
            return "\(hours) \(hoursAbbrev(locale)) \(minutes) \(minutesAbbrev(locale))"
        }
        if hours > 0 {
            return "\(hours) \(hoursAbbrev(locale))"
        }
        return "\(max(minutes, 0)) \(minutesAbbrev(locale))"
    }

    /// "Ringday 6 h" or "Ringday 6 h 12 min". The kicker follows the upcoming strings.
    public static func clockCount(hours: Int, minutes: Int, locale: Locale = .current) -> String {
        let singular = (hours == 0 && minutes == 1) || (hours == 1 && minutes == 0)
        let kick = kicker(phase: .upcoming, unit: .hours, count: singular ? 1 : 2, locale: locale)
        let body = clockBody(hours: hours, minutes: minutes, locale: locale)
        if kick.isEmpty { return body }
        return "\(kick) \(body)"
    }

    public static func sentence(phase: CountdownPhase, unit: DisplayUnit, count: Int, name: String, locale: Locale = .current) -> String {
        if phase == .today && !(unit == .hours && count > 0) {
            return String(format: t("sentence.today", "Hoje é o dia: %@.", locale: locale), locale: locale, name)
        }
        let kick = kicker(phase: phase, unit: unit, count: count, locale: locale)
        let unitName = unitLabel(phase: phase, unit: unit, count: count, locale: locale)
        if kick.isEmpty {
            return "\(count) \(unitName) · \(name)"
        }
        return "\(kick) \(count) \(unitName) · \(name)"
    }

    public static func t(_ key: StaticString, _ fallback: String.LocalizationValue, locale: Locale = .current) -> String {
        String(localized: key, defaultValue: fallback, bundle: bundle(for: locale), locale: locale)
    }

    /// `String(localized:locale:)` formats with the locale but still loads the language preferred by the process.
    static func bundle(for locale: Locale) -> Bundle {
        let available = Bundle.main.localizations
        var names: [String] = []
        let identifier = locale.identifier.replacingOccurrences(of: "_", with: "-")
        names.append(identifier)
        if let language = locale.language.languageCode?.identifier {
            if let region = locale.region?.identifier {
                names.append("\(language)-\(region)")
            }
            names.append(language)
        }
        for name in names where available.contains(name) {
            if let path = Bundle.main.path(forResource: name, ofType: "lproj"),
               let bundle = Bundle(path: path) {
                return bundle
            }
        }
        if let language = locale.language.languageCode?.identifier,
           let match = available.first(where: { $0 == language || $0.hasPrefix("\(language)-") }),
           let path = Bundle.main.path(forResource: match, ofType: "lproj"),
           let bundle = Bundle(path: path) {
            return bundle
        }
        return .main
    }
}
