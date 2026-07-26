import Foundation
import SwiftData

struct IndexedScreenshotMetadata: Hashable {
    let identifier: String
    let creationDate: Date?
    let modificationDate: Date?
    let pixelWidth: Int
    let pixelHeight: Int
}

@MainActor
enum ScreenshotRecordReconciler {
    static func reconcile(_ assets: [IndexedScreenshotMetadata], existing: [ScreenshotRecord], context: ModelContext, now: Date) {
        var records = Dictionary(uniqueKeysWithValues: existing.map { ($0.assetIdentifier, $0) })
        var seen = Set<String>()
        for asset in assets where !seen.contains(asset.identifier) {
            seen.insert(asset.identifier)
            if let record = records[asset.identifier] {
                record.creationDate = asset.creationDate
                record.modificationDate = asset.modificationDate
                record.pixelWidth = asset.pixelWidth
                record.pixelHeight = asset.pixelHeight
                record.lastSeenDate = now
                record.isAvailable = true
                record.unavailableSince = nil
            } else {
                let record = ScreenshotRecord(assetIdentifier: asset.identifier, creationDate: asset.creationDate, modificationDate: asset.modificationDate, pixelWidth: asset.pixelWidth, pixelHeight: asset.pixelHeight, indexedAt: now)
                context.insert(record)
                records[asset.identifier] = record
            }
        }
        for record in existing where !seen.contains(record.assetIdentifier) {
            record.isAvailable = false
            if record.unavailableSince == nil { record.unavailableSince = now }
        }
    }
}
