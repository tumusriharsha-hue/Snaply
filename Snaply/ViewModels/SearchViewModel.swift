import Foundation
import Observation

@MainActor
@Observable
final class SearchViewModel {
    var query = "Find that Wi-Fi password screenshot"
    var results: [SearchResult] = []
    var isSearching = false

    private let searchService: any SearchServiceProtocol

    init(searchService: any SearchServiceProtocol) {
        self.searchService = searchService
    }

    init() {
        self.searchService = MockSearchService()
    }

    func search(in screenshots: [ScreenshotItem]) async {
        isSearching = true
        defer { isSearching = false }
        results = (try? await searchService.search(query: query, screenshots: screenshots)) ?? []
    }
}
