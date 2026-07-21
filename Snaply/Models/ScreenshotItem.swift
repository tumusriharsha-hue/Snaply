import Foundation

struct ScreenshotItem: Identifiable, Hashable, Codable {
    let id: UUID
    let title: String
    let createdAt: Date
    let category: ScreenshotCategory
    let extractedText: String
    let sourceApp: String?
    var isFavorite: Bool
    let artwork: ScreenshotArtworkKind

    init(
        id: UUID = UUID(),
        title: String,
        createdAt: Date,
        category: ScreenshotCategory,
        extractedText: String,
        sourceApp: String? = nil,
        isFavorite: Bool = false,
        artwork: ScreenshotArtworkKind
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.category = category
        self.extractedText = extractedText
        self.sourceApp = sourceApp
        self.isFavorite = isFavorite
        self.artwork = artwork
    }
}

enum ScreenshotArtworkKind: String, Codable, Hashable {
    case wifi
    case receipt
    case reservation
    case note
    case product
    case calendar
    case recipe
    case social
    case weather
}
