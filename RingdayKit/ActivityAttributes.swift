#if os(iOS)
import ActivityKit
import Foundation

public struct CountdownActivityAttributes: ActivityAttributes {
    public struct ContentState: Encodable, Hashable, Sendable {
        public var days: Int
        public var hours: Int
        public var minutes: Int
        public var phaseRaw: String
        public var target: Date
        public var name: String
        /// Set for a count-up milestone. Empty keeps the countdown headline.
        public var headlineText: String = ""

        public init(days: Int, hours: Int, minutes: Int = 0, phaseRaw: String, target: Date, name: String, headlineText: String = "") {
            self.days = days
            self.hours = hours
            self.minutes = minutes
            self.phaseRaw = phaseRaw
            self.target = target
            self.name = name
            self.headlineText = headlineText
        }

        public var phase: CountdownPhase { CountdownPhase(rawValue: phaseRaw) ?? .upcoming }
    }

    public var eventID: UUID
    public var symbolRaw: String
    public var paletteID: String

    public init(eventID: UUID, symbolRaw: String, paletteID: String) {
        self.eventID = eventID
        self.symbolRaw = symbolRaw
        self.paletteID = paletteID
    }
}

extension CountdownActivityAttributes.ContentState: Decodable {
    /// Activities started before 0.5.0 omit `headlineText`.
    public init(from decoder: Decoder) throws {
        let box = try Legacy(from: decoder)
        self.init(
            days: box.days,
            hours: box.hours,
            minutes: box.minutes ?? 0,
            phaseRaw: box.phaseRaw,
            target: box.target,
            name: box.name,
            headlineText: box.headlineText ?? ""
        )
    }

    private struct Legacy: Decodable {
        var days: Int
        var hours: Int
        var minutes: Int?
        var phaseRaw: String
        var target: Date
        var name: String
        var headlineText: String?
    }
}
#endif
