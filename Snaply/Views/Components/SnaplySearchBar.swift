import SwiftUI

struct SnaplySearchBar: View {
    @Binding var text: String
    var placeholder = "Search your screenshots..."
    var onSubmit: () -> Void = {}

    var body: some View {
        HStack(spacing: SnaplySpacing.xs) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(SnaplyColors.secondaryText)

            TextField(placeholder, text: $text)
                .font(SnaplyTypography.body)
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .onSubmit(onSubmit)

            if text.isEmpty {
                Image(systemName: "mic.fill")
                    .foregroundStyle(SnaplyColors.secondaryText)
                    .accessibilityLabel("Voice search")
            } else {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(SnaplyColors.secondaryText)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, SnaplySpacing.sm)
        .frame(minHeight: 46)
        .background(SnaplyColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: SnaplyCornerRadius.control, style: .continuous)
                .stroke(SnaplyColors.border, lineWidth: 1)
        }
    }
}
