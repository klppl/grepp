# Anti-patterns

Patterns that harm the people using the product. Each has a stable ID and a severity. Critical and High fail Floor gate F-09; Medium and Low are Reflex-level (fix, or log why not in `.smak/decisions.md`).

Severity:
- **Critical**: direct harm or deception; likely illegal in the EU (GDPR, ePrivacy, the Consumer Rights Directive, the Digital Services Act).
- **High**: breaks trust or locks people out.
- **Medium**: friction or confusion that wears trust down.
- **Low**: annoying, signals carelessness.

## Dark patterns

| ID | Name | Severity | Looks like | Instead |
| --- | --- | --- | --- | --- |
| D-01 | Confirmshaming | High | "Nej tack, jag gillar att betala fullpris" as the decline link. | Neutral decline: "Nej tack". |
| D-02 | Roach motel | Critical | One click to subscribe, a phone call to cancel. | Leaving takes no more steps than joining, in the same place. |
| D-03 | Forced continuity | Critical | A free trial that silently becomes paid. | Say the date and price upfront, remind before charging, cancel in one step. |
| D-04 | Pre-checked consent | Critical | Marketing or data-sharing boxes ticked by default. | Unchecked; one purpose per checkbox. |
| D-05 | Cookie wall | Critical | Content blocked until tracking is accepted; "Accept" big, "Reject" hidden. | Reject as easy as accept, same size and level. Better: no tracking, no banner. |
| D-06 | Hidden costs | Critical | Fees or shipping first shown at the last step. | Total price shown before personal details are asked for. |
| D-07 | Fake urgency | High | Countdown timers that reset, "Only 2 left!" that isn't true. | Real deadlines and real stock only. |
| D-08 | Fake social proof | Critical | "15 people are looking at this", invented reviews. | Real data or nothing (F-01). |
| D-09 | Visual misdirection | High | The option the business wants is bright; the one the user wants is grey text. | Equal weight for equal choices. |
| D-10 | Trick wording | High | Double negatives: "Avmarkera för att inte få våra utskick". | Plain positive wording: "Skicka mig nyhetsbrev". |
| D-11 | Sneak into basket | Critical | Insurance or add-ons added automatically. | Nothing is added without a deliberate action. |
| D-12 | Nagging | Medium | Repeated prompts to enable notifications, rate the app or sign up. | Ask once, at a moment it makes sense, and remember the answer. |
| D-13 | Forced account | Medium | Registration needed to do something that doesn't need it (reading, a one-off purchase). | Guest path; offer an account afterwards. |
| D-14 | Infinite scroll with no end | Medium | A feed with no stopping point and no way to reach the footer. | Pagination or "Visa fler", and a reachable footer. |
| D-15 | Disguised ads | High | Sponsored content styled exactly like content. | Clearly labelled, visually distinct. |

## Accessibility failures

| ID | Name | Severity | Looks like | Instead |
| --- | --- | --- | --- | --- |
| A-01 | Placeholder as label | High | The field's only label is placeholder text that disappears on typing. | Visible `<label>`; placeholder only for an example format. |
| A-02 | Focus removed | Critical | `outline: none` with no replacement. | Visible `:focus-visible` style (F-04). |
| A-03 | Div as button | High | `<div onclick>` or `<span>` with a click handler. | `<button>` or `<a href>`. |
| A-04 | Low contrast | High | Light grey body text, text on photos without a scrim. | AA contrast (F-02). |
| A-05 | Colour-only meaning | High | Red border as the only error signal; green/red status dots. | Text and an icon as well as colour (F-08). |
| A-06 | Missing alt or label | High | Images without `alt`; icon buttons with no name. | F-06. |
| A-07 | Motion with no off switch | Medium | Parallax, auto-play carousels, large animated transitions. | Respect reduced motion (F-05); pause controls on anything that moves over 5 seconds. |
| A-08 | Tiny targets | Medium | 16px icon links packed together. | F-15 / F-18. |
| A-09 | Zoom disabled | High | `maximum-scale=1` or `user-scalable=no`. | Allow zoom (F-11). |
| A-10 | Unannounced updates | Medium | HTMX or JS changes content with no notice to screen readers; errors appear silently. | `aria-live="polite"` region for status, move focus to errors or new content when it matters. |
| A-11 | Timeouts with no warning | High | A session or form that expires and loses input. | Warn and allow extending; save drafts. |
| A-12 | Wrong language | Medium | Swedish content on a page with `lang="en"`, so screen readers mispronounce everything. | Correct `lang` on `<html>` and on any foreign-language passage. |
| A-13 | Fixed text size (iOS) | High | Hardcoded font sizes, truncated labels at large text. | Dynamic Type (F-16). |
| A-14 | Keyboard trap | Critical | A modal or widget you can tab into but not out of. | `<dialog>` with Escape, focus returned to the trigger on close. |
