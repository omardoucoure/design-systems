import SwiftUI

public struct DSAtlasCard: Identifiable {
    public let id: String
    public let title: LocalizedStringKey
    public let subtitle: LocalizedStringKey?
    public let detail: LocalizedStringKey

    public init(id: String, title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil, detail: LocalizedStringKey) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.detail = detail
    }
}

public struct DSAtlasPanel: Identifiable {
    public let id: String
    public let title: LocalizedStringKey?
    public let cards: [DSAtlasCard]

    public init(id: String, title: LocalizedStringKey?, cards: [DSAtlasCard]) {
        self.id = id
        self.title = title
        self.cards = cards
    }
}

public struct DSAtlasStep {
    public let cardID: String
    public let live: [LocalizedStringKey]
    public let summary: LocalizedStringKey?

    public init(cardID: String, live: [LocalizedStringKey] = [], summary: LocalizedStringKey? = nil) {
        self.cardID = cardID
        self.live = live
        self.summary = summary
    }
}

extension DSAtlasBoard {
    public enum Metrics {
        private static let spacing = SpacingTokens.shared
        private static let typography = TypographyTokens.shared

        public static let boardPadding = spacing.lg
        public static let panelGap = spacing.xl
        public static let panelPadding = spacing.md
        public static let headingSpace = spacing.sm
        public static let cardGap = spacing.lg
        public static let cardPadding = spacing.sm
        public static let bubbleSize = spacing.sm
        public static let arrowSize = spacing.xs
        public static let headingStyle = typography.smallSemiBold
        public static let titleStyle = typography.label
        public static let lineStyle = typography.smallRegular
        public static let headingHeight = headingStyle.size * headingStyle.lineHeight
        public static let cardHeight = cardPadding * 2
            + titleStyle.size * titleStyle.lineHeight * 2
            + lineStyle.size * lineStyle.lineHeight * 2
            + spacing.xxs
    }

    public struct Timing: Equatable {
        public let work: Double
        public let hop: Double
        public let rest: Double

        public init(work: Double, hop: Double, rest: Double) {
            self.work = work
            self.hop = hop
            self.rest = rest
        }

        public static let standard = Timing(work: 1.8, hop: 0.7, rest: 2.4)

        public func cycle(steps: Int) -> Double {
            guard steps > 0 else { return rest }
            return Double(steps) * work + Double(steps - 1) * hop + rest
        }

        public func frame(at elapsed: Double, steps: Int) -> Frame {
            guard steps > 0 else { return .rest }
            var t = elapsed.truncatingRemainder(dividingBy: cycle(steps: steps))
            for step in 0..<steps {
                if t < work { return .work(step: step, progress: t / work) }
                t -= work
                guard step < steps - 1 else { break }
                if t < hop { return .hop(from: step, progress: t / hop) }
                t -= hop
            }
            return .rest
        }
    }

    public enum Frame: Equatable {
        case work(step: Int, progress: Double)
        case hop(from: Int, progress: Double)
        case rest
    }

    public enum CardStatus: Equatable {
        case idle
        case working(step: Int, progress: Double)
        case done(step: Int)
    }

    public enum State {
        public static func frame(reduceMotion: Bool, elapsed: Double, steps: Int, timing: Timing) -> Frame {
            reduceMotion ? .rest : timing.frame(at: elapsed, steps: steps)
        }

        public static func status(of cardID: String, frame: Frame, steps: [DSAtlasStep]) -> CardStatus {
            let finished: Int
            switch frame {
            case .work(let step, let progress):
                if steps.indices.contains(step), steps[step].cardID == cardID {
                    return .working(step: step, progress: progress)
                }
                finished = step - 1
            case .hop(let from, _):
                finished = from
            case .rest:
                finished = steps.count - 1
            }
            guard finished >= 0 else { return .idle }
            let last = steps[0...min(finished, steps.count - 1)].lastIndex { $0.cardID == cardID }
            return last.map { .done(step: $0) } ?? .idle
        }

        public static func toggle(selected: String?, tapped: String) -> String? {
            selected == tapped ? nil : tapped
        }

        public static func card(_ id: String?, in panels: [DSAtlasPanel]) -> DSAtlasCard? {
            guard let id else { return nil }
            return panels.lazy.flatMap(\.cards).first { $0.id == id }
        }

        public static func liveLineIndex(progress: Double, count: Int) -> Int? {
            guard count > 0 else { return nil }
            return min(Int(progress * Double(count)), count - 1)
        }
    }

    public struct Layout {
        public let width: CGFloat
        public let height: CGFloat
        private let panelFrames: [String: CGRect]
        private let cardFrames: [String: CGRect]
        private let cardPanel: [String: Int]
        private let panelOrder: [CGRect]
        private let edgeCards: [String: (first: Bool, last: Bool)]

