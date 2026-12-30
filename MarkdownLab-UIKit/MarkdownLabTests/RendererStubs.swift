import UIKit

@testable import MarkdownLab

@MainActor
final class StubRenderer: MarkdownRenderer {
  static let info = RendererInfo(id: "stub", name: "Stub", version: "1.0", repositoryURL: nil)

  let view = UIView()
  var onLinkTap: ((URL) -> Void)?

  func render(_ markdown: String) async throws {}
}

@MainActor
final class OtherStubRenderer: MarkdownRenderer {
  static let info = RendererInfo(
    id: "other", name: "Other", version: "2.0", repositoryURL: URL(string: "https://example.com"))

  let view = UIView()
  var onLinkTap: ((URL) -> Void)?

  func render(_ markdown: String) async throws {}
}

/// Suspends each render until the test releases it, and ignores cancellation on purpose, like a
/// library that cannot be interrupted.
@MainActor
final class GatedRenderer: MarkdownRenderer {
  static let info = RendererInfo(id: "gated", name: "Gated", version: "1.0", repositoryURL: nil)

  let view = UIView()
  var onLinkTap: ((URL) -> Void)?
  private(set) var started: [String] = []
  private(set) var displayed: String?
  private var gates: [String: CheckedContinuation<Void, Never>] = [:]

  func render(_ markdown: String) async throws {
    started.append(markdown)
    await withCheckedContinuation { gates[markdown] = $0 }
    displayed = markdown
  }

  func release(_ markdown: String) {
    gates.removeValue(forKey: markdown)?.resume()
  }

  func waitUntilStarted(_ markdown: String) async {
    while gates[markdown] == nil { await Task.yield() }
  }
}

@MainActor
final class FailingRenderer: MarkdownRenderer {
  struct Failure: Error {}

  static let info = RendererInfo(id: "failing", name: "Failing", version: "1.0", repositoryURL: nil)

  let view = UIView()
  var onLinkTap: ((URL) -> Void)?

  func render(_ markdown: String) async throws { throw Failure() }
}

extension LibraryProfile {
  static let stub = LibraryProfile(
    output: .view, summary: "", exampleCode: "", packageDependency: nil,
    advantages: [], disadvantages: [], coverage: [:])
}
