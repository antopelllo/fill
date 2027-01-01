# Release-Guide: GitHub, F-Droid, Play Store, itch.io

Stand: 01.01.2027 · Version 1.0.0 (versionCode 18)

Vom sauberen Checkout bis zu den Upload-Dateien. Pfade relativ zum
Projektordner; `X.Y.Z`/`N` = neue Version und versionCode (nächstes Release
z. B. `1.1.0`/`18`). Abhakliste und
Doku-Pflege: [`MAINTENANCE.md`](../MAINTENANCE.md).

## 0. Ergebnis

`tools/package_releases.sh` legt in `dist/fill-X.Y.Z/` ab (nicht im Git):

| Datei | Zweck |
|---|---|
| `fill-X.Y.Z-release.apk` | Direktinstallation, GitHub-Release |
| `fill-X.Y.Z-play.aab` | Google Play |
| `fill-X.Y.Z-fdroid-unsigned.apk` | F-Droid-Einreichung (F-Droid signiert selbst) |
| `fill-X.Y.Z-itch-web.zip` | itch.io HTML5 |
| `SHA256SUMS-X.Y.Z.txt` | Prüfsummen |

## 1. Einmalige Voraussetzungen

- Godot **4.7.2** (Standard, nicht .NET) mit Export-Templates.
- JDK 17+ und Android SDK (Platform 36, Build-Tools); in Godot unter
  *Editor → Editor-Einstellungen → Export → Android* eintragen.
- Gradle-Vorlage: `tools/install_android_template.sh` (entpackt nach
  `android/`, gitignoriert).
- Release-Keystore: `~/.config/fill/fill-release.keystore` (Alias `fill`),
  Passwort in `~/.config/fill/keystore-password.txt`. Neu anlegen nur mit
  `tools/create_release_keystore.sh`. **Backup außerhalb des Rechners** –
  ohne Keystore keine Play-Updates.

## 2. Version erhöhen

```bash
tools/bump_app_version.sh X.Y.Z N
```

Setzt `config/version` und `version/code`/`version/name` in allen
Android-Presets. versionCode muss bei jedem Upload steigen.

## 3. Bauen und paketieren

```bash
export GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64"
export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
export FILL_KEYSTORE_PASSWORD="$(cat "$HOME/.config/fill/keystore-password.txt")"

python3 tools/check_repo_hygiene.py
tools/run_checks.sh
tools/package_releases.sh                 # Web permissiv (Browser-TTS)
tools/package_releases.sh --with-piper    # Web mit Piper-Medium (GPLv3+)
tools/package_releases.sh --skip-build    # nur vorhandene Builds paketieren
```

Weitere Schalter: `--skip-android`, `--skip-web`. Die Keystore-Felder in
`export_presets.cfg` bleiben leer; Zugangsdaten kommen nur über die
Umgebungsvariablen (`GODOT_ANDROID_KEYSTORE_RELEASE_*`).

Prüfen:

```bash
(cd dist/fill-X.Y.Z && sha256sum -c SHA256SUMS-X.Y.Z.txt)
"$ANDROID_HOME/build-tools/36.0.0/apksigner" verify --print-certs \
  dist/fill-X.Y.Z/fill-X.Y.Z-release.apk
jarsigner -verify dist/fill-X.Y.Z/fill-X.Y.Z-play.aab | head
```

## 4. GitHub

```bash
git tag -a vX.Y.Z -m "Fill X.Y.Z"
git push origin main
git push origin vX.Y.Z
gh release create vX.Y.Z dist/fill-X.Y.Z/*.apk dist/fill-X.Y.Z/*.aab \
  dist/fill-X.Y.Z/*.zip dist/fill-X.Y.Z/SHA256SUMS-X.Y.Z.txt \
  --title "Fill X.Y.Z" --notes-file /tmp/fill-X.Y.Z-notes.md
```

Release-Notes aus dem obersten `CHANGELOG.md`-Abschnitt. Für die
Direktinstallation die `release.apk` verlinken, nicht die unsignierte
F-Droid-APK.

Ein Codeberg-Spiegel ist optional: Remote `codeberg` anlegen, `main` und Tags
pushen, URLs mit `tools/set_repo_url.sh <github-url> <codeberg-url>` in
Metadaten und Texten nachziehen.

## 5. F-Droid

1. `fdroid/org.fill.learning.yml`: `versionName`, `versionCode`,
   `commit: vX.Y.Z`, `CurrentVersion`, `CurrentVersionCode`.
2. Tag `vX.Y.Z` ist gepusht.
3. Einreichung (GitLab-Login nötig):
   - RFP #4891 unter <https://gitlab.com/fdroid/rfp/-/work_items/4891>
     aktualisieren,
     oder
   - Merge Request in <https://gitlab.com/fdroid/fdroiddata>:
     `metadata/org.fill.learning.yml` übernehmen.
   Text und Angaben: [`FDROID_SUBMISSION.md`](FDROID_SUBMISSION.md).
