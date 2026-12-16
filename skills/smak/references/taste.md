# Taste

The owner's own design taste. This file wins over Reflex defaults and loses only to Floor gates. Each rule has a stable `T-` ID; never renumber or reuse one. A replaced rule is marked `(retired YYYY-MM-DD, see T-yy)` rather than deleted.

Add rules with `/smak note <rule>`, or edit this file by hand (see docs/CUSTOMIZING.md). New rules go in their section and get a dated line in **Learned** at the bottom.

## Visual

- **T-01** Scandinavian minimalism: calm, functional, nothing decorative that doesn't do a job.
- **T-02** Generous whitespace. When in doubt, add space and remove an element.
- **T-03** Hierarchy comes from size, weight and space, not from boxes, borders and shadows.
- **T-04** Few surfaces: the page background and at most one raised level.

## Type

- **T-05** Typography does the work. A good type scale beats any decoration.
- **T-06** System font stacks are fine and preferred: `system-ui, -apple-system, "Segoe UI", Roboto, sans-serif` for text, `ui-monospace, "SF Mono", Menlo, monospace` for code. No font imports without a stated reason.
- **T-07** Few sizes, clearly different (for example 14, 16, 20, 28, 40). Weight 400 for body, 600 for emphasis; avoid 300 and 800+.

## Colour

- **T-08** One accent colour, used sparingly: the primary action, links, focus. Everything else is ink, paper and greys tinted slightly towards the accent.
- **T-09** Dark mode is always supported and designed, not just inverted. Dark surfaces are dark grey, not pure black (except true-black OLED surfaces on iOS, if chosen).

## Copy

- **T-10** UI copy is often Swedish. Write it like a person talks: natural, conversational, short. "8 grader och molnigt", not "Aktuell temperatur: 8°C, molnigt väder".
- **T-11** No anglicisms when a Swedish word exists ("logga in", not "sign in"; "inställningar", not "settings"; "ladda upp", not "uppladda").
- **T-12** No marketing-speak, no hype, no AI phrasing ("sömlös", "kraftfull", "upplev", "lyft", "revolutionera", "i en värld där…").
- **T-13** Sentence case for headings and buttons, in every language.

## Motion

- **T-14** Little motion. Transitions confirm state changes; nothing moves just to be noticed.
- **T-15** No scroll-triggered reveal animations, parallax or auto-playing carousels.

## Performance

- **T-16** Small, fast pages. No JavaScript where HTML+CSS or HTMX can do the job.
- **T-17** No third-party scripts, trackers or embeds without a reason the owner gave.

## iOS

- **T-18** Native first: system components, SF Symbols, system fonts, standard navigation. The app should feel like it shipped with iOS.
- **T-19** Grouped lists and system backgrounds over custom cards.

## Never

- **T-20** Never invent content to fill space; leave the space empty or ask.
- **T-21** Never a purple gradient, glassmorphism, glow or emoji icon (see slop S-10, S-11, S-12, S-19).
- **T-22** Never a cookie banner, newsletter popup or chat bubble unless the owner asks for one.

## Learned

Dated log of rules added with `/smak note`. Newest last. Format: `- YYYY-MM-DD · T-xx · rule`.

- 2026-12-13 · T-01 to T-22 · Seeded.
