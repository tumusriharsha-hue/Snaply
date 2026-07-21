import SwiftUI

struct SettingsView: View {
    @State private var onDeviceProcessing = true
    @State private var autoCategorization = true
    @State private var showsExportConfirmation = false
    @State private var informationMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SnaplySpacing.lg) {
                VStack(alignment: .leading, spacing: SnaplySpacing.sm) {
                    Label("Privacy by Design", systemImage: "shield.lefthalf.filled")
                        .font(SnaplyTypography.cardTitle)
                        .foregroundStyle(SnaplyColors.accent)
                    Text("Your screenshots stay on your device. Snaply uses on-device AI processing to organize your library. No images are sent to the cloud without your explicit consent.")
                        .font(SnaplyTypography.body)
                        .foregroundStyle(SnaplyColors.primaryText)
                }
                .padding(SnaplySpacing.md)
                .background(SnaplyColors.primaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous)
                        .stroke(SnaplyColors.border)
                }

                SettingsSection(title: "Access & Permissions") {
                    SettingsRow(symbol: "photo", title: "Screenshot Access", value: "Full Access") {
                        informationMessage = "Snaply currently uses mock library access. Photos authorization will be connected here."
                    }
                    Divider().padding(.leading, 48)
                    SettingsRow(symbol: "bell", title: "Notifications", value: "Important Only") {
                        informationMessage = "Important-only notifications are selected."
                    }
                }

                SettingsSection(title: "AI Preferences") {
                    SettingsToggle(
                        title: "On-Device Processing",
                        subtitle: "Faster, more private OCR",
                        isOn: $onDeviceProcessing
                    )
                    Divider().padding(.leading, 12)
                    SettingsToggle(
                        title: "Auto-Categorization",
                        subtitle: "Automatically tag incoming screenshots",
                        isOn: $autoCategorization
                    )
                }

                SettingsSection(title: "Data Management") {
                    SettingsRow(symbol: "externaldrive", title: "Storage Management", value: "1.2 GB") {
                        informationMessage = "Storage details will reflect the connected Photos library."
                    }
                    Divider().padding(.leading, 48)
                    SettingsRow(symbol: "eye.slash", title: "Hidden Screenshots") {
                        informationMessage = "No screenshots are hidden in the demo library."
                    }
                    Divider().padding(.leading, 48)
                    SettingsRow(symbol: "square.and.arrow.up", title: "Export Data") {
                        showsExportConfirmation = true
                    }
                }
            }
            .padding(SnaplySpacing.md)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
        }
        .background(SnaplyColors.primaryBackground)
        .navigationTitle("Settings & Privacy")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Export prepared", isPresented: $showsExportConfirmation) {
            Button("Done", role: .cancel) {}
        } message: {
            Text("A local export would be created here when the Photos integration is connected.")
        }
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

private struct SettingsToggle: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(SnaplyTypography.body)
                Text(subtitle)
                    .font(SnaplyTypography.caption)
                    .foregroundStyle(SnaplyColors.secondaryText)
            }
        }
        .tint(SnaplyColors.accent)
        .padding(.horizontal, SnaplySpacing.sm)
        .frame(minHeight: 66)
    }
}
