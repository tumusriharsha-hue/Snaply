import SwiftUI

struct SnaplyTabBar: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        HStack {
            ForEach(AppTab.allCases) { tab in
                Button {
                    appState.select(tab)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 18, weight: .medium))
                        Text(tab.rawValue)
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                    }
                    .foregroundStyle(appState.selectedTab == tab ? SnaplyColors.primary : SnaplyColors.secondaryText)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .background {
                        if appState.selectedTab == tab {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(SnaplyColors.primaryLight)
                                .padding(.horizontal, 7)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.rawValue)
                .accessibilityAddTraits(appState.selectedTab == tab ? .isSelected : [])
            }
        }
        .padding(.horizontal, SnaplySpacing.xs)
        .padding(.top, 6)
        .background(SnaplyColors.elevatedSurface)
        .overlay(alignment: .top) { Rectangle().fill(SnaplyColors.divider).frame(height: 1) }
    }
}
