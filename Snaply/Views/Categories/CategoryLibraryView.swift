import SwiftUI

/// Categories are intentionally deferred: this local-first MVP does not inspect screenshot contents.
struct CategoryLibraryView: View {
    var body: some View {
        EmptyStateView(symbol: "sparkles", title: "Categories aren’t available", message: "Automatic categories require image analysis, which Snaply does not perform in this version.")
            .background(SnaplyColors.primaryBackground)
    }
}
