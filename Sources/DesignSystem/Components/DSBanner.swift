import SwiftUI

extension ThemeConfiguration {
    public var inkOnStatusTint: Color {
        isDark ? colors.textNeutral05 : colors.textNeutral9
    }
}

enum DSBannerStyle {
    static func messageTypography(_ typography: TypographyTokens) -> TypographyStyle {
        typography.bodyRegular
    }

    static func messageColor(_ severity: DSAlertSeverity, theme: ThemeConfiguration) -> Color {
        severity == .neutral ? theme.colors.textNeutral8 : theme.inkOnStatusTint
    }
}

// MARK: - DSBanner

/// A floating banner/toast notification with severity-colored background.
///
/// Position (top/bottom) is controlled by the parent's ZStack layout.
///
/// Usage (modifier-based):
/// ```swift
/// DSBanner(severity: .info) {
///     // optional leading content (icon chip, badge, etc.)
/// }
/// .title("Keep going!")
/// .message("Just so you know: You're doing great!")
/// .onDismiss { showBanner = false }
/// ```
public struct DSBanner<LeadingContent: View>: View {
    @Environment(\.theme) private var theme

    // Core params (init)
    private let _severity: DSAlertSeverity
    private let _leadingContent: LeadingContent

    // Modifier params
    private var _title: LocalizedStringKey?
    private var _message: LocalizedStringKey?
    private var _onDismiss: (() -> Void)?

    /// Creates a banner with core parameters. Use modifiers for optional configuration.
    public init(
        severity: DSAlertSeverity,
        @ViewBuilder leading: () -> LeadingContent = { EmptyView() }
    ) {
        self._severity = severity
        self._leadingContent = leading()
    }

    // MARK: - Deprecated Init

    /// Deprecated: Use the modifier-based API instead.
    @available(*, deprecated, message: "Use init(severity:leading:) with .title(), .message(), .onDismiss() modifiers")
    public init(
        title: LocalizedStringKey? = nil,
        message: LocalizedStringKey? = nil,
        severity: DSAlertSeverity,
        @ViewBuilder leading: () -> LeadingContent = { EmptyView() },
        onDismiss: (() -> Void)? = nil
    ) {
        self._severity = severity
        self._leadingContent = leading()
        self._title = title
        self._message = message
        self._onDismiss = onDismiss
    }

    // MARK: - Modifiers

    /// Sets the banner title text.
    public func title(_ title: LocalizedStringKey) -> Self {
        var copy = self
        copy._title = title
        return copy
    }

    /// Sets the banner message text displayed below the title.
    public func message(_ message: LocalizedStringKey) -> Self {
        var copy = self
        copy._message = message
        return copy
    }

    /// Sets the dismiss action. When provided, a close button appears on the trailing side.
    public func onDismiss(_ action: @escaping () -> Void) -> Self {
        var copy = self
        copy._onDismiss = action
        return copy
    }

    // MARK: - Body

    public var body: some View {
        HStack(alignment: .top, spacing: theme.spacing.md) {
            if LeadingContent.self != EmptyView.self {
                _leadingContent
            }

            VStack(alignment: .leading, spacing: theme.spacing.xxs) {
                if let _title {
                    Text(_title)
                        .font(theme.typography.bodySemiBold.font)
                        .tracking(theme.typography.bodySemiBold.tracking)
                        .foregroundStyle(_severity.accent(from: theme.colors))
                }

                if let _message {
                    let messageStyle = DSBannerStyle.messageTypography(theme.typography)
                    Text(_message)
                        .font(messageStyle.font)
                        .tracking(messageStyle.tracking)
                        .foregroundStyle(DSBannerStyle.messageColor(_severity, theme: theme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if let _onDismiss {
                Button(action: _onDismiss) {
                    Image(dsIcon: .xmark)
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(theme.colors.textNeutral8)
                }
                .buttonStyle(.plain)
                .padding(.vertical, theme.spacing.xxs)
            }
        }
        .padding(theme.spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(_severity.tintBackground(from: theme.colors))
        .clipShape(RoundedRectangle(cornerRadius: theme.radius.xl))
    }
}
