import Foundation
import Observation
import Photos

@MainActor
@Observable
final class PhotoLibraryService: NSObject, PHPhotoLibraryChangeObserver {
    private(set) var authorizationState: PhotoAuthorizationState = .notDetermined
    private(set) var screenshots: [ScreenshotAsset] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var libraryChangeGeneration = 0
    let imageManager = PHCachingImageManager()

    override init() {
        super.init()
        PHPhotoLibrary.shared().register(self)
    }

    deinit { PHPhotoLibrary.shared().unregisterChangeObserver(self) }

    func refreshAuthorizationAndAssets() async {
        authorizationState = Self.map(PHPhotoLibrary.authorizationStatus(for: .readWrite))
        guard authorizationState == .authorized || authorizationState == .limited else {
            screenshots = []
            return
        }
        await reloadScreenshots()
    }

    func requestAccess() async {
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        authorizationState = Self.map(status)
        if authorizationState == .authorized || authorizationState == .limited { await reloadScreenshots() }
    }

    func reloadScreenshots() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        screenshots = await Task.detached(priority: .userInitiated) {
            let options = PHFetchOptions()
            options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            options.predicate = NSPredicate(
                format: "mediaType == %d AND (mediaSubtype & %d) != 0",
                PHAssetMediaType.image.rawValue,
                PHAssetMediaSubtype.photoScreenshot.rawValue
            )
            let result = PHAsset.fetchAssets(with: .image, options: options)
            var assets: [ScreenshotAsset] = []
            assets.reserveCapacity(result.count)
            result.enumerateObjects { asset, _, _ in
                assets.append(ScreenshotAsset(
                    localIdentifier: asset.localIdentifier,
                    creationDate: asset.creationDate ?? .distantPast,
                    modificationDate: asset.modificationDate,
                    pixelWidth: asset.pixelWidth,
                    pixelHeight: asset.pixelHeight
                ))
            }
            return assets
        }.value
    }

    func imageRequestOptions(networkAccessAllowed: Bool = true) -> PHImageRequestOptions {
        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = networkAccessAllowed
        return options
    }

    func clearCachedImages() {
        imageManager.stopCachingImagesForAllAssets()
    }

    func asset(for identifier: String) -> PHAsset? {
        PHAsset.fetchAssets(withLocalIdentifiers: [identifier], options: nil).firstObject
    }

    func assets(for identifiers: [String]) -> [String: PHAsset] {
        let results = PHAsset.fetchAssets(withLocalIdentifiers: identifiers, options: nil)
        var assets: [String: PHAsset] = [:]
        results.enumerateObjects { asset, _, _ in assets[asset.localIdentifier] = asset }
        return assets
    }

    func delete(_ asset: ScreenshotAsset) async throws {
        guard let photoAsset = self.asset(for: asset.localIdentifier) else { throw PhotoLibraryError.assetUnavailable }
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.deleteAssets([photoAsset] as NSArray)
        }
        screenshots.removeAll { $0.id == asset.id }
    }

    nonisolated func photoLibraryDidChange(_ changeInstance: PHChange) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            await self.refreshAuthorizationAndAssets()
            self.libraryChangeGeneration &+= 1
        }
    }

    private static func map(_ status: PHAuthorizationStatus) -> PhotoAuthorizationState {
        switch status {
        case .notDetermined: .notDetermined
        case .authorized: .authorized
        case .limited: .limited
        case .denied: .denied
        case .restricted: .restricted
        @unknown default: .restricted
        }
    }
}

enum PhotoLibraryError: LocalizedError {
    case assetUnavailable
    var errorDescription: String? { "That screenshot is no longer available in Photos." }
}
