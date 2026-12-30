import XCTest

/// The main flow. It runs on iPhone and iPad: on iPad, Catalog and Detail are both visible.
@MainActor
final class DetailTests: XCTestCase {
  private var app = XCUIApplication()

  override func setUp() async throws {
    continueAfterFailure = false
    app = XCUIApplication()
    app.launch()
  }

  private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }
  private var status: XCUIElement { app.staticTexts["status"] }

  private func openFoundation() { open("foundation", title: "Foundation") }

  private func open(_ library: String, title: String) {
    let cell = app.cells["library-\(library)"]
    XCTAssertTrue(cell.waitForExistence(timeout: 10))
    cell.tap()
    XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 10))
  }

  private func scrollDetail(to element: XCUIElement) {
    for _ in 0..<15 where !(element.exists && element.isHittable) {
      // Dragged from the margin, so the preview does not take the gesture.
      let detail = app.scrollViews["detail"]
      let start = detail.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.8))
      let end = detail.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.35))
      start.press(forDuration: 0.05, thenDragTo: end)
    }
  }

  private func waitForSafari() {
    let safari = app.otherElements["TopBrowserBar"]
    let done = app.buttons["Done"]
    let close = app.buttons["Close"]
    let opened = NSPredicate { _, _ in safari.exists || done.exists || close.exists }
    wait(for: [expectation(for: opened, evaluatedWith: nil)], timeout: 15)
    XCTAssertEqual(app.state, .runningForeground)
  }

  private func choose(_ fixture: String) {
    app.buttons["fixture"].tap()
    let item = app.collectionViews.buttons[fixture]
    XCTAssertTrue(item.waitForExistence(timeout: 5))
    item.tap()
  }

  private func waitForStatus(_ predicate: String) {
    let expectation = expectation(for: NSPredicate(format: predicate), evaluatedWith: status)
    wait(for: [expectation], timeout: 15)
  }

  func testOpensALibraryAndGoesBack() throws {
    openFoundation()
    waitForStatus("label BEGINSWITH 'Render call'")
    try XCTSkipIf(isPad, "On iPad the Catalog never leaves the screen")
    app.navigationBars["Foundation"].buttons.firstMatch.tap()
    XCTAssertTrue(app.navigationBars["MarkdownLab"].waitForExistence(timeout: 5))
  }

  func testShowsBothColumnsInLandscapeOnIPad() throws {
    try XCTSkipUnless(isPad, "iPhone shows one screen at a time")
    XCUIDevice.shared.orientation = .landscapeLeft
    defer { XCUIDevice.shared.orientation = .portrait }
    XCTAssertTrue(app.navigationBars["Foundation"].waitForExistence(timeout: 10))
    XCTAssertTrue(app.cells["library-foundation"].isHittable)
    waitForStatus("label BEGINSWITH 'Render call'")
    let screenshot = XCTAttachment(screenshot: app.screenshot())
    screenshot.name = "landscape"
    screenshot.lifetime = .keepAlways
    add(screenshot)
  }

  func testChangesTheFixture() {
    openFoundation()
    choose("Empty")
    waitForStatus("label == 'This document is empty.'")
    choose("Code")
    waitForStatus("label BEGINSWITH 'Render call'")
    XCTAssertEqual(app.buttons["fixture"].value as? String, "Code")
  }

  func testShowsTheSource() {
    openFoundation()
    let rendered = app.textViews.firstMatch
    XCTAssertTrue(rendered.waitForExistence(timeout: 10))
    waitForStatus("label BEGINSWITH 'Render call'")
    XCTAssertFalse((rendered.value as? String ?? "").contains("# Heading level 1"))
    app.segmentedControls.buttons["Source"].tap()
    XCTAssertTrue((app.textViews.firstMatch.value as? String ?? "").contains("# Heading level 1"))
  }

  func testEveryBlockCanBeReached() {
    openFoundation()
    for title in [
      "Preview", "Swift example", "Advantages and disadvantages", "Coverage",
      "Swift Package Manager",
    ] {
      let header = app.staticTexts[title]
      scrollDetail(to: header)
      XCTAssertTrue(header.isHittable, "\(title) is out of reach")
    }
  }

  func testALinkOpensInsideTheApp() {
    openFoundation()
    let link = app.links["inline link"].firstMatch
    XCTAssertTrue(link.waitForExistence(timeout: 10))
    for _ in 0..<5 where !link.isHittable { app.textViews.firstMatch.swipeUp(velocity: .slow) }
    link.tap()
    waitForSafari()
  }

  func testMarkdownViewRendersAndOpensItsRepository() {
    open("markdownview", title: "MarkdownView")
    waitForStatus("label BEGINSWITH 'Render call'")
    choose("Full")
    waitForStatus("label BEGINSWITH 'Render call'")
    let repository = app.buttons["Open repository"]
    scrollDetail(to: repository)
    XCTAssertTrue(app.staticTexts["https://github.com/Lakr233/MarkdownView"].exists)
    repository.tap()
    waitForSafari()
  }
}
