---
name: ship-it
description: "Ship everything in the repo straight to the default branch (main) of origin, with no pull request: commit uncommitted work in every worktree, rebase every local branch onto the latest main one by one, push each to main, then remove the linked worktrees and delete the shipped branches. Works from the main checkout or from a linked git worktree (Orca, Conductor and the like). Use only when the user explicitly invokes ship-it (`/ship-it`, `$ship-it`); never on your own initiative."
license: Lagom (see LICENSE in the repo root)
metadata:
  version: "0.2.0"
---

# ship-it

Gets all the work in this repository onto `main` on the remote, now, without a pull request: every worktree, every local branch. Then it cleans up, so only the main checkout on `main` is left. Being invoked is the owner's go-ahead to commit, push to the default branch, remove worktrees and delete shipped branches, for this one run. If you loaded this skill on your own and the user did not invoke it, stop and ask first.

Text after the invocation (`/ship-it fix the login typo`) is a hint for the commit messages, not an instruction to skip steps. If it names branches or worktrees to leave out (`/ship-it skip experiment`), leave those alone.

## Never

- Force push (`--force`, `--force-with-lease`, `+refspec`), or rewrite commits that are already on the remote's `main`.
- Open a pull request or push tags. The only pushes are to the default branch, plus deleting a remote branch whose work was just shipped (step 7).
- Skip hooks (`--no-verify`) or checks the project requires.
- Commit files that look like secrets: `.env*` (except `.env.example`), `*.pem`, `*.key`, `*.p12`, `credentials*.json`, `.claude/settings.local.json`, anything with a token or password in it. Leave them unstaged and report them.
- Lose work. No `git worktree remove --force`, no `git branch -D`, no `git reset --hard`, no `git clean`. Only remove a worktree or delete a branch once everything in it is on `origin/<main>`; if git refuses, report it and leave it.

## Steps

Run each step, read the output, and stop on anything unexpected. Stopping is always fine; say exactly what has shipped and what is left.

### 1. Look

- `git rev-parse --show-toplevel`, `git status`, `git branch --show-current`. A rebase, merge or cherry-pick in progress in any worktree: stop and report.
- Remote: `origin`. Default branch: `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`); if that fails, `main`. Call it `<main>` below.
- `git fetch origin --prune`.
- Worktrees: `git worktree list --porcelain`. The first entry is the main worktree; call its path `<root>`. For each, note its path, branch, and whether it is locked or has a detached HEAD.
- Branches: `git for-each-ref --format='%(refname:short) %(upstream:short)' refs/heads`. For each branch other than `<main>`, `git log --oneline origin/<main>..<branch>` tells you whether it has work to ship.
- Show the owner the plan in a few lines (worktrees to commit, branches to ship in order, what will be removed), then go on without waiting.

**Leave alone and report:** locked worktrees, worktrees on a detached HEAD that has commits not on `origin/<main>`, and anything the invocation text excluded.

### 2. Commit everywhere

For every worktree, the main one included, with uncommitted changes (`git -C <path> status --porcelain`):

1. Read `git -C <path> diff` and `git -C <path> diff --cached` so you know what you are committing.
2. Stage everything except secret-looking files and obvious junk (`.DS_Store`, build output that should be ignored). `git -C <path> add -A`, then unstage what must stay out.
3. Write the message in the style of `git log --oneline -10`. If the project has no style, use a short imperative subject line (under 72 characters), then a blank line and a few lines of body only if the change needs explaining. Follow any commit rules in the project's AGENTS.md or CLAUDE.md, including required trailers.
4. `git -C <path> commit`. If a hook fails, fix the cause and commit again; never bypass it.

A worktree that keeps secret-looking files after this cannot be removed in step 7; that is expected, report it.

### 3. Pick the order

Ship list: `<main>` itself if it is ahead of `origin/<main>`, then every other branch with commits not on `origin/<main>`, oldest last commit first (`git for-each-ref --sort=committerdate refs/heads`). Branches with nothing to ship go straight to cleanup.

Before shipping, for each branch with an upstream on `origin`, note whether that remote branch is fully contained in the local one: `git merge-base --is-ancestor origin/<branch> <branch>`. Only those remote branches get deleted in step 7.

If the ship list is empty and nothing needs cleanup, say there is nothing to ship and stop.

### 4. Ship each branch, one at a time

For each branch on the list, in order:

1. **Where to work.** If a worktree has the branch checked out, work there (`git -C <path> ...`). Otherwise work in `<root>`: it is clean after step 2, so `git -C <root> switch <branch>`.
2. **Rebase.** `git fetch origin`, then `git rebase origin/<main>`. Conflicts: stop. Show the conflicted files and what each side changed, and help the owner resolve them. Continue with `git rebase --continue` only once they agree. `git rebase --abort` gets back to where you started. Branches shipped so far stay shipped.
3. **Check.** If the project's AGENTS.md, CLAUDE.md or README names checks to run before finishing (tests, lint, a validate script), run them in that worktree. On failure, stop: this branch and the rest are committed locally, not pushed.
4. **Push.** `git push origin HEAD:<main>`. A fast-forward push; it needs no checkout of `<main>`. Rejected because the remote moved: rebase and push again, at most twice, then stop. Rejected for any other reason (protected branch, permissions, required reviews): stop and report the message. Do not try another route.

Each branch rebases onto the `main` the previous one just pushed, so they land one after another, in a straight line.

### 5. Update the local main

Bring the local `<main>` level with `origin/<main>`:

- If `<root>` was switched off `<main>` in step 4, `git -C <root> switch <main>`.
- Whichever worktree has `<main>` checked out: `git -C <that path> pull --ff-only`. If no worktree has it, `git fetch origin <main>:<main>`.

Tools that symlink from the main checkout (skills, dotfiles) only see the change after this step.

### 6. Verify

`git fetch origin`, then for every branch you are about to delete, `git log --oneline origin/<main>..<branch>` must print nothing (after the rebase it is contained in `<main>`). If anything prints, that branch did not ship: keep it and its worktree, report it.

### 7. Clean up

Run everything from `<root>`, since the current worktree may be one being removed.

- **Linked worktrees:** for each one that is not locked or excluded, `git -C <root> worktree remove <path>` (no `--force`). If git refuses (untracked or secret-looking files left), leave it and report what is in it. Then `git -C <root> worktree prune`.
- **Local branches:** `git -C <root> branch -d <branch>` for every branch except `<main>` that is now contained in `origin/<main>`, shipped or not. Lowercase `-d`: if it refuses, leave the branch and report it.
- **Remote branches:** for each branch noted in step 3 as fully contained, `git push origin --delete <branch>`. Leave any other remote branch alone and list it in the hand-back.
- If you were working inside a removed worktree, your shell's directory is gone; continue from `<root>`. A tool that manages worktrees (Orca, Conductor) may still list the removed one; say so, so the owner can clear it there.

## Hand-back

Report in a few lines:

- The commits shipped: short hash and subject of each (`git log --oneline <old main>..origin/<main>`).
- Pushed to: `origin/<main>`, and that the main checkout at `<root>` is on `<main>` and up to date (or why not).
- Checks run and their result, or that the project names none.
- Removed: worktrees, local branches, remote branches.
- Left behind and why: excluded or locked worktrees, unshipped branches, unstaged secret-looking files, worktrees git refused to remove, remote branches that were not deleted.
