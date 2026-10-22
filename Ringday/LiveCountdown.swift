import ActivityKit
import RingdayKit
import Foundation

@MainActor
enum LiveCountdown {
    static func sync(library: CountdownLibrary) async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            await endAll()
            return
        }
        guard FeatureGate.allows(.liveActivity, isUnlocked: library.isUnlocked) else {
            await endAll()
            return
        }
        let calendar = Calendar.current
        let candidates = library.sortedEvents().compactMap { event -> (CountdownEvent, CountdownReading)? in
            let reading = library.reading(for: event)
            return reading.showsLiveActivity ? (event, reading) : nil
        }
        guard let (event, reading) = candidates.first else {
            await endAll()
            return
        }
        let presentation = CountdownPresentationBuilder.make(reading: reading, unit: library.unit, name: event.name)
        let headline: String
        if event.kind == .countUp {
            let years = CountdownMath.countUpAnniversaryYears(start: event.scheduledDate, now: .now, calendar: calendar)
            if years > 0 {
                headline = L10n.countUpYears(years)
            } else if reading.days <= 0 {
                headline = presentation.phrase
            } else {
                headline = presentation.compactCount
            }
        } else {
            headline = ""
        }
        let state = CountdownActivityAttributes.ContentState(
            days: reading.days,
            hours: reading.hours,
            minutes: reading.minutes,
            phaseRaw: reading.phase.rawValue,
            target: reading.target,
            name: event.name,
            headlineText: headline
        )
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: reading.target))
        let content = ActivityContent(state: state, staleDate: endOfDay)
        let existing = Activity<CountdownActivityAttributes>.activities
        if let match = existing.first(where: { $0.attributes.eventID == event.id }) {
            await match.update(content)
        } else {
            let attributes = CountdownActivityAttributes(
                eventID: event.id,
                symbolRaw: event.symbolRaw,
                paletteID: event.paletteID
            )
            _ = try? Activity.request(attributes: attributes, content: content, pushType: nil)
        }
        for activity in existing where activity.attributes.eventID != event.id {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    private static func endAll() async {
        for activity in Activity<CountdownActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
