import SwiftUI

struct SearchView: View {
    @Environment(AppState.self) private var appState
    @State private var model = SearchViewModel()
    @State private var selectedFilter = "All"

    private let filters = ["All", "Date", "App", "Category", "Favorites", "Contains Text"]
    private let recentSearches = ["Wi-Fi password", "Amazon receipt", "Flight confirmation"]
    private let suggestions = ["My parking ticket", "Screenshots from Discord", "The math homework answer"]
    private let columns = [GridItem(.flexible(), spacing: SnaplySpacing.xs), GridItem(.flexible(), spacing: SnaplySpacing.xs)]

    var body: some View {
        ZStack {
            SnaplyColors.primaryBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: SnaplySpacing.md) {
                    Text("Search")
                        .font(SnaplyTypography.pageTitle)
                    Text("Ask naturally. Snaply finds the screenshot and the text inside it.")
                        .font(SnaplyTypography.body)
                        .foregroundStyle(SnaplyColors.secondaryText)

                    SnaplySearchBar(text: $model.query, placeholder: "Find my Wi-Fi password") {
                        runSearch()
                    }
                    .onChange(of: model.query) { _, _ in runSearch() }

                    filterBar

                    if model.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        searchPrompts
                    } else if model.isSearching {
                        LoadingSkeletonView()
                    } else if filteredResults.isEmpty {
                        EmptyStateView(symbol: "magnifyingglass", title: "No matching screenshots", message: "Try a shorter phrase or change a filter.")
                    } else {
                        Text("\(filteredResults.count) results")
                            .font(SnaplyTypography.caption)
                            .foregroundStyle(SnaplyColors.secondaryText)
                        LazyVGrid(columns: columns, spacing: SnaplySpacing.sm) {
                            ForEach(filteredResults) { result in
                                SearchResultCard(result: result) { appState.open(.screenshot(result.screenshot)) }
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

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: SnaplySpacing.xs) {
                ForEach(filters, id: \.self) { filter in
                    FilterChip(title: filter, isSelected: selectedFilter == filter) { selectedFilter = filter }
                }
            }
        }
    }

    private var searchPrompts: some View {
        VStack(alignment: .leading, spacing: SnaplySpacing.md) {
            SearchPromptSection(title: "Recent searches", prompts: recentSearches, action: choosePrompt)
            SearchPromptSection(title: "Suggested searches", prompts: suggestions, action: choosePrompt)
        }
    }

    private var filteredResults: [SearchResult] {
        switch selectedFilter {
        case "Favorites": return model.results.filter { $0.screenshot.isFavorite }
        case "App": return model.results.filter { $0.screenshot.sourceApp != nil }
        case "Category": return model.results
        case "Contains Text": return model.results.filter { !$0.screenshot.extractedText.isEmpty }
        default: return model.results
        }
    }

    private func choosePrompt(_ prompt: String) {
        model.query = prompt
        runSearch()
    }

    private func runSearch() {
        Task { await model.search(in: appState.screenshots) }
    }
}

private struct SearchPromptSection: View {
    let title: String
    let prompts: [String]
    let action: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SnaplySpacing.xs) {
            Text(title).font(SnaplyTypography.sectionHeading)
            ForEach(prompts, id: \.self) { prompt in
                Button { action(prompt) } label: {
                    HStack {
                        Image(systemName: "clock" )
                        Text(prompt)
                        Spacer()
                        Image(systemName: "arrow.up.left")
                    }
                    .font(SnaplyTypography.body)
                    .foregroundStyle(SnaplyColors.primaryText)
                    .padding(.horizontal, SnaplySpacing.sm)
                    .frame(minHeight: 48)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct SearchResultCard: View {
    let result: SearchResult
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: SnaplySpacing.xs) {
                ScreenshotArtwork(kind: result.screenshot.artwork)
                    .frame(maxWidth: .infinity)
                    .frame(height: 170)
                    .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
                Text(result.screenshot.title)
                    .font(SnaplyTypography.cardTitle)
                    .foregroundStyle(SnaplyColors.primaryText)
                    .lineLimit(1)
                HStack {
                    Text(result.screenshot.createdAt, style: .date)
                    if let app = result.screenshot.sourceApp { Text(app) }
                }
                .font(SnaplyTypography.caption)
                .foregroundStyle(SnaplyColors.secondaryText)
                HighlightedPreview(text: result.screenshot.extractedText, terms: result.matchedTerms)
                    .lineLimit(3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(SnaplySpacing.xs)
            .background(SnaplyColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous).stroke(SnaplyColors.border) }
        }
        .buttonStyle(.plain)
    }
}

private struct HighlightedPreview: View {
    let text: String
    let terms: [String]

    var body: some View {
        var attributed = AttributedString(text)
        for term in terms where !term.isEmpty {
            if let range = attributed.range(of: term, options: .caseInsensitive) {
                attributed[range].backgroundColor = SnaplyColors.accentSoft
                attributed[range].foregroundColor = SnaplyColors.accent
            }
        }
        return Text(attributed)
            .font(SnaplyTypography.caption)
            .foregroundStyle(SnaplyColors.secondaryText)
    }
}

private struct LoadingSkeletonView: View {
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: SnaplySpacing.sm) {
            ForEach(0..<4, id: \.self) { _ in
                RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous)
                    .fill(SnaplyColors.border.opacity(0.7)).frame(height: 230)
            }
        }
        .redacted(reason: .placeholder)
    }
}
