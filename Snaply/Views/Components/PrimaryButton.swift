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
            .frame(maxWidth: .infinity)
            .frame(height: SnaplyTheme.buttonHeight)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
        }
        .buttonStyle(PrimaryButtonStyle())
        .shadow(color: SnaplyColors.primary.opacity(0.16), radius: 6, y: 3)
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
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
        }
        .buttonStyle(SecondaryButtonStyle())
    }
}
