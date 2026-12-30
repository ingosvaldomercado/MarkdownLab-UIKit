import Testing

@testable import MarkdownLab

@MainActor
struct RendererRegistryTests {
  let registry = RendererRegistry(entries: [
    RendererEntry(StubRenderer.self, profile: .stub),
    RendererEntry(OtherStubRenderer.self, profile: .stub),
  ])

  @Test func keepsTheRegistrationOrder() {
    #expect(registry.entries.map(\.id) == ["stub", "other"])
  }

  @Test func findsAnEntryByIdentifier() throws {
    let entry = try #require(registry.entry(id: "other"))
    #expect(entry.info == OtherStubRenderer.info)
    #expect(entry.makeRenderer() is OtherStubRenderer)
  }

  @Test func returnsNothingForAnUnknownIdentifier() {
    #expect(registry.entry(id: "unknown") == nil)
  }

  @Test func ignoresDuplicatedIdentifiers() {
    let entry = RendererEntry(StubRenderer.self, profile: .stub)
    #expect(RendererRegistry(entries: [entry, entry]).entries.count == 1)
  }

  @Test func createsANewRendererEachTime() throws {
    let entry = try #require(registry.entry(id: "stub"))
    #expect(entry.makeRenderer() !== entry.makeRenderer())
  }
}
