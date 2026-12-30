# Heading level 1

## Heading level 2

### Heading level 3

#### Heading level 4

##### Heading level 5

###### Heading level 6

A paragraph with *italic*, **bold**, ***bold italic*** and ~~strikethrough~~ text. It is long enough to wrap on a phone, so line spacing can be compared.

A second paragraph. This line ends with a hard break.\
This line comes after the break.

Links: an [inline link](https://www.example.com), a [link with a title](https://www.example.com/title "Example title"), a [reference link][reference] and an autolink <https://www.example.com/autolink>.

[reference]: https://www.example.com/reference

> A blockquote with **bold** text.
>
> > A nested blockquote.

---

A paragraph after a thematic break.

# Lists

## Unordered

- First item
- Second item with **bold** text
- Third item that is long enough to wrap on a phone, to check the hanging indent of the second line

## Ordered

1. First step
2. Second step
3. Third step

## Ordered from another number

7. Seventh
8. Eighth

## Nested

- Fruit
  - Citrus
    - Orange
    - Lemon
  - Apple
- Vegetables
  1. Carrot
  2. Potato

## Tasks

- [x] Completed task
- [ ] Pending task
  - [x] Nested completed task

# Code

Use `let` for constants and `var` for variables. Inline code can contain symbols: `a < b && c > d`.

## Swift

```swift
struct Greeter {
    let name: String

    // A long line, to check horizontal scrolling or wrapping inside the block.
    func greet() -> String { "Hello, \(name)! Welcome to the Markdown comparison demo for iOS." }
}
```

## JSON

```json
{
  "name": "MarkdownLab",
  "active": true,
  "libraries": 6
}
```

## No language

```
plain text   keeps   its   spaces
    and its indentation
*and its asterisks*
```

# Tables

## Alignment

| Left | Center | Right |
|:-----|:------:|------:|
| a | b | 1 |
| long text | centered | 1,000 |
| **bold** | `code` | [link](https://www.example.com/table) |

## Long cells

| Library | Notes |
|---|---|
| First | This cell has a long description that does not fit on one line on a phone, so it has to wrap, scroll or be truncated. |
| Second | Short |

## Many columns

| A | B | C | D | E | F | G | H |
|---|---|---|---|---|---|---|---|
| one | two | three | four | five | six | seven | eight |
| 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |

# Images

## Remote

![A sample photo from the network](https://picsum.photos/id/10/600/300)

## Local

![A blue gradient stored in the app](local-image.png)

## Broken

![This image does not exist](https://example.invalid/missing.png)

## Inline

Text before ![small local image](local-image.png) and text after.

# Math

## Inline

Euler's identity is $e^{i\pi} + 1 = 0$, and the area of a circle is $A = \pi r^2$.

## Block

$$
x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}
$$

$$
\int_0^\infty e^{-x^2} \, dx = \frac{\sqrt{\pi}}{2}
$$

## Not math

A coffee costs $3 and a sandwich costs $7.

# Edge cases

## Embedded HTML

Text with <b>bold HTML</b>, a<br>line break and <kbd>Cmd</kbd>.

<div align="center">
  <p>An HTML block</p>
</div>

## Emoji

Simple 🎉, skin tone 👍🏽, family 👨‍👩‍👧‍👦, flag 🇲🇽 and shortcode :rocket:

## Right-to-left text

مرحبا بالعالم، هذا نص **عريض** مع [رابط](https://www.example.com/ar).

שלום עולם, mixed with English text.

## Escapes and entities

\*Not italic\*, \# not a heading, &copy; 2026 &amp; more.

## Unclosed syntax

This is **bold that never closes

This is `code that never closes

This is a [link that never closes](https://www.example.com

```swift
let fence = "never closed"
