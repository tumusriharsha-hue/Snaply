import SwiftUI

struct DuplicateCleanupView: View {
    var body: some View {
        ZStack { SnaplyColors.primaryBackground.ignoresSafeArea(); EmptyStateView(symbol: "sparkles", title: "Duplicate cleanup isn’t available", message: "Finding visually similar screenshots requires image analysis. Snaply keeps this local-first MVP free of that feature.") }
            .navigationTitle("Duplicate Cleanup").navigationBarTitleDisplayMode(.inline)
    }
}
