import SwiftUI

struct CollectionsView: View {
    @Environment(AppState.self) private var appState
    @State private var searchText = ""
    @State private var showsCreateCollection = false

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

                    SnaplySearchBar(text: $searchText, placeholder: "Search collections...")

                    SectionHeader(title: "✨ Smart Collections")

                    HStack(spacing: SnaplySpacing.sm) {
                        SmartCollectionCard(
                            title: "Recipes",
                            subtitle: "42 items • Updated 2h ago",
                            category: .food,
                            items: Array(appState.screenshots.filter { $0.category == .food }.prefix(4))
                        ) {
                            appState.open(.category(.food))
                        }
                        SmartCollectionCard(
                            title: "Tennis Clinic",
                            subtitle: "18 items • Last week",
                            category: .events,
                            items: Array(appState.screenshots.filter { $0.category == .events }.prefix(4))
                        ) {
                            appState.open(.category(.events))
                        }
                    }

                    SectionHeader(title: "My Collections")

                    LazyVGrid(columns: columns, spacing: SnaplySpacing.sm) {
                        CollectionTile(title: "College Applications", count: 8, symbol: "graduationcap", color: SnaplyColors.lilac) {
                            appState.open(.category(.school))
                        }
                        CollectionTile(title: "Important Codes", count: 24, symbol: "key", color: SnaplyColors.pink) {
                            appState.open(.category(.wifi))
                        }
                        CollectionTile(title: "Tax Receipts 2026", count: 156, symbol: "receipt", color: SnaplyColors.peach) {
                            appState.open(.category(.receipts))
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
        .alert("Create a collection", isPresented: $showsCreateCollection) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Custom collection creation is ready for the future Photos integration.")
        }
    }
}

private struct SmartCollectionCard: View {
    let title: String
    let subtitle: String
    let category: ScreenshotCategory
    let items: [ScreenshotItem]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: SnaplySpacing.xs) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 3) {
                    if items.isEmpty {
                        ForEach(0..<4, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 5)
                                .fill(category.color)
                                .frame(height: 48)
                                .overlay { Image(systemName: category.symbol).foregroundStyle(SnaplyColors.accent) }
                        }
                    } else {
                        ForEach(items) { item in
                            ScreenshotArtwork(kind: item.artwork)
                                .frame(height: 48)
                                .clipShape(RoundedRectangle(cornerRadius: 5))
                        }
                    }
                }

                Text(title)
                    .font(SnaplyTypography.cardTitle)
                    .foregroundStyle(SnaplyColors.primaryText)
                Text(subtitle)
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(SnaplyColors.secondaryText)
                    .lineLimit(1)
            }
            .padding(SnaplySpacing.xs)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(SnaplyColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
            .shadow(color: SnaplyTheme.cardShadowColor, radius: 6, y: 2)
        }
        .buttonStyle(.plain)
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
