import Foundation

struct RendererInfo: Identifiable, Hashable, Sendable {
  let id: String
  let name: String
  let version: String
  let repositoryURL: URL?
}
