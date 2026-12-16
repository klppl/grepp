# Customizing smak

Everything is Markdown. Edit, run `scripts/validate.sh`, add a line to `CHANGELOG.md`, commit. Because the install uses symlinks, every agent sees the change straight away (restart the agent session).

## ID rules (all files)

- IDs are never renumbered, reused or recycled. A project's `.smak/decisions.md` may point at them.
- A new rule takes the next number after the highest ever used in that prefix, including retired ones.
- To retire a rule, keep it in place and strike it through: `| ~~R-07~~ | retired 2027-03-01: replaced by T-30 |`, `### ~~S-12~~ Glows (retired …)`, or for taste `- **T-04** … (retired 2027-03-01, see T-31)`.
- Prefixes: `F-` Floor, `R-` Reflex, `X-` Finish (gates.md) · `S-` web, `SW-` SwiftUI (slop.md) · `D-` dark patterns, `A-` accessibility (anti-patterns.md) · `T-` taste.md.

## Add a taste rule

Easiest: `/smak note <rule>` in any agent. By hand:

1. Open `skills/smak/references/taste.md`.
2. Add `- **T-NN** <short imperative rule>` under the right section.
3. Append `- YYYY-MM-DD · T-NN · <rule>` to **Learned**.

Keep rules short and concrete ("Buttons never carry icons", not "Keep buttons clean"). If a rule needs an example, add one in parentheses. New sections are fine; add the name to the list in SKILL.md's `note` step.

## Add a slop tell

In `slop.md`, add under the right heading:

```markdown
### S-26 Short name
- **Looks like:** what you'd see in the code or on screen.
- **Why it's bad:** one line.
- **Instead:** what to do.
```

If it's something you never want, also reference it from taste.md's **Never** section.

## Add or change a gate

Pick the tier honestly:

- **Floor** if shipping without it would be broken, inaccessible or dishonest. Floor can't be overridden, so keep it small.
- **Reflex** if it's a good default with legitimate exceptions.
- **Finish** if it's polish.

Add a row to the right table in `gates.md` with the next ID. Floor rows also need a "How to check" column. If the rule is platform-specific, put it in that platform's Floor table and mention it in the platform file's "How the gates apply".

Moving a rule between tiers keeps its old ID retired and gives it a new one in the new tier (`R-07` retired, `F-21` added), so old decisions stay readable.

## Add a platform

1. Create `skills/smak/references/platforms/<name>.md` with four sections: **Before you build**, **Defaults**, **Gotchas**, **How the gates apply**. Copy the shape of an existing one.
2. Add a row to the platform table in SKILL.md (the signal that detects it, and the link).
3. Add platform-specific Floor rows to `gates.md` if needed, and a slop section if it has its own tells.
4. Add a smoke test to `docs/SMOKE-TESTS.md`.

## Add a command

The v1 commands are build, redesign, frame and note. Planned candidates are steer commands (`bolder`, `quieter`), `audit`, and lint scripts.

1. Put the command's detail in a new reference file (`references/<command>.md`), not in SKILL.md.
2. In SKILL.md, add one row to the routing table (input → command → what to load) and a short section of 5 to 10 lines that points at the reference.
3. Add it to the help block in SKILL.md, the commands table in README and a section in HOW-TO-USE.
4. Keep SKILL.md under its 250-line budget. If it grows past that, move detail out.
5. Add a smoke test.

Deterministic lint scripts would go in `skills/smak/scripts/`, called "if available" from SKILL.md so agents without a shell still work.

## Versioning

Semver-ish:

- **Patch** (0.1.x): wording, new taste rules, new slop tells, fixes.
- **Minor** (0.x.0): new gates, a new platform, a new command, changed flow.
- **Major**: removed commands, or changes that make old `.smak/` files mean something different.

Record changes under `## Unreleased` in `CHANGELOG.md` as you go. To release, rename it to the version and date, and bump `metadata.version` in `skills/smak/SKILL.md`. The repo version in `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` moves when any skill is released. Tag it `vX.Y.Z` if you want.
