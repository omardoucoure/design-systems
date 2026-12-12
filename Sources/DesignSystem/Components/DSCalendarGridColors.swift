import SwiftUI

public enum DSCalendarGridColors {
    public static func weekday(surface: DSSurfaceColors) -> Color { surface.dim }

    public static func day(highlighted: Bool, inRange: Bool, surface: DSSurfaceColors, colors: ColorTokens) -> Color {
        if highlighted { return colors.surface(.accent).text }
        if inRange { return colors.surface(.inset).text }
        return surface.text
    }
}
