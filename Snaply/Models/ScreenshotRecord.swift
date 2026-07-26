import Foundation
import SwiftData

@Model
final class ScreenshotRecord {
    @Attribute(.unique) var assetIdentifier: String
    var creationDate: Date?
    var modificationDate: Date?
    var pixelWidth: Int
    var pixelHeight: Int
    var isFavorite: Bool
    var customTitle: String?
    var notes: String?
    var dateIndexed: Date
    var lastSeenDate: Date
    var isAvailable: Bool
    var unavailableSince: Date?
    var indexVersion: Int
    @Relationship(inverse: \ScreenshotCollection.records) var collections: [ScreenshotCollection]

    init(assetIdentifier: String, creationDate: Date?, modificationDate: Date?, pixelWidth: Int, pixelHeight: Int, indexedAt: Date = .now) {
        self.assetIdentifier = assetIdentifier
        self.creationDate = creationDate
        self.modificationDate = modificationDate
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.isFavorite = false
        self.customTitle = nil
        self.notes = nil
        self.dateIndexed = indexedAt
        self.lastSeenDate = indexedAt
        self.isAvailable = true
        self.unavailableSince = nil
        self.indexVersion = 1
        self.collections = []
    }

    var displayDate: Date { creationDate ?? dateIndexed }
}

@Model
final class ScreenshotCollection {
    @Attribute(.unique) var name: String
    var createdAt: Date
    @Relationship var records: [ScreenshotRecord]

    init(name: String, createdAt: Date = .now) {
        self.name = name
        self.createdAt = createdAt
        self.records = []
    }
}
