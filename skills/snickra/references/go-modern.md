# Go: modernising

Bring code up to the Go version in `go.mod`, without churn.

## Workflow

1. Read the `go` line in `go.mod` (and `toolchain`, if present). Every suggestion must work on that version; newer APIs wait for a version bump.
2. Read `.snickra/ignore.md` in the project, if it exists. Never re-suggest what is listed there.
3. Run the tools before reading by hand:
   - `go vet ./...`
   - the modernize analyzer: `go run golang.org/x/tools/go/analysis/passes/modernize/cmd/modernize@latest -test ./...` (add `-fix` only once the owner approved the changes). Recent toolchains also ship fixers in `go fix`: `go fix -diff ./...` shows what it would change, and `go tool fix help` lists the fixers.
   - `govulncheck ./...`
   - `golangci-lint run` if the project has a config.
4. Report, grouped by priority (below). Apply approved groups one at a time, with the done checks after each.
5. During ordinary feature work, only mention modernisation for the code being touched, and as a separate suggestion. A broad rewrite buried in someone's feature is hard to review.
6. A declined suggestion gets one line in `.snickra/ignore.md`.

## Priorities

**First: safety and correctness.**
- `math/rand` used for anything secret (tokens, IDs that must not be guessed) → `crypto/rand`. Other uses → `math/rand/v2`, and drop `rand.Seed`.
- User-supplied paths → `os.Root` (1.24+).
- `==` on errors or string matching of error messages → `errors.Is` / `errors.As`.
- Known vulnerabilities reported by `govulncheck` in code paths that are actually called.
- `x/crypto` packages that moved into the standard library (`sha3`, `hkdf`, `pbkdf2` in 1.24) → the standard ones.
- Loop variable copies (`v := v`) left from before 1.22 → removed.

**Then: clearer code.**
- `interface{}` → `any`; the `min` and `max` builtins; `for i := range n`.
- Hand-written loops → `slices` and `maps` functions; `strings.Cut` instead of `Index` and slicing; `cmp.Or` for "first non-zero" defaults.
- `sync.Once` plus a variable → `sync.OnceValue` / `sync.OnceFunc`; `wg.Add(1); go func(){ defer wg.Done() … }()` → `wg.Go(…)` (1.25+).
- Tests: `t.Context()` (1.24+) instead of `context.Background()`; `b.Loop()` (1.24+) in benchmarks; `testing/synctest` (1.25+) for time-dependent code.

**Last: gradual.**
- Third-party loggers → `log/slog`.
- Iterators (`iter.Seq`) where they make calling code simpler, not everywhere.

## Bumping the Go version

When the owner wants a newer Go:

1. Read the release notes for every version between the old and new (go.dev/doc/go1.NN), looking for changed defaults and removed `GODEBUG` settings.
2. `go get go@1.NN`, then `go mod tidy`, then the full done checks.
3. Update the Dockerfile's Go image and any CI to the same version.
4. Only then apply the modernisations the new version allows.

## Dependency updates

`go list -m -u all` shows what's behind. Update one module at a time (`go get module@version`), read its changelog for breaking changes, run the checks, and keep the update only if they pass.
