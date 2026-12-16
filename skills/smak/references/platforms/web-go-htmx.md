# Platform: Go web apps (html/template + HTMX)

Server-rendered HTML from Go handlers, HTMX for partial updates, progressive enhancement, minimal JavaScript, no SPA framework and no build step unless the project already has one.

## Before you build

- Find the router (`http.ServeMux` patterns like `GET /items/{id}`, chi, etc.) and list the routes you'll touch.
- Find how templates are loaded (`template.ParseFS` with `embed`, `ParseGlob`, a layout plus `{{block}}`s) and which names handlers execute. Keep those names.
- Find the HTMX version (`htmx.org@2…` or `@4…` in the script tag or vendored file). **They differ**: htmx 2 does not swap 4xx/5xx responses by default and inherits attributes implicitly; htmx 4 swaps error responses and needs `:inherited` for inheritance. Write markup for the version in use, and check the current HTMX docs if unsure.
- Find the CSS: one stylesheet served from `/static/`, usually embedded. Put tokens in `:root` at its top.

## Defaults

- **Page = full document, fragment = partial.** Handlers check the `HX-Request` header and render either the full layout or just the fragment, from the same `{{define}}` block, so both paths show the same markup.
- **Links and forms first.** Every HTMX element starts as a real `<a href>` or `<form action method>` that works without JS (F-13). Add `hx-boost="true"` on `<body>` or `hx-get`/`hx-post` on top.
- **Targets by id**, close to the trigger. Prefer `hx-swap="outerHTML"` on a fragment that carries its own id, so the response is self-describing.
- **Loading:** `hx-indicator` pointing at a quiet indicator, styled through the `.htmx-request` class; `hx-disabled-elt="find button"` on forms to stop double submits. Show nothing for fast responses (delay the indicator ~200ms with a CSS transition-delay).
- **Validation errors:** re-render the form fragment with the user's values kept and errors next to fields (F-07). With htmx 2, return 200 for that re-render or configure `responseHandling` for 422; with htmx 4, a 422 swaps by default. Pick one convention per project and log it in `.smak/decisions.md`.
- **Server errors:** show a short message in a known place (`<div id="flash" role="status" aria-live="polite">`), using `HX-Retarget`/`HX-Reswap` headers or an `hx-on::response-error` handler. Never a silent failure (F-12).
- **Out-of-band updates** (`hx-swap-oob`) for things like a counter in the nav. Keep the ids stable.
- **Announce changes:** a polite live region for status after swaps; move focus to the new content or the first error when the swap replaces where the user was (A-10).
- **Delete with undo:** `hx-delete` that removes the row and shows "Borttaget · Ångra" with an `hx-post` to restore, rather than `hx-confirm` (R-10). Use `hx-confirm` only for irreversible actions.
- **History:** `hx-push-url="true"` on navigations that change what the page is (filters, tabs), so back and refresh work.
- **Escaping:** `html/template` escapes by context. Never wrap user content in `template.HTML`. Put data for JS in `data-*` attributes rather than inline scripts.
- **CSRF:** forms that change state include the project's CSRF token; for HTMX send it via `hx-headers` on `<body>` or a hidden field. Keep it in redesigns.
- **Assets:** one CSS file, one vendored `htmx.min.js` with `defer`, no other JS unless a feature needs it. Cache-bust with a content hash in the URL if the project does.

## Gotchas

- An `hx-target` id that only exists in the full page breaks when the fragment is rendered alone.
- With `hx-boost`, the response's `<title>` is used but the rest of `<head>` is not merged: page-specific CSS or meta tags belong in the shared layout (or need the head-support extension).
- A fragment rendered without its layout loses the `lang` and the stylesheet: test the non-HTMX path too.
- 204 responses never swap: use them for "done, nothing to show", not for success messages.
- `{{range}}` with no `{{else}}` means no empty state (R-09). Always write the `{{else}}`.
- Go's `html/template` strips comments; don't rely on HTML comments reaching the page.

## How the gates apply

- F-07, F-12, F-13: trace every form and `hx-*` from markup → route → handler → template, both the HTMX and the full-page path.
- F-10: tables of data get a stacked layout or horizontal scroll inside their own container under ~600px, never on the page.
- R-09: every `{{range}}` has an `{{else}}`, every fetch-triggered fragment has a loading indicator and an error path.
- R-11: if you are about to write JS, first check whether `hx-trigger`, `hx-on`, `<details>`, `<dialog>` or CSS `:has()` does it.
