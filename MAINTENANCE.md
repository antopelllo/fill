# Pflege: nach Änderungen aktualisieren und veröffentlichen

Abhakliste für alles, was nach einer Änderung aktuell werden muss. `X.Y.Z`
und `N` stehen für die neue Version und den neuen versionCode. Aktuell ist
**1.0.0** (versionCode 18); das nächste Release wäre z. B. 1.0.1 oder 1.1.0
mit versionCode 18. Details:

- App-Release, Stores, Uploads: [`docs/RELEASE_GUIDE.md`](docs/RELEASE_GUIDE.md)
- Release-Status und Gerätetest: [`RELEASE.md`](RELEASE.md)
- Inhalte ohne App-Update: [`CONTENT_UPDATES.md`](CONTENT_UPDATES.md)

Play Console und F-Droid (GitLab) brauchen den Login des Betreibers.

## 1. Quellen der Wahrheit

| Was | Quelle | Gespiegelt nach |
|---|---|---|
| App-Version | `project.godot` (`config/version`) | `export_presets.cfg`, `CHANGELOG.md`, `SECURITY.md`, `docs/RELEASE_GUIDE.md`, `docs/STORE_LISTING.md`, `README.md`, `docs/index.html`, `fdroid/org.fill.learning.yml` |
| versionCode | `export_presets.cfg` | `fdroid/org.fill.learning.yml` |
| Aufgaben/Abschnitte | `data/lessons/*.json` | `HANDOFF.md`, `ARCHITECTURE.md`, `FEATURES.md`, `CHANGELOG.md`, `docs/index.html` |
| Mathe-Aufgabenzahl | `tools/check_math.gd` | `README.md`, `ARCHITECTURE.md`, `RELEASE.md`, `FEATURES.md`, `docs/index.html` |
| Bildbibliothek | `data/picture_index.json` | `HANDOFF.md`, `ARCHITECTURE.md`, `creator/images.js` |
| Aufgabentypen | `src/domain/tasks/TaskTypeConfig.gd` | `data/task_types.json`, `creator/task_types.js` |
| Screenshots | `store/screenshots/` | `docs/screenshots/` (byte-gleich), `README.md`, `docs/index.html` |
| Store-Texte | `docs/STORE_LISTING.md` | Play Console, F-Droid, itch.io |
| Datenschutz | `PRIVACY.md` | `docs/privacy.html` |
| Lizenzen/Herkunft | `LICENSES/`, `ASSET_PROVENANCE.md`, `THIRD-PARTY-NOTICES.md`, `NOTICE` | App (Credits-Screen), Website |

`python3 tools/check_docs_sync.py --verbose` prüft Version, versionCode,
Aufgaben-, Abschnitts-, Bild- und Mathe-Zahlen, Screenshot-Kopien und
Store-Grafiken (läuft auch in `tools/run_checks.sh`).

## 2. Was ändert sich wodurch?

| Auslöser | Aktualisieren | Prüfen |
|---|---|---|
| Aufgaben | `data/lessons/*.json`; Zähler laut §1 | `validate_lessons.py`, `run_checks.sh` |
| Neue Bilder | `data/picture_index.json`, `python3 tools/generate_creator_images.py`, `ASSET_PROVENANCE.md`, `LICENSES/ART-ASSETS.md` | `generate_creator_images.py --check`, `check_credits.gd` |
| Neue Töne | `data/animal_sounds.json` bzw. Audio-Ordner, `LICENSES/*SOUNDS.md`, `THIRD-PARTY-NOTICES.md` | `check_animal_sounds.py`, `check_audio.gd` |
| Aufgabentyp | [`docs/ADDING_TASK_TYPES.md`](docs/ADDING_TASK_TYPES.md) | `export_task_types.gd -- --check`, `run_checks.sh` |
| Wimmelszene | `data/wimmel/`, `tools/prepare_wimmel_drawing.py` | `validate_wimmel.py`, `check_wimmel*.gd` |
| UI/Code | `CHANGELOG.md` (`[Unreleased]`), ggf. `ARCHITECTURE.md`, `FEATURES.md`; Screenshots bei sichtbaren Änderungen | `run_checks.sh`, Gerätetest |
| Screenshots | `store/screenshots/` + Kopie in `docs/screenshots/`, Bildunterschriften | `check_docs_sync.py`, `check_repo_hygiene.py` |
| Store-Grafiken | `python3 tools/generate_store_graphics.py` | Sichtprüfung |
| Datenschutz/Recht | `PRIVACY.md`, `docs/privacy.html`, `SECURITY.md`, `LICENSE_AUDIT.md` | `check_credits.gd` |

## 3. Release-Ablauf

### 3.1 Bestandsaufnahme

`git status --short`, `git log --oneline -5`,
`python3 tools/check_docs_sync.py --verbose`. Patch für Fehlerbehebungen, Minor für neue Funktionen; versionCode immer +1.
Keine Secrets, Build-Ordner oder halbfertigen Experimente mitnehmen.

### 3.2 Version und Doku

```bash
tools/bump_app_version.sh X.Y.Z N        # z. B. tools/bump_app_version.sh 1.1.0 18
```

