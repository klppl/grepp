# Catalog

Patterns agents leave in code. Each has a stable ID: never renumber or reuse one; retire it by striking it through. Examples are Go first; the same pattern in other languages is named where it looks different.

Format: **Signs** · **Why it costs** · **Becomes**.

## Rebuilding what exists

### K-01 A helper that already exists
- **Signs:** a new private function whose body matches one in the project's util or internal packages; validation, parsing, formatting or slug code the repo already owns; new code that imports nothing from its own module.
- **Why it costs:** every copy has to be fixed separately, and they drift apart.
- **Becomes:** a call to the existing helper. If the existing one is close but not quite right, extend it and say so.

### K-02 A second copy instead of a change
- **Signs:** `parseConfig` and `parseConfigV2`, `NewClient` and `NewClientWithRetry` with copied bodies; names starting with `new`, `improved`, `enhanced`, `better`.
- **Why it costs:** two sources of truth. The agent didn't dare change the original.
- **Becomes:** one function, with a parameter if callers really differ. Check git history first: a documented migration is allowed to have two for a while.

### K-03 Hand-rolled standard library
- **Signs (Go):** manual loops for `slices.Contains`, `slices.Index`, `slices.Sort`, `maps.Keys`; hand-written `strings.Cut`, `strings.Fields`, `filepath.Join`; string comparison of errors instead of `errors.Is`/`errors.As`; a homemade `min`/`max`; deep copies via JSON.
- **Signs (elsewhere):** a hand-written group-by, URL parser or date arithmetic when the standard library or an installed dependency does it.
- **Why it costs:** more code to read and more edge cases to get wrong.
- **Becomes:** the standard or installed function, if its behaviour on edge cases matches.

## Structure nobody asked for

### K-04 An interface with one implementation
- **Signs:** an interface, protocol or abstract class with exactly one implementation and no test double; a factory or registry with one entry; "pluggable" backends used from one place. In Go, an interface declared next to its only implementation rather than where it's used.
- **Why it costs:** indirection for a future that hasn't come. Readers jump through an extra layer to find the code.
- **Becomes:** the concrete type. In Go, declare a small interface at the consumer when a second implementation or a test needs it.

### K-05 Options nobody sets
- **Signs:** functional options, config structs or flags with one caller that always passes the same values; parameters every call site passes as the default.
- **Why it costs:** every option is a branch to test and keep working.
- **Becomes:** the value inlined as a constant, the option removed.

### K-06 Layers that only pass through
- **Signs:** a function or method that calls exactly one other with the same arguments; a service wrapping a repository wrapping a client, each adding nothing.
- **Why it costs:** more names and files for the same behaviour.
- **Becomes:** callers use the inner function. Keep a layer that is a real boundary (a package API, a seam for tests that use it).

### K-07 Code for later
- **Signs:** unused parameters, return values or exported functions; branches for cases no caller produces; "for future use", "placeholder", "extensible" in comments; empty hook methods.
- **Why it costs:** it reads as if it matters, and it has to keep compiling.
- **Becomes:** deleted. Git remembers it.

## Defending against nothing

### K-08 Swallowed errors
- **Signs (Go):** `_ = f()` on a call that returns an error that matters; `if err != nil { return nil }` that drops the error; `log.Println(err)` then carrying on as if it worked.
- **Signs (elsewhere):** `except Exception: pass`, `catch {}`, `try?` discarding a failure the caller needs.
- **Why it costs:** failures turn into wrong data later, far from the cause.
- **Becomes:** the error returned with context (`fmt.Errorf("load config %s: %w", path, err)`), handled once where something can be done. This changes behaviour: report it as a bug unless the owner approves the change.

### K-09 Checks for things that can't happen
- **Signs:** nil checks on values that are never nil (just constructed, or guaranteed by the type); re-validating input a layer above already validated; type checks on values of a known type; `default:` branches in exhaustive switches that only log.
- **Why it costs:** it hides the real contract and suggests states that don't exist.
- **Becomes:** removed. Keep checks at real trust boundaries: user input, network, files, plugins.

