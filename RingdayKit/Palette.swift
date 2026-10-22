import SwiftUI

public struct EventPalette: Identifiable, Equatable, Sendable {
    public var id: String
    public var hex: String
    public var secondaryHex: String

    public var color: Color { Color(hex: hex) }
    public var secondary: Color { Color(hex: secondaryHex) }

    public var gradient: LinearGradient {
        LinearGradient(colors: [color, secondary], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    public static let defaultID = "coral"

    public static let all: [EventPalette] = [
        EventPalette(id: "coral", hex: Brand.coralFill.hex, secondaryHex: Brand.coralDepth.hex),
        EventPalette(id: "lagoon", hex: Brand.blue.hex, secondaryHex: Brand.navy.hex),
        EventPalette(id: "cyan", hex: Brand.cyanFill.hex, secondaryHex: Brand.cyanDepth.hex),
        EventPalette(id: "navy", hex: Brand.navy.hex, secondaryHex: Brand.deepNavy.hex),
        // Darkened until white text clears WCAG AA 4.5:1 on both stops.
        EventPalette(id: "sunset", hex: "CF4837", secondaryHex: "C73E6A"),
        EventPalette(id: "bloom", hex: "D03E73", secondaryHex: "C73478"),
        EventPalette(id: "amber", hex: "A06C00", secondaryHex: "C75216"),
        EventPalette(id: "violet", hex: "7C5CBF", secondaryHex: "4C348A"),
        EventPalette(id: "ink", hex: "3D405B", secondaryHex: "1F2233")
    ]

    /// Retired teal (`aurora`) and green (`forest`) swatches map to icon tones.
    public static func canonicalID(_ id: String) -> String {
        switch id {
        case "aurora": "cyan"
        case "forest": "navy"
        default: id
        }
    }

    public static func named(_ id: String) -> EventPalette {
        let resolved = canonicalID(id)
        return all.first { $0.id == resolved } ?? all[0]
    }
}

public enum EventSymbol: Equatable, Sendable {
    case emoji(String)
    case system(String)

    public var storage: String {
        switch self {
        case .emoji(let value): "emoji:\(value)"
        case .system(let value): "sf:\(value)"
        }
    }

    public init(storage: String) {
        if storage.hasPrefix("emoji:") {
            self = .emoji(String(storage.dropFirst(6)))
        } else if storage.hasPrefix("sf:") {
            self = .system(String(storage.dropFirst(3)))
        } else if storage.isEmpty {
            self = .emoji("✨")
        } else {
            self = .emoji(storage)
        }
    }

    public static let symbols = [
        "airplane", "gift.fill", "birthday.cake.fill", "star.fill", "heart.fill",
        "house.fill", "car.fill", "tram.fill", "sailboat.fill", "figure.run",
        "book.fill", "graduationcap.fill", "briefcase.fill", "stethoscope", "leaf.fill",
        "sun.max.fill", "moon.stars.fill", "camera.fill", "music.note", "fork.knife",
        "cup.and.saucer.fill", "gamecontroller.fill", "ticket.fill", "mappin.and.ellipse",
        "calendar", "bell.fill", "sparkles", "pawprint.fill", "globe", "flag.fill"
    ]

    public static let emojis = ["✈️", "🎄", "🎂", "🎆", "❤️", "🏠", "🎓", "🏖️", "💍", "🎯", "📚", "🧳"]
}

extension Color {
    public init(hex: String) {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") { value.removeFirst() }
        var number: UInt64 = 0
        Scanner(string: value).scanHexInt64(&number)
        let red = Double((number >> 16) & 0xFF) / 255
        let green = Double((number >> 8) & 0xFF) / 255
        let blue = Double(number & 0xFF) / 255
        self.init(red: red, green: green, blue: blue)
    }
}

public extension CountdownTheme {
    var fontDesign: Font.Design {
        switch self {
        case .system: .rounded
        case .serif: .serif
        case .mono: .monospaced
        }
    }
}
