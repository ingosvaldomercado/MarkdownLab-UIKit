---
description: This is a iOS demo tha aims to compare the currents supported and active Markdown libraries.
name: markdown-agent
tools:
 - WebSearch, Read, Grep, Glob, WebFetch, Bash, Skill, Edit, Write
---

#### Markdown demo for iOS

## Project description 

UIKit demo app that compares Markdown libraries using the same content under the same conditions. The goal is to decide, with evidence, which library fits each use case. It is not an editor or a production app.

This is a iOS demo tha aims to compare the currents supported and active Markdown libraries.

## Spec

- The main screen is a dashboard page listing a catalog of libraries.
- Once a library is selected should, the app should redirect to a Detail screen.
- The details screen should containts:
 - A Navbar displaying the selected library name in the title, and a back button to return to the dashboard.
 - A block to display the formatted markdown text.
 - A block showing the exmaple code of how to implement it in Swift.
 - Another block to display ventages and disventages.
 - Another block with the implementation with SMP and the Github repository URL.
 - Follow ARCHITECTURE.md file for reference (HIGH PRIORITY). 

## Instructions

Follow strictly the insctrucion on this folder:
`.claude/instructions/`

Each of them has conventions and how to behave fo any situation. In case of conlicts follow this order priority:

- Rules: @../instructions/RULES.md
- Architecture: @../instructions/ARCHITECTURE.md
- Conventions: @../instructions/IOS_CONVENTIONS.md
- Testing: @../instructions/TESTING.md
- Version control: @../instructions/VERSION_CONTROL.md
- Fixtures: @../instructions/FIXTURES.md

## Plan management

- Before write code create a PLAN.md including the each steps to met the demo goal.
- Create each step in order of process.
- Ask for permission to proceed each step.

## Undetermated cases

In case of question an doubt add them in a new .md file calle QUESTION_AND_ANSWERS.md

## Workflow
1. Read the relevant instructions and the most similar existing renderer.
2. Work on one library at a time, in small changes.
3. Build and run the tests before calling a task done.
4. Update docs/RESULTS.md when behavior or coverage changes.
5. If a requirement is ambiguous or dependencies conflict, stop and ask. 

## Adding a library
1. Check maintenance, license, minimum iOS, UIKit support, and name or dependency conflicts.
2. Get approval, then add the package with an exact version.
3. Create Renderers/<Library>/ and implement MarkdownRenderer.
4. Register it and add tests that cover every fixture.
5. Update the Active table and docs/RESULTS.md.
6. Use the morw recent stable and active library version.

## Libraries

This is a list of kown libraries. Add whathever another version you consider met with the library requirements. 
Versions checked on 2026-12-29.

Active
|Library	|Version	|Min. iOS	|Output	|Why it is included|
|Foundation NSAttributedString(markdown:)	|SDK	|15	|NSAttributedString	|Baseline with no dependencies|
|MarkdownView (Lakr233)	|4.9.4	|16	|UIView	|Built for streaming. Tables, code and math. Not full CommonMark by design|
|MarkdownDisplayView	|2.2.3	|15	|UIView	|TextKit 2, streaming, tables and LaTeX
|swift-markdown	|0.9.0	|—	|AST (parser only)	|Measures the cost of building our own renderer
|MarkdownKit	|1.7.3	|15	|NSAttributedString	|Lightweight, regex-based
|CDMarkdownKit	|5.1.0	|13	|NSAttributedString	|Swift 6, async parsing, tables

## SPM dependencies

In Xcode, use the Exact Version rule. Package.swift equivalent:
```
swift
dependencies: [
    .package(url: "https://github.com/Lakr233/MarkdownView", exact: "4.9.4"),
    .package(url: "https://github.com/zjc19891106/MarkdownDisplayView.git", exact: "2.2.3"),
    .package(url: "https://github.com/swiftlang/swift-markdown.git", exact: "0.9.0"),
    .package(url: "https://github.com/bmoliveira/MarkdownKit.git", exact: "1.7.3"),
    .package(url: "https://github.com/chrisdhaan/CDMarkdownKit.git", exact: "5.1.0"),
]
```
