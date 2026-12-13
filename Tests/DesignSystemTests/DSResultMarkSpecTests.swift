import XCTest
import SwiftUI
@testable import DesignSystem

final class DSResultMarkSpecTests: XCTestCase {
    private let themes = [
        ThemeConfiguration(brand: .coralCamo, style: .lightRounded),
        ThemeConfiguration(brand: .coralCamo, style: .darkRounded),
    ]

    func testACorrectAnswerIsAGreenCheck() {
        for theme in themes {
            XCTAssertEqual(DSResultMark.fill(.correct, theme: theme), theme.colors.success)
        }
        XCTAssertEqual(DSResultMark.icon(.correct), .check)
    }

    func testAWrongAnswerIsARedCross() {
        for theme in themes {
            XCTAssertEqual(DSResultMark.fill(.wrong, theme: theme), theme.colors.error)
        }
        XCTAssertEqual(DSResultMark.icon(.wrong), .xmark)
    }

    func testTheGlyphSitsInLightTextOnTheFill() {
        for theme in themes {
            XCTAssertEqual(DSResultMark.glyphColor(theme: theme), theme.colors.textNeutral05)
        }
    }

    func testSizesComeFromSpacingTokens() {
        let theme = themes[0]
        XCTAssertEqual(DSResultMark.diameter(theme: theme), theme.spacing.xxxxl)
        XCTAssertEqual(DSResultMark.glyphSize(theme: theme), theme.spacing.xl)
    }

    func testTheMarkPopsInUnlessReduceMotionIsOn() {
        XCTAssertTrue(DSResultMark.animates(reduceMotion: false))
        XCTAssertFalse(DSResultMark.animates(reduceMotion: true))
        XCTAssertLessThan(DSResultMark.startScale, 1)
    }
}
