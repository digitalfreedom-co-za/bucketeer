# Bucketeer 1.0 release checklist

**Hold submission.** TestFlight, the remaining signed smoke checks,
the store update and explicit approval are outstanding. Record the decision on
[#23](https://github.com/digitalfreedom-co-za/bucketeer/issues/23).

## Local checks, 22–23 December 2026

| Scope | Results and remaining work |
|---|---|
| Core and app (#17) | Core passed 300 tests in 53 suites. The unhosted Xcode run passed 80 tests. Both StoreKit tests skipped by the unhosted bundle passed in a [separate signed runner](DEVELOPER_SETUP.md#host-app-bucketeertests). |
| Archive (#17, #19) | Xcode 27.2 archived version 1.0 (local build 1) with Apple Development signing. The host and embedded File Provider passed strict signature verification for arm64 and x86_64. The shared App Group and Keychain groups, sandbox, provisioning profiles, privacy manifests, 21 localizations, icon and all bundled legal files were verified. The test bundle, local StoreKit configuration and screenshot launch flags are absent. A distribution build is still required. |
| StoreKit (#17, #24) | The upgrade from an active trial now grants Lifetime immediately. The signed local purchase test covers reloading entitlements, restoring purchases and replaying an old purchase after a refund. An optimized local run also checked expired access with the Debug bypass disabled. Real Family Sharing still needs a second eligible account. |
| Civo (#18) | The app's S3 client found only the review bucket, three document versions, two example tags and the nested PDF folder. A disposable 1 MiB write and read matched byte for byte. Only that new object version was removed. Its version list was then empty. Credentials were held in memory. The local note draft plus the two private key lines measured 3,316 UTF-8 bytes in memory. Confirm final formatting in the private editor. Relaunch with Keychain persistence remains open. |
| Store assets (#20, #22) | [Local listings](APP_STORE_METADATA.md), TestFlight instructions and ten [desktop images](../scripts/screenshots/README.md) per locale are ready for review in 21 locales, including Turkish. The 210 PNGs are 2880 × 1800. Prices stay out of the public carousel. The purchase review image is separate. |
| Website | Local `getbucketeer.app.website` revision `3e0c063` passed the build, 25,314 internal link checks and 262 sitemap URL checks. All 20 locales use the pre-release tour. Switch `APP_RELEASED` only once the store listing is public. |
| Documents (#93, #97) | Both languages use the reviewed PR #94 wording at `4745328` with the mailing address from `legal` at `d4c57bb`. The website was regenerated with `npm run sync:legal`. Reconfirm the planned 10 December document dates, insurance scope, outstanding #95 decisions and the [support period](SUPPORT_AND_UPDATE.md) before publication. |
| Contacts (#92) | App Review and beta review contacts matched the requested fields on 23 December. Both TestFlight feedback localizations still need correction. Confirm marketing and privacy links after the approved website is live. |
| Delivery (#19) | Branch triggers are configured. The internal group allows all builds but its build list still lacked 96 and 105 on 23 December. An external group entry for beta build 97 did not establish automatic assignment. Verify workflow 02 → internal and 03 → external on the next authorized builds. |

The local checks did not change the active store listing. The snapshot
below describes the store state before the new assets and local fixes.

## App Store Connect snapshot, 22 December 2026

| Check | Evidence | Next step |
|---|---|---|
| macOS 1.0 | `PREPARE_FOR_SUBMISSION`, build 42 attached. The latest valid upload found was 105. | Build and select a signed candidate containing the local fixes (#19). |
| App, trial and Lifetime | Same 170 storefronts on read-back | Repeat the [availability check](AVAILABILITY.md) before submission (#6, #22). |
| Products | Both `READY_TO_SUBMIT`. Trial is free. Lifetime includes Family Sharing. The German base price is €24.99. All 174 automatic prices matched the Apple preview. | Verify products, trial and restore in the sandbox and include both products with version 1.0. |
| Localizations | 21 in the app, 20 in the store, nine delivered desktop screenshots per store locale | Add Turkish, review descriptions and refresh screenshots against the candidate (#20, #22). |
| App Review | Dedicated Civo bucket readable. The notes still promise automatic trial activation. | Correct the notes and verify review access through the app (#18). |
| Links and legal copy | Store support URL set. Marketing and privacy still use company and repository URLs. | Verify the approved site, publisher details, review contacts and [target URLs](APP_STORE_METADATA.md#marketing-url) (#92–#97). |

## 1. Local verification

Use macOS 15.8 or later and the shared `Bucketeer` scheme. Start with
[focused tests](DEVELOPER_SETUP.md#3-run-the-tests). For a candidate,
run the preflight and archive using local signing identities and profiles.
Use `CODE_SIGNING_ALLOWED=NO` only for unsigned packaging checks.

```sh
sh scripts/preflight.sh
work="$(mktemp -d "$TMPDIR/bucketeer-release.XXXXXX")"
xcodebuild -project Bucketeer.xcodeproj -scheme Bucketeer \
  -configuration Release -destination 'generic/platform=macOS' \
  -archivePath "$work/Bucketeer.xcarchive" -derivedDataPath "$work/DerivedData" \
  archive
```

Check the icon, version, privacy manifests, embedded File Provider and
absence of the local StoreKit configuration. A signed run is required
to check provisioning, the shared Keychain, Finder and purchases.

## 2. Promotion and submission

- [ ] Verify CI on the exact `development` commit. Promote to `test`
      for internal TestFlight. Confirm the branch and commit via the
      About icon. Local branch alignment does not produce an upload.
- [ ] Record the signed smoke results on #17. Include a relaunch after
      editing a Civo account (#66, #76, #89). Try a pending Finder save
      during unmount, reveal any recovery folder and verify that the
      local edits survived (#90). Check that mounted accounts cannot
      be deleted. Open another bucket via deep link during a pending
      operation and verify the original destination (#91).
- [ ] Verify trial, purchase, restore and shared access. The trial is a
      free StoreKit product that the user starts explicitly. It never
      converts to a paid subscription. Keep credentials exclusively in
      the approved private review fields.
- [ ] After signed verification, promote through `beta` for external
      TestFlight and `main` for the store upload. Record the actual build
      and commit, then select that build for version 1.0.
- [ ] Compare the [store drafts](APP_STORE_METADATA.md), [support dates](SUPPORT_AND_UPDATE.md),
      privacy answers, [export record](EXPORT_COMPLIANCE.md) and
      [storefronts](AVAILABILITY.md) with the final candidate. Confirm
      that App Review can use the dedicated test account.
- [ ] Obtain explicit submission approval and record the submission
      identifier and time on #23. An upload or TestFlight approval alone
      does not authorize submission.

## TestFlight smoke-test plan

Use an isolated test folder on the approved Civo account. Mark steps
that require unavailable AWS or Azure accounts as not testable, as
agreed in #17. Record any other untested steps separately.

### Browser + transfers
1. Add the Civo review account. Quit, relaunch and verify that it
   can still list the dedicated bucket without re-entering keys.
2. Navigate into a bucket, drill 2-3 folders deep, drag a 1 MB and
   a 100 MB file in. Check Quick Look preview works for one of them.
3. Drag a 1 GB file in on an S3-compatible account, in a bucket
   without client-side encryption. The Resumable Multipart path kicks in
   (Phase 13.10) — pull the network cable mid-upload, wait for the
   transfer to fail, then plug back in. Add the same file to the same
   folder again; verify it resumes from the last completed part,
   with no automatic restart.
4. In Settings → Transfers, set 1 MB/s and observe the next large
   upload. The S3 limit is approximate.

### 13.x feature surface
5. Activity Log (⌘⌥0) — every prior step shows up; filter by kind
   and account; CSV export opens cleanly in Numbers.
6. Trash (⌘⇧⌫) — with caching enabled, files up to the cache cap
   (default 100 MiB) are cached. Delete a small object, verify the
   local cache filled and the **Restore** button re-uploads it. Then
   delete an object larger than 100 MiB with the default cap and
   verify the cache shows "Too large" — the row is metadata-only.
7. Bucket Dashboard (browser toolbar) — stats grid populates;
   monthly-cost estimate appears for known providers and is absent
   for every custom (unknown) provider, including MinIO; top-10
   largest list is correct.
8. Versions browser (right-click → Show Versions): on a versioning-
   enabled S3 bucket, upload 3 revisions of the same key, restore
   the middle one, verify it becomes the latest.
9. Metadata + Tags editor (right-click → Metadata & Tags…) — add a
   tag, change Cache-Control, save. Reopen to confirm round-trip.
10. Settings → Rules: create an auto-tagging rule
    `*.pdf → project=demo`. Upload a PDF. Verify the activity log
    shows the tag was applied.
11. Settings → Encryption: register a key for one bucket. Upload
    a 10 MB file, download it again — the round-trip yields identical
    bytes. Inspect the object through an independent storage client and
    confirm it contains the encrypted envelope.
12. Shortcuts app: build a shortcut that calls "Upload File with
    Bucketeer". Run it twice and verify both uploads land.
13. Spotlight: enable indexing in Settings → Transfers; browse a
    folder; ⌘-space and search for one of the file names — clicking
    the result opens the App back to the right bucket.
14. Open `bucketeer://activity` from Terminal — the App focuses and
    opens the Activity Log window.

### Azure parity (Phase 13.6 / 13.7)
15. Connect an Azure Blob Storage account. List a container,
    upload + delete to make sure the data plane still works.
16. Right-click → Show Versions on an Azure blob that has at least
    one snapshot. Restore one. Delete one.
17. Right-click → Metadata & Tags… on an Azure blob — add a tag and
    a `x-ms-meta-*` entry. Save. Reopen to confirm both round-trip.

### Pro paywall
18. Start the free trial through the paywall with an eligible sandbox
    account and verify access. Repeat with an expired trial.
    Verify the four Pro pillars (Mount, Sync, Cross-account copy,
    Menubar) all redirect to the paywall sheet.
19. Buy Bucketeer Pro in the sandbox. Verify entitlement flips and pillars unlock.
20. Restore Purchases on a fresh sign-in / Family-Sharing device
    works without re-charging.

### Crash-recovery
21. Force-quit the App during a 500 MB upload on an S3-compatible
    account, in a bucket without client-side encryption. Re-launch, then add
    the same file to the same folder again. Verify the resumable
    path picks up from the last completed part, with no automatic
    restart.
22. Force-quit during a cross-account move, wait more than 1 hour,
    re-launch. Verify the `CrossAccountStaging/` scavenger removed
    orphan plaintext temp files whose last modification was more
    than 1 hour ago.

Record failures on #17 and fix them on `development` before promotion.

---

## Post-launch follow-ups (v1.1 candidates)

- Hardware-key technical preview deferred to v1.1 (#26); Debug-only until then.
- Resumable parallel parts (current resumable path is sequential
  for correctness; throughput hit is acceptable for v1).
- Azure ARM management-plane integration for lifecycle / CORS /
  policy viewer (currently `featureNotSupported` for Azure).
- Hardware-key unlock gate replacement (CryptoTokenKit detection
  shipped in 13.16 as preview; the actual secret-reveal gate
  swap follows after wider device validation).
