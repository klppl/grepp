# synas in the owner's stack

How to check and fix the `Y-` checks for the owner's two kinds of sites. Read the project's own AGENTS.md and README first; the project's way wins.

## Checking

Run these one at a time, from the scratch or temp folder, against the live site (or a local server for `fix`). `$U` is the base URL, such as `https://nder.se`.

```sh
curl -sS -o /dev/null -w '%{http_code} %{url_effective}\n' -L "$U/"          # final status and URL
curl -sSI "$U/" | grep -iE '^(HTTP|location|content-type|x-robots-tag|cache-control|link|vary|content-encoding)'
curl -sSI "http://${U#https://}/" | grep -iE '^(HTTP|location)'              # Y-03: one 301 to https
curl -sS -o /dev/null -w '%{http_code}\n' "$U/synas-finns-inte"               # Y-04: must be 404
curl -sS "$U/robots.txt"                                                     # Y-01, Y-60: the live file
curl -sS "$U/sitemap.xml" | head -40                                         # Y-02
curl -sS "$U/some/page" > page.html                                          # the raw HTML for Y-06 and the head checks
grep -oiE '<(title|meta|link|html)[^>]*>' page.html | head -40               # head tags at a glance
grep -c 'application/ld+json' page.html                                      # Y-30
```

- Add `-A 'synas-check'` only if the default curl agent is blocked by a plain filter; never pretend to be a search engine or a browser to get past bot protection (SKILL.md rule 3).
- For many sitemap URLs, read the `<loc>` values and check status with a short loop that sleeps a second between requests.
- Rendered HTML and screenshots: titta's script, if available. Lighthouse (`npx lighthouse <url> --only-categories=performance,seo,accessibility --output=json`) only when the owner wants lab numbers; it downloads a lot and is a hint, not a verdict.
- JSON-LD: paste into validator.schema.org, or give the owner the Rich Results Test link for the URL.

## Static sites on Cloudflare (Workers static assets)

The config is `wrangler.jsonc` (or `.toml`). Read `assets.directory` to find the files.

- **Y-04:** `"not_found_handling": "404-page"` with a `404.html` in the assets folder serves that page with status 404. `"single-page-application"` answers 200 with `index.html` for every unknown URL: a soft 404 for every page, so use it only for a real single-page app with its own 404 handling. The default (`"none"`, no Worker) answers a bare 404.
- **Y-05:** `"html_handling"` defaults to `"auto-trailing-slash"`: `foo.html` is served at `/foo`, `foo/index.html` at `/foo/`, and the other form redirects. Link to the served form. Path matching is case-sensitive.
- **Y-05 moves:** `_redirects` in the assets folder, one line per move: `/gammal-sida /ny-sida 301`.
- **Y-08, Y-45, Y-62:** `_headers` in the assets folder sets response headers by path, for example `X-Robots-Tag: noindex` for a private section, or long `Cache-Control` for `/assets/*`.
- **Y-09:** once a custom domain works, set `"workers_dev": false` so `<name>.<account>.workers.dev` stops serving a copy (adding `routes` also turns it off on the next deploy). Preview URLs on workers.dev get `X-Robots-Tag: noindex` from Cloudflare; set `"preview_urls": false` if previews aren't used. Check the project's deploy flow first; don't break the owner's preview habit without asking.
- **Y-01, Y-02:** `robots.txt` and `sitemap.xml` are plain files in the assets folder. For a hand-made site, keep the sitemap by hand or with a tiny script in the repo that lists the HTML files and takes `lastmod` from `git log -1 --format=%cs -- <file>`. Put the `Sitemap:` line in robots.txt.
- **The head:** a plain HTML site repeats the head in every file. Fix the shared parts in every file consistently (a scripted edit, checked with grep afterwards), and give each page its own title, description and canonical.

## The Cloudflare zone (dashboard or cf CLI; the owner's, ask first)

