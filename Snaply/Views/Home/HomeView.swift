import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var appState
    @Environment(PhotoLibraryService.self) private var library
    @Environment(ScreenshotRepository.self) private var repository
    @Environment(ScreenshotIndexService.self) private var indexer
    @State private var searchText = ""
    private let columns = [GridItem(.flexible(), spacing: SnaplySpacing.xs), GridItem(.flexible(), spacing: SnaplySpacing.xs), GridItem(.flexible(), spacing: SnaplySpacing.xs)]

    var body: some View {
        ZStack {
            SnaplyColors.primaryBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: SnaplySpacing.lg) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Snaply").font(.system(size: 17, weight: .bold, design: .rounded)).foregroundStyle(SnaplyColors.primary)
                        Text("Your screenshots, organized locally").font(SnaplyTypography.pageTitle)
                    }
                    SnaplySearchBar(text: $searchText, placeholder: "Search saved titles or collections") { appState.select(.search) }
                    content
                }
                .padding(.horizontal, SnaplySpacing.md).padding(.bottom, SnaplySpacing.xl)
                .frame(maxWidth: 720).frame(maxWidth: .infinity)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder private var content: some View {
        switch library.authorizationState {
        case .authorized, .limited:
            if case let .indexing(processed, total) = indexer.state { ProgressView(value: Double(processed), total: Double(max(total, 1))) { Text("Indexing screenshots…") } currentValueLabel: { Text("\(processed) of \(total)") }.frame(maxWidth: .infinity).padding(.vertical, 24) }
            else if library.isLoading && repository.records.isEmpty { ProgressView("Indexing screenshots…").frame(maxWidth: .infinity).padding(.vertical, 48) }
            else if let error = library.errorMessage { RetryState(message: error) }
            else if repository.records.isEmpty { EmptyStateView(symbol: "photo.on.rectangle", title: "No screenshots yet", message: "New screenshots from Photos will appear here.") }
            else {
                if library.authorizationState == .limited { LimitedAccessBanner() }
                SectionHeader(title: "Recent Screenshots")
                LazyVGrid(columns: columns, spacing: SnaplySpacing.xs) {
                    ForEach(repository.records) { record in ScreenshotThumbnailCard(record: record) { appState.presentScreenshotGallery(records: repository.records, selected: record) } }
                }
            }
        case .notDetermined: PermissionRequiredState(title: "Screenshot access is not set up", message: "Allow access when you’re ready to see screenshots here.")
        case .denied: PermissionRequiredState(title: "Photos access is off", message: "Enable Photos access in Settings to display your screenshots.")
        case .restricted: EmptyStateView(symbol: "hand.raised", title: "Photos access is restricted", message: "This device’s restrictions prevent Snaply from viewing screenshots.")
        }
    }
}

private struct RetryState: View {
    @Environment(PhotoLibraryService.self) private var library
    let message: String
    var body: some View { VStack { EmptyStateView(symbol: "exclamationmark.triangle", title: "Couldn’t load screenshots", message: message); SecondaryButton(title: "Retry") { Task { await library.reloadScreenshots() } } }.padding(.horizontal, SnaplySpacing.md) }
}
