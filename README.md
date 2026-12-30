# MarkdownLab-UIKit

A UIKit demo app that compares the active Markdown libraries for iOS. Every library renders the same
content under the same conditions, so you can decide with evidence which one fits your use case.

It is a comparison tool, not an editor or a production app.

## What it shows

- **Catalog:** the list of libraries, with version, output type and a link to the repository.
- **Detail:** one library at a time, with:
  - a preview of the selected fixture, or its Markdown source
  - a Swift example
  - advantages and disadvantages
  - coverage of each Markdown element
  - the Swift Package Manager line and the repository link

It runs on iPhone and iPad (side by side in split view), with dark mode and Dynamic Type.

## Libraries

| Library | Version | Output | Status |
|---|---|---|---|
| Foundation `NSAttributedString(markdown:)` | iOS SDK | `NSAttributedString` | Done |
| [MarkdownView](https://github.com/Lakr233/MarkdownView) | 4.9.4 | `UIView` | Done |
| [MarkdownDisplayView](https://github.com/zjc19891106/MarkdownDisplayView) | 2.2.3 | `UIView` | Planned |
| [swift-markdown](https://github.com/swiftlang/swift-markdown) | 0.9.0 | Syntax tree (parser only) | Planned |
| [MarkdownKit](https://github.com/bmoliveira/MarkdownKit) | 1.7.3 | `NSAttributedString` | Planned |
| [CDMarkdownKit](https://github.com/chrisdhaan/CDMarkdownKit) | 5.1.0 | `NSAttributedString` | Planned |

## Results so far

Coverage describes what appears on screen in this app. **Supported:** correct. **Partial:** readable
with losses. **Unsupported:** source text or missing.

| Element | Foundation | MarkdownView |
|---|---|---|
| Headings | Supported | Partial |
| Emphasis | Supported | Partial |
| Links | Supported | Supported |
| Blockquotes | Supported | Partial |
| Thematic breaks | Supported | Supported |
| Ordered, unordered and nested lists | Supported | Supported |
| Task lists | Unsupported | Supported |
| Inline code | Supported | Supported |
| Code blocks | Partial | Supported |
| Tables | Partial | Supported |
| Images | Unsupported | Unsupported |
| Math | Unsupported | Supported |
| Embedded HTML | Unsupported | Unsupported |

- **Foundation** adds no dependencies, but it only identifies the blocks. Their styling is code in
  this app.
- **MarkdownView** draws tables, code with syntax colors and math without extra styling. All its
  heading levels look the same, italic text is underlined, and VoiceOver cannot read its text.

Time to first render, peak memory and cache are not measured yet. The details are in
[RESULTS.md](MarkdownLab-UIKit/docs/RESULTS.md).

## Requirements

- iOS 16 or later
- Xcode 26.3, Swift 6

Tested on iOS 18.2 and 26.3 simulators. iOS 16 and 17 and physical devices are still pending.

## Run it

1. Clone the repository.
2. Open `MarkdownLab-UIKit/MarkdownLab.xcodeproj`. Xcode downloads the packages.
3. Select the `MarkdownLab` scheme and a simulator, then run.

To run it on a device, set your own team and bundle identifier in Signing & Capabilities.

## Tests

Unit tests use Swift Testing, and UI tests use XCTest. The `ci` lane checks the format and runs all
of them on an iPhone 17 simulator with iOS 26.3:

```sh
cd MarkdownLab-UIKit
bundle install
bundle exec fastlane ci
```

## Project structure

```
MarkdownLab-UIKit/
├── MarkdownLab/
│   ├── App/          App start and navigation
│   ├── Core/         Renderer contract, registry and models
│   ├── Renderers/    One folder per library
│   ├── Features/     Catalog and Detail screens
│   └── Resources/    Markdown fixtures
├── MarkdownLabTests/
├── MarkdownLabUITests/
├── docs/RESULTS.md   Coverage and measurements
└── PLAN.md           Phases and progress
prompts/              The prompt that runs each phase
```

Every library sits behind the `MarkdownRenderer` protocol. To add one, create its folder in
`Renderers/` with a renderer and a profile, then register it in `RendererRegistry.live`.

## Roadmap

- [x] Core, fixtures and tests
- [x] Foundation, with the Catalog and Detail screens
- [ ] The other libraries, one by one (MarkdownView is done)
- [ ] Playground with live preview, and Markdown inside reusable cells
- [ ] Snapshots and performance measurements

## License

[MIT](LICENSE). Each library has its own license.
