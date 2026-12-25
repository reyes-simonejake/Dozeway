import CoreLocation
import XCTest

/// A whole simulated trip that sets real system alarms. Run with `make trip`; takes about two minutes.
///
/// The iOS 27 simulator does not always show a ringing alarm, so this checks the app's own screens.
/// Test hearing and stopping the alarm on a real iPhone.
final class FullTripTests: XCTestCase {
    @MainActor private var springboard: XCUIApplication { XCUIApplication(bundleIdentifier: "com.apple.springboard") }

    @MainActor
    func testTripFromStartToAwake() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["DOZEWAY_TEST_STOP"] = "14.5,121.0"
        app.launchArguments = ["-hasSeenWelcome", "YES"]
        move(latitude: 14.6)
        app.launch()

        // A trip left over from an earlier run.
        if app.staticTexts["Wake up"].exists { solveNumbers(app) }

        move(latitude: 14.6)
        app.buttons["Start trip"].tap()
        allow("Allow While Using App")
        allow("Allow")
        if app.links["Open Settings"].exists || app.buttons["Open Settings"].exists { turnOnAlarmsInSettings(app) }
        XCTAssert(app.staticTexts["You can sleep now."].waitForExistence(timeout: 20))
        keepPicture("1 riding")

        XCUIDevice.shared.press(.home)
        for latitude in [14.58, 14.56, 14.54, 14.52] {
            move(latitude: latitude)
            Thread.sleep(forTimeInterval: 2)
        }
        app.activate()
        XCTAssert(app.staticTexts["You can sleep now."].waitForExistence(timeout: 10), "It rang before the circle")
        XCUIDevice.shared.press(.home)

        // Enter the circle while the app is in the background.
        move(latitude: 14.505)
        Thread.sleep(forTimeInterval: 10)
        app.activate()
        XCTAssert(app.staticTexts["Wake up"].waitForExistence(timeout: 10), "It did not ring inside the circle")
        keepPicture("2 ringing")

        solveNumbers(app)
        XCTAssert(app.buttons["Start trip"].waitForExistence(timeout: 10))
        keepPicture("3 planning")

        app.terminate()
        app.launch()
        XCTAssert(app.buttons["Start trip"].waitForExistence(timeout: 10), "A finished trip came back")
    }

    /// The iOS 27 simulator refuses alarms without showing the prompt, so take the way a user would after refusing.
    @MainActor private func turnOnAlarmsInSettings(_ app: XCUIApplication) {
        keepPicture("0 alarms refused")
        app.descendants(matching: .any)["Open Settings"].firstMatch.tap()
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        let alarms = settings.switches.matching(NSPredicate(format: "label CONTAINS[c] 'alarm'")).firstMatch
        if !alarms.waitForExistence(timeout: 5) {
            open("Apps", in: settings)
            open("Dozeway", in: settings)
        }
        XCTAssert(alarms.waitForExistence(timeout: 10), "No alarm switch in Settings")
        if alarms.value as? String == "0" { alarms.switches.firstMatch.tap() }
        keepPicture("0 alarms in settings")
        app.activate()
        move(latitude: 14.6)
        app.buttons["Start trip"].tap()
    }

    @MainActor private func solveNumbers(_ app: XCUIApplication) {
        let keys = app.buttons.matching(NSPredicate(format: "label MATCHES '[0-9]{2}'"))
        XCTAssertEqual(keys.count, 4)
        for number in keys.allElementsBoundByIndex.map(\.label).sorted() { app.buttons[number].tap() }
    }

    @MainActor private func open(_ label: String, in settings: XCUIApplication) {
        let row = settings.buttons[label].firstMatch
        for _ in 0..<6 where !(row.exists && row.isHittable) { settings.swipeUp() }
        row.tap()
    }

    @MainActor private func allow(_ label: String) {
        let button = springboard.buttons[label]
        if button.waitForExistence(timeout: 5) { button.tap() }
    }

    @MainActor private func move(latitude: Double) {
        XCUIDevice.shared.location = XCUILocation(location: CLLocation(latitude: latitude, longitude: 121))
    }

    @MainActor private func keepPicture(_ name: String) {
        let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        picture.name = name
        picture.lifetime = .keepAlways
        add(picture)
    }
}
