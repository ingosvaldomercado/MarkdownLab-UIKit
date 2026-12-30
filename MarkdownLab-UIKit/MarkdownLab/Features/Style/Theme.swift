import UIKit

/// The colors, spacing and fonts shared by every screen and by the renderers we style ourselves.
enum Theme {
  enum Color {
    static let background = UIColor.systemGroupedBackground
    static let card = UIColor.secondarySystemGroupedBackground
    static let codeBackground = UIColor.tertiarySystemFill
    static let accent = dynamic(light: 0x4B3FD1, dark: 0xA59BFF)
    static let supported = dynamic(light: 0x1E7D38, dark: 0x4CD97B)
    static let partial = dynamic(light: 0xA85500, dark: 0xFFB340)
    static let unsupported = dynamic(light: 0xC62828, dark: 0xFF7A70)

    private static func dynamic(light: Int, dark: Int) -> UIColor {
      UIColor { $0.userInterfaceStyle == .dark ? rgb(dark) : rgb(light) }
    }

    private static func rgb(_ hex: Int) -> UIColor {
      UIColor(
        red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
  }

  enum Spacing {
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
    static let extraLarge: CGFloat = 24
  }

  static let cardCornerRadius: CGFloat = 20
  static let codeCornerRadius: CGFloat = 12
  /// Keeps lines readable on a wide iPad.
  static let maximumContentWidth: CGFloat = 820

  /// A font that follows Dynamic Type. Without `traits` it uses the system's current text size.
  static func font(
    _ style: UIFont.TextStyle,
    weight: UIFont.Weight? = nil,
    design: UIFontDescriptor.SystemDesign = .default,
    italic: Bool = false,
    traits: UITraitCollection? = nil
  ) -> UIFont {
    let base = UIFontDescriptor.preferredFontDescriptor(
      withTextStyle: style, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large))
    var descriptor = UIFont.systemFont(
      ofSize: base.pointSize, weight: weight ?? defaultWeight(of: style)
    ).fontDescriptor
    descriptor = descriptor.withDesign(design) ?? descriptor
    if italic {
      let symbolic = descriptor.symbolicTraits.union(.traitItalic)
      descriptor = descriptor.withSymbolicTraits(symbolic) ?? descriptor
    }
    return UIFontMetrics(forTextStyle: style)
      .scaledFont(for: UIFont(descriptor: descriptor, size: 0), compatibleWith: traits)
  }

  private static func defaultWeight(of style: UIFont.TextStyle) -> UIFont.Weight {
    style == .headline ? .semibold : .regular
  }
}
