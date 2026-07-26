import SwiftUI

struct MainTabView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        NavigationStack(path: Binding(get: { appState.path }, set: { appState.path = $0 })) {
            tabContent
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .collection(let name): CollectionLibraryView(name: name)
                    case .settings: SettingsView()
                    }
                }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { SnaplyTabBar() }
        .fullScreenCover(item: Binding(
            get: { appState.screenshotGallery },
            set: { appState.screenshotGallery = $0 }
        )) { presentation in
            ScreenshotGalleryView(presentation: presentation) {
                appState.dismissScreenshotGallery()
            }
        }
    }

    @ViewBuilder private var tabContent: some View {
        switch appState.selectedTab {
        case .home: HomeView()
        case .search: SearchView()
        case .collections: CollectionsView()
        case .cleanup: DuplicateCleanupView()
        case .settings: SettingsView()
        }
    }
}
