import Photos
import SwiftUI
import UIKit

struct ScreenshotGalleryView: View {
    @Environment(PhotoLibraryService.self) private var library
    @Environment(ScreenshotRepository.self) private var repository

    let presentation: ScreenshotGalleryPresentation
    let close: () -> Void
    @State private var screenshotIDs: [String]
    @State private var selectedScreenshotID: String?
    @State private var selectedImage: UIImage?
    @State private var showsDeleteConfirmation = false
    @State private var showsShareSheet = false
    @State private var isDeleting = false
    @State private var message: String?

    init(presentation: ScreenshotGalleryPresentation, close: @escaping () -> Void) {
        self.presentation = presentation
        self.close = close
        _screenshotIDs = State(initialValue: presentation.screenshotIDs)
        _selectedScreenshotID = State(initialValue: presentation.selectedScreenshotID)
    }

    var body: some View {
        ZStack {
            SnaplyColors.viewerBackground.ignoresSafeArea()

            if screenshotIDs.isEmpty {
                ContentUnavailableView("Screenshot unavailable", systemImage: "photo.badge.exclamationmark", description: Text("This screenshot is no longer available in Photos."))
                    .foregroundStyle(SnaplyColors.viewerText)
            } else {
                TabView(selection: $selectedScreenshotID) {
                    ForEach(screenshotIDs, id: \.self) { identifier in
                        ScreenshotGalleryPageView(
                            assetIdentifier: identifier,
                            isSelected: selectedScreenshotID == identifier,
                            imageDidLoad: { image in
                                guard selectedScreenshotID == identifier else { return }
                                selectedImage = image
                            }
                        )
                        .tag(Optional(identifier))
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { topControls }
        .safeAreaInset(edge: .bottom, spacing: 0) { bottomActionBar }
        .onChange(of: selectedScreenshotID) { _, _ in selectedImage = nil }
        .confirmationDialog("Delete this screenshot from Photos?", isPresented: $showsDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete from Photos", role: .destructive) { deleteSelectedScreenshot() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This moves the screenshot to Recently Deleted in your Photos library.")
        }
        .sheet(isPresented: $showsShareSheet) {
            if let selectedImage { ShareSheet(items: [selectedImage]) }
        }
        .alert("Snaply", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button("Done", role: .cancel) { }
        } message: {
            Text(message ?? "")
        }
    }

    private var currentRecord: ScreenshotRecord? {
        guard let selectedScreenshotID else { return nil }
        return repository.record(identifier: selectedScreenshotID)
    }

    private var topControls: some View {
        HStack {
            RoundToolbarButton(symbol: "xmark", label: "Close", tint: SnaplyColors.viewerText, action: close)
            Spacer()
            if let currentRecord {
                RoundToolbarButton(
                    symbol: currentRecord.isFavorite ? "heart.fill" : "heart",
                    label: currentRecord.isFavorite ? "Remove favorite" : "Add favorite",
                    tint: currentRecord.isFavorite ? SnaplyColors.primary : SnaplyColors.viewerText,
                    fill: currentRecord.isFavorite ? SnaplyColors.primaryLight.opacity(0.35) : SnaplyColors.viewerControl
                ) {
                    repository.toggleFavorite(currentRecord)
                }
            }
        }
        .padding(.horizontal, SnaplySpacing.md)
        .padding(.vertical, SnaplySpacing.xs)
    }

    private var bottomActionBar: some View {
        HStack(spacing: SnaplySpacing.lg) {
            Button { showsShareSheet = selectedImage != nil } label: {
                DetailActionLabel(symbol: "square.and.arrow.up", title: "Share", tint: SnaplyColors.primary)
            }
            .disabled(selectedImage == nil)

            Menu {
                if let currentRecord {
                    ForEach(repository.collections) { collection in
                        Button(collection.name, systemImage: "folder") {
                            repository.add(currentRecord, to: collection)
                        }
                    }
                }
            } label: {
                DetailActionLabel(symbol: "folder", title: "Move", tint: SnaplyColors.secondary)
            }
            .disabled(currentRecord == nil)

            Button(role: .destructive) { showsDeleteConfirmation = true } label: {
                DetailActionLabel(symbol: "trash", title: isDeleting ? "Deleting…" : "Delete", tint: SnaplyColors.destructive)
            }
            .disabled(currentRecord == nil || isDeleting)
        }
        .padding(.horizontal, SnaplySpacing.lg)
        .padding(.vertical, SnaplySpacing.sm)
        .background(.ultraThinMaterial, in: Capsule())
        .padding(.horizontal, SnaplySpacing.md)
        .padding(.vertical, SnaplySpacing.xs)
    }

    private func deleteSelectedScreenshot() {
        guard let currentRecord, let currentScreenshotID = selectedScreenshotID else { return }
        let deletedIndex = screenshotIDs.firstIndex(of: currentScreenshotID) ?? 0
        isDeleting = true

        Task {
            do {
                try await library.delete(ScreenshotAsset(
                    localIdentifier: currentRecord.assetIdentifier,
                    creationDate: currentRecord.displayDate,
                    modificationDate: currentRecord.modificationDate,
                    pixelWidth: currentRecord.pixelWidth,
                    pixelHeight: currentRecord.pixelHeight
                ))
                screenshotIDs.removeAll { $0 == currentScreenshotID }
                selectedImage = nil
                if screenshotIDs.isEmpty {
                    close()
                } else {
                    selectedScreenshotID = screenshotIDs[min(deletedIndex, screenshotIDs.count - 1)]
                }
            } catch {
                message = "Snaply couldn’t delete that screenshot. It may have already been removed from Photos."
            }
            isDeleting = false
        }
    }
}

private struct ScreenshotGalleryPageView: View {
    @Environment(PhotoLibraryService.self) private var library
    let assetIdentifier: String
    let isSelected: Bool
    let imageDidLoad: (UIImage) -> Void
    @State private var image: UIImage?
    @State private var failedToLoad = false
    @State private var requestID: PHImageRequestID = PHInvalidImageRequestID

    var body: some View {
        ZStack {
            if let image {
                UIKitZoomableScreenshotView(
                    image: image,
                    assetIdentifier: assetIdentifier,
                    isSelected: isSelected
                )
            } else if failedToLoad {
                ContentUnavailableView("Screenshot unavailable", systemImage: "photo.badge.exclamationmark", description: Text("This screenshot is no longer available in Photos."))
                    .foregroundStyle(SnaplyColors.viewerText)
            } else {
                ProgressView("Loading screenshot…")
                    .tint(SnaplyColors.viewerText)
                    .foregroundStyle(SnaplyColors.viewerText)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task(id: assetIdentifier) { load() }
        .onChange(of: isSelected) { _, selected in
            if selected, let image { imageDidLoad(image) }
        }
        .onDisappear { cancel() }
    }

    private func load() {
        cancel()
        image = nil
        failedToLoad = false
        guard let photoAsset = library.asset(for: assetIdentifier) else {
            failedToLoad = true
            return
        }

        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.resizeMode = .none
        options.isNetworkAccessAllowed = true
        let screen = UIScreen.main.bounds.size
        let scale = UIScreen.main.scale
        requestID = library.imageManager.requestImage(
            for: photoAsset,
            targetSize: CGSize(width: screen.width * scale, height: screen.height * scale),
            contentMode: .aspectFit,
            options: options
        ) { result, info in
            guard !(info?[PHImageCancelledKey] as? Bool ?? false) else { return }
            Task { @MainActor in
                guard let result else {
                    failedToLoad = true
                    return
                }
                image = result
                if isSelected { imageDidLoad(result) }
            }
        }
    }

    private func cancel() {
        guard requestID != PHInvalidImageRequestID else { return }
        library.imageManager.cancelImageRequest(requestID)
        requestID = PHInvalidImageRequestID
    }
}

private struct RoundToolbarButton: View {
    let symbol: String
    let label: String
    var tint: Color
    var fill: Color = SnaplyColors.viewerControl
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.headline)
                .frame(width: 44, height: 44)
                .foregroundStyle(tint)
                .background(fill, in: Circle())
        }
        .accessibilityLabel(label)
    }
}

private struct DetailActionLabel: View {
    let symbol: String
    let title: String
    let tint: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: symbol).font(.system(size: 18, weight: .medium))
            Text(title).font(.system(size: 10, weight: .medium, design: .rounded))
        }
        .foregroundStyle(tint)
        .frame(minWidth: 48, minHeight: 48)
    }
}

