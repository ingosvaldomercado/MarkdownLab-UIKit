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
