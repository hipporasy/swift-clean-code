# CLAUDE.md

This file provides guidance to Claude Code when working on the skill itself.

## What This Is

A Claude Code skill (`swift-clean-code`) that enforces clean code standards for Swift/SwiftUI iOS projects. Invoked via `/swift-clean-code` from within any iOS project, or auto-triggers when writing/reviewing Swift code.

## Skill Structure

- **SKILL.md** — The skill prompt. 24 rules + 3 modes (review, fix, generate). `user-invocable: true` so it appears in the skill list. Opens with a **Rule Index** table grouping rules into 5 themes.
- **CLAUDE.md** — This file. Guidance for modifying the skill.
- **README.md** — User-facing install docs, themed rule table, house-style notes.
- **hooks/** — Claude Code hook configs. Surface per-file rule hints on edit.

## Rule Themes

Rules are grouped (in the Rule Index) by theme, but numbered in stable insertion order:

- **Style & Readability** — 1 Naming, 2 Comments, 7 Structure, 8 Access Control
- **Architecture** — 3 MVVM, 4 PoP, 5 Over-Engineering, 9 Extensions, 13 Folders, 14 Manager, 15 Delegation, 16 DI, 24 Typestate
- **Correctness & Safety** — 6 Async/Errors, 10 Force Unwrap, 17 Typed Errors, 22 Init, 23 Streams
- **UI & Design** — 11 Color, 12 HIG, 19 Magic Numbers
- **Production Readiness** — 18 Localization, 20 Logging, 21 Testing

## Stable Numbering — Do Not Renumber

Rule numbers are identifiers, not order. Hooks (`hooks/*.sh`), the Review Output Format examples, and the Rule Index all reference rules by number. **Append new rules at the end** (next free number) and slot them into the right theme in the Rule Index table. Never renumber existing rules to make them contiguous within a theme.

## Adding a Rule

1. Add `## Rule N: <Name>` at the end of the rules section — one-line directive, BAD/GOOD code, then a `### Rules` checklist. Match the shape of existing rules.
2. Add the row to the **Rule Index** table (SKILL.md) under the right theme.
3. Add the severity tag to the **Severity tags** line at the bottom of SKILL.md.
4. Add an example line to the **Review Output Format** block.
5. Add the themed row to **README.md** and a hint to the relevant `hooks/post-tool-use.sh` branch.

## Cross-Rule Consistency — Check Before Shipping

Rules overlap on the same code constructs. When editing one, check it doesn't contradict another's BAD/GOOD examples. Known coupling points:

- **Magic Numbers (19) vs HIG (12) / Color (11)** — layout literals (`44`, `16`, `8`) appear in 11/12 as GOOD. Rule 19 must exempt the 8pt grid + HIG `44`, or the two rules fire against each other. Domain values stay required-named.
- **Force Unwrap (10) vs DI (16)** — the Swinject resolver `!` is the single sanctioned exception, documented in both Rule 16's example and its checklist.
- **DI (16) vs Init (22)** — factories are canonical wiring; `init` default args are leaf/test convenience only. Don't present both as the primary path for the same type.
- **Folder Structure (13)** — the Review Output Format `FOLDER` examples must use the *current* tree (`Presentation/`, `Theme/`, `Data/`), not legacy paths.
- **Streams (23)** — Combine's `DispatchQueue.main` *scheduler* is allowed even though the rule bans `DispatchQueue.main.async`; keep the distinction explicit.

## Compile-Check the Examples

BAD/GOOD snippets are shipped guidance — they must compile (or be clearly marked partial with `...`). Watch:

- `Equatable`/`Hashable` synthesis fails when an enum carries non-conforming associated values (`Error`, arbitrary models) → write `==` by hand.
- `throws(DomainError)` typed-throws functions cannot propagate foreign errors → every path must map into the domain type (catch-all).
- `AsyncStream` is single-consumer → note fan-out behavior where relevant.

## Design Principles

- Rules are prescriptive, not advisory — "do this", not "consider doing this"
- Every rule has a BAD/GOOD code example
- Review output is machine-parseable (one line, consistent format)
- Fix mode makes minimal edits — it's not a rewrite tool
- General enough for any Swift/SwiftUI project, not tied to one codebase
- House-style divergences (e.g. `Id` not `ID`) are flagged as deliberate, so they don't read as mistakes
- Cross-references SKILL rules against the Axiom skill suite (swift-modern, swift-testing, swift-concurrency) for current-Swift posture
