# App Store review check

Walk this before uploading a build for review. Each item is pass, fail or not applicable; report failures with where they are. Apple's rules change: when an item matters and you're unsure of the current rule, say so and point to the current App Review Guidelines instead of guessing.

## The app is finished

The most common rejection is an app that looks incomplete.

- It launches on a clean install and every screen is reachable; no buttons that do nothing, no dead ends.
- No placeholder text, `TODO` visible to users, lorem ipsum, test servers or debug menus in the release build (`#if DEBUG` blocks only hide developer tools).
- No `print()` left in shipping code; logging through `Logger`.
- No network: it says so and recovers, instead of hanging or showing an empty screen.
- Links to support, privacy policy and any terms load.

## The reviewer can use it

The owner's apps often depend on something the reviewer doesn't have: a self-hosted server, a Mac companion app, a paired device.

- Review notes explain, step by step, how to reach the app's main feature.
- If the app needs a server or an account, provide a working demo server or demo account for the review, and say how long it will stay up. Without one, expect a rejection for an app that can't be tested.
- If a feature needs hardware or another app, include a short screen recording link in the notes.

## Privacy

- A `PrivacyInfo.xcprivacy` in the app target. It declares every "required reason" API the app or its packages use (common ones: `UserDefaults`, file timestamps, system boot time, disk space) with an approved reason, the data the app collects, and whether it tracks. Packages that ship their own manifests are fine.
- The App Privacy answers in App Store Connect match what the app really does. "No data collected" only if that's true, including crash reporting and anything sent to the owner's server.
- A privacy policy URL, in App Store Connect and reachable from inside the app.
- Permission prompts have a purpose string that says why in plain words. A screen shown before a system prompt uses a neutral button ("Fortsätt", "Continue"), not one that answers for the user ("Allow", "Enable").
- Data sent to an AI service or other third party: the user is told what goes where and agrees first.
- If the app has accounts, it can delete the account from inside the app.

## Encryption and network

- `ITSAppUsesNonExemptEncryption` is set in the Info.plist. Only HTTPS through the system: `NO`. The app does its own encryption (end-to-end encrypted content, custom crypto): it is likely not exempt from the export rules; ask the owner and point to Apple's export compliance documentation, don't pick the answer yourself.
- No `NSAllowsArbitraryLoads`; any App Transport Security exception has a reason.

## Entitlements and targets

- Only the entitlements the app uses; push only if it sends push, App Groups named `group.se.klippel.<app>`.
- The explicit bundle ID `se.klippel.<app>`.
- The device family matches what the app supports. An iPhone-only app must not declare iPad (in `project.yml` or `TARGETED_DEVICE_FAMILY`), or App Store Connect will ask for iPad screenshots. The reviewer may still run it on an iPad in compatibility mode, so it must not break there.
- Mac App Store: sandboxed, with only the sandbox exceptions it needs.

## Purchases (only if the app sells something)

- StoreKit 2, purchases verified, a way to restore purchases.
- The paywall shows the full price and period most prominently, any trial and what it costs after, and links to terms and privacy policy.
- Every in-app product has a review screenshot and notes, and is attached to the same submission as the app version the first time.

## The listing

- Name and subtitle: at most 30 characters each. Keywords: at most 100 characters, comma-separated without spaces, not repeating words from the name. Promotional text: at most 170 characters, editable without a new build.
- Screenshots show the real app at the sizes App Store Connect currently asks for, with no other platforms' devices in them.
- The age rating questionnaire and the content rights question are answered; both block submission silently if missing.
- Support URL and privacy policy URL load.
- What's New is in plain user language (see the SKILL.md step).

## Report

```
App Store check: <App> <version> (<build>)
Fail (must fix): - item · where · what to do
Warn (risk of rejection): - item · why
Not applicable: <sections skipped>
Review notes draft: <the text for the reviewer>
```
