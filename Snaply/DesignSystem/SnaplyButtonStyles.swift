import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(SnaplyColors.onBrand)
            .background(configuration.isPressed ? SnaplyColors.primaryPressed : SnaplyColors.primary)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
            .opacity(isEnabled ? (configuration.isPressed ? 0.92 : 1) : 0.45)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(SnaplyColors.secondary)
            .background(configuration.isPressed ? SnaplyColors.secondaryLight.opacity(0.7) : SnaplyColors.secondaryLight)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous).stroke(SnaplyColors.secondary.opacity(0.2), lineWidth: 1) }
            .opacity(isEnabled ? (configuration.isPressed ? 0.9 : 1) : 0.5)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct OutlinedButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(SnaplyColors.primary)
            .background(configuration.isPressed ? SnaplyColors.primaryLight : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous).stroke(SnaplyColors.primary.opacity(0.7), lineWidth: 1) }
            .opacity(isEnabled ? (configuration.isPressed ? 0.9 : 1) : 0.5)
    }
}

struct DestructiveButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(SnaplyColors.onBrand)
            .background(configuration.isPressed ? SnaplyColors.destructive.opacity(0.82) : SnaplyColors.destructive)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
            .opacity(isEnabled ? (configuration.isPressed ? 0.9 : 1) : 0.45)
    }
}

struct IconCircleButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    let tint: Color
    var fill: Color = SnaplyColors.secondarySurface

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(tint)
            .frame(width: 44, height: 44)
            .background(configuration.isPressed ? fill.opacity(0.7) : fill, in: Circle())
            .overlay { Circle().stroke(SnaplyColors.border.opacity(0.7), lineWidth: 1) }
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .opacity(isEnabled ? 1 : 0.45)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
