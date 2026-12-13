import XCTest
import SwiftUI
@testable import DesignSystem

final class DSLoopDiagramSpecTests: XCTestCase {
    func testThreeNodesSitOnATriangleWithTheBottomOnesAtTheCorners() {
        XCTAssertEqual(DSLoopDiagram.unitPoint(0, of: 3).x, 0, accuracy: 0.001)
        XCTAssertEqual(DSLoopDiagram.unitPoint(0, of: 3).y, -1, accuracy: 0.001)
        XCTAssertEqual(DSLoopDiagram.unitPoint(1, of: 3).x, 1, accuracy: 0.001)
        XCTAssertEqual(DSLoopDiagram.unitPoint(2, of: 3).x, -1, accuracy: 0.001)
    }

    func testFourNodesSitOnADiamond() {
        let points = (0..<4).map { DSLoopDiagram.unitPoint($0, of: 4) }
        XCTAssertEqual(points.map { $0.x.rounded() }, [0, 1, 0, -1])
        XCTAssertEqual(points.map { $0.y.rounded() }, [-1, 0, 1, 0])
    }

    func testTheDotRestsOnANodeThenTravelsToTheNext() {
        XCTAssertEqual(DSLoopDiagram.phase(0, count: 3), .init(from: 0, to: 1, travel: 0))
        XCTAssertEqual(DSLoopDiagram.phase(0.1, count: 3).travel, 0)
        XCTAssertEqual(DSLoopDiagram.phase(0.99, count: 3).from, 2)
        XCTAssertEqual(DSLoopDiagram.phase(0.99, count: 3).to, 0)
        XCTAssertGreaterThan(DSLoopDiagram.phase(0.99, count: 3).travel, 0.9)
    }

    func testTwoNodesNeverOverlapOnANarrowScreen() {
        let theme = ThemeConfiguration(brand: .coralCamo, style: .darkRounded)
        let width: CGFloat = 343
        XCTAssertLessThanOrEqual(DSLoopDiagram.nodeWidth(for: width, theme: theme) * 2 + theme.spacing.md, width)
    }

    func testANodeHasTheCardPadding() {
        let theme = ThemeConfiguration(brand: .coralCamo, style: .darkRounded)
        XCTAssertEqual(DSLoopDiagram.nodePadding(theme: theme), theme.spacing.xl)
    }

    func testTheLoopIsStillUnderReduceMotion() {
        XCTAssertTrue(DSLoopDiagram.animates(reduceMotion: false))
        XCTAssertFalse(DSLoopDiagram.animates(reduceMotion: true))
    }
}
