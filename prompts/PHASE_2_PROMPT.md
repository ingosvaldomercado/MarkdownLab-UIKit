# Phase 2: Foundation renderer, Catalog and Detail

Status: done. Kept as a record.

Run phase 2 of `MarkdownLab-UIKit/PLAN.md`. Follow the shared workflow and permissions in
`INITIAL_PROMPT.md`.

## Goal

The complete flow, from Catalog to Detail, working with one library on iPhone and iPad.

## Scope

1. Foundation renderer behind `MarkdownRenderer`. Style only the blocks it identifies: no image
   loader, math or checkboxes, because that would measure our code.
2. Catalog: name, version, output type and repository link of each library.
3. Detail: preview with a fixture menu and a Rendered/Source switch, Swift example, advantages and
   disadvantages, coverage, and Swift Package Manager information.
4. Split view on iPad and navigation with a back button on iPhone.
5. Light and dark mode, Dynamic Type, VoiceOver labels, and glass controls on iOS 26 with a fallback.

## Done when

- Every fixture renders, and `long.md` scrolls to the end.
- Unit and UI tests pass on iPhone and iPad.
- Foundation's coverage is in `docs/RESULTS.md`.
