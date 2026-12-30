import Testing
import UIKit

@testable import MarkdownLab

/// Checks that apply to every library in the app.
@MainActor
@Suite(.timeLimit(.minutes(1)))
struct LiveRegistryTests {
  /// Test arguments are read outside the main actor, so they cannot come from the registry.
  /// `listsTheLibrariesInOrder` keeps both lists equal.
  nonisolated static let libraries = ["foundation", "markdownview"]

  private func entry(_ id: String) throws -> RendererEntry {
    try #require(RendererRegistry.live.entry(id: id))
  }

  @Test func listsTheLibrariesInOrder() {
    #expect(RendererRegistry.live.entries.map(\.id) == Self.libraries)
  }

  @Test(arguments: libraries)
  func everyProfileIsComplete(library: String) throws {
    let profile = try entry(library).profile
    #expect(Set(profile.coverage.keys) == Set(MarkdownElementKind.allCases))
    #expect(profile.exampleCode.isEmpty == false)
    #expect(profile.advantages.isEmpty == false)
    #expect(profile.disadvantages.isEmpty == false)
  }

  /// A library is either part of the SDK, or has a repository and a package with its version.
  @Test(arguments: libraries)
  func packagesPointToTheirRepository(library: String) throws {
    let entry = try entry(library)
    guard let dependency = entry.profile.packageDependency else {
      #expect(entry.info.repositoryURL == nil)
      return
    }
    let repository = try #require(entry.info.repositoryURL)
    #expect(dependency.contains(repository.absoluteString))
    #expect(dependency.contains("exact: \"\(entry.info.version)\""))
  }

  @Test(arguments: libraries, Fixture.allCases)
  func everyLibraryRendersEveryFixture(library: String, fixture: Fixture) async throws {
    let renderer = try entry(library).makeRenderer()
    let container = PreviewContainerView()
    container.show(renderer.view)
    // Some libraries only lay out their content inside a window.
    let parent = UIWindow(frame: CGRect(x: 0, y: 0, width: 350, height: 600))
    parent.isHidden = false
    parent.addSubview(container)
    NSLayoutConstraint.activate([
      container.topAnchor.constraint(equalTo: parent.topAnchor),
      container.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
      container.widthAnchor.constraint(equalToConstant: 350),
      container.heightAnchor.constraint(lessThanOrEqualToConstant: 600),
    ])
    parent.layoutIfNeeded()

    try await renderer.render(try fixture.markdown())
    parent.layoutIfNeeded()

    let height = container.scrollView.contentSize.height
    if fixture == .empty {
      #expect(height < 60)
    } else {
      #expect(height > 200)
    }
  }
}
