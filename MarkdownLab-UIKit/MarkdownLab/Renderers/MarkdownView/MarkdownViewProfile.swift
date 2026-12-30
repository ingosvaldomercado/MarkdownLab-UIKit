extension LibraryProfile {
  static let markdownView = LibraryProfile(
    output: .view,
    summary: "A UIKit view made for chat answers that arrive while they are being written.",
    exampleCode: """
      import MarkdownParser
      import MarkdownView
      import UIKit

      let markdownView = MarkdownTextView()
      markdownView.linkHandler = { link, _, _ in
          // Open the link.
      }

      // The parser can run outside the main thread.
      let result = MarkdownParser().parse(markdown)
      let theme = MarkdownTheme()
      let content = MarkdownContent(
          parserResult: result, theme: theme
      )
      markdownView.setContentImmediately(content, theme: theme)

      // The view does not update its height by itself.
      let height = markdownView.boundingSize(for: width).height
      """,
    packageDependency: """
      .package(
          url: "https://github.com/Lakr233/MarkdownView",
          exact: "4.9.4"
      )
      """,
    advantages: [
      "Tables, code blocks and math look finished without any styling code.",
      "Code blocks have syntax colors, line numbers, and buttons to copy or expand them.",
      "Wide tables and long code lines scroll sideways instead of breaking the layout.",
      "Built for streaming: it can redraw while the text is still arriving.",
      "The parser is a separate product and can run outside the main thread.",
    ],
    disadvantages: [
      "VoiceOver cannot read the text: the library gives it no accessible elements. Only the buttons "
        + "in code blocks and tables have labels.",
      "Every heading level looks the same, and the theme has no option to change it.",
      "Italic text is underlined instead of slanted, so it can look like a link.",
      "Images are replaced by their URL, and the alternative text is lost.",
      "Nested quotes lose their level.",
      "The view does not update its height when its width changes, and very long documents need "
        + "tiled drawing turned on. Our wrapper does both.",
      "Adds five more packages, including one for math.",
    ],
    coverage: [
      .headings: .partial,
      .emphasis: .partial,
      .links: .supported,
      .blockquotes: .partial,
      .thematicBreaks: .supported,
      .orderedLists: .supported,
      .unorderedLists: .supported,
      .nestedLists: .supported,
      .taskLists: .supported,
      .inlineCode: .supported,
      .codeBlocks: .supported,
      .tables: .supported,
      .images: .unsupported,
      .math: .supported,
      .embeddedHTML: .unsupported,
    ])
}
