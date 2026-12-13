# Platform: Static sites and landing pages

Plain HTML and CSS, either written by hand or produced by the owner's Go static site generator (templates plus Markdown content, built to an output folder). No framework, no bundler, minimal or no JavaScript.

## Before you build

- If there is a generator, **edit the templates and content sources, never the generated output.** Find the template folder, the content folder, the output folder (often `public/`, `dist/` or `docs/`) and the build command. Rebuild after changes and check the output.
- Find the existing stylesheet and any tokens in `:root`. One stylesheet for the whole site is the default.
- Note what the page has to show (the content the owner gave) before deciding on sections. A landing page has as many sections as it has things to say, not a template's count.

## Defaults

- **Document:** `<!doctype html>`, `<html lang="sv">` (or the content's language), `<meta charset="utf-8">`, `<meta name="viewport" content="width=device-width, initial-scale=1">`, a real `<title>` and `<meta name="description">`, `<meta name="color-scheme" content="light dark">`.
- **CSS:** tokens in `:root` (colours, the type scale, the spacing scale, one radius), dark mode through `@media (prefers-color-scheme: dark)` overriding the colour tokens only. Use `light-dark()` if the project already does. Logical properties (`margin-inline`, `padding-block`). A capped, centred container with growing gutters (R-17). Fluid type with `clamp()` only for display sizes.
- **Layout:** CSS grid and flexbox; `minmax(0, 1fr)` in grids that hold images or long words; `overflow-wrap: anywhere` on headings that may carry long Swedish compound words.
- **Images:** `<img>` with `width`, `height`, `alt`, `loading="lazy"` below the fold, `srcset`/`sizes` for photos, AVIF or WebP with a fallback via `<picture>` when it's worth it. SVG inline for icons so they take `currentColor`.
- **Interactive without JS:** `<details>`/`<summary>` for disclosure, `<dialog>` with a `<form method="dialog">`, anchor links with `scroll-margin-top` for in-page nav, `:target` and `:has()` for simple toggles. Popover API (`popover`, `popovertarget`) for menus where supported, with the menu still reachable without it.
- **Forms on a static site** post to a real endpoint (a form service the owner uses, or a Go handler). Never a form that posts nowhere; if there's no endpoint yet, say so in the hand-back and use a `mailto:` link or leave it out.
- **Head extras:** favicon (SVG plus a 180px PNG for Apple), Open Graph tags with a real image if one exists, `theme-color` for both schemes (X-05). No analytics or third-party scripts unless the owner asks (T-17).
- **Performance:** inline nothing large; preload nothing unless measured; no web fonts by default (T-06). Target the first view well under 100 KB excluding photos (R-12).

## Gotchas

- Generated output committed to the repo gets overwritten on the next build; changes there are lost.
- Relative asset paths break on nested pages; use root-relative paths (`/css/site.css`) or the generator's base URL helper.
- Markdown content produces its own HTML (headings, tables, code): style the elements, not only the classes you wrote.
- A `position: sticky` header eats anchor targets; set `scroll-margin-top`.
- `100vh` on mobile hides content under browser chrome; use `100dvh` or avoid full-height heroes.
- Dark mode images: give logos and diagrams a dark variant (`<picture>` with a `prefers-color-scheme` source) or a transparent background that works on both.

## How the gates apply

- F-10, F-11: render at 320px if you can; otherwise look for fixed widths, `100vw`, wide tables and long unbreakable strings.
- F-13: everything is HTML first, so this should pass without effort. Any JS is decoration on top.
- R-12: check the total size of HTML, CSS and any JS; list it in the hand-back.
- Landing pages: the primary action is visible in the first viewport at 1280×800 and at 375×667 (R-01).
