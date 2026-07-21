import SwiftUI

struct AppRootView: View {
    @State private var appState = AppState()

    var body: some View {
        Group {
            switch appState.stage {
            case .onboarding:
                OnboardingView {
                    appState.finishOnboarding()
                }
            case .processing:
                ProcessingView {
                    appState.enterApp()
                }
            case .ready:
                MainTabView()
            }
        }
        .environment(appState)
        .preferredColorScheme(.light)
        .tint(SnaplyColors.accent)
    }
}

#Preview {
    AppRootView()
}
