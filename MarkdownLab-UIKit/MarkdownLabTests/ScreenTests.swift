import Testing
import UIKit

@testable import MarkdownLab

@MainActor
@Suite(.timeLimit(.minutes(1)))
struct DetailViewControllerTests {
  @Test func showsTheNameOfTheLibrary() {
    let detail = DetailViewController(entry: RendererEntry(StubRenderer.self, profile: .stub))
    #expect(detail.title == "Stub")
  }

  @Test func changingTheFixtureQuicklyShowsOnlyTheLastOne() async throws {
    let detail = DetailViewController(entry: RendererEntry(GatedRenderer.self, profile: .stub))
    let renderer = try #require(detail.renderer as? GatedRenderer)
    let basic = try Fixture.basic.markdown()
    let code = try Fixture.code.markdown()

    detail.loadViewIfNeeded()
    await renderer.waitUntilStarted(basic)
    detail.show(.lists)
    let last = try #require(detail.show(.code))
    renderer.release(basic)
    await renderer.waitUntilStarted(code)
    renderer.release(code)
    await last.value

    #expect(renderer.started == [basic, code])
    #expect(renderer.displayed == code)
    #expect(detail.fixture == .code)
  }

  @Test func isReleasedAfterClosing() async throws {
    weak var released: DetailViewController?
    do {
      let detail = DetailViewController(
        entry: RendererEntry(FoundationRenderer.self, profile: .foundation))
      detail.loadViewIfNeeded()
      await detail.show(.lists)?.value
      released = detail
    }
    // UIKit may keep a reference until the current run loop turn ends.
    for _ in 0..<50 where released != nil { try await Task.sleep(for: .milliseconds(20)) }
    #expect(released == nil)
  }
}

@MainActor
struct PreviewContainerViewTests {
  /// Lays out content of the given height in a container that may grow up to 300 points.
  private func height(forContent contentHeight: CGFloat) -> CGFloat {
    let container = PreviewContainerView()
    let content = UIView()
    content.heightAnchor.constraint(equalToConstant: contentHeight).isActive = true
    container.show(content)
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 600))
    parent.addSubview(container)
    NSLayoutConstraint.activate([
      container.topAnchor.constraint(equalTo: parent.topAnchor),
      container.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
      container.widthAnchor.constraint(equalToConstant: 200),
      container.heightAnchor.constraint(lessThanOrEqualToConstant: 300),
    ])
    parent.layoutIfNeeded()
    return container.bounds.height
  }

  @Test(arguments: [(100, 100), (5_000, 300)] as [(CGFloat, CGFloat)])
  func growsUpToItsMaximum(contentHeight: CGFloat, expected: CGFloat) {
    #expect(height(forContent: contentHeight) == expected)
  }

  @Test func scrollsTextThatIsTallerThanItsMaximum() {
    let text = SelectableTextView()
    text.text = String(repeating: "line\n", count: 200)
    let container = PreviewContainerView()
    container.show(text)
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 600))
    parent.addSubview(container)
    NSLayoutConstraint.activate([
      container.topAnchor.constraint(equalTo: parent.topAnchor),
      container.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
      container.widthAnchor.constraint(equalToConstant: 200),
      container.heightAnchor.constraint(lessThanOrEqualToConstant: 300),
    ])
    parent.layoutIfNeeded()

    #expect(container.bounds.height == 300)
    #expect(container.scrollView.contentSize.height > 1_000)
  }

  @Test func replacesTheOldContent() {
    let container = PreviewContainerView()
    let first = UIView()
    let second = UIView()
    container.show(first)
    container.show(second)
    #expect(first.superview == nil)
    #expect(second.isDescendant(of: container))
  }
}