### K-10 Fallbacks that hide failure
- **Signs:** a parse error replaced by a default value; try this, else that, else a third way; import fallbacks (`try: import fast except ImportError: import slow`); retries with no reason the operation would succeed the second time.
- **Why it costs:** the program keeps running in a state nobody designed.
- **Becomes:** one path that fails clearly. Keep a fallback with a documented reason (platform differences, an optional extra).

### K-11 Errors that say nothing
- **Signs:** `errors.New("error")`, `fmt.Errorf("failed: %v", err)` (losing the chain with `%v`), "failed to" wrapped at every level until the message is five "failed to"s long, panics for ordinary failures.
- **Why it costs:** the message doesn't say what failed or with which input.
- **Becomes:** context added once per level that knows something (`open %s: %w`), `%w` so callers can match it, panics only for programmer errors.

## Noise

### K-12 Comments that narrate
- **Signs:** `// Create a new client` above `NewClient()`; `// Loop over users`; section banners (`// ===== Helpers =====`); doc comments that repeat the name; comments explaining what changed in this edit ("now uses X instead of Y").
- **Why it costs:** noise to read, and it goes stale.
- **Becomes:** removed. Comments that stay say why: a constraint, a workaround with a link, a non-obvious reason. Go doc comments on exported names stay, written as sentences that add something.

### K-13 Logging as decoration
- **Signs:** a log line at the entry and exit of every function; debug prints left in; the same error logged at every level it passes through; emoji in log lines.
- **Why it costs:** real signals drown, and logs cost money and time.
- **Becomes:** log once, where the error is handled, with the fields needed to act on it, in the project's existing logger.

### K-14 Concurrency for show
- **Signs (Go):** a goroutine and channel for work done in sequence anyway; a mutex around data only one goroutine touches; a worker pool for five items; `context.Background()` created deep in a call chain instead of passing the caller's context.
- **Why it costs:** races and leaks for no speed gain, and cancellation that doesn't work.
- **Becomes:** a plain loop, the mutex removed, the caller's `ctx` passed down. Keep concurrency that a benchmark or a real wait (network, disk) justifies.

## Tests

Report only by default: changing tests weakens the oracle the other fixes depend on. Fix them only when the owner asks.

### K-15 Tests that test the mocks
- **Signs:** assertions that a mock was called with arguments, and nothing about the result; a mock for every dependency, including pure functions; tests that pass with the function body deleted.
- **Why it costs:** they break on every refactor and never catch a bug.
- **Becomes:** tests of outputs and errors through the public API, with real values where it's cheap (in Go, table tests and `httptest`).

### K-16 Tests that can't fail
- **Signs:** no assertions; `t.Skip` without a reason or issue; expected values copied from the current (possibly wrong) output; `time.Sleep` to wait for something; only the happy path for code whose job is handling errors.
- **Why it costs:** a green run that means nothing.
- **Becomes:** a real assertion on the behaviour, the failure cases the code exists for, and synchronisation instead of sleeping.

## Leave alone

Hits that look like slop but are not. Record them under "Leave alone" in the report instead of as findings.

- Fallbacks and shims with a stated reason: platform differences, optional extras, version gates during a migration.
- Defensive code at trust boundaries: user input, network payloads, files, anything from a plugin.
- Interfaces in a real plugin system or at a package boundary meant for other modules, even with one implementation in this repo.
- Interfaces that exist so a test can substitute a fake, when that test exists.
- Duplication with a measured reason (a hot path, with a benchmark) or vendored code kept in sync on purpose.
- An error swallowed on purpose, with a comment saying why. That decision belongs to the owner.
- Generated code (`// Code generated ... DO NOT EDIT.`), vendored dependencies, and migrations already applied.
- Exploratory scripts and spikes that are not part of the shipped program.
