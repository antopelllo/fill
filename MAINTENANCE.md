# Aktualisieren, veröffentlichen, verteilen

Stand: 01.12.2026

Diese Datei ist die Abhakliste für alles, was nach einer Änderung aktuell
werden muss. Wenn du **„Aktualisiere alles“** sagst, arbeite ich sie von oben
nach unten ab. Die Beispiele verwenden 1.0.6 / Code 7 nur zur Illustration; beim
Abarbeiten durch die tatsächliche Version ersetzen. Detailanleitungen bleiben
daneben gültig:

- App-Release, Stores, Uploads: [`docs/RELEASE_GUIDE.md`](docs/RELEASE_GUIDE.md)
- Inhalte ohne App-Update: [`CONTENT_UPDATES.md`](CONTENT_UPDATES.md)
- offene P0-Punkte: [`RELEASE.md`](RELEASE.md)

## 0. Ansagen und was sie auslösen

| Du sagst | Ich mache | Du machst danach |
|---|---|---|
| **„Aktualisiere alles“** | Patch-Release (z. B. 1.0.6 / Code 7): Doku, Zähler, Screenshots prüfen, alle Checks, Builds paketieren, Git committen/taggen/pushen, GitHub-Release, itch.io. Play- und F-Droid-Unterlagen vorbereiten. | Play: geschlossenen Test abschließen; Upload erst zum offiziellen Release. F-Droid-MR/RFP abschicken (Login nötig). |
| **„Aktualisiere alles auf 1.1.0“** | dasselbe mit der genannten Version (versionCode automatisch +1) | wie oben |
| **„Nur Doku“** | Version/Zähler/Screenshots abgleichen, `check_docs_sync.py`, Git committen und pushen. Kein Build. | – |
| **„Nur Inhalte“** | Content-Paket bauen/prüfen, `content-<pack>@<version>` taggen, GitHub-Release über die CI. | Link an Eltern/Schulen weitergeben. |
| **„Nur Store“** | Store-Texte, Grafiken und Screenshots prüfen/aktualisieren, `docs/`-Kopie angleichen. | Play Console/itch.io hochladen. |
| **„Nur Git“** | Offene Änderungen prüfen, sinnvoll committen, `main` und Tags pushen. | – |
| **„Status“** | Nur prüfen und berichten: Git-Status, Version, Zähler, veraltete Doku, letzte Releases. Nichts ändern. | entscheiden, was als Nächstes kommt |

**Wichtig:** Play Console und F-Droid brauchen deinen Login. Ich liefere die
fertigen Dateien und Texte; hochladen/einreichen musst du diese beiden.

## 1. Quellen der Wahrheit

| Was | Einzige Quelle | Wird gespiegelt nach |
|---|---|---|
| App-Version | `project.godot` → `config/version` | `export_presets.cfg` (per Skript), `SECURITY.md`, `docs/RELEASE_GUIDE.md`, `docs/STORE_LISTING.md`, `README.md`, `docs/index.html`, `fdroid/org.fill.learning.yml`, `CHANGELOG.md` |
| Android-`versionCode` | `export_presets.cfg` | `fdroid/org.fill.learning.yml` |
| Aufgaben/Abschnitte | `data/lessons/*.json` | `HANDOFF.md`, `ARCHITECTURE.md`, `FEATURES.md`, `CHANGELOG.md`, `docs/index.html` |
| Bildbibliothek | `data/picture_index.json` + `assets/ui/` | `HANDOFF.md`, `ARCHITECTURE.md`, `creator/images.js` |
| Screenshots | `store/screenshots/*.png` | `docs/screenshots/*.png` (byte-identisch), `README.md`, `docs/index.html` |
| Store-Texte | `docs/STORE_LISTING.md` | Play Console, F-Droid, itch.io (manuell) |
| Datenschutz | `PRIVACY.md` | `docs/privacy.html` |
| Lizenzen | `LICENSES/` (inkl. `ART-ASSETS.md`, `FILL-ART-LICENSE-1.0.txt`), `ASSET_PROVENANCE.md`, `THIRD-PARTY-NOTICES.md`, `NOTICE` | App-Paket, Credits-Screen, Website |
| F-Droid | `fdroid/org.fill.learning.yml` | `fdroiddata`-MR (extern) |
| Content-Pakete | `data/content_packs/<pack_id>.json` | GitHub-Release über `content-*`-Tag |

