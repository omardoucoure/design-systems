import XCTest
import SwiftUI
@testable import DesignSystem

final class SurfaceRoleSpecTests: XCTestCase {
    private let primitives = Brand.coralCamo.primitives
    private var light: ColorTokens { Style.lightRounded.resolveColors(from: primitives) }
    private var dark: ColorTokens { Style.darkRounded.resolveColors(from: primitives) }

    func testNeutralSurfacesTakeNeutralNineText() {
        for colors in [light, dark] {
            for role in [DSSurface.page, .card, .inset] {
                let s = colors.surface(role)
                XCTAssertEqual(s.text, colors.textNeutral9)
                XCTAssertEqual(s.supporting, colors.textNeutral8)
                XCTAssertEqual(s.dim, colors.textNeutral9.opacity(colors.textOpacity75))
            }
        }
    }

    func testNeutralBackgrounds() {
        XCTAssertEqual(light.surface(.page).background, light.surfaceNeutral05)
        XCTAssertEqual(light.surface(.card).background, light.surfaceNeutral2)
        XCTAssertEqual(light.surface(.inset).background, light.surfaceNeutral3)
    }

    func testHeroTakesNeutralZeroFiveTextInBothModes() {
        for colors in [light, dark] {
            let s = colors.surface(.hero)
            XCTAssertEqual(s.background, colors.surfacePrimary100)
            XCTAssertEqual(s.text, colors.textNeutral05)
            XCTAssertEqual(s.supporting, colors.textNeutral05.opacity(colors.textOpacity75))
            XCTAssertEqual(s.dim, colors.textNeutral05.opacity(colors.textOpacity75))
        }
    }

    func testHeroStrongUsesNeutralThreeForDimText() {
        let s = light.surface(.heroStrong)
        XCTAssertEqual(s.background, light.surfacePrimary120)
        XCTAssertEqual(s.text, light.textNeutral05)
        XCTAssertEqual(s.supporting, light.textNeutral3)
        XCTAssertEqual(s.dim, light.textNeutral3)
    }

    func testAccentTakesNeutralNineText() {
        let s = dark.surface(.accent)
        XCTAssertEqual(s.background, dark.surfaceSecondary100)
        XCTAssertEqual(s.text, dark.textNeutral9)
        XCTAssertEqual(s.dim, dark.textNeutral9.opacity(dark.textOpacity75))
    }

    func testSurfaceIsRecognisedFromItsBackgroundColour() {
        for colors in [light, dark] {
            for role in DSSurface.allCases {
                XCTAssertEqual(DSSurface.matching(colors.surface(role).background, in: colors), role)
            }
        }
    }

    func testUnknownBackgroundFallsBackToCard() {
        XCTAssertEqual(DSSurface.matching(light.errorBg, in: light), .card)
    }

    func testStatLabelOnHeroFollowsHeroText() {
        XCTAssertEqual(
            DSStatRowColors.label(foreground: nil, surface: dark.surface(.hero), colors: dark),
            dark.textNeutral05.opacity(dark.textOpacity50)
        )
    }

    func testGaugeDotOnHeroFollowsHeroText() {
        XCTAssertEqual(
            DSSemiCircularGaugeColors.dot(override: nil, surface: light.surface(.hero), colors: light),
            light.textNeutral05.opacity(light.textOpacity50)
        )
    }
}
