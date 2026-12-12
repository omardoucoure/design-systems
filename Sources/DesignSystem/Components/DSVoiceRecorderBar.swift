import SwiftUI

public struct DSVoiceRecorderBar: View {
    @Environment(\.theme) private var theme
    @Environment(\.dsSurface) private var surface

    private let levels: [Double]
    private let elapsed: TimeInterval
    private let onCancel: () -> Void
    private let onDone: () -> Void
    private var _cancelLabel: LocalizedStringKey = "Cancel"
    private var _doneLabel: LocalizedStringKey = "Done"

    public static let barCount = 32
    public static let silentLevel = 0.12
    public static let waveAlignment: VerticalAlignment = .center
    public static let cancelIcon: DSIcon = .xmark

    public init(levels: [Double], elapsed: TimeInterval,
                onCancel: @escaping () -> Void, onDone: @escaping () -> Void) {
        self.levels = levels
        self.elapsed = elapsed
        self.onCancel = onCancel
        self.onDone = onDone
    }

    public func cancelLabel(_ value: LocalizedStringKey) -> Self {
        var copy = self
        copy._cancelLabel = value
        return copy
    }

    public func doneLabel(_ value: LocalizedStringKey) -> Self {
        var copy = self
        copy._doneLabel = value
        return copy
    }

    public var body: some View {
        HStack(spacing: theme.spacing.sm) {
            DSSparkline(values: Self.bars(from: levels, count: Self.barCount))
                .barColors(Array(repeating: Self.waveColor(theme: theme), count: Self.barCount))
                .barRadius(theme.radius.xxs)
                .barGap(theme.spacing.xxxs)
                .barAlignment(Self.waveAlignment)
                .frame(height: theme.components.button.smallHeight)
                .animation(.easeOut(duration: 0.12), value: levels)
                .accessibilityHidden(true)
            Text(Self.timeLabel(elapsed))
                .font(theme.typography.label.font.monospacedDigit())
                .tracking(theme.typography.label.tracking)
                .foregroundStyle(theme.colors.textNeutral9)
            DSButton(action: onCancel)
                .icon(Self.cancelIcon)
                .buttonStyle(.outlined)
                .buttonSize(.small)
                .accessibilityLabel(_cancelLabel)
            DSButton(action: onDone)
                .icon(.check)
                .buttonStyle(.filledA)
                .buttonSize(.small)
                .accessibilityLabel(_doneLabel)
        }
        .padding(theme.spacing.md)
        .background(Self.background(on: surface, theme: theme))
        .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius(theme: theme)))
    }

    public static func bars(from levels: [Double], count: Int) -> [Double] {
        let recent = levels.suffix(count).map { max(silentLevel, min(1, $0)) }
        return Array(repeating: silentLevel, count: count - recent.count) + recent
    }

    public static func timeLabel(_ elapsed: TimeInterval) -> String {
        let seconds = max(0, Int(elapsed))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    public static func background(on surface: DSSurface, theme: ThemeConfiguration) -> Color {
        DSTextArea.background(on: surface, theme: theme)
    }

    public static func cornerRadius(theme: ThemeConfiguration) -> CGFloat {
        DSTextArea.cornerRadius(theme: theme)
    }

    public static func waveColor(theme: ThemeConfiguration) -> Color {
        theme.colors.accentOnSurface
    }
}
