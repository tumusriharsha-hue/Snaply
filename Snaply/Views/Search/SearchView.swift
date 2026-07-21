import SwiftUI

struct SearchView: View {
    @Environment(AppState.self) private var appState
    @State private var model = SearchViewModel()
    @State private var selectedFilter = "All"

    var body: some View {
        ZStack {
            SnaplyColors.primaryBackground.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: SnaplySpacing.md) {
                    HStack {
                        Image("SnaplyLogo")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 30, height: 30)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        Text("Snaply")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(SnaplyColors.accent)
                        Spacer()
                    }

                    Text("Ask your screenshots")
                        .font(SnaplyTypography.pageTitle)

                    SnaplySearchBar(text: $model.query, placeholder: "Try ‘Find that Wi-Fi password’") {
                        Task { await model.search(in: appState.screenshots) }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: SnaplySpacing.xs) {
                            ForEach(["All", "Recent", "Favorites", "Text", "Photos"], id: \.self) { filter in
                                FilterChip(title: filter, isSelected: selectedFilter == filter) {
                                    selectedFilter = filter
                                }
                            }
                        }
                    }

                    if model.isSearching {
                        LoadingSkeletonView()
                    } else if model.results.isEmpty {
                        EmptyStateView(
                            symbol: "sparkle.magnifyingglass",
                            title: "Search naturally",
                            message: "Try a phrase like “Find the Wi-Fi password” or “Show my flight confirmation.”"
                        )
                    } else {
                        Text("\(model.results.count) smart matches")
                            .font(SnaplyTypography.caption)
                            .foregroundStyle(SnaplyColors.secondaryText)

                        LazyVStack(spacing: SnaplySpacing.sm) {
                            ForEach(model.results) { result in
                                SearchResultRow(result: result) {
                                    appState.open(.screenshot(result.screenshot))
                                }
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
        .task {
            await model.search(in: appState.screenshots)
        }
    }
}

private struct SearchResultRow: View {
    let result: SearchResult
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: SnaplySpacing.sm) {
                ScreenshotArtwork(kind: result.screenshot.artwork)
                    .frame(width: 92, height: 126)
                    .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))

                VStack(alignment: .leading, spacing: SnaplySpacing.xs) {
                    HStack(alignment: .top) {
                        Text(result.screenshot.title)
                            .font(SnaplyTypography.cardTitle)
                            .foregroundStyle(SnaplyColors.primaryText)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        if result.screenshot.isFavorite {
                            Image(systemName: "heart.fill")
                                .foregroundStyle(SnaplyColors.accent)
                        }
                    }

                    Text(result.screenshot.createdAt, style: .date)
                        .font(SnaplyTypography.caption)
                        .foregroundStyle(SnaplyColors.secondaryText)

                    Text(result.screenshot.extractedText)
                        .font(SnaplyTypography.caption)
                        .foregroundStyle(SnaplyColors.secondaryText)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)

                    if !result.matchedTerms.isEmpty {
                        Label(result.matchedTerms.map { "“\($0)”" }.joined(separator: " + "), systemImage: "sparkles")
                            .font(SnaplyTypography.label)
                            .foregroundStyle(SnaplyColors.accent)
                    }
                }
            }
            .padding(SnaplySpacing.sm)
            .background(SnaplyColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous)
                    .stroke(SnaplyColors.border)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct LoadingSkeletonView: View {
    var body: some View {
        VStack(spacing: SnaplySpacing.sm) {
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous)
                    .fill(SnaplyColors.border.opacity(0.7))
                    .frame(height: 140)
            }
        }
        .redacted(reason: .placeholder)
    }
}
