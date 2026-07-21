import SwiftUI

struct ProcessingView: View {
    let onExplore: () -> Void
    @State private var progress = 0.45

    var body: some View {
        ZStack {
            SnaplyColors.primaryBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: SnaplySpacing.xl) {
                    Spacer(minLength: 40)

                    ZStack {
                        Circle()
                            .stroke(SnaplyColors.accentSoft, lineWidth: 10)
                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(SnaplyColors.accent, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        Image(systemName: "sparkles")
                            .font(.system(size: 30, weight: .semibold))
                            .foregroundStyle(SnaplyColors.accent)
                    }
                    .frame(width: 90, height: 90)
                    .accessibilityLabel("Analysis 45 percent complete")

                    VStack(spacing: SnaplySpacing.xs) {
                        Text("Analyzing your library...")
                            .font(SnaplyTypography.pageTitle)
                        Text("We’re organizing your screenshots to make them easily searchable.")
                            .font(SnaplyTypography.body)
                            .foregroundStyle(SnaplyColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }

                    VStack(spacing: 0) {
                        HStack {
                            Text("Overall Progress")
                                .font(SnaplyTypography.cardTitle)
                            Spacer()
                            Text("45%")
                                .font(SnaplyTypography.label)
                                .foregroundStyle(SnaplyColors.accent)
                        }
                        ProgressView(value: progress)
                            .tint(SnaplyColors.accent)
                            .padding(.vertical, SnaplySpacing.md)

                        ProcessingStep(symbol: "checkmark.circle.fill", title: "Finding screenshots", status: "Done", state: .done)
                        ProcessingStep(symbol: "text.viewfinder", title: "Extracting text", status: "", state: .active)
                        ProcessingStep(symbol: "square.grid.2x2", title: "Organizing categories", status: "Waiting", state: .waiting)
                        ProcessingStep(symbol: "doc.on.doc", title: "Detecting duplicates", status: "Waiting", state: .waiting)
                    }
                    .padding(SnaplySpacing.md)
                    .background(SnaplyColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: SnaplyCornerRadius.card, style: .continuous)
                            .stroke(SnaplyColors.border)
                    }

                    Spacer(minLength: 20)

                    VStack(spacing: SnaplySpacing.xs) {
                        PrimaryButton(title: "Explore while we work", symbol: "arrow.right", action: onExplore)
                        Text("You can start using Snaply now.\nFull search will be available shortly.")
                            .font(SnaplyTypography.caption)
                            .foregroundStyle(SnaplyColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, SnaplySpacing.lg)
                .padding(.bottom, SnaplySpacing.xl)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
        }
    }
}

private struct ProcessingStep: View {
    enum State { case done, active, waiting }

    let symbol: String
    let title: String
    let status: String
    let state: State

    var body: some View {
        HStack(spacing: SnaplySpacing.sm) {
            Image(systemName: symbol)
                .foregroundStyle(state == .waiting ? SnaplyColors.secondaryText.opacity(0.5) : SnaplyColors.accent)
                .frame(width: 26, height: 26)
                .background(state == .waiting ? SnaplyColors.border.opacity(0.5) : SnaplyColors.accentSoft)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(title)
                        .font(SnaplyTypography.body)
                        .foregroundStyle(state == .waiting ? SnaplyColors.secondaryText : SnaplyColors.primaryText)
                    Spacer()
                    if !status.isEmpty {
                        Text(status).font(SnaplyTypography.caption)
                    }
                }
                if state == .active {
                    ProgressView(value: 0.62)
                        .tint(SnaplyColors.accent)
                }
            }
        }
        .padding(.vertical, 9)
    }
}
