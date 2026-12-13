import SwiftUI

public struct DSResultMark: View {
    public enum Result: Sendable, CaseIterable {
        case correct
        case wrong
    }

    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    private let result: Result

    public init(_ result: Result) {
        self.result = result
    }

    static let startScale: CGFloat = 0.4
    static let startRotation: Double = -45
    static let pop = Animation.spring(response: 0.45, dampingFraction: 0.55)

    static func fill(_ result: Result, theme: ThemeConfiguration) -> Color {
        switch result {
        case .correct: return theme.colors.success
        case .wrong: return theme.colors.error
        }
    }

    static func icon(_ result: Result) -> DSIcon {
        switch result {
        case .correct: return .check
        case .wrong: return .xmark
        }
    }

    static func glyphColor(theme: ThemeConfiguration) -> Color { theme.colors.textNeutral05 }
    static func diameter(theme: ThemeConfiguration) -> CGFloat { theme.spacing.xxxxl }
    static func glyphSize(theme: ThemeConfiguration) -> CGFloat { theme.spacing.xl }
    static func animates(reduceMotion: Bool) -> Bool { !reduceMotion }

    public var body: some View {
        let visible = shown || !Self.animates(reduceMotion: reduceMotion)
        ZStack {
            Circle()
                .fill(Self.fill(result, theme: theme))
                .scaleEffect(visible ? 1 : Self.startScale)
            DSIconImage(Self.icon(result), size: Self.glyphSize(theme: theme), color: Self.glyphColor(theme: theme))
                .scaleEffect(visible ? 1 : Self.startScale)
                .rotationEffect(.degrees(visible ? 0 : Self.startRotation))
                .opacity(visible ? 1 : 0)
        }
        .frame(width: Self.diameter(theme: theme), height: Self.diameter(theme: theme))
        .opacity(visible ? 1 : 0)
        .onAppear {
            guard Self.animates(reduceMotion: reduceMotion) else { return }
            withAnimation(Self.pop) { shown = true }
        }
        .accessibilityHidden(true)
    }
}
