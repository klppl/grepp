# UX thinking

Short on purpose. Read before any build and for every `frame`. The aim is to understand the problem well enough that the design follows from it.

## Principles

1. **Problem before solution.** Name who it's for and what they're trying to get done before choosing a layout. If you can't say the job in one sentence ("see whether I need a jacket"), you're not ready to design.
2. **One primary action per screen.** Decide what the screen is for. One action is visibly the main one; the rest are quieter or elsewhere.
3. **Design every state.** Empty (first use, no results, cleared), loading, error (network, validation, server, not allowed), success, and partial (some data missing, offline with a stale copy). The happy path is one state of five.
4. **Progressive disclosure.** Show what most people need; put the rest one step away (`<details>`, a secondary screen, "Fler alternativ"). Never hide what someone needs to make a decision, like price or consequences.
5. **Forgiveness.** Undo beats "Are you sure?". Make actions reversible, keep drafts, never wipe a form on error. Confirm only what can't be undone, and say exactly what will be lost.
6. **Honest defaults.** Defaults favour the user: consent unchecked, the cheapest suitable option, notifications off until asked. Nothing is added without a deliberate choice.

Plus the conditions people actually use things in: a slow connection, a small screen in sunlight, one hand, large text, a screen reader, a stressful moment, a second language.

## Direction

Five short lines written before any visual choice, so the look follows from the product and not from what is common. Derive them from what the product does and who uses it, never from trends.

- **Product:** what it does and for whom, in one plain sentence.
- **Character:** two or three concrete words, like "lugn, exakt, lite varm" or "snabb, teknisk, lekfull". Not allowed: clean, modern, sleek, minimal, premium, elegant. They describe every template.
- **World:** the place or material the product belongs to. A recipe app lives near a kitchen bench and paper; a server monitor near instruments at night; a booking page for a ferry near the sea and timetables. The world tints the neutrals and supplies the accent, inside the taste rules (one accent, T-08).
- **Moment:** the one place on the main screen that gets the most colour, material or detail, taken from what the product shows: the forecast itself, the dish, the chart that matters. Everything else stays quiet (T-01).
- **Signature:** one small detail only this product would have, used the same way everywhere. A tide line under a ferry time, a ruled-paper margin in a notes app. One, not five.

A real brand (a logo, a colour, a typeface) is kept and the direction built around it, unless it is itself slop (a purple gradient, sparkles, glow) and the owner agrees to drop it.

Then check it: if the five lines would fit a competitor with the name swapped, they are too generic; sharpen them before building.

## Frame

What `/smak frame` writes to `.smak/brief.md`. Keep each section short; a whole brief fits on one screen.

```markdown
# <Name>

Updated: YYYY-MM-DD

## Who
<the person, their situation, what they already know. One or two lines.>

## Job
When <situation>, I want to <motivation>, so I can <outcome>.

## Direction
- Product: <one sentence>
- Character: <two or three concrete words>
- World: <place or material>
- Moment: <where the main screen gets rich>
- Signature: <one detail>

## Primary action
<the one thing the main screen exists for>

## Core flow
1. <entry point: where they come from>
2. <step>
3. <done: how they know it worked>

## States
- Empty: <what they see the first time / with no results, and the one action that fixes it>
- Loading: <what shows, and after how long>
- Error: <each likely failure and the message, in the UI's language>
- Success: <the confirmation>
- Partial/offline: <if relevant>

## Accessibility
<needs specific to this: screen reader order, large text, keyboard-only flow, colour use, motion, reading level>

## Avoid
<anti-pattern IDs from anti-patterns.md, and slop IDs if visual direction is already known, each with one line on why it's tempting here>

## Content needed
<the real copy, numbers and pictures the build will need from the owner>

## Open questions
- <one question per line; the most decisive first>
```

## Questions to ask yourself while framing

- What is the person doing right before and right after this?
- What would make them give up?
- What does "done" look like to them, not to the system?
- What is the smallest version that does the job?
- What happens on a second visit, with real data, after a year?
- Which state will be seen most often? (Often it's empty or error, not success.)

## Copy

- Say what happens, in the UI's language, as a person would. "Sparat" beats "Dina ändringar har sparats framgångsrikt".
- Error messages say what went wrong and what to do, never just "Något gick fel" (slop S-37): "Mejladressen saknar @. Kolla den och försök igen."
- Empty states say what goes here and offer the action that fills it, in the product's own words (slop S-38).
- Never blame the user, never joke in an error.
