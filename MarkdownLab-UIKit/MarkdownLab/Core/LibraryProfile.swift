import Foundation

/// What a library hands back to the app.
enum RendererOutput: String, Hashable, Sendable {
  case attributedString = "NSAttributedString"
  case view = "UIView"
  case syntaxTree = "AST (parser only)"
}

/// The Markdown elements that the fixtures exercise.
enum MarkdownElementKind: String, CaseIterable, Hashable, Sendable {
  case headings = "Headings"
  case emphasis = "Emphasis"
  case links = "Links"
  case blockquotes = "Blockquotes"
  case thematicBreaks = "Thematic breaks"
  case orderedLists = "Ordered lists"
  case unorderedLists = "Unordered lists"
  case nestedLists = "Nested lists"
  case taskLists = "Task lists"
  case inlineCode = "Inline code"
  case codeBlocks = "Code blocks"
  case tables = "Tables"
  case images = "Images"
  case math = "Math"
  case embeddedHTML = "Embedded HTML"
}

enum SupportLevel: String, CaseIterable, Hashable, Sendable {
  case supported = "Supported"
  case partial = "Partial"
  case unsupported = "Unsupported"
}

/// The editorial content of the Detail screen. It is separate from `RendererInfo` to keep the
/// renderer contract small.
struct LibraryProfile: Hashable, Sendable {
  let output: RendererOutput
  let summary: String
  let exampleCode: String
  /// The `Package.swift` line, or `nil` when the library is part of the SDK.
  let packageDependency: String?
  let advantages: [String]
  let disadvantages: [String]
  let coverage: [MarkdownElementKind: SupportLevel]
}
