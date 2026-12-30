import UIKit

extension UILabel {
  /// A multiline label that follows Dynamic Type.
  convenience init(_ text: String, font: UIFont, color: UIColor = .label) {
    self.init()
    translatesAutoresizingMaskIntoConstraints = false
    self.text = text
    self.font = font
    textColor = color
    numberOfLines = 0
    adjustsFontForContentSizeCategory = true
  }
}

extension UIStackView {
  convenience init(
    vertical views: [UIView], spacing: CGFloat, alignment: UIStackView.Alignment = .fill
  ) {
    self.init(arrangedSubviews: views)
    translatesAutoresizingMaskIntoConstraints = false
    axis = .vertical
    self.spacing = spacing
    self.alignment = alignment
  }
}

extension UIButton {
  /// Glass on iOS 26, tinted on earlier versions.
  static func themed(title: String, symbol: String, action: UIAction? = nil) -> UIButton {
    var configuration: UIButton.Configuration
    if #available(iOS 26.0, *) {
      configuration = .glass()
    } else {
      configuration = .tinted()
      configuration.cornerStyle = .capsule
    }
    configuration.title = title
    configuration.image = UIImage(systemName: symbol)
    configuration.imagePadding = 6
    configuration.preferredSymbolConfigurationForImage = .init(textStyle: .footnote)
    configuration.titleTextAttributesTransformer = .init { attributes in
      var attributes = attributes
      attributes.font = Theme.font(.subheadline, weight: .semibold)
      return attributes
    }
    let button = UIButton(configuration: configuration, primaryAction: nil)
    button.translatesAutoresizingMaskIntoConstraints = false
    button.titleLabel?.adjustsFontForContentSizeCategory = true
    if let action { button.addAction(action, for: .primaryActionTriggered) }
    return button
  }
}
