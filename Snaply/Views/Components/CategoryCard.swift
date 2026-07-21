import SwiftUI

struct CategoryCard: View {
    let category: ScreenshotCategory
    let count: Int
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: SnaplySpacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(category.color)
                    Image(systemName: category.symbol)
                        .font(.system(size: 23, weight: .medium))
                        .foregroundStyle(SnaplyColors.accent)
                }
                .frame(height: 82)

                Text(category.rawValue)
                    .font(SnaplyTypography.cardTitle)
                    .foregroundStyle(SnaplyColors.primaryText)
                    .lineLimit(1)
                Text("\(count) items")
                    .font(SnaplyTypography.caption)
                    .foregroundStyle(SnaplyColors.secondaryText)
            }
            .padding(SnaplySpacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(SnaplyColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous))
            .shadow(
                color: SnaplyTheme.cardShadowColor,
                radius: SnaplyTheme.cardShadowRadius,
                y: SnaplyTheme.cardShadowY
            )
        }
        .buttonStyle(.plain)
    }
}
