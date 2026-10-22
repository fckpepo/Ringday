import ActivityKit
import FaltamKit
import SwiftUI
import WidgetKit

struct CountdownLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CountdownActivityAttributes.self) { context in
            HStack(spacing: 12) {
                SymbolBadge(symbolRaw: context.attributes.symbolRaw, font: .title2)
                    .foregroundStyle(EventPalette.named(context.attributes.paletteID).color)
                VStack(alignment: .leading, spacing: 2) {
                    Text(context.state.name)
                        .font(.headline)
                        .lineLimit(1)
                    Text(headline(context.state))
                        .font(.title2.weight(.bold))
                        .monospacedDigit()
                    if context.state.phase != .today {
                        Text(context.state.target, style: .timer)
                            .font(.caption)
                            .monospacedDigit()
                    }
                }
                Spacer(minLength: 0)
            }
            .padding()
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
        if state.phase == .today || state.days == 0 {
            return L10n.todayKicker
        }
        return String(state.days)
    }
}
