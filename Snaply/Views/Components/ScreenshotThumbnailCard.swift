import SwiftUI

struct ScreenshotThumbnailCard: View {
    let item: ScreenshotItem
    var showsMetadata = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: SnaplySpacing.xs) {
                ScreenshotArtwork(kind: item.artwork)
                    .aspectRatio(0.72, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))

                if showsMetadata {
                    Text(item.title)
                        .font(SnaplyTypography.cardTitle)
                        .foregroundStyle(SnaplyColors.primaryText)
                        .lineLimit(1)
                    Text(item.category.rawValue)
                        .font(SnaplyTypography.caption)
                        .foregroundStyle(SnaplyColors.secondaryText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(item.title), \(item.category.rawValue)")
    }
}
