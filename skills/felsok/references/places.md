# Where to look

Evidence to gather in the owner's stack, by layer. Collect before changing anything.

## Go services

- Run the failing test alone and fresh: `go test -run 'TestName/case' -count=1 -race -v ./internal/pkg`.
- A flaky test: `-count=50`, `-race`, `-shuffle=on`. Flakiness usually means shared state between tests, time, or goroutines that outlive the test.
- A panic: the first goroutine in the trace is the one that panicked; read from the top down to the first frame in the project's own code.
- A hang: send `SIGQUIT` (`kill -QUIT <pid>`, or Ctrl-\) to dump every goroutine's stack, and look for goroutines blocked on the same lock or channel.
- `dlv test ./internal/pkg -- -test.run TestName` when stepping through is faster than logging (if Delve is installed).
- Wrong output from a template: render it in a test with the same data; `html/template` errors name the template and line.

## HTMX pages

- Open the browser's network panel (or use [titta](../../titta/SKILL.md)): check the request was sent, its method, headers (`HX-Request`, the CSRF token) and the response status and body.
- The swap does nothing: the `hx-target` selector matches no element, the response is a full page where a fragment was expected, or the status is not 2xx (HTMX doesn't swap 4xx and 5xx by default).
- Works once, then breaks: the swapped HTML lost the `id` or attributes the next request targets, or an `hx-swap-oob` element has no match on the page.
- 403 on every POST: the CSRF token or `Origin` check; compare a working form's request with the failing one.

## SQLite

- "database is locked": more than one writer at once (see snickra's go-data: one write connection, `busy_timeout`), or a transaction left open around a slow call.
- Data seems to vanish: two processes writing to copies of the file, a volume not mounted where you think, or a WAL file not copied with the database.
- Open the real file read-only to look: `sqlite3 -readonly app.db` (on a copy, if the app is running), and `EXPLAIN QUERY PLAN` for slow queries.

## Docker on the VPS

Read `~/DEV/infra-config/servers/README.md` and that server's `AGENTS.md` before touching a server; they say how to connect and what's allowed.

- `docker compose ps` (state and health), `docker compose logs --tail=200 <service>`, `docker inspect <container>` (env, mounts, health log).
- Restarting in a loop: the logs from before the restart, the exit code, and the healthcheck command.
- Works locally, fails on the server: compare Go version, env vars, the data volume's contents and permissions (non-root user), architecture (arm64 Mac versus amd64 server), and the time zone.
- Read-only first: look at logs and state before restarting anything; a restart throws away the evidence.

## Cloudflare Tunnel and DNS

- 502 or 1033: `cloudflared` can't reach the service. Check the tunnel's ingress points to the right compose service name and port, both containers share a network, and the app listens on `0.0.0.0` inside its container, not `127.0.0.1`.
- Wrong visitor IPs or rate limits hitting everyone: the app is reading the tunnel's address; see snickra's go-web on `CF-Connecting-IP`.
- Redirect loops: the app redirects to `https` itself while Cloudflare already terminates TLS, or the Cloudflare SSL mode doesn't match.
- Stale content: Cloudflare's cache. Check the `cf-cache-status` response header before changing code.

## Static sites on Cloudflare

- Check the deployed build output (what Cloudflare actually serves), not the source. `curl -sI <url>` for headers and status.
- 404 on a path that exists locally: case sensitivity, a missing trailing slash rule, or the output directory in the Wrangler config.

## SwiftUI and macOS apps

- Logs: `log stream --level debug --predicate 'subsystem == "se.klippel.<app>"'`, or Console.app filtered on the process.
- Crash reports: `~/Library/Logs/DiagnosticReports/`, the thread that crashed and the first frame in the app's own code.
- A view not updating: is the state in an `@Observable` class actually being observed (read in `body`), and is the change happening on the main actor?
- Works in Xcode, not as the built `.app`: Info.plist keys, entitlements, signing, and paths that only exist in the build directory.
- An app macOS refuses to open: `spctl -a -vv <app>` and `codesign -dv --verbose=4 <app>` show the signing and notarisation state.
