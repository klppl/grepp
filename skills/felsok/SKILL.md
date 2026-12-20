---
name: felsok
description: "Debug by finding the root cause before changing anything: reproduce, gather evidence at each boundary, one hypothesis at a time, a failing test before the fix, and stop after three failed fixes to question the design. Tuned for the owner's Go + HTMX apps in Docker behind Cloudflare Tunnel, SQLite, and SwiftUI apps. Use for any bug, failing test, flaky test, build failure or unexpected behaviour, before proposing a fix."
license: Lagom (see LICENSE in the repo root)
metadata:
  version: "0.1.0"
---

# felsok

Felsöka is Swedish for "debug" (literally, to look for the fault). The rule is simple: **no fix before you know the cause.** A fix for a symptom moves the bug somewhere else and costs a second round later. Guessing feels faster and is slower.

This holds most when the bug looks obvious, when there is time pressure, and when a fix has already failed.

## 1. Understand what is happening

1. **Read the whole error.** The full message, the stack trace, the line numbers, the exit code. Warnings before the error often explain it.
2. **Reproduce it.** Find the exact steps or the smallest command that triggers it, and check it fails every time. If it doesn't, collect more data (run it in a loop, with `-race`, with `-count=20`) instead of guessing.
3. **Check what changed.** `git log` and `git diff` since it last worked, dependency bumps, config, environment, data. When it worked at a known commit and fails now, `git bisect run <test command>` finds the commit.
4. **Find where it breaks.** In a system with several parts, add temporary logging at each boundary (what goes in, what comes out) and run once, so the evidence shows which part is wrong. Then look only at that part.
5. **Trace bad values back.** When a wrong value shows up deep in the code, ask where it came from, and from where before that, until you reach the source. Fix it there, not where it surfaced.

## 2. Compare with something that works

Find similar code in the same project that works, and list every difference between it and the broken code, however small. Read reference code or docs completely before applying a pattern from them.

## 3. One hypothesis at a time

- Write it down: "I think X causes this, because Y."
- Test it with the smallest possible change, one variable at a time.
- Wrong? Undo the change and form a new hypothesis. Don't stack a second fix on top of the first.
- Don't know? Say "I don't understand X yet", and look further or ask. Pretending costs more.

## 4. Fix the cause

1. **A failing test first** that reproduces the bug (a unit test, a handler test, or a short script if there is no test setup). Check it fails for the right reason.
2. **One fix** for the cause you found. No other improvements in the same change.
3. **Verify:** the new test passes, the full suite passes, and the original symptom is gone in the real program, not just in the test. Follow [bevis](../bevis/SKILL.md) before saying it's fixed.
4. **Remove the temporary logging** you added, unless it's worth keeping as a proper `slog` line.

## Three failed fixes: stop

If three fixes in a row have failed, or each fix uncovers a new problem somewhere else, the problem is probably the design (shared state, wrong ownership, a pattern that doesn't fit), not the latest hypothesis. Stop, explain what you've learned, and discuss with the owner before a fourth attempt.

## Stop signs

You're guessing if you think: "let me just try…", "it's probably…", "quick fix now, investigate later", "I'll change these three things and run the tests", or you're proposing fixes before you've traced the data. Go back to step 1.

When the owner says "stop guessing", "is that actually happening?" or "will that show us…?", you skipped the evidence. Go back to step 1.

## The owner's usual suspects

Load [references/places.md](references/places.md) for where to look in the owner's stack: Go services, HTMX, SQLite, Docker on the VPS, Cloudflare Tunnel, static sites on Cloudflare, and SwiftUI apps.

## Hand-back

- **Cause:** one or two sentences, with the evidence that proves it.
- **Fix:** what changed and why that addresses the cause.
- **Checks:** the failing test, the full suite, and the real-world check, each with its result.
- **Not done:** related problems you noticed and left alone, logging still in place, commits.
- If the bug was in infrastructure (a server, DNS, the tunnel), say what should go in that server's `findings.md` in `~/DEV/infra-config/servers/`, and offer to add it.
