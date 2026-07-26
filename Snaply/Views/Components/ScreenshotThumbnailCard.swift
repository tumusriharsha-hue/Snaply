import SwiftUI

struct ScreenshotThumbnailCard: View {
    let record: ScreenshotRecord
    var showsMetadata = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: SnaplySpacing.xs) {
                ScreenshotThumbnailView(assetIdentifier: record.assetIdentifier, size: CGSize(width: 180, height: 250))
                    .aspectRatio(CGFloat(record.pixelWidth) / max(CGFloat(record.pixelHeight), 1), contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
                if showsMetadata {
                    Text(record.displayDate, format: .dateTime.month().day().year())
                        .font(SnaplyTypography.caption)
                        .foregroundStyle(SnaplyColors.secondaryText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Screenshot from \(record.displayDate.formatted(date: .long, time: .shortened))")
    }
}
