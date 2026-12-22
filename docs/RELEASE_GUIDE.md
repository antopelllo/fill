# Release-Guide: GitHub/Codeberg, F-Droid, Play Store, itch.io

Stand: 23.12.2026 · Version 1.5.0 (versionCode 13)

Diese Anleitung führt von einem sauberen Checkout bis zu den Upload-Dateien.
Alle Pfade sind relativ zum Projektordner.

## 0. Was am Ende herauskommt

`tools/package_releases.sh` legt in `dist/fill-1.5.0/` ab:

| Datei | Zweck |
|---|---|
| `fill-1.5.0-fdroid-unsigned.apk` | F-Droid-Einreichung (F-Droid signiert selbst) |
| `fill-1.5.0-release.apk` | Direktinstallation / GitHub-/Codeberg-Release |
| `fill-1.5.0-play.aab` | Google Play Console Upload |
| `fill-1.5.0-itch-web.zip` | itch.io HTML5-Upload |
| `SHA256SUMS-1.5.0.txt` | Prüfsummen für alle Dateien |

`dist/` ist per `.gitignore` ausgeschlossen und gehört **nicht** ins Repository.

## 1. Einmalige Voraussetzungen

- Godot **4.7.2** (Standard, nicht .NET) und die passenden Export-Templates.
- JDK 17+ und Android SDK (Platform 36, Build-Tools, Platform-Tools).
  In Godot unter *Editor → Editor-Einstellungen → Export → Android* eintragen.
- Für das AAB: `tools/install_android_template.sh` einmal ausführen
  (entpackt die Gradle-Vorlage nach `android/build/`).
- Release-Keystore. Für dieses Release liegt er lokal unter
  `~/.config/fill/fill-release.keystore` (Alias `fill`), das Passwort in
  `~/.config/fill/keystore-password.txt` (nur Leserecht für dich).

> **Keystore jetzt sichern.** Ohne Keystore + Passwort sind keine Play-Updates
> möglich. Kopiere beide Dateien in deinen Passwortmanager bzw. auf einen
> verschlüsselten Datenträger. Nichts davon darf ins Repository.

Eigener Keystore (falls du den lokalen nicht nutzt):

```bash
export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
tools/create_release_keystore.sh
```

## 2. Version erhöhen (bei jedem Store-Update)

```bash
tools/bump_app_version.sh 1.5.0 13
```

Setzt `application/config/version` und `version/code`/`version/name` in allen
Android-Presets. `versionCode` muss bei jedem Play-Upload steigen.

## 3. Alles bauen und paketieren

```bash
export GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64"
export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
export FILL_KEYSTORE_PASSWORD="$(cat "$HOME/.config/fill/keystore-password.txt")"

python3 tools/check_repo_hygiene.py        # keine Secrets/Build-Artefakte
tools/package_releases.sh                 # Web permissiv (ohne Piper), ~43 MB
tools/package_releases.sh --with-piper    # Web mit Piper-Medium-Stimmen (GPLv3+, ~247 MB)
tools/package_releases.sh --skip-build    # nur vorhandene Builds paketieren
```

`export_presets.cfg` bleibt im Repo, aber die Keystore-Felder müssen leer
bleiben. Zugangsdaten kommen nur über die Umgebungsvariablen oben.

Ergebnis prüfen:

```bash
ls -lh dist/fill-1.5.0/
(cd dist/fill-1.5.0 && sha256sum -c SHA256SUMS-1.5.0.txt)
"$ANDROID_HOME/build-tools/36.0.0/apksigner" verify --print-certs \
  dist/fill-1.5.0/fill-1.5.0-release.apk
jarsigner -verify dist/fill-1.5.0/fill-1.5.0-play.aab | head
```

## 4. GitHub hochladen

Repository anlegen (leer, ohne README), dann:

```bash
git remote add origin https://github.com/antopelllo/fill.git
git push -u origin main
git push origin v1.5.0
```

Release anlegen (GitHub → Releases → *Draft a new release* → Tag `v1.5.0`):

- `fill-1.5.0-release.apk`
- `fill-1.5.0-play.aab` (optional; Play-Upload reicht)
- `fill-1.5.0-itch-web.zip`
- `SHA256SUMS-1.5.0.txt`

Die F-Droid-unsigned-APK nicht als Installationsdatei anbieten – sie ist
unsigniert. Für direkte Installation die `release.apk` verwenden.

## 5. Codeberg als Spiegel

Sobald dein Codeberg-Repo existiert (URL unten ersetzen):

```bash
git remote add codeberg https://codeberg.org/DEINNAME/fill.git
git push codeberg main
git push codeberg v1.5.0
```

