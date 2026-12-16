# smak

My personal design skill for coding agents. *Smak* is Swedish for taste.
It makes the UI I build with agents look deliberate instead of generated, and makes the agent think about the user problem before it touches pixels.
One folder, following the open [Agent Skills](https://agentskills.io) standard, so it works in Claude Code, Codex CLI and Antigravity.

## Install

```sh
git clone https://github.com/klppl/smak ~/GitHub/smak && ~/GitHub/smak/install.sh
```

This symlinks `skills/smak` into every agent it finds, so a `git pull` updates them all. Options: `--agent claude|codex|antigravity|all`, `--project`, `--uninstall`, `--dry-run`. As a Claude Code plugin instead: `/plugin marketplace add klppl/smak`, then `/plugin install smak@smak` (it's then invoked as `/smak:smak`).

## Commands

Use `/smak` in Claude Code and Antigravity, `$smak` in Codex.

| Command | What it does | Writes |
| --- | --- | --- |
| `/smak <prompt>` | Build something new: asks for real content, writes a brief, builds the main screen and stops for feedback, builds the rest, runs the gates, gets a fresh-context review. | your code; `.smak/decisions.md` if a Reflex rule is overridden |
| `/smak redesign <path>` | New look, same content, links, form fields, HTMX attributes, routes and handlers. Reports anything lost. | your code; `.smak/redesign-before.md`, `.smak/redesign-after.md` |
| `/smak frame <idea or path>` | UX thinking only, no code: who, job, flow, states, accessibility, anti-patterns. | `.smak/brief.md` |
| `/smak note <rule>` | Teach it a taste rule. | `skills/smak/references/taste.md` (in this repo) |
| `/smak` | Short help. | nothing |

## Examples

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

## How it evolves

`references/taste.md` is mine and changes most. `/smak note` adds a rule with an ID and a date; the Learned log at the bottom shows what changed and when. Gates, slop tells and anti-patterns have stable IDs, so a project's `.smak/decisions.md` can say "overrode R-07 because…" and that stays meaningful. Precedence: **Floor gates > taste.md > Reflex defaults**.

## Docs

- [How to use](docs/HOW-TO-USE.md): every command, the files it creates, overriding a rule
- [Customizing](docs/CUSTOMIZING.md): adding taste rules, slop tells, gates, platforms, commands; versioning
- [Smoke tests](docs/SMOKE-TESTS.md): one prompt per platform to check it behaves
- [AGENTS.md](AGENTS.md): rules for agents editing this repo
- [CHANGELOG](CHANGELOG.md) · [Credits](CREDITS.md) · [License](LICENSE) (Lagom)
