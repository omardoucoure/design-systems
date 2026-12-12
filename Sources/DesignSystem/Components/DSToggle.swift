// figma-node: 85:24435
import SwiftUI

// MARK: - DSToggle

/// A themed toggle switch with optional label and description.
///
/// Usage:
/// ```swift
/// DSToggle(isOn: $darkMode)
///     .label("Dark mode")
///     .description("Enable dark appearance")
/// ```
public struct DSToggle: View {
    @Environment(\.theme) private var theme
    @Environment(\.dsSurface) private var surface

    @Binding private var isOn: Bool
    private var _label: LocalizedStringKey?
    private var _description: LocalizedStringKey?

    // MARK: - Initializers

    /// Minimal init — configure with modifiers.
    public init(isOn: Binding<Bool>) {
        self._isOn = isOn
    }

    /// Legacy init — prefer modifier-based API.
    @available(*, deprecated, message: "Use DSToggle(isOn:) with .label() and .description() modifiers")
    public init(
        isOn: Binding<Bool>,
        label: LocalizedStringKey? = nil,
        description: LocalizedStringKey? = nil
    ) {
        self._isOn = isOn
        self._label = label
        self._description = description
    }

    // MARK: - Modifiers

    public func label(_ label: LocalizedStringKey) -> DSToggle {
        var copy = self
        copy._label = label
        return copy
    }

    public func description(_ description: LocalizedStringKey) -> DSToggle {
        var copy = self
        copy._description = description
        return copy
    }

    // MARK: - Body

    public var body: some View {
        if _label != nil || _description != nil {
            HStack(alignment: .top, spacing: theme.spacing.lg) {
                VStack(alignment: .leading, spacing: 2) {
                    if let _label {
                        Text(_label)
                            .font(theme.typography.bodySemiBold.font)
                            .tracking(theme.typography.bodySemiBold.tracking)
                            .foregroundStyle(DSToggleColors.label(surface: theme.colors.surface(surface)))
                    }

                    if let _description {
                        Text(_description)
                            .font(theme.typography.bodyRegular.font)
                            .tracking(theme.typography.bodyRegular.tracking)
                            .foregroundStyle(DSToggleColors.description(surface: theme.colors.surface(surface)))
                    }
                }

                Spacer(minLength: 0)

                toggleSwitch
            }
        } else {
            toggleSwitch
        }
    }

    private var toggleSwitch: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                isOn.toggle()
            }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(theme.colors.surfacePrimary120.opacity(isOn ? 1.0 : 0.25))
                    .frame(width: theme.spacing.xxl, height: 24)

                Circle()
                    .fill(theme.colors.surfaceNeutral05)
                    .frame(width: 16, height: 16)
                    .padding(theme.spacing.xxs)
            }
        }
        .buttonStyle(.plain)
    }
}

public enum DSToggleColors {
    public static func label(surface: DSSurfaceColors) -> Color { surface.text }
    public static func description(surface: DSSurfaceColors) -> Color { surface.text }
}
