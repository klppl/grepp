# Platform: SwiftUI (iOS)

Native first. The app should feel like it shipped with the phone: system components, system fonts, SF Symbols, standard navigation, Apple's Human Interface Guidelines. Custom design is the exception and needs a reason.

## Before you build

- Find the deployment target (in the project settings or `Package.swift`). It decides which APIs you may use without `if #available` (for example `@Observable` needs iOS 17).
- Find the asset catalog colours, any `Color`/`Font` extensions, and existing view modifiers. Reuse them.
- Check the HIG and current SwiftUI docs for any component you are unsure about; APIs move every year.

## Defaults

- **Structure:** `NavigationStack` with value-based `navigationDestination`; `TabView` for top-level sections (at most five); sheets for focused tasks, with a clear cancel and confirm in the toolbar.
- **Lists and forms:** `List` (`.insetGrouped` for settings-like screens) and `Form` with `Section`s. Swipe actions for row actions, `.refreshable` for pull-to-refresh, `.searchable` for search.
- **Type:** text styles only (`.largeTitle` … `.caption2`); `@ScaledMetric` for custom spacing or icon sizes that should grow with text. Let text wrap; use `ViewThatFits` or switch to a `VStack` when `dynamicTypeSize.isAccessibilitySize` (F-16).
- **Colour:** semantic colours (`.primary`, `.secondary`, `Color(.systemBackground)`, `Color(.secondarySystemGroupedBackground)`) and one accent set as the app's `AccentColor` in the asset catalog. Asset colours always have a dark variant (F-20).
- **Symbols:** SF Symbols via `Label` or `Image(systemName:)`, one rendering mode per screen, sized by the text style they sit next to.
- **States:** `ContentUnavailableView` for empty and no-results states (iOS 17+); `ProgressView` for loads over ~300ms; errors inline or in an alert only when the user must act.
- **Accessibility:** `.accessibilityLabel` on icon-only buttons and meaningful images, `.accessibilityElement(children: .combine)` on rows that read as one thing, `.accessibilityHidden(true)` on decoration, `.accessibilityAction` for swipe-only actions, `.accessibilityAddTraits(.isHeader)` on custom section headers.
- **Motion:** system transitions; `withAnimation` only for state changes the user caused; check `@Environment(\.accessibilityReduceMotion)` and swap movement for a fade (F-05).
- **Localisation:** strings in a String Catalog; Swedish copy follows taste.md (T-10 to T-13). Use `Text` with string literals so they're localisable; format numbers, dates and units with `.formatted()` so `sv_SE` gets "8 °C" and "1 200 kr".
- **Previews:** one `#Preview` per meaningful state (empty, loaded, error), plus one at `.dynamicTypeSize(.accessibility5)` and one in dark mode.

## Gotchas

- `.ignoresSafeArea()` on a container moves content under the notch; apply it to the background only (SW-04).
- `.font(.system(size:))` doesn't scale (SW-03). `.font(.system(.body, design: .rounded))` does.
- `Button` with `.onTapGesture` instead of an action loses VoiceOver activation and the pressed state.
- A `ScrollView` + `VStack` "list" loses lazy loading, swipe actions and accessibility (SW-05).
- Fixed `.frame(height:)` on text clips at large sizes.
- Custom tap targets smaller than 44pt need `.contentShape(Rectangle())` and padding (F-18).
- Colour literals look right in light mode and wrong in dark (SW-06).

## How the gates apply

- Web-only gates (F-10 to F-15) don't apply; F-16 to F-20 do. F-01 to F-09 apply as written, with VoiceOver in place of the keyboard for F-03.
- R-03: `.body` or larger for reading text. R-15: native components. R-18: SF Symbols.
- R-12 maps to app size and launch time: no heavy dependencies for small features.
- Verify in previews (all states, AX5, dark mode) and, when possible, in the simulator with VoiceOver and Accessibility Inspector.
