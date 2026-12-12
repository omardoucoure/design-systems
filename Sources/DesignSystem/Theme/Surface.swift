import SwiftUI

public enum DSSurface: CaseIterable, Sendable {
    case page
    case card
    case inset
    case hero
    case heroStrong
    case accent

    public static func matching(_ background: Color, in colors: ColorTokens) -> DSSurface {
        allCases.first { colors.surface($0).background == background } ?? .card
    }
}

public struct DSSurfaceColors: Equatable, Sendable {
    public let background: Color
    public let text: Color
    public let supporting: Color
    public let dim: Color
}

public extension ColorTokens {
    func surface(_ role: DSSurface) -> DSSurfaceColors {
        switch role {
        case .page: return neutral(surfaceNeutral05)
        case .card: return neutral(surfaceNeutral2)
        case .inset: return neutral(surfaceNeutral3)
        case .hero:
            let faded = textNeutral05.opacity(textOpacity75)
            return DSSurfaceColors(background: surfacePrimary100, text: textNeutral05, supporting: faded, dim: faded)
        case .heroStrong:
            return DSSurfaceColors(background: surfacePrimary120, text: textNeutral05, supporting: textNeutral3, dim: textNeutral3)
        case .accent:
            let faded = textNeutral9.opacity(textOpacity75)
            return DSSurfaceColors(background: surfaceSecondary100, text: textNeutral9, supporting: faded, dim: faded)
        }
    }

    private func neutral(_ background: Color) -> DSSurfaceColors {
        DSSurfaceColors(
            background: background,
            text: textNeutral9,
            supporting: textNeutral8,
            dim: textNeutral9.opacity(textOpacity75)
        )
    }
}

private struct DSSurfaceKey: EnvironmentKey {
    static let defaultValue: DSSurface = .page
}

public extension EnvironmentValues {
    var dsSurface: DSSurface {
        get { self[DSSurfaceKey.self] }
        set { self[DSSurfaceKey.self] = newValue }
    }
}
