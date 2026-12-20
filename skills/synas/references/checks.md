# synas checks

Each check has a stable ID (`Y-`). IDs are never renumbered or reused; a retired check is struck through and kept. For how to fix each one in the owner's stack, see `stack.md`.

Priority hints: **B** blocker, **H** high, **M** medium, **L** low. Adjust for the page: a `noindex` on a login page is right, a thin contact page is fine.

## Crawl and index

### Y-01 robots.txt works (B)
`/robots.txt` answers 200 with plain text (a 5xx makes Google pause crawling the site). It doesn't block public pages, or the CSS and JS they need to render. A leftover `Disallow: /` from development is the classic blocker. Check the **live** file: Cloudflare can prepend its own rules (Y-60).

### Y-02 Sitemap (M; H for sites with more than a handful of pages)
A sitemap exists, is named in robots.txt (`Sitemap: https://...`, absolute), and lists only the canonical, indexable URLs that answer 200: no redirects, no `noindex` pages, no 404s, no other hosts. `<lastmod>` is the date the content really changed, not the build date on every URL. `<priority>` and `<changefreq>` are ignored by Google; harmless, but don't add them. Limits per file: 50,000 URLs and 50 MB uncompressed.

### Y-03 One host (B if pages are split across hosts, else H)
`http://` redirects to `https://`, and one of `www.` and the bare domain redirects to the other, each in one 301 hop to the same path. Canonical tags, the sitemap and internal links all use that one host.

### Y-04 Real 404s (B)
A URL that doesn't exist answers 404 (or 410), not 200 with "Hittades inte" and not a redirect to the home page. Static sites: a single-page-app fallback serves 200 for everything. Go apps: a handler that can't find the row must set the status, not just render a "not found" message.

### Y-05 Stable URLs (M)
One form per page: trailing slash or not, consistently; lowercase. Moved or renamed pages 301 to the new URL, one hop, never a chain. No session IDs or tracking parameters in internal links.

### Y-06 Content is in the HTML (H)
The main text, headings and links are in the HTML the server sends. Google renders JavaScript, later and not always; many other crawlers and AI fetchers don't render at all. HTMX content loaded with `hx-trigger="load"` or `revealed` is missing from the raw HTML. Compare `curl` output with the rendered page (titta).

### Y-07 Links can be followed (H)
Navigation and links between pages are `<a href="/real/url">`. A `<button hx-get>` or an `onclick` is not a link to a crawler. Paginated lists link to each page with real URLs; infinite scroll and "load more" need those URLs behind them. Every public page is linked from at least one other page (no orphans) and is a few clicks from the home page.

### Y-08 noindex only where meant (B if on a public page)
No `<meta name="robots" content="noindex">` or `X-Robots-Tag: noindex` on pages that should be found. Do use it where meant: login, account and app screens, internal search results, thank-you pages, preview hosts. A page blocked in robots.txt can't show its `noindex`; don't do both on the same URL if the goal is removal from the index.

### Y-09 No duplicate copies on other hosts (H)
The same site isn't reachable and indexable at `*.workers.dev`, `*.pages.dev`, preview URLs, a tunnel or server hostname, or a bare IP. Turn the extra host off, redirect it, or make its pages `noindex`. A canonical tag to the real domain helps but is a hint, not a fix.

## Head

### Y-10 Title (H)
Every page has its own `<title>` that says what this page is, the specific thing first and the site name last (`Kyrkan i Gamla Uppsala · Kuriosakartan`). Not the same title on every page, not only the site name, not a stack of keywords. Around 60 characters may be cut off in results; that's a display limit, not a rule.

### Y-11 Description (M)
`<meta name="description">` per page: one or two sentences, about 150 characters, saying what the page gives the reader, in the page's language. Not a copy of the title, not the same on every page, no stock call to action at the end. Google may show its own snippet instead; a good description still helps.

### Y-12 Canonical (H)
`<link rel="canonical" href="...">` with the absolute URL of the page itself on its one host (Y-03), matching the final URL after redirects, trailing slash included. Built from a configured base URL, never from the request's Host header. Not pointing every page to the home page.

### Y-13 Language (H for Swedish sites)
`<html lang="sv">` on Swedish pages and `lang="en"` on English ones. A template copied from an English project often leaves `lang="en"` on Swedish text, which confuses search, screen readers and translation prompts. Mixed pages: the main language on `<html>`, `lang` on the parts in another.

