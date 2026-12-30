import XCTest

final class LaunchTests: XCTestCase {
  @MainActor
  func testAppLaunches() {
    let app = XCUIApplication()
    app.launch()
    XCTAssertTrue(app.navigationBars["MarkdownLab"].waitForExistence(timeout: 10))
  }
}
