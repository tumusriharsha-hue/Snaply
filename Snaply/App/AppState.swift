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
    case cleanup = "Cleanup"
    case settings = "Settings"

    var id: Self { self }

    var symbol: String {
        switch self {
        case .home: "house"
        case .search: "magnifyingglass"
        case .collections: "square.stack.3d.up"
        case .cleanup: "trash"
        case .settings: "gearshape"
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
    var customCollections = ["Important", "To Read"]
    var collectionItems: [String: Set<UUID>] = [:]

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

    func toggleFavorite(_ item: ScreenshotItem) {
        guard let index = screenshots.firstIndex(where: { $0.id == item.id }) else { return }
        screenshots[index].isFavorite.toggle()
    }

    func delete(_ item: ScreenshotItem) {
        screenshots.removeAll { $0.id == item.id }
        for name in collectionItems.keys {
            collectionItems[name]?.remove(item.id)
        }
    }

    func createCollection(named name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, !customCollections.contains(trimmedName) else { return }
        customCollections.append(trimmedName)
    }

    func deleteCollection(named name: String) {
        customCollections.removeAll { $0 == name }
        collectionItems[name] = nil
    }

    func move(_ item: ScreenshotItem, to collection: String) {
        collectionItems[collection, default: []].insert(item.id)
    }
}
