import SwiftUI

struct SectionHeader: View {
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(SnaplyTypography.sectionHeading)
                .foregroundStyle(SnaplyColors.primaryText)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle.uppercased(), action: action)
                    .font(SnaplyTypography.label)
                    .foregroundStyle(SnaplyColors.primary)
            }
        }
    }
}
