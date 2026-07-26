import SwiftUI

struct CollectionsView: View {
    @Environment(AppState.self) private var appState
    @Environment(PhotoLibraryService.self) private var library
    @Environment(ScreenshotRepository.self) private var repository
    @State private var showsCreateCollection = false
    @State private var collectionName = ""
    @State private var validationMessage: String?
    private let columns = [GridItem(.flexible(), spacing: SnaplySpacing.sm), GridItem(.flexible(), spacing: SnaplySpacing.sm)]

    var body: some View {
        ZStack {
            SnaplyColors.primaryBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: SnaplySpacing.lg) {
                    HStack { Label("Collections", systemImage: "square.stack.3d.up.fill").font(SnaplyTypography.pageTitle); Spacer(); Button { showsCreateCollection = true } label: { Image(systemName: "plus") }.buttonStyle(IconCircleButtonStyle(tint: SnaplyColors.secondary, fill: SnaplyColors.secondaryLight)).accessibilityLabel("Create collection") }
                    if library.authorizationState == .authorized || library.authorizationState == .limited {
                        SectionHeader(title: "Favorites")
                        CollectionTile(title: "Favorites", count: repository.records.filter(\.isFavorite).count, symbol: "heart.fill", iconColor: SnaplyColors.primary, backgroundColor: SnaplyColors.primaryLight) { appState.open(.collection("Favorites")) }
                        SectionHeader(title: "My Collections")
                        if repository.collections.isEmpty { Text("Create a collection to keep screenshots together.").font(SnaplyTypography.body).foregroundStyle(SnaplyColors.secondaryText) }
                        LazyVGrid(columns: columns, spacing: SnaplySpacing.sm) {
                            ForEach(repository.collections) { collection in
                                CustomCollectionTile(name: collection.name, count: collection.records.filter(\.isAvailable).count) { repository.delete(collection) } action: { appState.open(.collection(collection.name)) }
                            }
                        }
                    } else { PermissionRequiredState(title: "Collections need screenshot access", message: "Allow access to add screenshots to local collections.") }
                }
                .padding(.horizontal, SnaplySpacing.md).padding(.bottom, SnaplySpacing.xl).frame(maxWidth: 720).frame(maxWidth: .infinity)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .alert("New collection", isPresented: $showsCreateCollection) {
            TextField("Collection name", text: $collectionName)
            Button("Create") { createCollection() }
            Button("Cancel", role: .cancel) { collectionName = "" }
        } message: { if let validationMessage { Text(validationMessage) } }
    }

    private func createCollection() {
        guard UserInputValidator.collectionName(collectionName) != nil else { validationMessage = "Collection names must be 1–\(UserInputValidator.maximumCollectionNameLength) characters."; return }
        guard repository.createCollection(named: collectionName) != nil else { validationMessage = "A collection with that name already exists."; return }
        collectionName = ""
    }
}

struct CollectionLibraryView: View {
    @Environment(AppState.self) private var appState
    @Environment(ScreenshotRepository.self) private var repository
    let name: String
    private var records: [ScreenshotRecord] { name == "Favorites" ? repository.records.filter(\.isFavorite) : repository.collections.first(where: { $0.name == name })?.records.filter(\.isAvailable) ?? [] }
    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: SnaplySpacing.md) {
            if records.isEmpty { EmptyStateView(symbol: name == "Favorites" ? "heart" : "folder", title: "No screenshots in \(name)", message: "Add screenshots from their detail view.") }
            else { LazyVGrid(columns: [GridItem(.adaptive(minimum: 105, maximum: 170), spacing: SnaplySpacing.xs)], spacing: SnaplySpacing.sm) { ForEach(records) { record in ScreenshotThumbnailCard(record: record, showsMetadata: true) { appState.presentScreenshotGallery(records: records, selected: record) } } } }
        }.padding(SnaplySpacing.md) }
        .background(SnaplyColors.primaryBackground).navigationTitle(name).navigationBarTitleDisplayMode(.inline)
    }
}

private struct CollectionTile: View {
    let title: String; let count: Int; let symbol: String; let iconColor: Color; let backgroundColor: Color; let action: () -> Void
    var body: some View { Button(action: action) { VStack(spacing: SnaplySpacing.sm) { Image(systemName: symbol).font(.system(size: 21, weight: .medium)).foregroundStyle(iconColor).frame(width: 54, height: 54).background(backgroundColor).clipShape(Circle()); Text(title).font(SnaplyTypography.cardTitle); Text("\(count) screenshots").font(SnaplyTypography.caption).foregroundStyle(SnaplyColors.secondaryText) }.padding(SnaplySpacing.md).frame(maxWidth: .infinity, minHeight: 150).background(SnaplyColors.cardBackground).clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous)).overlay { RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous).stroke(SnaplyColors.border.opacity(0.7), lineWidth: 1) } }.buttonStyle(.plain) }
}

private struct CustomCollectionTile: View {
    let name: String; let count: Int; let delete: () -> Void; let action: () -> Void
    var body: some View { Button(action: action) { VStack(alignment: .leading, spacing: SnaplySpacing.sm) { Image(systemName: "folder.fill").foregroundStyle(SnaplyColors.secondary).font(.title2); Text(name).font(SnaplyTypography.cardTitle).lineLimit(1); Text("\(count) screenshots").font(SnaplyTypography.caption).foregroundStyle(SnaplyColors.secondaryText) }.frame(maxWidth: .infinity, minHeight: 118, alignment: .leading).padding(SnaplySpacing.sm).background(SnaplyColors.cardBackground).clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous)).overlay { RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous).stroke(SnaplyColors.border.opacity(0.7), lineWidth: 1) } }.buttonStyle(.plain).contextMenu { Button("Delete Collection", role: .destructive, action: delete) } }
}
