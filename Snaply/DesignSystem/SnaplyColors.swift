import SwiftUI
import UIKit

enum SnaplyColors {
    // Brand
    static let primary = adaptive(light: 0x246BFD, dark: 0x5B8CFF)
    static let primaryPressed = adaptive(light: 0x1557D6, dark: 0x3F73E6)
    static let primaryLight = adaptive(light: 0xE7EFFF, dark: 0x172B5B)
    static let secondary = adaptive(light: 0x6366F1, dark: 0x9092FF)
    static let secondaryPressed = adaptive(light: 0x4F46C8, dark: 0x7375E8)
    static let secondaryLight = adaptive(light: 0xEEF0FF, dark: 0x29295F)
    static let tertiary = adaptive(light: 0xCB4C00, dark: 0xFF9A61)
    static let tertiaryPressed = adaptive(light: 0x9F3B00, dark: 0xE7834D)
    static let tertiaryLight = adaptive(light: 0xFFF0E7, dark: 0x572F18)
    static let destructive = adaptive(light: 0xD92D20, dark: 0xFF6B62)
    static let destructiveLight = adaptive(light: 0xFDECEA, dark: 0x572522)

    // Surfaces and text
    static let primaryBackground = adaptive(light: 0xF2F2F7, dark: 0x101114)
    static let cardBackground = adaptive(light: 0xFFFFFF, dark: 0x1C1C1E)
    static let elevatedSurface = adaptive(light: 0xFFFFFF, dark: 0x25262A)
    static let secondarySurface = adaptive(light: 0xE9E9EE, dark: 0x2C2C2E)
    static let primaryText = adaptive(light: 0x1C1C1E, dark: 0xF5F5F7)
    static let secondaryText = adaptive(light: 0x62646E, dark: 0xA7A8B1)
    static let disabledText = adaptive(light: 0x92939B, dark: 0x70717A)
    static let border = adaptive(light: 0xD8D8DE, dark: 0x3B3C42)
    static let divider = adaptive(light: 0xE3E3E8, dark: 0x313238)
    static let viewerBackground = Color.black
    static let viewerText = Color.white
    static let viewerControl = viewerText.opacity(0.16)
    static let onBrand = Color.white

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
