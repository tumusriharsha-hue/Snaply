import Foundation
import Observation
import SwiftData

enum ScreenshotIndexState: Equatable {
    case idle
    case waitingForPermission
    case indexing(processed: Int, total: Int)
    case ready(count: Int)
    case empty
    case failed(message: String)
}

@MainActor
@Observable
final class ScreenshotIndexService {
    private let library: PhotoLibraryService
    private let repository: ScreenshotRepository
    private var context: ModelContext?
    private var isIndexing = false
    private var refreshPending = false
    private var indexTask: Task<Void, Never>?
    private(set) var state: ScreenshotIndexState = .idle

    init(library: PhotoLibraryService, repository: ScreenshotRepository) {
        self.library = library
        self.repository = repository
    }

    func configure(context: ModelContext) { self.context = context }

    func requestIndex() {
        guard !isIndexing else { refreshPending = true; return }
        indexTask?.cancel()
        indexTask = Task { await index() }
    }

    func index() async {
        guard let context else { return }
        guard !isIndexing else { refreshPending = true; return }
        guard library.authorizationState == .authorized || library.authorizationState == .limited else {
            state = .waitingForPermission
            return
        }
        isIndexing = true
        defer {
            isIndexing = false
            if refreshPending { refreshPending = false; requestIndex() }
        }

        let started = Date()
        let assets = library.screenshots
        let now = Date()
        do {
            let existing = try context.fetch(FetchDescriptor<ScreenshotRecord>())
            let total = assets.count
            for offset in assets.indices {
                if Task.isCancelled { return }
                if offset.isMultiple(of: 25) || offset + 1 == total { state = .indexing(processed: offset + 1, total: total); await Task.yield() }
            }
            let metadata = assets.map { IndexedScreenshotMetadata(identifier: $0.localIdentifier, creationDate: $0.creationDate == .distantPast ? nil : $0.creationDate, modificationDate: $0.modificationDate, pixelWidth: $0.pixelWidth, pixelHeight: $0.pixelHeight) }
            ScreenshotRecordReconciler.reconcile(metadata, existing: existing, context: context, now: now)
            try context.save()
            repository.refresh()
            state = assets.isEmpty ? .empty : .ready(count: assets.count)
            #if DEBUG
            print("Snaply indexed \(assets.count) screenshot records in \(Date().timeIntervalSince(started).formatted(.number.precision(.fractionLength(2)))) seconds")
            #endif
        } catch {
            state = .failed(message: "Snaply couldn’t update your local screenshot index. Please try again.")
            #if DEBUG
            print("Snaply index failed.")
            #endif
        }
    }
}
