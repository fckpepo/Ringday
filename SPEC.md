# Countdown app ("dias até X"): brief (Pedro, Oct 22, 2026)

Same model as Banho: iPhone + Apple Watch, free download + one-time unlock (StoreKit 2 non-consumable, about US$0.99–1.99), iOS 18+ with Liquid Glass on 26+, multilingual, sideload-friendly signing. Build with Grok Build, test with MobileBuildMCP, design with Mobbin references (free account on the box browser as mietto@mail.grokbot.com; ask Norte for a login code if needed). No push without Pedro's OK.

## Core (free)
- Create an event: name, date (optional time), emoji or icon, color. Shows "faltam 72 dias" big and beautiful, plus weeks/hours toggle.
- Up to 1 active item (countdown or count-up), past events become "há X dias" and do not use the slot. A count-up does. Count-up: pick a start date (today or earlier), show elapsed calendar days ("Hoje", then "1 dia", "2 dias"…), phrase the title ("3 dias sem fumar"), and where it fits show the start date ("Desde 10 de out. de 2026") under that phrase. Milestones at 7/30/100/365 days and each yearly anniversary.

## Why people come back (retention)
- Widgets are the product: home, lock screen, StandBy, Watch complication. The user looks at it every day without opening the app.
- Live Activity / Dynamic Island in the final 24 h and on the day.
- Milestone notifications: 100, 50, 30, 7, 1 day(s) left, and "hoje é o dia" with a small celebration (confetti/haptic).
- Progress ring: % of the wait elapsed since the event was created (feels like progress, not just a number).
- Recurring events: birthdays, anniversaries, paydays, auto-roll to next year/month.
- "Prep checklist" per event (e.g. trip: passport, bags), simple, so there's a reason to open the app as the date nears.

## Achievements (0.6.0)
- Count-up milestones, per count-up: 1, 7, 30, 100, 180, 365 days, then every year from 2 years on. Free.
- Countdown taste, per event: "Chegou o dia!" (0 days left) and "Faltam 10 dias". Free.
- Pro, shown in the gallery as a blurred, dimmed preview with a lock; tap opens the paywall: planning ahead (created 100 / 365 / 1000 days before the date), "Faltam 100 dias", "Faltam 30 dias", "Falta 1 dia", first countdown, first day reached, 5 and 10 completed events, a recurring event kept for one year, widget added, first share, and 7 local days opened in a row.
- Planning ahead and the recurring-year badge need a stored `createdAt`. Events without one do not qualify retroactively. A threshold unlocks only if the event already existed on the day the remaining count crossed it. If the app or the widget was closed, every passed threshold is stored with that crossing date, and the app celebrates only the most significant one.
- The widget timeline writes unlocks into the App Group. The app reads them on the next launch and merges by id, keeping the first date.
- The Watch lists earned badges. `-screen achievements`, `-demoAchievements`, and `-celebrate <id>` are Debug-only.

## Behind the paywall
- Unlimited countdowns, and the Apple Watch app + complications.
- The achievement gallery's Pro badges (the free count-up marks, the event day, and the 10-day mark stay available).
- All widget styles and sizes, custom photo backgrounds, premium themes/fonts.
- Live Activity, custom milestone alerts, recurring events, prep checklists.
- iCloud sync (only when a paid dev account exists; skip in the sideload build).
- Share card: a pretty image of the countdown for stories/WhatsApp (free with a small watermark, clean when paid). This doubles as free marketing.

## Make it irresistible
- First run in under 10 seconds: suggestions like "Próxima viagem", "Natal", "Aniversário", "Fim do ano" prefilled; one tap to create.
- Visual polish over features: big type, smooth number transitions, haptics, beautiful default palettes. Native look (SF Symbols, system fonts, HIG).
- Calendar import (EventKit) to pick an existing event as a countdown.
- Siri / App Intents / Shortcuts: "quantos dias faltam pra viagem?".
- Show the paywall at natural moments (2nd active item, tapping a locked widget style), never on launch; free tier must stay genuinely useful.

## Deliverables
- Private repo like Banho, tests passing, screenshots of iPhone, widgets and Watch before/after design passes, report to Norte.
