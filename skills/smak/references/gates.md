# Gates

Three tiers. Each rule has a stable ID. IDs are never renumbered or reused; a retired rule stays in its table, struck through and marked `retired`.

- **Floor (`F-`)**: never ship without it. Cannot be overridden, not even by taste.md.
- **Reflex (`R-`)**: a sensible default. Override only with a project-specific reason logged in `.smak/decisions.md` (format in SKILL.md).
- **Finish (`X-`)**: craft detail. Do it when it's cheap, list what's left in the hand-back, never block on it.

Precedence: Floor > taste.md > Reflex > your own preferences.

How to check: open the actual files. On the web, test at 320px and 1280px wide, keyboard only, and with `prefers-reduced-motion` and dark mode on when you can render; otherwise reason from the CSS and say you didn't render. On iOS, use previews at the largest accessibility text size and in dark mode.

## Floor

### All platforms

| ID | Rule | How to check |
| --- | --- | --- |
| F-01 | No invented facts: no made-up numbers, stats, quotes, testimonials, reviews, logos, prices, dates or names, and no unbacked trust claims (certifications like SOC 2 or ISO 27001, "bank-grade security", uptime figures). Missing facts are placeholders, listed in the hand-back. | Every concrete claim traces to the owner, the project, or a placeholder. |
| F-02 | Text contrast meets WCAG AA: 4.5:1 for body text, 3:1 for large text (24px, or 18.66px bold) and for UI component boundaries and focus indicators. In both light and dark mode. | Compute the ratio for each text/background pair from the tokens. |
| F-03 | Every interactive element is reachable and usable by keyboard (web) or VoiceOver/Switch Control (iOS), in a logical order. | Tab through; on iOS, check element order and actions. |
| F-04 | Focus is always visible: a clear `:focus-visible` style on every interactive element, never `outline: none` without a replacement. | Grep for `outline: none` / `outline: 0`; tab through. |
| F-05 | Motion respects reduced-motion: every animation and transition beyond a quick colour fade has a `prefers-reduced-motion: reduce` fallback (web) or checks `accessibilityReduceMotion` (iOS). | Grep each `animation`, `transition`, `withAnimation`. |
| F-06 | Every meaningful image has alt text (or `accessibilityLabel`); decorative images have `alt=""` (or `.accessibilityHidden(true)`). Icon-only buttons have an accessible name. | Grep `<img`, `<svg`, `Image(`, icon buttons. |
| F-07 | Forms work: every input has a visible `<label>` (placeholders are not labels), the right `type` and `autocomplete`, errors are shown next to the field in text (not colour alone), and submitting actually reaches a handler. | Submit each form with valid and invalid data, or trace action → route → handler. |
| F-08 | Colour is never the only carrier of meaning (status, errors, required fields, links in body text). | Look for colour-only states. |
| F-09 | Copy is truthful and the primary action says what it does. No dark patterns from [anti-patterns](anti-patterns.md) rated Critical or High. | Read every button and consent text. |

### Web

| ID | Rule | How to check |
| --- | --- | --- |
| F-10 | Works at 320px wide: no horizontal scroll, no clipped text, no overlapping controls. | Render at 320px or audit fixed widths, `100vw`, long words, tables. |
| F-11 | Text can zoom to 200% without loss (no `user-scalable=no`, no `maximum-scale=1`, no fixed px heights on text containers). | Check the viewport meta and fixed heights. |
| F-12 | HTMX requests work: every `hx-get`/`hx-post`/… targets a route that exists, `hx-target`/`hx-swap` point at real elements, the response fragment matches what is swapped, and an error response shows something to the user. | Trace each `hx-*` to its handler and template. |
| F-13 | Core content and the primary action work without JavaScript (progressive enhancement): links are `<a href>`, forms have `action` and `method`. | Read the markup with scripts ignored. |
| F-14 | Semantic structure: one `<h1>`, headings in order, landmarks (`header`, `nav`, `main`, `footer`), buttons are `<button>`, links are `<a>`, `lang` is set on `<html>` (`sv` for Swedish UI). | Read the markup. |
| F-15 | Pointer targets are at least 24×24 CSS px with spacing (WCAG 2.2 AA), 44px for primary touch actions. | Check button and link padding. |

### iOS

