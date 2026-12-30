import Testing

@testable import MarkdownLab

@MainActor
@Suite(.timeLimit(.minutes(1)))
struct RenderCoordinatorTests {
  let coordinator = RenderCoordinator()

  @Test func reportsTheResultOfARender() async throws {
    var results: [Result<Duration, any Error>] = []
    await coordinator.render("text", with: StubRenderer()) { results.append($0) }.value

    try #require(results.count == 1)
    #expect(try results[0].get() >= .zero)
  }

  @Test func reportsAFailure() async throws {
    var results: [Result<Duration, any Error>] = []
    await coordinator.render("text", with: FailingRenderer()) { results.append($0) }.value

    try #require(results.count == 1)
    #expect(throws: FailingRenderer.Failure.self) { try results[0].get() }
  }

  @Test func aNewRenderCancelsThePreviousOne() async {
    let renderer = GatedRenderer()
    let first = coordinator.render("first", with: renderer)
    await renderer.waitUntilStarted("first")
    let second = coordinator.render("second", with: renderer)

    #expect(first.isCancelled)
    #expect(second.isCancelled == false)

    renderer.release("first")
    await renderer.waitUntilStarted("second")
    renderer.release("second")
    await second.value
  }

  @Test func aStaleRenderNeverReplacesANewerOne() async {
    let renderer = GatedRenderer()
    var completed: [String] = []
    coordinator.render("stale", with: renderer) { _ in completed.append("stale") }
    await renderer.waitUntilStarted("stale")
    let newest = coordinator.render("newest", with: renderer) { _ in completed.append("newest") }

    renderer.release("stale")
    await renderer.waitUntilStarted("newest")
    renderer.release("newest")
    await newest.value

    #expect(renderer.displayed == "newest")
    #expect(completed == ["newest"])
  }

  @Test func skipsRendersSupersededBeforeTheyStart() async {
    let renderer = GatedRenderer()
    coordinator.render("first", with: renderer)
    await renderer.waitUntilStarted("first")
    coordinator.render("second", with: renderer)
    let third = coordinator.render("third", with: renderer)

    renderer.release("first")
    await renderer.waitUntilStarted("third")
    renderer.release("third")
    await third.value

    #expect(renderer.started == ["first", "third"])
  }

  @Test func cancelSuppressesTheCompletion() async {
    let renderer = GatedRenderer()
    var completions = 0
    let task = coordinator.render("text", with: renderer) { _ in completions += 1 }
    await renderer.waitUntilStarted("text")
    coordinator.cancel()
    renderer.release("text")
    await task.value

    #expect(completions == 0)
  }
}
