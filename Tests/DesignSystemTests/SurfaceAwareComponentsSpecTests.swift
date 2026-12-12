import XCTest
import SwiftUI
@testable import DesignSystem

final class SurfaceAwareComponentsSpecTests: XCTestCase {
    private let primitives = Brand.coralCamo.primitives
    private var light: ColorTokens { Style.lightRounded.resolveColors(from: primitives) }
    private var dark: ColorTokens { Style.darkRounded.resolveColors(from: primitives) }
    private var hero: DSSurfaceColors { dark.surface(.hero) }
    private var accent: DSSurfaceColors { light.surface(.accent) }

    func testDividerTextFollowsTheSurface() {
        XCTAssertEqual(DSDividerColors.subheader(surface: hero), dark.textNeutral05)
        XCTAssertEqual(DSDividerColors.label(surface: hero), hero.supporting)
        XCTAssertEqual(DSDividerColors.label(surface: light.surface(.page)), light.textNeutral8)
    }

    func testCheckboxTextFollowsTheSurface() {
        XCTAssertEqual(DSCheckboxColors.label(surface: hero), dark.textNeutral05)
        XCTAssertEqual(DSCheckboxColors.description(surface: hero), dark.textNeutral05)
    }

    func testRadioTextFollowsTheSurface() {
        XCTAssertEqual(DSRadioColors.label(surface: hero), dark.textNeutral05)
        XCTAssertEqual(DSRadioColors.description(surface: hero), hero.supporting)
    }

    func testToggleTextFollowsTheSurface() {
        XCTAssertEqual(DSToggleColors.label(surface: hero), dark.textNeutral05)
        XCTAssertEqual(DSToggleColors.description(surface: hero), dark.textNeutral05)
    }

    func testRatingLabelFollowsTheSurface() {
        XCTAssertEqual(DSRatingColors.label(surface: hero), hero.supporting)
    }

    func testValueSliderLabelsFollowTheSurface() {
        XCTAssertEqual(DSValueSliderColors.rangeLabel(surface: hero), hero.supporting)
    }

    func testCheckoutStepLabelFollowsTheSurface() {
        XCTAssertEqual(DSCheckoutStepperColors.label(surface: hero), dark.textNeutral05)
    }

    func testCalendarDayHeadersAreDimOnTheSurface() {
        XCTAssertEqual(DSCalendarGridColors.weekday(surface: hero), hero.dim)
    }

    func testCalendarDayTextFollowsWhatSitsUnderIt() {
        XCTAssertEqual(DSCalendarGridColors.day(highlighted: false, inRange: false, surface: hero, colors: dark), dark.textNeutral05)
        XCTAssertEqual(DSCalendarGridColors.day(highlighted: true, inRange: true, surface: hero, colors: dark), dark.surface(.accent).text)
        XCTAssertEqual(DSCalendarGridColors.day(highlighted: false, inRange: true, surface: hero, colors: dark), dark.surface(.inset).text)
    }

    func testDatePickerPublishesTheCardSurface() {
        XCTAssertEqual(DSDatePickerColors.surface, .card)
        XCTAssertEqual(light.surface(DSDatePickerColors.surface).background, light.surfaceNeutral2)
    }

    func testDonutTextFollowsTheSurface() {
        XCTAssertEqual(DSDonutChartColors.text(surface: hero), dark.textNeutral05)
    }

    func testFeedPostAuthorFollowsTheSurface() {
        XCTAssertEqual(DSFeedPostColors.name(surface: hero), dark.textNeutral05)
        XCTAssertEqual(DSFeedPostColors.time(surface: hero, colors: dark), dark.textNeutral05.opacity(dark.textOpacity50))
    }

    func testHorizontalBarLabelsFollowTheSurface() {
        XCTAssertEqual(DSHorizontalBarChartColors.label(surface: hero), dark.textNeutral05)
    }

    func testListItemPublishesTheCardSurface() {
        XCTAssertEqual(DSListItemColors.surface, .card)
        XCTAssertEqual(light.surface(DSListItemColors.surface).background, light.surfaceNeutral2)
    }

    func testLollipopLabelsFollowTheSurface() {
        XCTAssertEqual(DSLollipopChartColors.label(surface: hero), hero.supporting)
    }