Automatischer Abgleich: `python3 tools/check_docs_sync.py --verbose`
(Version, `versionCode`, Aufgaben-, Abschnitts- und Bildzahlen, Screenshot-
Kopien, Store-Grafiken). Das Skript läuft auch in `tools/run_checks.sh`.

## 2. Was ändert sich wodurch?

| Auslöser | Muss aktualisiert werden | Prüfung | Upload |
|---|---|---|---|
| **Neue/geänderte Aufgaben** | `data/lessons/*.json`; Zähler in `HANDOFF.md`, `ARCHITECTURE.md`, `FEATURES.md`, `CHANGELOG.md`, ggf. `docs/index.html`; Content-Paket-Spec | `validate_lessons.py`, `check_content_packs.gd`, `run_checks.sh` | Content-Tag → GitHub-Release (CI) oder App-Release |
| **Neue Bilder/Grafiken/Töne** | `data/picture_index.json`, `creator/images.js` neu erzeugen, `ASSET_PROVENANCE.md`, `LICENSES/ART-ASSETS.md`, `LICENSES/`, `THIRD-PARTY-NOTICES.md`; Bildanzahl in `HANDOFF.md`/`ARCHITECTURE.md` | `generate_creator_images.py --check`, `check_credits.gd`, `check_animal_sounds.py` | App-Release (Bilder sind nicht per Content-Paket nachlieferbar) |
| **UI, Code, Engine** | `CHANGELOG.md`, `HANDOFF.md` („Letzte Änderungen“, offene Punkte), ggf. `ARCHITECTURE.md`/`FEATURES.md`; Screenshots bei sichtbaren Änderungen | `run_checks.sh`, Gerätetest | Play-AAB, GitHub-APK, F-Droid, itch.io |
| **Neues Release** | Version + `versionCode`, alle Stellen aus §1, `RELEASE.md`-Statustabelle | `check_docs_sync.py`, `run_checks.sh`, Prüfsummen/Signaturen | GitHub-Tag + Release, Play, F-Droid, itch |
| **Screenshots** | `store/screenshots/`, identische Kopie in `docs/screenshots/`, Bildunterschriften in `README.md`/`docs/index.html` (inkl. Versionsangabe) | `check_docs_sync.py`, `check_repo_hygiene.py` | Play Console, itch.io, GitHub Pages |
| **Store-Text/Icon/Feature-Grafik** | `docs/STORE_LISTING.md`, `store/icon-512.png`, `store/feature-graphic-1024x500.png`, `store/itch-cover-630x500.png` | Sichtprüfung, `check_docs_sync.py` (Dateien vorhanden) | Play Console, F-Droid, itch.io |
| **Datenschutz/Recht** | `PRIVACY.md`, `docs/privacy.html`, `SECURITY.md`, `LICENSE_AUDIT.md`, `THIRD-PARTY-NOTICES.md` | `check_credits.gd`, `check_repo_hygiene.py` | Website, Play Data-Safety, F-Droid |
| **F-Droid-Metadaten** | `fdroid/org.fill.learning.yml` (Version, Code, Tag, `CurrentVersion*`), `fdroid/README.md`, `docs/FDROID_SUBMISSION.md` | `check_docs_sync.py`, `fdroid lint` (extern) | `fdroiddata`-MR (du) |
| **Nur Doku** | betroffene `.md`/`.html`; Historie in `CHANGELOG.md` **nicht** rückwirkend ändern | `check_docs_sync.py` | GitHub (Pages aus `docs/`) |

