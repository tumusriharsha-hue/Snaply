import SwiftUI

struct SettingsView: View {
    @State private var informationMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SnaplySpacing.lg) {
                SettingsSection(title: "Settings") {
                    SettingsRow(symbol: "photo", title: "Photo Permission", value: "Full Access") { informationMessage = "Manage access in iOS Settings." }
                    Divider().padding(.leading, 48)
                    SettingsRow(symbol: "circle.lefthalf.filled", title: "Theme", value: "System") { informationMessage = "Snaply follows your system appearance." }
                    Divider().padding(.leading, 48)
                    SettingsRow(symbol: "hand.raised", title: "Privacy") { informationMessage = "Screenshots are processed on your device." }
                    Divider().padding(.leading, 48)
                    SettingsRow(symbol: "externaldrive", title: "Storage", value: "1.2 GB") { informationMessage = "142 MB is recoverable from duplicates." }
                    Divider().padding(.leading, 48)
                    SettingsRow(symbol: "trash", title: "Trash") { informationMessage = "Deleted screenshots remain in Photos Recently Deleted." }
                    Divider().padding(.leading, 48)
                    SettingsRow(symbol: "info.circle", title: "About", value: "Snaply MVP") { informationMessage = "Snaply helps you find and organize screenshots." }
                }
            }
            .padding(SnaplySpacing.md)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
        }
        .background(SnaplyColors.primaryBackground)
        .navigationTitle("Settings & Privacy")
        .navigationBarTitleDisplayMode(.inline)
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

private struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SnaplySpacing.xs) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(SnaplyColors.secondaryText)
                .padding(.leading, 4)
            VStack(spacing: 0) { content }
                .background(SnaplyColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous))
                .shadow(color: SnaplyTheme.cardShadowColor, radius: 7, y: 2)
        }
    }
}

private struct SettingsRow: View {
    let symbol: String
    let title: String
    var value: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: SnaplySpacing.sm) {
                Image(systemName: symbol)
                    .frame(width: 24)
                    .foregroundStyle(SnaplyColors.primaryText)
                Text(title)
                    .font(SnaplyTypography.body)
                    .foregroundStyle(SnaplyColors.primaryText)
                Spacer()
                if let value {
                    Text(value)
                        .font(SnaplyTypography.caption)
                        .foregroundStyle(SnaplyColors.secondaryText)
                }
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(SnaplyColors.secondaryText.opacity(0.6))
            }
            .padding(.horizontal, SnaplySpacing.sm)
            .frame(minHeight: 56)
        }
        .buttonStyle(.plain)
    }
}
