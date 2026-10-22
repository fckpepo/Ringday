import ActivityKit
import RingdayKit
import SwiftUI
import WidgetKit

struct CountdownLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CountdownActivityAttributes.self) { context in
            CountdownActivityPreview(
                name: context.state.name,
                symbolRaw: context.attributes.symbolRaw,
                paletteID: context.attributes.paletteID,
                headline: headline(context.state),
                target: context.state.target,
                showsTimer: context.state.headlineText.isEmpty && ActivityCopy.showsTimer(
                    phase: context.state.phase,
                    hours: context.state.hours,
                    minutes: context.state.minutes
                ),
                kind: .lock,
                painted: false
            )
            .activityBackgroundTint(EventPalette.named(context.attributes.paletteID).color.opacity(0.25))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    SymbolBadge(symbolRaw: context.attributes.symbolRaw)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(headline(context.state))
                        .font(.headline)
                        .monospacedDigit()
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.name)
                        .font(.caption)
                        .lineLimit(1)
                }
            } compactLeading: {
                SymbolBadge(symbolRaw: context.attributes.symbolRaw, font: .caption)
            } compactTrailing: {
                Text(headline(context.state))
                    .font(.caption.weight(.bold))
                    .monospacedDigit()
                    .lineLimit(1)
            } minimal: {
                SymbolBadge(symbolRaw: context.attributes.symbolRaw, font: .caption2)
            }
        }
    }

    private func headline(_ state: CountdownActivityAttributes.ContentState) -> String {
        if !state.headlineText.isEmpty { return state.headlineText }
        return ActivityCopy.headline(
            phase: state.phase,
            days: state.days,
            hours: state.hours,
            minutes: state.minutes
        )
    }
}
