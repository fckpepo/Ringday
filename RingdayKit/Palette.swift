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

    public static let all: [EventPalette] = [
        EventPalette(id: "aurora", hex: "1FA7A0", secondaryHex: "0E6E78"),
        EventPalette(id: "sunset", hex: "FF5A45", secondaryHex: "C73E6A"),
        EventPalette(id: "lagoon", hex: "3A7BFF", secondaryHex: "2146C7"),
        EventPalette(id: "bloom", hex: "FF4D8D", secondaryHex: "C73478"),
        EventPalette(id: "forest", hex: "2F9F6B", secondaryHex: "1E6B4A"),
        EventPalette(id: "amber", hex: "F0A202", secondaryHex: "E05D1A"),
        EventPalette(id: "violet", hex: "7C5CBF", secondaryHex: "4C348A"),
        EventPalette(id: "ink", hex: "3D405B", secondaryHex: "1F2233")
    ]

    public static func named(_ id: String) -> EventPalette {
        all.first { $0.id == id } ?? all[0]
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
