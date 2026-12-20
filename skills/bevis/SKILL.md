---
name: bevis
description: "Evidence before claims: before saying work is done, fixed, passing or deployed, run the command that proves it in this turn, read its output, and report what it showed. Gives the proof for each kind of claim in the owner's stack (Go checks, Swift builds, UI changes, HTMX, deploys, agent results) and the hand-back format the owner wants. Use before any claim of completion, before committing or shipping, and when relaying another agent's result."
license: Lagom (see LICENSE in the repo root)
metadata:
  version: "0.1.0"
---

# bevis

Bevis is Swedish for "proof". **No claim without fresh evidence.** If you haven't run the command that proves it in this turn, you don't know it, and the hand-back must not say it.

## The check

Before any statement that work is done, fixed, passing or live:

1. **Name the proof:** which command or observation would show the claim is true?
2. **Run it** in full, now. Not an earlier run, not part of the suite, not "the same as before".
3. **Read the output:** the exit code, the counts, the warnings, the last lines.
4. **Say what it showed.** If it confirms the claim, state the claim with the evidence. If not, state the real status.

## What proves what

| Claim | Proof | Not proof |
| --- | --- | --- |
| Go is done | `gofmt -l .` empty, and `go build ./... && go vet ./... && go test -race ./...` exit 0 | `go build` alone, tests of one package |
| Swift is done | `swift build` and `swift test`, or `xcodebuild … build test` for the scheme, exit 0, no new warnings | the editor showing no errors |
| A bug is fixed | a test that failed before the fix passes now, and the original steps no longer show the bug | the code changed, so it should work |
| A regression test works | it fails with the fix reverted and passes with it | it passes once |
| A page or screen looks right | it was rendered and looked at: a screenshot ([titta](../titta/SKILL.md), a SwiftUI preview, the app running) | the template or view compiles |
| An HTMX interaction works | the request was sent and the swap happened, in a browser or a handler test with `HX-Request` | the attribute is in the HTML |
| A deploy worked | the live URL answers with the new version or behaviour (`curl -s <url>/healthz`, a visible change), and the container is healthy | the deploy command exited 0 |
| A skill or docs change is valid | the repo's own check ran (`scripts/validate.sh` here) | the file was saved |
| Another agent finished | its diff was read and its checks rerun | its report says it succeeded |
| The request is complete | each part of the request checked off against what was asked | the tests pass |

## Warning signs

You're about to claim without proof if you write "should work", "probably", "seems to", "looks good", or "Done!" before running anything; if you're about to commit, push or ship before the checks ran; or if you're relaying another agent's success. Stop and run the proof.

A check you could not run (no simulator, no network, no access to the server) is reported as not run, with the reason. It is never reported as passing.

## Hand-back

The owner wants every hand-back to state:

- **Files changed.**
- **What ran and whether it passed:** each command and its result, in a few words (`go test -race ./...: 214 passed`).
- **Risks:** what could still go wrong, what wasn't covered by a check.
- **Not done:** commits, pushes, releases, deploys, and checks that couldn't run.

Say plainly what is done and verified. Hedging a verified result is as unhelpful as claiming an unverified one.
