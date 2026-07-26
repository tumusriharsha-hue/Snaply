import Foundation
import Observation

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
    case collection(String)
    case settings
}

struct ScreenshotGalleryPresentation: Identifiable {
    let id = UUID()
    let screenshotIDs: [String]
    let selectedScreenshotID: String
}

@MainActor
@Observable
final class AppState {
    var selectedTab: AppTab = .home
    var path: [AppRoute] = []
    var screenshotGallery: ScreenshotGalleryPresentation?

    func open(_ route: AppRoute) {
        path.append(route)
    }

    func select(_ tab: AppTab) {
        if selectedTab == tab { path.removeAll() }
        selectedTab = tab
    }

    func presentScreenshotGallery(records: [ScreenshotRecord], selected: ScreenshotRecord) {
        let screenshotIDs = records.map(\.assetIdentifier)
        guard screenshotIDs.contains(selected.assetIdentifier) else { return }
        screenshotGallery = ScreenshotGalleryPresentation(
            screenshotIDs: screenshotIDs,
            selectedScreenshotID: selected.assetIdentifier
        )
    }

    func dismissScreenshotGallery() {
        screenshotGallery = nil
    }
}
