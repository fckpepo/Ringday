import SwiftUI

public struct UpcomingFace: View {
    public var rows: [CountdownFaceModel]
    public var locked: Bool

    public init(rows: [CountdownFaceModel], locked: Bool) {
        self.rows = rows
        self.locked = locked
    }

    public var body: some View {
        Group {
            if locked {
                VStack(spacing: 8) {
                    Image(systemName: "lock.fill")
                        .font(.title3)
                        .accessibilityHidden(true)
                    Text(L10n.upcomingWidgetLocked)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.7)
                        .lineLimit(3)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("widget.upcoming.locked")
            } else if rows.isEmpty {
                Text(L10n.widgetEmpty)
                    .font(.headline)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.upcomingWidgetName)
                        .font(.headline)
                    ForEach(Array(rows.prefix(3).enumerated()), id: \.offset) { _, row in
                        HStack(spacing: 8) {
                            SymbolBadge(symbolRaw: row.symbolRaw, font: .body)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(row.name)
                                    .font(.subheadline.weight(.semibold))
                                    .lineLimit(1)
                                Text(row.presentation.countLine)
                                    .font(.caption)
                                    .opacity(0.85)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 0)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .foregroundStyle(.white)
                .accessibilityIdentifier("widget.upcoming")
            }
        }
    }
}
