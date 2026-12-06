import XCTest
import SwiftUI
@testable import DesignSystem

final class DSAtlasBoardSpecTests: XCTestCase {
    private let spacing = SpacingTokens.shared

    private var panels: [DSAtlasPanel] {
        [
            DSAtlasPanel(id: "analyze", title: "Analyze", cards: [
                DSAtlasCard(id: "traces", title: "Read traces", detail: "d"),
                DSAtlasCard(id: "modes", title: "Name failures", detail: "d")
            ]),
            DSAtlasPanel(id: "measure", title: "Measure", cards: [
                DSAtlasCard(id: "evals", title: "Build evaluators", detail: "d"),
                DSAtlasCard(id: "rates", title: "Rate per failure", detail: "d")
            ]),
            DSAtlasPanel(id: "improve", title: nil, cards: [
                DSAtlasCard(id: "fix", title: "Change", detail: "d"),
                DSAtlasCard(id: "middle", title: "Middle", detail: "d"),
                DSAtlasCard(id: "compare", title: "Compare", detail: "d")
            ])
        ]
    }

    private var steps: [DSAtlasStep] {
        ["traces", "modes", "evals", "rates", "fix", "compare", "traces"].map { DSAtlasStep(cardID: $0) }
    }

    private func layout(width: CGFloat = 600) -> DSAtlasBoard.Layout {
        DSAtlasBoard.Layout(panels: panels, width: width)
    }

    func testMetricsComeFromTheSpacingScale() {
        XCTAssertEqual(DSAtlasBoard.Metrics.boardPadding, spacing.lg)
        XCTAssertEqual(DSAtlasBoard.Metrics.panelGap, spacing.xl)
        XCTAssertEqual(DSAtlasBoard.Metrics.panelPadding, spacing.md)
        XCTAssertEqual(DSAtlasBoard.Metrics.cardGap, spacing.lg)
        XCTAssertEqual(DSAtlasBoard.Metrics.cardPadding, spacing.sm)
        XCTAssertEqual(DSAtlasBoard.Metrics.bubbleSize, spacing.sm)
    }

    func testCardsOfAPanelShareItsWidthEqually() {
        let board = layout()
        let first = board.cardFrame("traces")!
        let second = board.cardFrame("modes")!
        XCTAssertEqual(first.width, second.width, accuracy: 0.01)
        XCTAssertEqual(second.minX - first.maxX, DSAtlasBoard.Metrics.cardGap, accuracy: 0.01)
        let panel = board.panelFrame("analyze")!
        XCTAssertEqual(first.minX - panel.minX, DSAtlasBoard.Metrics.panelPadding, accuracy: 0.01)
        XCTAssertEqual(panel.maxX - second.maxX, DSAtlasBoard.Metrics.panelPadding, accuracy: 0.01)
    }

    func testPanelsStackWithTheGapBetweenThem() {
        let board = layout()
        let analyze = board.panelFrame("analyze")!
        let measure = board.panelFrame("measure")!
        XCTAssertEqual(measure.minY - analyze.maxY, DSAtlasBoard.Metrics.panelGap, accuracy: 0.01)
        XCTAssertEqual(analyze.minX, DSAtlasBoard.Metrics.boardPadding, accuracy: 0.01)
        XCTAssertEqual(board.height, board.panelFrame("improve")!.maxY + DSAtlasBoard.Metrics.boardPadding, accuracy: 0.01)
    }

    func testAPanelWithoutATitleHasNoHeadingSpace() {
        let board = layout()
        let titled = board.cardFrame("traces")!.minY - board.panelFrame("analyze")!.minY
        let bare = board.cardFrame("fix")!.minY - board.panelFrame("improve")!.minY
        XCTAssertEqual(bare, DSAtlasBoard.Metrics.panelPadding, accuracy: 0.01)
        XCTAssertGreaterThan(titled, bare)
    }

    func testNeighboursInAPanelAreLinkedStraightAcrossTheGap() {
        let board = layout()
        let path = board.route(from: "traces", to: "modes")
        let a = board.cardFrame("traces")!, b = board.cardFrame("modes")!
        XCTAssertEqual(path, [CGPoint(x: a.maxX, y: a.midY), CGPoint(x: b.minX, y: b.midY)])
    }

    func testAWireToTheNextPanelRunsOnTheMiddleOfTheGap() {
        let board = layout()
        let path = board.route(from: "modes", to: "evals")
        let a = board.cardFrame("modes")!, b = board.cardFrame("evals")!
        let gapY = (board.panelFrame("analyze")!.maxY + board.panelFrame("measure")!.minY) / 2
        XCTAssertEqual(path.first, CGPoint(x: a.midX, y: a.maxY))
        XCTAssertEqual(path.last, CGPoint(x: b.midX, y: b.minY))
        XCTAssertTrue(path.dropFirst().dropLast().allSatisfy { $0.y == gapY })
    }

    func testAWireGoingBackUpRunsInTheSideLaneOutsideEveryPanel() {
        let board = layout()
        let path = board.route(from: "compare", to: "traces")
        let laneX = board.width - DSAtlasBoard.Metrics.boardPadding / 2
        XCTAssertTrue(path.contains { $0.x == laneX })
        XCTAssertEqual(path.first, CGPoint(x: board.cardFrame("compare")!.maxX, y: board.cardFrame("compare")!.midY))
        let entry = board.cardFrame("traces")!
        XCTAssertEqual(path.last, CGPoint(x: entry.midX, y: entry.minY))
    }

