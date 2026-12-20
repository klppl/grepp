# Credits

The skills here are written from scratch, in their own words. These projects shaped their ideas; no text was copied from them.

## Hallmark (github.com/Nutlope/hallmark, MIT License)

- The three tiers of rules: a never-waivable Floor, Reflex defaults that can be waived with a recorded reason, and non-blocking Finish checks.
- Stable rule numbers that are retired, never reused.
- The idea of a catalog of AI "tells" and refusing invented metrics, logos and testimonials.
- Building the hero (the most important screen) first and checking it before building the rest.
- A review by a fresh-context reviewer that answers with a verdict word, then ranked findings.
- Redesigns that keep content and wiring, backed by a before/after record of links, forms and handlers.
- One upfront ask for real material before building.

## Intent (github.com/ghaida/intent, CC0 1.0 Universal)

- Problem framing before solution, and the habit of designing every state.
- A UX anti-pattern catalog with severity levels (dark patterns, accessibility failures).
- A dated decision-log entry format (decision, why, what was rejected).
- A routing table from what the user needs to which guidance to load.
- "When not to use this": rigor only where it helps.

## Impeccable (github.com/pbakaus/impeccable, Apache License 2.0)

- One skill with a commands table, and a help menu on bare invocation.
- Per-project context files the skill reads first (here `.smak/brief.md` and `.smak/decisions.md`).
- Installing one skill folder into many agents, with a per-agent paths table.
- A lean entry file that loads reference files only when a command needs them.

## avoid-ai-design (github.com/funboy322/avoid-ai-design, MIT License)

- The "second order" of AI design defaults: the tasteful looks agents fall into once they avoid the obvious ones (smak S-26 to S-30), and the test of whether you'd have arrived at the same look for any similar page.
- Judging a page by how many different tells it stacks up, not by any single one.
- Tells inside the product, not only on landing pages: stock errors and empty states, KPI card rows, drift between pages.

## unslop (github.com/heydamir/unslop by Damir Sokolovsky, CC BY 4.0)

- Writing a short direction before designing: what the product is, its character (with the generic words ruled out), the world it belongs to, where the screen gets rich, and one signature detail (smak's Direction in `ux.md`).
- Dashboard and chart tells: changes with no baseline, every chart in shades of the accent.

## anti-slop (github.com/miqdadbadjuber/anti-slop, MIT License)

- Removing slop leaves a gap that has to be filled on purpose, or it fills with the next default.
- Unbacked trust claims (certifications, security and uptime claims) treated as invented facts.

## code-humanizer (github.com/LeonardNJU/code-humanizer, MIT License)

- The idea behind rensa: AI code slop is code that works but makes the repo worse, and the test suite decides what "behaviour unchanged" means.
- Its rules: report before rewriting, no tests means report only, one kind of fix per commit, search the repo before judging duplication, and a list of look-alikes to leave alone.

## cc-skills-golang (github.com/samber/cc-skills-golang, MIT License)

- The topics and many rules in snickra's Go references: error creation and wrapping, handling an error once, slog; table tests and test layout; security thinking (trust boundaries, tracing data before reporting); database rules (placeholders, contexts, closing rows, transactions); CLI conventions (stdout versus stderr, exit codes, signals); modernising by Go version with a file of declined suggestions.

## superpowers (github.com/obra/superpowers, MIT License)

- felsok: root cause before fixes, evidence at each component boundary, one hypothesis at a time, a failing test before the fix, and stopping after three failed fixes to question the design.
- bevis: no completion claim without fresh evidence, and the table of what does and doesn't prove a claim.

## webapp-testing (github.com/anthropics/skills, Apache License 2.0)

- titta: checking local web apps in a real browser with Playwright, reading the rendered page before acting, waiting for the network to settle, and treating helper scripts as black boxes. titta's script is new code, not taken from it.

## SwiftUI Pro (github.com/twostraws/SwiftUI-Agent-Skill by Paul Hudson, MIT License)

- The areas and many rules in snickra's Swift reference: modern SwiftUI API, data flow with `@Observable`, navigation, concurrency and hygiene, and the review output grouped by file with before/after fixes.

## App Store Changelog (github.com/Dimillian/Skills by Thomas Ricouard, MIT License)

- lansera's What's New step: collect commits since the last tag, keep only what users notice, one plain sentence per item.

## App Store Review (github.com/3paws-ai/mobile-ai-skills, MIT License)

- The areas in lansera's review check: completeness, privacy manifest, permission priming, export compliance, entitlements and device family, purchases, and listing limits.

## claude-seo (github.com/AgricIDaniel/claude-seo, MIT License)

- The shape of synas: an audit across crawling, indexing, the page head, content, structured data, images, languages and AI search, with findings ranked by priority and carrying their evidence.
- Separating crawlers by purpose (search, training, user-triggered) and treating llms.txt as optional with no proven effect.
- Honest-reporting rules: no promised rankings or citations, length limits as display heuristics, judging an image by the format actually served, stopping at bot protection instead of getting around it.

## Standards and docs

- [Agent Skills specification](https://agentskills.io/specification) for the folder and frontmatter format.
- Agent skill locations from the Claude Code, Codex and Antigravity docs (sources listed in `install.sh`).
- WCAG 2.2 and Apple's Human Interface Guidelines for the accessibility floor.
- Google Search Central and Cloudflare's developer docs for synas's search and platform facts (Workers static assets routing, preview URLs, managed robots.txt).

## License

grepp and its skills are under the [Lagom License](LICENSE).