## 3. Ablauf „Aktualisiere alles“

### 3.1 Bestandsaufnahme

```bash
git status --short
git log --oneline -5
git tag --sort=-v:refname | head -3
python3 tools/check_docs_sync.py --verbose
```

- Nächste Version festlegen: Patch (1.0.5 → 1.0.6) als Standard, Minor/Major
  nur auf Ansage. `versionCode` immer +1.
- Offene Änderungen kurz sichten: keine Secrets, keine Build-Ordner, keine
  halbfertigen Experimente mitcommitten.

### 3.2 Version und Doku

```bash
tools/bump_app_version.sh 1.0.6 7
```

Danach in dieser Reihenfolge:

1. `CHANGELOG.md`: `## [Unreleased]` in `## [1.0.6] – JJJJ-MM-TT` umbenennen,
   Änderungen und Gesamtstand eintragen; Bildanzahl im Eintrag prüfen.
2. `HANDOFF.md`: Datum in Zeile 1, Release-Eintrag unter „Letzte Änderungen“,
   Zähler, Build-Größen, offene Punkte.
3. `ARCHITECTURE.md`, `FEATURES.md`: Aufgaben-/Abschnitts-/Bildzahlen und
   neue Aufgabentypen.
4. `README.md`, `docs/index.html`: Versionsangabe bei den Screenshots,
   Aufgaben-/Mathe-Zahlen, neue Funktionen.
5. `SECURITY.md`, `docs/RELEASE_GUIDE.md`, `docs/STORE_LISTING.md`,
   `RELEASE.md`: Version, Code, Datum, Statustabelle.
6. `fdroid/org.fill.learning.yml`: `versionName`, `versionCode`, `commit`,
   `CurrentVersion`, `CurrentVersionCode`; dazu `fdroid/README.md` und
   `docs/FDROID_SUBMISSION.md`.
7. `PRIVACY.md`/`docs/privacy.html` nur bei inhaltlicher Änderung.
8. Screenshots nur bei sichtbaren UI-Änderungen: neu aufnehmen, nach
   `store/screenshots/`, byte-identisch nach `docs/screenshots/` kopieren.
   Der komplette Produkt-Screenshot-Satz lässt sich mit `tools/_shot_product.gd`
   reproduzierbar aufnehmen (Modi `home`, `math`, `deutsch`, `english`, `audio`,
   `code`, `wimmel_world`, `wimmel_game`, `minigames`, `fuehrerschein`,
   `certificate`, `avatar`, `stickers`, `parent_plan`, `parent_heatmap`,
   `parent_weak`). Legacy-Einzelshots: `tools/_shot_store.gd`,
   `tools/_shot_fuehrerschein.gd`. Beispiel:
   `FILL_SAVE_DIR=$(mktemp -d) FILL_SHOT_MODE=home \
   FILL_SHOT_PATH=/tmp/01-hauptmenue.png DISPLAY=:0 \
   "$GODOT_BIN" --path . --script res://tools/_shot_product.gd`.
   Wichtig: Godot braucht für echte Bildinhalte ein Display (kein
   `--headless`).

### 3.3 Prüfen

```bash
python3 tools/validate_lessons.py
python3 tools/check_brands.py
python3 tools/check_docs_sync.py
python3 tools/check_repo_hygiene.py
GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64" tools/run_checks.sh
```

Alles muss mit Exit-Code 0 enden. `run_checks.sh` bündelt Inhalte, Marken,
Doku-Abgleich, Import, Save, Szenen, Credits, Mathe, UI, Audio, Platzierung
und Puzzle.

### 3.4 Bauen und paketieren

```bash
export GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64"
export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
export FILL_KEYSTORE_PASSWORD="$(cat "$HOME/.config/fill/keystore-password.txt")"
tools/package_releases.sh
# optional: tools/package_releases.sh --with-piper  (Web mit Piper, GPLv3+)
```

