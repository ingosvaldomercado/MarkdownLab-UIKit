import Foundation

/// The Markdown documents shared by every library.
enum Fixture: String, CaseIterable, Identifiable, Sendable {
  case basic
  case lists
  case code
  case tables
  case images
  case math
  case edgeCases = "edge-cases"
  case empty
  case long
  case full

  static let directory = "Fixtures"

  var id: String { rawValue }

  var title: String {
    switch self {
    case .edgeCases: "Edge cases"
    default: rawValue.capitalized
    }
  }

  func url(in bundle: Bundle = .main) throws -> URL {
    guard
      let url = bundle.url(
        forResource: rawValue, withExtension: "md", subdirectory: Self.directory)
    else { throw FixtureError.missing(rawValue) }
    return url
  }

  func markdown(in bundle: Bundle = .main) throws -> String {
    try String(contentsOf: url(in: bundle), encoding: .utf8)
  }
}

enum FixtureError: LocalizedError, Equatable {
  case missing(String)

  var errorDescription: String? {
    switch self {
    case .missing(let name): "The fixture \(name).md is not in the app bundle."
    }
  }
}
