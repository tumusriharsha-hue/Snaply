import SwiftUI

struct FilterChip: View {
    let title: String
    var symbol: String?
    var isSelected = false
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let symbol { Image(systemName: symbol) }
                Text(title)
            }
            .font(SnaplyTypography.label)
            .foregroundStyle(isSelected ? SnaplyColors.primary : SnaplyColors.primaryText)
            .padding(.horizontal, 11)
            .frame(minHeight: 30)
            .background(isSelected ? SnaplyColors.primaryLight : SnaplyColors.cardBackground)
            .clipShape(Capsule())
            .overlay {
                Capsule().stroke(isSelected ? SnaplyColors.primary.opacity(0.35) : SnaplyColors.border)
            }
        }
        .buttonStyle(.plain)
    }
}
