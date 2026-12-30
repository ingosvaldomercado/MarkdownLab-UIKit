import Foundation
import Testing
import UIKit

@testable import MarkdownLab

struct FixtureTests {
  @Test(arguments: Fixture.allCases)
  func isBundled(fixture: Fixture) throws {
    let markdown = try fixture.markdown()
    #expect(markdown.isEmpty == (fixture == .empty))
  }

  @Test func longHasAtLeastFiveThousandLines() throws {
    let lines = try Fixture.long.markdown().components(separatedBy: "\n")
    #expect(lines.count >= 5_000)
  }

  @Test(arguments: Fixture.allCases.filter { $0 != .long && $0 != .full })
  func fullIncludes(fixture: Fixture) throws {
    let part = try fixture.markdown()
    let full = try Fixture.full.markdown()
    #expect(part.isEmpty || full.contains(part))
  }

  @Test(arguments: [
    (Fixture.basic, ["###### ", "**bold**", "](https://", "> > ", "\n---\n"]),
    (.lists, ["- [x] ", "- [ ] ", "1. ", "    - "]),
    (.code, ["```swift", "```json", "\n```\nplain", "`let`"]),
    (.tables, [":------:", "------:|"]),
    (.images, ["](https://picsum", "](local-image.png)", "example.invalid"]),
    (.math, ["$$\n", "$e^{i\\pi}"]),
    (.edgeCases, ["<div", "👨‍👩‍👧‍👦", "مرحبا", "**bold that never"]),
  ])
  func containsTheSyntaxItCovers(fixture: Fixture, syntax: [String]) throws {
    let markdown = try fixture.markdown()
    for item in syntax { #expect(markdown.contains(item), "Missing \(item)") }
  }

  @Test func localImageIsBundled() throws {
    let url = try Fixture.images.url().deletingLastPathComponent()
      .appendingPathComponent("local-image.png")
    #expect(UIImage(contentsOfFile: url.path) != nil)
  }

  @Test func reportsAMissingFixture() {
    #expect(throws: FixtureError.missing("basic")) {
      try Fixture.basic.markdown(in: Bundle(for: BundleToken.self))
    }
  }
}

/// Locates the test bundle, which does not contain fixtures.
private final class BundleToken {}
