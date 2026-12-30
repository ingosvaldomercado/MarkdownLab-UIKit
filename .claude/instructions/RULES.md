#### Rules

Here are the instructions for the demo iOS app

## Dependencies

- Don't use SwiftUI libraries.
- The libraries should be imported with SPM.

## Swift
- Use Swift 6`.
- Make the app work in Xcode 26.3
- No force unwraps, try! or as! outside tests.
- When a new render starts, cancel the previous one. A stale result must never replace a newer one.
- Use @preconcurrency or @unchecked Sendable only with a comment explaining why it is safe.

## Phases (MANDATORY)

- Every phase of PLAN.md has a prompt file in `prompts/`: `INITIAL_PROMPT.md` for phase 1, then `PHASE_<N>_PROMPT.md`.
- The prompt file describes how to run that phase: goal, scope and when it is done. Create it before starting the phase.
- If a phase is added or its scope changes, update PLAN.md and its prompt file together.
- Before finishing a phase, set its prompt's status to done and check that the next prompt is still accurate.
- Commit every phase locally when its tests pass, following VERSION_CONTROL.md. Never leave a finished phase uncommitted.
