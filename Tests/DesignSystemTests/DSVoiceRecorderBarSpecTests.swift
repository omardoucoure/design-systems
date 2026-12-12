import XCTest
import SwiftUI
@testable import DesignSystem

final class DSVoiceRecorderBarSpecTests: XCTestCase {
    private let themes = [
        ThemeConfiguration(brand: .coralCamo, style: .lightRounded),
        ThemeConfiguration(brand: .coralCamo, style: .darkRounded),
    ]

    func testTheBarTakesThePlaceOfTheFieldWithTheSameFillAndCorners() {
        for theme in themes {
            for surface in DSSurface.allCases {
                XCTAssertEqual(DSVoiceRecorderBar.background(on: surface, theme: theme),
                               DSTextArea.background(on: surface, theme: theme))
            }
            XCTAssertEqual(DSVoiceRecorderBar.cornerRadius(theme: theme), DSTextArea.cornerRadius(theme: theme))
        }
    }

    func testTheTimerReadsMinutesAndSeconds() {
        XCTAssertEqual(DSVoiceRecorderBar.timeLabel(0), "0:00")
        XCTAssertEqual(DSVoiceRecorderBar.timeLabel(7.9), "0:07")
        XCTAssertEqual(DSVoiceRecorderBar.timeLabel(65), "1:05")
    }

    func testTheWaveShowsTheLatestLevelsOnTheRight() {
        let bars = DSVoiceRecorderBar.bars(from: [0.2, 0.9], count: 4)
        XCTAssertEqual(bars.count, 4)
        XCTAssertEqual(bars[2], 0.2, accuracy: 0.001)
        XCTAssertEqual(bars[3], 0.9, accuracy: 0.001)
    }

    func testSilenceStillDrawsAVisibleLine() {
        let bars = DSVoiceRecorderBar.bars(from: [], count: 3)
        XCTAssertEqual(bars, Array(repeating: DSVoiceRecorderBar.silentLevel, count: 3))
        XCTAssertGreaterThan(DSVoiceRecorderBar.silentLevel, 0)
    }

    func testLevelsAreClampedToTheBarHeight() {
        let bars = DSVoiceRecorderBar.bars(from: [-1, 3], count: 2)
        XCTAssertEqual(bars, [DSVoiceRecorderBar.silentLevel, 1])
    }

    func testOnlyTheMostRecentLevelsAreKept() {
        let bars = DSVoiceRecorderBar.bars(from: [0.1, 0.2, 0.3, 0.4], count: 2)
        XCTAssertEqual(bars[0], 0.3, accuracy: 0.001)
        XCTAssertEqual(bars[1], 0.4, accuracy: 0.001)
    }

    func testTheWaveIsDrawnInTheAccentForTheSurface() {
        for theme in themes {
            XCTAssertEqual(DSVoiceRecorderBar.waveColor(theme: theme), theme.colors.accentOnSurface)
        }
    }
}
