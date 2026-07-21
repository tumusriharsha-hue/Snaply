import SwiftUI

struct MainTabView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        NavigationStack(
            path: Binding(
                get: { appState.path },
                set: { appState.path = $0 }
            )
        ) {
            tabContent
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .screenshot(let item):
                        ScreenshotDetailView(item: item)
                    case .duplicates:
                        DuplicateCleanupView()
                    case .category(let category):
                        CategoryLibraryView(category: category)
                    case .settings:
                        SettingsView()
                    }
                }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            SnaplyTabBar()
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch appState.selectedTab {
        case .home:
            HomeView()
        case .search:
            SearchView()
        case .collections:
            CollectionsView()
        case .cleanup:
            DuplicateCleanupView()
        case .settings:
            SettingsView()
        }
    }
}
