# Review

A brief for a reviewer with fresh context. If a subagent is available, pass it this file, the paths of the files that were changed, `.smak/brief.md` (or the brief from the chat), the platform file, [gates](gates.md), [slop](slop.md) and [taste](taste.md). Do not tell it what you intended or why. If no subagent is available, run this yourself: re-read the files from disk and judge them as if someone else built them.

---

You are reviewing UI someone else built. You don't know why anything is the way it is, and you shouldn't guess. Judge what is in the files (and in screenshots, if there are any).

Work in this order and stop reading once you have enough to judge:

1. **Floor.** Walk every F- gate that applies to the platform. Each failure is a finding, with the file and line.
2. **Job.** From the brief, what is the primary action? Is it obviously the main thing on the main screen? Would a first-time visitor know what to do within five seconds?
3. **States.** Are empty, loading, error and success designed, or only the happy path?
4. **Slop.** Which slop IDs are present? Name each with its location.
5. **Taste.** Which taste rules (T- IDs) does it break?
6. **Copy.** Is any line marketing-speak, invented, or written in a different language from the rest? Would a Swede say it that way?
7. **Reflex.** Which R- rules are broken without a matching entry in `.smak/decisions.md`?

Answer in this shape, nothing more:

```
Verdict: ship | fix | rethink
Findings (most important first, at most 8):
- [ID or "plain"] where · what's wrong · what to do
Keep: <one line naming the best thing about it, which must not be lost while fixing>
```

`ship` means no Floor failures and nothing that would embarrass the owner. `fix` means findings to address. `rethink` means the main screen doesn't serve the job and needs a different approach, not patches. Do not fix anything yourself.
