import SwiftUI

enum SnaplyColors {
    static let primaryBackground = Color(hex: 0xF9F9FE)
    static let cardBackground = Color.white
    static let primaryText = Color(hex: 0x1A1C1F)
    static let secondaryText = Color(hex: 0x737687)
    static let accent = Color(hex: 0x0052D6)
    static let accentBright = Color(hex: 0x246BFD)
    static let accentSoft = Color(hex: 0xDBE1FF)
    static let border = Color(hex: 0xE2E2E7)
    static let divider = Color(hex: 0xE8E8ED)
    static let destructive = Color(hex: 0xBA1A1A)
    static let success = Color(hex: 0x2F7D32)

    static let peach = Color(hex: 0xFFE1D6)
    static let sky = Color(hex: 0xDDEAFF)
    static let lilac = Color(hex: 0xE1E0FF)
    static let pink = Color(hex: 0xFFE0EA)
    static let blueSoft = Color(hex: 0xD9E4FF)
    static let mint = Color(hex: 0xDDF3E6)
    static let yellow = Color(hex: 0xFFF0C8)

    static let appGradient = LinearGradient(
        colors: [Color(hex: 0x16A4FF), Color(hex: 0x714BEE)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
