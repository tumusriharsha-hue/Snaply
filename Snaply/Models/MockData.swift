import Foundation

enum MockData {
    static let screenshots: [ScreenshotItem] = [
        ScreenshotItem(
            title: "Guest Wi-Fi Settings",
            createdAt: .now.addingTimeInterval(-8_400),
            category: .wifi,
            extractedText: "Guest Wi-Fi\nNetwork: Harbor_Guest\nPassword: welcome-2026\nSecurity: WPA2",
            sourceApp: "Settings",
            isFavorite: true,
            artwork: .wifi
        ),
        ScreenshotItem(
            title: "Le Bernardin Reservation",
            createdAt: .now.addingTimeInterval(-92_000),
            category: .food,
            extractedText: "Reservation confirmed. Table for four at 7:30 PM. 155 West 51st Street, New York, NY.",
            sourceApp: "Safari",
            artwork: .reservation
        ),
        ScreenshotItem(
            title: "Office Supply Receipt",
            createdAt: .now.addingTimeInterval(-180_000),
            category: .receipts,
            extractedText: "Office Market. Notebook, pens, and printer paper. Total: $48.62.",
            sourceApp: "Photos",
            artwork: .receipt
        ),
        ScreenshotItem(
            title: "Flight Confirmation",
            createdAt: .now.addingTimeInterval(-270_000),
            category: .travel,
            extractedText: "Flight 284 to Seattle. Boarding 8:20 AM. Gate C14.",
            sourceApp: "Mail",
            artwork: .note
        ),
        ScreenshotItem(
            title: "Tennis Clinic",
            createdAt: .now.addingTimeInterval(-360_000),
            category: .events,
            extractedText: "Saturday tennis clinic at Lakeview Courts. Starts at 10:00 AM.",
            sourceApp: "Messages",
            artwork: .calendar
        ),
        ScreenshotItem(
            title: "Lemon Pasta Recipe",
            createdAt: .now.addingTimeInterval(-460_000),
            category: .food,
            extractedText: "Lemon pasta: spaghetti, lemon, parmesan, olive oil, and basil.",
            sourceApp: "Safari",
            artwork: .recipe
        ),
        ScreenshotItem(
            title: "Desk Lamp",
            createdAt: .now.addingTimeInterval(-520_000),
            category: .shopping,
            extractedText: "Adjustable LED desk lamp, warm white, $39.00.",
            sourceApp: "Safari",
            artwork: .product
        ),
        ScreenshotItem(
            title: "Study Notes",
            createdAt: .now.addingTimeInterval(-620_000),
            category: .school,
            extractedText: "Biology review: cell structure and energy transfer.",
            sourceApp: "Notes",
            artwork: .note
        ),
        ScreenshotItem(
            title: "Weekend Forecast",
            createdAt: .now.addingTimeInterval(-720_000),
            category: .travel,
            extractedText: "Saturday 72°, mostly sunny. Sunday 68°, light rain.",
            sourceApp: "Weather",
            artwork: .weather
        ),
        ScreenshotItem(
            title: "Design Inspiration",
            createdAt: .now.addingTimeInterval(-820_000),
            category: .memes,
            extractedText: "A calm workspace with warm wood and natural light.",
            sourceApp: "Social",
            artwork: .social
        )
    ]

    static let duplicateGroups: [DuplicateGroup] = [
        DuplicateGroup(
            title: "Office Receipts",
            items: Array(screenshots[2...4]),
            recoverableBytes: 12_000_000,
            selectedItemIDs: Set(screenshots[3...4].map(\.id))
        ),
        DuplicateGroup(
            title: "Saved Inspiration",
            items: [screenshots[9], screenshots[6]],
            recoverableBytes: 8_000_000,
            selectedItemIDs: [screenshots[6].id]
        )
    ]
}
