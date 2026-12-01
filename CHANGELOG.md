# Changelog

Alle wichtigen Änderungen an Fill. Das Format orientiert sich an
[Keep a Changelog](https://keepachangelog.com/de/1.1.0/), die Versionen an
[Semantic Versioning](https://semver.org/lang/de/).

## [1.0.6] – 2026-12-01

### Neue Obst- und Gemüsebilder

- 16 neue 96×96-Pixelmotive in `assets/ui/pictures/essen/`: Kirsche, Pfirsich,
  Zitrone, Paprika, Aubergine, Ananas, Kiwi, Mais, Gurke, Brokkoli, Zwiebel,
  Kürbis, Radieschen, Himbeere, Heidelbeere und Pflaume.
- Jedes Motiv liegt als PNG und als `.aseprite`-Quelle mit eigener Palette vor;
  die Bilder sind mit `tools/generate_essen_assets.py` reproduzierbar und
  nutzen die gemeinsame Fill-Palette und Outline-Farbe der bestehenden Bilder.
- `data/picture_index.json` und der Content Creator enthalten die neuen Bilder
  (159 Bilder insgesamt). Die beiden Obst/Gemüse-Sortieraufgaben in Deutsch K2
  zeigen jetzt Bildkacheln; eine neue Aufgabe nutzt sechs der neuen Motive.
  Bildkacheln im Sortierspiel sind dafür 104×104 px groß.
- Gesamtstand: 2.080 JSON-Aufgaben in 181 Abschnitten.

### Release

- versionCode 7, versionName 1.0.6 (Android APK/AAB, F-Droid, itch.io-Web-ZIP).
- Gesamtstand 2.080 Aufgaben in 181 Abschnitten, 71 generative
  Mathe-Abschnitte.

## [1.0.5] – 2026-11-30

### Neuer Aufgabentyp „Puzzle“

- `puzzle` bündelt fünf kindgerechte Arten über `puzzle_kind`:
  **Zahlenhäuser** (Dach = Summe der Fenster), **fehlende Zahl**
  („4 + ? = 10“), **Uhrzeit lesen** (Ziffernblatt + vier Zeitangaben),
  **Zahlen schreiben** (0–9 nachspuren) und **Geräusch zu Bild** (Tierstimme
  hören, passendes Bild in den Rahmen ziehen).
- Acht neue Mathe-Abschnitte: „Zahlen schreiben“, „Zahlenhäuser“ und
  „Welche Zahl fehlt?“ (K0/K1), „Zahlenhäuser bis 100“ (K2) sowie
  „Uhrzeit lesen“ (K1/K2).
- Neuer Deutsch-Abschnitt „Tierstimmen ziehen“ (K0) mit zehn
  Geräusch-zu-Bild-Aufgaben.
- Aufgaben-Generator und Content-Pakete unterstützen `puzzle`; Validator,
  `tools/check_puzzle.gd`, `tools/check_math.gd` und `tools/run_checks.sh`
  prüfen den neuen Typ.
- Der eigenständige HTML-Content-Creator (`creator/index.html`) bietet jetzt
  ebenfalls `puzzle` mit allen fünf Arten und `place_parts` als Formulare an.
  Lösungen, Uhr-Antworten und Tierbild-Auswahl werden automatisch erzeugt.
- Der Aufgaben-Generator im Elternbereich hat eine Live-Vorschau: Prompt,
  Antworten und die neuen Puzzle-Arten (Zahlenhaus, Rechnung, Uhr, Nachspuren,
  Tierstimme) werden während der Eingabe direkt angezeigt; die Lösung wird
  automatisch berechnet. `ContentPacks` akzeptiert `puzzle` im Paketimport
  (auch für den Generator-Export); `tools/check_content_packs.gd` deckt beides ab.
- Gesamtstand: 2.079 JSON-Aufgaben in 181 Abschnitten (Deutsch 711/58),
  dazu 71 generative Mathe-Abschnitte.
- Layout-Nachbesserung nach Sichtprüfung: Puzzle-Inhalte sind kompakt und
  vertikal zentriert, das Zahlenhaus wird als echtes Haus mit Dach, Fenstern,
  Schornstein und Tür gezeichnet, die Uhr hat kürzere Zeiger und eine
  2×2-Zeitauswahl neben dem Ziffernblatt.
- Uhr symmetrisch: Ziffern werden anhand der Schrift-Grundlinie exakt auf
  ihrer Position zentriert (vorher saßen 3/9 zu hoch, 12/6 zu nah am Rand) und
  haben rundum denselben Abstand zu den Skalenstrichen.
- Layout-Fix: Die Aufgabenkarte konnte durch eine Rückkopplung in
  `_sync_input_host_height` auf mehrere Tausend Pixel wachsen und Kopfzeile,
  Seitenleiste sowie Ziel-Leiste verdecken. Die Höhe wird nun aus der festen
  Shell-Größe abgeleitet und auf den verfügbaren Platz begrenzt;
  `tools/check_puzzle.gd` prüft die Grenzen für alle Puzzle-Arten.
- Bedienbarkeit: Der Zahlenblock schrumpft nicht mehr unter 56 px pro Taste
  (vorher 48 px), die Uhr-Antworten sind 64 px hoch. `check_puzzle` prüft die
  Mindesthöhen; die Doku nennt die tatsächlichen Werte (56 px, Hauptaktionen
  ≥ 60 px).
- Doku: „50 %-Regel“ heißt jetzt korrekt **60 %-Regel** (≥ 6/10), veraltete
  Versionsangaben (1.0.1) auf 1.0.4 bzw. dynamisch korrigiert.

### Release

- versionCode 6, versionName 1.0.5 (Android APK/AAB, F-Droid, itch.io-Web-ZIP).
- Gesamtstand 2.079 Aufgaben in 181 Abschnitten, 71 generative
  Mathe-Abschnitte.

## [1.0.4] – 2026-11-29

### Neuer Aufgabentyp „An die richtige Stelle“

- `place_parts`: Kindgerechtes Bildpuzzle mit Drag-and-Drop und
  Tap-to-place, großen Touch-Zielen, Schattenbildern in den Zielfeldern,
  optionaler Vorbelegung, „Warum?“-Erklärung und eigener Lösungsansicht.
- Neue Controls `PlacementBoard`, `PlacementSlot` und `PlacementPiece`;
  barrierefreie Namen und Tooltips für alle Teile und Felder.
- Fünf neue Sach-Abschnitte mit 20 Aufgaben: Schneemann (K0), Körperteile
  (K1), Organe (K2), Auto-Teile (K3), Computer/Programmieren (K4).
- Eigene Boards und Puzzle-Teile unter `assets/ui/place/`, deterministisch
  erzeugt mit `tools/generate_place_assets.py`.
- Aufgaben-Generator und Content-Pakete unterstützen `place_parts`;
  Validator, `tools/check_placement.gd` und `tools/run_checks.sh` prüfen den
  neuen Typ.
- Gesamtstand: 2.069 JSON-Aufgaben in 180 Abschnitten (Sach 337/33).

### Korrekturen nach Sichtprüfung

- Schneemann-Nase zeigt jetzt nach außen (Karottenspitze rechts).
- Das „Warum?“-/Wissen-Popup bricht lange Texte um und bleibt innerhalb
  des Bildschirms; die Breite richtet sich nach dem Viewport.
- `order`-Kacheln liegen wieder nebeneinander statt untereinander; die neuen
  Reihenfolge-Aufgaben nutzen kurze, passende Kacheltexte.
- Organ-Board: Kopf und Rumpf haben mehr Kontrast, damit das Gehirn sichtbar
  im Kopf sitzt.
- Tipp-Texte bleiben im Sprechblasen-Bereich (max. vier Zeilen, vollständiger
  Text als Tooltip und weiterhin vorgelesen); der Platzierungs-Tipp ist kürzer.
- Medien K0 „hören oder sehen?“: Das Handy zählt jetzt zu „sehen“; die
  Lösungsansicht zeigt „hören: …“ und „sehen: …“ statt technischer IDs.
- **Eigener Medien-Regler:** Tierstimmen und Audio-Aufgaben werden nicht mehr
  vom Regler „Systemtöne“ mitgesteuert. Der Elternbereich hat unter **Ton**
  jetzt den zusätzlichen Regler **Medien** (`settings.media_volume`) mit
  Tierstimmen-Probe; Systemtöne, Medien und Sprache sind unabhängig.
- Körperteile-Aufgabe: Arme und Beine heißen jetzt einfach „Arm“ und „Bein“.
  Beide Arme bzw. Beine sind austauschbar; jedes Arm-Teil passt in jedes
  Arm-Feld, jedes Bein-Teil in jedes Bein-Feld. Dafür unterstützt `place_parts`
  jetzt optionale Teilewerte (`value`): gleiche Werte bilden eine austauschbare
  Gruppe, die Antwort wird gruppenweise geprüft.

### Release

- versionCode 5, versionName 1.0.4 (Android APK/AAB, F-Droid, itch.io-Web-ZIP).

## [1.0.3] – 2026-11-29

### Fächer-Icons

- Die sechs Fächer-Kacheln im Hauptmenü neu gezeichnet
  (`assets/ui/subjects/*.png`, 140×140, Aseprite-Quellen 70×70): Buch
  (Deutsch), Chip (Code), Abakus (Mathe), Sprechblasen (Englisch), Globus
  (Sachunterricht), Kopfhörer (Medien). Klarere Silhouetten und eine
  einheitliche Palette.

### Bildbibliothek

- Neues Tier **Pinguin** (`assets/ui/animals/pinguin.png`, 96×96) mit
  Aseprite-Quelle und `picture_index.json`-Eintrag. In Aseprite neu gezeichnet
  (10 Farben); ein PixelLab-Entwurf diente nur als Vorlage.

### Inhalte

- Der Pinguin ist jetzt auch in Aufgaben: Deutsch K0 („Tiere erkennen“,
  „Tiere ziehen“), Englisch K1 („Animals“) und Sachunterricht K1
  („Tiere & Lebensräume“).
- Aufgabenzahlen abgeglichen: 2.019 Aufgaben in 175 Abschnitten
  (Deutsch 701, Englisch 483, Code 288, Sach 287, Medien 260).

### Technik

- Exportfilter schließt `dist/` aus, damit Release-Screenshots nicht im Spiel
  landen; `main.tscn` ohne versehentlichen 1-px-Versatz gespeichert.

### Release

- versionCode 4, versionName 1.0.3 (Android APK/AAB, F-Droid, itch.io-Web-ZIP).

## [1.0.2] – 2026-11-28

### Elternbereich

- **Touch-Scrollen repariert:** Die Seitenleiste lässt sich auf Android auch
  dann scrollen, wenn der Finger auf einem Button oder einer Karte beginnt.
  `TouchScrollContainer` setzt Kinder auf `MOUSE_FILTER_PASS`, eine Deadzone
  von 12 px trennt Tipp und Drag.
- Gilt auch für dynamisch erzeugte Karten wie „Barrierefreiheit“ und für den
  Info-Bereich unter „Über Fill & Lizenzen“.
- Slider, Textfelder und verschachtelte Scroller bleiben eigenständig bedienbar.
- Neuer Regressionstest: `tools/check_parent_scroll.gd`.

### Release

- versionCode 3, versionName 1.0.2 (Android APK/AAB).
- F-Droid-Metadaten auf 1.0.2 / versionCode 3 aktualisiert.

## [1.0.1] – 2026-11-28

### Elternbereich

- Neue Sektion **„Kontakt & Rechtliches“** unter *Über Fill & Lizenzen*:
  GitHub-Issues, Datenschutzerklärung und Quellcode sind direkt erreichbar.
- Klarstellung: Fill ist ein privates, nicht-kommerzielles Open-Source-Projekt
  unter der MIT-Lizenz; keine Werbung, keine In-App-Käufe, kein Tracking.

### Release

- versionCode 2, versionName 1.0.1 (Android APK/AAB).
- F-Droid-Metadaten auf 1.0.1 / versionCode 2 aktualisiert.

## [1.0.0] – 2026-11-27

Erste öffentliche Version.

### Fächer und Inhalte

- **FillMath**, **FillDeutsch**, **FillEnglish**, **FillCode**, **FillSach**
  und **FillMedien** für Vorschule bis Klasse 4.
- Über 2.000 Aufgaben in 175 Abschnitten, zusätzlich 31.500 generierte
  Mathe-Aufgaben.
- Eigene Aufgaben-Sammlungen und Offline-Content-Pakete (Import/Export im
  Elternbereich, Bearbeiten importierter Pakete).
- Web-Creator (`creator/index.html`) für Aufgaben-Pakete ohne Installation.

### Tierstimmen

- 17 freie Tieraufnahmen (14× CC0, 1× Public Domain, 2× CC BY) in
  `assets/audio/animals/`, mono 44,1 kHz, OGG Vorbis.
- Neuer Aufgabentyp: `type: "audio"` mit `animal: "<id>"` – das Kind hört die
  Stimme und wählt das passende Tierbild.
- Tierstimmen-Aufgaben in Deutsch (Vorschule), Englisch (Klasse 1) und
  Sachunterricht (Vorschule/Klasse 1).
- Auswahl und Vorschau im Aufgaben-Generator (Elternbereich), im Paket-Editor
  und im Web-Creator (inkl. „4 Tierbilder einsetzen“).
- Herkunft, Urheber und Lizenzen: `LICENSES/ANIMAL-SOUNDS.md`; maschinenlesbar
  in `data/animal_sounds.json`.

### Minigames und Motivation

- **Fill Flight**, **Lemon Jump** und **Fill Catcher** mit Countdown, Pause,
  Medaillen, Combos und Fieber-Modus.
- Münzen, Sticker, Wochenauftrag, Review-Queue und Fortschrittsanzeige.

### Technik und Datenschutz

- Godot 4.7 (GDScript), Android/Web/Linux, Querformat 1280×720.
- Keine Werbung, keine In-App-Käufe, kein Tracking, keine Internet-Berechtigung
  in der Android-App; alle Daten bleiben lokal.
- Sprachausgabe über System-TTS (Android/Linux) bzw. Browser-TTS; optional
  Piper im Web-/Linux-Release.
- Lizenz-/Credits-Bildschirm im Elternbereich, vollständige
  Drittanbieter-Hinweise in `THIRD-PARTY-NOTICES.md` und `LICENSES/`.

### Release

- Android: signierte APK und signiertes AAB (Package `org.fill.learning`,
  versionCode 1, minSdk 24, targetSdk 36).
- F-Droid: unsigniertes APK-Preset, Build-Rezept und Metadaten-Vorlage unter
  `fdroid/`.
- itch.io: permissiver Web-Build ohne GPL-Komponenten (ca. 43 MB).