    func testNavigationMenuTextFollowsTheSurface() {
        XCTAssertEqual(DSNavigationMenuColors.title(surface: hero), dark.textNeutral05)
        XCTAssertEqual(DSNavigationMenuColors.subtitle(surface: hero), hero.dim)
    }

    func testNumericPagerFollowsTheSurfaceUnlessActive() {
        XCTAssertEqual(DSNumericPagerColors.page(active: false, surface: hero, colors: dark), dark.textNeutral05)
        XCTAssertEqual(DSNumericPagerColors.page(active: true, surface: accent, colors: light), light.textNeutral05)
        XCTAssertEqual(DSNumericPagerColors.arrow(enabled: true, surface: hero, colors: dark), dark.textNeutral05)
        XCTAssertEqual(DSNumericPagerColors.arrow(enabled: false, surface: hero, colors: dark), dark.textNeutral3)
        XCTAssertEqual(DSNumericPagerColors.ellipsis(surface: hero), hero.supporting)
    }

    func testProductCardTextFollowsTheSurface() {
        XCTAssertEqual(DSProductCardColors.text(surface: hero), dark.textNeutral05)
        XCTAssertEqual(DSProductCardColors.originalPrice(surface: hero), hero.dim)
    }

    func testUnderlinedSegmentsFollowTheSurface() {
        XCTAssertEqual(DSSegmentedPickerColors.underlineLabel(surface: hero), dark.textNeutral05)
    }

    func testStackedBarTimeLabelsFollowTheSurface() {
        XCTAssertEqual(DSStackedBarChartColors.timeLabel(surface: hero), dark.textNeutral05)
    }

    func testTopAppBarTitleFollowsTheSurface() {
        XCTAssertEqual(DSTopAppBarColors.title(surface: hero), dark.textNeutral05)
    }

    func testUserCardTextFollowsTheCardSurface() {
        XCTAssertEqual(DSUserCardColors.surface, .card)
        XCTAssertEqual(DSUserCardColors.text(surface: hero), dark.textNeutral05)
        XCTAssertEqual(DSUserCardColors.statLabel(surface: hero), hero.dim)
    }

    func testWeatherLabelsFollowTheSurface() {
        XCTAssertEqual(DSWeatherChartColors.label(surface: hero), hero.supporting)
    }

    func testCartRowPublishesTheCardSurface() {
        XCTAssertEqual(DSCartRowColors.surface, .card)
        XCTAssertEqual(dark.surface(DSCartRowColors.surface).background, dark.surfaceNeutral2)
    }

    func testSelectableCardPublishesTheCardSurface() {
        XCTAssertEqual(DSSelectableCardColors.surface, .card)
        XCTAssertEqual(dark.surface(DSSelectableCardColors.surface).background, dark.surfaceNeutral2)
    }

    func testStepRailLabelsFollowTheSurface() {
        let theme = ThemeConfiguration(brand: .coralCamo, style: .darkRounded)
        XCTAssertEqual(DSStepRail.State.labelColor(.active, surface: hero, theme: theme), theme.colors.surface(.page).text)
        XCTAssertEqual(DSStepRail.State.labelColor(.done, surface: hero, theme: theme), hero.dim)
        XCTAssertEqual(DSStepRail.State.labelColor(.upcoming, surface: hero, theme: theme), hero.dim)
    }
}

final class TagSurfaceSpecTests: XCTestCase {
    private let dark = ThemeConfiguration(brand: .coralCamo, style: .darkRounded)
    private let light = ThemeConfiguration(brand: .coralCamo, style: .lightRounded)

    func testNeutralTagOnACardUsesTheInsetSurface() {
        for theme in [light, dark] {
            XCTAssertEqual(DSTag.background(for: .neutral, theme: theme, surface: .card), theme.colors.surfaceNeutral3)
        }
    }

    func testNeutralTagNeverMatchesTheSurfaceItSitsOn() {
        for theme in [light, dark] {
            for surface in DSSurface.allCases {
                XCTAssertNotEqual(DSTag.background(for: .neutral, theme: theme, surface: surface), theme.colors.surface(surface).background)
            }
        }
    }

    func testOtherVariantsIgnoreTheSurface() {
        XCTAssertEqual(DSTag.background(for: .info, theme: dark, surface: .card), DSTag.background(for: .info, theme: dark))
    }
}
