import XCTest
import RingdayKit

final class BrandContrastTests: XCTestCase {
    private let bodyAA = 4.5
    private let largeAA = 3.0

    func testIconColorsMatchTheAppIcon() {
        XCTAssertEqual(Brand.coral.hex, "FF6154")
        XCTAssertEqual(Brand.lightCoral.hex, "FF7366")
        XCTAssertEqual(Brand.blue.hex, "1F73E6")
        XCTAssertEqual(Brand.navy.hex, "1A3366")
        XCTAssertEqual(Brand.deepNavy.hex, "12335C")
        XCTAssertEqual(Brand.cyan.hex, "59CCF2")
        XCTAssertEqual(Brand.pale.hex, "EAF0FA")
        XCTAssertEqual(Brand.coral.red, 1, accuracy: 0.01)
        XCTAssertEqual(Brand.coral.green, 0.38, accuracy: 0.01)
        XCTAssertEqual(Brand.coral.blue, 0.33, accuracy: 0.01)
        XCTAssertEqual(Brand.blue.red, 0.12, accuracy: 0.01)
        XCTAssertEqual(Brand.blue.green, 0.45, accuracy: 0.01)
        XCTAssertEqual(Brand.blue.blue, 0.90, accuracy: 0.01)
        XCTAssertEqual(Brand.deepNavy.red, 0.07, accuracy: 0.01)
        XCTAssertEqual(Brand.deepNavy.green, 0.20, accuracy: 0.01)
        XCTAssertEqual(Brand.deepNavy.blue, 0.36, accuracy: 0.01)
    }

    func testWhiteOnCoralAndBlueMeetsBodyAA() {
        XCTAssertGreaterThanOrEqual(contrast(Brand.white, Brand.coralFill), bodyAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.white, Brand.coralDepth), bodyAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.white, Brand.blue), bodyAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.white, Brand.navy), bodyAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.white, Brand.coralFill), largeAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.white, Brand.blue), largeAA)
        XCTAssertLessThan(contrast(Brand.white, Brand.coral), bodyAA)
    }

    func testCoralTextOnLightAndDarkMeetsBodyAA() {
        XCTAssertGreaterThanOrEqual(contrast(Brand.coralOnLight, Brand.white), bodyAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.coralOnLight, Brand.pale), bodyAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.coralOnDark, Brand.darkBackground), bodyAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.coralOnDark, Brand.navy), bodyAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.coralOnDark, Brand.deepNavy), bodyAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.coralOnLight, Brand.white), largeAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.coralOnDark, Brand.darkBackground), largeAA)
    }

    func testEverySelectablePaletteFillMeetsBodyAAWithItsForeground() {
        for palette in EventPalette.all {
            for hex in [palette.hex, palette.secondaryHex] {
                let ratio = contrast(Brand.white, BrandColor(hexString: hex))
                XCTAssertGreaterThanOrEqual(ratio, bodyAA, "\(palette.id) \(hex) \(ratio)")
            }
        }
    }

    func testPaletteFillsForCoralAndBlueClearWhiteText() {
        let coral = EventPalette.named(EventPalette.defaultID)
        let blue = EventPalette.named("lagoon")
        for palette in [coral, blue] {
            XCTAssertGreaterThanOrEqual(contrast(Brand.white, BrandColor(hexString: palette.hex)), bodyAA)
            XCTAssertGreaterThanOrEqual(contrast(Brand.white, BrandColor(hexString: palette.secondaryHex)), bodyAA)
        }
        XCTAssertEqual(coral.hex, Brand.coralFill.hex)
        XCTAssertEqual(blue.hex, Brand.blue.hex)
    }

    func testRetiredGreenSwatchesResolveToIconTones() {
        XCTAssertEqual(EventPalette.named("forest").id, "navy")
        XCTAssertEqual(EventPalette.named("aurora").id, "cyan")
        XCTAssertEqual(EventPalette.named("forest").hex, Brand.navy.hex)
        XCTAssertEqual(EventPalette.named("aurora").hex, Brand.cyanFill.hex)
        XCTAssertFalse(EventPalette.all.map(\.id).contains("forest"))
        XCTAssertFalse(EventPalette.all.map(\.id).contains("aurora"))
        XCTAssertEqual(EventDraft().paletteID, "coral")
        XCTAssertEqual(CountdownFaceModel.placeholder().paletteID, "coral")
        XCTAssertEqual(CountdownFaceModel.countUpSample().paletteID, "coral")
    }

    func testEarnedBadgeFillStaysOnAccessibleColors() {
        let countUp = "countup.AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE.day.1"
        let countdown = "countdown.AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE.remaining.0"
        XCTAssertEqual(AchievementBadge.fill(for: countUp).hex, Brand.coralFill.hex)
        XCTAssertEqual(AchievementBadge.fill(for: countdown).hex, Brand.blue.hex)
        XCTAssertEqual(AchievementBadge.fill(for: "general.streak7").hex, Brand.blue.hex)
        XCTAssertNotEqual(AchievementBadge.fill(for: countUp).hex, Brand.lightCoral.hex)
        XCTAssertGreaterThanOrEqual(contrast(Brand.white, AchievementBadge.fill(for: countUp)), bodyAA)
        XCTAssertGreaterThanOrEqual(contrast(Brand.white, AchievementBadge.fill(for: countdown)), bodyAA)
    }

    func testNoSelectableSwatchIsGreen() {
        XCTAssertTrue(isGreenish(BrandColor(hex: 0x2F9F6B)))
        XCTAssertTrue(isGreenish(BrandColor(hex: 0x1FA7A0)))
        let colors = EventPalette.all.flatMap { [BrandColor(hexString: $0.hex), BrandColor(hexString: $0.secondaryHex)] }
            + [Brand.coral, Brand.lightCoral, Brand.coralFill, Brand.coralDepth, Brand.blue, Brand.navy, Brand.deepNavy, Brand.cyan, Brand.cyanFill, Brand.cyanDepth]
        for color in colors {
            XCTAssertFalse(isGreenish(color), color.hex)
        }
    }

    private func contrast(_ a: BrandColor, _ b: BrandColor) -> Double {
        func luminance(_ color: BrandColor) -> Double {
            func channel(_ value: Double) -> Double {
                value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * channel(color.red) + 0.7152 * channel(color.green) + 0.0722 * channel(color.blue)
        }
        let lighter = max(luminance(a), luminance(b))
        let darker = min(luminance(a), luminance(b))
        return (lighter + 0.05) / (darker + 0.05)
    }

    /// Hue 70°...178° at noticeable saturation: green through teal.
    private func isGreenish(_ color: BrandColor) -> Bool {
        let maxChannel = max(color.red, color.green, color.blue)
        let minChannel = min(color.red, color.green, color.blue)
        let delta = maxChannel - minChannel
        guard delta > 0, maxChannel > 0 else { return false }
        let saturation = delta / maxChannel
        guard saturation > 0.18 else { return false }
        let hue: Double
        if maxChannel == color.red {
            var sector = (color.green - color.blue) / delta
            sector = sector.truncatingRemainder(dividingBy: 6)
            if sector < 0 { sector += 6 }
            hue = sector * 60
        } else if maxChannel == color.green {
            hue = ((color.blue - color.red) / delta + 2) * 60
        } else {
            hue = ((color.red - color.green) / delta + 4) * 60
        }
        return hue >= 70 && hue <= 178
    }
}
