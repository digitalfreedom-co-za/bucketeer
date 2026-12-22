# Changelog

All notable changes to Bucketeer. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Dates are
Europe/Berlin local time. This is the developer-facing changelog; the
user-facing **What's New** copy for each App Store release lives in
`docs/APP_STORE_METADATA.md`.

The first planned Mac App Store release is **1.0**. Everything
before that is internal phase work on the `development` branch.

---

## [Unreleased] — `development` branch

### Release candidate
- First launch shows how to connect storage and where to find saved
  credentials. The account sheet puts all nine provider options in view.
- A Lifetime purchase now replaces an active trial immediately. Refunded
  purchases stay revoked if StoreKit delivers an older copy again.
- The Pro sheet explains how the optional trial ends. Sync results and
  version dates have more room in the Mac interface.
- The app and website share the reviewed English and German legal texts
  and current mailing address.
- Bucketeer Pro Lifetime is a one-time purchase with Family Sharing.
  Germany sets the €24.99 base price. The paywall shows the local
  App Store price. The optional 14-day trial stays free.
- Account edits and connection tests check for missing credentials even
  when the saved Keychain item is unavailable (#89).
- Unmounting requests preservation of unsent Finder changes. Bucketeer
  offers to show the recovery folder and blocks account deletion while
  a bucket is mounted (#90).
- Browser confirmations keep their original destination if a deep link
  changes the active account or bucket (#91).
- The new app icon uses a gold bucket, a steel handle and a cloud.
  Icon Composer supplies the layers and the ten classic macOS sizes.
- Settings opens the support form in the app. Double-clicking the About
  icon reveals the branch and commit for builds stamped in Xcode Cloud.

### Safe mirror deletes (#80)
- A sync job with a local folder leaves dot paths (`.htaccess`,
  `.well-known/…`) out on both sides, as the folder walk does: a
  mirror no longer deletes them remotely or downloads them unseen.
  Files hidden only by the Finder flag are now synced like any other,
  so their remote copies are no longer mirror orphans either.
- Mirror deletes on S3 and Azure remove an orphan only while it still
  has the ETag it was listed with: sent as `If-Match` where the
  provider enforces it, otherwise checked with a HEAD right before the
  delete. An orphan changed in the meantime, local or remote, is
  reported as kept in the run summary instead of as a failure.

### Trash restore keeps newer objects (#79)
- Restoring from the trash only creates the object (`If-None-Match: *`,
  or a HEAD right before on providers that ignore the condition). When
  a newer object took the key since the delete, it stays untouched and
  the cached copy is uploaded next to it as
  `<name> (conflict <date> <tag>).<ext>`; the Trash window says so. The
  trash entry is removed only after the upload succeeded.

### Turkish UI (#72)
- The app UI is localised in Turkish (tr): every string catalog (app,
  BucketeerCore, App Shortcuts, hardware key), `tr.lproj`
  InfoPlist strings and the in-app help. Terms follow the Turkish
  store texts in `docs/APP_STORE_METADATA.md`. 21 UI locales in total.

### Encryption content type (#45)
- Encrypted uploads, including trash restores of encrypted objects,
  are stored as `application/octet-stream` instead of the plaintext's
  MIME type, on S3 and Azure. Unencrypted uploads keep their type.
- An interrupted encrypted restore that was started with the old
  type is not resumed: its multipart upload is aborted and restarted.
- README, in-app help and App Store copy state that object names,
  keys (paths) and sizes are not encrypted.

### Encryption (#39)
- Encrypted uploads and downloads of large files no longer load the
  whole file into memory. New objects use envelope version 0x02:
  1 MiB segments, each AES-256-GCM sealed under a per-object subkey
  (HKDF-SHA256 with a random salt), with nonce and AAD binding the
  header, the segment index and a final flag, so truncated, reordered
  or extended objects fail authentication. Version 0x01 objects still
  decrypt. A 1 GiB round trip peaks at about 25 MB resident memory.
- Downloads decrypt segment by segment into a sibling file that
  replaces the download only after the last segment authenticated.
- Encrypted uploads seal into a private temp folder that is removed
  whatever the outcome and
  run off the transfer actor. They use the multipart path that aborts
  on failure instead of the resumable one, whose checkpoints could
  never match a freshly sealed file and stranded parts on the server.
- Byte-level format of both versions: `docs/ARCHITECTURE.md` § 6.4.

### Hardware-key preview out of Release (#33)
- `HardwareKeyAvailability`, `HardwareKeySettings`, `HardwareKeyView`
  and the matching `AppContainer` properties compile only in Debug, so
  Release builds neither link CryptoTokenKit nor create the preview.
- The preview's strings moved to `HardwareKey.xcstrings`, which the
  Release configuration excludes from the app bundle.
- The privacy manifest and the open-source notices no longer list the
  hardware-key preference or CryptoTokenKit.

### Release review (2026-11-12)
- Settings → Security (hardware-key technical preview) is hidden in
  Release builds until v1.1 (#26).

### Release review (2026-11-05)
- A sync into a local folder no longer replaces a folder with a file of
  the same name. The folder walk skips hidden files, so a folder holding
  only hidden files (`.env`, `.git`) looked empty to the planner, and the
  downloaded file replaced it together with its contents. The file is
  now reported as failed and the folder stays. The replacement is a
  single `rename(2)` beside the destination, which refuses a folder
  itself, so a folder created while the file is being placed survives
  as well. A file the sync overwrites keeps its permissions, so a
  `0600` file stays private and a script stays executable.
- A mirror job deleting in a local folder removes a file only while it
  is still the file that was listed: one saved since, or a folder that
  took its name, stays and is counted as failed. Deleted files go to the
  Trash, as a move job's local sources already did, instead of being
  removed for good.
- A bucket mounted in Finder during the trial turns read-only once the
  trial ends, also while the app is not running, instead of staying
  fully usable. The mount stays, so
  Finder changes not uploaded yet are not dropped, and files stay
  readable; creating, changing, renaming and deleting files needs Pro.

### Provider compatibility (2026-11-04)
- Request conditions (If-Match, If-None-Match, copy-source-if-match) are
  sent only to providers that document or were tested to enforce them:
  AWS all, Cloudflare R2 on single uploads and copies, DigitalOcean
  Spaces on copies. Everywhere else the app compares the object with a
  HEAD right before the request. On Civo, saving an edited file no
  longer always ends in a conflict copy (Civo refused If-Match even when
  it held), and create-only uploads, folder deletes, moves and renames
  no longer rely on conditions Civo ignores.
- Uploads always send complete, signed request bodies; the streamed
  `aws-chunked` parts Civo rejects are gone.
- Files above 78 GiB (S3) and 390 GiB (Azure) upload in larger parts
  instead of failing at the part limit; objects above 5 GB are copied in
  ranged parts, so renaming, moving, restoring a version and editing
  metadata work for them. Every part is bound to the version that was
  read (version ID, copy-source condition, or a ranged download with
  If-Match), so a source changed during the copy is never mixed into it;
  tags, Content-Language and Expires are kept. Where a provider offers
  none of these (Backblaze B2 and Wasabi without versioning, Storj,
  custom servers) such a copy is refused with an explanation instead.
  Editing the metadata of such an object no longer overwrites a version
  written meanwhile, restoring an older "null" version copies that
  version, and the copy keeps the properties of the version it read.
- AWS accounts in the China regions (cn-north-1, cn-northwest-1) use the
  `amazonaws.com.cn` endpoints.
- Cloudflare R2 always signs for region `auto`; region lists for AWS,
  Civo, Backblaze B2, Wasabi and DigitalOcean Spaces follow the
  providers' documentation.
- Shared links use the account's addressing style (virtual-host where
  the account uses it).
- Metadata editing works on R2 and B2, which have no object tags; the
  tag section is hidden there.
- Renaming a file in the browser never replaces an object that appeared
  under the new name and keeps a source that was written during the
  rename.

### Deferred data-safety fixes (2026-11-04)
- Sync jobs skip paths that cannot exist side by side on the
  destination (a file `a` next to `a/b`, letter case and Unicode
  variants) before any transfer starts, and report them as collisions.
- Deleting a folder in Finder removes each file only at the version the
  system was given; files Finder never saw, or that changed since, stay
  with their folders, and the delete is refused with a notification.
- A move from a local folder puts each source file in the Trash (after
  a coordinated move, so document apps save first) instead of unlinking
  it: an editor that still has the file open writes into the copy in
  the Trash. Where a volume has no Trash, the source stays and the move
  reports it as failed.

### Bucket-scoped keys and clearer sign-in errors (2026-11-04)
- Add/Edit Account has an optional "Bucket" field for S3 providers (the
  former "Default Bucket" setting, moved out of Advanced). With a bucket
  set, the connection test and the bucket list check only that bucket
  instead of listing all buckets, so keys limited to one bucket (common
  on Civo) work.
- Sign-in failures name their cause instead of "Authentication failed":
  credentials missing from the Keychain, an access key unknown in the
  chosen region (Civo keys only work in the region they were created
  in), a secret key that does not match, and a key that may not list
  buckets (asks for the bucket name).
- The connection test now reports these errors too; it used to show
  the raw provider error.

### Requires macOS 15.8 (2026-11-04)
- Bucketeer, its File Provider extension and BucketeerCore now require
  macOS 15.8, the latest macOS 15 release. Mount as Drive and Redeem
  Code are therefore always available; their version checks, fallback
  menu item and "requires a newer macOS" texts are gone.

### Never overwrite silently: sync, transfers, Finder (2026-11-04)
- A failed or cancelled download keeps the existing file: bytes land in
  a staging file on the destination's volume and replace the file only
  after the download and decryption succeeded.
- Sync jobs with a local source notice edits that keep the file size
  (size and modification date per file, stored in
  `BucketeerSyncFingerprints.store`).
- Move jobs and cross-account moves delete a source only while it is
  still the version that was copied; a source changed meanwhile stays
  and is reported.
- Sync jobs whose source and destination contain each other are refused
  before planning.
- Keys that would land on one local file (letter case, Unicode
  spelling, surrounding spaces are kept as they are) are skipped and
  reported instead of overwriting each other.
- The transfer list and auto-tagging each get their own update stream;
  auto-tagging no longer misses uploads. Cancelling a transfer finishes
  only after its worker stopped using the file.
- Account edits reach the Finder extension's credential caches; a
  lookup that was in flight during an edit can no longer bring back the
  old credentials or an outdated "not encrypted" answer.
- Finder: new files never replace an object created meanwhile (conflict
  copy instead); renames and deletes apply only to the version Finder
  knew; downloaded bytes always match the reported version. Each
  conflict appears in Notification Center.
- Finder edits and Open With saves of large S3 files are streamed as a
  conditional multipart upload instead of one in-memory PUT.
- Folder rows in the browser: delete, rename and cross-account copy
  now apply to everything in the folder.
- The move of the store into the App Group publishes only a complete,
  integrity-checked copy and retries on the next launch otherwise.

### Data-integrity fixes and cleanup (2026-11-04)
- Azure multipart uploads give their block IDs a per-upload session
  part. Blocks are staged per blob, so two uploads of the same blob
  (four transfer workers, or a second Mac) no longer overwrite each
  other's staged blocks and commit mixed content.
- Azure ranged downloads send `If-Match` with the ETag of the HEAD.
  A blob replaced during the download fails the transfer instead of
  producing a file assembled from two versions.
- Open With launch cleanup no longer deletes a crash survivor it could
  not move to recovery or could not read; the file and its session
  folder stay for the next launch. Clean folders are still removed.
- Removed unused code (parameters, functions, protocol requirements,
  imports) and reduced the test suite to business rules, flows and one
  render test per view.

### Export compliance (2026-11-02)
- `ITSAppUsesNonExemptEncryption` is `NO`. v1.0 is not offered in
  France, so no ANSSI declaration and no documentation are needed.
  US position unchanged: 5D992.c mass market under §740.17(b)(1),
  without CCATS and, since 86 FR 16482, without an annual report for
  an end-user app. `docs/EXPORT_COMPLIANCE.md` describes the steps
  if France is added later.

### Trial, Open With and Finder conflicts (2026-11-02)
- The Pro trial is a free non-consumable IAP
  (`za.co.digitalfreedom.bucketeer.pro.trial`). It runs 14 days from
  the trial transaction's original purchase date; nothing is stored in
  `UserDefaults`, and Restore Purchases restores it. The paywall shows
  the trial length, the fallback to the free tier and the Pro Lifetime
  price before "Start trial"; the button is hidden once the trial was
  used. `ProAccessResolver` (Core) replaces `TrialBookkeeping`.
- Open / Open With in the browser (double-click, context menu with an
  app list and "Other…"). The object is downloaded into a temp folder
  of the current launch and opened; saves are uploaded back after a
  2-second pause through the transfer queue, so encryption applies.
  The upload carries If-Match on the ETag the download was based on
  (S3 single PUT, Azure Put Blob / Put Block List). If the object
  changed or was deleted on the server, the save goes up as
  `<name> (conflict <date>).<ext>` and an alert says so. Temp files
  are removed when the editing app quits, when Bucketeer quits, and at
  launch. `OpenWithRoundTrip` (Core) holds the rules; new error case
  `BucketeerError.preconditionFailed`.
- Finder mount: a save from Finder is uploaded only while the server
  still has the version it was based on (HEAD compare of `baseVersion`
  against the current ETag, then If-Match on the write). Otherwise the
  edit goes up as a conflict copy, the item keeps the server version
  (Finder downloads it again) and the working set is signalled.
- Finder mount: `enumerateChanges` on the working set lists every
  folder Finder has opened again, diffs it against the last listing
  (`FinderChangeState` in Core, persisted per domain by the extension)
  and reports updated and deleted items; folder enumerators answer
  with `syncAnchorExpired` so the system lists them again. Refreshing
  a mounted bucket in the browser signals the working set.

### Review round 4 (2026-11-02)
**Data safety**
- Host and File Provider extension open the shared SwiftData store with
  one schema (`SharedStore`); the extension cannot save.
- Keychain legacy migration never deletes shared-group credentials.
- Sync jobs stop when a local source folder is missing or unreadable
  instead of treating it as empty (mirror deletes).
- Encryption key lookup failures fail the transfer instead of uploading
  plaintext; trash restore keeps envelopes intact; same-account copies
  between buckets go through download/upload when either side is
  encrypted; encrypted buckets cannot be mounted and mounted buckets
  cannot get a key; previews of encrypted objects are refused.

**Entitlements**
- The trial ends on time while the app runs; every sync start (manual,
  on-launch, interval, watch folder) checks the entitlement; a lapsed
  entitlement leaves menubar mode.
- Mount needs macOS 14.1 and says so in the menu and paywall.

**Correctness**
- Interval sync schedules actually run; on-launch jobs run once per
  launch; cancelled runs stay cancelled.
- Presigned S3 URLs encode the key once; resumable uploads recover from
  an expired multipart upload; bucket statistics count nested objects;
  metadata edits keep the storage class; Azure transport errors are
  translated.
- File Provider: synchronised enumerator delivery, cancellation reported
  as NSUserCancelledError, unknown parents rejected, Soto clients shut
  down on invalidate.
- `BucketeerError.unknown` messages were replaced by "Unexpected error."
  everywhere; list errors, mount errors and the empty-folder state are
  now shown; renaming onto an existing name is refused.

**Tests**
- New host test bundle `BucketeerTests` (no test host): off-screen
  renders of every screen, sync scheduling flows. Trivial and duplicate
  Core tests removed.

### Release-readiness audit round 3
**App Store compliance**
- Privacy manifest: the FileTimestamp reasons `B8FF.1` (not an Apple
  reason code) and `0A2A.1` (reserved for third-party SDK wrappers)
  replaced by `3B52.1` (user-granted files); `C617.1` / `DDA9.1` kept.
- File Provider extension ships its own `PrivacyInfo.xcprivacy`
  (FileTimestamp `C617.1` + `3B52.1`, no tracking, no collected data).
- Shortcuts / Siri intent titles, descriptions, parameter names and
  summaries translated into all 18 non-English catalog languages —
  they showed English in every locale.

**Correctness**
- Restore Purchases no longer reports an error when the user
  dismisses the App Store sign-in prompt.

**Tooling + docs**
- `scripts/preflight.sh` checks both entitlements files and both
  privacy manifests (existence + `plutil -lint`).
- README / metadata draft list the 20 shipped locales; release plan
  branch table matches the four Xcode Cloud workflows.

### Line-by-line audit round 2 + Apple-guideline compliance
Second full pass: every Swift file read completely across eight
parallel review batches plus a dedicated App Store Review
Guidelines audit; all findings verified before fixing, independent
counter-review on the changeset.

**App Store compliance**
- `com.apple.security.files.bookmarks.app-scope` entitlement added
  — `.withSecurityScope` bookmark creation (sync + watch folders)
  throws without it in signed builds; debug builds masked this.
- Export compliance corrected: `ITSAppUsesNonExemptEncryption` is
  now `YES` (client-side AES-256-GCM of user data is non-exempt);
  `docs/EXPORT_COMPLIANCE.md` rewritten to the 5D992.c mass-market
  self-classification incl. the annual BIS report duty the old doc
  wrongly denied.
- Paywall EULA/Privacy footer buttons were no-op stubs — now open
  the About window on the right section (2.1 completeness).
- Privacy manifest: PurchaseHistory collected-data entry removed
  (Apple's StoreKit processing is not developer-collected data);
  required-reason comments aligned with reality.
- Restore-purchases errors surfaced in Settings (was `try?`).
- VoiceOver labels for the image-only +/- buttons in the metadata
  sheet, translated in all languages.

**Correctness**
- `restoreVersion` was completely broken: percent-encoding the
  whole copy source turned `?versionId=` into a literal key lookup
  — every versioned restore 404ed. Key and version ID are now
  encoded separately.
- `TrialBookkeeping` high-watermark defeats backward clock
  rollbacks mid-trial (regression tests added).
- `BandwidthLimiter` on `ContinuousClock` — wall-clock regressions
  used to drive the token bucket negative and stall transfers.
- `S3ClientFactory.shutdownAll` snapshots before awaiting so a
  concurrent `client(for:)` can't leak an un-shut-down AWSClient.
- `S3ResumableUploader` maps raw Soto errors to `BucketeerError`.
- `SyncSchedule` rejects `interval<=0` (tight-loop guard);
  `MultipartUploadCheckpoint` snapshots filter legacy rows.
- `AzureSASBuilder` adds a backdated `signedStart` (clock skew).
- File Provider: folder rename disabled (would orphan descendants
  — capability removed + guarded), recursive delete now flushes in
  rolling ≤900-key batches (extension memory watchdog), staging
  file cleanup on post-download cancellation, `modifyItem`/HEAD
  errors mapped to `NSFileProviderError`.
- `MountController.unmountAll` continues past per-domain failures.
- `Transaction.updates` observer finishes only our product ID.
- Launch scavenger runs detached with a 1-hour age cutoff instead
  of synchronous directory IO in the `@MainActor` init.

**UI robustness**
- Share / cross-account-copy sheets capture account+bucket at
  presentation (blank-sheet crash window closed); presigned-URL
  sheet regenerates on stepper changes and uses generation tokens
  instead of dropping TTL changes; sync-job folder-picker errors
  are shown; `clearTerminal` moved onto the `Transferring`
  protocol; Keychain "not found" is distinguished from transient
  errors in account save/test (an error no longer degrades an edit
  into overwriting valid credentials); browser/activity view
  models got stuck-spinner and stale-result guards; MarkdownView
  discards non-web links (macOS error -50 insurance).

### Production-readiness review (full-app audit)
Full review across BucketeerCore, the host app and the File Provider
extension: four parallel review passes (correctness/concurrency,
security, host/UI silent failures, App Store readiness), every
finding verified against the code before fixing.

**Correctness**
- `S3Service.listVersions` now paginates `ListObjectVersions` —
  objects with more than 1000 versions were silently truncated.
- `S3ResumableUploader` rejects zero-byte files instead of trapping
  on the `1...0` part range (public-API hardening; the transfer
  manager never routes empty files there).
- `LocalFolderWatcher` guards its `FSEventStreamRef` with a lock —
  `@unchecked Sendable` no longer relies on every caller
  serialising `start()`/`stop()`/`deinit`.
- `SyncEngine` holds the security scope of watched folders for the
  watcher's whole lifetime instead of releasing it right after
  `start()`; `shutdown()` clears the pending-rerun bits so a
  shut-down engine can't be re-triggered from a stale defer.
- `TransferManager` marks a download `failed` when client-side
  decryption fails — previously the queue showed a green checkmark
  while the file on disk was still ciphertext.
- `CrossAccountCopyCoordinator` installs the staging-file cleanup
  before the download, so a failed first half no longer leaves the
  temp file behind until the next launch.
- File Provider enumerator cancels its in-flight listing on
  `invalidate()` and never touches the observer afterwards (Apple
  contract: observer calls after invalidation are undefined).

**Entitlement gates**
- Cross-account copy (context menu, multi-selection and drag &
  drop) now checks the `s3ToS3Copy` Pro entitlement and presents
  the paywall for Free users — it was advertised as Pro but never
  enforced.
- `RunSyncJobIntent` (Shortcuts/Siri) enforces the `syncEngine`
  entitlement — the intent surface previously bypassed the paywall.

**Security**
- Touch-ID reveal in the account sheet no longer falls through to
  plaintext when `canEvaluatePolicy` fails for reasons other than
  "no passcode set" — evaluation errors now deny the reveal.

**Localization — 20 languages**
- Ten new locales matching the Sommelio set: Czech, Danish, Greek,
  English (UK), Finnish, Hungarian, Norwegian Bokmål, Portuguese
  (Portugal), Russian, Swedish — full catalog translations plus
  per-locale `InfoPlist.strings` and `knownRegions`.
- Four broken keys fixed that rendered raw localization keys in the
  UI (`account.delete.confirm.message`, `detail.multi.count`,
  `encryption.delete.confirm.message`, `crossCopy.menu.start.multi`
  — the catalog held arg-less keys while the call sites interpolate
  arguments).
- Bucket-dashboard lifecycle/CORS labels localized (were hardcoded
  English).

**Build hygiene**
- `Info.plist` removed from Copy Bundle Resources via a
  file-system-synchronized exception set (App Store validation
  warning).
- Compiler warnings fixed: `nonisolated(unsafe)` on the sync-status
  pump, spurious `await` in `AutoTagCoordinator`, dead nil-
  coalescing in `S3Service.objectMetadata`.

### Documentation
- `docs/ARCHITECTURE.md` lands with eight Mermaid diagrams covering
  module composition, sync routing, sandbox lifecycle, File Provider
  sequence, entitlement state machine, account save flow, multipart
  transfer flow, and the developer.apple.com / App Store Connect
  provisioning topology.
- `docs/DEVELOPER_SETUP.md` clone-to-run guide.
- `CONTRIBUTING.md` per the design spec §13.2.

### Phase 14 — Pre-release hardening, audit follow-ups, polish
Captures everything between the v1.0 feature freeze (end of
Phase 13.16) and the development → main draft PR.

**External audits**: four rounds across the 13.x delta, 41 findings
addressed total.

- Round 1 (security-critical): 3 high, 3 medium, 2 low. CSE
  envelope AAD, EncryptionKeyStore validation + delete order,
  resumable-upload file fingerprint, trash plaintext-cache leak,
  cross-account server-side bypass on encrypted buckets,
  round-trip staging file location.
- Round 2 (remaining 13.x): 2 high, 12 medium, 5 low. Upload
  intent temp-file leak, watch-folder pending-rerun bit,
  activity-log overflow guards, bucket stats clamps + saturating
  add, deep-link exact-component-count, deep-link router route
  token, hardware-key timeout + weak-self exit, auto-tag
  observer exit, sync-engine bookmark equality, sync-engine
  shutdown method.
- Round 3 (post-Azure-parity): 3 high, 4 medium, 1 low. Azure
  Set Blob Properties RPC was missing (Content-* edits silently
  dropped), tag-load only treats 404 as empty, Spotlight
  per-account purge via tracked UserDefaults set,
  restoreVersion exhaustive copy-status switch, nanosecond +
  inode fingerprint, abort-multipart on fingerprint mismatch,
  xmlEscape strips XML-1.0 control scalars.
- Round 4 (post-detail-window): 2 high, 3 medium, 1 low.
  `SyncStatusBroker` multicasts `SyncEngine.statuses` so list +
  detail window no longer race the single AsyncStream iterator;
  `SpotlightIndexer.purgeAll` / `purgeAccount` only clear
  UserDefaults tracking on successful index deletion (do/catch,
  not `try?`); `AzureBlobObjectStore.copy()` validates +
  sanitises metadata keys/values; `saveMetadata()` does a HEAD
  first to preserve Content-Language and Content-MD5; XML tag
  values are no longer trimmed in `AzureListXMLParser`.
- Round 5 (post-broker): 3 medium. `SyncEngine` persists
  `lastRunAt` / `lastRunSummary` *before* publishing the
  terminal status so observers (the new detail window) never
  reload a stale snapshot. `AzureBlobObjectStore.saveMetadata`
  HEAD is no longer best-effort — failures throw rather than
  silently dropping Content-Language / Content-MD5 on the
  follow-up Set Blob Properties. New `isValidAzureMetadataName`
  + `isValidAzureMetadataValue` validators replace the generic
  HTTP-token check on metadata input so names with `-`, `.`, or
  non-ASCII values fail locally instead of round-tripping to a
  400 from Azure.

**Azure feature gaps**: snapshots (versions browser parity),
metadata + tags (Get/Set Blob Properties + Set Blob Metadata +
Get/Set Blob Tags via XML envelope). loadInsights still
featureNotSupported until the ARM management plane lands in v1.1.

**Per-account Spotlight purge**: per-account sub-domain layout +
UserDefaults-backed tracking set so purgeAccount targets one
account and purgeAll iterates every indexed sub-domain.
AccountListViewModel.delete wired in.

**SyncJobEntity**: AppEntity wrapping SyncJob + AccountQuery-
style EntityQuery. RunSyncJobIntent picks by stable id from a
typed list instead of matching by name.

**Brand icon**: scripts/generate_app_icon.swift renders a
Bucketeer-branded squircle (cloud-blue → navy gradient, white
bucket glyph with handle arc + upload chevrons) via raw
CGContext at exact pixel sizes per slot. All 10 AppIcon
assets regenerated correctly (the previous May-22 set was off
by 2× in every slot and would have failed App Store validation).
Re-runnable; `scripts/build/bucketeer-icon-master-1024.png`
gitignored as a build product.

**URL scheme registration**: Bucketeer/Info.plist with
CFBundleURLTypes for `bucketeer://` (Viewer role,
za.co.digitalfreedom.bucketeer.deeplink). pbxproj sets
INFOPLIST_FILE alongside the existing GENERATE_INFOPLIST_FILE
so Xcode merges the file keys with INFOPLIST_KEY_* + auto-gen
versions. Cold-launch from Safari / Mail / Terminal now
routes through DeepLinkRouter without an in-process App Event
handler fallback.

**Pre-release CI**: .github/workflows/ci.yml runs the
BucketeerCore suite + an unsigned Debug build on every push
and PR (macos-15, Xcode 16). ci_scripts/ for Xcode Cloud
(ci_post_clone.sh, ci_pre_xcodebuild.sh with SHIP_BLOCKER +
icon checks, ci_post_xcodebuild.sh). scripts/preflight.sh
mirrors the gates locally.

**Sync-job detail window**: dedicated
`bucketeer://sync/<jobUUID>` window renders identity, endpoints,
live phase + progress, Run Now / Cancel / Open-in-List action
row. Reloads the job snapshot from the store on terminal phase
transitions so lastRunAt / lastRunSummary refresh.

**Release plan**: docs/RELEASE_v1.0.md with the full 22-step
TestFlight smoke-test plan + branch flow + v1.1 backlog.

**Things bulk import**: scripts/bucketeer-things-import.py
opens a `things:///json` URL that creates a "Bucketeer v1.0
release" project with 19 to-dos covering every Xcode /
developer.apple.com / App Store Connect / Xcode Cloud /
TestFlight step that can't be automated, plus v1.1 follow-ups.

### Phase 13.16 — Hardware-key unlock (technical preview)
- `HardwareKeyAvailability` (`@Observable @MainActor`) wraps
  `TKSmartCardSlotManager.default`, enumerates slots, resolves
  each via a Sendable-safe continuation that captures only the
  `Bool` "card present" flag (not the non-Sendable
  `TKSmartCardSlot` reference). 2-second poll loop while the
  Security view is on screen.
- `HardwareKeySettings` (`@Observable @MainActor`) persists an
  opt-in `enabled` toggle + optional `preferredSlot` name to
  UserDefaults. Default off.
- Settings → **Security** tab lists every detected reader with a
  card-present indicator, the opt-in toggle, the preferred-slot
  picker, and a clearly-flagged Technical Preview notice — the
  full secret-reveal-gate replacement ships in v1.1 after a
  wider device-validation pass against multiple YubiKey / PIV
  combinations.
- AppContainer wires the settings store.
- 13 localised strings × 10 languages.

### Phase 13.15 — Client-side encryption per bucket
- BucketeerCore: `BucketEncryptionKey` Sendable struct (metadata
  only — the raw 256-bit key never crosses this boundary) +
  `BucketEncryptionKeyRecord` `@Model`. `EncryptionKeyStoring`
  protocol. `EncryptionKeyStore` (`@ModelActor`) stores SwiftData
  metadata + Keychain bytes atomically — Keychain rollback if
  the SwiftData write fails. Distinct Keychain service
  `…cse` so the existing connection-credential search doesn't
  surface BYOK keys.
- `BucketeerEnvelope` wire format: `BCKT` magic + version byte +
  3 reserved zeros + 12-byte AES-GCM nonce + ciphertext + 16-byte
  GCM tag. `seal` / `open` / `looksEncrypted` API powered by
  CryptoKit. `EncryptionError` enum for typed failures.
- 6 envelope tests (round-trip, header layout, wrong-key auth
  fail, garbage reject, prefix detection, tamper detection).
  Core test count: **124**.
- Host: `BucketEncryptionGate` (`actor`) caches key lookups for
  30 s so multipart uploads don't hammer the store. Invalidated
  on key create / delete.
- `TransferManager` now optionally takes the gate. On upload:
  seals the file into a sandboxed temp envelope and rewrites
  `QueuedItem` so single-PUT / Soto multipart / resumable
  upload all see the encrypted file. On download:
  `finalizeDownloadDecryption(item:)` runs at every completion
  site, detects the `BCKT` prefix, fetches the key, and
  rewrites the file in place. Failed decrypt logs to the
  activity log and leaves the envelope on disk.
- `EncryptionKeysViewModel` + `EncryptionKeysView` Settings tab
  with create / delete + an explicit warning about key loss.
- AppContainer wires a new host-only
  `BucketeerEncryptionKeys.store` SwiftData container.
- 16 localised strings × 10 languages.

### Phase 13.14 — Cross-account copy / move
- `CrossAccountCopyCoordinator` (`@MainActor`) routes a multi-key
  copy with two strategies, picked automatically:
  - **Server-side `CopyObject`** when source + destination accounts
    share an endpoint (same provider family + region / custom URL).
    No bytes cross the user's network.
  - **Local round-trip** otherwise — download to a sandboxed temp
    file via `TransferManager.enqueueDownload` →
    `awaitCompletion`, then upload to the destination, then
    cleanup. Defers all retry / progress to the existing
    transfer pipeline.
- Activity log records one row per object (success or failure).
- `CrossAccountCopySheet` picks destination account + bucket +
  prefix, keep-source toggle, and shows a strategy badge (green
  bolt for server-side, orange double-arrow for round-trip) so
  the user knows what's about to happen.
- Browser context menu gains **Copy to other account…** for
  single + multi selections, gated on having ≥ 2 configured
  accounts. AppContainer wires the coordinator.
- 18 localised strings × 10 languages.

### Phase 13.13 — Spotlight indexing (opt-in)
- `SpotlightIndexer` (`@MainActor`) wraps `CSSearchableIndex` with
  `indexPage(account:bucket:objects:)`, `purge(accountID:)`,
  `purgeAll()`. Each indexed item's `uniqueIdentifier` is the
  `bucketeer://object/…` deep link, so a Spotlight click hands the
  App back the same URL an external `open` would deliver — routing
  is the existing deep-link path.
- `SpotlightSettings` (`@Observable @MainActor`) holds an opt-in
  toggle in UserDefaults, **off** by default. Privacy-first: turning
  it on is an explicit decision to make object filenames + bucket /
  account context searchable system-wide. Object contents are never
  indexed.
- `BrowserViewModel` indexes every loaded page when the toggle is
  on (no-op otherwise).
- Settings → Transfers tab gains a **Spotlight** section. Turning the
  toggle off purges the entire Bucketeer domain from the index.
- `DeepLinkAwareContent.onContinueUserActivity(CSSearchableItemActionType)`
  routes Spotlight clicks back through `DeepLinkRouter`.
- 3 localised strings × 10 languages.

### Phase 13.12 — App Intents (Shortcuts / Siri)
- AppContainer gained a `nonisolated(unsafe) static var shared`
  set in `BucketeerApp.init` so App Intents — which run inside the
  host process — can reach the live services without rebuilding
  SwiftData / Keychain access.
- `Bucketeer/Services/AppIntents/`:
  - `AccountEntity` (`AppEntity` wrapping `S3Account`) + `AccountQuery`
    feeds Shortcuts' parameter picker from the live `AccountStore`.
  - `AppIntentsBridge` singleton facade polls `AppContainer.shared`
    up to 5 s on cold-launch and exposes `accounts()` + `liveAccount(for:)`.
  - `ListBucketsIntent` → returns `[String]` bucket names.
  - `GeneratePresignedURLIntent` → account + bucket + key + TTL
    minutes (clamped 1…10 080) → `URL`.
  - `UploadFileIntent` → `IntentFile` + account + bucket + key →
    queues via `TransferManager`, returns the transfer ID.
  - `RunSyncJobIntent` → matches a saved job by name, calls
    `SyncEngine.runNow`, returns the confirmed name.
  - `BucketeerShortcuts` (`AppShortcutsProvider`) binds all four
    intents to Siri / Spotlight invocation phrases with SF Symbols.
- All four intents work with macOS 14's App Intents runtime and
  default `openAppWhenRun = true` so cold invocations launch the
  App.
- No new tests: intents require a live container to be meaningful.

### Phase 13.11 — `bucketeer://` URL scheme
- BucketeerCore: `BucketeerDeepLink` Sendable enum with six cases —
  `account`, `bucket` (incl. optional prefix), `object`, `syncJob`,
  `activity`, `trash`. `init?(url:)` + `url` getter round-trip.
- 9 new parser tests (account / bucket / object / sync round-trips,
  empty + deep prefixes, singletons, unknown scheme, bad UUID,
  missing bucket). Core test count: 118.
- Host: `DeepLinkRouter` (`@MainActor @Observable`) consumes parsed
  links, focuses the App, routes via the browser view model
  (`account`/`bucket`/`prefix`) or opens the Activity / Trash
  window. Installs an `NSAppleEventManager` handler for `kAEGetURL`
  with a fallback `Notification.bucketeerDeepLinkReceived`, so URLs
  delivered while the App is in menu-bar mode still route.
- `BucketeerApp` uses a private `DeepLinkAwareContent` wrapper view
  so `@Environment(\.openWindow)` is in scope for both `.onOpenURL`
  and the notification observer.
- Object context menu gained **Copy Deep Link** (writes a
  `bucketeer://object/…` URL to the pasteboard).
- `docs/DEEP_LINKS.md` documents the grammar plus the manual Xcode
  step to add `CFBundleURLTypes` to the auto-generated Info.plist
  for cold-launch system registration.
- 1 localised string × 10 languages.

### Phase 13.10 — Resumable transfers
- BucketeerCore: `MultipartUploadCheckpoint` Sendable struct +
  `CompletedUploadPart` (part number + ETag) + `MultipartUploadRecord`
  (`@Model`, JSON-encoded completed-parts blob) + `CheckpointStoring`
  protocol + `CheckpointStore` (`@ModelActor`) addressed by id for
  upsert/delete and by `(accountID, bucket, key, localPath, fileSize)`
  for lookup.
- New `S3ResumableUploader` Sendable driver: manual
  `createMultipartUpload → listParts → uploadPart → completeMultipart`
  loop with a checkpoint persisted after each successful part. On
  resume it reconciles the local checkpoint with the server's
  `listParts` view and skips parts that already landed — covers
  crash-mid-upload and network-blip recovery without re-sending the
  bytes that already made it.
- `TransferManager` routes uploads ≥ 50 MB through the resumable
  driver and keeps Soto's parallel helper for the 5–50 MB band where
  retry cost is acceptable. Sub-5 MB single-PUT path unchanged.
- AppContainer wires a new host-only `BucketeerCheckpoints.store`
  SwiftData container, builds the store + uploader, and threads
  them into `TransferManager`.
- v1 ships the simplest correct variant: sequential parts. The
  resume guarantee outweighs the parallel-throughput hit at the
  ≥ 50 MB band; a future phase will fan out under a semaphore.

### Phase 13.9 — Lifecycle / CORS / policy viewer
- BucketeerCore: `LifecycleRule`, `CORSRule`, and `BucketInsights`
  Sendable types. `S3Browsing` gains `loadInsights(account:bucket:)`.
- `S3Service` fans out three Soto calls in parallel
  (`getBucketLifecycleConfiguration` + `getBucketCors` +
  `getBucketPolicy`) and treats every "no such config" response as
  an empty section rather than a hard error. Bucket policy JSON is
  pretty-printed with sorted keys for stable display.
- `AzureBlobObjectStore` returns `.featureNotSupported` until the
  Azure management-plane phase lands. `ProviderRouter` fans out.
- `BucketDashboardViewModel.reload()` now runs stats + insights in
  parallel via two `async let Task` values. Failures of either side
  are captured in separate properties so a missing-policy provider
  doesn't blank the stats panel.
- `BucketDashboardSheet` gains three new GroupBox sections
  (Lifecycle / CORS / Policy) with per-section "none configured"
  placeholders and a clean "not supported on this provider" banner
  for Azure.
- 6 localised strings × 10 languages.

### Phase 13.8 — Auto-tagging rules
- BucketeerCore: `AutoTagRule` Sendable struct (name, enabled,
  filename glob, MIME prefix, tags, user metadata); `AutoTagRuleRecord`
  (`@Model`) with JSON-encoded dictionaries; `AutoTagRuleStoring`
  protocol; `AutoTagRuleStore` (`@ModelActor`); pure
  `AutoTagRuleEvaluator` with an iterative `*`/`?` glob matcher and
  case-insensitive MIME-prefix matching.
- 6 new `AutoTagRuleEvaluator` tests (empty list, disabled rules,
  empty-matches-all, glob wildcards, MIME case-insensitivity, merge
  ordering). Total Core tests: 109.
- Host: `AutoTagCoordinator` (`@MainActor`) subscribes to the
  TransferManager.tasks stream, applies matching rules to each
  successful upload by loading + merging + saving metadata via
  `S3Browsing`, and records an audit row per apply (silently skips
  providers that respond `.featureNotSupported`).
- `AutoTagRulesViewModel` + `AutoTagRulesView` Settings tab with a
  rule list, per-row context menu (edit / delete), and a modal
  editor with key/value dict editors for tags + metadata.
- New host-only `BucketeerAutoTags.store` SwiftData container.
- 21 localised strings × 10 languages.

### Phase 13.7 — Metadata + tags editor
- `ObjectMetadata` Sendable struct holds HTTP headers
  (Content-Type, Cache-Control, Content-Disposition, Content-
  Encoding), `x-amz-meta-*` user metadata, object tags, and a
  read-only storage class.
- `S3Browsing` gains `loadMetadata` + `saveMetadata`. `S3Service`
  loads via parallel HeadObject + GetObjectTagging; saves via
  `copyObject(metadataDirective: .replace)` followed by
  `putObjectTagging`. `AzureBlobObjectStore` returns
  `.featureNotSupported` for now — Azure metadata + tag semantics
  are different enough to deserve their own phase.
- `ObjectMetadataViewModel` (`@Observable @MainActor`) snapshots
  the loaded value as `original` so `hasChanges` is a simple
  equality check. `ObjectMetadataSheet` renders four `Form`
  sections (HTTP / user metadata / tags / storage class) with
  add/remove rows, key-format validation (lower-case ASCII +
  dashes), and a hard 10-tag cap.
- Browser context menu gains **Metadata & Tags…** for single-
  object selections; sheet sits next to the existing versions /
  share / rename sheets in ObjectListView.
- 17 localised strings × 10 languages.

### Phase 13.6 — Object versions browser
- `ObjectVersion` Sendable struct in BucketeerCore covering both
  recorded versions and S3 delete markers (`isDeleteMarker`).
- `BucketeerError.featureNotSupported(featureKey:)` for providers
  that don't implement a requested operation.
- `S3Browsing` gains `listVersions`, `restoreVersion`,
  `deleteVersion`. `S3Service` implements them via Soto
  (`listObjectVersions`, version-aware `copyObject`,
  `deleteObject(versionId:)`); `AzureBlobObjectStore` returns
  `.featureNotSupported` (snapshot semantics are sufficiently
  different that they get their own phase later); `ProviderRouter`
  fans out.
- `ObjectVersionsViewModel` (`@Observable @MainActor`) wraps the
  three operations with per-row in-flight tracking.
- `ObjectVersionsSheet` shows a Table with Modified / Size /
  Version-ID / Actions columns, "Latest" tag, "Delete marker"
  badge, Restore + Delete-version confirmations, and a clear
  "feature not supported" empty state for Azure.
- Browser context menu gains **Show Versions…** for single-object
  selections.
- 19 localised strings × 10 languages.

### Phase 13.5 — Bucket dashboard
- BucketeerCore: `BucketStats` Sendable struct (object count, folder
  count, total bytes, top-N largest, last modified, truncated flag);
  `BucketStatsCollector` walks every `listObjects` page with a
  `pageCap` (default 100 pages = ~100k objects) and a single-pass
  top-N largest tracker; `ProviderPricing` table with USD per
  GB-month per provider (AWS S3 0.023, Azure Hot 0.0184, R2 0.015,
  B2 0.006, Wasabi 0.00585, DO Spaces 0.020, Civo 0.005,
  Storj 0.004, Custom → nil).
- 6 new unit tests covering `insertLargest` (under-capacity, evict
  smallest, ignore-too-small) and `ProviderPricing` (every concrete
  provider has a rate, AWS GB rate matches, zero bytes → zero cost).
  Total Core test count: 103.
- Host: `BucketDashboardViewModel` (`@Observable @MainActor`) runs
  the collector in a cancellable task; `BucketDashboardSheet`
  surfaces a 2×2 stats grid, monthly-cost estimate GroupBox with a
  scope disclaimer, top-10 largest objects list, truncation hint
  when the cap was hit, and an error banner.
- Browser toolbar gets a **Dashboard** button alongside the existing
  new-folder + upload buttons; sheet is presented and the view
  model is cancelled on dismiss.
- 11 localised strings × 10 languages.

### Phase 13.4 — Trash / soft-delete
- New host-only `BucketeerTrash.store` SwiftData container + a
  parallel `Trash/` cache directory in sandbox Application Support.
  Kept separate from the App Group + activity stores.
- BucketeerCore: `TrashedItem` (Sendable snapshot) + `TrashCacheStatus`
  enum + `TrashRecord` (`@Model`) + `TrashStoring` protocol. Impl is a
  manual `actor TrashStore: TrashStoring, ModelActor` (custom init
  takes a `cacheRootURL`, hence no `@ModelActor` macro). Every code
  path that removes a row also removes the cached file.
- `TrashSettings` (`@Observable @MainActor`) holds three knobs in
  UserDefaults: master toggle, per-object cache cap (MB), retention
  (days, default 30).
- `TrashCoordinator` (`@MainActor`) glues the trash to the existing
  browser + transfer manager:
  - `recordDeletion(...)` is called by `BrowserViewModel.delete(keys:)`
    *before* the provider delete; it HEADs every key, records a
    metadata row, and downloads cacheable payloads in parallel via
    a `TaskGroup` + `TransferManager.enqueueDownload`. Capture
    happens before the delete so the bytes are guaranteed readable.
  - `restore(item:)` re-uploads the cached payload via the transfer
    manager and forgets the entry on success.
  - `forget(item:)` / `empty()` pass through to the store.
- `TrashViewModel` + `TrashView` window: Table with Object / Account /
  Size / Cache status / Deleted-at / Actions columns; Restore /
  Forget per row; Empty Trash with confirmation; refresh button.
- Menu entry **Window → Trash** (⌘⇧⌫); Settings → Transfers gains a
  **Trash** section.
- `purgeExpired()` runs at launch to drop rows past `retentionDays`.
- 39 localised strings × 10 languages.

### Phase 13.3 — Watch folder → bucket
- New streamlined `WatchFolderSheet` builds a `SyncJob` with a
  `.localFolder` source, an S3 / Azure destination, `.onLocalChange`
  schedule, and either `.copy` (keep local file) or `.move` (delete
  local after successful upload). Reuses the entire sync engine
  end-to-end — Phase 9.10 already wired the FSEvents watcher pump.
- `SyncJobListView` toolbar "+" becomes a Menu with **New Sync
  Job…** and **New Watch Folder…**. Empty state grew a second
  affordance.
- Watch-folder rows show an eye icon in the name column with a
  tooltip distinguishing them from scheduled sync jobs.
- `SyncEngine` pump task records `ActivityKind.watchFolderTriggered`
  before each `runNow` so the user can see in the activity log why
  a job started even when the run produces zero transfers.
- Legal docs (EULA / Privacy / Impressum / Source-Available License /
  Open Source Notices) redesigned with a consistent template: one-
  sentence italic lede, labeled metadata block, numbered title-case
  sections, bullets in place of tables (which the bundled MarkdownView
  doesn't structure-render), consistent contact + copyright footer.
- 20 localised strings × 10 languages.

### Phase 13.2 — Bandwidth limit
- `BandwidthLimiter` (Core): token-bucket actor with a `consume(bytes:)`
  drain pattern that converges for requests bigger than the bucket
  capacity. `0 bytes/s = unlimited`.
- 5 `BandwidthLimiterTests` covering the unlimited path, sub-burst,
  oversized requests with deficit sleep, mid-flight toggle to
  unlimited, and `currentLimit` reflection.
- `AzureBlobTransporter` charges the limiter per ranged GET, per block
  PUT, and per single-shot PUT — accurate end-to-end.
- `TransferManager` charges the limiter for the small-object PUT/GET
  paths and (best-effort) for Soto multipart via per-progress-delta
  charging through a per-transfer `multipartBytesCharged` cursor.
- `BandwidthSettings` (`@Observable @MainActor`) projects user-picked
  preset / custom MB/s into the limiter and persists to UserDefaults.
  Settings → **Transfers** tab exposes Unlimited, 256 KB/s, 1 MB/s,
  5 MB/s, 25 MB/s, Custom (1–512 MB/s).
- Localised across 10 languages with an explicit note that the cap is
  exact for Azure and approximate for Soto-backed S3 (Soto reports
  byte progress only in fractions).

### Phase 13.1 — Activity log
- Host-only SwiftData container `BucketeerActivity.store` in sandbox
  Application Support; kept out of the App Group so the File Provider
  extension does not load the audit schema.
- `ActivityRecord` (`@Model`) + `ActivityEntry` (Sendable snapshot) +
  `ActivityKind`/`ActivityStatus` enums in `BucketeerCore`.
- `ActivityLogging` protocol (record / recent / search / deleteAll /
  purgeExpired / count). Impl is a `@ModelActor` (`ActivityLogStore`)
  that silently swallows write errors — recording is observation and
  must never break the operation it observes.
- Recording hooks added to `TransferManager` (upload/download terminal
  transitions), `SyncEngine` (start / finish / fail / cancel per job),
  `AccountListViewModel` (add / update / delete), `BrowserViewModel`
  (delete / createFolder / rename) and `PresignedURLSheet` (signed-URL
  generation).
- `ActivityLogView` window — table with time, kind, status, account,
  target, details columns; free-text search, account filter,
  multi-select kind filter, CSV export via `.fileExporter`, Clear All
  with confirmation, 180-day auto-purge at launch.
- Window menu entry **Window → Activity Log** (⌘⌥0) plus a
  quick-access row in the menu-bar extra.
- 44 localised strings × 10 languages.

### Phase 9.10 — Sync-on-change FSEvents (commit `0d9746c`)
- `LocalFolderWatcher` (Core): FSEventStream wrapper with debounced
  `AsyncStream<Date>`, idempotent start/stop, deinit-safe cleanup.
- `SyncSchedule.onLocalChange` round-trips through SwiftData via
  `"onLocalChange"` rawValue.
- `SyncEngine.reconcileLocalChangeWatchers` runs on every `reload()`:
  start watchers for eligible jobs, replace stale ones when the
  bookmark changes, tear down deleted/disabled jobs. Events pump into
  the existing idempotent `runNow(id:)`.
- `SyncJobSheet` exposes the schedule option only when source kind is
  `.localFolder`; footnote explains debouncing. Localised across 10
  languages.

### Phase 9.9 — Presigned download URLs (commit `324977c`)
- `AzureSASBuilder` for the Azure Blob Service SAS (HMAC-SHA256,
  v2020-12-06+ 16-line StringToSign, HTTPS only).
- `S3Browsing.presignedDownloadURL` extended through the protocol and
  routed by `ProviderRouter` to Soto's `signURL` for the S3 family or
  the SAS builder for Azure.
- `PresignedURLSheet` (TTL picker + custom minutes, copy-to-clipboard,
  `NSSharingServicePicker` share sheet).
- 8 `AzureSASBuilderTests` covering query params, percent-encoding,
  signature determinism, TTL sensitivity.

### Phase 9.8 — Local folder ↔ S3 sync (commit `a861c46`)
- `SyncEndpoint` becomes an enum: `.s3(accountID, bucket, prefix)` or
  `.localFolder(bookmark, displayPath)`.
- `SyncEngine` routes four paths (s3↔s3, s3→local, local→s3,
  local↔local) with security-scoped bookmark start/release pairing.
- `LocalFolderEnumerator` + `LocalFolderWriter` in `BucketeerCore`,
  the latter with a `safeChildURL` path-traversal guard.
- `SyncJobRecord` schema simplified to two JSON-encoded `Data`
  columns; snapshot is `Optional<SyncJob>` so corrupted records are
  filtered out by `compactMap` rather than crashing the list.
- `SyncJobSheet` gains an endpoint-kind picker + NSOpenPanel folder
  chooser.
- 8 localised strings × 10 languages.
- 5 new `SyncPlanner` tests cover local-folder paths.

### External review #2 + fixes (commit `79620a0`)
Method-by-method review of Phase 9.5–9.8 + the audit fixes. 10
findings, 9 addressed:
- **Blocker (path traversal):** `LocalFolderWriter.safeChildURL`
  rejects empty / absolute / `..` / `.` keys and anchors every
  install/delete/copy/upload to the chosen sync root.
- **Blocker (SwiftData migration):** deliberately deferred — pre-
  release, no production data, schema ships clean from v1.0.
- **High:** Keychain migration uses `SecItemAdd` with
  `errSecDuplicateItem` to close the load+save race.
- **High:** `LocalFolderEnumerator.enumerate` periodically calls
  `Task.checkCancellation` so cancels land within milliseconds even
  during huge folder walks.
- **Medium:** `SyncEngine.resolveEndpointContext` throws
  `sandboxAccessDenied` on stale bookmark or failed
  `startAccessingSecurityScopedResource()`.
- **Medium:** `cancelledJobIDs` set closes the
  enqueue/register-race window so a cancel between
  `enqueueDownload` and `registerActiveTransfer` is honoured.
- **Medium:** `replaceItemAt` in `LocalFolderWriter.install` and
  `executeLocalToLocal` keeps the previous good file alive during
  the swap.
- **Low:** dead `SyncEndpoint` helpers
  (`displayLocation`/`kindLabel`/`accountID`/`isLocal`/`isS3`) and
  `LocalFolderWriter.write` removed.
- **Low:** new `LocalFolderSafeChildURLTests` suite (6 cases).

### Phase 9.7 — Trial bookkeeping tests (commit `0914d37`)
- `TrialBookkeeping` extracted from host `EntitlementManager` into
  `BucketeerCore` with a `TrialDefaults` storage seam.
- 11 regression tests covering the future-date clamp + consumed
  marker (deep-audit medium #8 mitigation).

### Phase 9.6 — Core test target (commit `2a5413c`)
- `BucketeerCore/Tests/BucketeerCoreTests/` with Swift Testing,
  62 tests across 6 suites covering Azure signer, S3 endpoints,
  Azure request builder, Azure list parser, sync planner.
- `SyncPlanner` extracted from host `SyncEngine`.
- `SyncJob` moved to `BucketeerCore`.

### Phase 9.5 — Core framework + live File Provider (commit `e25f4cb`)
- `BucketeerCore` local SPM package created; Models + Services
  shared between host and (manually-wired) File Provider extension.
- `Bucketeer File Provider/` rewritten to do live S3 / Azure traffic
  via `ExtensionContainer` (Sendable composition root) and
  `FileProviderItemResolver` with synthetic folder handling.
- External review #1 findings 1, 3, 4, 5 addressed (`any` existentials,
  synthetic folder items, stable sync anchor, visibility tightened).
- Dead-code pass: 15 unused `import BucketeerCore` removed,
  `CredentialCacheInvalidating` protocol + extensions deleted,
  `EntitlementManager.shutdown()` deleted, umbrella file deleted.

### Deep audit (commit `05fa218`)
First external review across the entire spec-phase delta. 15 findings:
3 blockers + 5 high + 6 medium + 1 low — all addressed in the same
commit. See the commit body for details.

### Legal docs Bucketeer-specific (commit `d18ad0a`)
- EULA, Impressum, License, Open Source Notices, Privacy Policy
  rewritten to specifically describe this App. Boilerplate removed.
- Support URL changed from GitHub Issues to
  `https://support.apps.digitalfreedom.co.za/` in host, About,
  QuickStart, and App Store metadata.

### Phase 12 — Hardening (commit `db6980f`)
- `PrivacyInfo.xcprivacy` adds `NSPrivacyCollectedDataTypePurchaseHistory`
  for the StoreKit-driven Bucketeer Pro IAP.
- MenuBarExtra image gets an explicit `accessibilityLabel`.
- `docs/APP_STORE_METADATA.md` draft (description, keywords, IAP
  table, screenshot brief, launch checklist).

### Phase B — Paywall (commit `bf44797`)
- `EntitlementManager` (StoreKit 2 + 14-day UserDefaults trial)
  exposes `.trial(daysRemaining:)`, `.free`, `.pro`.
- `PaywallSheet` (single-page upsell, no funnel), Settings → Pro
  tab, sidebar Pro badge.
- Feature gating across Mount / Sync / cross-account copy / Menubar.
- `Bucketeer.storekit` local-test configuration.

### Phase 9 — File Provider scaffold (commit `ee62d39`)
- `MountController` wraps `NSFileProviderManager.add/remove`.
- App Group store migration in `AppContainer.resolveStoreURL`.
- Sidebar context menu gets Mount / Unmount.
- Stub `Bucketeer File Provider/` files; full extension setup
  documented in `PHASE_9_SETUP.md`.

### Phase 10 — Sync engine (commit `641c1e9`)
- `SyncEngine` actor with plan/execute/reconcile lifecycle.
- Copy / move / mirror modes; manual / on-launch / interval schedule.
- `SyncJobRecord` SwiftData @Model; `SyncJobListView` + `SyncJobSheet`.
- Cross-provider via TransferManager round-trip.

### Phase 11 — Localisation finalisation (commit `9ff5808`)
- 10-language coverage across all ~166 keys in
  `Localizable.xcstrings`. 1304 new translations.

### Phase 8 — Menubar background mode (commit `809c10f`)
- `MenuBarExtra` with SwiftUI popover (transfers / mount / sync /
  actions sections).
- `AppActivationController` switches `NSApp.activationPolicy`
  between `.regular` and `.accessory`.
- Window becomes `Window(id: "main")` so the menubar can re-open it
  after close.

### Phase 7 — Drag and drop (commit `4a3f99a`)
- Object rows draggable with `S3ObjectRef` Transferable payload
  under custom UTI `za.co.digitalfreedom.bucketeer.object-ref`.
- Drop targets on bucket cards and the object list accept URL
  (Finder file) and S3ObjectRef (intra-app object).
- Always-copy semantics — `⌘` modifier intentionally ignored.

### Phase 6 — Preview + Quick Look (commit `d598277`)
- `PreviewCache` (actor, SHA-256 keyed by
  `accountID|bucket|key|etag`, 2 GiB LRU, sandbox temp dir).
- Inline `QLPreviewView` in the detail pane; spacebar opens
  `QLPreviewPanel` via `QuickLookPanelController`.
- 50 MiB auto-download threshold.

### Phase A — Azure Blob Storage (commit `7b9a7e1`)
- `AzureSharedKeySigner` (CryptoKit HMAC-SHA256), `AzureRequestBuilder`,
  `AzureListXMLParser`, `AzureCredentialsCache`, `AzureBlobObjectStore`,
  `AzureBlobTransporter` (block-blob multipart, ranged-parallel
  download).
- `ProviderRouter` fans out `S3Browsing` per `account.provider.family`.
- `AddEditAccountSheet` gains Azure-aware labels and hides region /
  path-style for Azure.

### Phases 0–5 — pre-rename
- Project scaffold, sandbox + privacy manifest, Soto SPM, localised
  display name in 10 languages, deployment target lowered from 26 to
  14, app renamed from "S3 Browser" to "Bucketeer", Soto-backed
  browser, multipart upload/download queue, object actions
  (delete/rename/create-folder), connection test, Touch ID reveal,
  eye toggle, Civo path-style migration, DNS error mapping, Help and
  About menus.

---

## [v1.0.0] — not yet released

The first Mac App Store version will land here once:

- [ ] App Group + Keychain Sharing identifiers are registered at
  developer.apple.com.
- [ ] File Provider extension target is added per `PHASE_9_SETUP.md`.
- [ ] App Store Connect IAP `za.co.digitalfreedom.bucketeer.pro.lifetime`
  is created.
- [ ] App-icon source ≥1024×1024 PNG is supplied and processed into
  the iconset.
- [ ] Xcode Cloud workflows are configured per
  `~/Developer/projects/wiki/apple-native-apps.md` Model A.
- [ ] First `test` branch push succeeds end-to-end (Archive →
  TestFlight Internal).
