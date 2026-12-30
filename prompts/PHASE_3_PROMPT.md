# Phase 3: the other libraries

Status: in progress. MarkdownView is done.

Run phase 3 of `MarkdownLab-UIKit/PLAN.md`. Follow the shared workflow and permissions in
`INITIAL_PROMPT.md`.

## Goal

Every library in the "Active" table appears in the Catalog and renders the same fixtures.

## Order

One library at a time, each on its own branch from `main`. Stop for my OK after each one, and start
the next one when its PR is merged on the site.

1. MarkdownView
2. MarkdownDisplayView
3. swift-markdown (parser only, so we write the renderer)
4. MarkdownKit
5. CDMarkdownKit

The packages are already pinned in the Xcode project. Do not change their versions without asking.

## For each library

1. Check maintenance, license, minimum iOS, UIKit support, and name or dependency conflicts.
2. Read the most similar existing renderer. Attributed-string libraries reuse `SelectableTextView`.
3. Create `Renderers/<Library>/` with the renderer and its profile: example code, advantages,
   disadvantages and coverage for every element.
4. Register it in `RendererRegistry.live`.
5. Add tests that cover every fixture, link taps and the declared coverage.
6. Judge coverage by what appears on screen, with the same criteria used for Foundation.
7. Check it on iPhone and iPad, in light and dark mode, and at the largest text size.
8. Add its column to `docs/RESULTS.md`. Time, memory and cache stay "pending" until phase 5.
9. Do not add our own VoiceOver text to the preview. Record what the library exposes in
   `docs/RESULTS.md`.
10. Commit it separately.

## Done when

- The Catalog lists the six libraries, and each one opens its Detail screen.
- The repository button opens the correct page.
- All tests pass, and `docs/RESULTS.md` has the coverage of every library.
