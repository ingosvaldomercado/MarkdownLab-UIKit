import Testing
import UIKit

@testable import MarkdownLab

struct FoundationStylingTests {
  private func render(
    _ markdown: String, category: UIContentSizeCategory = .large
  ) async throws -> NSAttributedString {
    try await FoundationRenderer.attributedText(for: markdown, category: category)
  }

  private func attribute<Value>(
    _ key: NSAttributedString.Key, of text: String, in rendered: NSAttributedString
  ) throws -> Value {
    let range = (rendered.string as NSString).range(of: text)
    try #require(range.location != NSNotFound, "Missing \(text)")
    return try #require(
      rendered.attribute(key, at: range.location, effectiveRange: nil) as? Value)
  }

  @Test(arguments: 1...6)
  func headingsKeepTheirLevelForVoiceOver(level: Int) async throws {
    let text = try await render(String(repeating: "#", count: level) + " Title")
    let value: Int = try attribute(.accessibilityTextHeadingLevel, of: "Title", in: text)
    #expect(text.string == "Title")
    #expect(value == level)
  }

  @Test func headingsGetSmallerWithTheirLevel() async throws {
    var sizes: [CGFloat] = []
    for level in 1...6 {
      let text = try await render(String(repeating: "#", count: level) + " Title")
      let font: UIFont = try attribute(.font, of: "Title", in: text)
      sizes.append(font.pointSize)
    }
    #expect(sizes == sizes.sorted(by: >))
  }

  @Test(
    arguments: [
      ("*word*", .traitItalic),
      ("**word**", .traitBold),
      ("***word***", [.traitBold, .traitItalic]),
      ("`word`", .traitMonoSpace),
    ] as [(String, UIFontDescriptor.SymbolicTraits)])
  func inlineStylesChangeTheFont(
    markdown: String, expected: UIFontDescriptor.SymbolicTraits
  ) async throws {
    let font: UIFont = try attribute(.font, of: "word", in: await render(markdown))
    #expect(font.fontDescriptor.symbolicTraits.isSuperset(of: expected))
  }

  @Test func strikethroughIsDrawn() async throws {
    let style: Int = try attribute(.strikethroughStyle, of: "word", in: await render("~~word~~"))
    #expect(style == NSUnderlineStyle.single.rawValue)
  }

  @Test func linksKeepTheirURL() async throws {
    let link: URL = try attribute(
      .link, of: "site", in: await render("A [site](https://www.example.com)"))
    #expect(link.absoluteString == "https://www.example.com")
  }

  @Test func blocksAreSeparatedByOneLineBreak() async throws {
    #expect(try await render("One\n\nTwo\n\nThree").string == "One\nTwo\nThree")
  }

  @Test func aHardBreakStaysInsideItsParagraph() async throws {
    #expect(try await render("One\\\nTwo").string == "One\u{2028}Two")
  }

  @Test func listsShowTheirMarkers() async throws {
    #expect(try await render("- a\n- b").string == "•\ta\n•\tb")
    #expect(try await render("7. a\n8. b").string == "7.\ta\n8.\tb")
  }

  @Test func onlyTheFirstBlockOfAnItemHasAMarker() async throws {
    #expect(try await render("- a\n\n  second").string == "•\ta\nsecond")
  }

  @Test func nestedListsAreIndentedFurther() async throws {
    let text = try await render("- outer\n  1. inner")
    let outer: NSParagraphStyle = try attribute(.paragraphStyle, of: "outer", in: text)
    let inner: NSParagraphStyle = try attribute(.paragraphStyle, of: "inner", in: text)
    #expect(text.string == "•\touter\n1.\tinner")
    #expect(inner.headIndent == outer.headIndent * 2)
  }

  @Test func nestedQuotesAreIndentedFurther() async throws {
    let text = try await render("> outer\n>\n> > inner")
    let outer: NSParagraphStyle = try attribute(.paragraphStyle, of: "outer", in: text)
    let inner: NSParagraphStyle = try attribute(.paragraphStyle, of: "inner", in: text)
    #expect(outer.headIndent > 0)
    #expect(inner.headIndent > outer.headIndent)
  }

  @Test func codeBlocksKeepTheirSpacesAndLines() async throws {
    let text = try await render("```\na   b\n    *c*\n```\n\nafter")
    let font: UIFont = try attribute(.font, of: "a   b", in: text)
    #expect(text.string == "a   b\n    *c*\nafter")
    #expect(font.fontDescriptor.symbolicTraits.contains(.traitMonoSpace))
  }

  @Test func tablesAlignTheirColumns() async throws {
    let text = try await render("|a|b|c|\n|:--|:-:|--:|\n|1||3|")
    let paragraph: NSParagraphStyle = try attribute(.paragraphStyle, of: "a", in: text)
    // The empty cell keeps its place.
    #expect(text.string == "\ta\tb\tc\n\t1\t\t3")
    #expect(paragraph.tabStops.map(\.alignment) == [.left, .center, .right])
  }

  @Test func textFollowsTheRequestedSize() async throws {
    let small: UIFont = try attribute(
      .font, of: "text", in: await render("text", category: .large))
    let large: UIFont = try attribute(
      .font, of: "text", in: await render("text", category: .accessibilityExtraExtraExtraLarge))
    #expect(large.pointSize > small.pointSize)
  }

  /// These elements are declared as unsupported in the profile.
  @Test(arguments: [
    ("- [x] done", "[x] done", MarkdownElementKind.taskLists),
    ("Euler: $e^2$", "$e^2$", .math),
    ("a <kbd>b</kbd>", "<kbd>b</kbd>", .embeddedHTML),
    ("<div>\nblock\n</div>", "<div>\nblock\n</div>", .embeddedHTML),
    ("![alt text](image.png)", "alt text", .images),
  ])
  func unsupportedElementsStayAsText(
    markdown: String, expected: String, element: MarkdownElementKind
  ) async throws {
    #expect(try await render(markdown).string.contains(expected))
    #expect(LibraryProfile.foundation.coverage[element] == .unsupported)
  }

  @Test func stopsWhenItIsCancelled() async throws {
    let markdown = try Fixture.long.markdown()
    let task = Task {
      withUnsafeCurrentTask { $0?.cancel() }
      return try await FoundationRenderer.attributedText(for: markdown, category: .large).length
    }
    await #expect(throws: CancellationError.self) { try await task.value }
  }
}

@MainActor
struct FoundationRendererTests {
  let renderer = FoundationRenderer()

  @Test(arguments: Fixture.allCases)
  func rendersEveryFixture(fixture: Fixture) async throws {
    try await renderer.render(try fixture.markdown())
    let textView = try #require(renderer.view as? UITextView)
    #expect(textView.text.isEmpty == (fixture == .empty))
  }

  @Test func textCanBeSelectedButNotEdited() throws {
    let textView = try #require(renderer.view as? UITextView)
    #expect(textView.isSelectable)
    #expect(textView.isEditable == false)
  }
}

@MainActor
struct LiveRegistryTests {
  @Test func includesFoundation() {
    #expect(RendererRegistry.live.entry(id: "foundation") != nil)
  }

  @Test func everyProfileIsComplete() {
    for entry in RendererRegistry.live.entries {
      let profile = entry.profile
      #expect(Set(profile.coverage.keys) == Set(MarkdownElementKind.allCases), "\(entry.id)")
      #expect(profile.exampleCode.isEmpty == false, "\(entry.id)")
      #expect(profile.advantages.isEmpty == false, "\(entry.id)")
      #expect(profile.disadvantages.isEmpty == false, "\(entry.id)")
    }
  }
}
