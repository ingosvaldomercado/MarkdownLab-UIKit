import UIKit

/// Source code that scrolls sideways, with a button that copies it.
final class CodeBlockView: UIView {
  private let code: String
  private let copyButton: UIButton

  init(code: String, copyLabel: String) {
    self.code = code
    copyButton = .themed(title: "Copy", symbol: "doc.on.doc")
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    copyButton.accessibilityLabel = copyLabel
    copyButton.addAction(
      UIAction { [weak self] _ in self?.copyCode() }, for: .primaryActionTriggered)
    layoutViews()
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError("Storyboards are not used") }

  private func layoutViews() {
    let label = UILabel(code, font: Theme.font(.footnote, design: .monospaced))
    // Code keeps its direction in right-to-left languages.
    label.semanticContentAttribute = .forceLeftToRight
    label.textAlignment = .left

    let scrollView = UIScrollView()
    scrollView.translatesAutoresizingMaskIntoConstraints = false
    scrollView.backgroundColor = Theme.Color.codeBackground
    scrollView.layer.cornerRadius = Theme.codeCornerRadius
    scrollView.layer.cornerCurve = .continuous
    scrollView.addSubview(label)

    let stack = UIStackView(
      vertical: [scrollView, copyButton], spacing: Theme.Spacing.medium, alignment: .leading)
    addSubview(stack)

    let inset = Theme.Spacing.medium
    let content = scrollView.contentLayoutGuide
    NSLayoutConstraint.activate([
      label.topAnchor.constraint(equalTo: content.topAnchor, constant: inset),
      label.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: inset),
      label.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -inset),
      label.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -inset),
      scrollView.frameLayoutGuide.heightAnchor.constraint(equalTo: content.heightAnchor),
      scrollView.widthAnchor.constraint(equalTo: stack.widthAnchor),
      stack.topAnchor.constraint(equalTo: topAnchor),
      stack.leadingAnchor.constraint(equalTo: leadingAnchor),
      stack.trailingAnchor.constraint(equalTo: trailingAnchor),
      stack.bottomAnchor.constraint(equalTo: bottomAnchor),
    ])
  }

  private func copyCode() {
    UIPasteboard.general.string = code
    UIAccessibility.post(notification: .announcement, argument: "Copied")
    copyButton.configuration?.title = "Copied"
    copyButton.configuration?.image = UIImage(systemName: "checkmark")
    Task { [weak copyButton] in
      try? await Task.sleep(for: .seconds(2))
      copyButton?.configuration?.title = "Copy"
      copyButton?.configuration?.image = UIImage(systemName: "doc.on.doc")
    }
  }
}
