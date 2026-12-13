import SwiftUI

public struct DSLoopDiagram: View {
    public struct Node {
        public let title: LocalizedStringKey
        public let detail: LocalizedStringKey?

        public init(_ title: LocalizedStringKey, detail: LocalizedStringKey? = nil) {
            self.title = title
            self.detail = detail
        }
    }

    struct Frame: Equatable {
        var run: Int?
        var fill: Double = 0
        var done = 0
        var hop: Int?
        var travel: Double = 0
    }

    enum Atlas {
        static let dwell = 1.8
        static let hold = 2.4
        static let speed = 100.0
        static let maxHop = 2.2
        static let headRadius = 4.6
        static let trailRadii: [CGFloat] = [3.4, 2.8, 2.2]
        static let trailOpacities: [Double] = [0.45, 0.25, 0.12]
        static let trailStep: CGFloat = 7
        static let glow: CGFloat = 2.4

        static func hopSeconds(_ length: Double) -> Double { min(length / speed, maxHop) }
    }

    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let nodes: [Node]
    private let edges: [LocalizedStringKey?]

    public init(_ nodes: [Node], edges: [LocalizedStringKey?] = []) {
        self.nodes = nodes
        self.edges = edges
    }

    static func unitPoint(_ index: Int, of count: Int) -> CGPoint {
        let angle = -Double.pi / 2 + 2 * Double.pi * Double(index) / Double(count)
        return CGPoint(x: squash(cos(angle)), y: sin(angle))
    }

    static func squash(_ value: Double) -> Double {
        guard abs(value) > 0.001 else { return 0 }
        return (value < 0 ? -1 : 1) * min(1, abs(value) * 2)
    }

    static func lap(_ hops: [Double]) -> Double {
        hops.reduce(0) { $0 + Atlas.dwell + $1 } + Atlas.hold
    }

    static func frame(at time: Double, hops: [Double]) -> Frame {
        var left = time.truncatingRemainder(dividingBy: lap(hops))
        for (index, hop) in hops.enumerated() {
            if left < Atlas.dwell { return Frame(run: index, fill: left / Atlas.dwell, done: index) }
            left -= Atlas.dwell
            if left < hop { return Frame(done: index + 1, hop: index, travel: left / hop) }
            left -= hop
        }
        return Frame(done: hops.count)
    }

    static func height(theme: ThemeConfiguration) -> CGFloat { theme.spacing.xxxxl * 8 }
    static func nodeHeight(theme: ThemeConfiguration) -> CGFloat { theme.spacing.xxxxl * 3 }

    static func nodeWidth(for width: CGFloat, theme: ThemeConfiguration) -> CGFloat {
        min(theme.spacing.xxxxl * 4, (width - theme.spacing.md) / 2)
    }

    static func nodePadding(theme: ThemeConfiguration) -> CGFloat { theme.spacing.xl }
    static func animates(reduceMotion: Bool) -> Bool { !reduceMotion }

    public var body: some View {
        GeometryReader { geo in
            let centers = centers(in: geo.size)
            let width = Self.nodeWidth(for: geo.size.width, theme: theme)
            if Self.animates(reduceMotion: reduceMotion), nodes.count > 1 {
                let hops = centers.indices.map { Atlas.hopSeconds(length(centers, $0)) }
                TimelineView(.animation) { context in
                    diagram(centers, nodeWidth: width,
                            frame: Self.frame(at: context.date.timeIntervalSinceReferenceDate, hops: hops))
                }
            } else {
                diagram(centers, nodeWidth: width, frame: nil)
            }
        }
        .frame(height: Self.height(theme: theme))
        .accessibilityElement(children: .combine)
    }

    private func centers(in size: CGSize) -> [CGPoint] {
        let rx = (size.width - Self.nodeWidth(for: size.width, theme: theme)) / 2
        let ry = (size.height - Self.nodeHeight(theme: theme)) / 2
        return nodes.indices.map { index in
            let unit = Self.unitPoint(index, of: nodes.count)
            return CGPoint(x: size.width / 2 + unit.x * rx, y: size.height / 2 + unit.y * ry)
        }
    }

    private func diagram(_ centers: [CGPoint], nodeWidth: CGFloat, frame: Frame?) -> some View {
        let page = theme.colors.surface(.page)
        return ZStack(alignment: .topLeading) {
            wire(centers).stroke(page.dim, lineWidth: theme.borders.widthMd)
            arrows(centers).fill(page.dim)
            if let frame, let hop = frame.hop {
                bubble(centers, hop: hop, travel: frame.travel)
            }
            ForEach(Array(edges.prefix(centers.count).enumerated()), id: \.offset) { index, label in
                if let label {
                    Text(label)
                        .typographyStyle(theme.typography.largeRegular)
                        .foregroundStyle(page.text)
                        .padding(.horizontal, theme.spacing.xs)
                        .padding(.vertical, theme.spacing.xxs)
                        .background(page.background, in: Capsule())
                        .position(midpoint(centers, index))
                }
            }
            ForEach(nodes.indices, id: \.self) { index in
                node(nodes[index], fill: fill(of: index, in: frame))
                    .frame(width: nodeWidth)
                    .position(centers[index])
            }
        }
    }

