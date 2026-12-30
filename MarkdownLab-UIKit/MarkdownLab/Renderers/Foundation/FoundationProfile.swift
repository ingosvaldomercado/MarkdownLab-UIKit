extension LibraryProfile {
  static let foundation = LibraryProfile(
    output: .attributedString,
    summary: "The Markdown parser included in the SDK. It is the baseline for the comparison.",
    exampleCode: """
      import UIKit

      let parsed = try AttributedString(
          markdown: markdown,
          options: .init(interpretedSyntax: .full)
      )

      // Foundation labels each run with its block, but it
      // does not add line breaks, markers or fonts.
      for run in parsed.runs {
          let block = run.presentationIntent
          let style = run.inlinePresentationIntent
          // Build your own NSAttributedString here.
      }

      textView.attributedText = styledText
      """,
    packageDependency: nil,
    advantages: [
      "No dependencies: nothing to update and no size added to the app.",
      "Maintained by Apple and available from iOS 15.",
      "Parses outside the main thread and returns a Sendable value.",
      "The result is text, so selection, links and Dynamic Type use system features.",
    ],
    disadvantages: [
      "Only inline styles come ready to show. Headings, lists, quotes, code blocks and tables here "
        + "are styled by about 300 lines of our own code.",
      "Images are returned as a URL and alternative text. Nothing loads or draws them.",
      "Task lists, math and HTML stay as source text.",
      "iOS has no text tables, so long cells do not stay inside their column.",
    ],
    coverage: [
      .headings: .supported,
      .emphasis: .supported,
      .links: .supported,
      .blockquotes: .supported,
      .thematicBreaks: .supported,
      .orderedLists: .supported,
      .unorderedLists: .supported,
      .nestedLists: .supported,
      .taskLists: .unsupported,
      .inlineCode: .supported,
      .codeBlocks: .partial,
      .tables: .partial,
      .images: .unsupported,
      .math: .unsupported,
      .embeddedHTML: .unsupported,
    ])
}
