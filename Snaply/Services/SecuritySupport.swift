import Foundation
import UIKit

enum SafeExternalURL {
    static func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    static func supportEmailURL(email: String?, subject: String, body: String) -> URL? {
        guard let email, isValidEmail(email) else { return nil }

        var components = URLComponents()
        components.scheme = "mailto"
        components.path = email
        components.queryItems = [
            URLQueryItem(name: "subject", value: subject),
            URLQueryItem(name: "body", value: body)
        ]
        guard let url = components.url, url.scheme == "mailto" else { return nil }
        return url
    }

    private static func isValidEmail(_ value: String) -> Bool {
        let parts = value.split(separator: "@", omittingEmptySubsequences: false)
        return parts.count == 2 && !parts[0].isEmpty && parts[1].contains(".") && !value.contains(where: { $0.isWhitespace || $0 == "[" || $0 == "]" })
    }
}

enum UserInputValidator {
    static let maximumCollectionNameLength = 80

    static func collectionName(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= maximumCollectionNameLength else { return nil }
        return trimmed
    }
}
