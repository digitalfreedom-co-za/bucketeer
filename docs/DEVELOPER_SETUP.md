# Bucketeer — Developer Setup

How to take a fresh clone of this repository to a running Bucketeer
binary on your Mac. The legal binary distribution path is the Mac App
Store; what's below is the developer / contributor workflow.

---

## 1. Prerequisites

| Tool | Minimum | Used for |
|---|---|---|
| **macOS** | 15.8 | Runtime (deployment target of every target and of BucketeerCore) |
| **Xcode** | Project verified with 27.2 | Build the host app and extension, including Icon Composer assets |
| **Swift toolchain** | 6.0 | `swift test` for the Core package |
| **Apple Developer account** | Free for local debug, paid for shared App Group / Keychain / IAP work | Code signing for any signed run |
| Optional: **jq, python3** | system-default | The legal-doc and translation merge scripts use both |

The repository ships no Homebrew dependency. Everything else is Swift
Package Manager (`Bucketeer.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`).

---

## 2. Clone + first build

```bash
git clone https://github.com/digitalfreedom-co-za/bucketeer.git
cd bucketeer

# Resolve packages once. Xcode does this automatically on open;
# CLI builds need it explicit.
xcodebuild -resolvePackageDependencies -project Bucketeer.xcodeproj

# Debug build, no code signing (fastest, fine for unsigned runs):
xcodebuild build \
  -project Bucketeer.xcodeproj \
  -scheme Bucketeer \
  -configuration Debug \
  -destination 'generic/platform=macOS' \
  CODE_SIGNING_ALLOWED=NO
```

Or open `Bucketeer.xcodeproj` in Xcode and Cmd+R.

The product lands at:
`~/Library/Developer/Xcode/DerivedData/Bucketeer-*/Build/Products/Debug/Bucketeer.app`.

---

## 3. Run the tests

Tests exist only where they pay for themselves: formulas, business
rules and flows, plus off-screen renders of every screen. No blanket
suites.

### Core package

`BucketeerCore` is a local Swift package with an SPM test target
(Swift Testing: `import Testing`, `@Test`, `#expect`).

```bash
swift test --package-path BucketeerCore --filter SyncPlanner
```

### Host app (`BucketeerTests`)

An XCTest bundle **without a test host**: it compiles the host sources
(everything in `Bucketeer/` except `App/BucketeerApp.swift`) and the
string catalog, so running it never launches Bucketeer.app.

```bash
xcodebuild -project Bucketeer.xcodeproj -scheme Bucketeer \
  -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO \
  -only-testing:BucketeerTests/MountControllerTests test
```

- `*RenderTests` render each screen and sheet in empty / populated /
  error states into an off-screen window that is never shown, check the
  key content with Vision OCR and keep failed renders as XCTest attachments.
- `AppContainer(configuration:)` with `.inMemory` stores, an in-memory
  Keychain (`InMemoryKeychain`) and object store (`InMemoryS3Browser`,
  shared with the Core tests) keeps tests away from real data, the
  Keychain and real accounts.
- Two tests need a separate signed macOS test application registered with
  Launch Services. The unhosted `xctest` tool skips both explicitly.
  Run `SheetRenderTests/testPaywallWithStoreKitProducts` and
  `EntitlementPurchaseTests/testLifetimeImmediatelyReplacesTrialAndSurvivesRestore`
  separately with that host. Give the runner its own bundle identifier
  and use the test bundle's local StoreKit configuration. The second test
  needs a window for StoreKit even with purchase dialogs disabled.
  Check the runner's execution and skip counts. An unsigned CI run on
  its own does not verify purchases.
- The target is created by `scripts/add_test_target.rb`.

The pull request workflow runs Core, builds the unsigned Mac app and
runs the unhosted bundle on `macos-26`. A separate workflow invokes the
organization's commit policy. Signing and distribution use Xcode Cloud.

---

### App icon and build identification

Edit `Bucketeer/AppIcon.icon` in Icon Composer. Keep the cloud, bucket
and handle in separate SVG layers. Run the following from the repository
root with a full Xcode installation selected (verified with Xcode 27.2).

