---
name: titta
description: "Look at a web page in a real browser instead of trusting the code: start the owner's Go + HTMX app or static site locally, load pages at phone, tablet and desktop widths in light and dark mode, and report screenshots, console errors, failed requests, horizontal scroll and the keyboard focus order. Drive clicks, forms and HTMX swaps when needed. Use to check that a UI change works, to give smak or a reviewer screenshots, or to reproduce a front-end bug."
license: Lagom (see LICENSE in the repo root)
metadata:
  version: "0.1.0"
---

# titta

Titta is Swedish for "look". A template that compiles is not a page that works. This skill opens the page in a real browser and reports what a person would see and hit.

## Choose the tool

1. **Browser tools in your environment** (a browser extension or built-in browser the agent can drive): use them for interactive work and visual checks, if available.
2. **The bundled script** for repeatable checks across widths and colour schemes: `scripts/titta.cjs` in this skill's folder. Run it with `--help` first; it's a black box, so don't read its source unless it fails in a way you need to fix.
3. **A one-off Playwright script** for flows the bundled script doesn't cover (filling a form, clicking through an HTMX interaction). Write it in the scratch or temp folder, never in the project.

## One-time setup (per machine)

The script needs the `playwright` package; it uses the installed Google Chrome, so no browser download is needed. Install outside any project:

```sh
npm install --prefix "$HOME/.cache/grepp-titta" playwright
```

Then run scripts with `NODE_PATH="$HOME/.cache/grepp-titta/node_modules" node <script>`. If Chrome isn't installed, `npx --prefix "$HOME/.cache/grepp-titta" playwright install chromium` fetches Playwright's own. Check before assuming either exists: the owner works on several machines.

## Start the app

- **Go app:** read the project's AGENTS.md or README for the dev command. Typically `go run ./cmd/<app> serve -data <scratch dir> -addr 127.0.0.1:<free port>`, with a throwaway data directory, never the real one. Run it in the background, then wait until `curl -fsS http://127.0.0.1:<port>/healthz` (or `/`) answers before loading pages. Stop the process you started when done.
- **Login:** if the app needs one, create a dev password with the app's own command (`<app> password -data <scratch dir>`), log in once with a script, and pass the session cookie to the checks with `--cookie name=value`.
- **Static site:** build it with the project's command, then serve the output folder (`python3 -m http.server <port> -d <dir> -b 127.0.0.1`), or open files directly with `file://` URLs.
- **Already running** (the owner's dev server): use it as is; don't restart it.

## Check pages

```sh
NODE_PATH="$HOME/.cache/grepp-titta/node_modules" node <skill>/scripts/titta.cjs \
  --url http://127.0.0.1:18090/ --url http://127.0.0.1:18090/settings \
  --out <scratch>/titta --keys 20
```

Defaults: widths 320, 768 and 1280; light and dark; reduced motion on. It writes a screenshot per page, width and scheme, plus `report.json`, and exits 1 if anything failed: a status of 400 or above, console errors, uncaught errors, failed requests, or horizontal scroll. `--keys N` tabs through the page and lists the focus order, flagging elements with no visible focus style.

Then **look at the screenshots** (open the image files if your environment can show them). A clean report with a broken layout is still broken.

## Interactions and HTMX

For a flow, write a short Playwright script:

- Wait for the network to settle after loading, and before reading the page.
- Find elements by role and visible text (`getByRole('button', { name: 'Spara' })`), not by brittle CSS paths. Read the rendered page first to find them.
- After a click that triggers HTMX, wait for the response (`page.waitForResponse(r => r.url().includes('/path'))`) and then for the swapped element, then check its content.
- Check the error path too: submit an empty form, and see that the message appears next to the field.
- Screenshot after each step that changes the page.

## What to report

- Each page, width and scheme: ok or the problems found.
- What you saw in the screenshots that the report can't catch: overlapping text, clipped labels, a dark mode with unreadable contrast, a missing state.
- The focus order, if checked, and any element without a visible focus style.
- What you didn't check (pages behind a login you couldn't create, flows not driven).

When used for smak, hand the screenshot paths to the reviewer along with the files.
