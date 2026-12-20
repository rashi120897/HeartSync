import XCTest

final class SampleAppiOSUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testDiscoverShowsFirstProfile() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-useMockData"]
        app.launch()

        let screen = app.descendants(matching: .any)["discover.screen"]
        XCTAssertTrue(screen.waitForExistence(timeout: 10), "Discover should appear on launch")

        let card = app.descendants(matching: .any)["discover.card.AAAAAAAA-1111-2222-3333-444444444444"]
        XCTAssertTrue(card.waitForExistence(timeout: 10), "First mock profile should be visible")
        XCTAssertTrue(
            app.staticTexts["Kyle, 26"].waitForExistence(timeout: 5), "Discover should show the first profile name")

        card.swipeRight()
        XCTAssertTrue(
            app.staticTexts["Maya, 28"].waitForExistence(timeout: 5), "Swiping right should show the next profile")

        let maya = app.descendants(matching: .any)["discover.card.BBBBBBBB-1111-2222-3333-444444444444"]
        XCTAssertTrue(maya.waitForExistence(timeout: 5), "Second profile card should be visible")
        maya.swipeLeft()
        XCTAssertTrue(
            app.staticTexts["Jordan, 24"].waitForExistence(timeout: 5), "Swiping left should show the next profile")

        app.buttons["discover.pass"].tap()
        XCTAssertTrue(app.staticTexts["Sam, 30"].waitForExistence(timeout: 5), "Pass should show the next profile")

        app.terminate()
        app.launch()
        XCTAssertTrue(
            app.staticTexts["Kyle, 26"].waitForExistence(timeout: 10), "Relaunch should show the first profile")

        app.buttons["discover.like"].tap()
        XCTAssertTrue(app.staticTexts["Maya, 28"].waitForExistence(timeout: 5), "Like should show the next profile")

        app.buttons["discover.superLike"].tap()
        XCTAssertTrue(
            app.staticTexts["Jordan, 24"].waitForExistence(timeout: 5), "Super like should show the next profile")

        app.buttons["discover.pass"].tap()
        app.buttons["discover.like"].tap()
        XCTAssertTrue(
            app.descendants(matching: .any)["discover.empty"].waitForExistence(timeout: 5),
            "Removing the last profile should show the empty state"
        )

        app.buttons["tab.chat"].tap()
        XCTAssertTrue(
            app.descendants(matching: .any)["chat.placeholder"].waitForExistence(timeout: 5),
            "Chat tab should show its placeholder"
        )

        app.buttons["tab.profile"].tap()
        XCTAssertTrue(
            app.descendants(matching: .any)["profile.placeholder"].waitForExistence(timeout: 5),
            "Profile tab should show its placeholder"
        )
    }
}
