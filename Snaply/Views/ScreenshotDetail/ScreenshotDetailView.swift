import SwiftUI
import UIKit

struct ScreenshotDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState
    let item: ScreenshotItem

    @State private var isFavorite: Bool
    @State private var showsDeleteConfirmation = false
    @State private var copiedText = false
    @State private var informationMessage: String?

    init(item: ScreenshotItem) {
        self.item = item
        _isFavorite = State(initialValue: item.isFavorite)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                hero

                VStack(alignment: .leading, spacing: SnaplySpacing.md) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(item.title)
                            .font(SnaplyTypography.sectionHeading)
                        Spacer()
                        Text(item.createdAt, style: .date)
                            .font(SnaplyTypography.caption)
                            .foregroundStyle(SnaplyColors.secondaryText)
                    }

                    DetailMetadata(item: item)

                    HStack {
                        Text("Extracted Text")
                            .font(SnaplyTypography.sectionHeading)
                        Spacer()
                        Button {
                            UIPasteboard.general.string = item.extractedText
                            copiedText = true
                        } label: {
                            Label(copiedText ? "Copied" : "Copy All", systemImage: copiedText ? "checkmark" : "doc.on.doc")
                                .font(SnaplyTypography.label)
                        }
                    }

                    Text(item.extractedText)
                        .font(SnaplyTypography.body)
                        .foregroundStyle(SnaplyColors.primaryText)
                        .textSelection(.enabled)
                        .padding(SnaplySpacing.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(SnaplyColors.primaryBackground)
                        .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous)
                                .stroke(SnaplyColors.border)
                        }

                    HStack {
                        ShareLink(item: item.extractedText) {
                            DetailAction(symbol: "square.and.arrow.up", title: "Share")
                        }
                        Menu {
                            ForEach(appState.customCollections, id: \.self) { collection in
                                Button(collection, systemImage: "folder") { appState.move(item, to: collection) }
                            }
                        } label: { DetailActionLabel(symbol: "folder", title: "Move") }
                        DetailAction(symbol: "trash", title: "Delete", isDestructive: true) {
                            showsDeleteConfirmation = true
                        }
                    }
                    .padding(.top, SnaplySpacing.xs)
                }
                .padding(SnaplySpacing.md)
                .background(SnaplyColors.cardBackground)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24))
                .offset(y: -22)
                .padding(.bottom, -22)
            }
        }
        .ignoresSafeArea(edges: .top)
        .background(SnaplyColors.primaryBackground)
        .toolbar(.hidden, for: .navigationBar)
        .confirmationDialog("Delete this screenshot?", isPresented: $showsDeleteConfirmation) {
            Button("Delete Screenshot", role: .destructive) { appState.delete(item); dismiss() }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Snaply", isPresented: Binding(
            get: { informationMessage != nil },
            set: { if !$0 { informationMessage = nil } }
        )) {
            Button("Done", role: .cancel) { informationMessage = nil }
        } message: {
            Text(informationMessage ?? "")
        }
    }

    private var hero: some View {
        ZStack(alignment: .top) {
            ScreenshotArtwork(kind: item.artwork)
                .frame(maxWidth: .infinity)
                .frame(height: 430)

            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
                .accessibilityLabel("Back")

                Spacer()

                Button { isFavorite.toggle(); appState.toggleFavorite(item) } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.headline)
                        .foregroundStyle(isFavorite ? Color.white : .primary)
                        .frame(width: 44, height: 44)
                        .background(isFavorite ? SnaplyColors.accent : Color.white.opacity(0.85))
                        .clipShape(Circle())
                }
                .accessibilityLabel(isFavorite ? "Remove favorite" : "Add favorite")

            }
            .padding(.horizontal, SnaplySpacing.md)
            .padding(.top, 56)
        }
    }
}

private struct DetailMetadata: View {
    let item: ScreenshotItem
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            DetailMetadataRow(label: "Source app", value: item.sourceApp ?? "Photos")
            DetailMetadataRow(label: "Category", value: item.category.rawValue)
        }
        .font(SnaplyTypography.caption)
    }
}

private struct DetailMetadataRow: View {
    let label: String
    let value: String
    var body: some View { HStack { Text(label).foregroundStyle(SnaplyColors.secondaryText); Spacer(); Text(value) } }
}

private struct DetailAction: View {
    let symbol: String
    let title: String
    var isDestructive = false
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .medium))
                Text(title)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
            }
            .foregroundStyle(isDestructive ? SnaplyColors.destructive : SnaplyColors.primaryText)
            .frame(maxWidth: .infinity, minHeight: 54)
        }
        .buttonStyle(.plain)
    }
}

private struct DetailActionLabel: View {
    let symbol: String
    let title: String
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: symbol).font(.system(size: 18, weight: .medium))
            Text(title).font(.system(size: 10, weight: .medium, design: .rounded))
        }
        .foregroundStyle(SnaplyColors.primaryText)
        .frame(maxWidth: .infinity, minHeight: 54)
    }
}
