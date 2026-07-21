import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var appState
    @State private var searchText = ""
    @State private var showsGrid = true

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
                    brandHeader

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Good Morning")
                            .font(SnaplyTypography.pageTitle)
                        Text("2,438 screenshots organized, 83 duplicates found.")
                            .font(SnaplyTypography.caption)
                            .foregroundStyle(SnaplyColors.secondaryText)
                    }

                    SnaplySearchBar(text: $searchText) {
                        appState.selectedTab = .search
                    }

                    VStack(spacing: SnaplySpacing.xs) {
                        HomeActionCard(
                            symbol: "photo.stack",
                            title: "Duplicate Cleanup",
                            subtitle: "83 items • Save 142 MB",
                            tint: SnaplyColors.peach,
                            action: { appState.open(.duplicates) }
                        )
                        HomeActionCard(
                            symbol: "viewfinder",
                            title: "Scan Recent",
                            subtitle: "42 unorganized items",
                            tint: SnaplyColors.accentBright,
                            isProminent: true,
                            action: { appState.stage = .processing }
                        )
                    }

                    SectionHeader(title: "Smart Categories", actionTitle: "See All") {
                        appState.selectedTab = .collections
                    }

                    LazyVGrid(columns: columns, spacing: SnaplySpacing.xs) {
                        ForEach([ScreenshotCategory.receipts, .travel, .shopping]) { category in
                            CategoryCard(category: category, count: count(for: category)) {
                                appState.open(.category(category))
                            }
                        }
                    }

                    SectionHeader(title: "Recent")

                    LazyVGrid(columns: showsGrid ? columns : [GridItem(.flexible())], spacing: SnaplySpacing.xs) {
                        ForEach(appState.screenshots.prefix(9)) { item in
                            ScreenshotThumbnailCard(item: item, showsMetadata: !showsGrid) {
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

    private var brandHeader: some View {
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
            Button {
                withAnimation { showsGrid.toggle() }
            } label: {
                Image(systemName: showsGrid ? "square.grid.2x2" : "list.bullet")
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(showsGrid ? "Show list" : "Show grid")
        }
    }

    private func count(for category: ScreenshotCategory) -> Int {
        let base = appState.screenshots.filter { $0.category == category }.count
        return max(base * 58, base)
    }
}

private struct HomeActionCard: View {
    let symbol: String
    let title: String
    let subtitle: String
    let tint: Color
    var isProminent = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: SnaplySpacing.sm) {
                Image(systemName: symbol)
                    .font(.system(size: 21, weight: .semibold))
                    .frame(width: 42, height: 42)
                    .background(isProminent ? Color.white.opacity(0.18) : tint)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(SnaplyTypography.cardTitle)
                    Text(subtitle).font(SnaplyTypography.caption)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
            }
            .foregroundStyle(isProminent ? Color.white : SnaplyColors.primaryText)
            .padding(.horizontal, SnaplySpacing.sm)
            .frame(minHeight: 64)
            .background(isProminent ? SnaplyColors.accentBright : SnaplyColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous))
            .shadow(color: SnaplyTheme.cardShadowColor, radius: 7, y: 2)
        }
        .buttonStyle(.plain)
    }
}