```bash
swift scripts/generate_app_icon.swift
sh ci_scripts/ci_pre_xcodebuild.sh
```

The generator renders the default macOS appearance at 1024 pixels and
writes all ten sizes listed in `AppIcon.appiconset/Contents.json`.
Pass an output directory to compare the exports without updating the
catalog. Inspect the icon at 16 and 32 pixels and in dark and tinted
appearances before committing the source and fallback PNGs together.

Xcode Cloud's post-clone script records the branch and short commit in
the app plist. Double-click the icon in About to show the build source.
An unstamped checkout displays `local build`.

## 4. Daily build commands

Aliases that pay off if you build often:

```bash
# Build, no code signing (unsigned binary, fastest):
bktbuild() {
  xcodebuild build \
    -project ~/Developer/projects/bucketeer/Bucketeer.xcodeproj \
    -scheme Bucketeer -configuration Debug \
    -destination 'generic/platform=macOS' \
    CODE_SIGNING_ALLOWED=NO
}

# Quick Core test loop:
bkttest() {
  ( cd ~/Developer/projects/bucketeer/BucketeerCore && swift test )
}

# Codex-style multi-agent review of the unstaged diff:
bktreview() {
  ( cd ~/Developer/projects/bucketeer
    codex exec --skip-git-repo-check "Review the unstaged diff for correctness, production-readiness, Apple guidelines, dead code." )
}
```

---

## 5. Scheme situation

One shared scheme is committed:
`Bucketeer.xcodeproj/xcshareddata/xcschemes/Bucketeer.xcscheme`, so
`-scheme Bucketeer` is canonical. It builds the app, its Test action
runs `BucketeerTests`, and only its Debug Run action carries the
StoreKit configuration (section 8). Profile and Archive use Release
without it.

There's a leftover `S3 Browser.xcscheme_^#shared#^_` entry in
`xcuserdata/.../xcschememanagement.plist` from before the rename. No
actual scheme file backs it — ignore it.

---

## 6. App-Sandbox-aware testing tips

The App is sandboxed even in Debug. Practical implications when you
run from Xcode:

- **Account credentials** live in the shared access group of the
  data-protection keychain, which host and File Provider extension
  both read. That keychain needs a signed build with the shared group
  provisioned; unsigned builds get `errSecMissingEntitlement` (-34018)
  when saving an account. Credentials that earlier builds stored in
  the file-based login keychain are copied over at launch.
- **Local-folder sync** asks for security-scoped bookmarks via
  NSOpenPanel. Bookmarks resolved from the previous session will
  surface `isStale` if you've moved the folder — the engine throws
  `sandboxAccessDenied` so you re-pick.
- **Preview cache** lives in `~/Library/Containers/za.co.digitalfreedom.Bucketeer/Data/tmp/BucketeerPreviews/`
  while debug-running.
- **App Group SwiftData store** lands at
  `~/Library/Group Containers/group.za.co.digitalfreedom.bucketeer/Bucketeer.store`
  once the entitlement is provisioned; otherwise the fallback path
  inside the sandbox container is used (see
  `AppContainer.resolveStoreURL`).

---

## 7. Working on the File Provider extension

The host-side code, MountController, ExtensionContainer, resolvers
and entitlements file are all in the tree. The extension **target**
itself is the only piece not committed to the project — adding an
appex target via raw `project.pbxproj` editing is fragile, so the
manual Xcode step is documented in `PHASE_9_SETUP.md`. Follow that
file when you want to bring the mount feature to life.

---

## 8. StoreKit testing

The paywall uses StoreKit 2 with two non-consumable IAP products, both
of which must exist in App Store Connect before TestFlight or
production builds will see them:

- `za.co.digitalfreedom.bucketeer.pro.lifetime` (paid, Family Sharing on)
- `za.co.digitalfreedom.bucketeer.pro.trial` (price Free, Family Sharing off)

Local testing uses `Bucketeer/Bucketeer.storekit`, which the shared
scheme's Debug Run action references (Edit Scheme → Run → Options →
StoreKit Configuration). Reset the local entitlement via Xcode → Debug →
StoreKit → Manage Transactions during runs.

