import UIKit

/// Turns the output of Foundation's parser into text that can be shown.
///
/// Foundation only labels each run with its block (`presentationIntent`) and its inline style. It
/// adds no line breaks, list markers, indents or fonts, so this type does.
struct PresentationIntentStyler {
  private let traits: UITraitCollection
  private let indentStep: CGFloat
  private let blockSpacing: CGFloat

  init(category: UIContentSizeCategory) {
    traits = UITraitCollection(preferredContentSizeCategory: category)
    let metrics = UIFontMetrics(forTextStyle: .body)
    indentStep = metrics.scaledValue(for: 24, compatibleWith: traits)
    blockSpacing = metrics.scaledValue(for: 12, compatibleWith: traits)
  }

  /// - Throws: `CancellationError` when the current task is cancelled.
  func style(_ parsed: AttributedString) throws -> sending NSAttributedString {
    let blocks = Self.blocks(in: parsed)
    let result = NSMutableAttributedString()
    var markedItems = Set<Int>()
    var index = 0

    while index < blocks.count {
      try Task.checkCancellation()
      if result.length > 0 { result.append(NSAttributedString(string: "\n")) }

      let block = blocks[index]
      if let table = block.table {
        let cells = blocks[index...].prefix { $0.table?.id == table.id }
        result.append(tableText(Array(cells), columns: table.columns, indent: indent(of: block)))
        index += cells.count
      } else {
        // Only the first block of a list item shows its marker.
        let marker = block.listItem.flatMap {
          markedItems.insert($0.id).inserted ? $0.marker : nil
        }
        result.append(blockText(block, marker: marker))
        index += 1
      }
    }
    return result
  }
}

// MARK: - Blocks

extension PresentationIntentStyler {
  fileprivate struct Segment {
    let text: String
    let inline: InlinePresentationIntent
    let link: URL?
    let isImage: Bool
  }

  fileprivate struct Block {
    /// From the innermost component to the outermost one.
    let components: [PresentationIntent.IntentType]
    var segments: [Segment]

    var id: Int? { components.first?.identity }

    var headingLevel: Int? {
      for case .header(let level) in components.map(\.kind) { return level }
      return nil
    }

    var isCode: Bool {
      components.contains { if case .codeBlock = $0.kind { true } else { false } }
    }

    /// Foundation gives no intent to HTML blocks.
    var isHTML: Bool { components.isEmpty }
    var isThematicBreak: Bool { components.contains { $0.kind == .thematicBreak } }
    var quoteDepth: Int { components.count { $0.kind == .blockQuote } }

    var listDepth: Int {
      components.count { if case .listItem = $0.kind { true } else { false } }
    }

    /// The innermost list item that contains the block.
    var listItem: (id: Int, marker: String)? {
      for (index, component) in components.enumerated() {
        guard case .listItem(let ordinal) = component.kind else { continue }
        let isOrdered = components[index...].dropFirst().first?.kind == .orderedList
        return (component.identity, isOrdered ? "\(ordinal)." : "•")
      }
      return nil
    }

    var table: (id: Int, columns: [PresentationIntent.TableColumn])? {
      for component in components {
        if case .table(let columns) = component.kind { return (component.identity, columns) }
      }
      return nil
    }

    var tableRow: (id: Int, isHeader: Bool)? {
      for component in components {
        switch component.kind {
        case .tableHeaderRow: return (component.identity, true)
        case .tableRow: return (component.identity, false)
        default: continue
        }
      }
      return nil
    }

    var tableColumn: Int? {
      for case .tableCell(let column) in components.map(\.kind) { return column }
      return nil
    }
  }

  fileprivate static func blocks(in parsed: AttributedString) -> [Block] {
    var blocks: [Block] = []
    for run in parsed.runs {
      let components = run.presentationIntent?.components ?? []
      let segment = Segment(
        text: String(parsed[run.range].characters), inline: run.inlinePresentationIntent ?? [],
        link: run.link, isImage: run.imageURL != nil)
      // HTML blocks have no intent, so each of them is a block of its own.
      if let id = components.first?.identity, let last = blocks.indices.last, blocks[last].id == id
      {
        blocks[last].segments.append(segment)
      } else {
        blocks.append(Block(components: components, segments: [segment]))
      }
    }
    return blocks
  }
}

// MARK: - Text

extension PresentationIntentStyler {
  fileprivate func blockText(_ block: Block, marker: String?) -> NSAttributedString {
    let text = NSMutableAttributedString()
    for segment in block.segments { text.append(inlineText(segment, in: block)) }
    trimTrailingNewlines(text)

    let paragraph = NSMutableParagraphStyle()
    paragraph.headIndent = indent(of: block)
    paragraph.firstLineHeadIndent = paragraph.headIndent
    paragraph.paragraphSpacing = block.listDepth > 0 ? blockSpacing / 2 : blockSpacing

    if let marker {
      paragraph.firstLineHeadIndent = max(0, paragraph.headIndent - indentStep)
      paragraph.tabStops = [NSTextTab(textAlignment: .natural, location: paragraph.headIndent)]
      let attributes: [NSAttributedString.Key: Any] = [
        .font: Theme.font(.body, traits: traits), .foregroundColor: UIColor.secondaryLabel,
      ]
      text.insert(NSAttributedString(string: marker + "\t", attributes: attributes), at: 0)
    }
    if block.isThematicBreak { paragraph.alignment = .center }
    if let level = block.headingLevel {
      paragraph.paragraphSpacingBefore = blockSpacing / 2
      text.addAttribute(
        .accessibilityTextHeadingLevel, value: level,
        range: NSRange(location: 0, length: text.length))
    }
    apply(paragraph, to: text, tight: block.isCode || block.isHTML)
    return text
  }

