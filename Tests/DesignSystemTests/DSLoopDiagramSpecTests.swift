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

    func testEachNodeFillsLikeAnAtlasCardThenTheBubbleTravelsAtTheAtlasSpeed() {
        let hops = [1.0, 2.2, 1.0]
        XCTAssertEqual(DSLoopDiagram.frame(at: 0.9, hops: hops), .init(run: 0, fill: 0.5, done: 0))
        let moving = DSLoopDiagram.frame(at: 2.3, hops: hops)
        XCTAssertEqual(moving.hop, 0)
        XCTAssertEqual(moving.done, 1)
        XCTAssertEqual(moving.travel, 0.5, accuracy: 0.001)
        XCTAssertEqual(DSLoopDiagram.frame(at: 10.1, hops: hops), .init(done: 3))
        XCTAssertEqual(DSLoopDiagram.frame(at: DSLoopDiagram.lap(hops) + 0.9, hops: hops).run, 0)
        XCTAssertEqual(DSLoopDiagram.Atlas.hopSeconds(100), 1)
        XCTAssertEqual(DSLoopDiagram.Atlas.hopSeconds(500), 2.2)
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
