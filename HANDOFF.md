# HANDOFF – Fill (Stand 01.01.2027)

Einstieg für die nächste Person. Technische Details stehen in
[`ARCHITECTURE.md`](ARCHITECTURE.md), Pflege- und Veröffentlichungsschritte in
[`MAINTENANCE.md`](MAINTENANCE.md). Nicht den ganzen Quellbaum scannen, sondern
nur die Dateien zum gewählten Punkt lesen.

## Projekt in Kürze

- **Fill** ist eine Offline-Lern-App (Vorschule bis Klasse 4) mit sechs
  Fächern, Mini-Spielen, Wimmelwelt und Elternbereich. Keine Internet-
  Berechtigung, kein Tracking, keine Werbung, keine Käufe.
- Godot **4.7.2**, GDScript, GL Compatibility, Querformat, Basis 1280×720
  (`canvas_items`/`expand`). Package `org.fill.learning`, minSdk 24,
  targetSdk 36.
- Version **1.0.0** (versionCode 17) ist vorbereitet, aber noch nicht
  veröffentlicht; Stand siehe „Release-Status“.
- Lizenz: Code MIT (`LICENSE`); Bilder, eigene Musik/Sounds und Lerninhalte
  CC BY-NC-SA 4.0 (Übersicht in `NOTICE`). Fremdkomponenten (Schriften, Töne,
  TTS-Stimmen, Engine) stehen in `THIRD-PARTY-NOTICES.md` und `LICENSES/`.

## Wichtige Pfade

| Pfad | Inhalt |
|---|---|
| `project.godot`, `export_presets.cfg` | Autoloads, Version, Export (Web, Android APK/AAB, Android F-Droid) |
| `src/autoload/` | 19 Autoloads (Speichern, Münzen, Fächer, TTS, Musik, Review, Sticker …) |
| `src/core_ui/` | Hauptmenü (`HomeView`, `home/`), LessonShell, Führerschein, Stickerbuch, Hubs |
| `src/subjects/` | Runner je Fach; `fill_math/MathGenerator.gd`, `fill_code/` (FillCode) |
| `src/minigames/` | Fill Flight, Lemon Jump, Fill Catcher, `shared/`, `wimmel/` |
| `src/parent_zone/` | Elternbereich, Aufgaben-Generator, Lernreport, Wimmel-Werkstatt |
| `src/domain/tasks/` | Aufgabentypen, Defaults, Validierung, Antwortberechnung |
| `data/lessons/` | 24 Lesson-JSONs (`<fach>_k<stufe>.json`) |
| `data/wimmel/` | Wimmel-Katalog und Szenen |
| `data/content_packs/` | Content-Paket-Specs |
| `creator/` | eigenständiger HTML-Aufgaben-Editor |
| `tools/` | Prüfungen, Generatoren, Build- und Release-Skripte |
| `store/`, `docs/` | Store-Grafiken, Screenshots, GitHub-Pages-Seite |
| `assets/scan/` | eingescannte Zeichnungen (Quelle, `.gdignore`, nicht im Export) |

Nicht mehr benötigte Dateien liegen lokal unter `alt/` (gitignoriert,
`.gdignore`, per Exportfilter `alt/*` ausgeschlossen, nicht im Repo).

## Aktueller Stand je Bereich

### Inhalte

- Deutsch: **712 Aufgaben in 58 Abschnitten** (`deutsch_k0–k4`)
- Englisch: **483 Aufgaben in 40 Abschnitten** (`english_k1–k4`)
- Code: **458 Aufgaben in 39 Abschnitten** (`code_k0–k4`)
- Sachunterricht: **349 Aufgaben in 34 Abschnitten** (`sachunterricht_k0–k4`,
  inkl. fünf `place_parts`-Puzzles)
- Medienkompetenz: **260 Aufgaben in 26 Abschnitten** (`medien_k0–k4`)
- Gesamt: **2.262 JSON-Aufgaben in 197 Abschnitten**
- Mathe: 71 generative Themenabschnitte in `MathGenerator.CURRICULUM`;
  `tools/check_math.gd` prüft 35.500 generierte Aufgaben.
- Bildbibliothek: **159 Bilder** (`data/picture_index.json`; Tiere unter
  `assets/ui/animals/`, sonst `assets/ui/pictures/<kategorie>/`).
- 34 Aufgabentypen (`data/task_types.json`), gemeinsame Quelle für
  Eltern-Generator und HTML-Creator.

### Oberfläche

- Hauptmenü **„Mein Heft“** (`HomeView`, `src/core_ui/home/`): Heft-Doppelseite
  auf Karopapier mit Gartenfoto, Fill mit Sprechblase, Wimmelwelt-Haftnotiz,
  „Weiter lernen“-Zettel und sechs Fächer-Karteikarten; HUD-Leiste mit Profil,
  Tagesziel (10 Zitronen), Münzen, Lektionen, Sticker, Spiele, Wiederholen,
  Eltern.
