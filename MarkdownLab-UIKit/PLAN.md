# Plan

Work stops for approval at the end of each phase.

- [x] **1. Core:** Git, Xcode project, pinned packages, renderer contract, registry, coordinator, fixtures, fastlane.
- [x] **2. Foundation renderer:** Catalog and Detail screens on iPhone and iPad.
- [ ] **3. Other libraries, one by one:**
  - [x] MarkdownView
  - [ ] MarkdownDisplayView
  - [ ] swift-markdown
  - [ ] MarkdownKit
  - [ ] CDMarkdownKit
- [ ] **4. Playground and Cells.**
- [ ] **5. Snapshots, UI tests, performance and `docs/RESULTS.md`.**

Each phase ends with a format check, a build, all tests, a local commit, and a summary of what is
pending. The prompt that runs each phase is in `../prompts/`.
