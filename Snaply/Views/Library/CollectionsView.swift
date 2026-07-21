import SwiftUI

struct CollectionsView: View {
    @Environment(AppState.self) private var appState
    @State private var searchText = ""
    @State private var showsCreateCollection = false
    @State private var collectionName = ""

    private let columns = [
        GridItem(.flexible(), spacing: SnaplySpacing.sm),
        GridItem(.flexible(), spacing: SnaplySpacing.sm)
    ]

    var body: some View {
        ZStack {
            SnaplyColors.primaryBackground.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: SnaplySpacing.lg) {
                    HStack {
                        Label("Collections", systemImage: "square.stack.3d.up.fill")
                            .font(SnaplyTypography.pageTitle)
                            .foregroundStyle(SnaplyColors.primaryText)
                        Spacer()
                        Button { showsCreateCollection = true } label: {
                            Image(systemName: "plus")
                                .frame(width: 42, height: 42)
                                .background(SnaplyColors.border.opacity(0.65))
                                .clipShape(Circle())
                        }
                        .accessibilityLabel("Create collection")
                    }

                    SectionHeader(title: "Smart Collections")

                    LazyVGrid(columns: columns, spacing: SnaplySpacing.sm) {
                        ForEach([ScreenshotCategory.receipts, .travel, .school, .wifi, .shopping, .memes]) { category in
                            CollectionTile(title: category.rawValue, count: appState.screenshots.filter { $0.category == category }.count, symbol: category.symbol, color: category.color) {
                                appState.open(.category(category))
                            }
                        }
                    }

                    SectionHeader(title: "My Collections")

                    LazyVGrid(columns: columns, spacing: SnaplySpacing.sm) {
                        ForEach(appState.customCollections, id: \.self) { collection in
                            CustomCollectionTile(name: collection, count: appState.collectionItems[collection]?.count ?? 0) {
                                appState.deleteCollection(named: collection)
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
        .alert("New collection", isPresented: $showsCreateCollection) {
            TextField("Collection name", text: $collectionName)
            Button("Create") { appState.createCollection(named: collectionName); collectionName = "" }
            Button("Cancel", role: .cancel) { collectionName = "" }
        }
    }
}

private struct CollectionTile: View {
    let title: String
    let count: Int
    let symbol: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: SnaplySpacing.sm) {
                Image(systemName: symbol)
                    .font(.system(size: 21, weight: .medium))
                    .foregroundStyle(SnaplyColors.accent)
                    .frame(width: 54, height: 54)
                    .background(color)
                    .clipShape(Circle())
                Text(title)
                    .font(SnaplyTypography.cardTitle)
                    .foregroundStyle(SnaplyColors.primaryText)
                    .multilineTextAlignment(.center)
                Text("\(count) items")
                    .font(SnaplyTypography.caption)
                    .foregroundStyle(SnaplyColors.secondaryText)
            }
            .padding(SnaplySpacing.md)
            .frame(maxWidth: .infinity, minHeight: 150)
            .background(SnaplyColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous))
            .shadow(color: SnaplyTheme.cardShadowColor, radius: 7, y: 2)
        }
        .buttonStyle(.plain)
    }
}

private struct CustomCollectionTile: View {
    let name: String
    let count: Int
    let delete: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: SnaplySpacing.sm) {
            Image(systemName: "folder.fill").foregroundStyle(SnaplyColors.accent).font(.title2)
            Text(name).font(SnaplyTypography.cardTitle).lineLimit(1)
            Text("\(count) screenshots").font(SnaplyTypography.caption).foregroundStyle(SnaplyColors.secondaryText)
        }
        .frame(maxWidth: .infinity, minHeight: 118, alignment: .leading)
        .padding(SnaplySpacing.sm)
        .background(SnaplyColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous))
        .contextMenu { Button("Delete Collection", role: .destructive, action: delete) }
    }
}
