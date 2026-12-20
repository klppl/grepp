---
name: synas
description: "SEO for the owner's own small sites: check and fix what decides whether a page can be found, understood and shown in search and AI answers. Static sites on Cloudflare (Workers static assets) and Go html/template + HTMX apps behind Cloudflare Tunnel, Swedish and English, .se domains. Crawling and indexing, one canonical host, real 404s, titles and descriptions, lang and hreflang, sitemaps, JSON-LD, images and speed, AI crawler policy, and keeping private apps out of search. Commands: audit (default, `synas [url or path]`), `page <url>`, `fix [IDs|all]`, `ai`, `help`. Use for SEO, search visibility, robots.txt, sitemaps, meta tags, structured data or \"why doesn't my site show up on Google\". Never promises rankings or traffic."
license: Lagom (see LICENSE in the repo root)
metadata:
  version: "0.1.0"
---

# synas

Synas is Swedish for "to be seen". The owner runs many small sites: project pages, a blog, a map of places, a few apps with public pages, and many apps that should not be in search at all. This skill makes the public ones easy to find and understand, keeps the private ones out, and is honest about what SEO can and can't do for a small site.

## Binding rules

1. **No promises.** Never promise rankings, traffic, AI citations or rich results. Say what a fix makes possible ("Google can now index this page"), not what it will earn. No 0-100 scores and no invented statistics: report findings with their evidence.
2. **Check dated facts.** Search features, crawler names and Cloudflare settings change. Before stating one as current, check the primary source (Google Search Central, the crawler vendor's docs, Cloudflare's docs) or mark it unverified. The ones that matter are listed in `references/checks.md` with where to check them.
3. **Gentle with the network.** Only audit sites the owner runs, or a URL they gave you. Fetch one URL at a time, about one request a second, and stop at a few dozen pages unless asked. On 403, 429 or a challenge page, stop, wait, try once more slowly; if it still fails, report "blocked by site protection, results partial". Never change the user agent, use proxies or replay cookies to get past a block.
4. **Report before changing.** The audit only reports. `fix` edits files in the repo, only for findings the owner approved. The Cloudflare dashboard, DNS records, Search Console and Bing Webmaster Tools are the owner's: give the exact steps, or ask before using the cf CLI on them.
5. **People first.** Write titles, descriptions and copy for the person searching, in the page's language and the owner's plain voice. No keyword stuffing, no hidden text, no near-identical pages for each town or keyword, no pages mass-produced to catch searches, no text aimed at AI crawlers. These hurt more than they help, and they are spam under Google's policies.
6. **Private stays private.** Apps behind a login get `noindex` and no sitemap. robots.txt is a request, not a lock: anything that must stay private needs authentication.
7. **Say what you checked.** Live site or repo, which URLs, which date. A fix in the repo isn't live until it's deployed; prove live claims with a fresh fetch (see bevis if available).

## Commands

| Command | What it does |
| --- | --- |
| `synas` or `synas <url or path>` | Audit the site in this repo, or the given site. Report only. |
| `synas page <url>` | One page in depth: head, content, links, markup, images, speed hints. |
| `synas fix [IDs or all]` | Fix approved findings from the last audit, in the repo. |
| `synas ai` | AI crawlers and AI answers: the crawler policy, what the live robots.txt really says, and whether pages are easy to quote. |
| `synas help` | Print this table and stop. |

Text after the command is context ("only the blog", "we just moved to a new domain").

## Audit

### 1. Look

- **Find the site.** In a repo: `wrangler.jsonc` or `wrangler.toml` with `assets` (static on Cloudflare), Go templates and an `embed.FS` (Go app), or a `public/`, `docs/` or `dist/` folder. Find the live URL in the README, the wrangler routes or custom domains, AGENTS.md or the server docs in `~/DEV/infra-config/servers/`. No live URL: audit the repo only and say so.
- **Know the site.** Who is it for, in which language, and which 3 to 5 searches should find it? Take this from the README and the home page. If it's unclear, ask the owner one short question; don't guess an audience.
- **Public or private.** List which routes are public pages and which are app screens behind a login. For an app that is entirely private, the audit is short: check Y-08 and Y-62, then stop.

