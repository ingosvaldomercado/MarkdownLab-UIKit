# Results

Coverage describes what appears on screen in this app. Supported: correct. Partial: readable with
losses. Unsupported: source text or missing.

## Coverage

| Element | Foundation | MarkdownView | Notes |
|---|---|---|---|
| Headings | Supported | Partial | MarkdownView: all levels look the same |
| Emphasis | Supported | Partial | MarkdownView: italic is underlined |
| Links | Supported | Supported |  |
| Blockquotes | Supported | Partial | MarkdownView: nested quotes lose their level |
| Thematic breaks | Supported | Supported |  |
| Ordered lists | Supported | Supported |  |
| Unordered lists | Supported | Supported |  |
| Nested lists | Supported | Supported |  |
| Task lists | Unsupported | Supported | Foundation: `[x]` stays as text |
| Inline code | Supported | Supported |  |
| Code blocks | Partial | Supported | Foundation: long lines wrap, no syntax colors |
| Tables | Partial | Supported | Foundation: long cells and many columns lose their alignment |
| Images | Unsupported | Unsupported | Foundation: only the alternative text. MarkdownView: only the URL |
| Math | Unsupported | Supported | Foundation: stays as source |
| Embedded HTML | Unsupported | Unsupported | Foundation: tags stay as text. MarkdownView: tags stay as text, except `<br>` |

Foundation returns block types without any styling. The block styles above are our own code, in
`Renderers/Foundation/PresentationIntentStyler.swift`.

MarkdownView uses its default theme, with the link and emphasis color of the app. Our wrapper,
`Renderers/MarkdownView/MarkdownViewRenderer.swift`, updates its height and turns on tiled drawing.

## Accessibility

| Library | VoiceOver | Dynamic Type |
|---|---|---|
| Foundation | Text, links and heading levels are exposed. Listening to it is pending | Yes |
| MarkdownView | The text is not exposed, so it cannot be read | Yes, when it renders again |

## Measurements

| Library | Time to first render | Peak memory | Cache |
|---|---|---|---|
| Foundation | pending | pending | pending |
| MarkdownView | pending | pending | pending |
