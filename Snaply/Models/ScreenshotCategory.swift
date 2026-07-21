import SwiftUI

enum ScreenshotCategory: String, CaseIterable, Identifiable, Codable, Hashable {
    case receipts = "Receipts"
    case travel = "Travel"
    case shopping = "Shopping"
    case memes = "Memes"
    case wifi = "Wi-Fi"
    case food = "Recipes"
    case events = "Events"
    case school = "School"
    case addresses = "Addresses"

    var id: Self { self }

    var symbol: String {
        switch self {
        case .receipts: "receipt"
        case .travel: "airplane"
        case .shopping: "bag"
        case .memes: "face.smiling"
        case .wifi: "wifi"
        case .food: "fork.knife"
        case .events: "calendar"
        case .school: "graduationcap"
        case .addresses: "mappin.and.ellipse"
        }
    }

    var color: Color {
        switch self {
        case .receipts: SnaplyColors.peach
        case .travel: SnaplyColors.sky
        case .shopping: SnaplyColors.lilac
        case .memes: SnaplyColors.pink
        case .wifi: SnaplyColors.blueSoft
        case .food: SnaplyColors.mint
        case .events: SnaplyColors.yellow
        case .school: SnaplyColors.lilac
        case .addresses: SnaplyColors.peach
        }
    }
}
