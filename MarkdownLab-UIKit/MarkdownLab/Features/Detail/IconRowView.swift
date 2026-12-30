import UIKit

/// A symbol followed by text, read by VoiceOver as one element.
final class IconRowView: UIView {
  init(symbol: String, color: UIColor, text: String, detail: String? = nil) {
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false

    let icon = UIImageView(image: UIImage(systemName: symbol))
    icon.tintColor = color
    icon.preferredSymbolConfiguration = .init(font: Theme.font(.body, weight: .semibold))
    icon.adjustsImageSizeForAccessibilityContentSizeCategory = true
    icon.setContentHuggingPriority(.required, for: .horizontal)
    icon.setContentCompressionResistancePriority(.required, for: .horizontal)

    let label = UILabel(text, font: Theme.font(.body))
    let stack = UIStackView(arrangedSubviews: [icon, label])
    stack.translatesAutoresizingMaskIntoConstraints = false
    stack.alignment = .firstBaseline
    stack.spacing = Theme.Spacing.small
    if let detail {
      let detailLabel = UILabel(
        detail, font: Theme.font(.subheadline), color: .secondaryLabel)
      detailLabel.setContentHuggingPriority(.required, for: .horizontal)
      detailLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
      stack.addArrangedSubview(detailLabel)
    }
    addSubview(stack)
    NSLayoutConstraint.activate([
      stack.topAnchor.constraint(equalTo: topAnchor),
      stack.leadingAnchor.constraint(equalTo: leadingAnchor),
      stack.trailingAnchor.constraint(equalTo: trailingAnchor),
      stack.bottomAnchor.constraint(equalTo: bottomAnchor),
    ])

    isAccessibilityElement = true
    accessibilityTraits = .staticText
    accessibilityLabel = [text, detail].compactMap(\.self).joined(separator: ", ")
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError("Storyboards are not used") }
}

extension SupportLevel {
  var symbol: String {
    switch self {
    case .supported: "checkmark.circle.fill"
    case .partial: "circle.lefthalf.filled"
    case .unsupported: "xmark.circle.fill"
    }
  }

  var color: UIColor {
    switch self {
    case .supported: Theme.Color.supported
    case .partial: Theme.Color.partial
    case .unsupported: Theme.Color.unsupported
    }
  }
}
