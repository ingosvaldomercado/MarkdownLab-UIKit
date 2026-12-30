import Testing
import UIKit

@testable import MarkdownLab

@MainActor
struct MarkdownViewRendererTests {
  let renderer = MarkdownViewRenderer()

  private var host: MarkdownViewHost {
    get throws { try #require(renderer.view as? MarkdownViewHost) }
  }

  private func render(_ markdown: String) async throws -> NSAttributedString {
    try await renderer.render(markdown)
    return try host.textView.textLabelView.attributedText
  }

  private func attribute<Value>(
    _ key: NSAttributedString.Key, of text: String, in rendered: NSAttributedString
  ) throws -> Value {
    let range = (rendered.string as NSString).range(of: text)
    try #require(range.location != NSNotFound, "Missing \(text)")
    return try #require(
      rendered.attribute(key, at: range.location, effectiveRange: nil) as? Value)
  }

  @Test func replacesThePreviousDocument() async throws {
    _ = try await render("first")
    let text = try await render("second")
    #expect(text.string.contains("second"))
    #expect(text.string.contains("first") == false)
  }

  @Test func theHeightFollowsTheWidth() async throws {
    let text = String(repeating: "Some text that has to wrap. ", count: 20)
    _ = try await render(text)
    let host = try host
    host.frame.size = CGSize(width: 600, height: 10)
    host.layoutIfNeeded()
    let wide = host.intrinsicContentSize.height
    host.frame.size.width = 200
    host.layoutIfNeeded()
    #expect(host.intrinsicContentSize.height > wide * 2)
  }

  @Test func textFollowsTheSystemSize() async throws {
    let font: UIFont = try attribute(.font, of: "text", in: await render("text"))
    #expect(font.pointSize == UIFont.preferredFont(forTextStyle: .body).pointSize)
  }

  @Test func aTappedLinkReachesTheApp() async throws {
    var opened: [URL] = []
    renderer.onLinkTap = { opened.append($0) }
    let text = try await render("A [site](https://www.example.com/page)")
    let host = try host
    host.frame.size = CGSize(width: 300, height: 100)
    host.layoutIfNeeded()

    let label = host.textView.textLabelView
    let link: String = try attribute(.link, of: "site", in: text)
    let region = try #require(label.textLayout.highlightRegions.first)
    host.textView.textLabelView(label, didTapHighlightRegion: region, at: .zero)

    #expect(link == "https://www.example.com/page")
    #expect(opened.map(\.absoluteString) == [link])
  }

  @Test func textCanBeSelected() throws {
    #expect(try host.textView.textLabelView.isSelectable)
  }

  // The tests below describe the limits declared in the profile. If one fails after an update,
  // review the coverage.

  @Test func everyHeadingLevelLooksTheSame() async throws {
    var fonts: Set<UIFont> = []
    for level in 1...6 {
      let text = try await render(String(repeating: "#", count: level) + " Title")
      fonts.insert(try attribute(.font, of: "Title", in: text))
    }
    #expect(fonts.count == 1)
    #expect(LibraryProfile.markdownView.coverage[.headings] == .partial)
  }

  @Test func italicTextIsUnderlined() async throws {
    let text = try await render("*word*")
    let font: UIFont = try attribute(.font, of: "word", in: text)
    let underline: Int = try attribute(.underlineStyle, of: "word", in: text)
    #expect(font.fontDescriptor.symbolicTraits.contains(.traitItalic) == false)
    #expect(underline != 0)
    #expect(LibraryProfile.markdownView.coverage[.emphasis] == .partial)
  }

  @Test func nestedQuotesLoseTheirLevel() async throws {
    let text = try await render("> outer\n>\n> > inner")
    let outer: NSParagraphStyle = try attribute(.paragraphStyle, of: "outer", in: text)
    let inner: NSParagraphStyle = try attribute(.paragraphStyle, of: "inner", in: text)
    #expect(outer.headIndent == inner.headIndent)
    #expect(LibraryProfile.markdownView.coverage[.blockquotes] == .partial)
  }

  @Test func imagesAreReplacedByTheirAddress() async throws {
    let text = try await render("![alt text](image.png)")
    #expect(text.string.contains("image.png"))
    #expect(text.string.contains("alt text") == false)
    #expect(LibraryProfile.markdownView.coverage[.images] == .unsupported)
  }

  @Test func inlineHTMLStaysAsText() async throws {
    #expect(try await render("a <kbd>b</kbd>").string.contains("<kbd>"))
    #expect(LibraryProfile.markdownView.coverage[.embeddedHTML] == .unsupported)
  }

  @Test func voiceOverCannotReadTheText() async throws {
    _ = try await render("text")
    let host = try host
    host.frame.size = CGSize(width: 300, height: 100)
    host.layoutIfNeeded()
    let label = host.textView.textLabelView
    #expect(label.isAccessibilityElement == false)
    #expect((label.accessibilityElements ?? []).isEmpty)
  }
}
