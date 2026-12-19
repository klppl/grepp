# Changelog

Semver-ish; see docs/smak/CUSTOMIZING.md § Versioning. Newest first. Lines start with the skill they touch.

## Unreleased

- rensa 0.1.0: new skill. Reports AI coding slop (catalog K-01 to K-16: rebuilt helpers, speculative structure, swallowed errors, noise, weak tests), fixes approved findings one pattern at a time behind the test suite, and has a `guard` mode for new work. Go first.
- smak 0.2.0: a Direction step (product, character, world, moment, signature) in build, redesign and frame briefs; slop catalog S-26 to S-43 (the "tasteful escape" looks, component and motion tells, in-app tells such as stock errors, empty states and KPI card rows); judging by the stack of tells; F-01 now also covers unbacked trust claims; the review checks the stack and the direction.

- ship-it 0.2.0: ships the whole repo, not just this checkout. Commits uncommitted work in every worktree, rebases and pushes every local branch to `main` one at a time, then removes linked worktrees (no `--force`) and deletes shipped local branches (`-d`) and their fully contained remote branches.

## 0.2.0 · 2026-12-16

The repo is now **grepp**, a home for several skills (moved from github.com/klppl/smak, history kept).

- ship-it 0.1.0: new skill. Commits all work, rebases onto `origin/main`, pushes with `HEAD:main` (no PR, no force push), then updates the checkout that has `main`. Handles linked worktrees (Orca).
- repo: `install.sh` installs every folder in `skills/` and takes `--skill NAME`; `scripts/validate.sh` checks every skill; plugin renamed to `grepp`; smak docs moved to `docs/smak/`.
- smak: unchanged (0.1.0).

## 0.1.0 · 2026-12-13

First version.

- `/smak` router with four commands: build, `redesign`, `frame`, `note`, plus help.
- Gates: Floor F-01 to F-20 (web and iOS), Reflex R-01 to R-18, Finish X-01 to X-11.
- Slop catalog: S-01 to S-25 (web), SW-01 to SW-07 (SwiftUI).
- Anti-patterns: D-01 to D-15 (dark patterns), A-01 to A-14 (accessibility), with severity.
- Taste: T-01 to T-22.
- Platforms: Go + HTMX, static, SwiftUI.
- `install.sh` (symlinks for Claude Code, Codex CLI, Antigravity), `scripts/validate.sh`, CI workflow.
