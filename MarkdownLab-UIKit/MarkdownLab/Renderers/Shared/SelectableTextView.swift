import UIKit

/// A read-only text view that grows with its content. Text can be selected and copied, and a tap
/// on a link calls `onLinkTap`. A long press keeps the system menu, which can copy the link.
///
/// It scrolls when it is shorter than its text. With scrolling disabled, UIKit draws the whole
/// text at once, which takes seconds for a long document.
final class SelectableTextView: UITextView {
  private let linkDelegate = LinkDelegate()

  var onLinkTap: ((URL) -> Void)? {
    get { linkDelegate.onLinkTap }
    set { linkDelegate.onLinkTap = newValue }
  }

  init() {
    super.init(frame: .zero, textContainer: nil)
    translatesAutoresizingMaskIntoConstraints = false
    delegate = linkDelegate
    isEditable = false
    isSelectable = true
    alwaysBounceVertical = false
    backgroundColor = .clear
    textContainerInset = .zero
    textContainer.lineFragmentPadding = 0
    linkTextAttributes = [
      .foregroundColor: Theme.Color.accent,
      .underlineStyle: NSUnderlineStyle.single.rawValue,
    ]
  }

  override var intrinsicContentSize: CGSize {
    CGSize(width: UIView.noIntrinsicMetric, height: contentSize.height)
  }

  override var contentSize: CGSize {
    didSet {
      if contentSize.height != oldValue.height { invalidateIntrinsicContentSize() }
    }
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError("Storyboards are not used") }
}

/// Separate from the view because a text view should not be its own delegate.
@MainActor
private final class LinkDelegate: NSObject, UITextViewDelegate {
  var onLinkTap: ((URL) -> Void)?

  @available(iOS 17.0, *)
  func textView(
    _ textView: UITextView, primaryActionFor textItem: UITextItem, defaultAction: UIAction
  ) -> UIAction? {
    guard case .link(let url) = textItem.content else { return defaultAction }
    return UIAction { [weak self] _ in self?.onLinkTap?(url) }
  }

  /// iOS 16 only: later versions call the method above.
  func textView(
    _ textView: UITextView, shouldInteractWith url: URL, in characterRange: NSRange,
    interaction: UITextItemInteraction
  ) -> Bool {
    guard interaction == .invokeDefaultAction else { return true }
    onLinkTap?(url)
    return false
  }
}