        public init(panels: [DSAtlasPanel], width: CGFloat) {
            var panelFrames: [String: CGRect] = [:]
            var cardFrames: [String: CGRect] = [:]
            var cardPanel: [String: Int] = [:]
            var edgeCards: [String: (first: Bool, last: Bool)] = [:]
            var order: [CGRect] = []
            let panelWidth = max(width - Metrics.boardPadding * 2, 0)
            var y = Metrics.boardPadding
            for (index, panel) in panels.enumerated() {
                let heading = panel.title == nil ? 0 : Metrics.headingHeight + Metrics.headingSpace
                let count = CGFloat(max(panel.cards.count, 1))
                let inner = panelWidth - Metrics.panelPadding * 2 - Metrics.cardGap * (count - 1)
                let cardWidth = max(inner / count, 0)
                let cardY = y + Metrics.panelPadding + heading
                for (cardIndex, card) in panel.cards.enumerated() {
                    let x = Metrics.boardPadding + Metrics.panelPadding + CGFloat(cardIndex) * (cardWidth + Metrics.cardGap)
                    cardFrames[card.id] = CGRect(x: x, y: cardY, width: cardWidth, height: Metrics.cardHeight)
                    cardPanel[card.id] = index
                    edgeCards[card.id] = (cardIndex == 0, cardIndex == panel.cards.count - 1)
                }
                let frame = CGRect(x: Metrics.boardPadding, y: y, width: panelWidth,
                                   height: Metrics.panelPadding * 2 + heading + Metrics.cardHeight)
                panelFrames[panel.id] = frame
                order.append(frame)
                y = frame.maxY + Metrics.panelGap
            }
            self.width = width
            self.height = (order.last?.maxY ?? 0) + Metrics.boardPadding
            self.panelFrames = panelFrames
            self.cardFrames = cardFrames
            self.cardPanel = cardPanel
            self.panelOrder = order
            self.edgeCards = edgeCards
        }

        public func panelFrame(_ id: String) -> CGRect? { panelFrames[id] }

        public func cardFrame(_ id: String) -> CGRect? { cardFrames[id] }

        public func route(from source: String, to target: String) -> [CGPoint] {
            guard let a = cardFrames[source], let b = cardFrames[target],
                  let pa = cardPanel[source], let pb = cardPanel[target], source != target else { return [] }
            if pa == pb { return sideBySide(a, b) }
            if pb == pa + 1 { return down(a, b, gapY: gapBelow(pa)) }
            return lane(source: source, a, b, targetPanel: pb)
        }

        private func sideBySide(_ a: CGRect, _ b: CGRect) -> [CGPoint] {
            b.minX >= a.maxX
                ? [CGPoint(x: a.maxX, y: a.midY), CGPoint(x: b.minX, y: b.midY)]
                : [CGPoint(x: a.minX, y: a.midY), CGPoint(x: b.maxX, y: b.midY)]
        }

        private func down(_ a: CGRect, _ b: CGRect, gapY: CGFloat) -> [CGPoint] {
            let points = [CGPoint(x: a.midX, y: a.maxY), CGPoint(x: a.midX, y: gapY),
                          CGPoint(x: b.midX, y: gapY), CGPoint(x: b.midX, y: b.minY)]
            return a.midX == b.midX ? [points[0], points[3]] : points
        }

        private func lane(source: String, _ a: CGRect, _ b: CGRect, targetPanel: Int) -> [CGPoint] {
            let useLeft = edgeCards[source]?.first == true && edgeCards[source]?.last == false
            let laneX = useLeft ? Metrics.boardPadding / 2 : width - Metrics.boardPadding / 2
            let exit = CGPoint(x: useLeft ? a.minX : a.maxX, y: a.midY)
            let entryY = gapAbove(targetPanel)
            return [exit, CGPoint(x: laneX, y: exit.y), CGPoint(x: laneX, y: entryY),
                    CGPoint(x: b.midX, y: entryY), CGPoint(x: b.midX, y: b.minY)]
        }

        private func gapBelow(_ panel: Int) -> CGFloat {
            guard panelOrder.indices.contains(panel + 1) else { return panelOrder[panel].maxY + Metrics.boardPadding / 2 }
            return (panelOrder[panel].maxY + panelOrder[panel + 1].minY) / 2
        }

        private func gapAbove(_ panel: Int) -> CGFloat {
            guard panel > 0 else { return panelOrder[0].minY / 2 }
            return gapBelow(panel - 1)
        }

        public static func point(along path: [CGPoint], at progress: Double) -> CGPoint {
            guard let first = path.first else { return .zero }
            let lengths = zip(path.dropLast(), path.dropFirst()).map { hypot($1.x - $0.x, $1.y - $0.y) }
            var remaining = lengths.reduce(0, +) * CGFloat(min(max(progress, 0), 1))
            for (index, length) in lengths.enumerated() {
                if remaining <= length, length > 0 {
                    let t = remaining / length
                    let p = path[index], q = path[index + 1]
                    return CGPoint(x: p.x + (q.x - p.x) * t, y: p.y + (q.y - p.y) * t)
                }
                remaining -= length
            }
            return path.last ?? first
        }
    }
}