- **Y-03:** "Always Use HTTPS" for http→https, and a Redirect Rule from `www` to the bare domain (or the other way), keeping path and query, status 301.
- **Y-60:** AI Crawl Control and the managed robots.txt can prepend Cloudflare's rules to the site's own file and block crawlers at the edge. The live `/robots.txt` shows the result; the dashboard shows the settings. Report differences from the owner's intent; change settings only when asked.
- **Y-71:** Crawler Hints (IndexNow pings for changed pages) is a zone setting.
- **Y-70:** Search Console domain verification is a DNS TXT record: give the owner the record, or ask before adding it.

## Go apps (html/template + HTMX, behind Cloudflare Tunnel)

- **One head, one place.** The base layout template renders the head from page data. Give every handler's view model the same small struct, for example `Meta{Title, Description, Canonical, Lang, Image, NoIndex, JSONLD}`, and fill it in the handler. A missing title should be a test failure, not a default.
- **Y-12, Y-03:** build canonical and `og:url` from a configured base URL (a flag or env var such as `-base-url https://kuriosakartan.se`) plus the route's path. Never from `r.Host` or `X-Forwarded-Host`: behind the tunnel they can be a server name, and anywhere they can be forged.
- **Y-13:** set `Lang` per page (`sv` by default for Swedish projects) and render `<html lang="{{.Meta.Lang}}">`.
- **Y-30, Y-31:** html/template JSON-encodes a value placed inside `<script type="application/ld+json">`: pass a `map[string]any` or a struct with JSON tags, as in `<script type="application/ld+json">{{.Meta.JSONLD}}</script>`. Don't build the JSON as a string or wrap it in `template.JS`; the encoder handles escaping and `</script>`.
- **Y-04:** the router's not-found handler renders the 404 page with `w.WriteHeader(http.StatusNotFound)` before writing the body (chi: `r.NotFound(...)`). A handler that finds no row (`sql.ErrNoRows`) must return 404 the same way, not a 200 "Hittades inte". The same for 410 if something is gone for good.
- **HEAD requests:** crawlers and link checkers send HEAD. `net/http`'s `ServeMux` answers HEAD on `GET` patterns; chi needs `middleware.GetHead` for that.
- **Y-02:** a `/sitemap.xml` handler that lists the public pages from the database with `encoding/xml`, `lastmod` from the row's updated time, `Content-Type: application/xml; charset=utf-8`. Leave out private, thin (Y-24) and `noindex` pages. Over 50,000 URLs: a sitemap index.
- **Y-01:** `/robots.txt` from an embedded file or a small handler that adds the `Sitemap:` line from the base URL.
- **Y-62:** for an app that's private, a middleware that sets `X-Robots-Tag: noindex, nofollow` on every response, a robots.txt that disallows everything, and no sitemap. For a mixed app, the middleware on the private route group only, and `NoIndex` on the login and reset pages.
- **Y-06, Y-07:** render the page's main content in the first response; use HTMX for updates after that, not for the first paint. Make navigation real links and add `hx-boost` if the app wants HTMX navigation: the `href` still works for crawlers. Paginate with `?sida=2` links, each page with its own canonical.
- **Y-45:** embedded static files with a content hash in the name get the long immutable `Cache-Control`; HTML responses get `Cache-Control: no-cache` or a short max-age. Cloudflare compresses at the edge, so the app needn't.
- **Tests:** a table test that requests each public route with `httptest` and checks the status, one `<title>`, a canonical starting with the base URL, and the `lang`; and that an unknown path and a missing row return 404. Cheap, and it stops regressions.

## Swedish and English

- Swedish sites: `lang="sv"`, `og:locale` `sv_SE`, dates in Swedish in the text (`20 december 2026`) and ISO in markup (`2026-12-20`), decimal comma in text. Titles and descriptions written in Swedish, not translated word by word from English.
- Bilingual: `/` for the main language and `/en/` for the other is simplest; hreflang (Y-51) in the shared head, from a list of the page's versions in the view model.

## Search Console, Bing and IndexNow

The agent can't use these accounts. When the audit needs indexing data, ask the owner for: the Pages report (why pages are not indexed), the URL Inspection result for one page, and whether the sitemap was read. Never ask for passwords or tokens; if an API key is needed for a script, look in `~/DEV/infra-config/credentials.md` for where it lives, and use it only inside one command.