Auf Codeberg unter *Releases* dieselben Dateien anhängen. Beide Remotes
bleiben aktuell mit:

```bash
git push origin main && git push codeberg main
git push origin --tags && git push codeberg --tags
```

Ist Codeberg noch nicht eingerichtet, kannst du diesen Abschnitt überspringen;
GitHub allein reicht für den Start.

## 6. F-Droid einreichen

### 6.1 Metadaten anpassen

`fdroid/org.fill.learning.yml` ist bereits auf GitHub gesetzt. Wenn du später
einen Codeberg-Mirror ergänzt, einmalig beide URLs setzen:

```bash
tools/set_repo_url.sh https://github.com/antopelllo/fill \
                      https://codeberg.org/DEINNAME/fill
```

Das ersetzt die Repo-URLs in F-Droid-Metadaten, Release-Guide,
Store-Texten und Datenschutzerklärung. Prüfe danach:

```bash
grep -n "SourceCode\|Repo:\|IssueTracker\|Changelog" fdroid/org.fill.learning.yml
```

### 6.2 Tag veröffentlichen

F-Droid baut aus einem Tag. Der Tag muss gepusht sein:

```bash
git tag -a v1.5.0 -m "Fill 1.5.0"   # falls noch nicht vorhanden
git push origin v1.5.0
git push codeberg v1.5.0
```

### 6.3 Einreichung

Zwei Wege (einer genügt):

1. **RFP (Request For Packaging):** Issue im GitLab-Projekt `fdroid/rfp`
   anlegen: <https://gitlab.com/fdroid/rfp/-/issues/new>. Titel:
   `RFP: Fill – Lern-App für Vorschule bis Klasse 4 (org.fill.learning)`.
   Inhalt: Repo-URL, Lizenz MIT für den Code und Fill Art License 1.0 für die
   Recraft-Kunst-Assets, Kategorie Education, keine Tracking-/Werbefeatures,
   Hinweis „Android nutzt System-TTS, keine GPL-Binaries in der APK“.
   Vorlage: [`docs/FDROID_SUBMISSION.md`](FDROID_SUBMISSION.md).
   Falls GitLab die Registrierung blockiert: Ersatzweise im Forum unter
   <https://forum.f-droid.org/c/apps/9> mit Tag `fdroiddata` posten.
2. **Merge Request:** `https://gitlab.com/fdroid/fdroiddata` forken, Datei
   `metadata/org.fill.learning.yml` aus diesem Repo übernehmen, committen und
   MR gegen `master` stellen:
   <https://gitlab.com/fdroid/fdroiddata/-/merge_requests>

Vor dem MR lokal prüfen:

```bash
# im fdroiddata-Checkout
fdroid rewritemeta org.fill.learning
fdroid lint org.fill.learning
fdroid build org.fill.learning
```

Der Build nutzt `fdroid/prebuild.sh` (Godot + Templates) und
`fdroid/build.sh` (unsigniertes APK). F-Droid signiert selbst.

Wichtig für die Einreichung:

- Repo öffentlich, Tag `v1.5.0` vorhanden.
- Keine GPL-Binaries in der Android-APK (Piper ist per Exportfilter
  ausgeschlossen; die App nutzt System-TTS).
- `NOTICE`, `THIRD-PARTY-NOTICES.md`, `LICENSES/` und
  `LICENSES/ANIMAL-SOUNDS.md` liegen in der APK bei; darin enthalten sind
  `LICENSES/FILL-ART-LICENSE-1.0.txt` und `LICENSES/ART-ASSETS.md`.
- Keine Internet-Berechtigung, kein Tracking, keine Werbung.

## 7. Google Play Store

### 7.1 AAB hochladen

1. Play Console → *App erstellen* (Name z. B. „Fill – Lernabenteuer“,
   Standardsprache Deutsch, App, kostenlos).
2. *Interner Test* → *Neue Version* → `fill-1.5.0-play.aab` hochladen.
3. Release-Notes aus `CHANGELOG.md` übernehmen, Track „Intern“ veröffentlichen.
4. Erst nach erfolgreichem Test in „Geschlossen“/„Produktion“ befördern.

### 7.2 Store-Eintrag

- **App-Name:** Fill – Lernabenteuer
- **Kurztext (max. 80 Zeichen):** „Lernen für Vorschule bis Klasse 4 – offline, werbefrei, ohne Tracking.“
- **Volltext:** siehe `docs/STORE_LISTING.md`
- **Icon:** `store/icon-512.png` (512×512)
- **Feature-Grafik:** `store/feature-graphic-1024x500.png`
- **Screenshots:** mindestens 2 Querformat-Screenshots (Handy/Tablet);
  selbst aus der App aufnehmen (Hauptmenü, Aufgabe, Minigame, Elternbereich).
