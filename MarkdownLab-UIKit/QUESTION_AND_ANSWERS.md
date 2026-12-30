# Questions and answers

## Answered

| Question | Answer |
|---|---|
| May we add a snapshot library outside the Active table? | Yes: `swift-snapshot-testing` 1.19.7, only in the test target |
| Which simulator do snapshots use? | iPhone 17 with iOS 26.3 |
| Where is the Git root? | The `MarkDown` folder. The workflow uses `working-directory` |
| `VERSION_CONTROL.md` asks for commits, but the initial prompt forbids them | **Resolved (2026-12-30).** Commit every phase locally. The initial prompt no longer forbids it. Pushing stays manual |
| Swift Testing or XCTest? | Swift Testing for unit tests, XCTest for UI and performance |
| How much do we add to Foundation? | Only styling for the blocks it identifies. No image loader, math or checkboxes, because that would measure our code |
| What do the coverage levels mean? | What appears on screen in this app. Supported: correct. Partial: readable with losses. Unsupported: source text or missing |
| How is a long document shown in Detail? | The preview uses up to 70% of the screen height and scrolls inside |

## Open

| Question | Current handling |
|---|---|
| The RVM Ruby 3.0.0 on this Mac has no OpenSSL, so it cannot install gems | Run fastlane with Homebrew Ruby: `PATH=/opt/homebrew/opt/ruby/bin:$PATH` |
| iOS 16 and 17 have no simulator installed (the oldest is 18.1) | Pending |
| The GitHub workflow has never run, because nothing is pushed | Pending |
| Emoji appear as `?` boxes in the iOS 26.3.1 simulator, also in a plain `UILabel`. iOS 18.2 draws them correctly | Simulator problem, not a library result. Check on a device |
| MarkdownView gives VoiceOver no text. Do we add our own accessible text to its preview? | Not added, because it would hide a real limit of the library. The Source view can be read. Waiting for your decision |
