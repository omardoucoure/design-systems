import SwiftUI

public enum DSRatingColors {
    public static func label(surface: DSSurfaceColors) -> Color { surface.supporting }
}

public struct DSRating: View {
    @Environment(\.theme) private var theme
    @Environment(\.dsSurface) private var surface

    private let value: Double
    private let total: Int
    private var _label: LocalizedStringKey?

    public init(value: Double, outOf total: Int = 5) {
        self.value = value
        self.total = total
    }

    public func label(_ label: LocalizedStringKey?) -> DSRating {
        var copy = self
        copy._label = label
        return copy
    }

    public var body: some View {
        HStack(spacing: theme.spacing.xxs) {
            HStack(spacing: theme.spacing.xxs) {
                ForEach(0..<total, id: \.self) { index in
                    Image(systemName: "star.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(Double(index) < value ? theme.colors.warning : theme.colors.borderNeutral3)
                }
            }

            if let _label {
                Text(_label)
                    .font(theme.typography.small.font)
                    .tracking(theme.typography.small.tracking)
                    .foregroundStyle(DSRatingColors.label(surface: theme.colors.surface(surface)))
                    .padding(.leading, theme.spacing.xxs)
            }
        }
    }
}