### Y-14 Document basics (M)
`<!doctype html>`, `<meta charset="utf-8">` early in the head, `<meta name="viewport" content="width=device-width, initial-scale=1">`. No `meta refresh` redirects. HTML kept small, well under 2 MB: Googlebot reads only the start of very large files, and inline base64 images or huge inline JSON are the usual cause.

### Y-15 Sharing (L; M for posts)
Open Graph tags so links look right in chats and social apps: `og:title`, `og:description`, `og:url` (the canonical), `og:image` (absolute URL, about 1200×630, under a few hundred KB), `og:type`, and `og:locale` (`sv_SE` or `en_US`). Add `twitter:card` = `summary_large_image` when there is an image.

### Y-16 Icons (L)
A favicon (SVG plus a PNG or ICO fallback) and an `apple-touch-icon`, linked from the head. Search results show the favicon; a missing one looks unfinished.

## Content

### Y-20 Headings (M)
One `<h1>` that names what the page is, close to the title. Headings in order (h2 under h1, h3 under h2), describing the section below them, not styled text standing in for headings or headings used for styling.

### Y-21 Answer first (H)
The first paragraph says what the page is and gives the main answer or fact, in the words a searcher would use. Not a slow introduction, not a slogan. This is what search snippets and AI answers quote.

### Y-22 The searcher's words (M)
The page uses the words people type for its subject, naturally, in its language: "recept med lax" rather than "kulinariska skapelser". Name the place, the thing, the problem. Never repeat a phrase to rank for it.

### Y-23 Who and when (M; H for advice and reviews)
A real person or project is visible behind the site: a name, an about page, a way to get in touch. Posts show when they were published and last changed (visible, and in JSON-LD). First-hand detail (what was built, tried, visited) beats general claims. No invented credentials or quotes.

### Y-24 Thin and duplicate pages (H at scale, else M)
No pages with nearly nothing on them in the index: empty tag and category pages, list pages with no items, app item pages with only a name. Either give them content, or `noindex` them and leave them out of the sitemap. No near-identical pages that differ only by a town or keyword.

### Y-25 Links between pages (M)
Link text says where it goes ("instruktioner för installationen", not "klicka här"). Related pages link to each other; a hub page (the project list, the blog index) links to every item, and items link back.

## Structured data

### Y-30 The right JSON-LD (M)
JSON-LD in a `<script type="application/ld+json">`, describing what is visibly on the page. Useful types for the owner's sites: `WebSite` and `Person` or `Organization` on the home page; `BlogPosting` or `Article` on posts (headline, dates, author, image); `BreadcrumbList` on nested pages; `SoftwareApplication` on app pages (name, operating system, category, the price only if real); `Place` or `TouristAttraction` with `geo` on place pages; `Event` for events. Rich results are Google's choice: before promising one, check the current list at developers.google.com/search/docs/appearance/structured-data/search-gallery.

### Y-31 Valid markup (M)
`@context` and `@type` present (entries in a `@graph` inherit the context), absolute URLs, ISO 8601 dates (`2026-12-20` or with time and zone), no placeholder text. Check with validator.schema.org or Google's Rich Results Test; both take a URL or pasted code.

### Y-32 Honest markup (H)
No ratings, reviews, prices, dates or authors that aren't on the page. No `AggregateRating` built from reviews the site collected about itself: Google ignores self-serving reviews for organisations, and some countries regulate them. Don't add `HowTo` for search (its rich result is gone) and check the gallery before adding `FAQPage` for search.

## Images and speed

### Y-40 Alt text (M)
Images that carry content have `alt` that says what's in the image, in the page's language ("Runstenen vid kyrkans södra mur"). Decorative images have `alt=""`. Not the file name, not "bild", not keywords. Images inside links: the alt says where the link goes.

### Y-41 No layout shift from images (M)
`width` and `height` on every `<img>` (or a CSS `aspect-ratio`), and space reserved for embeds, so the page doesn't jump while loading.

### Y-42 Image weight (M)
Content images under about 200 KB, the largest image under about 300 KB, sized for where they're shown (`srcset` and `sizes` when the size varies). WebP or AVIF for photos, SVG for logos and icons. Judge the format the server actually sends (`curl -sI` the image), not the file extension.

### Y-43 Loading order (M)
`loading="lazy"` on images below the first screen, never on the main image at the top, which can get `fetchpriority="high"`. Render-blocking scripts in the head are `defer`ed.

