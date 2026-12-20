---
name: snickra
description: "How the owner writes Go and Swift: Go 1.26+ with the standard library first, chi, html/template + HTMX embedded in one binary, pure-Go SQLite, slog, stdlib flag, CGO_ENABLED=0, behind Cloudflare Tunnel; SwiftUI apps for macOS (SwiftPM menu-bar apps) and iOS. Covers errors and logging, tests, web security, SQLite, CLIs, modernising to the module's Go version, and SwiftUI code. Use when writing, reviewing or modernising Go or Swift code. Commands: write (default, while working), `review [path]`, `modernize [path]`."
license: Lagom (see LICENSE in the repo root)
metadata:
  version: "0.1.0"
---

# snickra

Snickra is Swedish for doing carpentry: building something solid by hand. This skill is how the owner wants Go and Swift written. It is not a textbook; it is the owner's stack, the rules that matter for it, and what to check before saying the work is done.

## Rules that bind even if you read nothing else

1. **The project wins.** Read the project's AGENTS.md, CLAUDE.md and README first. What they say beats this skill. Match the code around you: its packages, names, error style and test style.
2. **No new dependencies without asking.** The standard library first, then what `go.mod` or `Package.swift` already has. Propose a new module with one line on why the standard library isn't enough.
3. **Go done means:** `gofmt -l .` prints nothing, and `go build ./... && go vet ./... && go test -race ./...` pass. Release builds use `CGO_ENABLED=0`. Run `govulncheck ./...` when dependencies change. Run `golangci-lint run` only if the project has a config for it.
4. **Swift done means:** `swift build` and `swift test` pass for SwiftPM projects, or `xcodebuild` builds and tests the scheme for Xcode projects (regenerate with `xcodegen` first if there is a `project.yml`). No new warnings.
5. **Secrets never in code.** Not in Go, Swift, compose files, tests or fixtures. Go reads them from the environment; Swift from the Keychain.
6. **Small and direct.** Concrete types before interfaces, functions before frameworks. The [rensa](../rensa/SKILL.md) catalog lists what not to add.

## The owner's stack

Defaults when the project doesn't say otherwise:

- **Go:** 1.26 or newer (read the `go` line in `go.mod`). One binary per app under `cmd/<app>/`, code in `internal/`. Router: `net/http` patterns or `chi`. Views: `html/template` + HTMX + plain CSS and JS, embedded with `embed.FS`; no Node build. Storage: SQLite through `modernc.org/sqlite`, no ORM. Logging: `log/slog`. CLI: the `flag` package with subcommands (`serve`, `password`, …). Tests: the `testing` package only, no testify.
- **Running:** single-user apps in Docker Compose on a VPS, reached through Cloudflare Tunnel; static sites on Cloudflare. UI copy is often Swedish.
- **Swift:** SwiftUI first. macOS menu-bar and utility apps as SwiftPM packages built into `.app` bundles by a script; iOS apps generated with `xcodegen`. Team ID `PGX5N2V7WQ`, bundle IDs `se.klippel.<app>`.

## Routing

Load only the references the work touches:

| Work touches | Load |
| --- | --- |
| errors, logging, panics | [go-errors](references/go-errors.md) |
| tests of any kind | [go-tests](references/go-tests.md) |
| HTTP handlers, forms, auth, cookies, uploads, fetching URLs, files from users | [go-web](references/go-web.md) |
| SQL, SQLite, migrations, backups | [go-data](references/go-data.md) |
| `cmd/`, flags, subcommands, exit codes, signals | [go-cli](references/go-cli.md) |
| `modernize`, a Go version bump, deprecated APIs | [go-modern](references/go-modern.md) |
| any `.swift` file | [swift](references/swift.md) |

## write (default)

While building or changing code:

1. Read the project rules and the code you are about to touch, and load the matching references.
2. Write the change in the style of the surrounding code. Reuse helpers before writing new ones.
3. Add or update tests for the behaviour you changed ([go-tests](references/go-tests.md)).
4. Run the done checks (rules 3 and 4) and fix what fails. Suggest unrelated modernisation separately; don't mix it into the change.

## review

For `/snickra review [path]` (default: this branch's changes against the default branch, plus uncommitted work).

1. Load the references the code touches. Read the changed code and the call sites around it: a problem can sit outside the diff and be triggered by it.
2. Report only real problems: things that are wrong, unsafe, will break, or that the references name. No style nitpicks a formatter handles.
3. Before reporting a security issue, trace where the data comes from. Input that never crosses a trust boundary is not a vulnerability.
4. Change nothing unless asked.

Output:

```
snickra review: <scope> · checks: pass | fail (<which>)
- high | medium | low · path:line · problem · fix (one line, or a short before/after)
Summary: the one to three changes that matter most.
```

## modernize

For `/snickra modernize [path]`. Follow [go-modern](references/go-modern.md) (or the API section of [swift](references/swift.md) for Swift). Report first, grouped by priority; apply only what the owner approves, one kind of change at a time, with the done checks after each. Suggestions the owner declines go into `.snickra/ignore.md` in the project, one line each, and are not suggested again.

## Hand-back

- **Files** changed.
- **Checks:** each command run and its result.
- **Risks:** behaviour changes, migrations, anything that needs a deploy step.
- **Not done:** suggestions left for later, commits, pushes.