Ergebnis prüfen:

```bash
ls -lh dist/fill-1.0.6/
(cd dist/fill-1.0.6 && sha256sum -c SHA256SUMS-1.0.6.txt)
"$ANDROID_HOME/build-tools/36.0.0/apksigner" verify --print-certs \
  dist/fill-1.0.6/fill-1.0.6-release.apk
jarsigner -verify dist/fill-1.0.6/fill-1.0.6-play.aab | head
```

Build-Größen danach in `HANDOFF.md` und `RELEASE.md` eintragen.

### 3.5 Git

```bash
git add -A
git commit -m "Release 1.0.6: <Kurzfassung>"
git tag -a v1.0.6 -m "Fill 1.0.6"
git push origin main
git push origin v1.0.6
```

Vor dem Commit muss `tools/check_repo_hygiene.py` grün sein. `build/`, `dist/`,
`android/`, `.godot/`, APK/AAB/ZIP und Keystores bleiben draußen.

### 3.6 GitHub-Release

Release-Notes aus dem obersten `CHANGELOG.md`-Abschnitt:

```bash
gh release create v1.0.6 \
  "dist/fill-1.0.6/fill-1.0.6-release.apk" \
  "dist/fill-1.0.6/fill-1.0.6-play.aab" \
  "dist/fill-1.0.6/fill-1.0.6-fdroid-unsigned.apk" \
  "dist/fill-1.0.6/fill-1.0.6-itch-web.zip" \
  "dist/fill-1.0.6/SHA256SUMS-1.0.6.txt" \
  --title "Fill 1.0.6" --notes-file /tmp/fill-1.0.6-notes.md
```

Die F-Droid-APK ist unsigniert und nur für die Einreichung gedacht; für die
Direktinstallation die `release.apk` verlinken.

### 3.7 itch.io

```bash
tools/publish_itch.sh --with-apk
# nur zeigen: tools/publish_itch.sh --dry-run
# neu bauen:  tools/publish_itch.sh --build --with-apk
```

Ziel: `fill-a-gab-games/fill-lernabenteuer:html5` (APK-Channel `android`).
Nach dem ersten Push einmalig im Dashboard „Play in browser“ setzen.
Bei `api.itch.io: HTTP 403 – not available in your location` den Upload von
einem Rechner mit itch-Zugang ausführen oder das ZIP im Dashboard hochladen.

### 3.8 Google Play (du)

**Aktueller Stand:** Der geschlossene Test läuft. Das AAB wird erst zum
offiziellen Release in Play hochgeladen bzw. aktualisiert; bis dahin ist die
GitHub-APK der direkte Download.

1. Play Console → Interner Test → Neue Version → `fill-1.0.6-play.aab`.
2. Release-Notes aus `CHANGELOG.md` einfügen, Track veröffentlichen.
3. Auf Gerät testen (`RELEASE.md` §4), dann geschlossen/Produktion.
4. Data-Safety-Angaben unverändert: keine Erhebung, keine Übertragung.

### 3.9 F-Droid (ich bereite vor, du reichst ein)

1. `fdroid/org.fill.learning.yml` ist auf Version/Tag aktualisiert.
2. Tag `v1.0.6` ist gepusht.
3. `fdroiddata`-MR: `metadata/org.fill.learning.yml` übernehmen, neue
   `Builds`-Zeile für 1.0.6 ergänzen, `CurrentVersion*` setzen.
4. Lokal prüfen: `fdroid rewritemeta`, `fdroid lint`, `fdroid build`.
5. RFP/MR-Text: [`docs/FDROID_SUBMISSION.md`](docs/FDROID_SUBMISSION.md).

### 3.10 Abschluss

```bash
python3 tools/check_docs_sync.py
git status --short
gh release view v1.0.6 --json assets,tagName,url
```

