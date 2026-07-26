import SwiftUI

struct PhotoPermissionEducationView: View {
    let requestAccess: () async -> Void
    let notNow: () -> Void
    @State private var isRequesting = false

    var body: some View {
        VStack(spacing: SnaplySpacing.lg) {
            Image(systemName: "photo.on.rectangle.angled").font(.system(size: 42)).foregroundStyle(SnaplyColors.primary)
            Text("Organize screenshots on your device").font(SnaplyTypography.pageTitle).multilineTextAlignment(.center)
            Text("Snaply needs Photos access to show screenshots you choose to manage. Your screenshots stay in your Photos library—this version does not upload or analyze their contents.")
                .font(SnaplyTypography.body).foregroundStyle(SnaplyColors.secondaryText).multilineTextAlignment(.center)
            PrimaryButton(title: isRequesting ? "Requesting Access…" : "Allow Screenshot Access") {
                guard !isRequesting else { return }; isRequesting = true
                Task { await requestAccess(); isRequesting = false }
            }
            .disabled(isRequesting)
            Button("Not Now", action: notNow).font(SnaplyTypography.label).foregroundStyle(SnaplyColors.primary)
        }
        .padding(SnaplySpacing.xl).presentationDetents([.medium]).presentationDragIndicator(.visible)
    }
}

struct PermissionRequiredState: View {
    @Environment(PhotoLibraryService.self) private var library
    let title: String
    let message: String
    var body: some View {
        VStack(spacing: SnaplySpacing.sm) {
            EmptyStateView(symbol: "photo.badge.exclamationmark", title: title, message: message)
            if library.authorizationState == .denied {
                SecondaryButton(title: "Open Settings", symbol: "gear") { SafeExternalURL.openAppSettings() }
            } else if library.authorizationState == .notDetermined {
                SecondaryButton(title: "Allow Screenshot Access") { Task { await library.requestAccess() } }
            }
        }.padding(.horizontal, SnaplySpacing.md)
    }
}

struct LimitedAccessBanner: View {
    @Environment(PhotoLibraryService.self) private var library
    var body: some View {
        HStack(spacing: SnaplySpacing.sm) {
            Image(systemName: "photo.badge.plus")
            Text("Snaply can view selected photos only.").font(SnaplyTypography.caption)
            Spacer()
            Button("Manage Access") {
                SafeExternalURL.openAppSettings()
            }.font(SnaplyTypography.label)
        }
        .padding(SnaplySpacing.sm).background(SnaplyColors.primaryLight).clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
    }
}
