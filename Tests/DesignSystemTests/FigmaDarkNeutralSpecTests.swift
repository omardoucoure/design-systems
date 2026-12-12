import XCTest
import SwiftUI
@testable import DesignSystem

final class FigmaDarkNeutralSpecTests: XCTestCase {
    func testDarkCardIsNeutralEightyFiveLikeFigma() {
        for brand in Brand.allCases {
            let tokens = Style.darkRounded.resolveColors(from: brand.primitives)
            XCTAssertEqual(tokens.surfaceNeutral2, brand.primitives.neutrals.n85, brand.rawValue)
        }
    }

    func testDarkInsetIsNeutralEightLikeFigma() {
        for brand in Brand.allCases {
            let tokens = Style.darkRounded.resolveColors(from: brand.primitives)
            XCTAssertEqual(tokens.surfaceNeutral3, brand.primitives.neutrals.n8, brand.rawValue)
        }
    }

    func testDarkFilledAButtonStandsOffTheCard() {
        for brand in Brand.allCases {
            let tokens = Style.darkRounded.resolveColors(from: brand.primitives)
            XCTAssertNotEqual(tokens.surfaceSecondary100, tokens.surfaceNeutral2, brand.rawValue)
        }
    }
}
