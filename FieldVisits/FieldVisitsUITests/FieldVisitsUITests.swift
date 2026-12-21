import XCTest

final class FieldVisitsUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLogVisitAndRetrySync() throws {
        let app = XCUIApplication()
        app.launch()

        let shopName = "Corner Shop \(UUID().uuidString.prefix(6))"
        let addVisitButton = app.buttons["addVisitButton"]
        XCTAssertTrue(addVisitButton.waitForExistence(timeout: 5))
        addVisitButton.tap()

        let shopNameField = app.textFields["shopNameField"]
        XCTAssertTrue(shopNameField.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["shopPhotoPicker"].exists)
        shopNameField.tap()
        shopNameField.typeText(shopName)

        let saveButton = app.buttons["saveVisitButton"]
        XCTAssertTrue(saveButton.isEnabled)
        saveButton.tap()

        XCTAssertTrue(app.staticTexts[shopName].waitForExistence(timeout: 5))
        let retryButton = app.buttons["Retry sync for \(shopName)"]
        XCTAssertTrue(retryButton.waitForExistence(timeout: 5))
        retryButton.tap()

        XCTAssertTrue(app.staticTexts["Synced"].waitForExistence(timeout: 5))
    }
}
