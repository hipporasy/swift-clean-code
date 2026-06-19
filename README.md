# swift-clean-code

A Claude Code skill that enforces clean Swift/SwiftUI code. Reviews, fixes, and generates code following 24 strict rules across naming, architecture, correctness, UI/design, and production readiness.

## Install

```bash
npx skills add hipporasy/swift-clean-code
```

Or install globally:

```bash
npx skills add hipporasy/swift-clean-code -g
```

## Usage

```
/swift-clean-code review   — scan current file/diff, one finding per line
/swift-clean-code fix      — apply rules to current diff, minimal edits only
```

Or just write Swift code and the skill auto-activates.

## Rules

24 rules grouped by theme. Numbers are stable identifiers (hooks and review output reference them).

### Style & Readability

| # | Rule | Tag | What it catches |
|---|---|---|---|
| 1 | **Naming** | `NAMING` | `ID` → `Id` (house style), abbreviations, single-char vars, column whitespace, `final class` on leaf types |
| 2 | **Comments** | `COMMENT` | Explaining what not why, docstrings, `// MARK:` noise, TODOs in shipping code |
| 7 | **General Structure** | `STRUCTURE` | Commented-out code, backwards-compat shims, type-check-exploding `body` |
| 8 | **Access Control** | `ACCESS` | Leaky internals, missing `private(set)`, `open` on non-subclassable types |

### Architecture

| # | Rule | Tag | What it catches |
|---|---|---|---|
| 3 | **MVVM Boundaries** | `MVVM` | Logic in views, missing `@Observable @MainActor`, async in view body |
| 4 | **Protocol-Oriented (PoP)** | `POP` | Protocols with one impl and no mock, premature abstractions |
| 5 | **No Over-Engineering** | `OVER-ENGINEER` `ANON-OBJECT` | Manual `UserDefaults` vs `@AppStorage`, inline `JSONEncoder()`/`URLSession()` |
| 9 | **Extension Discipline** | `EXTENSION` | Business logic on foreign types, mapper-class boilerplate |
| 13 | **Folder Structure** | `FOLDER` | Type-grouped dirs, catch-all files, misplaced View/ViewModel/Theme |
| 14 | **Business Logic Manager** | `MANAGER` | Domain rules leaking into VM/Service, concrete-injected managers |
| 15 | **Delegation** | `DELEGATE` | Strong delegate (retain cycle), missing `AnyObject`, no sender param |
| 16 | **Dependency Injection** | `DI` | Deps built inside VM, no factory wiring, `@EnvironmentObject` as DI |
| 24 | **Typestate Pattern** | `TYPESTATE` | `Bool` + `Optional` flag soup → single `State` enum, phantom types |

### Correctness & Safety

| # | Rule | Tag | What it catches |
|---|---|---|---|
| 6 | **Async / Errors** | `ASYNC` | Silent `try?` on critical paths, `Task {}` in views, uncancelled tasks |
| 10 | **Force Unwrap / Force Try** | `FORCE-UNWRAP` | `!` / `try!` on fallible ops, `URL(string:)!` over `URL(staticString:)` |
| 17 | **Typed Errors** | `ERROR` | `NSError`, swallowed `catch {}`, untyped throws on closed error sets |
| 22 | **Init Discipline** | `INIT` | `Task {}`/side effects in `init`, `fatalError` over failable `init?` |
| 23 | **Reactive Streams** | `STREAM` | Raw `NSNotification.Name`, GCD, Combine over `AsyncStream` for new code |

### UI & Design

| # | Rule | Tag | What it catches |
|---|---|---|---|
| 11 | **Color & Theme** | `COLOR` | Hardcoded colors, non-adaptive `.white`, raw asset strings at call sites |
| 12 | **HIG Discipline** | `HIG` | Tap targets <44pt, fixed font sizes, missing dismiss/VoiceOver/Reduce Motion |
| 19 | **Magic Numbers** | `MAGIC` | Domain literals (thresholds, durations), off-grid layout values |

### Production Readiness

| # | Rule | Tag | What it catches |
|---|---|---|---|
| 18 | **Localization** | `L10N` | Raw English in `Text`, string concatenation, unlocalized error messages |
| 20 | **Logging** | `LOGGING` | `print()`/`NSLog()` in production, `Logger` without subsystem, unhashed PII |
| 21 | **Testing Conventions** | `TEST` | XCTest in new code, `@Suite class`, non-`Mock` doubles, missing `@MainActor` |

## Review Output Format

One finding per line:

```
path/to/File.swift:42: NAMING — `userID` → `userId`
path/to/View.swift:15: MVVM — business logic in view body → move to ViewModel
path/to/Store.swift:9: POP — protocol with one impl, no mock → remove protocol
path/to/Service.swift:7: ASYNC — `try?` swallowing error on critical path → use `try`
path/to/ProfileState.swift:3: TYPESTATE — `isLoading: Bool` + `user: User?` → single State enum
path/to/AuthService.swift:40: ERROR — `catch { print(...) }` swallows → handle or rethrow
```

Severity tags: `NAMING` `COMMENT` `MVVM` `POP` `OVER-ENGINEER` `ANON-OBJECT` `ACCESS` `EXTENSION` `ASYNC` `STRUCTURE` `FORCE-UNWRAP` `COLOR` `HIG` `FOLDER` `MANAGER` `DELEGATE` `DI` `ERROR` `L10N` `MAGIC` `LOGGING` `TEST` `INIT` `STREAM` `TYPESTATE`

## House Style Notes

A few rules are deliberate house conventions that diverge from common Swift defaults — applied to your own declarations, never to system-required members:

- **`Id` not `ID`** (Rule 1) — diverges from Swift API Design Guidelines, which uppercase initialisms. `Identifiable.id` is unaffected.
- **8pt-grid + HIG `44` exempt from Magic Numbers** (Rule 19) — canonical layout constants are fine inline; tokens optional. Domain values still must be named.
- **Swinject resolver `!`** (Rule 16) — the one sanctioned force-unwrap, confined to `DI/`.

## Hooks (Optional)

Auto-remind after every response that edits a Swift file.

**1. Copy the hook script:**

```bash
cp ~/.claude/skills/swift-clean-code/hooks/stop.sh ~/.claude/hooks/swift-clean-code-stop.sh
chmod +x ~/.claude/hooks/swift-clean-code-stop.sh
```

**2. Add to `~/.claude/settings.json`:**

```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/hooks/swift-clean-code-stop.sh"
          }
        ]
      }
    ]
  }
}
```

See `hooks/settings-snippet.json` for the full snippet including `UserPromptSubmit`, `PreToolUse`, and `PostToolUse` — these surface per-file rule hints as you edit (e.g. a `*ViewModel.swift` edit reminds about MVVM, DI, INIT; a `*Tests.swift` edit reminds about TEST conventions).

## Project-Level Config

Override or extend rules per project by adding to your project's `.claude/commands/swift-clean-code-local.md`:

```markdown
---
description: Project-specific overrides for swift-clean-code
---

# Local Overrides

## Extra naming rules
- Use `Record` suffix for SwiftData `@Model` types: `DailySummaryRecord`, not `DailySummary`

## Disabled rules
- OVER-ENGINEER: allow protocols in Data/ layer for testability
- DI: approve Swinject for this project (see Rule 16)
```

## License

MIT