  private func inlineText(_ segment: Segment, in block: Block, bold: Bool = false)
    -> NSAttributedString
  {
    let isCode = block.isCode || segment.inline.contains(.code)
    let isBold = bold || segment.inline.contains(.stronglyEmphasized)
    let isItalic = segment.inline.contains(.emphasized)

    var color = UIColor.label
    if block.quoteDepth > 0 || segment.isImage { color = .secondaryLabel }
    if block.isThematicBreak { color = .separator }

    var attributes: [NSAttributedString.Key: Any] = [.foregroundColor: color]
    if let level = block.headingLevel {
      attributes[.font] = headingFont(level: level, isCode: isCode, isItalic: isItalic)
    } else {
      attributes[.font] = Theme.font(
        isCode ? .callout : .body, weight: isBold ? .bold : nil,
        design: isCode ? .monospaced : .default, italic: isItalic, traits: traits)
    }
    if isCode { attributes[.backgroundColor] = Theme.Color.codeBackground }
    if segment.inline.contains(.strikethrough) {
      attributes[.strikethroughStyle] = NSUnderlineStyle.single.rawValue
    }
    if let link = segment.link { attributes[.link] = link }

    // A line separator breaks the line without starting a new paragraph.
    let isHardBreak = segment.inline.contains(.lineBreak)
    return NSAttributedString(
      string: isHardBreak ? "\u{2028}" : segment.text, attributes: attributes)
  }

  private func headingFont(level: Int, isCode: Bool, isItalic: Bool) -> UIFont {
    let styles: [UIFont.TextStyle] = [
      .title1, .title2, .title3, .headline, .subheadline, .footnote,
    ]
    return Theme.font(
      styles[min(max(level, 1), styles.count) - 1], weight: .bold,
      design: isCode ? .monospaced : .rounded, italic: isItalic, traits: traits)
  }

  private func indent(of block: Block) -> CGFloat {
    CGFloat(block.listDepth + block.quoteDepth) * indentStep
  }

  private func trimTrailingNewlines(_ text: NSMutableAttributedString) {
    while text.string.hasSuffix("\n") {
      text.deleteCharacters(in: NSRange(location: text.length - 1, length: 1))
    }
  }

  /// With `tight`, the lines stay together and only the last one is followed by a space.
  private func apply(
    _ paragraph: NSMutableParagraphStyle, to text: NSMutableAttributedString, tight: Bool
  ) {
    let whole = NSRange(location: 0, length: text.length)
    text.addAttribute(.paragraphStyle, value: paragraph.copy(), range: whole)
    guard tight else { return }

    let lastBreak = (text.string as NSString).range(of: "\n", options: .backwards)
    guard lastBreak.location != NSNotFound else { return }
    paragraph.paragraphSpacing = 0
    text.addAttribute(
      .paragraphStyle, value: paragraph.copy(),
      range: NSRange(location: 0, length: NSMaxRange(lastBreak)))
  }
}

// MARK: - Tables

extension PresentationIntentStyler {
  /// Lines columns up with tab stops, because iOS has no public text table. Long cells wrap under
  /// the last column.
  fileprivate func tableText(
    _ cells: [Block], columns: [PresentationIntent.TableColumn], indent: CGFloat
  ) -> NSAttributedString {
    var rows: [(id: Int, cells: [Int: NSAttributedString])] = []
    for cell in cells {
      guard let row = cell.tableRow, let column = cell.tableColumn else { continue }
      let text = NSMutableAttributedString()
      for segment in cell.segments {
        text.append(inlineText(segment, in: cell, bold: row.isHeader))
      }
      if rows.last?.id != row.id { rows.append((row.id, [:])) }
      rows[rows.count - 1].cells[column] = text
    }

    let paragraph = tableParagraph(rows.map(\.cells), columns: columns, indent: indent)
    let result = NSMutableAttributedString()
    for row in rows {
      if result.length > 0 { result.append(NSAttributedString(string: "\n")) }
      for column in columns.indices {
        result.append(NSAttributedString(string: "\t"))
        if let cell = row.cells[column] { result.append(cell) }
      }
    }
    apply(paragraph, to: result, tight: true)
    return result
  }

  private func tableParagraph(
    _ rows: [[Int: NSAttributedString]], columns: [PresentationIntent.TableColumn], indent: CGFloat
  ) -> NSMutableParagraphStyle {
    let maximumWidth = indentStep * 7
    // The first tab needs a position after the start of the line.
    var x = indent + 1
    var stops: [NSTextTab] = []
    var lastColumn = x
    for (index, column) in columns.enumerated() {
      let widest = rows.compactMap { $0[index]?.size().width }.max() ?? 0
      let width = min(ceil(widest), maximumWidth)
      lastColumn = x
      switch column.alignment {
      case .center: stops.append(NSTextTab(textAlignment: .center, location: x + width / 2))
      case .right: stops.append(NSTextTab(textAlignment: .right, location: x + width))
      default: stops.append(NSTextTab(textAlignment: .left, location: x))
      }
      x += width + indentStep / 2
    }

    let paragraph = NSMutableParagraphStyle()
    paragraph.firstLineHeadIndent = indent
    paragraph.headIndent = min(lastColumn, maximumWidth)
    paragraph.tabStops = stops
    paragraph.lineSpacing = blockSpacing / 4
    paragraph.paragraphSpacing = blockSpacing
    return paragraph
  }
}