    func testEveryRouteIsOrthogonal() {
        let board = layout()
        let pairs = zip(steps.dropLast(), steps.dropFirst())
        for (a, b) in pairs {
            let path = board.route(from: a.cardID, to: b.cardID)
            XCTAssertGreaterThanOrEqual(path.count, 2)
            for (p, q) in zip(path.dropLast(), path.dropFirst()) {
                XCTAssertTrue(p.x == q.x || p.y == q.y, "\(a.cardID)→\(b.cardID) bends diagonally")
            }
        }
    }

    func testThePointAlongAPathInterpolatesByLength() {
        let path = [CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0), CGPoint(x: 10, y: 10)]
        XCTAssertEqual(DSAtlasBoard.Layout.point(along: path, at: 0), CGPoint(x: 0, y: 0))
        XCTAssertEqual(DSAtlasBoard.Layout.point(along: path, at: 0.25), CGPoint(x: 5, y: 0))
        XCTAssertEqual(DSAtlasBoard.Layout.point(along: path, at: 0.75), CGPoint(x: 10, y: 5))
        XCTAssertEqual(DSAtlasBoard.Layout.point(along: path, at: 1), CGPoint(x: 10, y: 10))
    }

    func testTheTimelineWorksThenHopsThenRestsThenLoops() {
        let timing = DSAtlasBoard.Timing(work: 2, hop: 1, rest: 3)
        XCTAssertEqual(timing.cycle(steps: 3), 2 * 3 + 1 * 2 + 3)
        XCTAssertEqual(timing.frame(at: 1, steps: 3), .work(step: 0, progress: 0.5))
        XCTAssertEqual(timing.frame(at: 2.5, steps: 3), .hop(from: 0, progress: 0.5))
        XCTAssertEqual(timing.frame(at: 4, steps: 3), .work(step: 1, progress: 0.5))
        XCTAssertEqual(timing.frame(at: 9.5, steps: 3), .rest)
        XCTAssertEqual(timing.frame(at: 12, steps: 3), .work(step: 0, progress: 0.5))
    }

    func testACardIsWorkingThenDoneThenIdleOnTheNextLoop() {
        let s = [DSAtlasStep(cardID: "a"), DSAtlasStep(cardID: "b")]
        XCTAssertEqual(DSAtlasBoard.State.status(of: "a", frame: .work(step: 0, progress: 0.3), steps: s), .working(step: 0, progress: 0.3))
        XCTAssertEqual(DSAtlasBoard.State.status(of: "b", frame: .work(step: 0, progress: 0.3), steps: s), .idle)
        XCTAssertEqual(DSAtlasBoard.State.status(of: "a", frame: .hop(from: 0, progress: 0.5), steps: s), .done(step: 0))
        XCTAssertEqual(DSAtlasBoard.State.status(of: "b", frame: .rest, steps: s), .done(step: 1))
    }

    func testARevisitedCardKeepsItsLatestSummary() {
        let s = [DSAtlasStep(cardID: "a"), DSAtlasStep(cardID: "b"), DSAtlasStep(cardID: "a")]
        XCTAssertEqual(DSAtlasBoard.State.status(of: "a", frame: .rest, steps: s), .done(step: 2))
        XCTAssertEqual(DSAtlasBoard.State.status(of: "a", frame: .work(step: 2, progress: 0.1), steps: s), .working(step: 2, progress: 0.1))
    }

    func testLiveLinesAdvanceWithTheWorkProgress() {
        XCTAssertEqual(DSAtlasBoard.State.liveLineIndex(progress: 0, count: 2), 0)
        XCTAssertEqual(DSAtlasBoard.State.liveLineIndex(progress: 0.49, count: 2), 0)
        XCTAssertEqual(DSAtlasBoard.State.liveLineIndex(progress: 0.5, count: 2), 1)
        XCTAssertEqual(DSAtlasBoard.State.liveLineIndex(progress: 1, count: 2), 1)
        XCTAssertNil(DSAtlasBoard.State.liveLineIndex(progress: 0.5, count: 0))
    }

    func testReducedMotionShowsTheFinishedBoard() {
        XCTAssertEqual(DSAtlasBoard.State.frame(reduceMotion: true, elapsed: 0.4, steps: 3, timing: .standard), .rest)
        XCTAssertEqual(DSAtlasBoard.State.frame(reduceMotion: false, elapsed: 0.9, steps: 3, timing: .standard),
                       DSAtlasBoard.Timing.standard.frame(at: 0.9, steps: 3))
    }

    func testTappingACardOpensItsDetailsAndTappingAgainClosesThem() {
        XCTAssertEqual(DSAtlasBoard.State.toggle(selected: nil, tapped: "traces"), "traces")
        XCTAssertNil(DSAtlasBoard.State.toggle(selected: "traces", tapped: "traces"))
        XCTAssertEqual(DSAtlasBoard.State.toggle(selected: "traces", tapped: "modes"), "modes")
    }

    func testTheSelectedCardResolvesItsDetails() {
        XCTAssertEqual(DSAtlasBoard.State.card("modes", in: panels)?.id, "modes")
        XCTAssertNil(DSAtlasBoard.State.card(nil, in: panels))
    }

    func testAnUnknownCardHasNoFrameAndNoRoute() {
        let board = layout()
        XCTAssertNil(board.cardFrame("nope"))
        XCTAssertTrue(board.route(from: "nope", to: "traces").isEmpty)
    }
}
