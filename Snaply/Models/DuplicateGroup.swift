import Foundation

struct DuplicateGroup: Identifiable, Hashable {
    let id: UUID
    let title: String
    let items: [ScreenshotItem]
    let recoverableBytes: Int
    var selectedItemIDs: Set<UUID>

    init(
        id: UUID = UUID(),
        title: String,
        items: [ScreenshotItem],
        recoverableBytes: Int,
        selectedItemIDs: Set<UUID> = []
    ) {
        self.id = id
        self.title = title
        self.items = items
        self.recoverableBytes = recoverableBytes
        self.selectedItemIDs = selectedItemIDs
    }
}
