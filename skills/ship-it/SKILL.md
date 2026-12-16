---
name: ship-it
description: "Commit all current work and put it straight on the default branch (main) of origin, with no pull request: commit, rebase onto the latest main, push, then update the main checkout. Works from a feature branch, from main itself, and from a linked git worktree (Orca, Conductor and the like) while main is checked out elsewhere. Use only when the user explicitly invokes ship-it (`/ship-it`, `$ship-it`); never on your own initiative."
license: Lagom (see LICENSE in the repo root)
metadata:
  version: "0.1.0"
---

# ship-it

Gets the work in this checkout onto `main` on the remote, now, without a pull request. Being invoked is the owner's go-ahead to commit and to push to the default branch, for this one run. If you loaded this skill on your own and the user did not invoke it, stop and ask first.

Text after the invocation (`/ship-it fix the login typo`) is a hint for the commit message, not an instruction to skip steps.

## Never

- Force push (`--force`, `--force-with-lease`, `+refspec`), or rewrite commits that are already on the remote's `main`.
- Open a pull request, push tags, or push any branch other than the default branch.
- Skip hooks (`--no-verify`) or checks the project requires.
- Commit files that look like secrets: `.env*` (except `.env.example`), `*.pem`, `*.key`, `*.p12`, `credentials*.json`, `.claude/settings.local.json`, anything with a token or password in it. Leave them unstaged and report them.
- Remove a worktree or delete a branch that a worktree has checked out.

## Steps

Run each step, read the output, and stop on anything unexpected. Stopping is always fine; say exactly where things are.

### 1. Look

- `git rev-parse --show-toplevel`, `git status`, `git branch --show-current`. Detached HEAD, or a rebase, merge or cherry-pick in progress: stop and report.
- Remote: `origin`. Default branch: `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`); if that fails, `main`. Call it `<main>` below.
- Worktrees: `git worktree list`. Note whether this checkout is the main worktree or a linked one, and which path (if any) has `<main>` checked out.

### 2. Commit

If there are uncommitted changes:

1. Read `git status` and `git diff` (staged and unstaged) so you know what you are committing.
2. Stage everything except secret-looking files and obvious junk (`.DS_Store`, build output that should be ignored). `git add -A`, then unstage what must stay out.
3. Write the message in the style of `git log --oneline -10`. If the project has no style, use a short imperative subject line (under 72 characters), then a blank line and a few lines of body only if the change needs explaining. Follow any commit rules in the project's AGENTS.md or CLAUDE.md, including required trailers.
4. `git commit`. If a hook fails, fix the cause and commit again; never bypass it.

Then `git fetch origin`. If `git log origin/<main>..HEAD` is empty, there is nothing to ship: say so and stop.

### 3. Check

If the project's AGENTS.md, CLAUDE.md or README names checks to run before finishing (tests, lint, a validate script), run them now. On failure, stop: the work is committed locally, nothing is pushed.

### 4. Rebase onto the latest main

- `git rebase origin/<main>`. This works from any branch and any worktree, because it never checks out `<main>`.
- Conflicts: stop. Show the conflicted files and what each side changed, and help the owner resolve them. Continue with `git rebase --continue` only once they agree. `git rebase --abort` gets back to where you started.
- If the rebase brought in new commits and step 3 had checks, run them again.

### 5. Push

- `git push origin HEAD:<main>`. This is a fast-forward push; it needs no checkout of `<main>`.
- Rejected because the remote moved: go back to step 4, at most twice, then stop and report.
- Rejected for any other reason (protected branch, permissions, required reviews): stop and report the message. Do not try another route.

### 6. Update the local main

The local `<main>` branch is now behind the remote. Bring it level without disturbing anyone's work:

- **This checkout is on `<main>`:** it already matches; nothing to do.
- **Another worktree has `<main>` checked out:** `git -C <that path> status --porcelain`. If it is clean, `git -C <that path> pull --ff-only`. If it has changes, leave it alone and say so.
- **No worktree has `<main>` checked out:** `git fetch origin <main>:<main>`.

Tools that symlink from the main checkout (skills, dotfiles) only see the change after this step.

### 7. Tidy up

- **Main worktree, on a feature branch:** `git switch <main>`, then `git branch -d <feature>` (lowercase `-d`: it refuses if anything is unmerged). If the branch also exists on the remote, mention it; don't delete it unless asked.
- **Linked worktree:** leave the worktree and its branch as they are. The worktree's tool owns them. Its branch now points at the same commit as `<main>`, so it is ready for the next change.

## Hand-back

Report in a few lines:

- The commits shipped: short hash and subject of each (`git log --oneline <old main>..origin/<main>`).
- Pushed to: `origin/<main>`, and which checkout of `<main>` was updated (or why not).
- Checks run and their result, or that the project names none.
- Anything left out: unstaged secret-looking files, a dirty main worktree, a remote feature branch still present.