4. Im `fdroiddata`-Checkout prüfen:
   ```bash
   fdroid rewritemeta org.fill.learning
   fdroid lint org.fill.learning
   fdroid build org.fill.learning
   ```

Der Build nutzt `fdroid/prebuild.sh` (Godot + Templates) und
`fdroid/build.sh` (unsignierte APK). Die Android-APK enthält keine
GPL-Binaries (System-TTS), keine Internet-Berechtigung, kein Tracking.
Lizenz: Code MIT, Bilder, eigene Musik/Sounds und Lerninhalte
CC BY-NC-SA 4.0 (Anti-Feature `NonFreeAssets`, siehe `NOTICE`);
Fremdlizenzen in `LICENSES/` und
`THIRD-PARTY-NOTICES.md`.

## 6. Google Play

### 6.1 AAB hochladen

1. Play Console → Testtrack → *Neue Version* → `fill-X.Y.Z-play.aab`.
2. Release-Notes aus `CHANGELOG.md`, Track veröffentlichen.
3. Auf Geräten testen (`RELEASE.md` §3), dann gestaffelt in Produktion
   (10 % → 50 % → 100 %).

### 6.2 Store-Eintrag

- **App-Name:** Fill – Lernabenteuer; **Kurz- und Volltext:**
  [`STORE_LISTING.md`](STORE_LISTING.md).
- **Icon:** `store/icon-512.png` (512×512).
- **Feature-Grafik:** `store/feature-graphic-1024x500.png`, erzeugt mit
  `python3 tools/generate_store_graphics.py` (zusammen mit
  `store/itch-cover-630x500.png`).
- **Screenshots:** `store/screenshots/*.png` (1280×720, Querformat),
  aufgenommen mit `tools/_shot_product.gd`; Kopie in `docs/screenshots/`.
- **Vorstellungsvideo:** `tools/make_promo_video.sh` erzeugt
  `store/video/fill-promo-1080p.mp4` (1920×1080, gitignoriert). Play nimmt nur
  eine **YouTube-URL**: Video auf YouTube hochladen (öffentlich oder nicht
  gelistet, Werbung aus) und die URL im Store-Eintrag eintragen.
- **Kategorie:** Bildung; **Zielgruppe:** Kinder.
- **Datenschutz-URL:** `https://antopelllo.github.io/fill/privacy.html`
  (Inhalt aus `PRIVACY.md`).

### 6.3 Data Safety und Inhaltsbewertung

- Datenerhebung und -weitergabe: keine; keine Werbe-ID.
- Löschung: Deinstallation oder „Fortschritt löschen“ im Elternbereich.
- Inhaltsbewertung: keine Gewalt, keine Käufe, keine Nutzerinteraktion,
  keine Standortfreigabe.

## 7. itch.io

```bash
tools/install_butler.sh                  # installiert/aktualisiert butler
butler login                             # einmalig
tools/publish_itch.sh --build --with-apk
```

- Ziel `fill-a-gab-games/fill-lernabenteuer:html5` (APK-Channel `android`),
  überschreibbar mit `ITCH_TARGET`/`ITCH_CHANNEL`.
- `--no-piper` baut permissiv (Browser-TTS), `--dry-run` zeigt nur an,
  `--force` lädt auch unveränderte Builds.
- Beim ersten Push eines Channels im Dashboard „This file will be played in
  the browser“ setzen; Viewport 1280×720, Vollbild-Knopf an.
- Seitentext, Screenshots und Cover (`store/itch-cover-630x500.png`) im
  Dashboard aktualisieren (itch erlaubt höchstens 15 Screenshots).
- Piper-Builds brauchen das GPLv3-Quellenangebot (`LICENSES/SOURCE-OFFER.md`,
  `LICENSES/GPL-3.0.txt`); `tools/build_web.sh` legt beides bei.

## 8. Nach dem Release

- [ ] Prüfsummen bei allen Uploads.
- [ ] F-Droid-MR/RFP mit Tag verlinkt.
- [ ] Play-Testtrack auf mindestens einem Gerät geprüft.
- [ ] itch.io im Browser und auf Android getestet.
- [ ] Datenschutz-URL erreichbar.
- [ ] `HANDOFF.md` und `RELEASE.md` auf den neuen Stand gebracht.

## 9. Grenzen

- Piper gibt es nur im Web-/Linux-Build; Android nutzt System-TTS.
- F-Droid baut selbst; Änderungen an `fdroid/prebuild.sh` können die Aufnahme
  verzögern.
- Markenrecherche „Fill“ vor kommerzieller Veröffentlichung: `RELEASE.md` §4.
