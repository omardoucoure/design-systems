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

    struct Phase: Equatable {
        let from: Int
        let to: Int
        let travel: Double
    }

    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let nodes: [Node]
    private let edges: [LocalizedStringKey?]

    public init(_ nodes: [Node], edges: [LocalizedStringKey?] = []) {
        self.nodes = nodes
        self.edges = edges
    }

    static let stepSeconds = 1.8
    static let dwell = 0.4

    static func unitPoint(_ index: Int, of count: Int) -> CGPoint {
        let angle = -Double.pi / 2 + 2 * Double.pi * Double(index) / Double(count)
        return CGPoint(x: squash(cos(angle)), y: sin(angle))
    }

    static func squash(_ value: Double) -> Double {
        guard abs(value) > 0.001 else { return 0 }
        return (value < 0 ? -1 : 1) * min(1, abs(value) * 2)
    }

    static func phase(_ progress: Double, count: Int) -> Phase {
        let scaled = progress * Double(count)
        let step = Int(scaled)
        let travel = max(0, (scaled - Double(step) - dwell) / (1 - dwell))
        return Phase(from: step % count, to: (step + 1) % count, travel: travel)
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
                TimelineView(.animation) { context in
                    let lap = Self.stepSeconds * Double(nodes.count)
                    let progress = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: lap) / lap
                    diagram(centers, nodeWidth: width, phase: Self.phase(progress, count: nodes.count))
                }
            } else {
                diagram(centers, nodeWidth: width, phase: nil)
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

    private func diagram(_ centers: [CGPoint], nodeWidth: CGFloat, phase: Phase?) -> some View {
        let page = theme.colors.surface(.page)
        return ZStack(alignment: .topLeading) {
            wire(centers).stroke(page.dim, lineWidth: theme.borders.widthMd)
            arrows(centers).fill(page.dim)
            if let phase {
                Circle()
                    .fill(theme.colors.accentOnSurface)
                    .frame(width: theme.spacing.sm, height: theme.spacing.sm)
                    .position(point(centers, phase))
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
                node(nodes[index], active: phase?.from == index)
                    .frame(width: nodeWidth)
                    .position(centers[index])
            }
        }
    }

    private func node(_ node: Node, active: Bool) -> some View {
        let card = theme.colors.surface(.card)
        let shape = RoundedRectangle(cornerRadius: theme.radius.xl, style: .continuous)
        return VStack(spacing: theme.spacing.xxs) {
            Text(node.title)
                .typographyStyle(theme.typography.largeSemiBold)
                .foregroundStyle(card.text)
            if let detail = node.detail {
                Text(detail)
                    .typographyStyle(theme.typography.largeRegular)
                    .foregroundStyle(card.supporting)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(Self.nodePadding(theme: theme))
        .background(card.background, in: shape)
        .overlay(shape.strokeBorder(theme.colors.accentOnSurface, lineWidth: theme.borders.widthMd).opacity(active ? 1 : 0))
        .animation(.easeOut(duration: Self.stepSeconds * Self.dwell / 2), value: active)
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

    private func point(_ centers: [CGPoint], _ phase: Phase) -> CGPoint {
        let from = centers[phase.from], to = centers[phase.to]
        return CGPoint(x: from.x + (to.x - from.x) * phase.travel, y: from.y + (to.y - from.y) * phase.travel)
    }
}
