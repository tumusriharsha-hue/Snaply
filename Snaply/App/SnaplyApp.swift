import SwiftUI
import SwiftData

@main
struct SnaplyApp: App {
    var body: some Scene {
        WindowGroup {
            AppRootView()
        }
        .modelContainer(for: [ScreenshotRecord.self, ScreenshotCollection.self])
    }
}