| ID | Rule | How to check |
| --- | --- | --- |
| F-16 | Dynamic Type works up to the largest accessibility size (AX5): text style fonts only, no truncation that hides meaning, layouts switch to vertical when they run out of room. | Preview at `.accessibility5`. |
| F-17 | Every control and meaningful image has a VoiceOver label; grouped content reads as one element where that helps (`.accessibilityElement(children: .combine)`). | Read the accessibility tree in previews or Accessibility Inspector. |
| F-18 | Tap targets are at least 44×44pt. | Check frames and `.contentShape`. |
| F-19 | Safe areas respected: no content under the notch, Dynamic Island or home indicator; backgrounds may extend, content may not. | Preview on a device with a notch and in landscape. |
| F-20 | Dark mode works: semantic colours or asset colours with dark variants, no hardcoded light-only colours. | Preview in dark mode. |

## Reflex

Defaults that machines get wrong in a predictable way. Override with a reason in `.smak/decisions.md`.

| ID | Rule |
| --- | --- |
| R-01 | One primary action per screen, visibly stronger than everything else. |
| R-02 | One accent colour. Everything else is neutrals tinted slightly towards it. |
| R-03 | Body text at least 16px (web) or `.body` (iOS); line length 45 to 75 characters; line height 1.4 to 1.6 for body. |
| R-04 | At most two font families. No web font import without a stated reason (system stacks are the default). |
| R-05 | A spacing scale (for example 4, 8, 12, 16, 24, 32, 48, 64) declared once as custom properties and used everywhere. No one-off values. |
| R-06 | Colours and type sizes come from tokens declared once (`:root` custom properties, or an asset catalog / a `Color` extension on iOS). No literal colours past the token block. |
| R-07 | Left-aligned text by default. Centre only short, isolated items (a single headline, an empty state). |
| R-08 | Light and dark mode both designed, via `prefers-color-scheme` and `color-scheme` (web) or semantic colours (iOS). |
| R-09 | Every list, table and feed has designed empty, loading and error states. |
| R-10 | Prefer undo over confirmation dialogs for reversible actions; confirm only what can't be undone. |
| R-11 | No JavaScript where HTML, CSS or HTMX can do the job. Any script is small, deferred and optional. |
| R-12 | Page weight: the first view of a static page under about 100 KB transferred excluding photos; photos sized and compressed (`srcset`, `loading="lazy"` below the fold, width and height set). |
| R-13 | Animate only `transform` and `opacity`, never `transition: all`. Durations 150 to 250ms for UI feedback. |
| R-14 | Radius and shadow are used for meaning (a raised surface, a control), not on every box. One radius per nesting level. |
| R-15 | Native controls first: `<select>`, `<details>`, `<dialog>`, `<input type="date">` on the web; `List`, `Form`, `NavigationStack`, `Toggle`, `Picker` on iOS. Restyle lightly rather than rebuild. |
| R-16 | Copy is short and plain, in the UI's language. Buttons are verbs that say what happens ("Spara", "Skicka", not "OK" or "Submit"). |
| R-17 | Content width is capped (around 65ch for prose, around 1100 to 1200px for layouts) and the gutters grow on wide screens. |
| R-18 | Icons from one family: inline SVG on the web, SF Symbols on iOS. Never emoji as icons. |

## Finish

Craft details. Nice when done, never blocking.

| ID | Rule |
| --- | --- |
| X-01 | `text-wrap: balance` on headings and `text-wrap: pretty` on short paragraphs. |
| X-02 | Tabular numbers (`font-variant-numeric: tabular-nums`, `.monospacedDigit()`) where numbers line up or update. |
| X-03 | Real typographic characters: `–` for ranges, `’` for apostrophes, non-breaking space between number and unit (`8 °C`, `120 kr`). |
| X-04 | Hover, active, focus, disabled and loading states styled for every control. |
| X-05 | `<meta name="theme-color">` for both colour schemes, a favicon that works on dark tabs. |
| X-06 | Optical alignment: icons sit on the text baseline, hanging punctuation where quotes start a line. |
| X-07 | Skeletons or a quiet `hx-indicator` instead of a spinner for loads over ~300ms; nothing for loads under it. |
| X-08 | Print stylesheet for content pages (hide nav, show link URLs). |
| X-09 | iOS: `.sensoryFeedback` on meaningful state changes, `.contentTransition(.numericText())` on changing numbers, symbol effects used sparingly. |
| X-10 | Scrollbar, selection and caret colours follow the accent (`accent-color`, `::selection`). |
| X-11 | Lists and grids keep their rhythm with real data lengths: test the longest name, the empty description, three-digit numbers. |
