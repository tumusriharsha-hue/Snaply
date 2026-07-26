import SwiftUI
import Photos

struct ScreenshotThumbnailView: View {
    @Environment(PhotoLibraryService.self) private var library
    let assetIdentifier: String
    let size: CGSize
    @State private var image: UIImage?
    @State private var requestID: PHImageRequestID = PHInvalidImageRequestID

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous)
                .fill(SnaplyColors.border.opacity(0.55))
            if let image { Image(uiImage: image).resizable().scaledToFill() }
            else { ProgressView().controlSize(.small).accessibilityLabel("Loading screenshot") }
        }
        .clipped()
        .task(id: assetIdentifier) { load() }
        .onDisappear { cancel() }
    }

    private func load() {
        cancel()
        guard let photoAsset = library.asset(for: assetIdentifier) else { return }
        let scale = UIScreen.main.scale
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        requestID = library.imageManager.requestImage(
            for: photoAsset,
            targetSize: target,
            contentMode: .aspectFill,
            options: library.imageRequestOptions()
        ) { result, info in
            guard !(info?[PHImageCancelledKey] as? Bool ?? false), let result else { return }
            Task { @MainActor in image = result }
        }
    }

    private func cancel() {
        guard requestID != PHInvalidImageRequestID else { return }
        library.imageManager.cancelImageRequest(requestID)
        requestID = PHInvalidImageRequestID
    }
}