### Y-44 Core Web Vitals (L for small sites, M with real traffic)
Google's thresholds, at the 75th percentile of real visits: LCP (largest content shown) at most 2.5 s, INP (response to input) at most 200 ms, CLS (layout shift) at most 0.1. Small sites usually have no field data in PageSpeed Insights; then use the lab numbers (Lighthouse) only as hints, and fix the causes in Y-41 to Y-43 and Y-45. A tiebreaker in ranking, not a lever.

### Y-45 Caching and compression (L)
Fingerprinted assets (CSS, JS, images with a hash in the name) get `Cache-Control: public, max-age=31536000, immutable`; HTML gets a short cache or revalidation. Text is compressed (gzip or Brotli; Cloudflare does this at the edge). Server response time (TTFB) under about 0.8 s.

## Languages

### Y-50 One URL per language (H for bilingual sites)
Each language version has its own URL (`/en/...` or `en.` host). Not one URL that switches language by cookie or browser setting: a crawler sees only one version.

### Y-51 hreflang (H if present and broken)
On each version, `<link rel="alternate" hreflang="sv" href="...">` for every version, itself included, plus `hreflang="x-default"` for the fallback. Every link is returned from the other side, uses the canonical URLs (Y-12), and uses valid codes (`sv`, `en`, `en-GB`; not `se`, which is Northern Sami, and not `en-uk`).

### Y-52 No automatic language redirects (M)
Don't redirect by IP address or `Accept-Language`; Googlebot mostly crawls from the US. Offer a visible language switch and let people choose.

### Y-53 Slugs with å, ä and ö (L)
Pick one way and keep it: ASCII slugs (`/kyrkor/gamla-uppsala`, with å→a, ä→a, ö→o) are easiest to share and type; UTF-8 slugs work but are percent-encoded when copied. Never change existing slugs without 301s (Y-05).

## AI search, agents and privacy

### Y-60 Crawler policy by purpose (M)
robots.txt decides per crawler, and one company often runs several: one for search and citations, one for training, one for fetches a person asked for. Examples, to be checked against the vendor's own page before relying on them: OpenAI `OAI-SearchBot` (search), `GPTBot` (training), `ChatGPT-User` (user fetches); Anthropic `Claude-SearchBot` (search), `ClaudeBot` (training), `Claude-User` (user fetches); Google `Googlebot` (Search, including AI Overviews) and `Google-Extended` (Gemini and model training only; blocking it doesn't affect Search). Blocking a training crawler doesn't remove the site from that company's search, and blocking its search crawler does. Cloudflare's managed robots.txt and AI Crawl Control can add rules and block at the edge: compare the live robots.txt with the repo's, and the dashboard settings with the owner's intent.

### Y-61 llms.txt (L, optional)
A `/llms.txt` in Markdown listing the site's main pages can help an agent someone sends to the site. No major search or AI engine has said it uses it for ranking or citations, so never present it as an SEO fix. If added, it must answer 200 as text, and unknown URLs must still 404 (Y-04).

### Y-62 Private apps stay out (B if private data shows up in search)
Apps and screens behind a login: `X-Robots-Tag: noindex` on every response (or the meta tag on every page), no sitemap, login and password-reset pages `noindex`. robots.txt `Disallow` for these paths saves crawling but doesn't hide anything: real protection is authentication. Check that no private URL with data in it (shared links, tokens in query strings) is linked from a public page.

### Y-63 Easy to quote, nothing hidden (M)
Facts stated plainly with names, places, numbers and dates, each section starting with its point, tables for comparisons. No text hidden from people but meant for crawlers or AI (white text, `display:none` blocks, instructions to "AI assistants"): that is spam, and it erodes trust.

## Outside the site

### Y-70 Search Console and Bing (M)
The owner has verified the domain in Google Search Console (a domain property, verified by a DNS TXT record) and Bing Webmaster Tools, and submitted the sitemap in both. The agent can't log in: ask the owner for what the Pages (indexing) report says when the audit needs it. A DNS change is the owner's to make or approve.

### Y-71 IndexNow (L, optional)
IndexNow tells Bing and some other engines about changed URLs right away (Google doesn't use it). On Cloudflare, Crawler Hints can send these for the site; or a small key file plus a ping after deploy. Ask before turning on a dashboard setting.

### Y-72 Links from the owner's own places (L)
The owner's hub (nder.se), other projects, the GitHub repository's website field and profiles link to the site. New sites are found mostly through links; a link from a page that's already indexed gets a new site crawled sooner than waiting.
