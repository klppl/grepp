# How to use smak

Invoke with `/smak` in Claude Code and Antigravity, or `$smak` in Codex. Agents may also load it on their own when you ask for UI work. Say "use smak" if one doesn't.

Every command starts the same way: it reads `.smak/brief.md` and `.smak/decisions.md` in the project if they exist, reads the project's own templates and CSS, and picks a platform file (Go + HTMX, static, or SwiftUI).

## `/smak <prompt>`: build

```
/smak a settings page for the stugan app: notification times and the default cabin
```

What happens:

1. **Pre-flight.** One message asking for the real copy, numbers, pictures and the one job of the screen. Answer what you can, or say "go ahead". Missing facts become visible placeholders like `[pris saknas]`, never plausible inventions.
2. **Brief.** 5 to 8 lines in the chat: who, primary action, screens in order, platform, the taste rules that matter, any Reflex rule it expects to override.
3. **Main screen first**, then it **stops** and waits for your feedback.
4. **The rest**, including empty, loading, error and success states.
5. **Gates.** Floor must pass; Reflex is fixed or overridden with a logged reason; Finish is done when cheap.
6. **Review.** A subagent with fresh context reviews it against `review.md` if the agent supports subagents (Claude Code does); otherwise the agent self-reviews from the files.
7. **Hand-back:** files, gate counts with IDs, slop removed, review verdict, placeholders, what wasn't done.

Files it may create in your project: `.smak/decisions.md` (when a Reflex rule is overridden).

## `/smak redesign <path>`: new look, same wiring

```
/smak redesign templates/index.html
/smak redesign Sources/Stugan/Views/BookingView.swift keep the layout
```

1. Writes `.smak/redesign-before.md`: headings, links, forms and fields, `hx-*` attributes, template blocks, routes, test hooks (for SwiftUI: bindings, actions, navigation).
2. Gives a four-line read: what it's for, what works, what looks generated (slop IDs), what's broken (gate IDs).
3. Asks once what must stay and what feels wrong.
4. Rebuilds, runs the gates and the review.
5. Writes `.smak/redesign-after.md`, diffs the two, and reports **Lost / Changed / Added**. Anything lost without your approval is restored.

Depth: full by default. Say *keep the layout* or *restyle* for colours and type only; say *polish* to fix only what a gate or slop ID names.

Tip: commit before a redesign so the result is one diff you can read or revert.

## `/smak frame <idea or path>`: think first

```
/smak frame a way for guests to report a problem with the cabin
/smak frame templates/checkout.html
```

No code, no UI edits. Writes `.smak/brief.md` with: Who, Job, Primary action, Core flow, States, Accessibility, Avoid (anti-pattern IDs), Content needed, Open questions. Ends with the single most decisive question. A later `/smak` build reads this brief automatically.

## `/smak note <rule>`: teach it your taste

```
/smak note knappar ska aldrig ha ikoner
```

It rewrites the rule as one short line, checks for duplicates or conflicts, proposes a section and **asks you to confirm it**, then adds it with the next `T-` ID and logs it in **Learned** with today's date.

The file it edits is `skills/smak/references/taste.md` in this repo, through the install symlink. Commit and push afterwards so your other machines get it. (With the plugin install, the skill lives in Claude Code's plugin cache, so notes there won't reach the repo: use the symlink install if you want notes.)

## `/smak`: help

Prints the command list.

## Overriding a Reflex rule

Reflex rules (`R-01` … in `gates.md`) are defaults. To skip one in a project, say so in the prompt ("centre the hero, it's just a photo and a name") or let the agent propose it in the brief. Either way it is logged in the project's `.smak/decisions.md`:

```
## 2026-12-13 · Override R-07: left-aligned text
- Why: the page is a single photo with the cabin's name; centring is the composition.
- Instead: centred name and button over the photo, left-aligned body text below.
- Decided by: owner
```

Later builds read the file and respect the decision. Delete an entry to reopen it.

- **Floor rules (`F-`) can't be overridden.** If you really disagree with one, change `gates.md` (see CUSTOMIZING).
- **Taste rules (`T-`)** can be overridden for one project only when you say so; they're logged the same way.

## Files in your project

| File | Written by | Purpose |
| --- | --- | --- |
| `.smak/brief.md` | `frame` (and updated by later frames) | The problem: who, job, flow, states |
| `.smak/decisions.md` | build, redesign | Overrides and decisions, dated |
| `.smak/redesign-before.md`, `-after.md` | redesign | Inventories for the lost-wiring diff |

Commit `.smak/brief.md` and `.smak/decisions.md`; they're useful history. The redesign inventories can be deleted once you're happy.
