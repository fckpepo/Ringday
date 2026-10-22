import Foundation
import SwiftUI

/// sRGB color. Components are 0...1, which is the space WCAG uses for contrast.
public struct BrandColor: Equatable, Sendable {
    public var red: Double
    public var green: Double
    public var blue: Double

    public init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    public init(hex: UInt32) {
        red = Double((hex >> 16) & 0xFF) / 255
        green = Double((hex >> 8) & 0xFF) / 255
        blue = Double(hex & 0xFF) / 255
    }

    public init(hexString: String) {
        var value = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") { value.removeFirst() }
        var number: UInt64 = 0
        Scanner(string: value).scanHexInt64(&number)
        self.init(hex: UInt32(number & 0xFFFFFF))
    }

    public var color: Color {
        Color(.sRGB, red: red, green: green, blue: blue, opacity: 1)
    }

    public var hex: String {
        String(format: "%02X%02X%02X", byte(red), byte(green), byte(blue))
    }

    /// WCAG 2 contrast ratio. 1 is identical; 21 is black on white.
    public func contrastRatio(against other: BrandColor) -> Double {
        let lighter = max(relativeLuminance, other.relativeLuminance)
        let darker = min(relativeLuminance, other.relativeLuminance)
        return (lighter + 0.05) / (darker + 0.05)
    }

    public var relativeLuminance: Double {
        func channel(_ value: Double) -> Double {
            value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * channel(red) + 0.7152 * channel(green) + 0.0722 * channel(blue)
    }

    private func byte(_ channel: Double) -> Int {
        Int((min(1, max(0, channel)) * 255).rounded())
    }
}

/// Colors taken from `Resources/Ringday.icon`. Fills and text use the variants that clear WCAG AA.
public enum Brand {
    /// Icon arc, light. #FF6154, sRGB (1, 0.38, 0.33). About 2.96:1 on white, so not a text color.
    public static let coral = BrandColor(hex: 0xFF6154)
    /// Icon arc, dark. #FF7366, sRGB (1, 0.45, 0.40).
    public static let lightCoral = BrandColor(hex: 0xFF7366)
    /// Icon fill. #1F73E6, sRGB (0.12, 0.45, 0.90).
    public static let blue = BrandColor(hex: 0x1F73E6)
    /// #1A3366.
    public static let navy = BrandColor(hex: 0x1A3366)
    /// Icon dark fill. #12335C, sRGB (0.07, 0.20, 0.36).
    public static let deepNavy = BrandColor(hex: 0x12335C)
    /// Icon cyan. #59CCF2. About 1.85:1 on white, so not a text fill.
    public static let cyan = BrandColor(hex: 0x59CCF2)
    /// #EAF0FA.
    public static let pale = BrandColor(hex: 0xEAF0FA)
    public static let white = BrandColor(red: 1, green: 1, blue: 1)
    /// Dark surface used when checking coral text.
    public static let darkBackground = BrandColor(red: 0.07, green: 0.07, blue: 0.09)

    /// Coral darkened until white text and text on pale both clear 4.5:1. #B9463D.
    public static let coralFill = BrandColor(hex: 0xB9463D)
    /// Body and UI text on white and pale.
    public static let coralOnLight = coralFill
    /// Darker coral gradient stop. #983A32.
    public static let coralDepth = BrandColor(hex: 0x983A32)
    /// Body text on dark and navy. The icon's light coral.
    public static let coralOnDark = lightCoral
    /// Cyan darkened until white body text clears 4.5:1. #377E96.
    public static let cyanFill = BrandColor(hex: 0x377E96)
    /// Darker cyan gradient stop. #2A5F71.
    public static let cyanDepth = BrandColor(hex: 0x2A5F71)
}
