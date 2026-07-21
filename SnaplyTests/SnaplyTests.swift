//
//  SnaplyTests.swift
//  SnaplyTests
//
//  Created by Sriharsha Tumu on 7/20/26.
//

import Testing
@testable import Snaply

@MainActor
struct SnaplyTests {

    @Test func naturalLanguageSearchFindsWiFiScreenshot() async throws {
        let service = MockSearchService()
        let results = try await service.search(
            query: "Wi-Fi password",
            screenshots: MockData.screenshots
        )

        #expect(results.first?.screenshot.category == .wifi)
        #expect(results.first?.matchedTerms.contains("password") == true)
    }

    @Test func duplicateServiceProvidesSelectedCandidates() async throws {
        let groups = try await MockDuplicateDetectionService()
            .findDuplicates(in: MockData.screenshots)

        #expect(!groups.isEmpty)
        #expect(groups.contains { !$0.selectedItemIDs.isEmpty })
    }

}
