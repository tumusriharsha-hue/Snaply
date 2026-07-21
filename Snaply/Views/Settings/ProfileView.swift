import SwiftUI

struct ProfileView: View {
    @Environment(AppState.self) private var appState
    @State private var informationMessage: String?

    var body: some View {
        ZStack {
            SnaplyColors.primaryBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: SnaplySpacing.lg) {
                    HStack {
                        Text("Profile")
                            .font(SnaplyTypography.pageTitle)
                        Spacer()
                    }

                    VStack(spacing: SnaplySpacing.sm) {
                        Image("SnaplyLogo")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 88, height: 88)
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        Text("Your Snaply Library")
                            .font(SnaplyTypography.sectionHeading)
                        Text("2,438 organized screenshots")
                            .font(SnaplyTypography.body)
                            .foregroundStyle(SnaplyColors.secondaryText)
                    }
                    .padding(.vertical, SnaplySpacing.lg)

                    HStack(spacing: SnaplySpacing.sm) {
                        ProfileStat(value: "9", label: "Categories")
                        ProfileStat(value: "142 MB", label: "Ready to clean")
                        ProfileStat(value: "100%", label: "On device")
                    }

                    VStack(spacing: 0) {
                        ProfileRow(symbol: "gearshape", title: "Settings & Privacy") {
                            appState.open(.settings)
                        }
                        Divider().padding(.leading, 52)
                        ProfileRow(symbol: "questionmark.circle", title: "Help & Feedback") {
                            informationMessage = "Help and feedback will open the local support center."
                        }
                        Divider().padding(.leading, 52)
                        ProfileRow(symbol: "info.circle", title: "About Snaply") {
                            informationMessage = "Snaply organizes screenshots privately with on-device intelligence."
                        }
                    }
                    .background(SnaplyColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous))
                }
                .padding(SnaplySpacing.md)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .alert("Snaply", isPresented: Binding(
            get: { informationMessage != nil },
            set: { if !$0 { informationMessage = nil } }
        )) {
            Button("Done", role: .cancel) { informationMessage = nil }
        } message: {
            Text(informationMessage ?? "")
        }
    }
}

private struct ProfileStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(SnaplyColors.accent)
            Text(label)
                .font(.system(size: 10, design: .rounded))
                .foregroundStyle(SnaplyColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 78)
        .background(SnaplyColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
    }
}

private struct ProfileRow: View {
    let symbol: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: SnaplySpacing.sm) {
                Image(systemName: symbol)
                    .foregroundStyle(SnaplyColors.accent)
                    .frame(width: 32)
                Text(title)
                    .font(SnaplyTypography.body)
                    .foregroundStyle(SnaplyColors.primaryText)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(SnaplyColors.secondaryText)
            }
            .padding(SnaplySpacing.sm)
            .frame(minHeight: 54)
        }
        .buttonStyle(.plain)
    }
}
