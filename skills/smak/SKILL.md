---
name: smak
description: "Personal design skill for building UI that looks deliberate, not AI-generated, and for thinking through the user problem before touching pixels. Use for UI and frontend work, landing pages, web design, HTML/CSS pages, Go html/template and HTMX views, static sites, and SwiftUI views and screens. Commands: build (default, `smak <prompt>`), `redesign <path>`, `frame <idea or path>`, `note <rule>`; bare `smak` prints help. Not for backend-only work, and never assumes React or Next.js."
license: Lagom (see LICENSE in the repo root)
metadata:
  version: "0.2.0"
---

# smak

Smak is Swedish for "taste". It is one person's design skill: it makes the UI built with you look chosen rather than generated, and it makes you understand the problem before you draw anything. The taste file is the owner's own and changes often; read it, don't argue with it.

## Rules that bind even if you read nothing else

1. **Never invent facts.** No made-up numbers, stats, quotes, testimonials, customer logos, prices, dates, reviews or names. A missing fact is left out or shown as an obvious placeholder (`[pris saknas]`, `TODO: real number`) and listed in the hand-back.
2. **Precedence:** Floor gates > `references/taste.md` > Reflex defaults > your own preferences. Finish items never block.
3. **No framework assumptions.** The targets are Go `html/template` + HTMX, plain HTML/CSS, and SwiftUI. Never introduce React, Next.js, Tailwind, a bundler, or an SPA unless the project already uses them.
4. **Keep what works.** Never delete routes, handlers, form fields, `hx-*` attributes, `name`/`id` attributes, links or tests to make a design fit.
5. **Ask before you invent.** When you need copy, numbers or photos, ask once (pre-flight). If the owner says "go ahead", use clear placeholders, not plausible fiction.

## Routing

Read the text after the invocation (`/smak …` or `$smak …`). The first word chooses the command:

