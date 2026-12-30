import UIKit

/// The contract every library sits behind, so all of them are compared in the same way.
///
/// `render(_:)` must check for cancellation after each suspension point and before it changes
/// `view`. It returns once the content is in `view`.
@MainActor
protocol MarkdownRenderer: AnyObject {
  static var info: RendererInfo { get }
  var view: UIView { get }
  var onLinkTap: ((URL) -> Void)? { get set }

  init()
  func render(_ markdown: String) async throws
}
