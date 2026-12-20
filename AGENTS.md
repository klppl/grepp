# AGENTS.md

Rules for any coding agent editing this repo. If you were asked to *use* a skill (to build, design or ship something), follow that skill's `skills/<name>/SKILL.md` instead.

## Layout

- `skills/<name>/SKILL.md`: one folder per skill; the folder name is the command. Today: `smak` (design), `snickra` (Go and Swift craft), `rensa` (code cleanup), `felsok` (debugging), `bevis` (proof before done), `titta` (browser checks), `lansera` (Apple releases), `synas` (SEO) and `ship-it` (ship every worktree and branch straight to main, then clean up).
- `skills/<name>/references/`: optional, loaded only when that skill's SKILL.md says so.
- `install.sh`: symlinks every skill folder into each agent. `scripts/validate.sh`: structural checks for every skill, run in CI.
- `docs/<skill>/`: for the owner, not loaded by agents.

## Rules for every skill

1. **Keep SKILL.md lean.** Budget: 250 lines (validate.sh enforces it). New detail goes into a reference file, linked with a clear "load when".
2. **Agent-agnostic.** No Claude-only syntax in a skill (`$ARGUMENTS`, `allowed-tools`, tool names). Features that only some agents have (subagents, screenshots) are written as "if available" with a fallback.
3. **Write in your own words.** Ideas from other projects are credited in `CREDITS.md`; never paste their text.
4. **Run `scripts/validate.sh`** before you finish. It must pass.
5. **Update `CHANGELOG.md`** under `## Unreleased` for every change to `skills/`, prefixed with the skill name. A skill's own version lives in its SKILL.md `metadata.version`; the repo version in `.claude-plugin/plugin.json` and `marketplace.json` moves (together) when any skill is released.
6. **Keep install.sh portable:** bash 3.2 (macOS default) and Linux. No associative arrays, `mapfile`, `${var,,}` or GNU-only flags. Run `./install.sh --dry-run` after editing it.
7. **A new skill** gets a folder whose name matches its frontmatter `name` (lowercase, hyphens), a row in the README's skill table, and a CHANGELOG line.
8. No em dashes in skill text; keep the voice short and plain.

## Rules for smak

1. **SKILL.md is the router.** Every agent reads it on every invocation. References: `gates.md`, `slop.md`, `taste.md`, `ux.md`, `anti-patterns.md`, `redesign.md`, `review.md`, `platforms/*.md`.
2. **IDs are stable.** Never renumber, reuse or recycle an ID (`F-`, `R-`, `X-`, `S-`, `SW-`, `D-`, `A-`, `T-`). Projects reference them in `.smak/decisions.md`. To retire a rule, strike it through in place (`| ~~R-07~~ | retired YYYY-MM-DD: reason |`) and keep the row. New rules take the next number after the highest ever used.
3. **Prefixes belong to files.** `F-` Floor, `R-` Reflex, `X-` Finish in `gates.md`; `S-`/`SW-` in `slop.md`; `D-`/`A-` in `anti-patterns.md`; `T-` in `taste.md`. A new prefix means updating `validate.sh` too.
4. **No framework assumptions.** Targets are Go `html/template` + HTMX, static HTML/CSS and SwiftUI. Never add React, Next.js or Tailwind guidance.
5. **taste.md is the owner's.** Only change it when asked, and log additions in its Learned section with the date.

## Rules for rensa

1. **Behaviour preservation and the test gate are the point.** Never add a path that edits code without a passing test run before and after.
2. **IDs are stable.** `K-` IDs in `references/catalog.md` are never renumbered or reused; retire by striking through, as in smak.
3. **Language-neutral core, Go first.** Examples lead with Go; other languages are named where the pattern looks different.

## Rules for snickra, felsok, bevis, titta, lansera

1. **Tuned to the owner.** These encode the owner's stack (Go + HTMX + SQLite behind Cloudflare Tunnel, SwiftUI apps) and paths (`~/DEV/infra-config`). Keep them specific; generic advice belongs elsewhere.
2. **No unverified version claims.** Only name an API or tool behaviour with the Go or Swift version that introduced it when you have checked it; otherwise point to the release notes.
3. **lansera asks before outward steps** (upload, submit for review, tag push, GitHub release). Don't remove those prompts.
4. **titta's script stays dependency-light:** Node with the `playwright` package installed outside any project, the system Chrome first. Test it after any change against a throwaway page.

## Rules for synas

1. **Honest about SEO.** No ranking, traffic or citation promises, no scores, no invented statistics. Dated facts (search features, crawler names, Cloudflare settings) name where to check them.
2. **IDs are stable.** `Y-` IDs in `references/checks.md` are never renumbered or reused; retire by striking through.
3. **Gentle and report-first.** Keep the slow, sequential fetching and the stop on bot protection; never add user-agent spoofing. Dashboard, DNS and Search Console steps stay with the owner.

## Rules for ship-it

1. **Never loosen the safety list** (no force push, no PR, no `--no-verify`, no secret files, no `--force` worktree removal or `branch -D`, never removing a worktree or branch whose work is not on `origin/main`) without the owner asking for that change.
2. **Pushing to the default branch is the point.** Don't add confirmation prompts to the normal path; stop only on the conditions the skill lists.