- **Kategorie:** Bildung; **Altersfreigabe:** Kinder (keine Werbung, keine
  Käufe, keine externen Links).
- **Datenschutz-URL:** `https://antopelllo.github.io/fill/privacy.html`
  (GitHub Pages, bereits aktiv; Inhalt aus `PRIVACY.md`).

### 7.3 Data Safety / Inhaltsbewertung

- Datenerhebung: **keine**; Datenweitergabe: **keine**; keine Werbe-ID.
- Daten sicher übertragen: nicht zutreffend (keine Übertragung).
- Löschung: Deinstallation oder „Fortschritt löschen“ im Elternbereich.
- Inhaltsbewertung: keine Gewalt, keine Angstinhalte, keine Käufe, keine
  Nutzerinteraktion, keine Standortfreigabe.
- Zielgruppe: Kinder; die App enthält keine Werbung und keine externen Links
  für Kinder.

## 8. itch.io

Direkt per butler (empfohlen, hält die Seite aktuell):

```bash
tools/install_butler.sh      # installiert/aktualisiert butler nach ~/.local/bin
butler login                 # einmalig, öffnet den Browser
tools/publish_itch.sh --build --with-apk
```

`--build` erzeugt standardmäßig den itch-Web-Build mit den beiden
Piper-Medium-Stimmen (`de_DE-thorsten-medium`, `en_GB-cori-medium`). Für einen
permissiven Build ohne Piper: `tools/publish_itch.sh --build --no-piper`.

Das Ziel ist standardmäßig `fill-a-gab-games/fill-lernabenteuer:html5`
(überschreibbar mit `ITCH_TARGET`/`ITCH_CHANNEL`). `--dry-run` zeigt den
Upload vorher an, `--force` lädt auch bei unverändertem Build.

> Meldet butler `api.itch.io: HTTP 403 – not available in your location`, den
> Upload von einem Rechner mit itch-Zugang ausführen oder das ZIP
> (`fill-<version>-itch-web.zip`) im itch.io-Dashboard hochladen.

Beim **ersten** Push legt butler den Channel `html5` an. Danach einmalig im
Dashboard unter *Edit game → Uploads* die neue Datei mit „This file will be
played in the browser“ markieren und speichern. Weitere Pushes auf denselben
Channel aktualisieren den Web-Build automatisch.

Manuell im Dashboard:

1. *Dashboard → Create new project*.
2. **Kind of project:** HTML.
3. `fill-1.5.0-itch-web.zip` hochladen und „This file will be played in the
   browser“ aktivieren.
4. **Viewport:** 1280 × 720, „Fullscreen button“ an, „Mobile“ optional.
5. Der Standard-Upload (`tools/publish_itch.sh --build`) enthält Piper mit den
   Medium-Stimmen (ca. 247 MB) und bevorzugt sie bei aktivierter neuronaler
   Stimme. Der permissive Build (~43 MB, `--no-piper`) enthält kein Piper; die
   Sprachausgabe läuft dann über Browser-TTS. Beim Piper-Build liegt das
   GPLv3-Quellenangebot bei.
6. Als zusätzlichen Download kann die `release.apk` angeboten werden.
7. Preis 0 oder „Name your own price“, Sichtbarkeit öffentlich.

## 9. Nach dem Release

- [ ] Keystore + Passwort gesichert (Passwortmanager/Offsite-Backup).
- [ ] `SHA256SUMS-1.5.0.txt` zu allen Uploads gelegt.
- [ ] GitHub- und Codeberg-Release identisch.
- [ ] F-Droid-MR/RFP mit Repo-URL und Tag verlinkt.
- [ ] Play-Testtrack auf mindestens einem Gerät geprüft.
- [ ] itch.io-Seite im Browser und auf einem Android-Gerät getestet.
- [ ] Datenschutz-URL erreichbar (HTTPS, ohne Login).
- [ ] Nächste Version: `tools/bump_app_version.sh <version> <code>`.

## 10. Bekannte Grenzen

- Piper/neuronale Stimme ist nur im Web-/Linux-Build enthalten. Android nutzt
  System-TTS; ein Android-Port (z. B. sherpa-onnx) ist ein separates Projekt.
- Ohne Release-Keystore kein Play-Upload und keine Update-Möglichkeit.
- F-Droid baut die App selbst; Änderungen an nativen Abhängigkeiten oder
  Download-Schritten in `prebuild.sh` können die Aufnahme verzögern.
- „Fill“ ist ein häufiges Wort. Vor einer kommerziellen Veröffentlichung wird
  eine Markenrecherche in Nizza-Klasse 9/41/42 empfohlen (siehe `RELEASE.md`).
