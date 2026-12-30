import UIKit

/// A titled block with rounded corners.
final class CardView: UIView {
  init(title: String, content: [UIView]) {
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    backgroundColor = Theme.Color.card
    layer.cornerRadius = Theme.cardCornerRadius
    layer.cornerCurve = .continuous

    let header = UILabel(title, font: Theme.font(.title3, weight: .bold, design: .rounded))
    header.accessibilityTraits = .header
    let stack = UIStackView(vertical: [header] + content, spacing: Theme.Spacing.medium)
    addSubview(stack)

    let inset = Theme.Spacing.large
    NSLayoutConstraint.activate([
      stack.topAnchor.constraint(equalTo: topAnchor, constant: inset),
      stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: inset),
      stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -inset),
      stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -inset),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError("Storyboards are not used") }
}
