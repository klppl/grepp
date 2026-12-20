# Go: web apps and security

For the owner's typical app: one Go binary serving `html/template` + HTMX pages, a login for one person, SQLite, in Docker behind Cloudflare Tunnel.

## Think before reporting

Ask three things: where does untrusted data enter (requests, uploads, fetched pages, mail, files the user edits by hand), what can it reach (SQL, shell, file paths, HTML, outgoing requests), and how bad is the worst case. Trace a value back to its source before calling it a vulnerability.

## The server

- `http.Server` with timeouts set: `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout` (longer for downloads and streaming), `IdleTimeout`. The zero values mean no limit.
- Graceful shutdown on SIGTERM (Docker sends it): `signal.NotifyContext`, then `srv.Shutdown(ctx)` with a deadline, then close the database.
- Request bodies are capped: `http.MaxBytesReader` on every handler that reads a body, with a limit fitting the endpoint (a form: kilobytes; an upload: what the feature needs).
- A `/healthz` endpoint that checks the database is reachable, for the compose healthcheck.
- Inside the container, listen on `:port` and publish nothing in compose; only `cloudflared` reaches it on the compose network. Running locally, bind `127.0.0.1`.

## Behind Cloudflare Tunnel

- Requests arrive from `cloudflared`, so `r.RemoteAddr` is the tunnel, not the visitor. `CF-Connecting-IP` carries the visitor's address, and `X-Forwarded-For` can be set by anyone.
- Trust `CF-Connecting-IP` only when the app is reachable solely through the tunnel. If the port is published anywhere, an attacker can send the header themselves. Never trust `X-Forwarded-For` for anything that matters (rate limits, allow lists, audit logs).
- Cloudflare terminates TLS. Cookies are still `Secure`, and redirects build `https://` URLs from config, not from the request.

## Login and sessions

- Passwords hashed with bcrypt or argon2id, whichever the project already uses. Compare tokens and API keys with `crypto/subtle.ConstantTimeCompare`, and store only a hash of long-lived tokens.
- Session IDs and tokens from `crypto/rand` (`rand.Text()` on Go 1.24+), never `math/rand`.
- Cookies: `HttpOnly`, `Secure`, `SameSite=Lax` (or `Strict` for admin-only apps), a `Path`, and an expiry. A new session ID on login, the old one deleted on logout.
- Rate-limit the login form per client address (`golang.org/x/time/rate`), and keep the error message the same for a wrong user and a wrong password.

## CSRF and HTMX

- Every state-changing request (POST, PUT, PATCH, DELETE) is protected. Go 1.25+ has `http.CrossOriginProtection`, which rejects cross-origin requests using `Sec-Fetch-Site` and `Origin`; it is enough for a modern-browser, same-origin app. Projects that already have their own token check keep it.
- With a token: render it in a `<meta>` tag and send it on HTMX requests with `hx-headers` on `<body>`, and as a hidden field in plain forms so they work without JavaScript.
- GET handlers never change state, including HTMX ones.

## Output and input

- HTML only through `html/template`. Never wrap user data in `template.HTML`, `template.JS` or `template.URL`. Markdown rendered to HTML goes through a renderer configured to drop raw HTML (goldmark without `html.WithUnsafe()`), or a sanitiser.
- SQL only with placeholders. Column or sort names from the request come from an allow list.
- Never build a shell command from input. `exec.Command(name, args...)` with separate arguments, no `sh -c`.
- File paths from users or from data go through `os.Root` (Go 1.24+) rooted at the data directory, so `../` and symlinks can't escape it. For zip or archive imports, check each entry's path and cap the total size.
- Redirect targets from the request (`?next=`) must be local paths: starting with `/`, not `//`.

## Fetching URLs

Apps that fetch user-supplied URLs (read-later, feeds, link previews) are an SSRF risk: the server can be pointed at `localhost`, the compose network or the home LAN.

- Use an `http.Client` with timeouts, a response size cap and a limited number of redirects.
- Resolve the host and refuse private, loopback, link-local and unique-local addresses, checked at connect time in a custom `net.Dialer` `Control` function (checking the name first is not enough: DNS can change between check and connect).
- Only `http` and `https` schemes.

## Headers

A middleware sets `Content-Security-Policy` (at least `default-src 'self'`, with the HTMX and script sources the app really uses), `X-Content-Type-Options: nosniff`, `Referrer-Policy: same-origin` and `frame-ancestors 'none'` in the CSP. Cloudflare may add HSTS; check before duplicating it.

## Secrets

Read from the environment at startup, fail fast with a clear message if one is missing, and never log them. In compose, they come from an `.env` file that is in `.gitignore`, with a committed `.env.example` listing the names only.
