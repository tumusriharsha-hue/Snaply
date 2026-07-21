import SwiftUI

struct DuplicateCleanupView: View {
    @State private var groups = MockData.duplicateGroups
    @State private var showsCleanupConfirmation = false
    @State private var cleanedMessage: String?
    @State private var lastCleanupCount = 0

    private var selectedCount: Int {
        groups.reduce(0) { $0 + $1.selectedItemIDs.count }
    }

    private var selectedBytes: Int {
        groups.reduce(0) { total, group in
            guard !group.items.isEmpty else { return total }
            return total + (group.recoverableBytes / group.items.count) * group.selectedItemIDs.count
        }
    }

    var body: some View {
        ZStack {
            SnaplyColors.primaryBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: SnaplySpacing.lg) {
                    VStack(spacing: SnaplySpacing.sm) {
                        Image(systemName: "broom.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(SnaplyColors.accent)
                            .frame(width: 64, height: 64)
                            .background(SnaplyColors.accentSoft)
                            .clipShape(Circle())

                        Text("126 MB can be recovered")
                            .font(SnaplyTypography.pageTitle)
                            .multilineTextAlignment(.center)
                        Text("We found clusters of identical or highly similar screenshots. Review and delete the extras to free up space.")
                            .font(SnaplyTypography.body)
                            .foregroundStyle(SnaplyColors.secondaryText)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 390)

                        Button {
                            selectAllDuplicates()
                        } label: {
                            Label("Select All", systemImage: "checklist")
                                .font(SnaplyTypography.label)
                                .padding(.horizontal, SnaplySpacing.md)
                                .frame(height: 34)
                                .background(SnaplyColors.border)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, SnaplySpacing.md)

                    ForEach($groups) { $group in
                        DuplicateGroupCard(group: $group)
                    }

                    if let cleanedMessage {
                        HStack {
                            Label(cleanedMessage, systemImage: "checkmark.circle.fill")
                            Spacer()
                            Button("Undo Last Cleanup") { undoLastCleanup() }
                        }
                        .font(SnaplyTypography.body)
                        .foregroundStyle(SnaplyColors.success)
                        .padding(SnaplySpacing.md)
                    }
                }
                .padding(SnaplySpacing.md)
                .padding(.bottom, 90)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Duplicate Cleanup")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            if selectedCount > 0 {
                PrimaryButton(
                    title: "Delete Selected (\(selectedCount))",
                    symbol: "trash"
                ) {
                    showsCleanupConfirmation = true
                }
                .padding(.horizontal, SnaplySpacing.md)
                .padding(.vertical, SnaplySpacing.xs)
                .background(.ultraThinMaterial)
            }
        }
        .confirmationDialog("Remove selected duplicates?", isPresented: $showsCleanupConfirmation) {
            Button("Remove \(selectedCount) Items", role: .destructive) { cleanSelected() }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func selectAllDuplicates() {
        for index in groups.indices {
            groups[index].selectedItemIDs = Set(groups[index].items.dropFirst().map(\.id))
        }
    }

    private func cleanSelected() {
        let count = selectedCount
        lastCleanupCount = count
        for index in groups.indices {
            groups[index].selectedItemIDs.removeAll()
        }
        cleanedMessage = "\(count) duplicates moved to Trash."
    }

    private func undoLastCleanup() {
        guard lastCleanupCount > 0 else { return }
        selectAllDuplicates()
        cleanedMessage = "Cleanup restored. Review your selections."
        lastCleanupCount = 0
    }
}

private struct DuplicateGroupCard: View {
    @Binding var group: DuplicateGroup

    var body: some View {
        VStack(alignment: .leading, spacing: SnaplySpacing.sm) {
            HStack {
                VStack(alignment: .leading) {
                    Text(group.title)
                        .font(SnaplyTypography.cardTitle)
                    Text("\(group.items.count) items • \(group.recoverableBytes.formattedMegabytes)")
                        .font(SnaplyTypography.caption)
                        .foregroundStyle(SnaplyColors.secondaryText)
                }
                Spacer()
                Text("Review")
                    .font(SnaplyTypography.label)
                    .foregroundStyle(SnaplyColors.accent)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: SnaplySpacing.xs) {
                    ForEach(group.items) { item in
                        Button {
                            toggle(item)
                        } label: {
                            ScreenshotArtwork(kind: item.artwork)
                                .frame(width: 104, height: 145)
                                .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
                                .overlay(alignment: .topTrailing) {
                                    Image(systemName: group.selectedItemIDs.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                        .font(.title3)
                                        .foregroundStyle(group.selectedItemIDs.contains(item.id) ? SnaplyColors.accent : .white)
                                        .background(Circle().fill(.white))
                                        .padding(6)
                                }
                                .overlay {
                                    RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous)
                                        .stroke(group.selectedItemIDs.contains(item.id) ? SnaplyColors.accent : .clear, lineWidth: 2)
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(item.title), \(group.selectedItemIDs.contains(item.id) ? "selected" : "not selected")")
                    }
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

    private func toggle(_ item: ScreenshotItem) {
        if group.selectedItemIDs.contains(item.id) {
            group.selectedItemIDs.remove(item.id)
        } else {
            group.selectedItemIDs.insert(item.id)
        }
    }
}

private extension Int {
    var formattedMegabytes: String {
        String(format: "%.0f MB", Double(self) / 1_000_000)
    }
}
