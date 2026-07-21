import Foundation

protocol DuplicateDetectionServiceProtocol: Sendable {
    func findDuplicates(in screenshots: [ScreenshotItem]) async throws -> [DuplicateGroup]
}

struct MockDuplicateDetectionService: DuplicateDetectionServiceProtocol {
    func findDuplicates(in screenshots: [ScreenshotItem]) async throws -> [DuplicateGroup] {
        MockData.duplicateGroups
    }
}
