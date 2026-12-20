# Go: tests

## Shape

- The standard `testing` package. No testify, no assertion libraries; compare with `if got != want` and report with `t.Errorf("Slug(%q) = %q, want %q", in, got, want)`. `cmp.Diff` from go-cmp only if the project already has it.
- Test files sit next to the code and are named after the source file: `store.go` → `store_test.go`.
- Table tests with named cases and `t.Run(tc.name, …)`, so a failure names its case and can be run alone with `-run`.
- Tests don't depend on each other or on order. Independent ones call `t.Parallel()`.
- Use `t.TempDir()`, `t.Setenv()`, `t.Cleanup()` and `t.Context()` instead of hand-rolled setup and teardown.

## What to test

- Behaviour through the package's API: inputs, outputs, errors, side effects someone can observe. Not private helpers, not that a function was called.
- The failure paths the code exists to handle, not just the happy path.
- When fixing a bug, first a test that fails because of it; then the fix makes it pass.

## The owner's usual cases

- **HTTP handlers:** `httptest.NewRecorder` with the real router and real templates. Check the status, key parts of the body, headers (`HX-Trigger`, `Location`) and the state change. For HTMX endpoints, send the `HX-Request: true` header and check that a fragment comes back, not a full page.
- **SQLite:** a real database file in `t.TempDir()` with the real migrations applied. It is fast enough and catches SQL mistakes a fake never would. No mocked database.
- **Templates:** render each page with representative data, including empty lists and long strings, so a template error fails a test and not a visitor.
- **Outside services** (IMAP, Garmin, Anthropic, Linkding): an `httptest.Server` that plays the service, with recorded responses in `testdata/`. A real network call only behind a build tag: `//go:build integration`.
- **Time and goroutines:** inject the clock, or use `testing/synctest` so timers and goroutines run deterministically. Never `time.Sleep` to wait for something.
- **Parsers and anything taking untrusted input:** add a fuzz test (`func FuzzParse(f *testing.F)`) seeded with real examples.
- **Large or exact output** (Markdown, generated HTML, exports): golden files in `testdata/` with an `-update` flag to rewrite them, reviewed in the diff.

## Running

- Always `go test -race ./...` before calling work done. A race report is a bug, not noise.
- Use `-count=1` when you need a fresh run, `-run 'TestX/case'` to focus, `-shuffle=on` when order dependence is suspected.
- Slow suites are noted in the project's AGENTS.md; respect it, but don't skip them before hand-back.
