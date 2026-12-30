import Foundation

/// Runs renders one at a time, so a stale result can never replace a newer one.
///
/// A new render cancels the previous one and waits for it to finish before it starts. The wait
/// matters because some libraries cannot be interrupted: without it, a cancelled render could
/// still write to the view after the newer one.
@MainActor
final class RenderCoordinator {
  typealias Completion = @MainActor (Result<Duration, any Error>) -> Void

  private var current: Task<Void, Never>?
  private var generation = 0

  deinit { current?.cancel() }

  /// Renders `markdown` and reports how long it took. Superseded renders never call `completion`.
  @discardableResult
  func render(
    _ markdown: String,
    with renderer: any MarkdownRenderer,
    completion: @escaping Completion = { _ in }
  ) -> Task<Void, Never> {
    generation += 1
    let requested = generation
    let previous = current
    previous?.cancel()

    let task = Task { [weak self] in
      await previous?.value
      guard !Task.isCancelled else { return }

      let clock = ContinuousClock()
      let start = clock.now
      let result: Result<Duration, any Error>
      do {
        try await renderer.render(markdown)
        result = .success(clock.now - start)
      } catch {
        result = .failure(error)
      }

      guard !Task.isCancelled, let self, self.generation == requested else { return }
      completion(result)
    }
    current = task
    return task
  }

  func cancel() {
    generation += 1
    current?.cancel()
  }
}
