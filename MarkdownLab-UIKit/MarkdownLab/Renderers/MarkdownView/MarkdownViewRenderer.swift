import MarkdownParser
import MarkdownView
import UIKit

/// MarkdownView by Lakr233, with its default theme. Only the colors that it takes from the app are
/// set here.
@MainActor
final class MarkdownViewRenderer: MarkdownRenderer {
  static let info = RendererInfo(
    id: "markdownview", name: "MarkdownView", version: "4.9.4",
    repositoryURL: URL(string: "https://github.com/Lakr233/MarkdownView"))

  private let host = MarkdownViewHost()

  var view: UIView { host }
  var onLinkTap: ((URL) -> Void)?

  init() {
    host.textView.linkHandler = { [weak self] link, _, _ in
      switch link {
      case .url(let url): self?.onLinkTap?(url)
      case .string(let string): URL(string: string).map { self?.onLinkTap?($0) }
      }
    }
  }

  func render(_ markdown: String) async throws {
    let result = await Self.parse(markdown)
    try Task.checkCancellation()
    let theme = Self.makeTheme()
    host.show(MarkdownContent(parserResult: result, theme: theme), theme: theme)
  }

  /// Runs outside the main actor. The parser cannot be interrupted, and everything after it needs
  /// the main actor.
  nonisolated private static func parse(_ markdown: String) async -> MarkdownParser.ParseResult {
    MarkdownParser().parse(markdown)
  }

  /// Created for each render, because the theme reads the text size when it is created.
  private static func makeTheme() -> MarkdownTheme {
    var theme = MarkdownTheme()
    theme.colors.highlight = Theme.Color.accent
    theme.colors.emphasis = Theme.Color.accent
    theme.colors.selectionBackground = Theme.Color.accent.withAlphaComponent(0.2)
    return theme
  }
}

/// Gives the library's view a height that follows its width. `MarkdownTextView` lays out with
/// frames, and its own intrinsic size does not change when its width does.
final class MarkdownViewHost: UIView {
  let textView = MarkdownTextView()
  private var measuredWidth: CGFloat = 0

  init() {
    super.init(frame: .zero)
    // Without tiles, a long document needs a single layer taller than the system can draw.
    textView.textLabelView.tiledDrawing = .init()
    addSubview(textView)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError("Storyboards are not used") }

  func show(_ content: MarkdownContent, theme: MarkdownTheme) {
    textView.setContentImmediately(content, theme: theme)
    invalidateIntrinsicContentSize()
    setNeedsLayout()
  }

  override var intrinsicContentSize: CGSize {
    guard bounds.width > 0 else { return super.intrinsicContentSize }
    let height = textView.boundingSize(for: bounds.width).height.rounded(.up)
    return CGSize(width: UIView.noIntrinsicMetric, height: height)
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    if measuredWidth != bounds.width {
      measuredWidth = bounds.width
      invalidateIntrinsicContentSize()
    }
    textView.frame = bounds
  }
}
