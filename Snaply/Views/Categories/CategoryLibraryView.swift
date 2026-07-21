import SwiftUI

struct CategoryLibraryView: View {
    @Environment(AppState.self) private var appState
    let category: ScreenshotCategory

    private let columns = [
        GridItem(.adaptive(minimum: 105, maximum: 170), spacing: SnaplySpacing.xs)
    ]

    private var items: [ScreenshotItem] {
        let matches = appState.screenshots.filter { $0.category == category }
        return matches.isEmpty ? appState.screenshots : matches
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SnaplySpacing.md) {
                HStack(spacing: SnaplySpacing.sm) {
                    Image(systemName: category.symbol)
                        .font(.title2)
                        .foregroundStyle(SnaplyColors.accent)
                        .frame(width: 48, height: 48)
                        .background(category.color)
                        .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
                    VStack(alignment: .leading) {
                        Text(category.rawValue)
                            .font(SnaplyTypography.pageTitle)
                        Text("AI-organized collection")
                            .font(SnaplyTypography.caption)
                            .foregroundStyle(SnaplyColors.secondaryText)
                    }
                }

                LazyVGrid(columns: columns, spacing: SnaplySpacing.sm) {
                    ForEach(items) { item in
                        ScreenshotThumbnailCard(item: item, showsMetadata: true) {
                            appState.open(.screenshot(item))
                        }
                    }
                }
            }
            .padding(SnaplySpacing.md)
        }
        .background(SnaplyColors.primaryBackground)
        .navigationTitle(category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
}
