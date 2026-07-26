import SwiftUI

struct EmptyStateView: View {
    let symbol: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: SnaplySpacing.sm) {
            Image(systemName: symbol)
                .font(.system(size: 38, weight: .medium))
                .foregroundStyle(SnaplyColors.primary)
                .frame(width: 76, height: 76)
                .background(SnaplyColors.primaryLight)
                .clipShape(Circle())
            Text(title)
                .font(SnaplyTypography.sectionHeading)
            Text(message)
                .font(SnaplyTypography.body)
                .foregroundStyle(SnaplyColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(SnaplySpacing.xl)
        .frame(maxWidth: .infinity)
    }
}
