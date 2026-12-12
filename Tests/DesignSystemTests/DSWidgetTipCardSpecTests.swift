import XCTest
import SwiftUI
@testable import DesignSystem

final class DSWidgetTipCardSpecTests: XCTestCase {
    private let themes = [
        ThemeConfiguration(brand: .coralCamo, style: .lightRounded),
        ThemeConfiguration(brand: .coralCamo, style: .darkRounded),
    ]

    func testTheCardSitsOnTheHeroSurface() {
        for theme in themes {
            let hero = theme.colors.surface(.hero)
            XCTAssertEqual(DSWidgetTipCard.colors(theme: theme), hero)
            XCTAssertEqual(DSWidgetTipCard.background(theme: theme), hero.background)
        }
    }

    func testTextRolesFollowTheCardScale() {
        let theme = themes[0]
        assertSame(DSWidgetTipCard.eyebrowStyle(theme: theme), theme.typography.caption)
        assertSame(DSWidgetTipCard.headlineStyle(.compact, theme: theme), theme.typography.bodyBold)
        assertSame(DSWidgetTipCard.headlineStyle(.regular, theme: theme), theme.typography.h5)
        assertSame(DSWidgetTipCard.headlineStyle(.expanded, theme: theme), theme.typography.h4)
        assertSame(DSWidgetTipCard.detailStyle(theme: theme), theme.typography.body)
        assertSame(DSWidgetTipCard.footnoteStyle(theme: theme), theme.typography.captionRegular)
    }

    func testEachDensityShowsMoreText() {
        XCTAssertEqual(DSWidgetTipCard.detailLineLimit(.compact), 0)
        XCTAssertEqual(DSWidgetTipCard.detailLineLimit(.regular), 5)
        XCTAssertNil(DSWidgetTipCard.detailLineLimit(.expanded))
        XCTAssertFalse(DSWidgetTipCard.showsExample(.compact))
        XCTAssertFalse(DSWidgetTipCard.showsExample(.regular))
        XCTAssertTrue(DSWidgetTipCard.showsExample(.expanded))
    }

    func testSpacingComesFromTokens() {
        let theme = themes[0]
        XCTAssertEqual(DSWidgetTipCard.padding(.compact, theme: theme), theme.spacing.md)
        XCTAssertEqual(DSWidgetTipCard.padding(.regular, theme: theme), theme.spacing.lg)
        XCTAssertEqual(DSWidgetTipCard.padding(.expanded, theme: theme), theme.spacing.xl)
        XCTAssertEqual(DSWidgetTipCard.gap(theme: theme), theme.spacing.xs)
    }

    private func assertSame(_ a: TypographyStyle, _ b: TypographyStyle, line: UInt = #line) {
        XCTAssertEqual(a.size, b.size, line: line)
        XCTAssertEqual(a.weight, b.weight, line: line)
        XCTAssertEqual(a.lineHeight, b.lineHeight, line: line)
    }
}