- Heft-Look auch in Klassenauswahl, LessonShell, „Meine Lektionen“,
  Spiele-Hub, Führerschein (Medien: Stadtrundfahrt, Code: Eisenbahn),
  Zertifikat, Stickerbuch und FillCode.
- Alle elf Fill-Posen sind handgezeichnet (`assets/mascot/`, HD unter `hd/`).

### Lernen

- LessonShell: 10 Aufgaben pro Runde, 60-%-Regel, Münzbelohnung,
  Fehlerdialog (neuer Versuch / Lösung zeigen / weiter), Notizblatt für
  schriftliches Rechnen, Tipps, Vorlesen.
- Wiederholen mit Abständen 1/3/7/14/30 Tage (`ReviewManager`).
- Sticker: 44 im Katalog, Wochen-Trophäe in zwei Varianten
  (`RewardManager`).
- Medien- und Code-Führerschein: 5 Stufen, Module verweisen auf bestehende
  Abschnitte, Prüfung mit 10 Aufgaben, Zertifikat.
- FillCode: Spielfeld mit Fill als Figur, Block-Programmleiste, bis zu
  3 Versuche, Hilfe-Leiter, Vorführung, Level-Karte, Sterne, Bedingungen (K4),
  Winter-Welt, Level-Editor, 18 Töne.

### Wimmelwelt

- Spielbar: **„Im Zitronengarten“** (Vorschule, 17 Ziele, 4 Aufträge inkl.
  Hörsuche, färbt sich beim Finden ein) und **„Medienwerkstatt“** (Klasse 3,
  16 Ziele, 4 Aufträge, Schwarz-Weiß-Zeichnung).
- „Am Hafen“, „Wald und Wiese“, „Unsere Stadt“ und „Wasser, Energie und
  Klima“ stehen als `coming_soon`-Karten hinter den spielbaren Szenen.
- Wimmel-Werkstatt im Elternbereich für eigene Bilder (`.fillwimmel`-Export).
- Neue Szene aus einer Zeichnung: `tools/prepare_wimmel_drawing.py`
  (Aufbereitung, Vorschau, optional `--color <scan>` für die ausgemalte
  Fassung), dann `tools/validate_wimmel.py`.

### Mini-Spiele

- Fill Flight, Lemon Jump, Fill Catcher im Vollbild auf Karopapier mit
  Tageszeiten; je eine Münze pro Versuch, Eltern-Schalter, Medaillen,
  „So geht's“, Pause, Neigungssensor auf Android (Jump, Catcher).
- Medaillen-Schwellen: Flight 5/15/30, Jump 80/200/400, Catcher 30/70/120
  (`GameFx.medal_for` und die Spielskripte).

### Elternbereich

- PIN (PBKDF2, Sperre nach Fehlversuchen), bis zu vier Kinder, Lernreport mit
  Wochenübersicht, Stärken/Lücken, Heatmap, adaptivem Wochenplan und
  CSV-/Markdown-Export.
- Aufgaben-Generator, Zusatzinhalte (Content-Pakete), Paket-Editor,
  „Meine Lektionen“, „Über Fill & Lizenzen“, Karte „Fill unterstützen“.

### Sprache und Ton

- Android/F-Droid: System-TTS, keine GPL-Dateien.
- Web: permissiver Build mit Browser-TTS (Standard für Releases); Build mit
  Piper-Medium-Stimmen (GPLv3+ wegen espeak-ng, Quellenangebot
  `LICENSES/SOURCE-OFFER.md`) optional.
- Linux: Piper optional über `tools/fetch_piper.sh`.
- Lern-Loop und drei Mini-Spiel-Loops (`MusicManager`), eigene Lautstärken für
  Musik, Systemtöne, Medien und Sprache.

## Release-Status 1.0.0

| Punkt | Status |
|---|---|
| Version, CHANGELOG, F-Droid-Metadaten | vorbereitet (1.0.0, versionCode 17) |
| Neues Repo `antopelllo/fill`: Start-Commit, Tag `v1.0.0`, Push | offen |
| GitHub-Release mit APK, AAB, F-Droid-APK, itch-ZIP, SHA256 | offen |
| itch.io-Upload (`html5` + `android`) | offen |
| Google Play: AAB in den geschlossenen Test (versionCode 17) | offen |
| F-Droid: RFP <https://gitlab.com/fdroid/rfp/-/work_items/4891> aktualisieren | offen |

## Builds (ungefähre Größen)

| Artefakt | Größe |
|---|---|
| Release-APK (signiert) | 80 MB |
| Play-AAB (signiert) | 79 MB |
| F-Droid-APK (unsigniert) | 79 MB |
| itch-Web-ZIP | 63 MB |
| Web-Build (permissiv) | 95 MB |

Alle Dateien und Prüfsummen unter `dist/fill-1.0.0/` (nicht im Git,
erzeugt von `tools/package_releases.sh`).

