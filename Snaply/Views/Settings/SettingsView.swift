import SwiftUI
import StoreKit
import UIKit

struct SettingsView: View {
    @Environment(PhotoLibraryService.self) private var library
    @Environment(ScreenshotRepository.self) private var repository
    @State private var document: LegalDocument?
    @State private var showsResetConfirmation = false
    @State private var message: String?
    @AppStorage("didDismissPhotoEducation") private var didDismissPhotoEducation = false
    private let supportEmail: String? = nil

    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: SnaplySpacing.lg) {
            SettingsSection(title: "Photos") {
                SettingsRow(symbol: "photo", title: "Photo Permission", value: library.authorizationState.displayName) { managePhotos() }
            }
            SettingsSection(title: "Legal") {
                SettingsRow(symbol: "hand.raised", title: "Privacy Policy") { document = .privacy }; Divider().padding(.leading, 48)
                SettingsRow(symbol: "doc.text", title: "Terms of Service") { document = .terms }; Divider().padding(.leading, 48)
                SettingsRow(symbol: "shippingbox", title: "Acknowledgments") { document = .licenses }
            }
            SettingsSection(title: "Support") {
                SettingsRow(symbol: "envelope", title: "Contact Support") { contactSupport() }; Divider().padding(.leading, 48)
                SettingsRow(symbol: "square.and.arrow.up", title: "Share Snaply") { shareApp() }; Divider().padding(.leading, 48)
                SettingsRow(symbol: "star", title: "Rate Snaply") { requestReview() }
            }
            SettingsSection(title: "About") {
                SettingsInfoRow(symbol: "info.circle", title: "Version", value: appVersion)
                Divider().padding(.leading, 48)
                SettingsRow(symbol: "trash", title: "Reset local data") { showsResetConfirmation = true }
            }
        }.padding(SnaplySpacing.md).frame(maxWidth: 620).frame(maxWidth: .infinity) }
        .background(SnaplyColors.primaryBackground).navigationTitle("Settings & Privacy").navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $document) { LegalDocumentView(document: $0) }
        .confirmationDialog("Reset Snaply data?", isPresented: $showsResetConfirmation, titleVisibility: .visible) { Button("Reset Local Data", role: .destructive) { resetLocalData() }; Button("Cancel", role: .cancel) {} } message: { Text("This removes only Snaply’s favorites, local collections, and preferences. It does not delete screenshots from Photos.") }
        .alert("Snaply", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) { Button("Done", role: .cancel) {} } message: { Text(message ?? "") }
    }

    private var appVersion: String { let b = Bundle.main; return "\(b.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0") (\(b.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"))" }
    private func managePhotos() { SafeExternalURL.openAppSettings() }
    private func contactSupport() {
        let body = "Snaply version: \(appVersion)\niOS: \(UIDevice.current.systemVersion)\nDevice: \(UIDevice.current.model)\n\nDescribe your issue:"
        guard let url = SafeExternalURL.supportEmailURL(email: supportEmail, subject: "Snaply Support", body: body) else {
            message = "Support email has not been configured for this build."
            return
        }
        UIApplication.shared.open(url)
    }
    private func shareApp() { message = "Sharing will be available once Snaply’s App Store listing is published." }
    private func requestReview() { guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }; AppStore.requestReview(in: scene) }
    private func resetLocalData() {
        repository.resetLocalMetadata()
        library.clearCachedImages()
        didDismissPhotoEducation = false
        message = "Favorites, local collections, image cache, and preferences were reset. Your Photos library was not changed."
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
            Text(title.uppercased()).font(.system(size: 10, weight: .medium, design: .rounded)).foregroundStyle(SnaplyColors.secondaryText).padding(.leading, 4)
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
                Image(systemName: symbol).frame(width: 24).foregroundStyle(SnaplyColors.primaryText)
                Text(title).font(SnaplyTypography.body).foregroundStyle(SnaplyColors.primaryText)
                Spacer()
                if let value { Text(value).font(SnaplyTypography.caption).foregroundStyle(SnaplyColors.secondaryText) }
                Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(SnaplyColors.secondaryText.opacity(0.6))
            }.padding(.horizontal, SnaplySpacing.sm).frame(minHeight: 56)
        }.buttonStyle(.plain)
    }
}

private struct SettingsInfoRow: View {
    let symbol: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: SnaplySpacing.sm) {
            Image(systemName: symbol).frame(width: 24).foregroundStyle(SnaplyColors.primaryText)
            Text(title).font(SnaplyTypography.body).foregroundStyle(SnaplyColors.primaryText)
            Spacer()
            Text(value).font(SnaplyTypography.caption).foregroundStyle(SnaplyColors.secondaryText)
        }.padding(.horizontal, SnaplySpacing.sm).frame(minHeight: 56)
    }
}
