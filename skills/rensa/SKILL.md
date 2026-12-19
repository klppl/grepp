---
name: rensa
description: "Find and remove AI coding slop without changing behaviour: helpers rewritten instead of reused, _v2 copies, interfaces with one implementation, swallowed errors, checks for things that cannot happen, narrating comments, tests that test mocks. Report first, fix only what is approved, gated on the test suite. Go first, also Swift, Python and TypeScript. Commands: report (default, `rensa [path]`), `fix [IDs or path]`, `guard <task>` to build something new without adding slop. Use when asked to clean up, deslop or review AI-written code beyond tests passing."
license: Lagom (see LICENSE in the repo root)
metadata:
  version: "0.1.0"
---

# rensa

Rensa is Swedish for "clean out". Agents write code that works and still leaves the repo worse: they write from the prompt outward instead of from the repo inward, so they rebuild what exists, add structure nobody asked for, and hide errors they should surface. This skill finds that debt and removes it while the program keeps doing exactly what it did.

The catalog of patterns is [references/catalog.md](references/catalog.md). Load it for every command.

## Rules that bind even if you read nothing else

1. **Behaviour stays the same.** Same outputs, same side effects, same error values and types, same error timing, same log lines other tools may parse. A cleanup that changes behaviour is a bug. A real bug you find is reported, never fixed quietly as part of a cleanup.
2. **Tests decide.** Run the suite before touching anything. If there is none, it fails, or it doesn't cover the code in question, you may only report; offer to write characterisation tests first (tests that pin down what the code does today).
3. **Report before rewriting.** Existing code is changed only for findings the owner approved, by ID or by "fix them all".
4. **Know the repo before calling anything a duplicate.** Read the project's helper packages, shared modules and dependencies first. You can't spot a rewritten helper without knowing it exists.
5. **One kind of fix at a time.** Each pattern ID is its own change, followed by a full test run. A red run undoes that change; don't fix forward into other code.
6. **Debt, not taste.** Formatting and naming preferences belong to the formatter and linter. Only report what raises the cost of the next change.

## Routing

The first word after the invocation (`/rensa …`, `$rensa …`) picks the command:

| Input | Command |
| --- | --- |
| *(nothing)* or a path | report |
| `fix [IDs or path]` | fix |
| `guard <task>` | guard |
| `help` | print [Help](#help) |

**Scope** when no path is given: the changes on this branch against the default branch (`git diff <main>...HEAD` plus uncommitted changes). If that's empty, ask whether to scan the whole repo. A whole-repo scan of a large repo starts with the packages changed most recently.

## Start of every command

1. **Language and checks.** Find what the project uses and its own check commands (AGENTS.md, CLAUDE.md, README, Makefile, CI config). Defaults:
   - Go: `gofmt -l .`, `go build ./...`, `go vet ./...`, `go test -race ./...`
   - Swift: `swift build` and `swift test`, or `xcodebuild test` with the project's scheme
   - Python: the project's runner (`pytest`, `python -m unittest`), plus its linter if configured
   - TypeScript/JavaScript: the `test`, `lint` and `typecheck` scripts in `package.json`
2. **Baseline.** Run the checks and record the result. Failing checks before you start: say so, and work in report-only mode.
3. **Index the repo.** List the shared code an agent should have reused: helper and util packages, internal libraries, the standard library modules already imported, and the dependencies in `go.mod`, `Package.swift`, `pyproject.toml` or `package.json`. Note interfaces and their implementations, and existing error and logging conventions.

## report (default)

1. Walk the scope against the [catalog](references/catalog.md). For each hit, check the "leave alone" list in the catalog before recording it.
2. Give each finding a severity:
   - **high:** changes how errors surface, forks logic that will need fixing twice, or breaks a package boundary.
   - **medium:** clear debt that makes the next change harder.
   - **low:** noise; cheap to remove, cheap to leave.
3. Write the report (format below). Change nothing.
4. End with one question: which findings to fix.

Report format:

```
rensa: <scope> · <language> · checks: pass | fail (<which>)
Findings (most severe first):
- K-xx <severity> · path:line · what it is · what it becomes · covered by tests: yes | partly | no
Leave alone: <hits you skipped on purpose, and why, one line each>
Not covered by tests: <findings that need characterisation tests before they can be fixed>
```

## fix

For `/rensa fix` with IDs, a path, or "all" after a report. Without an earlier report in the conversation, run report first and stop.

1. Fix only approved findings, and only those covered by tests. For uncovered ones, write characterisation tests first if the owner agreed; otherwise skip them and say so.
2. Group by pattern ID. For each group: make the change, run the full checks, and keep it only if they pass unchanged (same tests, same results; no test edited to make it pass, unless the test was itself the finding).
3. Removing a duplicate helper means calling the existing one. Check its edge cases match (empty input, nil, errors). If they differ, that's a behaviour change: report it instead.
4. If the owner wants commits, one commit per pattern ID with a short imperative subject naming it ("Reuse strutil.Slug instead of a local copy"). Don't push.

## guard

For `/rensa guard <task>`: build the requested change while not adding slop.

1. Do the start steps, especially the index.
2. Before writing new code, look for what to reuse or extend. Prefer changing the existing function to adding a parallel one.
3. Build the task the simplest way the requirements allow: concrete types before interfaces, plain functions before frameworks, errors returned with context rather than handled where nothing can be done about them.
4. Before hand-back, walk the catalog over your own diff and fix anything you added. Existing slop you noticed nearby is listed, not fixed (rule 3).

## Hand-back

- **Files** changed.
- **Checks:** what ran, before and after, and whether it passed.
- **Fixed:** IDs and count; **skipped:** IDs and why (not approved, not covered, would change behaviour).
- **Bugs found:** anything that looks wrong, left as it is.
- **Not done:** commits, pushes, tests not written.

Never report a check you didn't run.

## Help

When invoked with `help`, print exactly this and stop:

```
rensa: clean out AI coding slop, behaviour unchanged

  /rensa [path]            report findings (default scope: this branch vs main)
  /rensa fix [IDs|all]     fix approved findings, one pattern at a time, tests after each
  /rensa guard <task>      build something new without adding slop

Codex: use $rensa instead of /rensa.
```