/// Gesture rule: at the fitted (minimum) zoom scale, horizontal pans fail here so the outer page TabView owns paging.
/// Once zoomed, this scroll view owns panning and pinch gestures until it returns to the minimum scale.
private struct UIKitZoomableScreenshotView: UIViewRepresentable {
    let image: UIImage
    let assetIdentifier: String
    let isSelected: Bool

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> ZoomingImageScrollView {
        let view = ZoomingImageScrollView()
        view.panGestureRecognizer.delegate = context.coordinator
        context.coordinator.zoomView = view
        return view
    }

    func updateUIView(_ view: ZoomingImageScrollView, context: Context) {
        view.display(image: image, identifier: assetIdentifier)
        if context.coordinator.wasSelected && !isSelected {
            view.resetZoom(animated: false)
        }
        context.coordinator.wasSelected = isSelected
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        weak var zoomView: ZoomingImageScrollView?
        var wasSelected = false

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard
                let pan = gestureRecognizer as? UIPanGestureRecognizer,
                let zoomView
            else { return true }

            let velocity = pan.velocity(in: zoomView)
            // Do not claim an unzoomed horizontal drag; UIPageViewController's scroll view receives it instead.
            if zoomView.isAtMinimumZoom && abs(velocity.x) > abs(velocity.y) {
                return false
            }
            return true
        }
    }
}

