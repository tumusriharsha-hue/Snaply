import Foundation
import Observation

enum AppStage: Hashable {
    case onboarding
    case processing
    case ready
}

enum AppTab: String, CaseIterable, Identifiable {
    case home = "Home"
    case search = "Search"
    case collections = "Collections"
    case profile = "Profile"

    var id: Self { self }

    var symbol: String {
        switch self {
        case .home: "house"
        case .search: "magnifyingglass"
        case .collections: "square.stack.3d.up"
        case .profile: "person"
        }
    }
}

enum AppRoute: Hashable {
    case screenshot(ScreenshotItem)
    case duplicates
    case category(ScreenshotCategory)
    case settings
}

@MainActor
@Observable
final class AppState {
    var stage: AppStage = .onboarding
    var selectedTab: AppTab = .home
    var path: [AppRoute] = []
    var screenshots = MockData.screenshots
    var duplicateGroups = MockData.duplicateGroups

    func finishOnboarding() {
        stage = .processing
    }

    func enterApp() {
        stage = .ready
    }

    func open(_ route: AppRoute) {
        path.append(route)
    }

    func select(_ tab: AppTab) {
        if selectedTab == tab {
            path.removeAll()
        }
        selectedTab = tab
    }
}
