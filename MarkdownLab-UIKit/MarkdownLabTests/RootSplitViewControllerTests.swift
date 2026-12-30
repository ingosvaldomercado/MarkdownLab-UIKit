import Testing
import UIKit

@testable import MarkdownLab

@MainActor
@Suite(.timeLimit(.minutes(1)))
struct RootSplitViewControllerTests {
  private let split = RootSplitViewController(
    registry: RendererRegistry(entries: [
      RendererEntry(StubRenderer.self, profile: .stub),
      RendererEntry(OtherStubRenderer.self, profile: .stub),
    ]))
  private let parent = UIViewController()
  private let window: UIWindow

  init() throws {
    let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
    window = UIWindow(windowScene: scene)
    parent.addChild(split)
  }

  private func setWidth(_ sizeClass: UIUserInterfaceSizeClass) {
    parent.setOverrideTraitCollection(
      UITraitCollection(horizontalSizeClass: sizeClass), forChild: split)
  }

  private func show() {
    split.view.frame = parent.view.bounds
    parent.view.addSubview(split.view)
    split.didMove(toParent: parent)
    window.rootViewController = parent
    window.isHidden = false
    window.layoutIfNeeded()
  }

  private var detailTitle: String? {
    let navigation = split.viewController(for: .secondary) as? UINavigationController
    return navigation?.viewControllers.first?.title
  }

  @Test func startsAtTheCatalogWhenNarrow() async throws {
    setWidth(.compact)
    show()
    try await Task.sleep(for: .milliseconds(300))
    #expect(split.isCollapsed)
    #expect(detailTitle == nil)
    window.isHidden = true
  }

  @Test func showsTheFirstLibraryWhenWide() async throws {
    setWidth(.regular)
    show()
    try await Task.sleep(for: .milliseconds(300))
    #expect(split.isCollapsed == false)
    #expect(detailTitle == "Stub")
    window.isHidden = true
  }

  @Test func fillsTheSecondColumnWhenItGetsWider() async throws {
    setWidth(.compact)
    show()
    try await Task.sleep(for: .milliseconds(300))
    setWidth(.regular)
    window.layoutIfNeeded()
    try await Task.sleep(for: .milliseconds(300))
    #expect(split.isCollapsed == false)
    #expect(detailTitle == "Stub")
    window.isHidden = true
  }
}
