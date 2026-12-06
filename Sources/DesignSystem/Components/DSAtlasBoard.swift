import SwiftUI

public struct DSAtlasBoard: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @SwiftUI.State private var start = Date()
    @SwiftUI.State private var selected: String?

    private let panels: [DSAtlasPanel]
    private let steps: [DSAtlasStep]
    private let timing: Timing

    public init(panels: [DSAtlasPanel], steps: [DSAtlasStep], timing: Timing = .standard) {
        self.panels = panels
        self.steps = steps
        self.timing = timing
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            GeometryReader { geo in
                let layout = Layout(panels: panels, width: geo.size.width)
                TimelineView(.animation(paused: reduceMotion)) { context in
                    let frame = State.frame(reduceMotion: reduceMotion,
                                            elapsed: context.date.timeIntervalSince(start),
                                            steps: steps.count, timing: timing)
                    board(layout, frame: frame)
                }
            }
            .frame(height: Layout(panels: panels, width: 0).height)
            if let card = State.card(selected, in: panels) {
                detail(card)
            }
        }
    }

    private func board(_ layout: Layout, frame: Frame) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(panels) { panel in
                panelView(panel, frame: layout.panelFrame(panel.id) ?? .zero)
            }
            wires(layout, frame: frame)
            ForEach(panels.flatMap(\.cards)) { card in
                if let rect = layout.cardFrame(card.id) {
                    cardView(card, status: State.status(of: card.id, frame: frame, steps: steps))
                        .frame(width: rect.width, height: rect.height)
                        .position(x: rect.midX, y: rect.midY)
                        .onTapGesture { selected = State.toggle(selected: selected, tapped: card.id) }
                }
            }
            bubble(layout, frame: frame)
        }
    }

    private func panelView(_ panel: DSAtlasPanel, frame: CGRect) -> some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: theme.radius.xl)
                .fill(theme.colors.surfaceNeutral2)
            if let title = panel.title {
                Text(title)
                    .typographyStyle(Metrics.headingStyle)
                    .textCase(.uppercase)
                    .foregroundStyle(theme.colors.textNeutral6)
                    .lineLimit(1)
                    .padding(Metrics.panelPadding)
            }
        }
        .frame(width: frame.width, height: frame.height)
        .position(x: frame.midX, y: frame.midY)
    }

    private func wires(_ layout: Layout, frame: Frame) -> some View {
        let pairs = zip(steps.dropLast(), steps.dropFirst()).map { ($0.cardID, $1.cardID) }
        let activeHop: Int? = { if case .hop(let from, _) = frame { return from } else { return nil } }()
        let idle = theme.colors.textNeutral6.opacity(theme.opacity.md)
        let active = theme.colors.accentOnSurface
        let line = theme.borders.widthMd
        let dash = [theme.spacing.xxs, theme.spacing.xxs]
        let arrow = Metrics.arrowSize
        return Canvas { context, _ in
            for (index, pair) in pairs.enumerated() {
                let points = layout.route(from: pair.0, to: pair.1)
                guard points.count > 1 else { continue }
                let color = index == activeHop ? active : idle
                var path = Path()
                path.addLines(points)
                context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: line, lineCap: .round, dash: dash))
                context.fill(Self.arrowHead(to: points[points.count - 1], from: points[points.count - 2], size: arrow),
                             with: .color(color))
            }
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func bubble(_ layout: Layout, frame: Frame) -> some View {
        if case .hop(let from, let progress) = frame, steps.indices.contains(from + 1) {
            let path = layout.route(from: steps[from].cardID, to: steps[from + 1].cardID)
            let point = Layout.point(along: path, at: progress)
            Circle()
                .fill(theme.colors.accentOnSurface)
                .frame(width: Metrics.bubbleSize, height: Metrics.bubbleSize)
                .shadow(color: theme.colors.accentOnSurface, radius: theme.spacing.xs)
                .position(point)
                .allowsHitTesting(false)
        }
    }

    private func cardView(_ card: DSAtlasCard, status: CardStatus) -> some View {
        let fill = Self.fillFraction(status)
        let onFill = fill > theme.opacity.md
        return ZStack(alignment: .topLeading) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: theme.radius.lg).fill(theme.colors.surfaceNeutral05)
                    RoundedRectangle(cornerRadius: theme.radius.lg)
                        .fill(theme.colors.accentOnSurface)
                        .frame(width: geo.size.width * fill)
                }
                .clipShape(RoundedRectangle(cornerRadius: theme.radius.lg))
            }
            VStack(alignment: .leading, spacing: theme.spacing.xxs) {
                Text(card.title)
                    .typographyStyle(Metrics.titleStyle)
                    .foregroundStyle(onFill ? theme.colors.onAccentText : theme.colors.textNeutral9)
                    .lineLimit(2)
                if let line = line(card, status: status) {
                    Text(line)
                        .typographyStyle(Metrics.lineStyle)
                        .foregroundStyle(onFill ? theme.colors.onAccentText : theme.colors.textNeutral6)
                        .lineLimit(2)
                }
            }
            .padding(Metrics.cardPadding)
        }
        .overlay(
            RoundedRectangle(cornerRadius: theme.radius.lg)
                .strokeBorder(theme.colors.accentOnSurface, lineWidth: selected == card.id ? theme.borders.widthMd : 0)
        )
        .contentShape(RoundedRectangle(cornerRadius: theme.radius.lg))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func line(_ card: DSAtlasCard, status: CardStatus) -> LocalizedStringKey? {
        switch status {
        case .idle:
            return card.subtitle
        case .working(let step, let progress):
            let live = steps[step].live
            return State.liveLineIndex(progress: progress, count: live.count).map { live[$0] } ?? card.subtitle
        case .done(let step):
            return steps[step].summary ?? card.subtitle
        }
    }

    private func detail(_ card: DSAtlasCard) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(card.title)
                .typographyStyle(Metrics.titleStyle)
                .foregroundStyle(theme.colors.textNeutral9)
            Text(card.detail)
                .typographyStyle(theme.typography.bodyRegular)
                .foregroundStyle(theme.colors.textNeutral8)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Metrics.panelPadding)
        .background(theme.colors.surfaceNeutral2, in: RoundedRectangle(cornerRadius: theme.radius.lg))
        .onTapGesture { selected = nil }
    }

    static func fillFraction(_ status: CardStatus) -> CGFloat {
        switch status {
        case .idle: return 0
        case .working(_, let progress): return CGFloat(progress)
        case .done: return 1
        }
    }

    static func arrowHead(to tip: CGPoint, from previous: CGPoint, size: CGFloat) -> Path {
        let angle = atan2(tip.y - previous.y, tip.x - previous.x)
        let spread = CGFloat.pi / 6
        var path = Path()
        path.move(to: tip)
        path.addLine(to: CGPoint(x: tip.x - size * cos(angle - spread), y: tip.y - size * sin(angle - spread)))
        path.addLine(to: CGPoint(x: tip.x - size * cos(angle + spread), y: tip.y - size * sin(angle + spread)))
        path.closeSubpath()
        return path
    }
}
