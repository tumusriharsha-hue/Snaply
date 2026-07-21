import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var appState
    @State private var searchText = ""
    private let columns = [
        GridItem(.flexible(), spacing: SnaplySpacing.xs),
        GridItem(.flexible(), spacing: SnaplySpacing.xs),
        GridItem(.flexible(), spacing: SnaplySpacing.xs)
    ]

    var body: some View {
        ZStack {
            SnaplyColors.primaryBackground.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: SnaplySpacing.lg) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Snaply")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(SnaplyColors.accent)
                        Text("Your screenshots, instantly findable")
                            .font(SnaplyTypography.pageTitle)
                    }

                    SnaplySearchBar(text: $searchText, placeholder: "Find my Wi-Fi password") {
                        appState.select(.search)
                    }

                    HomeStatistics()

                    SectionHeader(title: "AI Categories", actionTitle: "See All") {
                        appState.select(.collections)
                    }

                    LazyVGrid(columns: columns, spacing: SnaplySpacing.xs) {
                        ForEach([ScreenshotCategory.receipts, .travel, .shopping]) { category in
                            CategoryCard(category: category, count: count(for: category)) {
                                appState.open(.category(category))
                            }
                        }
                    }

                    SectionHeader(title: "Recent Screenshots")

                    LazyVGrid(columns: columns, spacing: SnaplySpacing.xs) {
                        ForEach(appState.screenshots.prefix(9)) { item in
                            ScreenshotThumbnailCard(item: item, showsMetadata: false) {
                                appState.open(.screenshot(item))
                            }
                        }
                    }
                }
                .padding(.horizontal, SnaplySpacing.md)
                .padding(.bottom, SnaplySpacing.xl)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func count(for category: ScreenshotCategory) -> Int {
        let base = appState.screenshots.filter { $0.category == category }.count
        return max(base * 58, base)
    }
}

private struct HomeStatistics: View {
    var body: some View {
        HStack(spacing: SnaplySpacing.xs) {
            HomeStat(value: "2,438", label: "Screenshots")
            HomeStat(value: "83", label: "Duplicates")
            HomeStat(value: "142 MB", label: "Recoverable")
        }
    }
}

private struct HomeStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(SnaplyTypography.cardTitle)
            Text(label)
                .font(SnaplyTypography.caption)
                .foregroundStyle(SnaplyColors.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(SnaplySpacing.sm)
        .background(SnaplyColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous)
                .stroke(SnaplyColors.border)
        }
    }
}
