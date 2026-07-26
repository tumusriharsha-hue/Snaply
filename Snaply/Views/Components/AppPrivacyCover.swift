import SwiftUI

struct AppPrivacyCover: View {
    var body: some View {
        ZStack {
            SnaplyColors.primaryBackground.ignoresSafeArea()
            VStack(spacing: SnaplySpacing.sm) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(SnaplyColors.primary)
                Text("Snaply")
                    .font(SnaplyTypography.pageTitle)
                Text("Your screenshots are hidden while Snaply is in the background.")
                    .font(SnaplyTypography.body)
                    .foregroundStyle(SnaplyColors.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .padding(SnaplySpacing.xl)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Snaply privacy cover")
    }
}
