# Redesign

`/smak redesign <path>` changes how something looks and is arranged. It does not change what it says or what it does. The old design is evidence, not a template: keep its content and wiring, not its look.

## What stays

- **Content:** every heading, paragraph, label, price, date, name and quote. Words may be tightened only where a gate or a taste rule requires it (slop S-18, taste T-12), and every changed line is listed before/after in the hand-back. Legal text, terms and consent wording are never reworded.
- **Links:** every `href`, in the same order of importance.
- **Forms:** every `<form>` with its `action`, `method` and `enctype`; every field with its `name`, `type`, `required`, `value` and `autocomplete`; hidden fields, including CSRF tokens.
- **HTMX:** every `hx-*` attribute and the element ids and classes they target (`hx-target`, `hx-swap-oob`, `hx-select`, `hx-indicator`, `hx-include`), plus `id`s used by out-of-band swaps.
- **Go templates:** every `{{template}}`, `{{block}}`, `{{define}}`, `{{range}}`, `{{if}}` and every field or method they reference; template file names that handlers execute by name.
- **Routes and handlers:** no route removed, renamed or changed in method. Don't touch handler logic unless the owner asks.
- **Scripts and hooks:** `<script>` tags, `data-*` attributes and selectors that scripts or tests read.
- **SwiftUI:** every `@State`, `@Binding`, `@Observable`/`@Environment` dependency, button action, `NavigationLink` destination, `.task`/`.onAppear` call and accessibility identifier used by tests.

A brand the project chose (a logo, a named colour, a font file it ships) stays unless the owner says otherwise. A framework default (Bootstrap blue, Tailwind indigo) is not a brand.

## Inventory

Before touching anything, write `.smak/redesign-before.md` in the project. One section per kind, one item per line, in document order, so a plain text diff works:

```markdown
# Inventory: <path> (before)

## Headings
- h1: Väder i Göteborg
## Links
- /idag · "Idag"
## Forms
- POST /search · fields: q (search, required)
## HTMX
- form#search · hx-post=/search hx-target=#results hx-swap=innerHTML
## Templates
- layout.html → {{block "content"}} · fields: .City .Forecast
## Routes touched
- GET /, POST /search
## Scripts and hooks
- data-testid=forecast-list
```

Use whatever tools exist to build it reliably (`grep -o 'hx-[a-z-]*="[^"]*"'`, `grep -o 'name="[^"]*"'`, reading the router). If unsure whether something is wiring, treat it as wiring.

After the rebuild, write `.smak/redesign-after.md` the same way and diff the two. In the hand-back, list:

- **Lost:** in before, not in after. Each one is restored before hand-back unless the owner has approved the loss.
- **Changed:** same item, different value (a renamed field, a moved target).
- **Added:** new items, each with a reason.

## Depth

The default is a full redesign: new system (colour, type, spacing) and new composition. If the request says *keep the layout*, *restyle* or *only the colours*, change only the system. If it says *polish* or *fix what looks generated*, change only what a gate or slop ID names. Say which depth you're running in one line.

## Process notes

- In a git project, ask the owner to start from a clean tree so the redesign is one readable diff. Never commit or stash for them.
- Edit markup where it lives (the template or view that owns it). Don't split or rename template files that handlers load by name.
- A state the backend has no logic for (an error the handler never returns) is listed in the hand-back, not faked in the template.