- `HANDOFF.md` enthält den Release-Eintrag und die nächsten offenen Punkte.
- Kein Upload fehlt, alle Prüfsummen liegen bei.
- Nächste Version steht noch nicht im Code; erst beim nächsten Release bumpen.

## 4. Upload-Ziele

| Ziel | Was | Wie | Wer | Ort |
|---|---|---|---|---|
| GitHub `main` | Quellcode, Doku, Metadaten | `git push origin main` | ich | https://github.com/antopelllo/fill |
| GitHub-Tag/Release | APK, AAB, F-Droid-APK, itch-ZIP, SHA256 | `git push origin vX` + `gh release create` | ich | Releases-Seite |
| GitHub Pages | `docs/index.html`, `privacy.html`, Screenshots | Push auf `main` (Pages-Quelle `/docs`) | ich | https://antopelllo.github.io/fill/ |
| itch.io | Web-Build + optional APK | `tools/publish_itch.sh --with-apk` | ich (butler-Login vorhanden) | https://fill-a-gab-games.itch.io/fill-lernabenteuer |
| Google Play | `fill-X-play.aab`, Store-Texte, Screenshots | Play Console | **du** (erst zum offiziellen Release) | Play Console |
| F-Droid | `org.fill.learning.yml`, Tag, RFP/MR | GitLab `fdroid/rfp` bzw. `fdroiddata` | **du** (Login) | https://gitlab.com/fdroid |
| Codeberg (optional) | Spiegel von `main` + Tags | Remote `codeberg` anlegen, `git push codeberg main --tags` | du/ich | noch nicht eingerichtet |

## 5. Git-Regeln

- **Nie committen:** `build/`, `dist/`, `android/`, `.godot/`, `*.apk`,
  `*.aab`, `*.zip`, `*.keystore`, `*.jks`, Zugangsdateien, Piper-Binaries.
- **Commit-Präfixe:** `Release:`, `Content:`, `Docs:`, `Store:`, `Assets:`,
  `Fix:`, `Tools:`, `CI:`. Eine Sache pro Commit, wenn möglich.
- **Tags:** App `v<semver>` (annotiert), Content
  `content-<pack_id>@<version>`. Gepushte Tags nicht mehr verschieben.
- **Vor jedem Push:** `python3 tools/check_repo_hygiene.py` und
  `python3 tools/check_docs_sync.py`.
- **Screenshots:** `store/screenshots` und `docs/screenshots` müssen
  byte-identisch sein; Git speichert gleiche Blobs nur einmal.
- **Historie:** Alte `CHANGELOG`-Einträge und „Letzte Änderungen“ bleiben
  historisch; nur aktuelle Aussagen werden mitgezogen.

## 6. Versionsregeln

| Änderung | Version | versionCode | Tag |
|---|---|---|---|
| Bugfix/Doku/kleine UI | Patch: 1.0.5 → 1.0.6 | +1 (6 → 7) | `v1.0.6` |
| neue Funktionen/Aufgabentypen | Minor: 1.0.x → 1.1.0 | +1 | `v1.1.0` |
| Umbau/Bruch | Major: 1.x → 2.0.0 | +1 | `v2.0.0` |
| Content-Paket | eigenes `version`-Feld im Paket | – | `content-<pack>@<version>` |

- `versionCode` niemals wiederverwenden; er ist die technische Update-Kennung.
- `tools/bump_app_version.sh <version> <code>` setzt `project.godot` und alle
  Android-Presets.
- `min_app_version` im Content-Paket schützt ältere Apps.
- Doku-Versionen werden von `check_docs_sync.py` gegen `project.godot` geprüft.

## 7. Wiederkehrende Pflege (auch ohne Release)

### 7.1 Abhängigkeiten und Fristen