private final class ZoomingImageScrollView: UIScrollView, UIScrollViewDelegate {
    private let imageView = UIImageView()
    private var displayedIdentifier: String?
    private var needsZoomReset = true
    private var needsImageLayout = true

    var isAtMinimumZoom: Bool {
        abs(zoomScale - minimumZoomScale) < 0.01
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        delegate = self
        minimumZoomScale = 1
        maximumZoomScale = 4
        showsHorizontalScrollIndicator = false
        showsVerticalScrollIndicator = false
        bouncesZoom = true
        delaysContentTouches = false
        canCancelContentTouches = true
        contentInsetAdjustmentBehavior = .never

        imageView.contentMode = .scaleAspectFit
        addSubview(imageView)

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(toggleZoom(_:)))
        doubleTap.numberOfTapsRequired = 2
        addGestureRecognizer(doubleTap)
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateZoomLayout()
    }

    func display(image: UIImage, identifier: String) {
        guard displayedIdentifier != identifier else { return }
        displayedIdentifier = identifier
        imageView.image = image
        needsZoomReset = true
        needsImageLayout = true
        setNeedsLayout()
    }

    func resetZoom(animated: Bool) {
        needsZoomReset = false
        setZoomScale(minimumZoomScale, animated: animated)
        setContentOffset(.zero, animated: animated)
        centerImage()
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? { imageView }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        centerImage()
    }

    private func updateZoomLayout() {
        guard bounds.width > 0, bounds.height > 0, let image = imageView.image, image.size.width > 0, image.size.height > 0 else { return }

        if needsImageLayout {
            imageView.frame = CGRect(origin: .zero, size: image.size)
            contentSize = image.size
            needsImageLayout = false
        }

        let fittedScale = min(bounds.width / image.size.width, bounds.height / image.size.height)
        minimumZoomScale = fittedScale
        maximumZoomScale = max(fittedScale * 4, 1)

        if needsZoomReset || zoomScale < minimumZoomScale {
            zoomScale = minimumZoomScale
            needsZoomReset = false
        }
        centerImage()
    }

    private func centerImage() {
        let horizontalInset = max(0, (bounds.width - contentSize.width * zoomScale) / 2)
        let verticalInset = max(0, (bounds.height - contentSize.height * zoomScale) / 2)
        contentInset = UIEdgeInsets(top: verticalInset, left: horizontalInset, bottom: verticalInset, right: horizontalInset)
    }

    @objc private func toggleZoom(_ recognizer: UITapGestureRecognizer) {
        let targetScale = isAtMinimumZoom ? min(maximumZoomScale, minimumZoomScale * 2.5) : minimumZoomScale
        let point = recognizer.location(in: imageView)
        let size = CGSize(width: bounds.width / targetScale, height: bounds.height / targetScale)
        let rect = CGRect(x: point.x - size.width / 2, y: point.y - size.height / 2, width: size.width, height: size.height)
        zoom(to: rect, animated: true)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) { }
}
