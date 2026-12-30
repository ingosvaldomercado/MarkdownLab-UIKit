import UIKit

/// The baseline: the Markdown parser included in the SDK, shown in a text view.
@MainActor
final class FoundationRenderer: MarkdownRenderer {
  static let info = RendererInfo(
    id: "foundation", name: "Foundation", version: "SDK", repositoryURL: nil)

  private let textView = SelectableTextView()

  var view: UIView { textView }

  var onLinkTap: ((URL) -> Void)? {
    get { textView.onLinkTap }
    set { textView.onLinkTap = newValue }
  }

  func render(_ markdown: String) async throws {
    let category = UIApplication.shared.preferredContentSizeCategory
    let text = try await Self.attributedText(for: markdown, category: category)
    try Task.checkCancellation()
    textView.attributedText = text
  }

  /// Runs outside the main actor, so a long document does not block the interface.
  nonisolated static func attributedText(
    for markdown: String, category: UIContentSizeCategory
  ) async throws -> sending NSAttributedString {
    let options = AttributedString.MarkdownParsingOptions(
      interpretedSyntax: .full, failurePolicy: .returnPartiallyParsedIfPossible)
    let parsed = try AttributedString(markdown: markdown, options: options)
    try Task.checkCancellation()
    return try PresentationIntentStyler(category: category).style(parsed)
  }
}
