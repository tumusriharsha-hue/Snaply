import SwiftUI

struct OnboardingView: View {
    let onGetStarted: () -> Void

    var body: some View {
        ZStack {
            SnaplyColors.primaryBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: SnaplySpacing.xl) {
                    Spacer(minLength: 18)

                    Image("SnaplyLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 76, height: 76)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .shadow(color: SnaplyColors.accent.opacity(0.16), radius: 14, y: 7)
                        .accessibilityLabel("Snaply logo")

                    VStack(spacing: SnaplySpacing.sm) {
                        Text("Find any screenshot\nin seconds.")
                            .font(SnaplyTypography.hero)
                            .foregroundStyle(SnaplyColors.primaryText)
                            .multilineTextAlignment(.center)

                        Text("Snaply uses on-device AI to automatically organize, tag, and make your screenshots searchable.")
                            .font(SnaplyTypography.body)
                            .foregroundStyle(SnaplyColors.secondaryText)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 330)
                    }

                    OnboardingSearchPreview()
                        .frame(maxWidth: 330)
                        .padding(.vertical, SnaplySpacing.md)

                    VStack(spacing: SnaplySpacing.sm) {
                        PrimaryButton(title: "Get Started", action: onGetStarted)
                        Label("Everything stays on your device.", systemImage: "lock")
                            .font(SnaplyTypography.caption)
                            .foregroundStyle(SnaplyColors.secondaryText)
                        Text("Privacy by design.")
                            .font(.system(size: 10, design: .rounded))
                            .foregroundStyle(SnaplyColors.secondaryText)
                    }
                }
                .padding(.horizontal, SnaplySpacing.lg)
                .padding(.bottom, SnaplySpacing.lg)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
        }
    }
}

private struct OnboardingSearchPreview: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous)
                .fill(SnaplyColors.cardBackground)
                .shadow(color: SnaplyTheme.cardShadowColor, radius: 16, y: 6)

            VStack(spacing: SnaplySpacing.sm) {
                HStack {
                    Image(systemName: "magnifyingglass")
                    Capsule().fill(SnaplyColors.border).frame(width: 110, height: 6)
                    Spacer()
                }
                .foregroundStyle(SnaplyColors.secondaryText)
                .padding(.horizontal, SnaplySpacing.sm)
                .frame(height: 38)
                .background(SnaplyColors.primaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                HStack {
                    FilterChip(title: "Receipts", isSelected: true)
                    FilterChip(title: "Inspiration")
                    Spacer()
                }

                HStack(spacing: SnaplySpacing.xs) {
                    previewTile(symbol: "receipt")
                    previewTile(symbol: "globe.americas")
                }
            }
            .padding(SnaplySpacing.md)
        }
        .frame(height: 190)
        .rotationEffect(.degrees(-1))
    }

    private func previewTile(symbol: String) -> some View {
        RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous)
            .fill(SnaplyColors.primaryBackground)
            .overlay {
                Image(systemName: symbol)
                    .font(.title2)
                    .foregroundStyle(SnaplyColors.accent.opacity(0.55))
            }
            .frame(maxWidth: .infinity, minHeight: 75)
    }
}
