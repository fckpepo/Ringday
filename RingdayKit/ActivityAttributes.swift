#if os(iOS)
import ActivityKit
import Foundation

public struct CountdownActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable, Sendable {
        public var days: Int
        public var hours: Int
        public var minutes: Int
        public var phaseRaw: String
        public var target: Date
        public var name: String

        public init(days: Int, hours: Int, minutes: Int = 0, phaseRaw: String, target: Date, name: String) {
            self.days = days
            self.hours = hours
            self.minutes = minutes
            self.phaseRaw = phaseRaw
            self.target = target
            self.name = name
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
#endif
