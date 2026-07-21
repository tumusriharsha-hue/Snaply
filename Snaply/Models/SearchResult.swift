import Foundation

struct SearchResult: Identifiable, Hashable {
    let screenshot: ScreenshotItem
    let matchedTerms: [String]
    let relevance: Double

    var id: UUID { screenshot.id }
}
