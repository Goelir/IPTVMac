import XCTest

/// iPad split view: a section change from the sidebar while Settings has a pushed screen (the 1.0.4 crash in
/// NavigationColumnState.boundPathChange on an iPad). Needs the demo server: `python3 ios/Demo/demo-server.py 8099 &`,
/// then run on an iPad simulator with `-only-testing:IPTVPhoneUITests/NavigationUITests`.
final class NavigationUITests: XCTestCase {
    func testSidebarSwitchWhileSettingsIsPushed() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData", "1", "-demoServer", "http://127.0.0.1:8099", "-uiSection", "settings", "-uiOrientation", "landscape",
                               "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        guard UIDevice.current.userInterfaceIdiom == .pad else { throw XCTSkip("split view only") }
        let sidebar = app.collectionViews.firstMatch
        func section(_ name: String) {
            let row = sidebar.cells.containing(.staticText, identifier: name).firstMatch
            if !row.waitForExistence(timeout: 3) { print("TREE", app.debugDescription) }
            row.tap(); Thread.sleep(forTimeInterval: 0.6)
        }
        XCTAssertTrue(app.buttons["About"].waitForExistence(timeout: 30))
        for round in 0..<4 {
            app.buttons["About"].firstMatch.tap()
            XCTAssertTrue(app.buttons["Privacy"].waitForExistence(timeout: 5), "round \(round): About did not open")
            if round % 2 == 1 { app.buttons["Privacy"].firstMatch.tap(); Thread.sleep(forTimeInterval: 0.6) }
            section(["Live", "Library", "Movies", "Series"][round])
            XCTAssertEqual(app.state, .runningForeground, "round \(round): crashed after leaving Settings")
            section("Settings")
            XCTAssertEqual(app.state, .runningForeground, "round \(round): crashed coming back to Settings")
            if !app.buttons["About"].waitForExistence(timeout: 3) { app.navigationBars.buttons.firstMatch.tap(); app.navigationBars.buttons.firstMatch.tap() }
        }
    }
}
