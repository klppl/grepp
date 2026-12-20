---
name: lansera
description: "Release the owner's Apple apps: macOS apps outside the store (Developer ID signing, notarisation, stapling, a zip or dmg on a GitHub release) and iOS or macOS apps to App Store Connect (archive, export, upload). Bumps version and build, writes What's New from git history in plain user language, and runs an App Store review-risk check before submitting. Use when asked to release, notarise, publish, submit or write release notes for a Swift app."
license: Lagom (see LICENSE in the repo root)
metadata:
  version: "0.1.0"
---

# lansera

Lansera is Swedish for "launch". It takes an app from a green build to something people can download, without the steps the owner forgets once a year.

Publishing is outward-facing. **Ask before each of these, every time:** uploading to App Store Connect, submitting for review, creating or publishing a GitHub release, and pushing a tag. Everything before them (building, signing, notarising, writing notes) needs no confirmation.

## 1. Look

- **Kind of app:** a SwiftPM package wrapped into a `.app` by a script (the owner's menu-bar apps), or an Xcode project (often generated from `project.yml` with `xcodegen`).
- **Route:** outside the store (GitHub release) or App Store Connect. The README usually says. A Mac app that needs the accessibility API, global key events or free file access usually can't be sandboxed, so it ships outside the store.
- **The project's own release tooling first:** `scripts/release.sh`, `build-app.sh`, `build-dmg.sh`, a `justfile`, `APP_STORE.md`. Follow them; this skill fills gaps, it doesn't replace them.
- **Versions:** the current marketing version (`CFBundleShortVersionString` or `MARKETING_VERSION`) and build number (`CFBundleVersion` or `CURRENT_PROJECT_VERSION`), and the last release tag (`git describe --tags --abbrev=0`).
- **Credentials:** read `~/DEV/infra-config/credentials.md` for the notarisation keychain profile and any App Store Connect API key. Check they exist on this machine (`security find-generic-password -s <name>` shows metadata only); never print them. Signing identities: `security find-identity -v -p codesigning`. Team ID `PGX5N2V7WQ`.

## 2. Check

- The done checks from snickra pass (`swift build` / `swift test`, or `xcodebuild` build and test), on a clean checkout of what will be released: `git status` clean, on the default branch, pushed.
- For App Store submissions, walk [references/review.md](references/review.md) and fix or report every failing item before uploading.

## 3. Version

- Marketing version: patch for fixes, minor for features, major when the owner says so. Ask if unsure.
- The build number always goes up, even for a resubmission of the same version.
- Change both where the project keeps them (the build script, `project.yml`, the Info.plist) and nowhere else.

## 4. What's New

Write the release notes from git, not from memory:

1. `git log --no-merges --pretty='%h %s' <last tag>..HEAD`, and `git diff --stat <last tag>..HEAD` for what was touched.
2. Keep only what a user would notice: new features, changes in behaviour, fixes for problems people could hit, speed they can feel. Drop refactors, dependency bumps, CI, build scripts and internal logging.
3. One short sentence per item, starting with a verb, in plain language, grouped as new, improved and fixed when there are several. No ticket numbers, file names or jargon ("API", "refactor", "crash log").
4. Write in each language the listing uses (Swedish and English for most of the owner's apps), in the voice of the app's README. No hype words.
5. Check each line maps to a real commit, and show the draft to the owner. When a commit's user impact is unclear, ask.

The same text goes into the GitHub release body or the App Store "What's New" field.

## 5a. Outside the store (GitHub release)

1. Build the release `.app` with the project's script, signed with the **Developer ID Application** identity and the hardened runtime (`codesign --force --options runtime --timestamp --sign "Developer ID Application: …"`), entitlements only as needed.
2. Verify the signature: `codesign --verify --deep --strict --verbose=2 <App>.app`.
3. Package: `ditto -c -k --keepParent <App>.app <App>.zip`, or the project's dmg script.
4. Notarise: `xcrun notarytool submit <file> --keychain-profile <profile> --wait`. On failure, `xcrun notarytool log <id> --keychain-profile <profile>` says why.
5. Staple: `xcrun stapler staple <App>.app` (or the dmg), re-zip if you zipped before stapling, and check with `spctl -a -vv <App>.app` (expect "Notarized Developer ID").
6. **Ask**, then tag (`git tag v<version>`, `git push origin v<version>`) and create the release: `gh release create v<version> <files> --title "<App> <version>" --notes-file <notes>`.
7. If the README links to `releases/latest/download/<file>`, keep the asset name the same so the link keeps working.

An app that isn't notarised yet (its README tells people to click "Open Anyway"): suggest notarising it, and update the README's install section when it is.

## 5b. App Store Connect

1. Regenerate the project if it uses `xcodegen`. Archive: `xcodebuild -scheme <Scheme> -configuration Release -archivePath <scratch>/<App>.xcarchive -destination 'generic/platform=iOS' archive` (or `generic/platform=macOS`).
2. Export with an `ExportOptions.plist` (`method` `app-store-connect`, `teamID` `PGX5N2V7WQ`, `destination` `export` to check first, `upload` to send): `xcodebuild -exportArchive -archivePath … -exportOptionsPlist … -exportPath …`.
3. **Ask**, then upload (export with `destination` `upload`, or Transporter, or Xcode's Organizer, whichever the owner prefers).
4. The listing text (name, subtitle, description, keywords, promotional text, review notes) lives in the repo if the project has a file for it (`APP_STORE.md`); update it there and give the owner the fields to paste. This skill doesn't fill in App Store Connect forms unless a tool for it is available and the owner asks.
5. **Ask** before submitting for review. Tag the release once the build is submitted.

## Hand-back

- Version and build released, and where (release URL, or "uploaded, waiting for processing" / "submitted for review").
- Checks run: tests, signature, notarisation and Gatekeeper results, the review check.
- The What's New text as published.
- Not done: steps the owner still has to take in App Store Connect, unanswered review-check items, README updates.
