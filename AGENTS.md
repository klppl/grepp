# AGENTS.md

Rules for any coding agent editing this repo. If you were asked to *use* smak to build or design something, follow [skills/smak/SKILL.md](skills/smak/SKILL.md) instead.

## Layout

- `skills/smak/SKILL.md`: the router. Every agent reads it on every invocation, so it stays lean.
- `skills/smak/references/`: loaded only when SKILL.md's routing table says so. `gates.md`, `slop.md`, `taste.md`, `ux.md`, `anti-patterns.md`, `redesign.md`, `review.md`, `platforms/*.md`.
- `install.sh`: symlinks the skill folder into each agent. `scripts/validate.sh`: structural checks, run in CI.
- `docs/`: for the owner, not loaded by agents.

## Rules

1. **Keep SKILL.md lean.** Budget: 250 lines (validate.sh enforces it). New detail goes into a reference file, linked from the routing table with a clear "load when".
2. **IDs are stable.** Never renumber, reuse or recycle an ID (`F-`, `R-`, `X-`, `S-`, `SW-`, `D-`, `A-`, `T-`). Projects reference them in `.smak/decisions.md`. To retire a rule, strike it through in place (`| ~~R-07~~ | retired YYYY-MM-DD: reason |`) and keep the row. New rules take the next number after the highest ever used.
3. **Prefixes belong to files.** `F-` Floor, `R-` Reflex, `X-` Finish in `gates.md`; `S-`/`SW-` in `slop.md`; `D-`/`A-` in `anti-patterns.md`; `T-` in `taste.md`. A new prefix means updating `validate.sh` too.
4. **Agent-agnostic.** No Claude-only syntax in the skill (`$ARGUMENTS`, `allowed-tools`, tool names). Features that only some agents have (subagents, screenshots) are written as "if available" with a fallback.
5. **No framework assumptions.** Targets are Go `html/template` + HTMX, static HTML/CSS and SwiftUI. Never add React, Next.js or Tailwind guidance.
6. **Write in your own words.** Ideas from other projects are credited in `CREDITS.md`; never paste their text.
7. **taste.md is the owner's.** Only change it when asked, and log additions in its Learned section with the date.
8. **Run `scripts/validate.sh`** before you finish. It must pass.
9. **Update `CHANGELOG.md`** under `## Unreleased` for every change to `skills/`. Bump the version in `SKILL.md` metadata, `.claude-plugin/plugin.json` and `marketplace.json` together when releasing.
10. **Keep install.sh portable:** bash 3.2 (macOS default) and Linux. No associative arrays, `mapfile`, `${var,,}` or GNU-only flags. Run `./install.sh --dry-run` after editing it.
11. No em dashes in skill text; keep the voice short and plain.
