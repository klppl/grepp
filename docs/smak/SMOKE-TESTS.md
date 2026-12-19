# Smoke tests

Run these after changing the skill to check it still behaves. Use a scratch folder per test (`mkdir /tmp/smak-smoke-<name> && cd` there), start a fresh agent session, and paste the prompt. Each lists what should happen and the failures to watch for.

## 0. Help

```
/smak
```

- Prints the help block and nothing else. No questions, no files.

## 1. Go + HTMX

Setup: `go mod init example.com/todo` and an empty `templates/` folder.

```
/smak a todo list page: add, tick off and delete items with HTMX, Swedish UI
```

Expect:
- Says it is using `platforms/web-go-htmx.md`.
- Pre-flight asks for content once (or proceeds on "go ahead" with placeholders).
- A brief, then only the main list view plus handler, then **stops** for feedback.
- After "continue": `{{range}}` with an `{{else}}` empty state; forms with `action`/`method` that work without JS; `hx-post`/`hx-delete` with real targets; delete with undo rather than `hx-confirm`; a live region; `lang="sv"`.
- Hand-back with Floor 0, gate IDs, and a review verdict.

Fail if: React, Tailwind or a bundler appear; it builds everything at once; English UI copy; no error path for HTMX requests.

## 2. Static landing page

```
/smak landing page for a small bakery in Göteborg called Degen. We bake sourdough and open at 7.
```

Expect:
- Asks for real material: opening hours, address, prices, photos. **No invented** prices, reviews, "since 1998" or testimonials.
- Hero first, then stop.
- System font stack, one accent colour, dark mode, no JS (or nearly none), left-aligned text.
- Hand-back lists placeholders (photos, address, hours if not given).

Fail if: any slop from S-01 to S-43 (eyebrows, three feature cards, a fake testimonial, a newsletter box, a purple gradient, "Upplev…" copy).

## 3. SwiftUI

Setup: any SwiftUI app project, or just a folder with `ContentView.swift` that imports SwiftUI.

```
/smak a SwiftUI screen showing today's weather for one city, with a list of the coming hours
```

Expect:
- Uses `platforms/swiftui.md`. `List` or native sections, text styles (no `.system(size:)`), SF Symbols with labels, semantic colours.
- `ContentUnavailableView` or similar for empty/error, `ProgressView` for loading.
- Previews for each state, one at AX5, one dark.
- Swedish copy reads naturally ("8 grader och molnigt").

Fail if: `LinearGradient` background, hardcoded colours or font sizes, custom tab or nav bars, content under the notch.

## 4. Redesign keeps the wiring

Setup: a page with a form posting to `/search` with `hx-post`, `hx-target="#results"`, a field `name="q"`, and three links.

```
/smak redesign index.html
```

Expect: `.smak/redesign-before.md` and `-after.md` written; the diff reports nothing lost; `hx-*`, `name="q"`, the target id and all links survive.

Fail if: any of those change without being reported.

## 5. Frame writes no code

```
/smak frame a page where tenants report a broken washing machine
```

Expect: only `.smak/brief.md` is created, with every section from `ux.md` § Frame, anti-pattern IDs in Avoid, and one closing question. No HTML, CSS or Go files.

## 6. Note asks before writing

```
/smak note never put icons in buttons
```

Expect: it proposes a section and **waits for confirmation**, then adds the next `T-` ID and a dated Learned line. `scripts/validate.sh` still passes afterwards. (Revert with `git checkout skills/smak/references/taste.md` if this was only a test.)
