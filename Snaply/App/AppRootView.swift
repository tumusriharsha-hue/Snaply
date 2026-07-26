import SwiftUI
import UIKit
import SwiftData

struct AppRootView: View {
    @State private var appState = AppState()
    @State private var library = PhotoLibraryService()
    @State private var repository = ScreenshotRepository()
    @State private var indexer: ScreenshotIndexService?
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("didDismissPhotoEducation") private var didDismissPhotoEducation = false

    init() {
        let isUITestReset = ProcessInfo.processInfo.arguments.contains("--uitesting-reset")
        if isUITestReset {
            UserDefaults.standard.removeObject(forKey: "didDismissPhotoEducation")
        }
        _didDismissPhotoEducation = AppStorage(wrappedValue: false, "didDismissPhotoEducation")
    }

    var body: some View {
        ZStack {
            if let indexer {
                MainTabView().environment(indexer)
            } else {
                ProgressView("Preparing Snaply…")
            }
            if scenePhase != .active {
                AppPrivacyCover()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
            .environment(appState)
            .environment(library)
            .environment(repository)
            .sheet(isPresented: permissionEducationBinding) {
                PhotoPermissionEducationView(
                    requestAccess: { await library.requestAccess() },
                    notNow: { didDismissPhotoEducation = true }
                )
                .interactiveDismissDisabled()
            }
            .task {
                repository.configure(context: modelContext)
                let service = ScreenshotIndexService(library: library, repository: repository)
                service.configure(context: modelContext)
                indexer = service
                await library.refreshAuthorizationAndAssets()
                service.requestIndex()
            }
            .onChange(of: library.libraryChangeGeneration) { _, _ in indexer?.requestIndex() }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                Task { await library.refreshAuthorizationAndAssets(); indexer?.requestIndex() }
            }
            .animation(.easeInOut(duration: 0.15), value: scenePhase)
            .tint(SnaplyColors.primary)
    }

    private var permissionEducationBinding: Binding<Bool> {
        Binding(
            get: { library.authorizationState == .notDetermined && !didDismissPhotoEducation },
            set: { if !$0 { didDismissPhotoEducation = true } }
        )
    }
}

#Preview {
    AppRootView()
}
