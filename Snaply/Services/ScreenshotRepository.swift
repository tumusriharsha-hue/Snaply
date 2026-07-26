import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class ScreenshotRepository {
    private(set) var records: [ScreenshotRecord] = []
    private(set) var collections: [ScreenshotCollection] = []
    private var context: ModelContext?

    func configure(context: ModelContext) {
        self.context = context
        refresh()
    }

    func refresh() {
        guard let context else { return }
        do {
            var descriptor = FetchDescriptor<ScreenshotRecord>(predicate: #Predicate { $0.isAvailable })
            descriptor.sortBy = [SortDescriptor(\ScreenshotRecord.creationDate, order: .reverse), SortDescriptor(\ScreenshotRecord.dateIndexed, order: .reverse)]
            records = try context.fetch(descriptor)
            collections = try context.fetch(FetchDescriptor<ScreenshotCollection>(sortBy: [SortDescriptor(\ScreenshotCollection.name)]))
        } catch {
            #if DEBUG
            print("Snaply could not load local screenshot metadata.")
            #endif
        }
    }

    func record(identifier: String) -> ScreenshotRecord? { records.first { $0.assetIdentifier == identifier } }

    func toggleFavorite(_ record: ScreenshotRecord) {
        record.isFavorite.toggle()
        saveAndRefresh()
    }

    @discardableResult
    func createCollection(named name: String) -> ScreenshotCollection? {
        guard let value = UserInputValidator.collectionName(name), !collections.contains(where: { $0.name.caseInsensitiveCompare(value) == .orderedSame }), let context else { return nil }
        let collection = ScreenshotCollection(name: value)
        context.insert(collection)
        saveAndRefresh()
        return collection
    }

    func delete(_ collection: ScreenshotCollection) {
        context?.delete(collection)
        saveAndRefresh()
    }

    func add(_ record: ScreenshotRecord, to collection: ScreenshotCollection) {
        guard !collection.records.contains(where: { $0.assetIdentifier == record.assetIdentifier }) else { return }
        collection.records.append(record)
        saveAndRefresh()
    }

    func resetLocalMetadata() {
        for record in records { record.isFavorite = false; record.customTitle = nil; record.notes = nil }
        for collection in collections { context?.delete(collection) }
        saveAndRefresh()
    }

    // Unavailable records are deliberately retained: limited Photos access or temporary iCloud state does not mean user metadata should be destroyed.
    func removeLongUnavailableRecords(olderThan date: Date) {
        guard let context else { return }
        let descriptor = FetchDescriptor<ScreenshotRecord>(predicate: #Predicate { !$0.isAvailable && $0.unavailableSince != nil })
        guard let stale = try? context.fetch(descriptor) else { return }
        for record in stale where (record.unavailableSince ?? .distantFuture) < date { context.delete(record) }
        saveAndRefresh()
    }

    private func saveAndRefresh() {
        do { try context?.save(); refresh() }
        catch {
            #if DEBUG
            print("Snaply could not save local screenshot metadata.")
            #endif
        }
    }
}
