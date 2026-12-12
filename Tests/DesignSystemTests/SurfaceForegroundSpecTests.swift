import XCTest
import SwiftUI
@testable import DesignSystem

final class SurfaceForegroundSpecTests: XCTestCase {
    private let primitives = Brand.coralCamo.primitives
    private var light: ColorTokens { Style.lightRounded.resolveColors(from: primitives) }
    private var dark: ColorTokens { Style.darkRounded.resolveColors(from: primitives) }

    func testStatLabelDefaultsToDimNeutralText() {
        XCTAssertEqual(
            DSStatRowColors.label(foreground: nil, surface: light.surface(.card), colors: light),
            light.textNeutral9.opacity(light.textOpacity50)
        )
    }

    func testStatLabelFollowsTheSurfaceForeground() {
        let onHero = dark.textNeutral05
        XCTAssertEqual(
            DSStatRowColors.label(foreground: onHero, surface: dark.surface(.card), colors: dark),
            onHero.opacity(dark.textOpacity50)
        )
    }

    func testStatDividerFollowsTheSurfaceForeground() {
        let onHero = light.textNeutral05
        XCTAssertEqual(DSStatRowColors.divider(override: nil, foreground: onHero, surface: light.surface(.card)), onHero)
    }

    func testStatDividerOverrideWins() {
        XCTAssertEqual(
            DSStatRowColors.divider(override: light.borderNeutral3, foreground: light.textNeutral05, surface: light.surface(.card)),
            light.borderNeutral3
        )
    }

    func testGaugeDotDefaultsToDimNeutralTextToken() {
        XCTAssertEqual(
            DSSemiCircularGaugeColors.dot(override: nil, surface: dark.surface(.card), colors: dark),
            dark.textNeutral9.opacity(dark.textOpacity50)
        )
    }
}
