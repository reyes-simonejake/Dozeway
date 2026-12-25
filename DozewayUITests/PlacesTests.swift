import CoreLocation
import XCTest

/// Finding, saving and deleting stops. Needs a network connection for Apple Maps.
final class PlacesTests: XCTestCase {
    @MainActor
    func testSearchSaveReuseAndDelete() {
        continueAfterFailure = false
        let app = launch()

        let search = app.searchFields.firstMatch
        search.tap()
        search.typeText("Araneta Center Cubao\n")
        let result = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Araneta' OR label CONTAINS[c] 'Cubao'")).firstMatch
        XCTAssert(result.waitForExistence(timeout: 15), "No search results")
        keepPicture("1 results")
        result.tap()
        XCTAssert(app.buttons["Start trip"].waitForExistence(timeout: 5), "The result was not chosen")
        XCTAssert(app.buttons["Start trip"].isHittable, "Something covers Start")
        keepPicture("2 chosen")

        app.buttons["Save"].firstMatch.tap()
        let name = app.alerts.textFields.firstMatch
        XCTAssert(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText("Test place")
        keepPicture("3 naming")
        app.alerts.buttons["Save"].tap()
        XCTAssert(app.buttons["Saved"].waitForExistence(timeout: 5), "It was not saved")

        app.terminate()
        app.launch()
        let saved = app.buttons["Test place"].firstMatch
        XCTAssert(saved.waitForExistence(timeout: 10), "The saved place was lost")
        saved.tap()
        XCTAssert(app.buttons["Start trip"].waitForExistence(timeout: 5))
        keepPicture("4 reused")

        app.terminate()
        app.launch()
        app.buttons["Edit"].firstMatch.tap()
        let row = app.collectionViews.buttons["Test place"].firstMatch
        XCTAssert(row.waitForExistence(timeout: 5))
        row.swipeLeft()
        app.buttons["Delete"].firstMatch.tap()
        XCTAssert(app.staticTexts["No saved places"].waitForExistence(timeout: 5), "It was not deleted")
        keepPicture("5 deleted")
        app.buttons["Done"].firstMatch.tap()
        XCTAssert(app.staticTexts["Where do you get off?"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testTappingTheMapFindsAName() {
        let app = launch()
        XCTAssert(app.staticTexts["Where do you get off?"].waitForExistence(timeout: 10))
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.4)).tap()
        XCTAssert(app.buttons["Start trip"].waitForExistence(timeout: 5), "The tap did nothing")
        keepPicture("6 tapped")
        XCTAssert(app.staticTexts["Chosen spot"].waitForNonExistence(timeout: 15), "No name was found")
        keepPicture("7 named")
    }

    @MainActor private func launch() -> XCUIApplication {
        XCUIDevice.shared.location = XCUILocation(location: CLLocation(latitude: 14.6, longitude: 121))
        let app = XCUIApplication()
        app.launchArguments = ["-hasSeenWelcome", "YES"]
        app.launch()
        return app
    }

    @MainActor private func keepPicture(_ name: String) {
        let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        picture.name = name
        picture.lifetime = .keepAlways
        add(picture)
    }
}
