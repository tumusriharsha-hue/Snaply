import Foundation
import SwiftData
import Testing
@testable import Snaply

@MainActor
struct SnaplyTests {
    private func context() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return ModelContext(try ModelContainer(for: ScreenshotRecord.self, ScreenshotCollection.self, configurations: configuration))
    }

    private func asset(_ id: String, date: Date? = .now) -> IndexedScreenshotMetadata {
        IndexedScreenshotMetadata(identifier: id, creationDate: date, modificationDate: nil, pixelWidth: 1170, pixelHeight: 2532)
    }

    @Test func newAssetsCreateOneRecordEach() throws {
        let context = try context()
        ScreenshotRecordReconciler.reconcile([asset("one"), asset("two"), asset("three")], existing: [], context: context, now: .now)
        #expect(try context.fetch(FetchDescriptor<ScreenshotRecord>()).count == 3)
    }

    @Test func existingRecordKeepsUserMetadata() throws {
        let context = try context(); let record = ScreenshotRecord(assetIdentifier: "one", creationDate: .distantPast, modificationDate: nil, pixelWidth: 1, pixelHeight: 1)
        record.isFavorite = true; record.notes = "Keep"; context.insert(record)
        ScreenshotRecordReconciler.reconcile([asset("one")], existing: [record], context: context, now: .now)
        #expect(record.isFavorite); #expect(record.notes == "Keep"); #expect(record.pixelWidth == 1170)
    }

    @Test func missingRecordBecomesUnavailableAndRestores() throws {
        let context = try context(); let record = ScreenshotRecord(assetIdentifier: "one", creationDate: .now, modificationDate: nil, pixelWidth: 1, pixelHeight: 1); record.notes = "Keep"; context.insert(record)
        let now = Date(); ScreenshotRecordReconciler.reconcile([], existing: [record], context: context, now: now)
        #expect(!record.isAvailable); #expect(record.unavailableSince == now); #expect(record.notes == "Keep")
        ScreenshotRecordReconciler.reconcile([asset("one")], existing: [record], context: context, now: .now)
        #expect(record.isAvailable); #expect(record.unavailableSince == nil); #expect(record.notes == "Keep")
    }

    @Test func duplicateInputDoesNotDuplicateRecord() throws {
        let context = try context(); ScreenshotRecordReconciler.reconcile([asset("one"), asset("one")], existing: [], context: context, now: .now)
        #expect(try context.fetch(FetchDescriptor<ScreenshotRecord>()).count == 1)
    }

    @Test func collectionNameValidationTrimsAndBoundsInput() {
        #expect(UserInputValidator.collectionName("  Trip ideas  ") == "Trip ideas")
        #expect(UserInputValidator.collectionName("   ") == nil)
        #expect(UserInputValidator.collectionName(String(repeating: "a", count: UserInputValidator.maximumCollectionNameLength + 1)) == nil)
    }

    @Test func supportURLsRequireAConfiguredEmail() {
        #expect(SafeExternalURL.supportEmailURL(email: nil, subject: "Support", body: "Help") == nil)
        #expect(SafeExternalURL.supportEmailURL(email: "[SUPPORT EMAIL]", subject: "Support", body: "Help") == nil)
        #expect(SafeExternalURL.supportEmailURL(email: "support@example.com", subject: "Support", body: "Help")?.scheme == "mailto")
    }
}
