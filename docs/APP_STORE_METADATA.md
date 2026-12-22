# App Store Metadata — Bucketeer v1.0

Drafts for App Store Connect. Update price and screenshots after the
first TestFlight cycle. The v1.0 marketing surface includes the 13.x
feature block (activity log, soft-delete trash, dashboard, versions
browser, metadata editor, auto-tagging, resumable uploads, deep
links + Shortcuts, Spotlight indexing, cross-account copy, client-
side encryption). Hardware-key unlock is deferred to v1.1.

This file is the single source for all store descriptions (Marcello,
2026-11-22 11:04 Europe/Rome, decision log #14). The Name, Subtitle
and Keywords below are the adopted v1.0 source texts for en-US (en-GB
uses the same copy) as of 2026-11-22. App Store Connect still holds the
previous copy. See [Availability](AVAILABILITY.md) for the territory
update and [Store locales](#store-locales-21) for all 21 locales.

---

## Name (30 chars max)

`Bucketeer: S3 & Azure Storage` (29 of 30)

## Subtitle (30 chars max)

`Browse, sync & mount buckets` (28 of 30)

## Promotional text (170 chars max)

> Browse, transfer, mount and sync object storage across AWS S3,
> Azure Blob and seven more providers — all in one native macOS app.

## Description (4000 chars max)

> Bucketeer is the macOS app for everyone who lives in object storage.
> Browse buckets and containers across **AWS S3, Azure Blob Storage,
> Civo, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj
> and any S3-compatible endpoint** — all from one Finder-style window.
>
> **Native, fast, private.** Built entirely with Swift 6 and SwiftUI.
> Your credentials live in the macOS Keychain. No telemetry, no
> analytics or tracking SDKs, and no Bucketeer server. Bucketeer
> connects directly to the object storage you configure, plus Apple's
> App Store (StoreKit) for the Bucketeer Pro trial, purchase and
> restore. Opening Support & Feature Requests loads our support form.
>
> ### What you can do
>
> - **Three-pane Finder layout** with inline metadata and Quick Look
>   preview
> - **Drag and drop in every direction** — Finder ↔ Bucketeer, even
>   across accounts and providers
> - **Mount buckets as Finder drives** via the File Provider
>   extension *(Bucketeer Pro)*. Buckets with client-side encryption
>   cannot be mounted in this version
> - **Background sync jobs** between any two locations, including
>   S3 ↔ Azure, with copy / move / mirror modes plus **watch
>   folders** that auto-upload on every change *(Bucketeer Pro)*
> - **Menubar mode** keeps mounts and sync alive when the main window
>   is closed *(Bucketeer Pro)*
> - **Resumable multipart uploads** (S3-compatible providers,
>   unencrypted buckets) — interrupted uploads of 50 MiB or more
>   continue from the last completed part when the same file is added
>   to the same folder again
> - **Bandwidth presets** for transfers. The S3 limit is approximate.
> - **Client-side AES-256-GCM encryption per bucket** with keys in
>   your local Keychain, optionally exportable as a passphrase-protected
>   backup. Encrypted uploads are transparently sealed
>   on the way out and unsealed on the way back in. File contents are
>   encrypted; object names, paths and sizes are not
> - **Soft-delete trash** with one-click restore from a local cache
>   you control (default cap 100 MiB per object, 30-day retention)
> - **Bucket dashboard** with object count, total size, top-10
>   largest, and an honest monthly-cost estimate for known providers
>   (none for custom endpoints)
> - **Object version browser**, **metadata + tags editor**, and a
>   read-only **lifecycle / CORS / policy viewer** for the buckets
>   that expose them
> - **Auto-tagging rules** — glob + MIME matchers apply tags and
>   metadata automatically after every successful upload
> - **Activity log** of every operation, searchable, CSV-exportable
> - **`bucketeer://` deep links** plus **Spotlight indexing**
>   (opt-in) and four built-in **Shortcuts / Siri intents** — list
>   buckets, generate a presigned URL, upload a file, run a sync job
> - **Cross-account copy / move** between any two configured
>   accounts. When both use the same provider and endpoint and neither
>   bucket is encrypted, Bucketeer can copy server-side
> - **Touch ID / password gate** for revealing stored secrets
> - **Localised in 21 locales** — English (US and UK), Czech, Danish,
>   Dutch, Finnish, French, German, Greek, Hungarian, Italian, Japanese,
>   Korean, Norwegian, Polish, Portuguese (Brazil and Portugal), Russian,
>   Spanish, Swedish, Turkish
>
> ### How pricing works
>
> The core browser is free. Start a **free 14-day trial** through the
> App Store to unlock all Pro features. After 14 days the app returns
> to Free without charging you. One optional Lifetime purchase unlocks
> Mount as Drive, Sync, cross-account copy and menu bar mode. The App
> Store shows the local price. Family Sharing is included with Lifetime.
>
> ### Built in public
>
> Bucketeer is source-available on GitHub
> (github.com/digitalfreedom-co-za/bucketeer). The single canonical
> binary ships exclusively through the Mac App Store. Read the License,
> EULA and Privacy Policy in-app via Bucketeer → About.

## Support period (draft)

The November launch plan expired. Version 1.0 was still in preparation
on 22 December 2026. Follow [the support record](SUPPORT_AND_UPDATE.md)
and EULA section 9. Hold the following paragraph until the first
placement date is confirmed. Replace the bracketed field in every
locale and use the same end month in About.

> Bucketeer 1.0 receives security and conformity updates until at
> least [month and year], a minimum of five years from first market
> placement. This covers security fixes and fixes needed to keep the
> app working as described. It does not promise new features, support
> for macOS versions Apple drops, or continued sale. See EULA section 9.

## Keywords (100 bytes max — comma-separated, no spaces around commas)

`aws,cloud,object,blob,r2,b2,backblaze,wasabi,minio,upload,transfer,client,drive,encryption,backup`
(97 of 100 bytes)

Adopted en-US (and en-GB) source text as of 2026-11-22, not live in
App Store Connect. `s3`, `azure` and `storage` are left out because
the name already carries them.

## What's New (4000 chars max)

> Bucketeer v1.0 — the first public release.
>
> - Browse buckets and objects across AWS S3, Azure Blob, Civo,
>   Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj
>   and any S3-compatible endpoint
> - Upload, download, delete, rename, create folders, with multipart
>   transfers and live progress
> - Resumable uploads for files ≥ 50 MiB (S3-compatible providers,
>   unencrypted buckets) — add the same file to the same folder again
>   to continue from the last completed part
> - Inline Quick Look preview plus Spacebar full-window preview
> - Drag and drop between Finder and Bucketeer, plus intra-app and
>   cross-account drags
> - Mount buckets as Finder drives (Pro); buckets with client-side
>   encryption cannot be mounted in this version
> - Background sync between any two locations across providers (Pro),
>   plus watch folders that auto-upload on every change
> - Client-side AES-256-GCM encryption per bucket — keys live in
>   your Keychain and can optionally be exported as a
>   passphrase-protected backup. File contents are encrypted; object
>   names, paths and sizes are not
> - Soft-delete trash with one-click restore from a local cache
> - Bucket dashboard, version browser, metadata + tags editor,
>   lifecycle / CORS / policy viewer
> - Auto-tagging rules (glob + MIME) applied after every upload
> - Activity log with CSV export, opt-in Spotlight indexing,
>   `bucketeer://` deep links, Shortcuts + Siri intents
> - Cross-account copy / move with automatic server-side or round-
>   trip path selection
> - Bandwidth throttle, menubar background mode (Pro)
> - Optional free 14-day trial and a one-time Lifetime purchase
>   — Family Sharing included
> - Privacy Policy updated to version 1.0.3
> - End User License Agreement updated to version 1.0.1

## Support URL

`https://support.apps.digitalfreedom.co.za/`

## Marketing URL

`https://getbucketeer.app/`

## Privacy policy URL

`https://getbucketeer.app/privacy/`

The marketing and privacy URLs above are the targets for #92. On
22 December 2026 the store still pointed to the company site and the
repository. Verify the approved website copy before changing either URL.

---

## Store locales (21)

Source texts per App Store locale as of 2026-11-22. All 21 locales
match the app UI. Turkish (tr) was added on 2026-11-22 as a store
locale (decision log #14); the app UI gained Turkish in #72
(`tr.lproj`, Turkish strings in every string catalog, Turkish in-app
help).
Nothing in this table has been written to App Store Connect; the
write is ticket #22. App Store Connect holds no tr localization yet.

Limits: name and subtitle 30 characters, keywords 100 bytes (UTF-8),
promotional text 170 characters, description 4000 characters.
Lengths below were checked with a script on 2026-11-22.

### Adopted or drafted in this file

| Locale | Name | Subtitle | Keywords | Promotional text and description | Status |
|---|---|---|---|---|---|
| en-US | `Bucketeer: S3 & Azure Storage` (29) | `Browse, sync & mount buckets` (28) | `aws,cloud,object,blob,r2,b2,backblaze,wasabi,minio,upload,transfer,client,drive,encryption,backup` (97 bytes) | English sections above | adopted 2026-11-22 |
| en-GB | `Bucketeer: S3 & Azure Storage` (29) | `Browse, sync & mount buckets` (28) | `aws,cloud,object,blob,r2,b2,backblaze,wasabi,minio,upload,transfer,client,drive,encryption,backup` (97 bytes) | English sections above | adopted 2026-11-22, same copy as en-US |
| de-DE | `Bucketeer: S3 & Azure Speicher` (30) | `Sync & Mount für Buckets` (24) | `aws,cloud,sync,blob,object,r2,b2,backblaze,wasabi,upload,laufwerk,datei,backup,verschlüsselung` (95 bytes) | [German draft](#de-de) | name, subtitle and keywords adopted 2026-11-22 |
| tr | `Bucketeer: S3 & Azure Depolama` (30) | `Bucket'ları gez, eşitle, bağla` (30) | `aws,bulut,nesne,blob,r2,b2,backblaze,wasabi,yükleme,aktarım,dosya,sürücü,şifreleme,yedekleme` (98 bytes) | "Turkish (tr) source texts" below | new locale, draft 2026-11-22; native Turkish proofread before #22 |

Open point for de-DE: the adopted keyword field contains `sync`,
which the adopted subtitle `Sync & Mount für Buckets` already
carries. Apple's search guidance advises against repeating subtitle
words; dropping `sync` would free 5 bytes. Left as adopted pending a
decision before #22.

### Waiting on a native pass

ASO research section 7.3 proposes no name, subtitle or keyword
rewrite for these 17 locales: no storefront measurements exist and
the en-US drafts must not be translated word by word. The adopted
method:

1. Zero-risk keyword fix: drop `s3`, `azure` and, where the subtitle
   contains it, `blob` from the current ASC keyword field. Fill the
   freed bytes with a locale-native generic term chosen by a native
   speaker. The proposals below use the 22 December snapshot.
2. Name: en-US changes from `Bucketeer – Object Storage` to
   `Bucketeer: S3 & Azure Storage`. Each locale still needs a native
   decision: keep English `Storage` or use the local word, as de-DE
   uses `Speicher`. If the name carries `S3 & Azure`, the current
   subtitles below repeat both words and should be rewritten in the
   same pass.
3. Measure the storefront in Astro before rewriting subtitle and
   keywords, then have a native speaker write the copy.

See the [localized drafts](#localized-store-drafts-for-review) for the
promotional copy, descriptions and keyword suggestions for review.

| Locale | Name | Subtitle (current draft, not yet rewritten) | Keywords: zero-risk fix | Status |
|---|---|---|---|---|
| cs | native decision pending | `Prohlížeč souborů S3 a Azure` | current ASC string minus `s3`, `azure` | native pass required before #22 |
| da | native decision pending | `Filbrowser til S3 og Azure` | current ASC string minus `s3`, `azure` | native pass required before #22 |
| el | native decision pending | `Περιήγηση αρχείων S3 και Azure` | current ASC string minus `s3`, `azure` | native pass required before #22 |
| es-ES | native decision pending | `Explorador de S3 y Azure Blob` | current ASC string minus `s3`, `azure`, `blob` | native pass required before #22 |
| fi | native decision pending | `Tiedostoselain: S3 ja Azure` | current ASC string minus `s3`, `azure` | native pass required before #22 |
| fr-FR | native decision pending | `Navigateur S3 et Azure Blob` | current ASC string minus `s3`, `azure`, `blob` | native pass required before #22 |
| hu | native decision pending | `Fájlböngésző: S3 és Azure` | current ASC string minus `s3`, `azure` | native pass required before #22 |
| it | native decision pending | `File browser per S3 e Azure` | current ASC string minus `s3`, `azure` | native pass required before #22 |
| ja | native decision pending | `S3とAzure Blobのファイルブラウザ` | current ASC string minus `s3`, `azure`, `blob` | native pass required before #22 |
| ko | native decision pending | `S3 및 Azure Blob 파일 브라우저` | current ASC string minus `s3`, `azure`, `blob` | native pass required before #22 |
| nl-NL | native decision pending | `Bestandsbrowser: S3 en Azure` | current ASC string minus `s3`, `azure` | native pass required before #22 |
| no | native decision pending | `Filleser for S3 og Azure Blob` | current ASC string minus `s3`, `azure`, `blob` | native pass required before #22 |
| pl | native decision pending | `Przeglądarka plików S3 i Azure` | current ASC string minus `s3`, `azure` | native pass required before #22 |
| pt-BR | native decision pending | `Navegador para S3 e Azure Blob` | current ASC string minus `s3`, `azure`, `blob` | native pass required before #22 |
| pt-PT | native decision pending | `Navegador para S3 e Azure Blob` | current ASC string minus `s3`, `azure`, `blob` | native pass required before #22 |
| ru | native decision pending | `Файловый браузер S3 и Azure` | current ASC string minus `s3`, `azure` | native pass required before #22 |
| sv | native decision pending | `Filbläddrare för S3 och Azure` | current ASC string minus `s3`, `azure` | native pass required before #22 |

Subtitles are the ASC drafts read on 2026-11-09
(`ASO_KEYWORD_RESEARCH.md` section 4.2). The current ASC name in
every locale is `Bucketeer – Object Storage`.

## Turkish (tr) source texts

Draft 2026-11-22, written in Turkish from the English texts above,
same facts, informal "sen" address as in Apple's Turkish marketing.
No Astro measurement exists for the Turkish storefront; keyword
choice is expert judgment following the adopted en-US direction.
Needs a native Turkish proofread before the #22 write.

Name, 30 of 30 characters:

`Bucketeer: S3 & Azure Depolama`

Subtitle, 30 of 30 characters:

`Bucket'ları gez, eşitle, bağla`

Keywords, 98 of 100 bytes (no word from the name, subtitle or the
category names):

`aws,bulut,nesne,blob,r2,b2,backblaze,wasabi,yükleme,aktarım,dosya,sürücü,şifreleme,yedekleme`

Promotional text, 151 of 170 characters:

> AWS S3, Azure Blob ve yedi sağlayıcı daha için nesne depolamada gez,
> dosya aktar, bucket'ları bağla ve eşitle. Hepsi tek bir yerel macOS
> uygulamasında.

Description draft. Strip Markdown emphasis and headings before
checking the plain-text length and sending it for native review.

> Bucketeer, nesne depolamayla çalışan herkes için bir macOS
> uygulamasıdır. **AWS S3, Azure Blob Storage, Civo, Cloudflare
> R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj ve S3 uyumlu her
> uç noktadaki** bucket ve container'larında tek Finder tarzı
> pencereden gez.
>
> **Yerel, hızlı, gizliliğe saygılı.** Tamamen Swift 6 ve SwiftUI ile
> geliştirildi. Kimlik bilgilerin macOS Anahtar Zinciri'nde saklanır.
> Telemetri yok, analiz veya izleme SDK'sı yok, Bucketeer sunucusu yok.
> Bucketeer doğrudan yapılandırdığın nesne depolamaya ve Pro denemesi,
> satın alma ve geri yükleme için App Store'a (StoreKit) bağlanır.
> Destek bölümünü açtığında destek formu yüklenir.
>
> ### Neler yapabilirsin
>
> - **Üç bölmeli Finder düzeni**, satır içi meta veri ve Hızlı Bakış
>   önizlemesi
> - **Her yöne sürükle bırak**: Finder ile Bucketeer arasında, hesap ve
>   sağlayıcılar arasında bile
> - **Bucket'ları Finder'da sürücü olarak bağla**: File Provider
>   uzantısıyla *(Bucketeer Pro)*. İstemci tarafında şifrelenen
>   bucket'lar bu sürümde bağlanamaz
> - **Arka planda eşitleme işleri**: S3 ile Azure dahil iki konum
>   arasında kopyalama, taşıma ve aynalama; ayrıca her değişiklikte
>   otomatik yükleme yapan **izlenen klasörler** *(Bucketeer Pro)*
> - **Menü çubuğu modu**: ana pencere kapalıyken de bağlı sürücüler ve
>   eşitleme sürer *(Bucketeer Pro)*
> - **Kaldığı yerden devam eden çok parçalı yüklemeler** (S3 uyumlu
>   sağlayıcılar, şifrelenmemiş bucket'lar): yarıda kalan 50 MiB ve
>   üzeri yüklemeler, aynı dosyayı aynı klasöre yeniden eklersen son
>   tamamlanan parçadan sürer
> - **Bant genişliği sınırı**: hazır ön ayarlarla aktarımlar görüşme
>   sırasında hattını tıkamaz
> - **Bucket başına istemci tarafı AES-256-GCM şifreleme**: anahtarlar
>   yerel Anahtar Zinciri'nde durur, istersen parolalı bir yedek olarak
>   dışa aktarılır. Şifreli yüklemeler giderken şeffafça mühürlenir,
>   gelirken açılır. Dosya içerikleri şifrelenir; nesne
>   adları, yollar ve boyutlar şifrelenmez
> - **Geri alınabilir silme (çöp sepeti)**: kontrolü sende olan yerel
>   önbellekten tek tıkla geri yükleme (varsayılan sınır nesne
>   başına 100 MiB, 30 gün saklama)
> - **Bucket panosu**: nesne sayısı, toplam boyut, en büyük 10 nesne ve
>   bilinen sağlayıcılar için dürüst aylık maliyet tahmini (özel uç
>   noktalar için yok)
> - **Nesne sürümü tarayıcısı**, **meta veri ve etiket düzenleyicisi**
>   ve destekleyen bucket'lar için salt okunur **yaşam döngüsü / CORS
>   / politika görüntüleyicisi**
> - **Otomatik etiketleme kuralları**: glob ve MIME eşleştiricileri her
>   başarılı yüklemeden sonra etiket ve meta verileri otomatik uygular
> - **Etkinlik günlüğü**: her işlem kayıtlı, aranabilir, CSV olarak
>   dışa aktarılabilir
> - **`bucketeer://` derin bağlantıları**, **Spotlight dizinleme**
>   (isteğe bağlı) ve dört yerleşik **Kestirmeler / Siri eylemi**:
>   bucket'ları listele, önceden imzalanmış URL oluştur, dosya yükle,
>   eşitleme işi çalıştır
> - **Hesaplar arası kopyalama / taşıma**: yapılandırılmış iki hesap
>   arasında; uç noktalar eşleşirse sunucu tarafında, değilse yerel
>   gidiş-dönüşle; doğru yol otomatik seçilir
> - **Touch ID / parola koruması**: kayıtlı gizli bilgileri göstermek
>   için
> - **Uygulama 21 dilde yerelleştirildi**: İngilizce (ABD ve
>   İngiltere), Çekçe, Danca, Felemenkçe, Fince, Fransızca, Almanca,
>   Yunanca, Macarca, İtalyanca, Japonca, Korece, Norveççe, Lehçe,
>   Portekizce (Brezilya ve Portekiz), Rusça, İspanyolca, İsveççe,
>   Türkçe.
>
> ### Fiyatlandırma
>
> Temel tarayıcı ücretsizdir. Tüm Pro özelliklerini **14 gün ücretsiz**
> denemek için App Store üzerinden denemeyi başlat. Süre dolunca
> uygulama ücret almadan ücretsiz sürüme döner. Pro özelliklerini
> tek seferlik satın almayla kalıcı olarak açabilirsin. Yerel fiyatı
> App Store gösterir. Aile Paylaşımı bu satın almaya dahildir.
>
> ### Herkese açık geliştirme
>
> Bucketeer'ın kaynak kodu GitHub'da incelenebilir
> (github.com/digitalfreedom-co-za/bucketeer). Tek resmi derleme
> yalnızca Mac App Store'da dağıtılır. Lisansı, EULA'yı ve Gizlilik
> Politikası'nı uygulamadaki Hakkında penceresinde oku.

Notes for review:

- The UI-language bullet ("Uygulama 21 dilde yerelleştirildi") lists
  the 21 app UI locales including Turkish, matching the English
  "Localised in 21 locales" bullet. The app UI is Turkish since #72.
- The trial is opt-in. The App Store supplies the localized price.
- What's New and the "Support period" block are not drafted in
  Turkish. The support period block stays on hold as described above.

---

## App category

- **Primary**: Developer Tools
- **Secondary**: Utilities

## Age rating

4+

## Content rights

> Does the App use, access, collect, transmit, analyze, or share data
> about people, locations, or activities?

**No** — Bucketeer reads only the buckets the user authenticates to
and stores credentials in the macOS Keychain. No analytics, no
telemetry. The host-only activity log, soft-delete trash, encryption
keys, resumable-upload checkpoints, and auto-tag rules all live on
the user's Mac and are never transmitted to the Publisher.

## Encryption

`ITSAppUsesNonExemptEncryption = NO` in Info.plist. Bucketeer v1.0 is
not offered in France (deselect France under Pricing and
Availability), so no ANSSI declaration is needed and, per Apple's
documentation, the app is exempt from providing documentation; App
Store Connect does not ask the questionnaire per build. US
classification of the client-side AES-256-GCM encryption (Phase
13.15): ECCN 5D992.c mass market, self-classified under 15 CFR
§740.17(b)(1), no CCATS, no annual report for an end-user app
(86 FR 16482). Provider and exporter: DigitalFreedom Global LLC.
Full reasoning and the steps for adding France later:
`docs/EXPORT_COMPLIANCE.md`.

France is one of five deselected markets. The full availability
matrix, with Mainland China, Egypt, Saudi Arabia and Russia from the
legal baseline, is in `docs/AVAILABILITY.md`; the pre-submission check
is in `docs/RELEASE_v1.0.md` section 2.

## In-App Purchases

| Field | Value |
|---|---|
| Reference name | Bucketeer Pro Lifetime |
| Product ID | `za.co.digitalfreedom.bucketeer.pro.lifetime` |
| Type | Non-Consumable |
| Cleared for sale | Yes |
| German base price | €24.99 (verified 22 December 2026) |
| Regional pricing | Apple automatically calculates prices for all other storefronts. The [availability matrix](AVAILABILITY.md) determines where the purchase is offered. |
| Family Sharing | Enabled |

| Field | Value |
|---|---|
| Reference name | Bucketeer Pro 14-day Trial |
| Product ID | `za.co.digitalfreedom.bucketeer.pro.trial` |
| Type | Non-Consumable |
| Price tier | Free |
| Family Sharing | Disabled |

Promotion image: 1024×1024 px PNG with Bucketeer Pro badge.

---

## Screenshots

The target for #20 is ten desktop images for each of the 21 locales.
Use the isolated QA build with synthetic accounts and files. The first
nine rows follow `ScreenshotDemoScreen`. Capture the tenth in a signed
test environment. Keep prices and personal data out of store images.

| Shot | Show | English caption draft | German caption draft |
|---|---|---|---|
| 01 | Browser with a readable PDF in Quick Look | Preview files before you download | Dateien vor dem Download ansehen |
| 02 | Account form with provider picker open | Connect your storage accounts | Deine Speicher verbinden |
| 03 | Dashboard with a supported cost estimate | See what takes up space | Die größten Dateien finden |
| 04 | Versions of one object | Restore an earlier version | Eine frühere Version wiederherstellen |
| 05 | Metadata and tags | Give your files meaningful tags | Dateien mit Tags ordnen |
| 06 | Active sync job with details | Schedule your transfers | Übertragungen planen |
| 07 | Filtered activity log | Follow every transfer | Übertragungen nachverfolgen |
| 08 | Encryption settings with test data | Encrypt files on your Mac | Dateien auf dem Mac verschlüsseln |
| 09 | Pro features without a price | Explore Bucketeer Pro | Bucketeer Pro entdecken |
| 10 | An unencrypted Finder mount | Work with your bucket in Finder | Im Finder mit dem Bucket arbeiten |

Review the captions before translating. Refresh the separate purchase
review image from the same build. Check the encrypted-bucket exception
on the paywall.

---

## v1.0 launch checklist

- [x] App Store Connect record exists for
      `za.co.digitalfreedom.Bucketeer`
- [x] Both products are in READY_TO_SUBMIT. Check that the release includes both.
- [x] 21 InfoPlist.strings translations in the repo (one per
      app UI locale, including Turkish)
- [ ] Review and apply metadata for all 21 locales, including Turkish.
      The en-US, en-GB and de-DE names, subtitles and keywords are
      adopted. The other locales need native review before #22.
- [ ] Verify all screenshot sets against the candidate and add Turkish (#20).
      On 22 December, 20 locales had nine delivered images each.
- [x] Verified the [five exclusions](AVAILABILITY.md) for all three records.
- [ ] Fill in the support period end month and year from the verified
      release date (see "Support period (draft)" above and
      `docs/SUPPORT_AND_UPDATE.md`)
- [x] `Bucketeer/Info.plist` registers `bucketeer://`.
- [x] The Xcode project embeds the File Provider extension.
- [ ] Follow the [release checklist](RELEASE_v1.0.md) for signed
      verification, promotion, build selection and approval.

---

## ASO decision (adopted, not live)

Research from ticket #2, captured 2026-11-09. Evidence, metric
sources and open questions:
[`ASO_KEYWORD_RESEARCH.md`](ASO_KEYWORD_RESEARCH.md).

Marcello adopted the name, subtitle and keywords proposal on
2026-11-22 11:04 Europe/Rome (decision log #14), added Turkish (tr)
as a 21st store locale, and made this file the single source for all
store descriptions. The adopted texts are the Name, Subtitle and
Keywords sections at the top and the per-locale table in "Store
locales (21)".

| Locale | Name | Subtitle | Keywords |
|---|---|---|---|
| en-US, en-GB | `Bucketeer: S3 & Azure Storage` (29 of 30) | `Browse, sync & mount buckets` (28 of 30) | `aws,cloud,object,blob,r2,b2,backblaze,wasabi,minio,upload,transfer,client,drive,encryption,backup` (97 of 100 bytes) |
| de-DE | `Bucketeer: S3 & Azure Speicher` (30 of 30) | `Sync & Mount für Buckets` (24 of 30) | `aws,cloud,sync,blob,object,r2,b2,backblaze,wasabi,upload,laufwerk,datei,backup,verschlüsselung` (95 of 100 bytes) |

Earlier decision, Marcello 2026-11-09 Europe/Rome: include everything
in the keyword field (provider names and generic terms, including
`backup`); drop `s3` and `azure` where the name already carries them.

The territory settings have been verified. ASC still holds the
older drafts for 20 store locales (version 1.0,
`PREPARE_FOR_SUBMISSION`, not public) and no tr localization. The ASC
write is ticket #22, from the texts in this file. The Turkish texts
and the other 17 locales are draft or pending a native pass, see
"Store locales (21)".

---

## Localized store drafts for review

These drafts use the promotional text and selected description sections
from the 22 December 2026 App Store Connect snapshot. They replace the
automatic trial wording and qualify Finder mounting. Review each
language with a native speaker and add the verified support period
before uploading. The keyword suggestions remove duplicate provider
terms from the existing fields. Use the adopted table above for German,
English and Turkish. No new store copy has been published.

### cs

<details>
<summary>Promotional text and description · cs</summary>

Keyword draft

`blob,aws,bucket,r2,backblaze,wasabi,minio,civo,storj,synchronizace,úložiště,cloud`

Promotional text

Procházejte, přenášejte, synchronizujte a připojujte buckety z AWS S3, Azure Blob, Cloudflare R2, Backblaze B2 a dalších služeb kompatibilních s S3 v jedné aplikaci.

Description

```text
Bucketeer je nativní aplikace pro Mac pro práci s objektovým úložištěm. Připojte AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj nebo libovolný endpoint kompatibilní s S3 a pracujte se svými buckety a kontejnery v okně podobném Finderu.

PROCHÁZENÍ A PŘENOSY
• Třísloupcové zobrazení s detaily objektů a náhledem Quick Look
• Přetahování mezi Finderem a aplikací Bucketeer
• Omezení šířky pásma s předvolbami
• Odkazy ke sdílení s datem vypršení (presigned URL)

ORGANIZACE
• Verze objektů, editor metadat a štítků
• Pravidla automatického štítkování, která po každém nahrání přidají štítky a metadata
• Protokol aktivit s vyhledáváním, filtry a exportem do CSV

ZABEZPEČENÍ
• Přístupové klíče jsou uložené v Klíčence macOS
• Volitelné šifrování AES-256-GCM na straně klienta pro každý bucket
• Touch ID nebo heslo k Macu před zobrazením uloženého tajemství
• Žádné analytické ani sledovací SDK

BUCKETEER PRO
• Připojení bucketu jako disku ve Finderu (Pouze bez šifrování na straně klienta)
• Synchronizace mezi libovolnými dvěma místy, i z S3 do Azure, v režimech kopírování, přesun a zrcadlení, k tomu sledované složky
• Kopírování a přesun mezi účty
• Režim v řádku nabídek

Pro můžete na 14 dní zdarma vyzkoušet v App Storu. Po skončení zkušební doby se bez poplatku vrátíte k bezplatné verzi. Jednorázový nákup Pro zahrnuje Rodinné sdílení.
```

</details>

### da

<details>
<summary>Promotional text and description · da</summary>

Keyword draft

`blob,aws,bucket,r2,backblaze,wasabi,minio,civo,storj,synkronisering,lagring,cloud,upload`

Promotional text

Gennemse, overfør, synkroniser og tilslut buckets fra AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 og andre S3-kompatible tjenester i én Mac-app.

Description

```text
Bucketeer er en indbygget Mac-app til objektlagring. Forbind AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj eller et hvilket som helst S3-kompatibelt endpoint, og arbejd med dine buckets og containere i et vindue som i Finder.

GENNEMSE OG OVERFØR
• Visning i tre kolonner med objektdetaljer og Quick Look-eksempel
• Træk og slip mellem Finder og Bucketeer
• Båndbreddegrænse med forvalg
• Delingslinks med udløbsdato (presigned URLs)

ORGANISER
• Objektversioner, editor til metadata og tags
• Regler for automatisk tagging, der tilføjer tags og metadata efter hver upload
• Aktivitetslog med søgning, filtre og CSV-eksport

SIKKERHED
• Adgangsnøgler gemmes i macOS-nøgleringen
• Valgfri AES-256-GCM-kryptering på klientsiden for hver bucket
• Touch ID eller din Mac-adgangskode, før en gemt hemmelighed vises
• Ingen SDK'er til analyse eller sporing

BUCKETEER PRO
• Tilslut en bucket som drev i Finder (Kun uden kryptering på klientsiden)
• Synkroniseringsjob mellem to vilkårlige steder, også fra S3 til Azure, med kopiering, flytning og spejling samt overvågede mapper
• Kopier og flyt mellem konti
• Menulinjetilstand

Start en gratis prøveperiode på 14 dage i App Store. Derefter går du tilbage til gratisversionen uden at blive opkrævet noget. Pro fås som et engangskøb med Familiedeling.
```

</details>

### de-DE

<details>
<summary>Promotional text and description · de-DE</summary>

Promotional text

Verwalte S3-Buckets und Azure-Container auf dem Mac. Ziehe Dateien per Drag & Drop in den Finder und plane mit Pro die Synchronisierung deiner Ordner.

Description

```text
Bucketeer ist eine native Mac-App für Object Storage. Verbinde AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj oder einen beliebigen S3-kompatiblen Endpunkt und arbeite mit deinen Buckets und Containern in einem Fenster wie im Finder.

DURCHSUCHEN UND ÜBERTRAGEN
• Dreispaltige Ansicht mit Objektdetails und Quick-Look-Vorschau
• Drag & Drop zwischen Finder und Bucketeer
• Unterbrochene S3-Uploads ab 50 MiB ohne clientseitige Verschlüsselung fortsetzen. Dazu dieselbe unveränderte Datei erneut in denselben Ordner ziehen.
• Bandbreitenlimit mit Voreinstellungen
• Freigabelinks mit Ablaufdatum (Presigned URLs)

ORGANISIEREN
• Objektversionen, Editor für Metadaten und Tags
• Auto-Tagging-Regeln, die nach jedem Upload Tags und Metadaten setzen
• Aktivitätsprotokoll mit Suche, Filtern und CSV-Export

SICHERHEIT
• Zugangsschlüssel liegen im macOS-Schlüsselbund
• Optionale clientseitige AES-256-GCM-Verschlüsselung pro Bucket
• Gespeicherte Zugangsdaten mit Touch ID oder dem Mac-Passwort anzeigen
• Keine Analyse- oder Tracking-SDKs

BUCKETEER PRO
• Buckets ohne clientseitige Verschlüsselung als Laufwerke im Finder einbinden
• Sync-Jobs zwischen zwei beliebigen Orten, auch von S3 nach Azure, mit Kopieren, Verschieben und Spiegeln, dazu überwachte Ordner
• Kopieren und Verschieben zwischen Accounts
• Menüleistenmodus

Du entscheidest, wann du die kostenlose 14-tägige Testphase im App Store startest. Danach kannst du weiterhin kostenlos Dateien durchsuchen und übertragen. Es fallen keine Gebühren an. Der Einmalkauf von Pro enthält die Familienfreigabe.
```

</details>

### el

<details>
<summary>Promotional text and description · el</summary>

Keyword draft

`blob,aws,bucket,r2,backblaze,wasabi,minio,civo,storj,sync,cloud,αποθήκευση`

Promotional text

Περιηγηθείτε, μεταφέρετε, συγχρονίστε και προσαρτήστε buckets από AWS S3, Azure Blob, Cloudflare R2, Backblaze B2 και άλλες υπηρεσίες συμβατές με S3 σε μία εφαρμογή.

Description

```text
Το Bucketeer είναι μια εγγενής εφαρμογή Mac για αποθήκευση αντικειμένων. Συνδέστε AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj ή οποιοδήποτε endpoint συμβατό με S3 και δουλέψτε με τα buckets και τα containers σας σε ένα παράθυρο σαν του Finder.

ΠΕΡΙΗΓΗΣΗ ΚΑΙ ΜΕΤΑΦΟΡΑ
• Προβολή τριών στηλών με λεπτομέρειες αντικειμένων και προεπισκόπηση Quick Look
• Μεταφορά και απόθεση μεταξύ Finder και Bucketeer
• Όριο εύρους ζώνης με προεπιλογές
• Σύνδεσμοι κοινής χρήσης με ημερομηνία λήξης (presigned URLs)

ΟΡΓΑΝΩΣΗ
• Εκδόσεις αντικειμένων, επεξεργασία μεταδεδομένων και ετικετών
• Κανόνες αυτόματης επισήμανσης που προσθέτουν ετικέτες και μεταδεδομένα μετά από κάθε μεταφόρτωση
• Αρχείο δραστηριότητας με αναζήτηση, φίλτρα και εξαγωγή CSV

ΑΣΦΑΛΕΙΑ
• Τα κλειδιά πρόσβασης αποθηκεύονται στην Κλειδοθήκη του macOS
• Προαιρετική κρυπτογράφηση AES-256-GCM στην πλευρά του πελάτη ανά bucket
• Touch ID ή ο κωδικός του Mac πριν εμφανιστεί ένα αποθηκευμένο μυστικό
• Χωρίς SDK ανάλυσης ή παρακολούθησης

BUCKETEER PRO
• Προσάρτηση bucket ως δίσκου στο Finder (Μόνο χωρίς κρυπτογράφηση στην πλευρά του πελάτη)
• Εργασίες συγχρονισμού μεταξύ δύο οποιωνδήποτε θέσεων, και από S3 σε Azure, με αντιγραφή, μετακίνηση και κατοπτρισμό, καθώς και παρακολουθούμενοι φάκελοι
• Αντιγραφή και μετακίνηση μεταξύ λογαριασμών
• Λειτουργία γραμμής μενού

Ξεκινήστε τη δωρεάν δοκιμή του Pro για 14 ημέρες στο App Store. Στη συνέχεια η εφαρμογή επιστρέφει στη δωρεάν έκδοση χωρίς χρέωση. Το Pro διατίθεται με εφάπαξ αγορά και υποστηρίζει την Οικογενειακή κοινή χρήση.
```

</details>

### es-ES

<details>
<summary>Promotional text and description · es-ES</summary>

Keyword draft

`aws,bucket,r2,backblaze,wasabi,minio,civo,storj,sincronizar,almacenamiento,nube,subir`

Promotional text

Explora, transfiere, sincroniza y monta buckets de AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 y otros servicios compatibles con S3 en una app para Mac.

Description

```text
Bucketeer es una app nativa para Mac para almacenamiento de objetos. Conecta AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj o cualquier endpoint compatible con S3 y trabaja con tus buckets y contenedores en una ventana al estilo del Finder.

EXPLORAR Y TRANSFERIR
• Vista de tres columnas con detalles del objeto y previsualización con Vista Rápida
• Arrastrar y soltar entre el Finder y Bucketeer
• Límite de ancho de banda con valores predefinidos
• Enlaces para compartir con fecha de caducidad (URL prefirmadas)

ORGANIZAR
• Versiones de objetos, editor de metadatos y etiquetas
• Reglas de etiquetado automático que añaden etiquetas y metadatos tras cada subida
• Registro de actividad con búsqueda, filtros y exportación a CSV

SEGURIDAD
• Las claves de acceso se guardan en el llavero de macOS
• Cifrado opcional AES-256-GCM en el cliente por bucket
• Touch ID o la contraseña del Mac antes de mostrar un secreto guardado
• Sin SDK de análisis ni de seguimiento

BUCKETEER PRO
• Monta un bucket como unidad en el Finder (Solo sin cifrado del lado del cliente)
• Tareas de sincronización entre dos ubicaciones cualesquiera, también de S3 a Azure, con modos copiar, mover y reflejar, además de carpetas vigiladas
• Copiar y mover entre cuentas
• Modo barra de menús

Activa la prueba gratuita de Pro de 14 días en el App Store. Al terminar, vuelves a la versión gratuita sin ningún cargo. La compra única de Pro incluye En familia.
```

</details>

### fi

<details>
<summary>Promotional text and description · fi</summary>

Keyword draft

`blob,aws,bucket,r2,backblaze,wasabi,minio,civo,storj,synkronointi,tallennus,pilvi`

Promotional text

Selaa, siirrä, synkronoi ja liitä bucketit AWS S3:sta, Azuresta, Cloudflare R2:sta, Backblaze B2:sta ja muista S3-yhteensopivista palveluista yhdessä Mac-apissa.

Description

```text
Bucketeer on natiivi Mac-appi objektitallennukseen. Yhdistä AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj tai mikä tahansa S3-yhteensopiva endpoint ja käsittele bucketeja ja säilöjä Finderin kaltaisessa ikkunassa.

SELAA JA SIIRRÄ
• Kolmen sarakkeen näkymä, objektin tiedot ja Quick Look -esikatselu
• Vedä ja pudota Finderin ja Bucketeerin välillä
• Kaistanrajoitus valmiilla asetuksilla
• Jakolinkit, joilla on vanhenemispäivä (presigned URL)

JÄRJESTÄ
• Objektien versiot, metatietojen ja tunnisteiden muokkain
• Automaattiset tunnistesäännöt, jotka lisäävät tunnisteet ja metatiedot jokaisen latauksen jälkeen
• Toimintaloki, jossa haku, suodattimet ja CSV-vienti

TIETOTURVA
• Käyttöavaimet tallennetaan macOS:n avainnippuun
• Valinnainen asiakaspuolen AES-256-GCM-salaus bucketeittain
• Touch ID tai Macin salasana ennen kuin tallennettu salaisuus näytetään
• Ei analytiikka- tai seuranta-SDK:ita

BUCKETEER PRO
• Liitä bucket asemaksi Finderiin (Vain ilman asiakaspuolen salausta)
• Synkronointityöt minkä tahansa kahden sijainnin välillä, myös S3:sta Azureen, kopiointi-, siirto- ja peilaustilassa, sekä valvotut kansiot
• Kopiointi ja siirto tilien välillä
• Valikkorivitila

Aloita Pron maksuton 14 päivän kokeilu App Storessa. Sen jälkeen sovellus palaa maksuttomaan versioon ilman veloitusta. Pron kertaostoon sisältyy Perhejako.
```

</details>

### fr-FR

<details>
<summary>Promotional text and description · fr-FR</summary>

Keyword draft

`aws,bucket,r2,backblaze,wasabi,minio,civo,storj,synchro,stockage,cloud,envoi`

Promotional text

Parcourez, transférez, synchronisez et montez des buckets AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 et d’autres services compatibles S3 dans une app Mac.

Description

```text
Bucketeer est une app Mac native pour le stockage objet. Connectez AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj ou tout endpoint compatible S3, et travaillez avec vos buckets et conteneurs dans une fenêtre inspirée du Finder.

PARCOURIR ET TRANSFÉRER
• Affichage en trois colonnes avec détails de l’objet et aperçu Coup d’œil
• Glisser-déposer entre le Finder et Bucketeer
• Limite de bande passante avec préréglages
• Liens de partage avec date d’expiration (URL présignées)

ORGANISER
• Versions des objets, éditeur de métadonnées et de tags
• Règles de tag automatique qui ajoutent tags et métadonnées après chaque envoi
• Journal d’activité avec recherche, filtres et export CSV

SÉCURITÉ
• Les clés d’accès sont stockées dans le trousseau macOS
• Chiffrement AES-256-GCM côté client, en option, par bucket
• Touch ID ou le mot de passe du Mac avant l’affichage d’un secret enregistré
• Aucun SDK d’analyse ou de suivi

BUCKETEER PRO
• Montez un bucket comme disque dans le Finder (Uniquement sans chiffrement côté client)
• Synchronisations entre deux emplacements au choix, y compris de S3 vers Azure, en mode copie, déplacement ou miroir, plus des dossiers surveillés
• Copier et déplacer entre comptes
• Mode barre des menus

Activez l’essai gratuit de Pro pendant 14 jours sur l’App Store. À la fin de l’essai, vous retrouvez la version gratuite sans frais. L’achat unique de Pro inclut le partage familial.
```

</details>

### hu

<details>
<summary>Promotional text and description · hu</summary>

Keyword draft

`blob,aws,bucket,r2,backblaze,wasabi,minio,civo,storj,szinkron,tárhely,felhő,feltöltés`

Promotional text

Böngészd, vidd át, szinkronizáld és csatold a bucketeket AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 és más S3-kompatibilis szolgáltatásokból egy Mac-appban.

Description

```text
A Bucketeer natív Mac-app objektumtároláshoz. Kapcsold össze a következőket: AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj, vagy bármely S3-kompatibilis végpontot, és kezeld a bucketeket és tárolókat egy Finderhez hasonló ablakban.

BÖNGÉSZÉS ÉS ÁTVITEL
• Háromoszlopos nézet objektumadatokkal és Gyorsnézet-előnézettel
• Húzás és ejtés a Finder és a Bucketeer között
• Sávszélesség-korlát előbeállításokkal
• Megosztási hivatkozások lejárati dátummal (presigned URL)

RENDSZEREZÉS
• Objektumverziók, metaadat- és címkeszerkesztő
• Automatikus címkézési szabályok, amelyek minden feltöltés után címkéket és metaadatokat adnak hozzá
• Tevékenységnapló kereséssel, szűrőkkel és CSV-exporttal

BIZTONSÁG
• A hozzáférési kulcsok a macOS kulcskarikájában vannak
• Opcionális kliensoldali AES-256-GCM titkosítás bucketenként
• Touch ID vagy a Mac jelszava, mielőtt egy mentett titok megjelenik
• Nincs analitikai vagy követő SDK

BUCKETEER PRO
• Bucket csatolása meghajtóként a Finderben (Csak ügyféloldali titkosítás nélkül)
• Szinkronizálás bármely két hely között, S3-ból Azure-ba is, másolás, áthelyezés és tükrözés módban, valamint figyelt mappák
• Másolás és áthelyezés fiókok között
• Menüsor mód

Az App Store-ban 14 napig ingyen kipróbálhatod a Pro funkcióit. A próbaidő végén az alkalmazás díjmentesen visszaáll az ingyenes verzióra. A Pro egyszeri vásárlással érhető el, és támogatja a Családi megosztást.
```

</details>

### it

<details>
<summary>Promotional text and description · it</summary>

Keyword draft

`blob,aws,bucket,r2,backblaze,wasabi,minio,civo,storj,sincronizzazione,archiviazione,cloud`

Promotional text

Sfoglia, trasferisci, sincronizza e monta bucket di AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 e altri servizi compatibili con S3 in un’app nativa per Mac.

Description

```text
Bucketeer è un’app nativa per Mac dedicata all’object storage. Collega AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj o qualsiasi endpoint compatibile con S3 e lavora con bucket e container in una finestra in stile Finder.

SFOGLIA E TRASFERISCI
• Vista a tre colonne con dettagli dell’oggetto e anteprima Quick Look
• Trascina e rilascia tra il Finder e Bucketeer
• Limite di banda con preimpostazioni
• Link di condivisione con data di scadenza (URL prefirmati)

ORGANIZZA
• Versioni degli oggetti, editor di metadati e tag
• Regole di tagging automatico che aggiungono tag e metadati dopo ogni caricamento
• Registro attività con ricerca, filtri ed esportazione CSV

SICUREZZA
• Le chiavi di accesso sono salvate nel portachiavi di macOS
• Cifratura AES-256-GCM lato client facoltativa per bucket
• Touch ID o la password del Mac prima di mostrare un segreto salvato
• Nessun SDK di analisi o tracciamento

BUCKETEER PRO
• Monta un bucket come unità nel Finder (Solo senza crittografia lato client)
• Sincronizzazioni tra due posizioni qualsiasi, anche da S3 ad Azure, in modalità copia, sposta e mirror, più cartelle monitorate
• Copia e sposta tra account
• Modalità barra dei menu

Attiva la prova gratuita di Pro per 14 giorni sull’App Store. Al termine torni alla versione gratuita senza addebiti. L’acquisto una tantum di Pro include In famiglia.
```

</details>

### ja

<details>
<summary>Promotional text and description · ja</summary>

Keyword draft

`aws,バケット,r2,backblaze,wasabi,minio,同期,ストレージ,クラウド`

Promotional text

AWS S3、Azure Blob Storage、Cloudflare R2、Backblaze B2などS3互換サービスのバケットを、ひとつのMacアプリで閲覧、転送、同期、マウントできます。

Description

```text
Bucketeerはオブジェクトストレージ用のネイティブMacアプリです。AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj、または任意のS3互換エンドポイントに接続し、Finderのようなウインドウでバケットとコンテナを扱えます。

閲覧と転送
• オブジェクトの詳細とQuick Lookプレビューを備えた3ペイン表示
• FinderとBucketeerの間でドラッグ&ドロップ
• プリセット付きの帯域制限
• 有効期限付きの共有リンク(署名付きURL)

整理
• オブジェクトのバージョン、メタデータとタグの編集
• アップロードのたびにタグとメタデータを付ける自動タグルール
• 検索、フィルタ、CSV書き出しに対応したアクティビティログ

セキュリティ
• アクセスキーはmacOSのキーチェーンに保存
• バケットごとのクライアント側AES-256-GCM暗号化(任意)
• 保存したシークレットの表示前にTouch IDまたはMacのパスワード
• 解析用・トラッキング用のSDKは含みません

BUCKETEER PRO
• バケットをFinderにドライブとしてマウント (クライアント側で暗号化していないバケットのみ)
• 任意の2か所の間の同期ジョブ(S3からAzureへも可)。コピー、移動、ミラーの各モードと監視フォルダ
• アカウント間のコピーと移動
• メニューバーモード

App StoreでProの14日間無料トライアルを開始できます。期間が終わると無料版に戻り、料金は発生しません。Proは買い切りで、ファミリー共有に対応しています。
```

</details>

### ko

<details>
<summary>Promotional text and description · ko</summary>

Keyword draft

`aws,버킷,r2,backblaze,wasabi,minio,동기화,스토리지,클라우드,업로드`

Promotional text

AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 및 기타 S3 호환 서비스의 버킷을 하나의 Mac 앱에서 탐색, 전송, 동기화하고 마운트하세요.

Description

```text
Bucketeer는 오브젝트 스토리지를 위한 네이티브 Mac 앱입니다. AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj 또는 모든 S3 호환 엔드포인트에 연결하고 Finder와 비슷한 윈도우에서 버킷과 컨테이너를 다루세요.

탐색 및 전송
• 오브젝트 세부 정보와 훑어보기 미리보기가 있는 3단 레이아웃
• Finder와 Bucketeer 간 드래그 앤 드롭
• 프리셋이 있는 대역폭 제한
• 만료일이 있는 공유 링크(사전 서명 URL)

정리
• 오브젝트 버전, 메타데이터 및 태그 편집기
• 업로드할 때마다 태그와 메타데이터를 추가하는 자동 태그 규칙
• 검색, 필터, CSV 내보내기를 지원하는 활동 기록

보안
• 액세스 키는 macOS 키체인에 저장
• 버킷별 클라이언트 측 AES-256-GCM 암호화(선택 사항)
• 저장된 비밀 정보를 표시하기 전에 Touch ID 또는 Mac 암호 확인
• 분석 또는 추적 SDK 없음

BUCKETEER PRO
• 버킷을 Finder에 드라이브로 마운트 (클라이언트 측 암호화를 사용하지 않는 버킷만 가능)
• 두 위치 간 동기화 작업(S3에서 Azure로도 가능), 복사·이동·미러 모드 및 감시 폴더
• 계정 간 복사 및 이동
• 메뉴 막대 모드

App Store에서 Pro 14일 무료 체험을 시작하세요. 체험이 끝나면 별도 요금 없이 무료 버전으로 돌아갑니다. Pro는 한 번만 구입하면 되며 가족 공유를 지원합니다.
```

</details>

### nl-NL

<details>
<summary>Promotional text and description · nl-NL</summary>

Keyword draft

`blob,aws,bucket,r2,backblaze,wasabi,minio,civo,storj,synchroniseren,opslag,cloud,upload`

Promotional text

Blader door, verplaats, synchroniseer en koppel buckets van AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 en andere S3-compatibele diensten in één Mac-app.

Description

```text
Bucketeer is een native Mac-app voor objectopslag. Verbind AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj of elk S3-compatibel endpoint en werk met je buckets en containers in een venster zoals in de Finder.

BLADEREN EN OVERZETTEN
• Weergave in drie kolommen met objectdetails en Snel bekijken-voorvertoning
• Slepen en neerzetten tussen de Finder en Bucketeer
• Bandbreedtelimiet met voorinstellingen
• Deellinks met vervaldatum (presigned URL's)

ORGANISEREN
• Objectversies, editor voor metadata en tags
• Regels voor automatisch taggen die na elke upload tags en metadata toevoegen
• Activiteitenlog met zoeken, filters en CSV-export

BEVEILIGING
• Toegangssleutels worden bewaard in de macOS-sleutelhanger
• Optionele AES-256-GCM-versleuteling aan de clientkant per bucket
• Touch ID of je Mac-wachtwoord voordat een opgeslagen geheim wordt getoond
• Geen analyse- of tracking-SDK's

BUCKETEER PRO
• Koppel een bucket als schijf in de Finder (Alleen zonder versleuteling aan de clientzijde)
• Synchronisatietaken tussen twee willekeurige locaties, ook van S3 naar Azure, met kopiëren, verplaatsen en spiegelen, plus bewaakte mappen
• Kopiëren en verplaatsen tussen accounts
• Menubalkmodus

Start via de App Store een gratis proefperiode van 14 dagen voor Pro. Daarna ga je zonder kosten terug naar de gratis versie. De eenmalige aankoop van Pro is inclusief Delen met gezin.
```

</details>

### no

<details>
<summary>Promotional text and description · no</summary>

Keyword draft

`aws,bucket,r2,backblaze,wasabi,minio,civo,storj,synkronisering,lagring,sky,opplasting`

Promotional text

Bla gjennom, overfør, synkroniser og koble til buckets fra AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 og andre S3-kompatible tjenester i én Mac-app.

Description

```text
Bucketeer er en innebygd Mac-app for objektlagring. Koble til AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj eller et hvilket som helst S3-kompatibelt endepunkt, og jobb med buckets og containere i et vindu som i Finder.

BLA GJENNOM OG OVERFØR
• Visning i tre kolonner med objektdetaljer og Quick Look-forhåndsvisning
• Dra og slipp mellom Finder og Bucketeer
• Båndbreddegrense med forhåndsvalg
• Delingslenker med utløpsdato (presigned URLs)

ORGANISER
• Objektversjoner, redigering av metadata og tagger
• Regler for automatisk tagging som legger til tagger og metadata etter hver opplasting
• Aktivitetslogg med søk, filtre og CSV-eksport

SIKKERHET
• Tilgangsnøkler lagres i macOS-nøkkelringen
• Valgfri AES-256-GCM-kryptering på klientsiden per bucket
• Touch ID eller Mac-passordet før en lagret hemmelighet vises
• Ingen SDK-er for analyse eller sporing

BUCKETEER PRO
• Koble til en bucket som disk i Finder (Bare uten kryptering på klientsiden)
• Synkroniseringsjobber mellom to valgfrie steder, også fra S3 til Azure, med kopiering, flytting og speiling, pluss overvåkede mapper
• Kopier og flytt mellom kontoer
• Menylinjemodus

Start en gratis prøveperiode på 14 dager i App Store. Etterpå går du tilbake til gratisversjonen uten å bli belastet. Pro er et engangskjøp med Familiedeling.
```

</details>

### pl

<details>
<summary>Promotional text and description · pl</summary>

Keyword draft

`blob,aws,bucket,r2,backblaze,wasabi,minio,civo,storj,synchronizacja,chmura,magazyn`

Promotional text

Przeglądaj, przesyłaj, synchronizuj i montuj buckety z AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 i innych usług zgodnych z S3 w jednej aplikacji na Maca.

Description

```text
Bucketeer to natywna aplikacja na Maca do pamięci obiektowej. Połącz AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj lub dowolny endpoint zgodny z S3 i pracuj z bucketami i kontenerami w oknie podobnym do Findera.

PRZEGLĄDANIE I PRZESYŁANIE
• Widok trzech kolumn ze szczegółami obiektu i podglądem Quick Look
• Przeciąganie i upuszczanie między Finderem a Bucketeer
• Limit przepustowości z ustawieniami wstępnymi
• Linki do udostępniania z datą wygaśnięcia (presigned URL)

PORZĄDKOWANIE
• Wersje obiektów, edytor metadanych i tagów
• Reguły automatycznego tagowania, które po każdym wysłaniu dodają tagi i metadane
• Dziennik aktywności z wyszukiwaniem, filtrami i eksportem CSV

BEZPIECZEŃSTWO
• Klucze dostępu są przechowywane w pęku kluczy macOS
• Opcjonalne szyfrowanie AES-256-GCM po stronie klienta dla każdego bucketu
• Touch ID lub hasło Maca przed wyświetleniem zapisanego sekretu
• Brak SDK do analityki i śledzenia

BUCKETEER PRO
• Montowanie bucketu jako dysku w Finderze (Tylko bez szyfrowania po stronie klienta)
• Synchronizacja między dowolnymi dwoma miejscami, także z S3 do Azure, w trybach kopiowania, przenoszenia i lustra, oraz obserwowane foldery
• Kopiowanie i przenoszenie między kontami
• Tryb paska menu

Rozpocznij bezpłatny 14-dniowy okres próbny Pro w App Store. Po jego zakończeniu aplikacja wróci do wersji bezpłatnej bez naliczania opłat. Jednorazowy zakup Pro obejmuje Chmurę rodzinną.
```

</details>

### pt-BR

<details>
<summary>Promotional text and description · pt-BR</summary>

Keyword draft

`aws,bucket,r2,backblaze,wasabi,minio,civo,storj,sincronizar,armazenamento,nuvem`

Promotional text

Navegue, transfira, sincronize e monte buckets do AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 e outros serviços compatíveis com S3 em um app para Mac.

Description

```text
O Bucketeer é um app nativo para Mac para armazenamento de objetos. Conecte AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj ou qualquer endpoint compatível com S3 e trabalhe com seus buckets e contêineres em uma janela no estilo do Finder.

NAVEGAR E TRANSFERIR
• Layout de três colunas com detalhes do objeto e pré-visualização Visualização Rápida
• Arrastar e soltar entre o Finder e o Bucketeer
• Limite de banda com predefinições
• Links de compartilhamento com data de expiração (URLs pré-assinadas)

ORGANIZAR
• Versões de objetos, editor de metadados e tags
• Regras de marcação automática que adicionam tags e metadados após cada envio
• Registro de atividades com busca, filtros e exportação CSV

SEGURANÇA
• As chaves de acesso ficam nas Chaves do macOS
• Criptografia AES-256-GCM opcional no cliente, por bucket
• Touch ID ou a senha do Mac antes de mostrar um segredo salvo
• Nenhum SDK de análise ou rastreamento

BUCKETEER PRO
• Monte um bucket como disco no Finder (Somente sem criptografia do lado do cliente)
• Tarefas de sincronização entre dois locais quaisquer, inclusive do S3 para o Azure, nos modos copiar, mover e espelhar, além de pastas monitoradas
• Copiar e mover entre contas
• Modo barra de menus

Ative o teste grátis do Pro por 14 dias na App Store. Depois, o app volta à versão gratuita sem cobranças. A compra única do Pro inclui o Compartilhamento Familiar.
```

</details>

### pt-PT

<details>
<summary>Promotional text and description · pt-PT</summary>

Keyword draft

`aws,bucket,r2,backblaze,wasabi,minio,civo,storj,sincronizar,armazenamento,nuvem`

Promotional text

Navegue, transfira, sincronize e monte buckets do AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 e outros serviços compatíveis com S3 numa app para Mac.

Description

```text
O Bucketeer é uma app nativa para Mac para armazenamento de objetos. Ligue AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj ou qualquer endpoint compatível com S3 e trabalhe com os seus buckets e contentores numa janela ao estilo do Finder.

NAVEGAR E TRANSFERIR
• Vista de três colunas com detalhes do objeto e pré-visualização Vista rápida
• Arrastar e largar entre o Finder e o Bucketeer
• Limite de largura de banda com predefinições
• Ligações de partilha com data de expiração (URL pré-assinados)

ORGANIZAR
• Versões de objetos, editor de metadados e etiquetas
• Regras de etiquetagem automática que acrescentam etiquetas e metadados após cada envio
• Registo de atividade com pesquisa, filtros e exportação CSV

SEGURANÇA
• As chaves de acesso são guardadas no porta-chaves do macOS
• Encriptação AES-256-GCM opcional do lado do cliente, por bucket
• Touch ID ou a palavra-passe do Mac antes de mostrar um segredo guardado
• Sem SDK de análise ou de rastreio

BUCKETEER PRO
• Monte um bucket como disco no Finder (Apenas sem encriptação do lado do cliente)
• Tarefas de sincronização entre dois locais quaisquer, também do S3 para o Azure, nos modos copiar, mover e espelhar, além de pastas vigiadas
• Copiar e mover entre contas
• Modo barra de menus

Ative o período experimental gratuito de 14 dias do Pro na App Store. No final, a app volta à versão gratuita sem qualquer cobrança. A compra única do Pro inclui a Partilha com a família.
```

</details>

### ru

<details>
<summary>Promotional text and description · ru</summary>

Keyword draft

`blob,aws,бакет,r2,backblaze,wasabi,minio,синхронизация,хранилище`

Promotional text

Просматривайте, передавайте, синхронизируйте и подключайте бакеты AWS S3, Azure Blob, Cloudflare R2, Backblaze B2 и других S3-совместимых сервисов в одном приложении.

Description

```text
Bucketeer — нативное приложение для Mac для работы с объектным хранилищем. Подключите AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj или любой S3-совместимый эндпоинт и работайте с бакетами и контейнерами в окне в стиле Finder.

ПРОСМОТР И ПЕРЕДАЧА
• Три колонки с подробностями об объекте и предпросмотром Quick Look
• Перетаскивание между Finder и Bucketeer
• Ограничение скорости с готовыми вариантами
• Ссылки для общего доступа со сроком действия (presigned URL)

ОРГАНИЗАЦИЯ
• Версии объектов, редактор метаданных и тегов
• Правила автотегов, которые добавляют теги и метаданные после каждой загрузки
• Журнал действий с поиском, фильтрами и экспортом в CSV

БЕЗОПАСНОСТЬ
• Ключи доступа хранятся в связке ключей macOS
• Необязательное шифрование AES-256-GCM на стороне клиента для каждого бакета
• Touch ID или пароль Mac перед показом сохраненного секрета
• Без SDK для аналитики и отслеживания

BUCKETEER PRO
• Подключение бакета как диска в Finder (Только без шифрования на стороне клиента)
• Синхронизация между любыми двумя местами, в том числе из S3 в Azure, в режимах копирования, перемещения и зеркалирования, а также отслеживаемые папки
• Копирование и перемещение между учетными записями
• Режим строки меню

Активируйте бесплатный пробный период Pro на 14 дней в App Store. Затем приложение вернётся к бесплатной версии без списания средств. Разовая покупка Pro поддерживает семейный доступ.
```

</details>

### sv

<details>
<summary>Promotional text and description · sv</summary>

Keyword draft

`blob,aws,bucket,r2,backblaze,wasabi,minio,storj,synkronisering,lagring,moln,uppladdning`

Promotional text

Bläddra, överför, synkronisera och anslut buckets från AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2 och andra S3-kompatibla tjänster i en Mac-app.

Description

```text
Bucketeer är en inbyggd Mac-app för objektlagring. Anslut AWS S3, Azure Blob Storage, Civo Object Storage, Cloudflare R2, Backblaze B2, Wasabi, DigitalOcean Spaces, Storj eller valfri S3-kompatibel endpoint och arbeta med dina buckets och containrar i ett fönster som i Finder.

BLÄDDRA OCH ÖVERFÖR
• Vy med tre kolumner, objektinformation och Snabbtitt-förhandsvisning
• Dra och släpp mellan Finder och Bucketeer
• Bandbreddsgräns med förval
• Delningslänkar med utgångsdatum (presigned URL:er)

ORGANISERA
• Objektversioner, redigering av metadata och taggar
• Regler för automatisk taggning som lägger till taggar och metadata efter varje uppladdning
• Aktivitetslogg med sökning, filter och CSV-export

SÄKERHET
• Åtkomstnycklar sparas i nyckelringen i macOS
• Valfri AES-256-GCM-kryptering på klientsidan per bucket
• Touch ID eller Mac-lösenordet innan en sparad hemlighet visas
• Inga SDK:er för analys eller spårning

BUCKETEER PRO
• Anslut en bucket som enhet i Finder (Endast utan kryptering på klientsidan)
• Synkroniseringsjobb mellan två valfria platser, även från S3 till Azure, med kopiera, flytta och spegla, plus bevakade mappar
• Kopiera och flytta mellan konton
• Menyradsläge

Starta en kostnadsfri provperiod på 14 dagar i App Store. Därefter återgår appen till gratisversionen utan att du debiteras. Pro är ett engångsköp med Familjedelning.
```

</details>
