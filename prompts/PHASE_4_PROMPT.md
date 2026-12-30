# Phase 4: Playground and Cells

Status: not started.

Run phase 4 of `MarkdownLab-UIKit/PLAN.md`. Follow the shared workflow and permissions in
`INITIAL_PROMPT.md`.

## Goal

Test the libraries with live input and inside reused cells, not only with fixed documents.

## Scope

1. Playground: a `UITextView` for input, a live preview and a library picker.
   - Typing starts a new render and cancels the previous one. A stale result never appears.
   - Changing the library keeps the text.
2. Cells: Markdown inside self-sizing `UICollectionView` cells, with a library picker.
   - Reused cells cancel their render and never show another cell's content.
   - Heights stay correct after scrolling, rotating and changing the text size.
3. Access to both screens from the Catalog, on iPhone and in the iPad split view.

Propose how to reach these screens in the plan, before writing code.

## Done when

- Both screens work with every registered library.
- Unit tests cover cancellation, cell reuse and height updates.
- UI tests open both screens on iPhone and iPad.
- Problems found in a library are recorded in its profile and in `docs/RESULTS.md`.