- [ ] `CHANGELOG.md`: `[Unreleased]` → `[X.Y.Z] – JJJJ-MM-TT`, Gesamtstand.
- [ ] `HANDOFF.md`: Projektstatus, Zähler, Build-Größen, offene Punkte.
- [ ] `ARCHITECTURE.md`, `FEATURES.md`: Zähler, neue Typen/Funktionen.
- [ ] `README.md`, `docs/index.html`: Version bei den Screenshots, Zahlen.
- [ ] `SECURITY.md`, `docs/RELEASE_GUIDE.md`, `docs/STORE_LISTING.md`,
      `RELEASE.md`: Version, Code, Status.
- [ ] `fdroid/org.fill.learning.yml` (`versionName`, `versionCode`,
      `commit`, `CurrentVersion*`), `fdroid/README.md`,
      `docs/FDROID_SUBMISSION.md`.
- [ ] Screenshots bei sichtbaren Änderungen neu aufnehmen (siehe §4).

### 3.3 Prüfen

```bash
export GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64"
tools/run_checks.sh
```

Alles muss mit Exit-Code 0 enden.

### 3.4 Bauen und paketieren

```bash
export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
export FILL_KEYSTORE_PASSWORD="$(cat "$HOME/.config/fill/keystore-password.txt")"
tools/package_releases.sh            # optional --with-piper (GPLv3+)
(cd dist/fill-X.Y.Z && sha256sum -c SHA256SUMS-X.Y.Z.txt)
```

Signaturen prüfen (`apksigner verify`, `jarsigner -verify`), Größen in
`HANDOFF.md` und `RELEASE.md` eintragen.

### 3.5 Veröffentlichen

- [ ] Commit `Release X.Y.Z: …`, annotierter Tag `vX.Y.Z`, Push von `main`
      und Tag (vorher `check_repo_hygiene.py`).
- [ ] GitHub-Release mit Release-APK, AAB, F-Droid-APK, itch-ZIP und
      SHA256-Datei; Notizen aus `CHANGELOG.md`.
- [ ] itch.io: `tools/publish_itch.sh --with-apk` (Ziel
      `fill-a-gab-games/fill-lernabenteuer`, Channels `html5`/`android`).
- [ ] Play Console: AAB in den Testtrack, Release-Notes, Gerätetest (Login).
- [ ] F-Droid: Tag gepusht, `fdroiddata`-MR bzw. RFP aktualisieren (Login).

## 4. Store-Material

- **Screenshots:** `tools/_shot_product.gd` (Modi im Dateikopf), mit leerem
  Spielstand und Display:
  ```bash
  FILL_SAVE_DIR=$(mktemp -d) FILL_SHOT_MODE=home \
    FILL_SHOT_PATH=/tmp/01-hauptmenue.png DISPLAY=:0 \
    "$GODOT_BIN" --path . --script res://tools/_shot_product.gd
  ```
  Ergebnis nach `store/screenshots/` und byte-gleich nach
  `docs/screenshots/`.
- **Feature-Grafik und itch-Cover:** `python3 tools/generate_store_graphics.py`
  → `store/feature-graphic-1024x500.png`, `store/itch-cover-630x500.png`.
- **Vorstellungsvideo:** `tools/make_promo_video.sh` (Regie in
  `tools/_promo_video.gd`, braucht Display und ffmpeg) →
  `store/video/fill-promo-1080p.mp4` (gitignoriert); auf YouTube hochladen
  und die URL in der Play Console eintragen.
- **Icon:** `store/icon-512.png`.

## 5. Regeln

- Nie committen: `build/`, `dist/`, `android/`, `.godot/`, `alt/`, APK/AAB/
  ZIP, Keystores, Piper-Binaries und -Stimmen.
- `export_presets.cfg` ohne Keystore-Pfade/Passwörter; Zugangsdaten nur über
  Umgebungsvariablen.
- Tags: App `vX.Y.Z` (annotiert), Content `content-<pack_id>@<version>`;
  gepushte Tags nicht verschieben. versionCode nie wiederverwenden.
- Commit-Präfixe `Release:`, `Content:`, `Docs:`, `Store:`, `Assets:`,
  `Fix:`, `Tools:`, `CI:`; veröffentlichte CHANGELOG-Abschnitte nicht ändern.
- Nicht mehr benötigte Dateien nach `alt/` verschieben (lokal, nicht im Repo).

## 6. Wiederkehrende Pflege

- **Godot-Version** ist gepinnt in `.github/workflows/ci.yml`,
  `fdroid/prebuild.sh`, `README.md`, `docs/RELEASE_GUIDE.md`; bei Updates
  alle Stellen und die Export-Templates mitziehen.
- **Android targetSdk** (36) vor jedem Play-Release gegen die aktuelle
  Play-Vorgabe prüfen.
- **Lizenzen:** bei neuen Assets oder Bibliotheken `LICENSES/`,
  `ASSET_PROVENANCE.md`, `THIRD-PARTY-NOTICES.md`, `NOTICE`,
  `LICENSE_AUDIT.md` nachziehen.
- `tools/install_butler.sh` aktualisiert butler; Content-Pakete, deren Inhalt
  im Basisstand ist, zurückziehen; Keystore-Backup prüfen.

## 7. Lokale Umgebung (nicht im Repo)

Godot `~/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64`, Templates
`~/.local/share/godot/export_templates/4.7.2.stable`, Keystore
`~/.config/fill/fill-release.keystore` (Alias `fill`, Passwort in
`~/.config/fill/keystore-password.txt`), butler `~/.local/bin/butler`,
JDK `/home/anto/android-studio/jbr`, Remote `origin` → GitHub `antopelllo/fill`.
