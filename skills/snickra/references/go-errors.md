# Go: errors and logging

## Making errors

- Messages are lowercase, with no final punctuation, and say what happened: `errors.New("empty title")`, not `errors.New("Error: Title must not be empty.")`.
- Conditions callers check for get a package-level sentinel: `var ErrNotFound = errors.New("not found")`. Callers match with `errors.Is`.
- Errors that carry data (a field name, a status) get a small type implementing `error`. Callers match with `errors.As`.
- Independent failures that should all be reported (validating a form, closing several resources) are combined with `errors.Join`.

## Passing errors up

- Every returned error is checked. `_ = f()` only for errors that truly don't matter, with a comment saying why.
- Add context once per level that knows something the caller doesn't: `fmt.Errorf("load note %s: %w", id, err)`. Not "failed to", not the function name, not the same context twice.
- `%w` keeps the chain so callers can match it. Use `%v` deliberately at a boundary where callers must not depend on the inner error (a package API hiding a driver).
- Compare with `errors.Is` and `errors.As`, never with `==` on a wrapped error or by matching the message string.

## Handling errors once

An error is either returned or handled (logged, shown, retried), never both. Logging and then returning leads to the same failure logged three times up the stack.

- Handlers are where errors end: log the technical detail with `slog`, show the person a short message in the UI's language ("Kunde inte spara anteckningen. Försök igen."), and choose the status code. Never show a raw error, SQL or a stack trace.
- `sql.ErrNoRows` and similar expected conditions become a domain error (`ErrNotFound`) close to where they happen, and a 404 at the edge.
- Background workers (schedulers, pollers, sync loops) log and continue on a failed run, with the job name and attempt as attributes, and back off instead of spinning.

## Panics

- `panic` is for programmer errors and impossible states, never for bad input, missing files or network failures.
- The HTTP server has one recover middleware that logs the panic with the request path and returns 500.
- Every goroutine you start that could panic either recovers and reports, or is trivially safe. A panic in a goroutine kills the whole process, which in a single-binary app takes the site down.

## Logging with slog

- One logger set up in `main`, passed down or set as default. Text handler for development, JSON in containers if the project already does that.
- Messages are stable phrases; the variable parts are attributes: `slog.Error("sync failed", "job", "garmin", "err", err)`, not `slog.Error(fmt.Sprintf("garmin sync failed: %v", err))`. Stable messages make logs searchable.
- Levels: Debug for development detail, Info for things that happened as planned (started, synced 12 items), Warn for recovered problems, Error for failures someone should look at.
- One request log line per request (method, path, status, duration) from middleware, not log lines sprinkled through handlers.
- Never log secrets, passwords, tokens, session cookies or full request bodies. Log an ID or a hash instead.