    private func fill(of index: Int, in frame: Frame?) -> Double {
        guard let frame else { return 0 }
        if index < frame.done { return 1 }
        return frame.run == index ? frame.fill : 0
    }

    private func node(_ node: Node, fill: Double) -> some View {
        let card = theme.colors.surface(.card)
        let shape = RoundedRectangle(cornerRadius: theme.radius.xl, style: .continuous)
        return ZStack {
            nodeText(node, title: card.text, detail: card.supporting)
                .mask(alignment: .leading) { trailing(fill) }
            nodeText(node, title: theme.colors.onAccentText, detail: theme.colors.onAccentText)
                .mask(alignment: .leading) { leading(fill) }
        }
        .padding(Self.nodePadding(theme: theme))
        .background {
            ZStack {
                shape.fill(card.background)
                theme.colors.accentOnSurface.mask(alignment: .leading) { leading(fill) }
            }
            .clipShape(shape)
        }
    }

    private func leading(_ fraction: Double) -> some View {
        GeometryReader { geo in
            Rectangle().frame(width: geo.size.width * fraction)
        }
    }

    private func trailing(_ fraction: Double) -> some View {
        GeometryReader { geo in
            Rectangle()
                .frame(width: geo.size.width * (1 - fraction))
                .offset(x: geo.size.width * fraction)
        }
    }

    private func nodeText(_ node: Node, title: Color, detail: Color) -> some View {
        VStack(spacing: theme.spacing.xxs) {
            Text(node.title)
                .typographyStyle(theme.typography.largeSemiBold)
                .foregroundStyle(title)
            if let text = node.detail {
                Text(text)
                    .typographyStyle(theme.typography.largeRegular)
                    .foregroundStyle(detail)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    private func bubble(_ centers: [CGPoint], hop: Int, travel: Double) -> some View {
        let color = theme.colors.accentOnSurface
        let distance = length(centers, hop) * travel
        return ZStack(alignment: .topLeading) {
            ForEach(Atlas.trailRadii.indices, id: \.self) { index in
                Circle()
                    .fill(color.opacity(Atlas.trailOpacities[index]))
                    .frame(width: Atlas.trailRadii[index] * 2, height: Atlas.trailRadii[index] * 2)
                    .position(along(centers, hop, distance - Atlas.trailStep * CGFloat(index + 1)))
            }
            Circle()
                .fill(color)
                .frame(width: Atlas.headRadius * 2, height: Atlas.headRadius * 2)
                .shadow(color: color, radius: Atlas.glow)
                .position(along(centers, hop, distance))
        }
    }

    private func length(_ centers: [CGPoint], _ index: Int) -> Double {
        let from = centers[index], to = centers[(index + 1) % centers.count]
        return hypot(to.x - from.x, to.y - from.y)
    }

    private func along(_ centers: [CGPoint], _ index: Int, _ distance: Double) -> CGPoint {
        let from = centers[index], to = centers[(index + 1) % centers.count]
        let total = max(length(centers, index), 1)
        let fraction = min(max(distance / total, 0), 1)
        return CGPoint(x: from.x + (to.x - from.x) * fraction, y: from.y + (to.y - from.y) * fraction)
    }

    private func wire(_ centers: [CGPoint]) -> Path {
        Path { path in
            guard let first = centers.first else { return }
            path.move(to: first)
            centers.dropFirst().forEach { path.addLine(to: $0) }
            path.closeSubpath()
        }
    }

    private func arrows(_ centers: [CGPoint]) -> Path {
        let size = theme.spacing.xs
        return Path { path in
            for index in centers.indices where label(index) == nil {
                let from = centers[index], to = centers[(index + 1) % centers.count]
                let angle = atan2(to.y - from.y, to.x - from.x)
                let tip = midpoint(centers, index)
                func corner(_ turn: Double) -> CGPoint {
                    CGPoint(x: tip.x - size * cos(angle + turn), y: tip.y - size * sin(angle + turn))
                }
                path.move(to: tip)
                path.addLine(to: corner(.pi / 6))
                path.addLine(to: corner(-.pi / 6))
                path.closeSubpath()
            }
        }
    }

    private func label(_ index: Int) -> LocalizedStringKey? {
        index < edges.count ? edges[index] : nil
    }

    private func midpoint(_ centers: [CGPoint], _ index: Int) -> CGPoint {
        let from = centers[index], to = centers[(index + 1) % centers.count]
        return CGPoint(x: (from.x + to.x) / 2, y: (from.y + to.y) / 2)
    }
}
