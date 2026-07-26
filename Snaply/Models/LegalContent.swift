import Foundation

enum LegalDocument: String, Identifiable {
    case privacy = "Privacy Policy"
    case terms = "Terms of Service"
    case licenses = "Acknowledgments"
    var id: String { rawValue }
    var updated: String { "Updated with the app version shown in Settings" }
    var sections: [(String, String)] {
        switch self {
        case .privacy: [
            ("What Snaply Does", "Snaply displays screenshots from your Photos library and lets you mark favorites and place screenshots in local collections."),
            ("Photos and Local Data", "Snaply requests Photos access only to display and organize screenshots you choose to manage. Screenshots remain in your Photos library. Favorite states, collection memberships, and optional local labels are stored on this device. Removing Snaply may remove this metadata, but does not delete screenshots from Photos."),
            ("No Uploads or AI", "This version does not upload screenshot content to Snaply-operated servers and does not use screenshot content for AI processing, OCR, analytics, advertising, or tracking."),
            ("Your Choices", "You can change Photos permissions at any time in iOS Settings. Limited Photos access may limit which screenshots Snaply can display. You may delete screenshots through Snaply; deletion affects Photos and moves items to Recently Deleted."),
            ("Apple and Sharing", "When you use Apple Photos, iCloud Photos, or the system share sheet, Apple and the selected sharing destination handle data under their own terms and privacy policies."),
            ("Children and Changes", "Snaply is a general-audience utility and is not directed to children. We do not knowingly collect personal information. Material policy changes will be communicated by updating this in-app policy and any public policy URL."),
            ("Contact", "For privacy questions, use the support details listed on Snaply’s App Store product page. This policy is updated with the app version shown in Settings.")
        ]
        case .terms: [
            ("Acceptance and Eligibility", "By using Snaply, you agree to these Terms. You must be legally able to agree to them in your jurisdiction."),
            ("Service", "Snaply is a local screenshot organization utility. Features may change or be discontinued."),
            ("Your Content", "You retain ownership of your screenshots. You are responsible for screenshots you manage and for any content you share through Apple’s share sheet."),
            ("Permissions and Third Parties", "Photos access is optional but needed for screenshot features. Apple and any sharing destinations are separate services with their own terms."),
            ("Prohibited Use", "Do not misuse Snaply, interfere with its operation, or use it in violation of applicable law or others’ rights."),
            ("Disclaimers and Liability", "Snaply is provided as available without warranties to the extent permitted by law. Liability is limited to the extent permitted by applicable law."),
            ("Termination and Governing Law", "You may stop using Snaply at any time. These Terms are governed by the laws that apply where you live. For questions, use the support details listed on Snaply’s App Store product page.")
        ]
        case .licenses: [("Apple Frameworks", "Snaply uses Apple-provided frameworks including SwiftUI, PhotoKit, PhotosUI, and StoreKit under Apple’s applicable license terms. No third-party software dependencies are bundled in this version.")]
        }
    }
}
