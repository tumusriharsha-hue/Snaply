import XCTest

final class SnaplyUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }

    @MainActor
    func testPermissionEducationCanBeDeferred() throws {
        let app = XCUIApplication()
        app.launchArguments.append("--uitesting-reset")
        app.launch()

        let notNow = app.buttons["Not Now"]
        XCTAssertTrue(notNow.waitForExistence(timeout: 5))
        notNow.tap()

        XCTAssertTrue(app.staticTexts["Screenshot access is not set up"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) { XCUIApplication().launch() }
    }
}
