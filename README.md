# grepp

My personal skills for coding agents, tuned to how I work: Go + HTMX + SQLite behind Cloudflare Tunnel, static sites on Cloudflare, SwiftUI apps, Swedish first. Each follows the open [Agent Skills](https://agentskills.io) standard, so it works in Claude Code, Codex CLI and Antigravity (and in Orca). Run one with `/name` (Claude Code, Antigravity) or `$name` (Codex); most also load on their own when the task fits.

| Skill | What it does |
| --- | --- |
| [smak](skills/smak/SKILL.md) | Design: UI that looks deliberate, not generated, with the user problem thought through first. |
| [snickra](skills/snickra/SKILL.md) | Code: how I write Go and Swift. Errors, tests, web security, SQLite, CLIs, modernising, review. |
| [rensa](skills/rensa/SKILL.md) | Cleanup: find and remove AI coding slop without changing behaviour. Report first, tests decide. |
| [felsok](skills/felsok/SKILL.md) | Debugging: root cause before any fix, stop after three failed fixes. |
| [bevis](skills/bevis/SKILL.md) | Proof before "done": run the command that proves a claim and report what it showed. |
| [titta](skills/titta/SKILL.md) | Browser checks: widths, light and dark, console errors, failed requests, focus order, screenshots. |
| [synas](skills/synas/SKILL.md) | SEO for my sites: indexing, one host, real 404s, head tags, sitemaps, JSON-LD, AI crawlers. |
| [lansera](skills/lansera/SKILL.md) | Apple releases: notarised GitHub releases or App Store Connect, What's New from git. |
| [ship-it](skills/ship-it/SKILL.md) | Ship everything straight to `main`: every worktree and branch, then clean up. No PR. |

## Install

```sh
git clone https://github.com/klppl/grepp ~/GitHub/grepp && ~/GitHub/grepp/install.sh
```

Symlinks every skill into every agent it finds, so `git pull` updates them all. Options: `--skill NAME`, `--agent claude|codex|antigravity|all`, `--project`, `--uninstall`, `--dry-run`. Restart the agent afterwards.

As a Claude Code plugin instead: `/plugin marketplace add klppl/grepp`, then `/plugin install grepp@grepp` (commands become `/grepp:smak` and so on).

With [Skillshare](https://skillshare.runkids.cc) instead: `skillshare install klppl/grepp --all -g`, then `skillshare sync`. Use `-s smak,titta` in place of `--all` to pick skills. Not `--track`: it prefixes the names (`_grepp__skills__smak`), so `/smak` stops working. To search grepp as a hub:

```sh
skillshare hub add https://raw.githubusercontent.com/klppl/grepp/main/skillshare-hub.json --label grepp
skillshare search --hub grepp
```

Use one of the three per machine, not several: they put the same skill names in the same folders.

Extra setup, once per machine:
- **titta:** `npm install --prefix ~/.cache/grepp-titta playwright` (uses the installed Google Chrome).
- **lansera:** Xcode, a Developer ID certificate and a `notarytool` keychain profile.

## Usage

```
/smak landningssida för stugan.se       build UI: brief, main screen, feedback, the rest
/smak redesign templates/home.html      new look, same content and wiring
/smak frame <idea>                      UX thinking only, no code
/smak note never use cards for settings teach it a taste rule

/snickra review                         review this branch's Go or Swift changes
/snickra modernize                      bring code up to the Go version in go.mod
/rensa [path]                           report slop (K-01 to K-16)
/rensa fix K-01 K-08                    fix approved findings, one pattern at a time
/rensa guard <task>                     build something new without adding slop
/felsok the inbox stops syncing after a restart
/bevis

/titta check the settings page at all widths
/synas [url or path]                    SEO audit (Y-01 to Y-72), report only
/synas page <url> · fix Y-04 · ai       one page, fix findings, AI crawler policy

/lansera tangent 1.3.0
/ship-it [hint for commit messages | skip <branch>]
```

What every skill has in common:
- **Report first.** smak, rensa and synas report findings with IDs and change only what you approve.
- **Ask before outward steps.** lansera asks before upload, submit, tag or release. synas writes out Cloudflare dashboard, DNS and Search Console changes for you to make. ship-it is the exception: running it is the go-ahead to push to `main`.
- **No secrets printed.** Credentials come from the keychain, used inside one command.

## Repo

- [AGENTS.md](AGENTS.md): rules for agents editing this repo. To add a skill: make `skills/<name>/SKILL.md`, run `scripts/validate.sh`, then `./install.sh`.
- smak docs: [how to use](docs/smak/HOW-TO-USE.md), [customizing](docs/smak/CUSTOMIZING.md), [smoke tests](docs/smak/SMOKE-TESTS.md). `skills/smak/references/taste.md` is my taste and changes most.
- [CHANGELOG](CHANGELOG.md) · [Credits](CREDITS.md) · [License](LICENSE) (Lagom)
