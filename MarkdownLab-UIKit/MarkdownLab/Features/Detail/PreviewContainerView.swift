import UIKit

/// Shows one view at its natural height, up to the maximum that its parent sets. Taller content
/// scrolls inside, so the blocks below stay within reach.
///
/// A view that scrolls by itself is used as it is, because it only draws its visible part. Any
/// other view is placed inside a scroll view.
final class PreviewContainerView: UIView {
  private(set) var content: UIView?
  private let wrapper = UIScrollView()

  /// The view that scrolls the current content.
  var scrollView: UIScrollView {
    guard let own = content as? UIScrollView, own.isScrollEnabled else { return wrapper }
    return own
  }

  init() {
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    accessibilityIdentifier = "preview"
    wrapper.translatesAutoresizingMaskIntoConstraints = false
    // Below the content's own priority: when the maximum height is reached, the content must
    // scroll instead of being compressed.
    let naturalHeight = wrapper.frameLayoutGuide.heightAnchor.constraint(
      equalTo: wrapper.contentLayoutGuide.heightAnchor)
    naturalHeight.priority = .defaultHigh - 1
    naturalHeight.isActive = true
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError("Storyboards are not used") }

  func show(_ view: UIView) {
    guard view !== content else { return }
    content?.removeFromSuperview()
    wrapper.removeFromSuperview()
    content = view
    view.translatesAutoresizingMaskIntoConstraints = false

    if scrollView === view {
      view.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)
      view.setContentHuggingPriority(.defaultHigh, for: .vertical)
      embed(view)
    } else {
      view.setContentCompressionResistancePriority(.required, for: .vertical)
      embed(wrapper)
      wrapper.addSubview(view)
      let guide = wrapper.contentLayoutGuide
      NSLayoutConstraint.activate([
        view.topAnchor.constraint(equalTo: guide.topAnchor),
        view.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
        view.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
        view.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
        view.widthAnchor.constraint(equalTo: wrapper.frameLayoutGuide.widthAnchor),
      ])
    }
    scrollToTop()
  }

  func scrollToTop() {
    scrollView.setContentOffset(.zero, animated: false)
  }

  private func embed(_ view: UIView) {
    addSubview(view)
    NSLayoutConstraint.activate([
      view.topAnchor.constraint(equalTo: topAnchor),
      view.leadingAnchor.constraint(equalTo: leadingAnchor),
      view.trailingAnchor.constraint(equalTo: trailingAnchor),
      view.bottomAnchor.constraint(equalTo: bottomAnchor),
    ])
  }
}
