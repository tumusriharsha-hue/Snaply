import SwiftUI

struct LegalDocumentView: View {
    let document: LegalDocument
    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: SnaplySpacing.lg) {
            Text(document.rawValue).font(SnaplyTypography.pageTitle)
            Text("Last updated: \(document.updated)").font(SnaplyTypography.caption).foregroundStyle(SnaplyColors.secondaryText)
            ForEach(Array(document.sections.enumerated()), id: \.offset) { _, section in
                VStack(alignment: .leading, spacing: SnaplySpacing.xs) { Text(section.0).font(SnaplyTypography.sectionHeading); Text(section.1).font(SnaplyTypography.body).foregroundStyle(SnaplyColors.primaryText) }
            }
        }.padding(SnaplySpacing.md).frame(maxWidth: 680, alignment: .leading) }
        .background(SnaplyColors.primaryBackground).navigationTitle(document.rawValue).navigationBarTitleDisplayMode(.inline)
    }
}