The file uses the App Store Connect product IDs and mirrors the German
Lifetime price of €24.99. StoreKit supplies the local price on the
paywall and in the trial terms. Apple calculates prices for the other
storefronts automatically. Leave the trial price at zero.

- Localization locales must be full identifiers (`en_US`, `de_DE`).
  With bare `en` / `de` the local StoreKit server returns zero
  products, and the paywall only shows "Buy Bucketeer Pro".
- The file is excluded from the app target's membership in
  `project.pbxproj` (exception of the synchronized `Bucketeer` folder),
  so it never lands in the app bundle. The test bundle keeps it.

`SheetRenderTests.testPaywallWithStoreKitProducts` renders the paywall
with these products off screen (also the source of the in-app purchase
review screenshot). storekitagent refuses an `SKTestSession` for the
`xctest` tool itself, so the test skips under `xcodebuild test` and
needs a runner process with its own bundle id.

The trial is not stored locally. It runs for 14 days from the trial
transaction's original purchase date (`ProAccessResolver` in Core). To
test it again, delete the trial transaction in Manage Transactions; to
test the expiry, change the transaction's purchase date there.

### App Store screenshot demo mode

Debug builds contain a demo mode for the App Store screenshots
(`Bucketeer/Services/ScreenshotDemo/`, compiled out of Release). It
switches on only when **both** hold: the bundle id is
`za.co.digitalfreedom.Bucketeer.qa` (a re-signed copy of the Debug
build with its own sandbox container) and the app is launched with
`-BucketeerScreenshotDemo YES`. It then uses in-memory stores and an
in-memory Keychain, runs no launch work, seeds the JSON file given by
`-BucketeerDemoSeed <path>` and opens the screen named by
`-BucketeerDemoScreen` (`01_browser` … `09_pro`, `paywall`) in a
1440 × 900 pt window on a Retina display, in light appearance.

Each `syncJobs` entry should supply integer `completed`, `failed` and
`planned` counts, plus optional `moveDeleteFailures`, for example
`"completed": 12, "failed": 3, "planned": 14, "moveDeleteFailures": 2`.
The `failed` total already includes source deletion failures. These
counts use the same localized summary formats as real sync runs.
Legacy `lastRunSummary` strings still decode and display verbatim when
the three counts are absent; replace them with counts before localized
screenshot recaptures. Counts take precedence if both forms are present.

---

## 9. Adding a new language

The interface uses `Bucketeer/Resources/Localizable.xcstrings`.
Shortcut phrases use `AppShortcuts.xcstrings`. The app bundle declares
21 localizations through `InfoPlist.strings`.

`cs`, `da`, `de`, `el`, `en`, `en-GB`, `es`, `fi`, `fr`, `hu`, `it`, `ja`, `ko`, `nb`, `nl`, `pl`, `pt-BR`, `pt-PT`, `ru`, `sv`, `tr`.

To add another language:

1. In Xcode, open the catalog file, click **+** at the bottom-left to
   add the new locale. Xcode marks every key untranslated.
2. Translate. The catalog UI shows untranslated counts and lets you
   filter by state.
3. Add a matching `<lang>.lproj/InfoPlist.strings` with
   `CFBundleDisplayName = "Bucketeer";`
4. Verify by building the host with the new locale set in
   `Run → Options → App Language`.

The German UI never genders — generic masculine throughout. Same rule
mirrors to other locales.

---

## 10. Useful entry points

| What you want to look at | Where |
|---|---|
| End-to-end architecture diagrams | `docs/ARCHITECTURE.md` |
| Per-phase changelog | `CHANGELOG.md` |
| File Provider manual setup | `PHASE_9_SETUP.md` |
| App Store metadata draft | `docs/APP_STORE_METADATA.md` |
| Composition root | `Bucketeer/Services/AppContainer.swift` |
| Sync engine | `Bucketeer/Services/Sync/SyncEngine.swift` |
| BucketeerCore public surface | `BucketeerCore/Sources/BucketeerCore/` |
| All legal docs | `Bucketeer/Resources/Legal/` |
| Contributing rules | `CONTRIBUTING.md` |
