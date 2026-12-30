import Foundation

/// One library in the catalog: its description and a way to create its renderer.
struct RendererEntry: Identifiable, Sendable {
  let info: RendererInfo
  let profile: LibraryProfile
  let makeRenderer: @MainActor @Sendable () -> any MarkdownRenderer

  var id: RendererInfo.ID { info.id }

  @MainActor
  init<Renderer: MarkdownRenderer>(_ type: Renderer.Type, profile: LibraryProfile) {
    info = type.info
    self.profile = profile
    makeRenderer = { type.init() }
  }
}

/// The ordered list of libraries that the app can show.
struct RendererRegistry: Sendable {
  let entries: [RendererEntry]

  /// Keeps the first entry when two share an identifier, because lists need unique identifiers.
  init(entries: [RendererEntry]) {
    var seen = Set<RendererInfo.ID>()
    self.entries = entries.filter { seen.insert($0.id).inserted }
  }

  func entry(id: RendererInfo.ID) -> RendererEntry? {
    entries.first { $0.id == id }
  }
}

extension RendererRegistry {
  /// Every library included in the app.
  @MainActor static let live = RendererRegistry(entries: [
    RendererEntry(FoundationRenderer.self, profile: .foundation),
    RendererEntry(MarkdownViewRenderer.self, profile: .markdownView),
  ])
}
