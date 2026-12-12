import XCTest
import SwiftUI
@testable import DesignSystem

final class TextAreaSurfaceSpecTests: XCTestCase {
    private let themes = [
        ThemeConfiguration(brand: .coralCamo, style: .lightRounded),
        ThemeConfiguration(brand: .coralCamo, style: .darkRounded),
    ]

    func testAFieldOnACardSitsOnTheInsetSurface() {
        for theme in themes {
            XCTAssertEqual(DSTextArea.background(on: .card, theme: theme), theme.colors.surfaceNeutral3)
        }
    }

    func testAFieldOnThePageSitsOnTheCardSurface() {
        for theme in themes {
            XCTAssertEqual(DSTextArea.background(on: .page, theme: theme), theme.colors.surfaceNeutral2)
        }
    }

    func testAFieldNeverMatchesTheSurfaceBelowIt() {
        for theme in themes {
            for surface in DSSurface.allCases {
                XCTAssertNotEqual(DSTextArea.background(on: surface, theme: theme),
                                  theme.colors.surface(surface).background, "\(surface)")
            }
        }
    }

    func testTypedTextIsFullStrength() {
        for theme in themes {
            XCTAssertEqual(DSTextArea.textColor(theme: theme), theme.colors.textNeutral9)
        }
    }

    func testFieldCornersFollowTheDesignerInputRadius() {
        for theme in themes {
            XCTAssertEqual(DSTextArea.cornerRadius(theme: theme), theme.radius.md)
        }
    }
}
