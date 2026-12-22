# Bucketeer 1.0 for Mac

This is the source for the [21 localized listings](#store-locales-21) and
their TestFlight instructions. Each locale has separate app information,
promotional text, a plain-text description and a What to Test field.
The two English storefronts use the same copy. Product names and purchase
descriptions come from the [StoreKit configuration](../Bucketeer/Bucketeer.storekit).

**Local review only.** On 22 December 2026 App Store Connect still had
20 app and version localizations, including the previous descriptions.
Turkish is the new localization. No text here constitutes an upload,
native-language sign-off or approval to submit.

## ASO decision (adopted, not live)

Keep the en-US, en-GB and de-DE names and subtitles agreed on
[22 November](https://github.com/digitalfreedom-co-za/bucketeer/issues/14).
The other localized fields are proposals for review. The [research
record](ASO_KEYWORD_RESEARCH.md#71-en-us-and-en-gb-unchanged-copy)
preserves the approved provider-heavy keyword lists.

The proposed keyword fields below are **alternatives awaiting approval**.
Apple's [platform version reference](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information)
excludes other companies' names and requires individual keywords longer
than two characters. The alternatives use generic search terms, omit
`r2` and `b2`, avoid duplicating the name or subtitle and fit the UTF-8
byte limit. The supported services still appear in the descriptions.
No conversion or ranking improvement has been measured.

| Field | Limit |
|---|---|
| [App name and subtitle](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/) | 30 characters each |
| Keywords | 100 UTF-8 bytes |
| Promotional text | 170 characters |
| Description | 4,000 characters, including the support period |
| [Purchase display name and description](https://developer.apple.com/help/app-store-connect/reference/in-app-purchases-and-subscriptions/in-app-purchase-information/) | 30 and 45 characters respectively |

## What's New

Leave this field empty for the first public version. What to Test belongs
in TestFlight's build localization, separate from the public listing.
Use the corresponding localized description as TestFlight app information.

## Support URL

`https://support.apps.digitalfreedom.co.za/`

## Marketing URL

`https://getbucketeer.app/`

## Privacy policy URL

`https://getbucketeer.app/privacy/`

The marketing and privacy URLs are proposed for #92. Verify the approved
site and the final privacy text before updating App Store Connect.

## Support period (draft)

Check the first market placement month against [the support record](SUPPORT_AND_UPDATE.md)
and EULA section 9. Use the same verified end month and year in About.
The [localized support lines](#support-period-translations) are separate
from the customer copy until then. Insert the localized month and year
in each line, check the grammar and append it to the matching description.
The November launch plan has expired.

## App Review notes

For #18, keep the existing private Civo credentials in App Store Connect.
The text below replaces only the explanatory portion of the notes.
Keep the separate access block below it, with the key restricted to
the review bucket. Check the combined length against Apple's [4,000-byte
limit](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information) in the secure editor. Confirm the instructions in the signed build,
including write and delete access in a disposable folder, before saving.
The public listing and TestFlight texts must never include the access block.

```text
Bucketeer 1.0 is a Mac client for S3-compatible storage and Azure Blob Storage. It opens in Free mode. There is no Bucketeer account or sign-in. Credentials for the dedicated Civo review bucket are supplied below. Storage requests go directly to the chosen provider. Purchases use StoreKit. Opening Support & Feature Requests loads our support form.

Connect the review account
1. Click "Add Account" in the sidebar. Choose "Civo Object Storage", enter any display name and select region fra1. Leave the default endpoint and addressing settings in place.
2. Enter the Access Key ID and Secret Access Key from the private review block. Click "Test Connection", then "Save".
3. Select the account and double-click bucketeer-appreview. Folder names are German. Open Dokumente/Berichte, select a PDF and press Space. Right-click a file to create an expiring share link.
4. Right-click Versionen/dokument.txt and choose "Show Versions" to see three versions. Open "Metadata & Tags" on Daten/config.json for two sample tags. Use only a new test folder for your own uploads. Please leave the sample files intact.

Free and Pro
Open Bucketeer settings with Command-comma. In the Pro tab, select the one-time purchase option to view the offer. This opens a sheet before initiating any transaction.
- Once both products load, eligible users can select "Start trial" in Bucketeer and confirm the free non-consumable in Apple's purchase sheet. The 14 days start with the original confirmed transaction. When it ends, the app returns to Free without a charge.
- Pro Lifetime is a separate, one-time non-consumable with Family Sharing. Neither purchase renews. To restore, use "Restore previous purchase" in Settings under Pro or "Restore purchase" in the offer sheet.
- Browsing, transfers, previews and sharing are available without Pro.

Try Pro
- Right-click a bucket, choose "Mount as Drive" and open it in Finder under Locations. The bundled File Provider extension requires a bucket without client-side encryption. Use "Unmount" before removing the account.
- Select Sync in the sidebar. Try a one-way copy job from a local test folder to a new bucket prefix, or create a watch folder for new uploads. "Run Now" is in the job's context menu. Menu bar mode in General settings keeps jobs running when the window closes.
- Add the same storage account again under a different name. Right-click a sample file, choose "Copy to other account", select the second entry and a new destination prefix in the same bucket. Leave "Keep source objects" on.

Other checks
- Open Activity Log (Option-Command-0) or Trash (Shift-Command-Delete) from the Window menu. Settings under Transfers includes trash retention, bandwidth and opt-in Spotlight indexing.
- The Rules tab controls automatic tags and metadata. The Encryption tab manages optional per-bucket keys and protected key backups. Encryption applies to new file contents. Names, paths and sizes remain visible. Revealing a saved secret requires local authentication.
- Shortcuts can list buckets, upload a file, generate a signed link or run a sync job. The bucketeer:// scheme opens storage locations, sync jobs, Activity Log and Trash. Double-click the icon in About for build details.
```

## App category

Primary category Developer Tools, secondary category Utilities. Recheck
the age rating, content rights and privacy answers in App Store Connect
against the release candidate. Bucketeer has no analytics SDK or storage
relay. The app talks to configured storage endpoints, uses StoreKit for
purchases and loads the support portal on request.

## Encryption

`ITSAppUsesNonExemptEncryption = NO` is set in Info.plist. Use the
[export compliance record](EXPORT_COMPLIANCE.md) for the owner's
classification, encryption inventory and outstanding checks. Version 1.0
excludes mainland China, Egypt, France, Russia and Saudi Arabia for the
app and both products. Recheck the [availability matrix](AVAILABILITY.md)
before submission. Language support is independent of storefront availability.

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

Each product has 21 display names and descriptions in the local StoreKit
configuration. Match each product ID directly when staging the two
non-consumables. The app uses the App Store price in the purchase sheet.
Keep the trial free and Family Sharing limited to Lifetime.

---

## Screenshots

The local set for #20 uses ten 2880 × 1800 desktop frames per locale.
It opens on a PDF preview, shows a running sync job and the provider
options, then walks through common tasks. The menu bar shows an upload
in progress. The closing image presents Pro without a storefront price.

| Shot | View | English | German |
|---|---|---|---|
| 01 | Browser and Quick Look PDF | S3 and Azure on your Mac | S3 und Azure auf deinem Mac |
| 02 | Active sync and job detail | Keep folders in sync | Ordner synchron halten |
| 03 | New account and supported providers | Your accounts in one place | Alle Konten in einer App |
| 04 | Storage and monthly estimate | See what takes up space | Was braucht am meisten Platz? |
| 05 | S3 object versions | Bring back an earlier version | Frühere Versionen zurückholen |
| 06 | Metadata and tags | Tag files after upload | Dateien nachträglich taggen |
| 07 | Activity log | Trace every transfer | Jede Übertragung im Blick |
| 08 | Bucket encryption keys | Encrypt before you upload | Vor dem Hochladen verschlüsseln |
| 09 | Menu bar with an active transfer | Watch transfers from the menu bar | Transfers in der Menüleiste verfolgen |
| 10 | Pro features without pricing | Own Pro with one purchase | Pro einmal kaufen |

The [artwork source](../scripts/screenshots/README.md) includes the
[21 caption sets](../scripts/screenshots/captions.tsv). The scenes use
in-memory data. The monthly estimate is calculated by the app. Before
upload, review the final language and compare the screens with the signed
candidate. The purchase review image is a separate artifact and may
include the actual price. Check the encrypted-bucket exception on it.

---

## v1.0 launch checklist

- [x] App Store Connect record exists for
      `za.co.digitalfreedom.Bucketeer`
- [x] Both products are in READY_TO_SUBMIT. Check that the release includes both.
- [x] 21 InfoPlist.strings translations in the repo (one per
      app UI locale, including Turkish)
- [ ] Review and apply metadata for all 21 locales, including Turkish.
      The en-US, en-GB and de-DE names, subtitles and keywords are
      recorded in the research file. Obtain approval for the revised
      keywords and native review of the new copy before #22.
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

## Store locales (21)

Use the app information and the three plain-text fields under each
locale. The names and subtitles outside English and German are local
proposals. For Turkish the prior title and subtitle are unchanged.

### en-US

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Browse, sync & mount buckets` |
| Keywords | `cloud,object,blob,upload,transfer,client,drive,encryption,backup,share,files,preview,folder,download` |

Promotional text

```text
Need to send the right PDF? Press Space to preview it in your S3 bucket or Azure container, then share a time-limited link.
```

Description

```text
Your drafts are in S3. The final PDFs are in Azure. Switch between accounts in one Mac window, preview the document with Quick Look and send your client an expiring link.

Start free. Drag files from Finder to upload them, check the transfer in the activity log and download a copy whenever you need it. On a versioned S3 bucket, you can also find and restore an earlier version. For S3 uploads without client-side encryption, you can resume transfers of 50 MiB or more by adding the unchanged file to the same folder again.

Connect your own AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces or Storj account, or enter an S3-compatible endpoint. You don't need a Bucketeer account.

Bucketeer keeps your access keys in the macOS Keychain. Optional per-bucket encryption protects new file contents on your Mac before upload. Object names, paths and sizes remain visible to the provider.

With Pro, mount a bucket in Finder if client-side encryption is off. Copy files between accounts, schedule a sync from S3 to Azure or watch a local folder for new exports. Menu bar mode keeps jobs running when you close the window.

Start your free 14-day Pro trial in Bucketeer and confirm it with Apple. When it ends, you return to Free without a charge. Pro Lifetime is a separate one-time purchase with Family Sharing. No subscription.
```

What to Test

```text
Use a test bucket and a sample PDF. Upload it from Finder, press Space to preview it, then quit Bucketeer and reopen it. Can you reach the file without entering the keys again? With Pro, try mounting a bucket without client-side encryption. Send your macOS version, provider and steps through TestFlight. Leave out keys, signed links and private files.
```

### en-GB

Use the [en-US fields](#en-us) unchanged.

### de-DE

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Speicher` |
| Subtitle | `Sync & Mount für Buckets` |
| Keywords | `cloud,blob,object,upload,laufwerk,datei,backup,verschlüsselung,download,ordner,freigabe,vorschau` |

Promotional text

```text
Ist es das richtige PDF? Prüfe es mit der Leertaste in deinem S3-Bucket oder Azure-Container und teile es über einen Link mit Ablaufdatum.
```

Description

```text
Die Entwürfe liegen in S3, die fertigen PDFs in Azure. Mit Bucketeer wechselst du auf dem Mac im selben Fenster zwischen den Konten. Prüfe mit der Leertaste, ob du die richtige Fassung hast, und schicke deinem Kunden einen Link mit Ablaufdatum.

Du kannst Dateien kostenlos durchsuchen und übertragen. Ziehe eine Datei aus dem Finder in deinen Bucket und verfolge den Upload im Aktivitätsprotokoll. In S3-Buckets mit Versionierung kannst du frühere Fassungen wiederherstellen. Einen unterbrochenen S3-Upload ab 50 MiB ohne clientseitige Verschlüsselung setzt du fort, indem du dieselbe unveränderte Datei erneut in denselben Ordner ziehst.

Verbinde dein Konto bei AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces oder Storj. Auch eigene S3-kompatible Endpunkte sind möglich. Du brauchst kein Bucketeer-Konto.

Deine Zugangsschlüssel liegen im macOS-Schlüsselbund. Auf Wunsch verschlüsselt Bucketeer neue Dateiinhalte pro Bucket vor dem Upload auf deinem Mac. Namen, Pfade und Größen bleiben für den Anbieter sichtbar.

Mit Pro bindest du Buckets ohne clientseitige Verschlüsselung als Laufwerk im Finder ein. Kopiere Dateien zwischen Konten, synchronisiere nach Zeitplan von S3 nach Azure oder lade neue Exporte aus einem überwachten Ordner automatisch hoch. Im Menüleistenmodus laufen die Aufträge bei geschlossenem Fenster weiter.

Starte die kostenlose 14-tägige Pro-Testphase in Bucketeer und bestätige sie bei Apple. Danach nutzt du die kostenlose Version weiter. Es wird nichts abgebucht. Pro Lifetime gibt es als separaten Einmalkauf mit Familienfreigabe und ohne Abo.
```

What to Test

```text
Lade ein Beispiel-PDF aus dem Finder in einen Test-Bucket. Drücke die Leertaste für die Vorschau. Beende Bucketeer und öffne die App erneut. Kannst du die Datei öffnen, ohne die Schlüssel erneut einzugeben? Mit Pro kannst du einen Bucket ohne clientseitige Verschlüsselung im Finder einbinden. Melde Probleme über TestFlight mit macOS-Version, Anbieter und Schritten. Lass Schlüssel, signierte Links und private Dateien weg.
```

### tr

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Depolama` |
| Subtitle | `Bucket'ları gez, eşitle, bağla` |
| Keywords | `bulut,nesne,blob,yükleme,aktarım,dosya,sürücü,şifreleme,yedekleme,klasör,indirme,paylaşım` |

Promotional text

```text
Doğru PDF'yi mi seçtin? S3 veya Azure'daki dosyayı boşluk tuşuyla önizle. Sonra süreli bir bağlantı paylaş.
```

Description

```text
Taslakların S3'te, müşteriye göndereceğin PDF'ler Azure'da. Bucketeer ile iki hesabı da Mac'inde aynı pencerede aç. Boşluk tuşuna basıp dosyayı kontrol et ve süreli bir bağlantı gönder.

Dosyalara göz atmak ve dosya aktarmak ücretsiz. Finder'dan bir dosya sürükleyip yükle, işlemi etkinlik günlüğünden takip et. Sürüm oluşturmanın açık olduğu S3 bucket'larında önceki bir sürümü geri yükleyebilirsin.

AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces veya Storj hesabını bağla. S3 uyumlu bir uç nokta da girebilirsin. Bucketeer hesabı gerekmez.

Erişim anahtarların macOS Anahtar Zinciri'nde saklanır. Her bucket için ayrı ayrı şifrelemeyi açabilirsin. Yeni dosyaların içeriği yüklenmeden önce Mac'inde şifrelenir. Sağlayıcı dosya adlarını, yollarını ve boyutlarını görebilir.

Pro ile istemci tarafında şifreleme kullanmadığın bucket'ları Finder'a sürücü olarak bağla. Hesaplar arasında dosya kopyala, S3'ten Azure'a eşitleme planla veya izlenen klasördeki yeni dosyaları otomatik yükle. Menü çubuğu modunda pencere kapalıyken de işler sürer.

Pro'nun 14 günlük ücretsiz denemesini Bucketeer'da başlat ve Apple üzerinden onayla. Süre bitince ücret ödemeden ücretsiz sürüme dönersin. Pro'yu tek seferlik satın alabilir ve Aile Paylaşımı ile kullanabilirsin. Abonelik yok.
```

What to Test

```text
Finder'dan bir test bucket'ına örnek bir PDF yükle. Boşluk tuşuyla önizle, Bucketeer'dan çık ve tekrar aç. Anahtarları yeniden girmeden dosyaya erişebiliyor musun? Pro ile istemci tarafında şifreleme kullanmayan bir bucket'ı Finder'a bağla. TestFlight üzerinden macOS sürümünü, sağlayıcını ve adımları paylaş. Anahtar, imzalı bağlantı veya özel dosya gönderme.
```

### cs

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Správa souborů v cloudu` |
| Keywords | `úložiště,objekty,bucket,nahrávání,přenos,klient,disk,šifrování,záloha,sdílení,složka` |

Promotional text

```text
Které PDF poslat klientovi? Mezerníkem si ho prohlédněte přímo v S3 nebo Azure. Pak pošlete odkaz s omezenou platností.
```

Description

```text
Návrhy máte v S3 a hotové dokumenty v Azure. V Bucketeeru otevřete oba účty v jednom okně na Macu. Zkontrolujte PDF v náhledu a nasdílejte ho přes odkaz s omezenou platností.

Procházení a přenos souborů jsou zdarma. Přetáhněte soubor z Finderu a sledujte přenos v protokolu aktivit. V bucketech S3 se zapnutým verzováním můžete obnovit starší verzi souboru.

Připojte účet AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces nebo Storj. Můžete zadat i vlastní koncový bod kompatibilní s S3. Účet u Bucketeeru nepotřebujete.

Přístupové klíče se ukládají do Klíčenky v macOS. Pro každý bucket můžete zapnout šifrování obsahu nových souborů přímo na Macu před nahráním. Poskytovatel stále vidí názvy, cesty a velikosti.

S Pro připojíte bucket bez šifrování na straně klienta jako disk ve Finderu. Kopírujte mezi účty, naplánujte synchronizaci ze S3 do Azure nebo automaticky nahrávejte nové soubory ze sledované složky. V režimu na řádku nabídek běží úlohy i po zavření okna.

V Bucketeeru si můžete na 14 dní zdarma vyzkoušet Pro. Začátek zkušební doby potvrďte u Applu. Po skončení se vrátíte k bezplatné verzi a nic nezaplatíte. Pro si můžete koupit jednorázově s Rodinným sdílením, bez předplatného.
```

What to Test

```text
Nahrajte z Finderu do testovacího bucketu ukázkové PDF a mezerníkem otevřete náhled. Ukončete Bucketeer a znovu ho otevřete. Je soubor dostupný bez dalšího zadávání klíčů? S Pro připojte ve Finderu bucket bez šifrování na straně klienta. V TestFlightu uveďte verzi macOS, poskytovatele a postup. Neposílejte klíče, podepsané odkazy ani soukromé soubory.
```

### da

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Filer og mapper i skyen` |
| Keywords | `cloud,lagring,bucket,blob,upload,download,synkronisering,drev,kryptering,backup,deling,overførsel` |

Promotional text

```text
Er det den rigtige PDF? Tryk på mellemrum for at se filen i S3 eller Azure. Send et tidsbegrænset link.
```

Description

```text
Dine udkast ligger i S3 og de færdige PDF'er i Azure. Åbn begge konti i det samme vindue på din Mac. Tjek filen med Quick Look, og send kunden et link med en udløbsdato.

Det er gratis at gennemse og overføre filer. Træk en fil fra Finder, og følg overførslen i aktivitetsloggen. I S3-buckets med versionsstyring kan du gendanne en tidligere version.

Tilslut din konto hos AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces eller Storj. Du kan også angive et S3-kompatibelt slutpunkt. Du behøver ingen Bucketeer-konto.

Dine adgangsnøgler gemmes i macOS-nøgleringen. For hver bucket kan du vælge at kryptere indholdet af nye filer på din Mac før upload. Udbyderen kan stadig se navne, stier og størrelser.

Med Pro kan du tilslutte en bucket som drev i Finder, når kryptering på klientsiden er slået fra. Kopiér mellem konti, planlæg synkronisering fra S3 til Azure, eller upload nye filer automatisk fra en overvåget mappe. I menulinjetilstand fortsætter opgaverne, når du lukker vinduet.

Start en gratis prøveperiode på 14 dage med Pro i Bucketeer, og bekræft den via Apple. Bagefter vender du tilbage til gratisversionen uden at blive opkrævet noget. Pro fås som engangskøb med Familiedeling og uden abonnement.
```

What to Test

```text
Upload en PDF fra Finder til en testbucket, og tryk på mellemrum for at se den. Afslut Bucketeer, og åbn appen igen. Kan du se filen uden at indtaste nøglerne igen? Prøv med Pro at tilslutte en bucket uden kryptering på klientsiden i Finder. Send macOS-version, udbyder og fremgangsmåde i TestFlight. Undlad nøgler, signerede links og private filer.
```

### fi

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Pilvitiedostot Macilla` |
| Keywords | `pilvi,tallennus,bucket,blob,lataus,siirto,synkronointi,levy,salaus,varmuuskopio,jakaminen,kansio` |

Promotional text

```text
Valitsitko oikean PDF:n? Esikatsele S3- tai Azure-tiedostoa välilyöntinäppäimellä. Lähetä määräaikainen linkki.
```

Description

```text
Luonnokset ovat S3:ssa ja valmiit PDF-tiedostot Azuressa. Avaa molemmat tilit samassa ikkunassa Macilla. Tarkista tiedosto esikatselussa ja lähetä asiakkaalle määräaikainen linkki.

Tiedostojen selaaminen ja siirtäminen on ilmaista. Vedä tiedosto Finderista ja seuraa siirtoa tapahtumalokista. Voit palauttaa aiemman version S3-bucketissa, jossa versiointi on käytössä.

Yhdistä AWS S3-, Azure Blob Storage-, Cloudflare R2-, Backblaze B2-, Civo-, Wasabi-, DigitalOcean Spaces- tai Storj-tilisi. Voit myös määrittää S3-yhteensopivan päätepisteen. Bucketeer-tiliä ei tarvita.

Käyttöavaimesi tallennetaan macOS:n avainnippuun. Voit valita kullekin bucketille erikseen, salataanko uusien tiedostojen sisältö Macilla ennen lähetystä. Palveluntarjoaja näkee edelleen nimet, polut ja koot.

Pro-versiolla voit liittää bucketin levyksi Finderiin, kun asiakaspuolen salaus ei ole käytössä. Kopioi tiedostoja tilien välillä, ajasta synkronointi S3:sta Azureen tai lähetä uudet tiedostot automaattisesti seuratusta kansiosta. Valikkorivitilassa työt jatkuvat ikkunan sulkemisen jälkeen.

Aloita 14 päivän maksuton Pro-kokeilu Bucketeerissa ja vahvista se Applen kautta. Sen päätyttyä palaat maksuttomaan versioon ilman veloitusta. Pro on saatavilla kertaostoksena, johon sisältyy Perhejako. Ei tilausta.
```

What to Test

```text
Vedä PDF-tiedosto Finderista testibucketiin ja avaa esikatselu välilyöntinäppäimellä. Lopeta Bucketeer ja avaa se uudelleen. Pääsetkö tiedostoon syöttämättä avaimia uudelleen? Kokeile Pro-versiossa liittää Finderiin bucket, jossa ei ole asiakaspuolen salausta. Ilmoita TestFlightissa macOS-versio, palveluntarjoaja ja työvaiheet. Älä lähetä avaimia, allekirjoitettuja linkkejä tai yksityisiä tiedostoja.
```

### no

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Filer og mapper i skyen` |
| Keywords | `cloud,lagring,bucket,blob,opplasting,nedlasting,synkronisering,disk,kryptering,backup,deling,lenke` |

Promotional text

```text
Er det riktig PDF? Trykk på mellomromstasten for å se filen i S3 eller Azure. Send en tidsbegrenset lenke.
```

Description

```text
Utkastene ligger i S3 og de ferdige PDF-filene i Azure. Åpne begge kontoene i samme vindu på Macen. Sjekk innholdet med Hurtigvisning og send kunden en lenke med utløpsdato.

Det er gratis å bla gjennom og overføre filer. Dra en fil fra Finder og følg overføringen i aktivitetsloggen. Du kan gjenopprette tidligere versjoner i S3-bucketer med versjonskontroll.

Koble til kontoen din hos AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces eller Storj. Du kan også angi et S3-kompatibelt endepunkt. Du trenger ingen Bucketeer-konto.

Tilgangsnøklene lagres i macOS-nøkkelringen. For hver bucket kan du velge å kryptere innholdet i nye filer på Macen før opplasting. Leverandøren ser fortsatt navn, stier og størrelser.

Med Pro kan du koble til en bucket som disk i Finder når kryptering på klientsiden er av. Kopier filer mellom kontoer, planlegg synkronisering fra S3 til Azure eller last opp nye filer automatisk fra en overvåket mappe. I menylinjemodus fortsetter jobbene når du lukker vinduet.

Start en gratis prøveperiode på 14 dager med Pro i Bucketeer og bekreft den via Apple. Etterpå går du tilbake til gratisversjonen uten å bli belastet. Pro kan kjøpes én gang med Familiedeling, uten abonnement.
```

What to Test

```text
Last opp en PDF fra Finder til en testbucket og trykk på mellomromstasten for å se den. Avslutt Bucketeer og åpne appen igjen. Kan du se filen uten å skrive inn nøklene på nytt? Prøv å koble til en bucket uten kryptering på klientsiden i Finder med Pro. Send macOS-versjon, leverandør og fremgangsmåte via TestFlight. Ikke ta med nøkler, signerte lenker eller private filer.
```

### sv

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Hantera filer i molnet` |
| Keywords | `cloud,lagring,bucket,blob,uppladdning,hämtning,synkronisering,disk,kryptering,backup,delning,mapp` |

Promotional text

```text
Är det rätt PDF? Tryck på mellanslag för att granska filen i S3 eller Azure. Skicka en tidsbegränsad länk.
```

Description

```text
Utkasten finns i S3 och de färdiga PDF-filerna i Azure. Öppna båda kontona i samma fönster på Macen. Kontrollera innehållet med Överblick och skicka kunden en tidsbegränsad länk.

Det är gratis att bläddra bland och överföra filer. Dra en fil från Finder och följ överföringen i aktivitetsloggen. I S3-bucketar med versionshantering kan du återställa en tidigare version.

Anslut ditt konto hos AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces eller Storj. Du kan också ange en S3-kompatibel slutpunkt. Inget Bucketeer-konto behövs.

Dina åtkomstnycklar sparas i macOS-nyckelringen. För varje bucket kan du välja att kryptera innehållet i nya filer på Macen före uppladdning. Leverantören ser fortfarande namn, sökvägar och storlekar.

Med Pro kan du ansluta en bucket som en skiva i Finder när kryptering på klientsidan är avstängd. Kopiera filer mellan konton, schemalägg synkronisering från S3 till Azure eller ladda automatiskt upp nya filer från en bevakad mapp. I menyradsläget fortsätter jobben när du stänger fönstret.

Starta en kostnadsfri provperiod på 14 dagar med Pro i Bucketeer och bekräfta via Apple. Därefter återgår du till gratisversionen utan att debiteras. Pro finns som engångsköp med Familjedelning, utan abonnemang.
```

What to Test

```text
Ladda upp en PDF från Finder till en testbucket och tryck på mellanslag för att granska den. Avsluta Bucketeer och öppna appen igen. Kommer du åt filen utan att ange nycklarna igen? Med Pro kan du ansluta en bucket utan kryptering på klientsidan i Finder. Ange macOS-version, leverantör och arbetssteg i TestFlight. Skicka inga nycklar, signerade länkar eller privata filer.
```

### es-ES

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Tus archivos en la nube` |
| Keywords | `almacenamiento,bucket,blob,subir,transferir,sincronizar,unidad,cifrado,copia,descarga,compartir` |

Promotional text

```text
¿Es el PDF que quieres enviar? Pulsa la barra espaciadora para verlo en S3 o Azure. Comparte un enlace con fecha de caducidad.
```

Description

```text
Los borradores están en S3 y los PDF finales en Azure. Abre las dos cuentas en una ventana del Mac, revisa el documento con Vista Rápida y envía al cliente un enlace con fecha de caducidad.

Explorar y transferir archivos es gratis. Arrastra un archivo desde el Finder y sigue la transferencia en el registro de actividad. En un bucket de S3 con el control de versiones activado puedes recuperar una versión anterior.

Conecta tu cuenta de AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces o Storj. También puedes indicar un punto de conexión compatible con S3. No necesitas una cuenta de Bucketeer.

Las claves de acceso se guardan en el llavero de macOS. Elige en cada bucket si quieres cifrar en el Mac el contenido de los archivos nuevos antes de subirlos. El proveedor sigue viendo los nombres, las rutas y los tamaños.

Con Pro puedes montar como unidades en el Finder los buckets sin cifrado del lado del cliente. Copia archivos entre cuentas, programa la sincronización de S3 a Azure o sube automáticamente los archivos nuevos de una carpeta vigilada. En el modo de barra de menús, las tareas continúan al cerrar la ventana.

Inicia la prueba gratuita de Pro de 14 días en Bucketeer y confírmala con Apple. Al terminar, vuelves a la versión gratuita sin ningún cargo. Pro se adquiere por separado con un único pago, sin suscripción y con En Familia.
```

What to Test

```text
Sube un PDF de ejemplo a un bucket de prueba desde el Finder y pulsa la barra espaciadora para verlo. Sal de Bucketeer y vuelve a abrirlo. ¿Puedes acceder al PDF sin introducir otra vez las claves? Con Pro, monta en el Finder un bucket sin cifrado del lado del cliente. Indica en TestFlight la versión de macOS, el proveedor y los pasos. Omite las claves, los enlaces firmados y los archivos privados.
```

### fr-FR

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Vos fichiers dans le cloud` |
| Keywords | `stockage,objet,bucket,blob,transfert,synchro,disque,chiffrement,sauvegarde,partage,dossier,aperçu` |

Promotional text

```text
Est-ce le bon PDF ? Appuyez sur la barre d'espace pour le vérifier dans S3 ou Azure. Partagez un lien à durée limitée.
```

Description

```text
Vos brouillons sont dans S3 et vos PDF définitifs dans Azure. Ouvrez les deux comptes dans une même fenêtre sur Mac, vérifiez le document avec Coup d'œil et envoyez à votre client un lien à durée limitée.

Parcourez et transférez vos fichiers gratuitement. Faites glisser un fichier depuis le Finder et suivez le transfert dans le journal d'activité. Restaurez une version antérieure dans un bucket S3 si la gestion des versions est activée.

Connectez votre compte AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces ou Storj. Vous pouvez aussi saisir un point de terminaison compatible S3. Aucun compte Bucketeer à créer.

Vos clés d'accès restent dans le trousseau de macOS. Pour chaque bucket, vous pouvez chiffrer le contenu des nouveaux fichiers sur votre Mac avant l'envoi. Le fournisseur voit toujours les noms, les chemins et les tailles.

Avec Pro, montez les buckets sans chiffrement côté client comme disques dans le Finder. Copiez des fichiers entre comptes, planifiez la synchronisation de S3 vers Azure ou envoyez automatiquement les nouveaux fichiers d'un dossier surveillé. En mode barre des menus, les tâches continuent quand vous fermez la fenêtre.

Lancez les 14 jours d'essai gratuit de Pro dans Bucketeer et confirmez auprès d'Apple. À la fin de l'essai, vous repassez à la version gratuite sans frais. Pro est disponible séparément en achat unique avec le partage familial, sans abonnement.
```

What to Test

```text
Envoyez un PDF de test depuis le Finder dans un bucket de test. Affichez son aperçu avec la barre d'espace. Quittez Bucketeer et relancez-le. Le PDF reste-t-il accessible sans ressaisir vos clés ? Avec Pro, montez un bucket sans chiffrement côté client dans le Finder. Indiquez dans TestFlight votre version de macOS, le fournisseur et les étapes suivies. Ne joignez ni clés, ni liens signés, ni fichiers privés.
```

### it

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `I tuoi file nel cloud` |
| Keywords | `archivio,oggetti,bucket,blob,caricamento,trasferimento,sincronizza,disco,cifratura,backup,cartella` |

Promotional text

```text
È il PDF giusto? Premi la barra spaziatrice per controllarlo su S3 o Azure. Invia un link a scadenza.
```

Description

```text
Le bozze sono su S3 e i PDF definitivi su Azure. Apri entrambi gli account in una finestra sul Mac, controlla il documento con Visualizzazione rapida e invia al cliente un link a scadenza.

Puoi sfogliare e trasferire i file gratuitamente. Trascina un file dal Finder e segui il trasferimento nel registro attività. Se il controllo delle versioni è attivo sul bucket S3, puoi ripristinare una versione precedente.

Collega il tuo account AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces o Storj. Puoi anche inserire un endpoint compatibile con S3. Non serve un account Bucketeer.

Le chiavi di accesso restano nel portachiavi di macOS. Per ogni bucket puoi scegliere di cifrare sul Mac il contenuto dei nuovi file prima di caricarli. Il fornitore vede ancora nomi, percorsi e dimensioni.

Con Pro puoi montare nel Finder i bucket senza cifratura lato client. Copia file tra account, programma la sincronizzazione da S3 ad Azure o carica in automatico i nuovi file di una cartella monitorata. In modalità barra dei menu le attività proseguono anche quando chiudi la finestra.

Avvia la prova gratuita di Pro di 14 giorni in Bucketeer e conferma tramite Apple. Alla fine torni alla versione gratuita senza addebiti. Pro è disponibile con un acquisto singolo e In famiglia, senza abbonamento.
```

What to Test

```text
Carica un PDF di esempio dal Finder in un bucket di prova e premi la barra spaziatrice per vedere l'anteprima. Esci da Bucketeer e riapri l'app. Puoi accedere al file senza reinserire le chiavi? Con Pro monta nel Finder un bucket senza cifratura lato client. Indica in TestFlight versione di macOS, fornitore e passaggi. Escludi chiavi, link firmati e file privati.
```

### nl-NL

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Opslag` |
| Subtitle | `Bestanden in de cloud beheren` |
| Keywords | `object,bucket,blob,upload,download,overdracht,synchroniseren,schijf,versleuteling,backup,delen,map` |

Promotional text

```text
Is dit de juiste pdf? Druk op de spatiebalk voor een voorvertoning in S3 of Azure. Deel een tijdelijke link.
```

Description

```text
Je concepten staan in S3 en je definitieve pdf's in Azure. Open beide accounts in één venster op je Mac. Controleer het bestand met Snelle weergave en stuur je klant een link met een vervaldatum.

Bestanden bekijken en overzetten is gratis. Sleep een bestand vanuit de Finder en volg de overdracht in het activiteitenlogboek. In S3-buckets met versiebeheer kun je een eerdere versie terugzetten.

Koppel je account bij AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces of Storj. Je kunt ook een eigen S3-compatibel eindpunt opgeven. Je hebt geen Bucketeer-account nodig.

Je toegangssleutels staan in de macOS-sleutelhanger. Je kunt per bucket de inhoud van nieuwe bestanden op je Mac laten versleutelen voordat je ze uploadt. Namen, paden en bestandsgroottes blijven zichtbaar voor de aanbieder.

Met Pro koppel je buckets zonder versleuteling aan de clientzijde als schijf in de Finder. Kopieer bestanden tussen accounts, plan een synchronisatie van S3 naar Azure of upload nieuwe bestanden uit een bewaakte map automatisch. In de menubalkmodus gaan taken door wanneer je het venster sluit.

Start de gratis proefperiode van 14 dagen voor Pro in Bucketeer en bevestig via Apple. Daarna ga je kosteloos terug naar de gratis versie. Pro is een losse, eenmalige aankoop met Delen met gezin, zonder abonnement.
```

What to Test

```text
Upload vanuit de Finder een voorbeeld-pdf naar een testbucket en druk op de spatiebalk om het bestand te bekijken. Stop Bucketeer en open de app opnieuw. Heb je toegang zonder de sleutels opnieuw in te voeren? Koppel met Pro een bucket zonder versleuteling aan de clientzijde in de Finder. Vermeld in TestFlight je macOS-versie, de aanbieder en de stappen. Laat sleutels, ondertekende links en privébestanden weg.
```

### pt-BR

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Seus arquivos na nuvem` |
| Keywords | `armazenamento,bucket,blob,upload,download,transferência,sincronizar,disco,criptografia,backup,pasta` |

Promotional text

```text
É o PDF certo? Pressione a barra de espaço para conferir o arquivo no S3 ou no Azure. Compartilhe um link com prazo de validade.
```

Description

```text
Os rascunhos estão no S3 e os PDFs finais no Azure. Abra as duas contas na mesma janela do Mac. Confira o documento com a Visualização Rápida e envie ao cliente um link com prazo de validade.

Navegue pelos arquivos e faça transferências de graça. Arraste um arquivo do Finder e acompanhe a transferência no registro de atividades. Em buckets do S3 com versionamento ativo, você pode restaurar uma versão anterior.

Conecte sua conta do AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces ou Storj. Você também pode informar um endpoint compatível com S3. Não é preciso criar uma conta no Bucketeer.

As chaves de acesso ficam nas Chaves do macOS. Você pode ativar a criptografia por bucket para proteger o conteúdo dos novos arquivos no Mac antes do envio. O provedor ainda vê nomes, caminhos e tamanhos.

Com o Pro, monte no Finder os buckets sem criptografia do lado do cliente. Copie arquivos entre contas, agende a sincronização do S3 para o Azure ou envie automaticamente os novos arquivos de uma pasta monitorada. No modo de barra de menus, as tarefas continuam quando você fecha a janela.

Inicie o teste grátis de 14 dias do Pro no Bucketeer e confirme com a Apple. Depois, você volta à versão gratuita sem cobrança. O Pro está disponível em uma compra única com Compartilhamento Familiar, sem assinatura.
```

What to Test

```text
Envie um PDF de exemplo do Finder para um bucket de teste e pressione a barra de espaço para conferir o arquivo. Encerre o Bucketeer e abra o app de novo. Você consegue acessar o PDF sem digitar as chaves outra vez? Com o Pro, monte no Finder um bucket sem criptografia do lado do cliente. Informe no TestFlight a versão do macOS, o provedor e os passos. Não envie chaves, links assinados ou arquivos privados.
```

### pt-PT

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Os seus ficheiros na nuvem` |
| Keywords | `armazenamento,bucket,blob,envio,download,transferência,sincronizar,disco,encriptação,backup,pasta` |

Promotional text

```text
É o PDF certo? Prima a barra de espaços para ver o ficheiro no S3 ou no Azure. Partilhe uma ligação com data de expiração.
```

Description

```text
Os rascunhos estão no S3 e os PDF finais no Azure. Abra as duas contas na mesma janela do Mac. Confirme o documento com a Vista rápida e envie ao cliente uma ligação com data de expiração.

Pode percorrer e transferir ficheiros gratuitamente. Arraste um ficheiro do Finder e acompanhe a transferência no registo de atividade. Nos buckets S3 com controlo de versões ativo, pode restaurar uma versão anterior.

Ligue a sua conta de AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces ou Storj. Também pode indicar um ponto de ligação compatível com S3. Não precisa de uma conta Bucketeer.

As chaves de acesso ficam no porta-chaves do macOS. Pode optar por encriptar o conteúdo dos novos ficheiros no Mac antes do envio, bucket a bucket. O fornecedor continua a ver os nomes, caminhos e tamanhos.

Com o Pro, monte no Finder os buckets sem encriptação do lado do cliente. Copie ficheiros entre contas, agende a sincronização do S3 para o Azure ou envie automaticamente novos ficheiros a partir de uma pasta monitorizada. No modo de barra de menus, as tarefas continuam quando fecha a janela.

Inicie o período experimental gratuito de 14 dias do Pro no Bucketeer e confirme através da Apple. Depois, volta à versão gratuita sem qualquer cobrança. Pode adquirir o Pro com uma compra única que inclui a Partilha com a família, sem assinatura.
```

What to Test

```text
Arraste um PDF de exemplo do Finder para um bucket de teste e prima a barra de espaços para o pré-visualizar. Saia do Bucketeer e volte a abrir a app. Consegue aceder ao PDF sem voltar a introduzir as chaves? Com o Pro, monte no Finder um bucket sem encriptação do lado do cliente. Indique no TestFlight a versão do macOS, o fornecedor e os passos. Não envie chaves, ligações assinadas ou ficheiros privados.
```

### el

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Τα αρχεία σας στο cloud` |
| Keywords | `αποθήκευση,bucket,blob,μεταφορά,sync,backup,κρυπτογράφηση,upload` |

Promotional text

```text
Είναι το σωστό PDF; Πατήστε το πλήκτρο διαστήματος για προεπισκόπηση στο S3 ή το Azure. Στείλτε έναν σύνδεσμο με ημερομηνία λήξης.
```

Description

```text
Τα προσχέδια είναι στο S3 και τα τελικά PDF στο Azure. Ανοίξτε και τους δύο λογαριασμούς στο ίδιο παράθυρο στο Mac, ελέγξτε το έγγραφο και στείλτε στον πελάτη σας έναν σύνδεσμο με ημερομηνία λήξης.

Η περιήγηση και η μεταφορά αρχείων είναι δωρεάν. Σύρετε ένα αρχείο από το Finder και παρακολουθήστε τη μεταφορά στο αρχείο καταγραφής δραστηριότητας. Σε bucket S3 με ενεργή διαχείριση εκδόσεων μπορείτε να επαναφέρετε μια προηγούμενη έκδοση.

Συνδέστε τον λογαριασμό σας σε AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces ή Storj. Μπορείτε επίσης να εισαγάγετε ένα τελικό σημείο συμβατό με S3. Δεν χρειάζεστε λογαριασμό Bucketeer.

Τα κλειδιά πρόσβασης αποθηκεύονται στην Κλειδοθήκη του macOS. Για κάθε bucket μπορείτε να επιλέξετε κρυπτογράφηση του περιεχομένου των νέων αρχείων στο Mac πριν από την αποστολή. Ο πάροχος εξακολουθεί να βλέπει ονόματα, διαδρομές και μεγέθη.

Με το Pro προσαρτάτε bucket ως δίσκους στο Finder όταν η κρυπτογράφηση στην πλευρά του πελάτη είναι απενεργοποιημένη. Αντιγράψτε αρχεία μεταξύ λογαριασμών, προγραμματίστε συγχρονισμό από το S3 στο Azure ή στείλτε αυτόματα νέα αρχεία από έναν φάκελο που παρακολουθείτε. Στη λειτουργία γραμμής μενού οι εργασίες συνεχίζονται όταν κλείνετε το παράθυρο.

Ξεκινήστε τη δωρεάν δοκιμή του Pro για 14 ημέρες στο Bucketeer και επιβεβαιώστε μέσω της Apple. Μετά τη λήξη της επιστρέφετε στη δωρεάν έκδοση χωρίς χρέωση. Το Pro διατίθεται με εφάπαξ αγορά και Οικογενειακή κοινή χρήση, χωρίς συνδρομή.
```

What to Test

```text
Σύρετε ένα δείγμα PDF από το Finder σε ένα δοκιμαστικό bucket και πατήστε το πλήκτρο διαστήματος για προεπισκόπηση. Κλείστε το Bucketeer και ανοίξτε το ξανά. Βλέπετε το αρχείο χωρίς νέα εισαγωγή κλειδιών; Με το Pro προσαρτήστε στο Finder ένα bucket χωρίς κρυπτογράφηση στην πλευρά του πελάτη. Αναφέρετε στο TestFlight την έκδοση macOS, τον πάροχο και τα βήματα. Μην στείλετε κλειδιά, υπογεγραμμένους συνδέσμους ή ιδιωτικά αρχεία.
```

### hu

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Tárhely` |
| Subtitle | `Fájlok a felhőben` |
| Keywords | `objektum,bucket,blob,feltöltés,letöltés,átvitel,szinkronizálás,meghajtó,titkosítás,mappa` |

Promotional text

```text
A megfelelő PDF-et küldöd? A szóközbillentyűvel nézd meg az S3-ban vagy az Azure-ban, majd küldj egy időkorlátos hivatkozást.
```

Description

```text
A vázlatok az S3-ban, a kész PDF-ek az Azure-ban vannak. Nyisd meg mindkét fiókot egyetlen ablakban a Maceden. Ellenőrizd a dokumentumot a Gyorsnézetben, majd küldj az ügyfelednek egy időkorlátos hivatkozást.

A fájlok böngészése és átvitele ingyenes. Húzz át egy fájlt a Finderből, majd kövesd az átvitelt a tevékenységnaplóban. Ha az S3-bucketben be van kapcsolva a verziókezelés, egy korábbi verziót is visszaállíthatsz.

Csatlakoztasd AWS S3-, Azure Blob Storage-, Cloudflare R2-, Backblaze B2-, Civo-, Wasabi-, DigitalOcean Spaces- vagy Storj-fiókodat. S3-kompatibilis végpontot is megadhatsz. Nincs szükség Bucketeer-fiókra.

A hozzáférési kulcsokat a macOS kulcskarikája tárolja. Bucketenként állíthatod be, hogy a Mac feltöltés előtt titkosítsa az új fájlok tartalmát. A szolgáltató továbbra is látja a neveket, az elérési utakat és a méreteket.

A Pro verzióval a kliensoldali titkosítás nélküli bucketeket meghajtóként csatolhatod a Finderben. Másolj fájlokat fiókok között, ütemezd a szinkronizálást az S3-ból az Azure-ba, vagy töltsd fel automatikusan egy figyelt mappa új fájljait. Menüsáv módban a feladatok az ablak bezárása után is futnak.

Indítsd el a Pro 14 napos ingyenes próbaidőszakát a Bucketeerben, majd erősítsd meg az Apple-nél. A próba után díjmentesen visszatérsz az ingyenes verzióhoz. A Pro egyszeri vásárlással, Családi megosztással érhető el. Nincs előfizetés.
```

What to Test

```text
Húzz át egy minta PDF-et a Finderből egy tesztbucketbe, és a szóközbillentyűvel nyisd meg az előnézetet. Lépj ki a Bucketeerből, majd nyisd meg újra. Eléred a fájlt a kulcsok ismételt megadása nélkül? A Pro verzióval csatolj egy kliensoldali titkosítás nélküli bucketet a Finderben. A TestFlightban add meg a macOS verzióját, a szolgáltatót és a lépéseket. Kulcsokat, aláírt hivatkozásokat és privát fájlokat ne küldj.
```

### pl

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Twoje pliki w chmurze` |
| Keywords | `obiekty,bucket,blob,wysyłanie,pobieranie,transfer,synchronizacja,dysk,szyfrowanie,kopia,folder` |

Promotional text

```text
Czy to właściwy PDF? Naciśnij spację, aby wyświetlić podgląd w S3 lub Azure. Wyślij łącze z datą wygaśnięcia.
```

Description

```text
Wersje robocze masz w S3, a gotowe dokumenty PDF w Azure. Otwórz oba konta w jednym oknie na Macu, sprawdź dokument w szybkim podglądzie i wyślij klientowi łącze z datą wygaśnięcia.

Przeglądanie i przesyłanie plików jest bezpłatne. Przeciągnij plik z Findera i śledź transfer w dzienniku aktywności. W zasobnikach S3 z włączonym przechowywaniem wersji możesz przywrócić poprzednią wersję pliku.

Połącz konto AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces lub Storj. Możesz też podać własny punkt końcowy zgodny z S3. Nie musisz zakładać konta w Bucketeer.

Klucze dostępu są przechowywane w pęku kluczy macOS. Dla każdego zasobnika możesz włączyć szyfrowanie zawartości nowych plików na Macu przed wysłaniem. Dostawca nadal widzi nazwy, ścieżki i rozmiary.

Z Pro możesz montować zasobniki bez szyfrowania po stronie klienta jako dyski w Finderze. Kopiuj pliki między kontami, zaplanuj synchronizację z S3 do Azure lub automatycznie wysyłaj nowe pliki z obserwowanego folderu. W trybie paska menu zadania działają także po zamknięciu okna.

Rozpocznij bezpłatny 14-dniowy okres próbny Pro w Bucketeer i potwierdź go za pośrednictwem Apple. Po jego zakończeniu wrócisz do bezpłatnej wersji bez żadnych opłat. Pro to osobny zakup jednorazowy z Chmurą rodzinną, bez subskrypcji.
```

What to Test

```text
Przeciągnij przykładowy PDF z Findera do zasobnika testowego. Naciśnij spację, aby otworzyć podgląd. Zamknij Bucketeer i otwórz go ponownie. Czy masz dostęp do pliku bez ponownego wpisywania kluczy? Z Pro zamontuj w Finderze zasobnik bez szyfrowania po stronie klienta. W TestFlight podaj wersję macOS, dostawcę i kolejne kroki. Pomiń klucze, podpisane łącza i prywatne pliki.
```

### ru

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure Storage` |
| Subtitle | `Ваши файлы в облаке` |
| Keywords | `хранилище,бакет,blob,загрузка,диск,sync,шифрование,backup` |

Promotional text

```text
Выбрали нужный PDF? Нажмите пробел, чтобы посмотреть файл в S3 или Azure. Отправьте ссылку с ограниченным сроком действия.
```

Description

```text
Черновики хранятся в S3, а готовые PDF в Azure. Откройте обе учётные записи в одном окне на Mac. Проверьте документ в режиме быстрого просмотра и отправьте клиенту ссылку с ограниченным сроком действия.

Просмотр и передача файлов бесплатны. Перетащите файл из Finder и следите за передачей в журнале действий. В бакетах S3 с включённым версионированием можно восстановить предыдущую версию файла.

Подключите учётную запись AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces или Storj. Можно также указать свою конечную точку с поддержкой S3. Регистрация в Bucketeer не нужна.

Ключи доступа хранятся в связке ключей macOS. Для каждого бакета можно включить шифрование содержимого новых файлов на Mac перед отправкой. Провайдер по-прежнему видит имена, пути и размеры файлов.

С Pro можно подключать бакеты без шифрования на стороне клиента как диски в Finder. Копируйте файлы между учётными записями, настройте синхронизацию из S3 в Azure по расписанию или автоматическую загрузку новых файлов из выбранной папки. В режиме строки меню задачи продолжают работать, когда вы закрываете окно.

Начните бесплатный пробный период Pro на 14 дней в Bucketeer и подтвердите его через Apple. По его окончании вы вернётесь к бесплатной версии без списания средств. Pro можно купить отдельно один раз с поддержкой семейного доступа, без подписки.
```

What to Test

```text
Перетащите тестовый PDF из Finder в тестовый бакет. Нажмите пробел для просмотра. Завершите работу Bucketeer и снова откройте приложение. Доступен ли файл без повторного ввода ключей? С Pro подключите в Finder бакет без шифрования на стороне клиента. В TestFlight укажите версию macOS, провайдера и последовательность действий. Не отправляйте ключи, подписанные ссылки и личные файлы.
```

### ja

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure ストレージ` |
| Subtitle | `バケットを同期してMacにマウント` |
| Keywords | `クラウド,ファイル,アップロード,転送管理,暗号化,バックアップ,リンク` |

Promotional text

```text
送る前に、そのPDFを確認。S3やAzureでファイルを選び、スペースキーでプレビュー。有効期限付きのリンクで共有できます。
```

Description

```text
下書きはS3、納品用のPDFはAzureに。Macのひとつのウインドウで両方のアカウントを開き、クイックルックで内容を確かめてから、有効期限付きのリンクを取引先に送れます。

ファイルの閲覧と転送は無料です。Finderからファイルをドラッグして、アクティビティログで転送状況を確認できます。バージョニングが有効なS3バケットでは、以前のバージョンを復元できます。

AWS S3、Azure Blob Storage、Cloudflare R2、Backblaze B2、Civo、Wasabi、DigitalOcean Spaces、Storjのアカウントや、S3互換のエンドポイントを使えます。Bucketeerのアカウント登録は不要です。

アクセスキーはmacOSのキーチェーンに保存されます。バケットごとに暗号化を有効にすると、新しいファイルの内容をアップロード前にMacで暗号化します。ファイル名、パス、サイズはプロバイダから見えます。

Proでは、クライアント側の暗号化を使っていないバケットをFinderにマウントできます。アカウント間のコピー、S3からAzureへの定期同期、監視フォルダに追加したファイルの自動アップロードにも対応。メニューバーモードなら、ウインドウを閉じても処理が続きます。

BucketeerでProの14日間無料体験を選び、Appleの確認画面で手続きを完了してください。期間が終わると無料版に戻り、料金は発生しません。Proはファミリー共有に対応した買い切りで、サブスクリプションはありません。
```

What to Test

```text
Finderからテスト用バケットにサンプルのPDFをアップロードし、スペースキーでプレビューしてください。Bucketeerを終了して再度開いたとき、キーを入力し直さずにファイルにアクセスできますか？Proではクライアント側の暗号化を使っていないバケットをFinderにマウントしてください。TestFlightでmacOSのバージョン、プロバイダ名、操作手順をお知らせください。キー、署名付きリンク、個人ファイルは送らないでください。
```

### ko

| Field | Proposed value |
|---|---|
| Name | `Bucketeer: S3 & Azure 스토리지` |
| Subtitle | `버킷 동기화 및 마운트` |
| Keywords | `클라우드,파일관리,업로드,다운로드,암호화,backup,공유링크,폴더전송` |

Promotional text

```text
보내려는 PDF가 맞나요? S3나 Azure에서 파일을 선택하고 스페이스 바를 눌러 확인하세요. 기간이 제한된 링크로 공유하세요.
```

Description

```text
초안은 S3에, 고객에게 보낼 PDF는 Azure에 있나요? Mac의 한 윈도우에서 두 계정을 열고 훑어보기로 문서를 확인한 다음, 고객에게 만료 기한이 있는 링크를 보내세요.

파일 탐색과 전송은 무료입니다. Finder에서 파일을 드래그하고 활동 로그에서 전송 내역을 확인하세요. 버전 관리가 켜진 S3 버킷에서는 이전 버전의 파일을 복원할 수 있습니다.

AWS S3, Azure Blob Storage, Cloudflare R2, Backblaze B2, Civo, Wasabi, DigitalOcean Spaces, Storj 계정을 연결하세요. S3 호환 엔드포인트를 직접 입력할 수도 있습니다. Bucketeer 계정은 필요 없습니다.

액세스 키는 macOS 키체인에 저장됩니다. 버킷별로 암호화를 켜면 새 파일의 내용을 업로드하기 전에 Mac에서 암호화합니다. 제공업체는 파일 이름, 경로, 크기를 볼 수 있습니다.

Pro를 사용하면 클라이언트 측 암호화가 꺼진 버킷을 Finder에 드라이브로 마운트할 수 있습니다. 계정 간 파일 복사, S3에서 Azure로 예약 동기화, 감시 폴더에 추가된 파일의 자동 업로드도 지원합니다. 메뉴 막대 모드에서는 윈도우를 닫아도 작업이 계속됩니다.

Bucketeer에서 Pro 14일 무료 체험을 선택한 후 Apple 확인 화면에서 승인하세요. 체험 기간이 끝나면 요금이 청구되지 않고 무료 버전으로 돌아갑니다. Pro는 가족 공유를 지원하는 일회성 구입 상품이며 구독이 필요 없습니다.
```

What to Test

```text
Finder에서 테스트 버킷에 샘플 PDF를 업로드하고 스페이스 바를 눌러 미리 보세요. Bucketeer를 종료했다가 다시 열어 보세요. 키를 다시 입력하지 않고 파일을 열 수 있나요? Pro에서는 클라이언트 측 암호화가 꺼진 버킷을 Finder에 마운트해 보세요. TestFlight에 macOS 버전, 제공업체, 작업 순서를 알려 주세요. 키, 서명된 링크, 개인 파일은 보내지 마세요.
```

## Support period translations

Use these lines only after [confirming the date](#support-period-draft).
Keep the placeholder out of all exports for App Store Connect.

| Locale | Text to complete |
|---|---|
| en-US | Bucketeer 1.0 receives security and conformity updates through at least {end}, for a minimum of five years from first release. See section 9 of the EULA. |
| en-GB | Bucketeer 1.0 receives security and conformity updates through at least {end}, for a minimum of five years from first release. See section 9 of the EULA. |
| de-DE | Bucketeer 1.0 erhält mindestens bis {end} Sicherheits- und Konformitätsupdates, mindestens fünf Jahre ab der ersten Veröffentlichung. Siehe Abschnitt 9 der EULA. |
| tr | Bucketeer 1.0, ilk kez piyasaya sürüldüğü tarihten itibaren en az beş yıl boyunca, en az {end} sonuna kadar güvenlik ve uygunluk güncellemeleri alır. Lisans sözleşmesinin 9. bölümüne bak. |
| cs | Bucketeer 1.0 bude dostávat aktualizace zabezpečení a shody nejméně do konce měsíce {end}, minimálně pět let od uvedení na trh. Viz oddíl 9 licenční smlouvy. |
| da | Bucketeer 1.0 får sikkerheds- og overensstemmelsesopdateringer til og med mindst {end}, i mindst fem år fra lanceringen. Se afsnit 9 i licensaftalen. |
| fi | Bucketeer 1.0 saa tietoturva- ja vaatimustenmukaisuuspäivityksiä vähintään kuukauden {end} loppuun asti, ainakin viiden vuoden ajan markkinoille tulosta. Katso käyttöoikeussopimuksen kohta 9. |
| no | Bucketeer 1.0 får sikkerhets- og samsvarsoppdateringer minst til og med {end}, i minst fem år fra markedsføringstidspunktet. Se punkt 9 i lisensavtalen. |
| sv | Bucketeer 1.0 får säkerhets- och överensstämmelseuppdateringar åtminstone till och med {end}, i minst fem år från lanseringen. Se avsnitt 9 i licensavtalet. |
| es-ES | Bucketeer 1.0 recibirá actualizaciones de seguridad y conformidad al menos hasta finales de {end}, durante un mínimo de cinco años desde su comercialización. Consulta el apartado 9 del contrato de licencia. |
| fr-FR | Bucketeer 1.0 recevra des mises à jour de sécurité et de conformité au moins jusqu'à fin {end}, pendant cinq ans au minimum après sa mise sur le marché. Voir la section 9 du contrat de licence. |
| it | Bucketeer 1.0 riceverà aggiornamenti di sicurezza e conformità almeno fino alla fine di {end}, per almeno cinque anni dall'immissione sul mercato. Vedi la sezione 9 del contratto di licenza. |
| nl-NL | Bucketeer 1.0 ontvangt minimaal tot en met {end} beveiligings- en conformiteitsupdates, ten minste vijf jaar na marktintroductie. Zie artikel 9 van de licentieovereenkomst. |
| pt-BR | O Bucketeer 1.0 receberá atualizações de segurança e conformidade pelo menos até o fim de {end}, por no mínimo cinco anos a partir do lançamento. Veja a seção 9 do contrato de licença. |
| pt-PT | O Bucketeer 1.0 receberá atualizações de segurança e conformidade pelo menos até ao fim de {end}, durante um mínimo de cinco anos após a colocação no mercado. Consulte a secção 9 do contrato de licença. |
| el | Το Bucketeer 1.0 θα λαμβάνει ενημερώσεις ασφαλείας και συμμόρφωσης τουλάχιστον έως το τέλος του μήνα {end}, για τουλάχιστον πέντε έτη από τη διάθεση στην αγορά. Δείτε την ενότητα 9 της άδειας χρήσης. |
| hu | A Bucketeer 1.0 biztonsági és megfelelőségi frissítéseinek garantált időtartama a forgalomba hozataltól számított legalább öt év. A támogatás legalább {end} végéig tart. Lásd a licencszerződés 9. szakaszát. |
| pl | Bucketeer 1.0 będzie otrzymywać aktualizacje zabezpieczeń i zgodności co najmniej do końca miesiąca {end}, przez minimum pięć lat od wprowadzenia na rynek. Zobacz punkt 9 umowy licencyjnej. |
| ru | Обновления безопасности и соответствия требованиям для Bucketeer 1.0 будут выходить как минимум до конца месяца {end} и не менее пяти лет с момента выхода на рынок. См. раздел 9 лицензионного соглашения. |
| ja | Bucketeer 1.0には、市場投入から5年以上、少なくとも{end}末まで、セキュリティと適合性に関するアップデートを提供します。使用許諾契約の第9条をご覧ください。 |
| ko | Bucketeer 1.0은 출시일로부터 최소 5년 동안, 적어도 {end} 말까지 보안 및 규정 준수 업데이트를 제공합니다. 사용권 계약 제9조를 참조하세요. |