Lokale Umgebung (nicht im Repo):

- Godot: `~/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64`
- Export-Templates: `~/.local/share/godot/export_templates/4.7.2.stable`
- Release-Keystore: `~/.config/fill/fill-release.keystore` (Alias `fill`,
  Passwort separat)
- JDK: `/home/anto/android-studio/jbr`; Gradle-Vorlage unter `android/`

## Offene Punkte

1. **Release 1.0.0 abschließen:** Builds erzeugen, neues Repo pushen, Tag
   `v1.0.0`, GitHub-Release und itch.io-Upload (siehe „Release-Status“,
   Ablauf in `MAINTENANCE.md`).
2. **Vorstellungsvideo:** `store/video/fill-promo-1080p.mp4` mit
   `tools/make_promo_video.sh` erzeugen, auf YouTube hochladen, URL in der
   Play Console eintragen.
3. **Google Play:** AAB 1.0.0 (versionCode 17) in den geschlossenen Test
   laden, danach Rollout (Play-Login).
4. **F-Droid:** RFP #4891 auf 1.0.0 und das neue Repo aktualisieren
   (Anti-Feature NonFreeAssets); danach `fdroiddata`-MR (GitLab-Login, Text in
   `docs/FDROID_SUBMISSION.md`).
5. **Android-Gerätetest** (Touch, Größen, Töne, FillCode, Neigungssensor);
   Checkliste in `RELEASE.md`.
6. **Medienwerkstatt einfärben:** die ausgemalte Zeichnung fehlt noch; sobald
   sie da ist: `python3 tools/prepare_wimmel_drawing.py medien --color <scan>`.
7. **Weitere Wimmelszenen:** die vier „Coming soon“-Szenen brauchen eigene
   Zeichnungen.
8. **FillCode-Touchziele:** einige Knöpfe sind unter 64 px (Aktionszeile
   50 px, Vorlesen/Tipp 46 px, „?“ 44 px, Werkzeuge der Programmleiste 40 px).
9. **Spendenhinweis:** `DONATION_URL` in `src/parent_zone/ParentDashboard.gd`
   ist leer; vorher das Einverständnis des Fördervereins einholen.
10. **Wimmel-Werkstatt:** Datei-Upload auf Android/Web braucht noch einen
    passenden Dateidialog.
11. **Markenrecherche „Fill“** vor kommerzieller Veröffentlichung
    (`RELEASE.md` §5).
12. **Keystore-Backup** außerhalb des Rechners sichern.
13. **Technische Schuld:** `TaskGenerator.gd`, `LessonShell.gd` und
    `MathGenerator.gd` sind jeweils über 1.500 Zeilen lang; `Color(...)`-Werte
    schrittweise in `FillTheme` überführen.

## Testen, bauen, veröffentlichen

```bash
cd "/home/anto/projekte/Fill Famaliy"
export GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64"

# alle Prüfungen (Inhalte, Doku-Abgleich, Szenen, UI, Mathe, Wimmel …)
tools/run_checks.sh

# schnell
python3 tools/validate_lessons.py
python3 tools/validate_wimmel.py
python3 tools/check_docs_sync.py
python3 tools/check_repo_hygiene.py

# Spiel starten
"$GODOT_BIN" --path .
```

- Screenshots: `tools/_shot_product.gd` (Modi im Dateikopf; braucht ein
  Display, kein `--headless`), Kopien byte-gleich in `store/screenshots/` und
  `docs/screenshots/`.
- Store-Grafiken: `python3 tools/generate_store_graphics.py`.
- Vorstellungsvideo: `tools/make_promo_video.sh` (nutzt `tools/_promo_video.gd`,
  Ausgabe `store/video/`, gitignoriert).
- Android-Zurück-Taste: `tools/check_android_back.gd` (in `run_checks.sh`).
- Release bauen und paketieren: `tools/package_releases.sh` →
  [`docs/RELEASE_GUIDE.md`](docs/RELEASE_GUIDE.md).
- itch.io: `tools/publish_itch.sh --build --with-apk`.
- Content-Pakete: [`CONTENT_UPDATES.md`](CONTENT_UPDATES.md).
- Neuer Aufgabentyp: [`docs/ADDING_TASK_TYPES.md`](docs/ADDING_TASK_TYPES.md).
- Release-Status und Gerätetest: [`RELEASE.md`](RELEASE.md).

## Regeln für die Arbeit

- Vor jedem Commit: `check_repo_hygiene.py` und `check_docs_sync.py` grün.
- Keine Keystore-Daten in `export_presets.cfg`; Zugangsdaten nur über
  Umgebungsvariablen.
- Neue Bilder: nur eigene Zeichnungen/Pixelart (CC BY-NC-SA 4.0); Herkunft in
  `ASSET_PROVENANCE.md` und `LICENSES/ART-ASSETS.md` eintragen.
- Marken-Check vor Releases: `python3 tools/check_brands.py`.