- **Godot-Version** ist an mehreren Stellen gepinnt: `.github/workflows/ci.yml`
  (`GODOT_VERSION`), `fdroid/prebuild.sh`, `README.md`,
  `docs/RELEASE_GUIDE.md`, `HANDOFF.md`. Bei einem Engine-Update alle Stellen
  und die Export-Templates mitziehen; danach `run_checks.sh` und den
  F-Droid-Build erneut testen.
- **Android `targetSdk`** (aktuell 36): vor jedem Play-Release die aktuelle
  Play-Vorgabe prüfen und in `export_presets.cfg` sowie der Doku anpassen.
  Google hebt die Pflicht meist jährlich an.
- **JDK/Gradle/Android SDK:** nur bei Godot- oder Play-Vorgaben ändern;
  `tools/install_android_template.sh` danach neu ausführen.
- **GitHub Actions:** genutzte Action-Versionen (`checkout`, `upload-artifact`)
  bei Deprecation-Warnungen aktualisieren.
- **butler:** `tools/install_butler.sh` aktualisiert die itch.io-CLI; Login
  (`~/.config/itch/butler_creds`) bei Fehlern erneuern.
- **Lizenzen:** bei neuen Assets oder Bibliotheken `LICENSES/`, insbesondere
  `LICENSES/ART-ASSETS.md` (MIT vs. FAL vs. Client), `THIRD-PARTY-NOTICES.md`,
  `ASSET_PROVENANCE.md`, `NOTICE` und `LICENSE_AUDIT.md` nachziehen.

### 7.2 Laufende Pflege

- **Nach Aufgabenänderungen:** `validate_lessons.py`, Zähler in HANDOFF/
  ARCHITECTURE/FEATURES/CHANGELOG, ggf. `data/content_packs`-Spec.
- **Nach UI-Änderungen:** Screenshots neu, Store- und Docs-Kopie angleichen,
  Versionsangabe in den Bildunterschriften.
- **Nach neuen Assets:** `data/picture_index.json`, `creator/images.js`,
  `ASSET_PROVENANCE.md`, `LICENSES/ART-ASSETS.md`, `LICENSES/`,
  `THIRD-PARTY-NOTICES.md`, `NOTICE`, `check_credits.gd`.
- **Vor jedem Store-Update:** `docs/STORE_LISTING.md`, Icon, Feature-Grafik,
  Screenshots, Data-Safety, Datenschutz-URL erreichbar.
- **F-Droid:** `CurrentVersion*` und Tag in `fdroid/org.fill.learning.yml`
  mitziehen; nach Aufnahme aktualisiert F-Droid selbst über Tags.
- **Content-Pakete:** Alte Pakete, deren Inhalt im App-Basisstand ist,
  entfernen oder mit neuer Version nur noch neue Abschnitte ausliefern.
- **Monatlich/bei Bedarf:** `git fetch --tags`, offene Releases prüfen,
  `dist/` alte Versionen löschen (nicht im Git), Keystore-Backup verifizieren.

## 8. Definition of Done

- [ ] Version und `versionCode` erhöht.
- [ ] `CHANGELOG.md` und `HANDOFF.md` aktualisiert.
- [ ] Zähler, Bildanzahl und Versionsangaben in allen Doku-Dateien gleich.
- [ ] Screenshots in `store/` und `docs/` identisch, Referenzen gültig.
- [ ] `check_docs_sync.py`, `check_repo_hygiene.py`, `run_checks.sh` grün.
- [ ] APK/AAB/Web-ZIP gebaut, SHA256 geprüft, Signaturen gültig.
- [ ] Commit, Tag und Push auf GitHub.
- [ ] GitHub-Release mit allen Upload-Dateien.
- [ ] itch.io aktualisiert (Web + optional APK).
- [ ] Play-AAB bereit; Upload/Update erst nach geschlossenem Test zum offiziellen Release (du).
- [ ] F-Droid-MR/RFP mit neuem Tag (du).
- [ ] `HANDOFF.md` nennt Release und nächste offene Punkte.

## 9. Was ich nicht allein kann

