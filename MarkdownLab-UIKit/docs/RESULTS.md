# Results

Coverage describes what appears on screen in this app. Supported: correct. Partial: readable with
losses. Unsupported: source text or missing.

## Coverage

| Element | Foundation | Notes |
|---|---|---|
| Headings | Supported |  |
| Emphasis | Supported |  |
| Links | Supported |  |
| Blockquotes | Supported |  |
| Thematic breaks | Supported |  |
| Ordered lists | Supported |  |
| Unordered lists | Supported |  |
| Nested lists | Supported |  |
| Task lists | Unsupported | `[x]` stays as text |
| Inline code | Supported |  |
| Code blocks | Partial | Long lines wrap, no syntax colors |
| Tables | Partial | Long cells and many columns lose their alignment |
| Images | Unsupported | Only the alternative text |
| Math | Unsupported | Stays as source |
| Embedded HTML | Unsupported | Tags stay as text |

Foundation returns block types without any styling. The block styles above are our own code, in
`Renderers/Foundation/PresentationIntentStyler.swift`.

## Measurements

| Library | Time to first render | Peak memory | Cache |
|---|---|---|---|
| Foundation | pending | pending | pending |
