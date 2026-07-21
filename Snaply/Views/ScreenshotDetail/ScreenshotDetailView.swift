import SwiftUI

struct ScreenshotDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let item: ScreenshotItem

    @State private var isFavorite: Bool
    @State private var showsAIAnswer = false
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

                    HStack {
                        FilterChip(title: item.category.rawValue, symbol: item.category.symbol, isSelected: true)
                        FilterChip(title: "Upcoming", symbol: "calendar")
                    }

                    Button {
                        showsAIAnswer = true
                    } label: {
                        HStack {
                            Image(systemName: "sparkles")
                            Text("Ask AI about this")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .font(SnaplyTypography.cardTitle)
                        .foregroundStyle(SnaplyColors.accent)
                        .padding(.horizontal, SnaplySpacing.sm)
                        .frame(minHeight: 52)
                        .background(SnaplyColors.accentSoft.opacity(0.68))
                        .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous)
                                .stroke(SnaplyColors.accent.opacity(0.25))
                        }
                    }
                    .buttonStyle(.plain)

                    HStack {
                        Text("Extracted Text")
                            .font(SnaplyTypography.sectionHeading)
                        Spacer()
                        Button {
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
                        DetailAction(symbol: "doc.text", title: "Text") {
                            informationMessage = "The extracted text is selected and ready to review."
                        }
                        DetailAction(symbol: "folder", title: "Move") {
                            informationMessage = "Choose a collection from the Collections tab to move this screenshot."
                        }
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
        .alert("Snaply AI", isPresented: $showsAIAnswer) {
            Button("Done", role: .cancel) {}
        } message: {
            Text("This screenshot contains \(item.category.rawValue.lowercased()) information. The most useful detail is: \(item.extractedText)")
        }
        .confirmationDialog("Delete this screenshot?", isPresented: $showsDeleteConfirmation) {
            Button("Delete Screenshot", role: .destructive) { dismiss() }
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

                Button { isFavorite.toggle() } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.headline)
                        .foregroundStyle(isFavorite ? Color.white : .primary)
                        .frame(width: 44, height: 44)
                        .background(isFavorite ? SnaplyColors.accent : Color.white.opacity(0.85))
                        .clipShape(Circle())
                }
                .accessibilityLabel(isFavorite ? "Remove favorite" : "Add favorite")

                Menu {
                    Button("Show in Photos", systemImage: "photo") {
                        informationMessage = "Photos integration is not connected yet."
                    }
                    Button("Edit details", systemImage: "pencil") {
                        informationMessage = "Metadata editing will be available with the screenshot library service."
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
                .accessibilityLabel("More actions")
            }
            .padding(.horizontal, SnaplySpacing.md)
            .padding(.top, 56)
        }
    }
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
