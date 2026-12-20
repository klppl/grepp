# Swift and SwiftUI

For the owner's apps: macOS menu-bar and utility apps built as SwiftPM packages, and iOS apps generated with `xcodegen`. Design and layout rules live in smak; this file is about the code.

## Before writing

- Read the deployment target (`platforms:` in `Package.swift`, `deploymentTarget` in `project.yml`) and the Swift tools version. Use newer APIs only inside `if #available` when the target is older, and never raise the target without asking.
- Swift 6 language mode and strict concurrency where the project has it; don't switch a project's mode as a side effect.
- No UIKit or AppKit when SwiftUI can do it. When it can't (global hotkeys, accessibility APIs, status items with custom behaviour), keep the AppKit part small and behind one type.
- No third-party packages without asking.
- One type per file, folders by feature.

## State and data flow

- Shared state lives in `@Observable` classes marked `@MainActor` (unless the module defaults to main-actor isolation). Owned with `@State`, passed with `@Bindable` or `@Environment`.
- Avoid `ObservableObject`, `@Published`, `@StateObject` and `@EnvironmentObject` in new code; keep them only where existing code depends on them.
- `@State` properties are `private` and initialised in one place.
- Bind to properties directly (`$model.title`) rather than building `Binding(get:set:)` in `body`; side effects go in `onChange(of:)` with the two-parameter or no-parameter closure.
- List data is `Identifiable` with a stable ID created when the item is stored, not while `body` runs. Never use indices as identity in a list that can change.
- `@AppStorage` is for small preferences only: never passwords, tokens or anything secret (use the Keychain), and never inside an `@Observable` class.

## Modern API

- `foregroundStyle()` not `foregroundColor()`; `clipShape(.rect(cornerRadius:))` not `cornerRadius()`; `tint()` not `accentColor()`.
- `NavigationStack` or `NavigationSplitView`, with `navigationDestination(for:)`; never `NavigationView`, and don't mix destination styles in one stack.
- `sheet(item:)` when a sheet shows an optional value; alerts with only an OK button need no buttons at all.
- The `Tab` API instead of `tabItem()`; `.scrollIndicators(.hidden)`; `sensoryFeedback()` for haptics.
- `@Entry` for custom environment values.
- Text built with interpolation (`Text("Mapp: \(name)")`), never by adding strings, so it stays localisable.
- Buttons with a label and a system image (`Button("Lägg till", systemImage: "plus", action: add)`) so VoiceOver reads something useful.
- Prefer `containerRelativeFrame()`, `visualEffect()` or a `Layout` over `GeometryReader`.

## Concurrency

- `async`/`await` and `Task`; no completion handlers or `DispatchQueue` in new code.
- Work tied to a view's lifetime goes in `.task { }`, which cancels when the view disappears.
- Long-running work checks `Task.isCancelled` or calls `try Task.checkCancellation()`.
- Values crossing actors are `Sendable`; fix warnings, don't silence them with `@unchecked Sendable` without a comment saying why it's safe.

## macOS apps

- Menu-bar apps: `MenuBarExtra` (with `.menuBarExtraStyle(.window)` for rich content), `LSUIElement` in the Info.plist so there's no Dock icon, a `Settings` scene for preferences.
- Launch at login with `SMAppService.mainApp`; no helper apps or LaunchAgents written by hand.
- Logging with `Logger(subsystem: "se.klippel.<app>", category: …)`, never `print` in shipped code. Read it with `log stream --predicate 'subsystem == "se.klippel.<app>"'`.
- File access outside the sandbox (if sandboxed) goes through user-selected URLs and security-scoped bookmarks.
- The build script that wraps the SwiftPM binary into a `.app` owns the Info.plist and signing; change them there, not in a copy.

## Hygiene

- No force unwraps outside tests, except for values that are truly static (a literal URL).
- No secrets in the repo; no debug UI or test servers reachable in release builds.
- Unit tests for logic (parsers, models, rules); UI tests only where unit tests can't reach.
- If the Xcode MCP tools are available, use them to render previews and search documentation instead of guessing.

## Review output

Group findings by file, each with the line, the rule, and a short before/after. Finish with the few changes that matter most.
