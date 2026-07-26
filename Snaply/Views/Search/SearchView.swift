import SwiftUI

struct SearchView: View {
    @Environment(AppState.self) private var appState
    @Environment(PhotoLibraryService.self) private var library
    @Environment(ScreenshotRepository.self) private var repository
    @State private var query = ""
    @State private var selectedFilter = "All"
    private let filters = ["All", "Favorites", "Collections", "Date"]
    private let columns = [GridItem(.flexible(), spacing: SnaplySpacing.xs), GridItem(.flexible(), spacing: SnaplySpacing.xs)]

    var body: some View {
        ZStack { SnaplyColors.primaryBackground.ignoresSafeArea(); ScrollView { VStack(alignment: .leading, spacing: SnaplySpacing.md) {
            Text("Search").font(SnaplyTypography.pageTitle)
            Text("Search your locally saved titles, collections, dates, and favorites. Screenshot content is not analyzed.").font(SnaplyTypography.body).foregroundStyle(SnaplyColors.secondaryText)
            SnaplySearchBar(text: $query, placeholder: "Search collections or dates") { }
            ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: SnaplySpacing.xs) { ForEach(filters, id: \.self) { filter in FilterChip(title: filter, isSelected: selectedFilter == filter) { selectedFilter = filter } } } }
            if library.authorizationState != .authorized && library.authorizationState != .limited { PermissionRequiredState(title: "Search needs screenshot access", message: "Allow Photos access to search your locally organized screenshots.") }
            else if filteredRecords.isEmpty { EmptyStateView(symbol: "magnifyingglass", title: query.isEmpty ? "Start organizing" : "No matches", message: query.isEmpty ? "Favorites and collections will be searchable here." : "Try a collection name, saved title, or a different date.") }
            else { Text("\(filteredRecords.count) results").font(SnaplyTypography.caption).foregroundStyle(SnaplyColors.secondaryText); LazyVGrid(columns: columns, spacing: SnaplySpacing.sm) { ForEach(filteredRecords) { record in ScreenshotThumbnailCard(record: record, showsMetadata: true) { appState.presentScreenshotGallery(records: filteredRecords, selected: record) } } } }
        }.padding(.horizontal, SnaplySpacing.md).padding(.bottom, SnaplySpacing.xl).frame(maxWidth: 720).frame(maxWidth: .infinity) } }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var filteredRecords: [ScreenshotRecord] {
        repository.records.filter { record in
            let title = record.customTitle ?? ""
            let collections = record.collections.map(\.name).joined(separator: " ")
            let date = record.displayDate.formatted(date: .abbreviated, time: .omitted)
            let queryMatches = query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || [title, collections, date].joined(separator: " ").localizedCaseInsensitiveContains(query)
            let filterMatches: Bool
            switch selectedFilter {
            case "Favorites": filterMatches = record.isFavorite
            case "Collections": filterMatches = !collections.isEmpty
            case "Date": filterMatches = !query.isEmpty
            default: filterMatches = true
            }
            return queryMatches && filterMatches
        }
    }
}
