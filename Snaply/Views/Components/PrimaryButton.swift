import SwiftUI

struct PrimaryButton: View {
    let title: String
    var symbol: String?
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: SnaplySpacing.xs) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                if let symbol {
                    Image(systemName: symbol)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: SnaplyTheme.buttonHeight)
            .background(SnaplyColors.accentBright)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
            .shadow(color: SnaplyColors.accent.opacity(0.2), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }
}

struct SecondaryButton: View {
    let title: String
    var symbol: String?
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: SnaplySpacing.xs) {
                if let symbol { Image(systemName: symbol) }
                Text(title)
            }
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundStyle(SnaplyColors.accent)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(SnaplyColors.accentSoft.opacity(0.65))
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
