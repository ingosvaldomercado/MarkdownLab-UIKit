#### Architecture

## Stack

| Item | Value |
|---|---|
|Platform|	iOS 16.0+ (minimum required by MarkdownView)|
|Toolchain|	Swift 6.2+ (required by swift-markdown)|
|UI|	UIKit only, programmatic Auto Layout|
|Dependencies|	Swift Package Manager only|
|Tests|	Swift Testing; XCTest for UI and performance|
|Project and scheme|	MarkdownLab|


## Project structure

AGENT.md
instructions/             # Detailed instructions, one topic per file
docs/RESULTS.md           # Measured results
MarkdownLab/
├── App/                  # AppDelegate, SceneDelegate, navigation
├── Core/                 # MarkdownRenderer, registry, models
├── Renderers/            # One folder per library
│   ├── Foundation/
│   ├── MarkdownView/
│   ├── MarkdownDisplayView/
│   ├── SwiftMarkdown/
│   ├── MarkdownKit/
│   └── CDMarkdownKit/
     (Any other libraries)
├── Features/             # Catalog, Detail, Playground, Cells
└── Resources/Fixtures/
MarkdownLabTests/
MarkdownLabUITests/

Every library sits behind this contract:
```
swift
@MainActor
protocol MarkdownRenderer: AnyObject {
    static var info: RendererInfo { get }
    var view: UIView { get }
    var onLinkTap: ((URL) -> Void)? { get set }

    init()
    func render(_ markdown: String) async throws
}

struct RendererInfo: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let version: String
    let repositoryURL: URL?
}
```

## Screens
Catalog: list of libraries with name, version, type and repository link.
Detail: renders the selected fixture with one library. The user can switch fixtures and view the Markdown source.
Playground: UITextView input with live preview and a library picker.
Cells: Markdown inside self-sizing UICollectionView cells, to test reuse and height calculation.

