# grepp

My personal skills for coding agents, one folder each under `skills/`. Each follows the open [Agent Skills](https://agentskills.io) standard, so it works in Claude Code, Codex CLI and Antigravity (and in Orca, which runs those agents). Each skill is its own command: `/name` in Claude Code and Antigravity, `$name` in Codex.

| Skill | What it does |
| --- | --- |
| [smak](skills/smak/SKILL.md) | Design: UI that looks deliberate instead of generated, with the user problem thought through first. Go + HTMX, static sites, SwiftUI. |
| [rensa](skills/rensa/SKILL.md) | Code: find and remove AI coding slop (rebuilt helpers, one-implementation interfaces, swallowed errors, narrating comments) without changing behaviour. Report first, tests decide. Go first. |
| [ship-it](skills/ship-it/SKILL.md) | Ship everything straight to `main`: commit in every worktree, rebase and push each branch, then remove the worktrees and delete the shipped branches. No pull request. |

## Install

```sh
git clone https://github.com/klppl/grepp ~/GitHub/grepp && ~/GitHub/grepp/install.sh
```

This symlinks every folder in `skills/` into every agent it finds, so a `git pull` updates them all. Options: `--skill NAME`, `--agent claude|codex|antigravity|all`, `--project`, `--uninstall`, `--dry-run`. As a Claude Code plugin instead: `/plugin marketplace add klppl/grepp`, then `/plugin install grepp@grepp` (skills are then invoked as `/grepp:smak`, `/grepp:ship-it`).

To add a skill: make `skills/<name>/SKILL.md`, run `scripts/validate.sh`, then `./install.sh`.

## ship-it

```
/ship-it
/ship-it fix typo on the booking page
```

Ships the whole repo. Commits uncommitted changes in every worktree (leaving secret-looking files out), then for each local branch in turn: rebases onto `origin/main`, runs the checks the project's AGENTS.md names, and pushes with `git push origin HEAD:main`. Afterwards it fast-forwards the main checkout, removes the linked worktrees, and deletes the shipped local branches and their remote copies. It never force-pushes, never opens a PR, never uses `--force` or `branch -D`, and stops on conflicts or failed checks. Text after the command is a hint for the commit messages, or names branches to leave out (`/ship-it skip experiment`).

## rensa

```
/rensa                      report slop in this branch's changes
/rensa internal/store       report on a path
/rensa fix K-01 K-08        fix approved findings, one pattern at a time
/rensa guard add CSV export build something new without adding slop
```

Runs the project's checks first and only edits code the tests cover. Each fix is one pattern, followed by a full test run; a red run undoes it. Bugs it finds are reported, not fixed quietly. The pattern catalog (K-01 to K-16) is in `skills/rensa/references/catalog.md`.

## smak

*Smak* is Swedish for taste. It makes the UI I build with agents look deliberate instead of generated, and makes the agent think about the user problem before it touches pixels.

### Commands

| Command | What it does | Writes |
| --- | --- | --- |
| `/smak <prompt>` | Build something new: asks for real content, writes a brief, builds the main screen and stops for feedback, builds the rest, runs the gates, gets a fresh-context review. | your code; `.smak/decisions.md` if a Reflex rule is overridden |
| `/smak redesign <path>` | New look, same content, links, form fields, HTMX attributes, routes and handlers. Reports anything lost. | your code; `.smak/redesign-before.md`, `.smak/redesign-after.md` |
| `/smak frame <idea or path>` | UX thinking only, no code: who, job, flow, states, accessibility, anti-patterns. | `.smak/brief.md` |
| `/smak note <rule>` | Teach it a taste rule. | `skills/smak/references/taste.md` (in this repo) |
| `/smak` | Short help. | nothing |

### Examples

**A landing page**
```
/smak landningssida för stugan.se, uthyrning av en stuga i Dalarna
```
It asks for the real text, the price per week, photos and the one action (send a booking request). You say "go ahead" for the text and give the price. It writes a short brief, builds the first screen with the booking button, and stops. You say "less space above the photo". It builds the rest (location, what's included, booking form posting to your Go handler) and hands back: `Floor: 0 fail · Reflex: 1 overridden (R-07, centred hero: the photo is the page) · Placeholders: 3 photos`.

**Think before building**
```
/smak frame en vy i inkorgen för att snabbt rensa nyhetsbrev
```
No code. It writes `.smak/brief.md`: who (you, on your phone in the morning), the job, a four-step flow, what the empty and error states say, keyboard and VoiceOver needs, anti-patterns to avoid (D-12 nagging, A-10 unannounced updates). It ends with one question.

**Teach it something**
```
/smak note never use cards for lists of settings
```
It suggests the Visual section, you say "iOS instead", and it adds `T-23` there with a dated line in the Learned log.

### How it evolves

`references/taste.md` is mine and changes most. `/smak note` adds a rule with an ID and a date; the Learned log at the bottom shows what changed and when. Gates, slop tells and anti-patterns have stable IDs, so a project's `.smak/decisions.md` can say "overrode R-07 because…" and that stays meaningful. Precedence: **Floor gates > taste.md > Reflex defaults**.

## Docs

- smak: [how to use](docs/smak/HOW-TO-USE.md) (every command, the files it creates, overriding a rule), [customizing](docs/smak/CUSTOMIZING.md) (taste rules, slop tells, gates, platforms, commands; versioning), [smoke tests](docs/smak/SMOKE-TESTS.md)
- [AGENTS.md](AGENTS.md): rules for agents editing this repo
- [CHANGELOG](CHANGELOG.md) · [Credits](CREDITS.md) · [License](LICENSE) (Lagom)
