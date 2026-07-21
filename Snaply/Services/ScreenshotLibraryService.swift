import Foundation

protocol ScreenshotLibraryServiceProtocol: Sendable {
    func requestAuthorization() async -> Bool
    func fetchScreenshots() async throws -> [ScreenshotItem]
}

struct MockScreenshotLibraryService: ScreenshotLibraryServiceProtocol {
    func requestAuthorization() async -> Bool { true }

    func fetchScreenshots() async throws -> [ScreenshotItem] {
        MockData.screenshots
    }
}