### 2. Fetch the live site

Use curl; see `references/stack.md` § Checking for the commands. Fetch and record status, redirect chain and the relevant headers for:

- the home page, and the `http://`, `www.` and trailing-slash variants of it;
- `/robots.txt` and every sitemap it names (or `/sitemap.xml`);
- a URL that can't exist, such as `/synas-finns-inte`, which must return 404;
- 3 to 10 important pages: a sample from the sitemap, a post, a project page, a list page.

Compare the raw HTML with what a browser shows. If content arrives by JavaScript or an HTMX request after load, render the page with titta (if available) and note what's missing from the raw HTML.

### 3. Read the source

Find where the `<head>` is made: the base layout template in a Go app, the shared head in each static HTML file. Most findings are fixed once there. Note how titles, descriptions, canonical URLs, `lang` and JSON-LD are produced.

### 4. Check

Go through `references/checks.md` in order. For each check, decide whether it applies to this site; a personal project page needs fewer checks than a blog with 200 posts. Record each finding with its ID, the evidence (status code, header, the HTML line, the file and line in the repo) and the fix.

### 5. Report

```
synas: <site>, <date>
Checked: live (<n> URLs) / repo (<path>) / both. Not checked: <what and why>.

Blockers (keep pages out of search)
- Y-04 The 404 page answers 200 (`/synas-finns-inte` → 200). Fix: `not_found_handling: "404-page"` in wrangler.jsonc. Proof: the URL returns 404.

High / Medium / Low
- <ID> <what> (<evidence>). Fix: <what, where>. Proof: <the check that shows it worked>.

For the owner (outside the repo)
- <Search Console, dashboard or DNS steps, written out>

Fine as it is: <the checks that passed, in one line>
```

Group by priority: **Blocker** keeps pages out of search or points search at the wrong page; **High** makes pages hard to understand or show; **Medium** and **Low** are improvements. Keep it short: a small site with three findings gets a short report. End with the fixes you'd do first and ask which to apply.

## page

The audit's steps 2 to 4 for one URL, deeper: every check in the Head, Content, Structured data and Images groups, plus a suggested title and description (in the page's language, written for the searcher), and JSON-LD for the page's type if it lacks some. Report the same way.

## fix

1. Take the approved IDs (or all from the last audit). If there's no audit in this conversation, run one first.
2. Fix at the source, following `references/stack.md`: the base layout, the wrangler config, `_headers`, `_redirects`, the Go handler. Change shared templates once rather than patching every page.
3. Write new titles, descriptions and alt text yourself in the page's language, from what the page really says. Don't invent facts, prices, ratings or dates.
4. Run the project's checks (Go: `gofmt -l .`, `go build ./...`, `go vet ./...`, `go test -race ./...`). Serve the site locally and curl the changed URLs to prove each fix: the status, the header, the tag.
5. Report: files changed, the proof for each ID, and what needs a deploy or the owner (dashboard, Search Console). Don't deploy, commit or push unless asked.

## ai

AI answers and agents use the same pages as search, so the audit's basics come first. Then:

1. **Decide the policy with the owner**, per purpose: search (crawlers that index pages to cite and link them), training (crawlers that collect text for models), user-triggered fetches (an assistant opening a page because someone asked). The default for the owner's public sites: allow search and user fetches; training is the owner's call.
2. **Read the live robots.txt**, not the repo's. Cloudflare can add its own rules in front of it (managed robots.txt, AI Crawl Control), so the two can differ. Check that each crawler's group says what the policy says; the token for training and for search is often different for the same company (Y-60).
3. **Make pages easy to quote**: Y-63 and the Content group. Clear statements with names, places, numbers and dates; the answer near the top; a visible date and who wrote it.
4. **llms.txt** (Y-61): optional and cheap. No major search engine has said it uses it; offer it only as a convenience, never as an SEO fix.

Report as in the audit, with the policy written as one line per purpose.

## Hand-back

State: what was checked (live, repo, URLs, date), the findings by priority, files changed and the proof for each fix, what is left for the owner outside the repo, and what was not done (deploy, commit, push, dashboard changes).
