import Foundation

struct ScreenshotAsset: Identifiable, Hashable, Sendable {
    let localIdentifier: String
    let creationDate: Date
    let modificationDate: Date?
    let pixelWidth: Int
    let pixelHeight: Int

    init(localIdentifier: String, creationDate: Date, modificationDate: Date? = nil, pixelWidth: Int, pixelHeight: Int) {
        self.localIdentifier = localIdentifier
        self.creationDate = creationDate
        self.modificationDate = modificationDate
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
    }

    var id: String { localIdentifier }
    var accessibilityDate: String {
        creationDate.formatted(date: .long, time: .shortened)
    }
}

enum PhotoAuthorizationState: Equatable {
    case notDetermined, authorized, limited, denied, restricted

    var displayName: String {
        switch self {
        case .notDetermined: "Not configured"
        case .authorized: "Full Access"
        case .limited: "Selected Photos"
        case .denied: "Denied"
        case .restricted: "Restricted"
        }
    }
}
