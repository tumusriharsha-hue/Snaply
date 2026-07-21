import Foundation

protocol SearchServiceProtocol: Sendable {
    func search(query: String, screenshots: [ScreenshotItem]) async throws -> [SearchResult]
}

struct MockSearchService: SearchServiceProtocol {
    func search(query: String, screenshots: [ScreenshotItem]) async throws -> [SearchResult] {
        let terms = query
            .lowercased()
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .map(String.init)

        guard !terms.isEmpty else {
            return screenshots.prefix(6).map {
                SearchResult(screenshot: $0, matchedTerms: [], relevance: 1)
            }
        }

        return screenshots.compactMap { item in
            let searchable = [item.title, item.extractedText, item.category.rawValue, item.sourceApp ?? ""]
                .joined(separator: " ")
                .lowercased()
            let matches = terms.filter(searchable.contains)
            guard !matches.isEmpty else { return nil }
            return SearchResult(
                screenshot: item,
                matchedTerms: matches,
                relevance: Double(matches.count) / Double(terms.count)
            )
        }
        .sorted { $0.relevance > $1.relevance }
    }
}
