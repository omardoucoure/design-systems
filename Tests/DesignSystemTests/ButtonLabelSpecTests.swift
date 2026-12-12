import XCTest
import SwiftUI
@testable import DesignSystem

final class ButtonLabelSpecTests: XCTestCase {
    private let typography = TypographyTokens.shared

    func testBigLabelIsSixteenSemiBold() {
        for style in DSButtonStyle.allCases {
            XCTAssertEqual(DSButtonLabel.style(size: .big, style: style, typography: typography).size, 16)
        }
    }

    func testMediumFilledLabelIsSixteenSemiBold() {
        for style in [DSButtonStyle.filledA, .filledB, .filledC, .outlined, .outlinedLight, .text] {
            XCTAssertEqual(DSButtonLabel.style(size: .medium, style: style, typography: typography).size, 16)
        }
    }

    func testMediumNeutralLabelIsFourteenSemiBold() {
        for style in [DSButtonStyle.neutral, .neutralLight] {
            XCTAssertEqual(DSButtonLabel.style(size: .medium, style: style, typography: typography).size, 14)
        }
    }

    func testSmallLabelIsFourteenSemiBold() {
        XCTAssertEqual(DSButtonLabel.style(size: .small, style: .filledA, typography: typography).size, 14)
    }
}
