# Initial prompt

Build the MarkdownLab demo following markdown-agent, already loaded through CLAUDE.md.
It is the source of truth for specs, rules and libraries.

This file covers the setup, phase 1 and the workflow shared by every phase.

## Before writing code

1. List the files in `.claude/instructions/` and read RULES.md, ARCHITECTURE.md,
   IOS_CONVENTIONS.md, TESTING.md, VERSION_CONTROL.md, FIXTURES.md and CI_CD.md.
2. Inspect the current state of the project. If there is no Xcode project,
   create it from scratch in `MarkdownLab-UIKit/`.
3. Show me a short plan and any conflict or open question. Wait for my approval.

## Phases

Work in this order, one phase at a time. Each phase has its own prompt.

| Phase | Scope | Prompt |
|---|---|---|
| 1 | Core: MarkdownRenderer, RendererInfo, registry and fixtures | This file |
| 2 | Foundation renderer, with the Catalog and Detail screens | `PHASE_2_PROMPT.md` |
| 3 | The other active libraries, one by one | `PHASE_3_PROMPT.md` |
| 4 | Playground and Cells screens | `PHASE_4_PROMPT.md` |
| 5 | Snapshot, UI and performance tests, then `docs/RESULTS.md` | `PHASE_5_PROMPT.md` |

## At the end of each phase

1. Build and run the tests. Fix failures without skipping or weakening tests.
2. Update PLAN.md, QUESTION_AND_ANSWERS.md and `docs/RESULTS.md` when they change.
3. Commit the phase locally, following VERSION_CONTROL.md.
4. Check that the next phase's prompt is still accurate, and update it if needed.
5. Summarize what changed, what you verified and what is still pending.
6. Stop and wait for my OK.

## Permissions

- You may add the packages in the "Active" table, at those exact versions.
  Ask before adding anything else.
- Commit locally without asking. I push to the remote myself.
- Never merge into `main` locally. Each branch goes through a PR that I approve on the site.
- Run the `beta` and `release` lanes only when I ask for it, as CI_CD.md says.
- Mark measurements you did not take as "pending".