| Input | Command | Load |
| --- | --- | --- |
| *(nothing)* | help | nothing; print [Help](#help) |
| `redesign <path>` | redesign | [gates](references/gates.md), [slop](references/slop.md), [taste](references/taste.md), [redesign](references/redesign.md), platform file |
| `frame <idea or path>` | frame | [ux](references/ux.md), [anti-patterns](references/anti-patterns.md), platform file (for state and a11y conventions only) |
| `note <rule>` | note | [taste](references/taste.md) only |
| anything else | build | [gates](references/gates.md), [slop](references/slop.md), [taste](references/taste.md), [ux](references/ux.md), platform file |

Load [anti-patterns](references/anti-patterns.md) during build or redesign only when the work touches sign-up, consent, cookies, pricing, cancellation, notifications or forms. Load [review](references/review.md) only to brief a reviewer or to self-review. Load nothing you don't need.

**Platform file**, picked by what is in the project (ask if it is unclear or empty):

| Signal | File |
| --- | --- |
| `go.mod` plus `*.html`/`*.tmpl`/`*.gohtml` templates, or `hx-` attributes | [platforms/web-go-htmx.md](references/platforms/web-go-htmx.md) |
| Plain `.html`/`.css`, a static site generator's templates or output, no server handlers | [platforms/static.md](references/platforms/static.md) |
| `*.xcodeproj`, `Package.swift`, `*.swift` files that import SwiftUI | [platforms/swiftui.md](references/platforms/swiftui.md) |

If a project mixes them (a Go app with a static marketing page), load both.

## Start of every command

1. If `.smak/brief.md` exists in the project, read it. If `.smak/decisions.md` exists, read it: decisions there are settled unless the owner reopens them.
2. Read the project before you ask anything: existing CSS custom properties, templates, layout files, asset folders, `Assets.xcassets`, the README. Reuse the project's names, tokens and structure.
3. Note which platform file applies and say it in one line.

## build (default)

For `/smak <prompt>`.

1. **Pre-flight.** Read the project as above. Then send **one** message that asks for real material:
   - *Content:* the actual copy, or the facts to write it from (in Swedish if the UI is Swedish).
   - *Numbers:* any figure the screen will show (prices, counts, opening hours).
   - *Pictures:* photos, screenshots, an icon or logo, or "none".
   - *The one job:* what the person using this should be able to do.

   Skip the question if the prompt or `.smak/brief.md` already answers it. If the owner says "go ahead", infer what you can, list your inferences in one line, and use placeholders for every fact.
2. **Brief.** Write a short brief in the chat (8 to 12 lines): who it's for, the one primary action, the five direction lines (product, character, world, moment, signature; see [ux](references/ux.md#direction)), the screens or sections in order, which platform file applies, which taste rules matter most here, and any Reflex rule you expect to override and why. If `.smak/brief.md` exists, the brief builds on it rather than replacing it, including any direction it already has.
3. **Most important screen first.** Build only the screen or section that carries the primary action (the hero of a landing page, the main list of an app, the main view of an iOS screen) and the minimum shell around it. Walk the Floor gates on it. Then **stop** and ask for feedback. Do not build the rest yet.
4. **The rest.** After feedback, build the remaining screens and every state: empty, loading, error, success (see [ux](references/ux.md)).
5. **Gates.** Walk [gates](references/gates.md): fix every Floor failure; fix every Reflex hit or override it with a logged reason (below); answer Finish items when cheap. Scan [slop](references/slop.md) for tells and remove them; check the result against the direction so it doesn't land on the next default.
6. **Review.** If your environment can start a subagent with a fresh context, give it [review](references/review.md) plus the changed file paths, the brief and the platform file, and nothing about your intent. Act on its verdict. If you cannot start one, re-read [review](references/review.md) and review your own work against it as a stranger would, from the files, not from memory.
7. **Hand back** (see [Hand-back](#hand-back)).

## redesign

For `/smak redesign <path>`. Rebuild the look; keep the content and the wiring. Follow [redesign](references/redesign.md):

1. Take the **before inventory** of the target (content, links, form fields, `hx-*` attributes, routes and handlers, or for SwiftUI the bindings, actions and navigation) and save it to `.smak/redesign-before.md`.
2. Read the current design and name, in four lines, what it is for, what works and stays, what reads as generated (with slop IDs and the stack count), and what is broken (with gate IDs). Then write the five direction lines ([ux](references/ux.md#direction)) the new look will follow.
3. Ask once: what must stay, what feels wrong, anything new to show. Skip if the request already says.
4. Rebuild, then run steps 5 to 6 of build (gates, review).
5. Take the **after inventory**, diff it against the before inventory, and report every item lost or changed. Anything lost without the owner's approval is restored before hand-back.

## frame

For `/smak frame <idea or path>`. UX thinking only: **write no code and change no UI files.** Follow [ux](references/ux.md) § Frame. If given a path, read it first and frame the existing thing.

Write `.smak/brief.md` in the project with: who it's for, the job to be done, the direction (five lines), the core flow (numbered steps), states (empty, loading, error, success, and partial when relevant), accessibility needs, anti-patterns to avoid (with IDs from [anti-patterns](references/anti-patterns.md)), and open questions. If the file exists, update the sections that changed and keep the rest. End with the one question whose answer most changes the design.

## note

For `/smak note <rule>`. Teach the skill the owner's taste.

1. Read [taste](references/taste.md). Rewrite the rule as one short imperative line, in the file's voice.
2. If it duplicates or contradicts an existing rule, show both and ask which wins.
3. Propose the section it belongs in (Visual, Type, Colour, Copy, Motion, Performance, iOS, Never) and ask the owner to confirm or pick another. Wait for the answer.
4. Add the rule to that section with the next free `T-` ID, and append a dated line to the **Learned** log at the bottom: `- YYYY-MM-DD · T-xx · <rule>`. Never renumber or reuse IDs. A rule that replaces another marks the old one `(retired YYYY-MM-DD, see T-yy)` instead of deleting it.
5. The skill folder may be a symlink to the owner's repo: write through it, then remind the owner to commit in that repo.

## Overriding a Reflex rule

A build may skip a Reflex (`R-`) rule only with a reason tied to this project. Append to `.smak/decisions.md` in the project (create it with a `# Decisions` heading if missing):

```
## YYYY-MM-DD · Override R-xx: <rule in a few words>
- Why: <the reason, specific to this project>
- Instead: <what the build does>
- Decided by: owner | agent (pending owner review)
```

Floor (`F-`) rules cannot be overridden. A taste rule may only be overridden when the owner says so in the request; log it the same way.

## Hand-back

End every build or redesign with a short report:

- **Files** changed or created.
- **Gates:** `Floor: n fail` (must be 0) · `Reflex: n fixed, n overridden (IDs)` · `Finish: n open (IDs)`.
- **Slop removed:** IDs, if any, and the stack count before and after.
- **Review:** subagent or self, its verdict, what you changed.
- **Placeholders:** every fact or picture still missing, and where it goes.
- **Not done:** anything skipped, plus states the backend has no logic for.
- **Redesign only:** the inventory diff.

Never report a pass you did not check.

## Help

When invoked with no arguments, print exactly this and stop:

```
smak: taste for coding agents

  /smak <prompt>              build something new (asks for real content, hero first, gates, review)
  /smak redesign <path>       new look, same content, links, fields, HTMX, routes
  /smak frame <idea|path>     UX thinking only, writes .smak/brief.md
  /smak note <rule>           teach a taste rule (appends to taste.md)

Codex: use $smak instead of /smak.
Project state: .smak/brief.md, .smak/decisions.md
```
