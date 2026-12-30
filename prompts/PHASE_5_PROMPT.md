# Phase 5: snapshots, UI tests, performance and results

Status: not started.

Run phase 5 of `MarkdownLab-UIKit/PLAN.md`. Follow the shared workflow and permissions in
`INITIAL_PROMPT.md`.

## Goal

Finish the comparison with evidence, and say which library fits each use case.

## Scope

1. Snapshots with `swift-snapshot-testing`, only in the test target, on iPhone 17 with iOS 26.3.
   Cover each library with the fixtures, in light and dark mode. Review every recorded image.
2. UI tests for the main flows that are still missing.
3. XCTest performance tests for each library, under the same conditions:
   - time to first render
   - peak memory
   - cache: first render compared with a repeated one
4. `docs/RESULTS.md`: coverage, measurements with the device, iOS version and build configuration,
   and a recommendation for each use case.

Do not present simulator figures as device figures. Mark what you did not measure as "pending".

## Done when

- The `ci` lane passes, with snapshots in compare-only mode.
- `docs/RESULTS.md` has a result or "pending" in every cell.
- Each recommendation points to the coverage or measurement that supports it.
- PLAN.md is complete, and the open questions are answered or listed as pending.
