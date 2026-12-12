import SwiftUI

public struct DSWidgetTipCard: View {
    public enum Density: Sendable, CaseIterable {
        case compact
        case regular
        case expanded
    }

    @Environment(\.theme) private var theme

    private let eyebrow: String
    private let headline: String
    private let detail: String
    private var _example: String?
    private var _footnote: String?
    private var _position: String?
    private var _density: Density = .regular

    public init(eyebrow: String, headline: String, detail: String) {
        self.eyebrow = eyebrow
        self.headline = headline
        self.detail = detail
    }

    public func example(_ value: String?) -> Self {
        var copy = self
        copy._example = value
        return copy
    }

    public func footnote(_ value: String?) -> Self {
        var copy = self
        copy._footnote = value
        return copy
    }

    public func position(_ value: String?) -> Self {
        var copy = self
        copy._position = value
        return copy
    }

    public func density(_ value: Density) -> Self {
        var copy = self
        copy._density = value
        return copy
    }

    public var body: some View {
        let colors = Self.colors(theme: theme)
        VStack(alignment: .leading, spacing: Self.gap(theme: theme)) {
            HStack(alignment: .firstTextBaseline, spacing: Self.gap(theme: theme)) {
                Text(verbatim: eyebrow)
                    .typographyStyle(Self.eyebrowStyle(theme: theme))
                    .foregroundStyle(colors.supporting)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if let _position {
                    Text(verbatim: _position)
                        .typographyStyle(Self.footnoteStyle(theme: theme))
                        .monospacedDigit()
                        .foregroundStyle(colors.dim)
                }
            }
            Text(verbatim: headline)
                .typographyStyle(Self.headlineStyle(_density, theme: theme))
                .foregroundStyle(colors.text)
                .fixedSize(horizontal: false, vertical: true)
            if Self.detailLineLimit(_density) != 0 {
                Text(verbatim: detail)
                    .typographyStyle(Self.detailStyle(theme: theme))
                    .foregroundStyle(colors.text)
                    .lineLimit(Self.detailLineLimit(_density))
            }
            if Self.showsExample(_density), let _example {
                Text(verbatim: _example)
                    .typographyStyle(Self.footnoteStyle(theme: theme))
                    .foregroundStyle(colors.supporting)
            }
            if let _footnote {
                Spacer(minLength: 0)
                Text(verbatim: _footnote)
                    .typographyStyle(Self.footnoteStyle(theme: theme))
                    .foregroundStyle(colors.dim)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(Self.padding(_density, theme: theme))
    }

    public static func colors(theme: ThemeConfiguration) -> DSSurfaceColors {
        theme.colors.surface(.hero)
    }

    public static func background(theme: ThemeConfiguration) -> Color {
        colors(theme: theme).background
    }

    public static func eyebrowStyle(theme: ThemeConfiguration) -> TypographyStyle {
        theme.typography.caption
    }

    public static func headlineStyle(_ density: Density, theme: ThemeConfiguration) -> TypographyStyle {
        switch density {
        case .compact: theme.typography.bodyBold
        case .regular: theme.typography.h5
        case .expanded: theme.typography.h4
        }
    }

    public static func detailStyle(theme: ThemeConfiguration) -> TypographyStyle {
        theme.typography.body
    }

    public static func footnoteStyle(theme: ThemeConfiguration) -> TypographyStyle {
        theme.typography.captionRegular
    }

    public static func detailLineLimit(_ density: Density) -> Int? {
        switch density {
        case .compact: 0
        case .regular: 5
        case .expanded: nil
        }
    }

    public static func showsExample(_ density: Density) -> Bool {
        density == .expanded
    }

    public static func padding(_ density: Density, theme: ThemeConfiguration) -> CGFloat {
        switch density {
        case .compact: theme.spacing.md
        case .regular: theme.spacing.lg
        case .expanded: theme.spacing.xl
        }
    }

    public static func gap(theme: ThemeConfiguration) -> CGFloat {
        theme.spacing.xs
    }
}