- **Google Play Console:** Upload, Rollout und Gerätetest brauchen deinen
  Login und ein Gerät.
- **F-Droid:** RFP-Issue/MR im GitLab braucht dein Konto; ich liefere
  Metadaten und Text.
- **Codeberg:** Remote und Repository müssen einmalig von dir angelegt werden.
- **Keystore-Backup:** muss außerhalb des Rechners liegen (Passwortmanager/
  verschlüsselter Datenträger).
- **Markenrecherche „Fill“:** rechtliche Einschätzung, keine Automatik.
- **Echte Geräte-Screenshots:** nur mit angeschlossenem Gerät oder laufender
  Desktop-App sinnvoll.

## 10. Umgebung auf diesem Rechner

| Sache | Wert |
|---|---|
| Godot | `~/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64` |
| Export-Templates | `~/.local/share/godot/export_templates/4.7.2.stable` |
| Release-Keystore | `~/.config/fill/fill-release.keystore` (Alias `fill`) |
| Keystore-Passwort | `~/.config/fill/keystore-password.txt` |
| butler | `~/.local/bin/butler`, Login `~/.config/itch/butler_creds` |
| GitHub | `gh auth` als `antopelllo` |
| Remotes | `origin` → GitHub; Codeberg optional |
| JDK | `/home/anto/android-studio/jbr` |
| Android SDK | in Godot unter *Editor → Einstellungen → Export → Android* |

Diese Werte sind lokal und gehören **nicht** ins Repository.

## 11. Schnellbefehle

```bash
# Status
git status --short && git log --oneline -5
python3 tools/check_docs_sync.py --verbose

# Version
tools/bump_app_version.sh 1.0.6 7

# Prüfen
python3 tools/validate_lessons.py
python3 tools/check_brands.py
python3 tools/check_docs_sync.py
python3 tools/check_repo_hygiene.py
GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64" tools/run_checks.sh

# Bauen
export GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64"
export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
export FILL_KEYSTORE_PASSWORD="$(cat "$HOME/.config/fill/keystore-password.txt")"
tools/package_releases.sh

# Git + GitHub
git add -A && git commit -m "Release 1.0.6: …"
git tag -a v1.0.6 -m "Fill 1.0.6"
git push origin main && git push origin v1.0.6
gh release create v1.0.6 dist/fill-1.0.6/*.apk dist/fill-1.0.6/*.aab \
  dist/fill-1.0.6/*.zip dist/fill-1.0.6/SHA256SUMS-1.0.6.txt \
  --title "Fill 1.0.6" --notes-file /tmp/fill-1.0.6-notes.md

# itch.io
tools/publish_itch.sh --with-apk

# Nur Inhalte
tools/release_content_pack.sh data/content_packs/<pack_id>.json
git tag content-<pack_id>@<version>
git push origin HEAD "content-<pack_id>@<version>"
```

## 12. Bekannte Stolperfallen

- `versionCode` vergessen oder wiederverwendet → Play lehnt Upload ab.
- `export_presets.cfg` enthält Keystore-Pfade/Passwörter → Hygiene-Check
  bricht ab; Zugangsdaten nur über Umgebungsvariablen.
- Veraltete Versionsangabe in `docs/index.html` oder README-Bildunterschrift →
  `check_docs_sync.py` meldet es.
- Screenshot nur in `store/` oder nur in `docs/` ersetzt → Kopien weichen ab.
- Tag gepusht, aber Version in `fdroid/` oder CHANGELOG nicht → F-Droid baut
  den falschen Stand.
- Web-Build mit Piper ist GPLv3+; Android/F-Droid bleiben ohne Piper.
- `dist/` versehentlich committet → Hygiene-Check und `.gitignore` verhindern
  es; nicht mit `git add -f` erzwingen.
- Content-Paket ersetzt Basisabschnitt mit gleicher ID; Korrektur später in
  `data/lessons/` übernehmen und altes Paket zurückziehen.
