# Bucketeer desktop screenshots

The ten store images lead with the actual browser and a sync in progress.
Use the menu bar in slot nine. Its transfer state is synthetic. The Pro
sheet in slot ten has no storefront price. Keep the separate Apple IAP
review capture out of this carousel.

## Inputs

Use a folder per App Store locale in `captions.tsv`. Each folder contains
PNG renders named after its columns plus `detail.png` for the sync job.
Use native Bucketeer views at 2×, in memory, with no user accounts or
credentials. The current set is archived as `Bucketeer-Captures.zip`
in the local release folder. It includes the unframed views and the
first-run screen. The SwiftUI render harness was temporary.

The 1.0 set uses a fictional Atelier studio, the Atlas sample PDF and
test objects. The native Quick Look thumbnail is drawn in the preview
bounds because AppKit's offscreen cache omits the remote layer. The
dashboard calculates its own estimate from the sample sizes. The sync
engine runs a copy between two in-memory buckets while a transfer is
held. The menu bar uses a sample upload. The editor, encryption list,
versions and activity use fixtures. Window frames and backgrounds are
presentation elements. These images do not verify remote providers,
Finder mounting or real purchases.

## Export

From the repository root on macOS with Chrome, Node.js and npm installed:

```sh
work="$(mktemp -d "$TMPDIR/bucketeer-art.XXXXXXXX")"
npm install --prefix "$work" --ignore-scripts --no-fund --no-audit playwright-core@1.58.2
unzip -q scripts/build/Bucketeer-Captures.zip -d "$work"
NODE_PATH="$work/node_modules" node scripts/screenshots/export.cjs "$work/raw" "$work/export"
```

Append locale codes such as `en-US de-DE` for a partial export.
The renderer measures each headline after font selection, checks window
bounds and exports opaque PNGs. The `Web` set omits the marketing headline
and follows the website importer’s order. The `APP_DESKTOP` set uses
the order in [App Store metadata](../../docs/APP_STORE_METADATA.md).
Inspect the entire gallery before delivery. No credentials, uploads or
App Store Connect writes are part of the export.
