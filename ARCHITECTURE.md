# ARCHITECTURE – Fill

Zentrale Datei-Map und Modul-Übersicht. Diese Datei ist die erste Anlaufstelle für
Entwicklung und KI-gestützte Bugfixes: nur die hier gelisteten, betroffenen Dateien lesen.

**Stand:** Schritt 6 abgeschlossen (FillCode, FillEnglish, Lemon Jump, Fill Catcher, Minigame-Hub) inkl. Vorschul-Visuals (Bilder-Rechnen & Mengen-Drag) und FillCode-Stufen 1–5. Neu: Aufgabentyp **`place_parts`** („An die richtige Stelle“) mit Bildpuzzle-Boards für Schneemann, Körper, Organe, Auto und Computer, der Aufgabentyp **`puzzle`** (Zahlenhäuser, fehlende Zahlen, Uhrzeit, Nachspuren, Geräusch-zu-Bild) und die **Wimmelwelt-Testfassung** (Suchen, Fakten, TTS, Fortschritt, Eltern-Werkstatt, `.fillwimmel`-Export).
**Engine:** Godot 4.7 (GDScript), Landscape, Basisauflösung 1280x720,
`canvas_items`-Stretch, `gl_compatibility`, Nearest-Filter für Pixel-Art.

## 1. Grundregeln

- Alle Pfade relativ zu `res://`.
- Jede Szene hat ein gleichnamiges Skript im selben Ordner (außer rein dekorative Szenen).
- Speichern/Laden ausschließlich über `SaveManager` (atomar, `.tmp`, `.bak`).
- Münzen ausschließlich über `CoinManager`.
- Vorlesen ausschließlich über `TTSManager`; Soundeffekte über `SFXManager`.
- Fächer werden ausschließlich über `SubjectRegistry` registriert und geladen.
- Fortschritt/Lernzeit ausschließlich über `AnalyticsManager`.
- UI-Texte deutsch, kindgerecht, große Touch-Ziele (mind. 56 px, Hauptaktionen ≥ 60 px).
- GDScript voll typisiert, keine toten Pfade, keine Platzhalter-Logik.

## 2. Datei-Map

Legende: ✅ vorhanden und geprüft

```text
res://
├── ARCHITECTURE.md                     ✅ diese Datei
├── README.md                           ✅ Setup-, Build- & Publishing-Guide
├── HANDOFF.md                          ✅ kompakte Übergabe für neue Sitzungen
├── CONTENT_PLAN.md / CONTENT_TASKS.txt  ✅ Inhaltsplan + Arbeitspakete
├── THIRD-PARTY-NOTICES.md              ✅ Fremdlizenzen (OFL, MIT, GPLv3 optional)
├── NOTICE                              ✅ Lizenzübersicht: Code MIT, Kunst-Assets FAL 1.0
├── LICENSE_AUDIT.md                    ✅ Lizenz-, Marken- und TTS-Audit
├── LICENSES/                           ✅ Volltexte (OFL, MIT, GPL-3.0, Fill Art License), ART-ASSETS.md + SOURCE-OFFER.md
├── fdroid/                             ✅ F-Droid-Metadaten + Build-Skripte
├── LICENSE                             ✅ MIT-Lizenz (Code + eigene Pixelart)
├── export_presets.cfg                  ✅ Web, Android APK, Android AAB, Android F-Droid (unsigniert)
├── project.godot                       ✅ Autoloads, Landscape, Renderer, Icon
├── main.tscn                           ✅ Einstieg (MainMenu-Instanz)
│
├── assets/
│   ├── shaders/                        ✅ Wasserfarben-Shader (Papierkorn,
│   │                                      Zertifikat-Glanz, Szenen-Reveal)
│   ├── audio/                          ✅ Ordner (Custom-Sounds: <name>.ogg/.wav)
│   ├── fonts/                          ✅ NotoSans + Symbol-/Mathe-Fallbacks (OFL)
│   ├── mascot/                         ✅ Fill: cheer/idle/back handgezeichnet (MIT), wave/sad/thinking/sign/point Wasserfarben (FAL), je 256/512 px
│   ├── tts/piper/                      ◐ Linux: Piper + Stimmen (GPLv3/Modelle)
│   ├── tts/web/                        ✅ Web-Build: Piper-WASM/Stimmen + fill_tts.js
│   └── ui/                             ✅ Logo, App-Icon, Fächer-Icons, Check/Cross,
│                                          Lemon, Speaker, 21 Tierbilder (animals/),
│                                          Bildbibliothek Stufe A+B (pictures/<kategorie>/),
│                                          place/<thema>/ (Boards + Puzzle-Teile),
│                                          home/ (ausgewähltes Hauptmenü-
│                                          Bild + aktive Baked Stage mit
│                                          Stand/Fill/Weiter-Schild,
│                                          Fill-Posen, Limonadenstand,
│                                          world/ + icons/ als Quellen,
│                                          Blattornament; alter Schildrahmen),
│                                          fuehrerschein/ (Pflanzen-Bühnen
│                                          mit gemaltem Weg, source/,
│                                          Embleme, Knoten, Icons, Deko,
│                                          Zertifikatspapier)
│
├── data/
│   ├── picture_index.json              ✅ 143 Bild-Metadaten (Autor/Validator)
│   ├── fuehrerscheine/
│   │   ├── medien.json                 ✅ Medien-Führerschein: 5 Stufen, Module = bestehende Section-IDs
│   │   └── code.json                   ✅ Code-Führerschein: 5 Stufen, Module = bestehende Section-IDs
│   └── lessons/
│       ├── deutsch_k0.json             ✅ 10 Abschnitte: Bild-Choice/-Drag, Anlaute, Silben, Reime, Farben, Buchstaben
│       ├── deutsch_k1.json             ✅ 11 Abschnitte: A/M/E/O/I/U, Bild & Wort, Silben-Order, Nomen, Sätze, Bild-Diktat
│       ├── deutsch_k2.json             ✅ 11 Abschnitte: Wortarten, ie/äu, Satzbau, Doppelmitlaute, ck/tz, Artikel, Plural, Satzzeichen, ABC, Kurztexte
│       ├── deutsch_k3.json             ✅ 12 Abschnitte: Wortfamilien, Verlängern, Ableiten, Dehnungs-h, Zeitformen, Komposita, Steigern, wörtliche Rede, Sachtexte
│       ├── deutsch_k4.json             ✅ 13 Abschnitte: Grammatik, das/dass, s/ss/ß, Satzglieder, Fälle, Perfekt/Futur, Kommas, Wortfelder, lange Texte
│       ├── english_k1.json             ✅ 11 Abschnitte: Hello, Animals, Colours, Numbers, Toys, Family, Phonics, Classroom, Memory, Clothes/Jobs
│       ├── english_k2.json             ✅ 9 Abschnitte: Numbers 11–20, Clothes, School, Fruit, Classroom, Feelings
│       ├── english_k3.json             ✅ 9 Abschnitte: Food, Body, Weather, Days, Months, House, Spelling
│       ├── english_k4.json             ✅ 11 Abschnitte: Jobs, Hobbies, Sentences, Questions, Time, Shopping, Places, Reading, Spelling II
│       ├── code_k1.json                ✅ 8 Abschnitte: Pfeile, Drehen, Ecken, Wiederholen, Fehlersuche, Puzzle, Fluss, Pfeil-Wege
│       ├── code_k2.json                ✅ 7 Abschnitte: Hindernisse, Zitronen sammeln, Schleifen, Fehlersuche, Sparprogramm, Puzzle, Treppen-Muster
│       ├── code_k3.json                ✅ 7 Abschnitte: lange Wege, Sammeln & Drehen, Schleifen & Sammeln, zwei Fehler, Muster, Vorhersagen, Schleifen-Muster
│       ├── code_k4.json                ✅ 11 Abschnitte: Labyrinth, Sammelpfad, Debug-Profi, Kurz und knapp, Meisterpfad, Puzzle, Muster-Meister, Zaubersprüche, Bis zum Ziel, Wenn-Dann, Winter: Meisterweg
│       ├── sachunterricht_k0–k4.json   ✅ 5/7/7/7/7 Abschnitte: Sinne, Wetter, Tiere, Lebensräume, Magnete, Karten, Recycling + place_parts (Schneemann, Körper, Organe, Auto, Computer)
│       └── medien_k0–k4.json           ✅ 4/5/5/6/6 Abschnitte: Medienarten, Werbung, Privatsphäre, Quellen, Netiquette, KI
│
├── .github/workflows/ci.yml            ✅ CI: Inhalte + Godot-Tests
├── .github/workflows/content-release.yml ✅ Content-Pakete als GitHub-Release
├── creator/                              ✅ eigenständiger HTML-Aufgaben-Editor
├── tools/
│   ├── build_web.sh                    ✅ Web-Export + TTS-Asset-Kopie (prüft Export-Artefakte)
│   ├── build_android_release.sh        ✅ signiertes AAB über GODOT_ANDROID_KEYSTORE_RELEASE_*
│   ├── create_release_keystore.sh      ✅ Release-Keystore anlegen (PKCS12, 100 Jahre)
│   ├── install_android_template.sh     ✅ Gradle-Buildvorlage aus den Export-Templates
│   ├── generate_place_assets.py        ✅ Boards/übrige place_parts-Teile zeichnen (Pillow); Schneemann- und Organe-Teile handgezeichnet (MIT)
│   ├── generate_home_assets.py         ✅ Garten-/Führerschein-Platzhalter und alternative Welt-Platten zeichnen
│   ├── generate_home_icons.py          ✅ sechs separate 512×512-Fächer-Icons zeichnen
│   ├── generate_fuehrerschein_icons.py ✅ Modul-Icons, Badges, Blattwerk und Flagge zeichnen
│   ├── extract_fuehrerschein_paths.py ✅ Wegmitte aus den fertigen Bühnen lesen (paths.json)
│   ├── generate_home_world_layers.py   ✅ Mathe-Pfosten, Schatten, Nagel und Vordergrund-Layer aus Assets ableiten
│   ├── generate_home_mainmenu_stage.py ✅ aktive Hauptmenü-Bühne aus ausgewähltem Bild, Stand, Fill und CTA komponieren
│   ├── generate_home_baked_stage.py    ◐ vorherige Baked Stage, Altbestand
│   ├── author_place_sections.py        ✅ place_parts-Abschnitte der Sach-JSONs pflegen
│   ├── check_placement.gd              ✅ place_parts-Board, Drag-Nutzlast, Antworten, UI
│   ├── check_puzzle.gd                 ✅ Puzzle-Arten, Numpad/Uhr/Trace/Drag, Generator
│   ├── check_balance.gd                ✅ Waage: Prüfen-Knopf wird nach Gewichten aktiv
│   ├── check_money_pay.gd              ✅ Geld bezahlen: Generator-Münzen, Prüfen-Knopf, Mathe K2
│   ├── check_task_image.gd             ✅ Generator-Bild entfernen, Optionen-Schalter, kein Erben
│   ├── check_scratchpad.gd             ✅ Notizblatt: Mathe-Flag, Generator, Packs, Overlay, Zeichnen/Radieren
│   ├── check_math.gd                   ✅ Math-Generator-Test (71 Abschnitte × 50 × 10 Aufgaben)
│   ├── check_number_line.gd            ✅ Zahlenstrahl: Live-Wert, Auswahl, Layout, K1/K4
│   ├── check_dictation_context.gd      ✅ Diktat: Kontext + Wort (auch Generator-Aufgaben)
│   ├── check_visual_choice.gd          ✅ Bilder + Auswahl: Zahlenauswahl, Legacy-Bilder, Vergleich
│   ├── check_color_choice.gd           ✅ Farben wählen: Felder, Generator, Validierung, Packs
│   ├── audit_task_types.gd             ✅ 41 Interaktionsfälle aller Aufgabentypen in LessonShell
│   ├── audit_task_generator.gd         ✅ alle 34 Typen im Eltern-Generator (Auswahl/Vorschau)
│   ├── check_credits.gd                ✅ Credits-Screen, Lizenztexte, Elternbereich-Button
│   ├── check_save.gd                   ✅ PIN-Hash/-Migration/-Sperre, Backup-Fallback
│   ├── check_content_packs.gd          ✅ Import, Override, Loader, Entfernen
│   ├── check_my_lessons.gd             ✅ Katalog, neueste Eltern-Lektion, Creator, Shine
│   ├── check_lesson_launch.gd          ✅ Direktstart einer Eltern-Lektion
│   ├── check_lesson_launch_code.gd     ✅ Direktstart einer Creator-Code-Lektion
│   ├── check_code_simulator.gd         ✅ CodeSimulator: Regeln, Löser, par-Gleichheit mit Python, Zauberspruch, Pfeile
│   ├── check_code_program_bar.gd       ✅ Programmleiste: Felder, Einfügemarke, Blöcke, Drag-and-Drop, Zurück
│   ├── check_code_retry.gd             ✅ Versuche, Analytics, Hilfe, Stopp, Einzelschritt, Sterne, Prüfung
│   ├── check_code_blocks.gd            ✅ Wiederhole-Block und Zauberspruch im echten Runner
│   ├── check_code_board.gd             ✅ Spielfeld: Grafiken, alle Aufgaben, Ersatzgrafik, Ereignisse
│   ├── code_model.py                   ✅ Python-Spiegel der FillCode-Regeln und des Lösers
│   ├── generate_code_content.py        ✅ Lösungen, par, Geschichten, Pfeil-/Muster-/Zauberspruch-Abschnitte
│   ├── generate_code_board_assets.py   ✅ Spielfeld-Grafiken aus den Recraft-Quellen schneiden
│   ├── check_task_preview.gd           ✅ Testmodus im Aufgaben-Generator
│   ├── check_task_generator_scroll.gd  ✅ Touch-Scroll im Aufgaben-Editor
│   ├── check_learning_report.gd        ✅ Wochenreport, Kinderwechsel, Export
│   ├── check_learning_report_scroll.gd ✅ Touch-Scroll im Wochenreport
│   ├── export_task_types.gd            ✅ data/task_types.json aus TaskGenerator exportieren
│   ├── generate_creator_task_types.py  ✅ creator/task_types.js erzeugen/prüfen
│   ├── build_content_pack.py           ✅ Content-Paket bauen/prüfen
│   ├── release_content_pack.sh          ✅ Content-Release bauen/taggen
│   ├── bump_app_version.sh              ✅ App-Version + Android-versionCode
│   ├── check_fuehrerschein.gd          ✅ Metadaten, Fortschritt, Prüfung, Zertifikat, Pfad-UI
│   ├── check_scenes.gd                 ✅ 33 Szenen instanziieren
│   ├── check_internal_contract.py      ✅ Vertrag zwischen Tools und Fassaden (TaskGenerator/LessonShell)
│   ├── check_task_domain.gd            ✅ Golden-Master: Typen, Defaults, Validierung, Antwortberechnung
│   ├── check_lesson_logic.gd           ✅ Golden-Master: Hinweise, Texte, Sprach-/Lösungshelfer
│   ├── check_save_roundtrip.gd         ✅ Golden-Master: SaveManager-Ablauf und Neuladen
│   ├── fixtures/                       ✅ Golden-Snapshots der Golden-Master-Tests
│   ├── run_checks.sh                   ✅ alle Prüfungen in einem Lauf
│   └── validate_lessons.py             ✅ Lesson-/Code-Inhaltsprüfung (JSON, IDs, Pfade, BFS)
│
└── src/
    ├── autoload/
    │   ├── SaveManager.gd              ✅ Fassade: atomares Speichern, Backup, PIN, Settings
    │   ├── save/                       ✅ SaveStore, PinService, ProfileStore, DailyStatsStore
    │   ├── storage/                    ✅ JsonFileStore (atomarer JSON-Helfer)
    │   ├── CoinManager.gd              ✅ Münzstand & Transaktionen
    │   ├── TaskLibrary.gd              ✅ eigene JSON-Sammlungen (`user://generated_lessons/`)
    │   ├── ContentPacks.gd            ✅ Offline-Pakete (`user://content_packs/`)
    │   ├── SubjectRegistry.gd          ✅ Fächer-Registrierung & Default-Fächer
    │   ├── AnalyticsManager.gd         ✅ Erfolgsquote, Abschnitte, Lernzeit
    │   ├── SFXManager.gd               ✅ prozedurale Sounds + Custom-Audio
    │   ├── MusicManager.gd             ✅ Lern-Loop + Mini-Game-Loops, Loop-Player, Musik-Lautstärke
    │   ├── AnimalSounds.gd             ✅ Tierstimmen-/Geräusche-Liste, Labels, Wiedergabe
    │   ├── TTSManager.gd               ✅ Piper (Linux) / Piper-WASM (Web) / System-TTS
    │   ├── LayoutManager.gd            ✅ Fenster-Fit, adaptive Ränder, Safe Area
    │   ├── FuehrerscheinManager.gd     ✅ lädt Stufen, Fortschritt, Prüfungen, Zertifikate
    │   ├── LessonLaunchManager.gd      ✅ Katalog eigener Lektionen + Direktstart über section_id
    │   └── BreakReminder.gd            ✅ Pausen-Erinnerung (Banner, Fokuszeit)
    │
    ├── core_ui/
    │   ├── FillTheme.gd                 ✅ Theme, Palette, Fonts, Button-Skins, Tabs
    │   ├── HomeView.tscn / .gd          ✅ Hauptmenü-Bühne, sieben Sign-Overlays, HUD-Leiste, „Weiter“
    │   ├── MyLessonsView.tscn / .gd     ✅ „Meine Lektionen“: Eltern-/Creator-Karten, Filter, Shine
    │   ├── TaskPreviewOverlay.tscn / .gd ✅ Testmodus: eine Aufgabe in der LessonShell, zurück zum Editor
    │   ├── LessonAnswerCheck.gd         ✅ gemeinsame Antwortprüfung (Runner, Review, Testmodus)
    │   ├── HomeSignOverlay.gd           ✅ Text/Icon/Fortschritt/Klickfläche über gebackenen Schildern
    │   ├── HomeWorldButton.gd           ◐ älterer Weltbutton mit eigener Requisite; für andere Screens
    │   ├── HomeSignButton.gd            ◐ älterer Holzschild-Button; für andere Screens weiter nutzbar
    │   ├── GardenPaths.gd               ◐ optional: gepunktete Wege für eine spätere Vordergrund-Ebene
    │   ├── GardenGrowth.gd              ◐ optional: sichtbares Wachstum für eine spätere Deko-Ebene
    │   ├── FuehrerscheinView.tscn / .gd ✅ Wasserfarben-Reise: Modul-Knoten, Prüfungs-Flagge, Zertifikat-Emblem
    │   ├── CertificateView.tscn / .gd   ✅ Papier-Zertifikat, Druck-/Bildansicht
    │   ├── MainMenu.tscn / .gd          ✅ klassisches Fächer-Grid (weiterhin testbar, nicht mehr Einstieg)
    │   ├── MinigameHub.tscn / .gd       ✅ Auswahl der Mini-Games, Highscores, Münz-Gate (Wimmelwelt kostenlos)
    │   ├── SubjectTile.tscn / .gd       ✅ farbige Fächer-Kachel (dynamisch aus Registry)
    │   ├── ComingSoonView.tscn / .gd    ✅ Fill mit Holzschild, Zurück-Button
    │   ├── GradeSelector.tscn / .gd     ✅ Vorschule bis Klasse 4
    │   ├── LessonShell.tscn / .gd       ✅ Lektions-UI-Fassade, Aufgaben-Handler-Dispatch
    │   ├── lesson/                       ✅ TaskHintBuilder, TaskCopy, TaskSpeech, LessonTaskHandler/-Registry, handlers/
    │   ├── LessonControllerBase.gd      ✅ gemeinsame 10-Aufgaben-/60-%-Logik
    │   ├── NumpadUI.tscn / .gd          ✅ Ziffern + Bestätigen (✓)
    │   ├── FullKeyboardUI.tscn / .gd    ✅ QWERTZ-Kinder-Tastatur
    │   ├── SpeakerButton.tscn / .gd     ✅ Vorlese-Trigger (TTS)
    │   ├── ProgressTracker.tscn / .gd   ✅ 10-Zitronen-Leiste
    │   ├── RewardCoin.tscn / .gd        ✅ fliegende Münze + Belohnung
    │   ├── DragTile.gd                  ✅ ziehbarer Text-/Bildbaustein
    │   ├── DropZone.gd                  ✅ Snap-in-Ziel für Drag-and-Drop
    │   ├── PlacementBoard.gd            ✅ Bildpuzzle-Board für place_parts (Felder, Teile, Vorbelegung)
    │   ├── PlacementSlot.gd             ✅ Zielfeld mit Schattenbild, Fokus-Dimming, Tap-/Drop-Ziel
    │   ├── PlacementPiece.gd            ✅ ziehbares Puzzle-Teil mit Bild, Label und Drag-Signalen
    │   ├── ScratchpadCanvas.gd          ✅ Kästchenpapier (7-mm-Raster), Stift, Vektor-Radierer, Touch/Maus
    │   ├── ScratchpadOverlay.gd         ✅ Vollbild-Notizblatt mit Stift/Radieren/Löschen/Fertig
    │   ├── NumberHouse.gd               ✅ gezeichnetes Zahlenhaus für puzzle
    │   └── CreditsView.tscn / .gd       ✅ „Über Fill & Lizenzen“ (Version, Reiter, Lizenztexte)
    │                                     Hinweis: Eltern-Einstellungen zeigen die Karte
    │                                     „Fill unterstützen“ (Spendenlink-Platzhalter
    │                                     `DONATION_URL` in `ParentDashboard.gd`)
    │
    ├── parent_zone/
    │   ├── PinPad.tscn / .gd            ✅ wiederverwendbares 4-Ziffern-Pad
    │   ├── PinDialog.tscn / .gd         ✅ PIN-Eingabe + „PIN vergessen?“
    │   ├── PinSetup.tscn / .gd          ✅ 4-stellige PIN beim ersten Elternzugang/Reset
    │   ├── AdultMathReset.tscn / .gd    ✅ 17 × 4 als Erwachsenen-Hürde
    │   ├── ParentDashboard.tscn / .gd   ✅ Hülle: Tabs Bericht · Einstellungen · Werkzeuge, Kind-Wechsel
    │   ├── ContentPacksView.tscn / .gd ✅ Zusatzinhalte importieren/entfernen/bearbeiten
    │   ├── PackEditorView.tscn / .gd   ✅ Aufgaben eines Pakets lokal bearbeiten
    │   ├── TaskGenerator.tscn / .gd     ✅ Aufgaben-Generator-Fassade (Sammlungen, Editor,
    │   │                                   Vorschau, Export; delegiert an task_generator/)
    │   ├── task_generator/               ✅ TaskFormEditor, TaskPreviewPanel, CollectionBrowser, CollectionStore
    │   ├── AssetPicker.tscn / .gd       ✅ Bild-/Audioauswahl für generierte Aufgaben
    │   ├── WimmelEditorView.tscn / .gd  ✅ Wimmel-Werkstatt (Upload, Hotspots, Fakten, Export)
    │   ├── WimmelEditorCanvas.gd        ✅ Hotspot-Editor
    │   ├── ParentUI.gd / ParentSwitch.gd ✅ Karten, Ampel-Bewertung, Ein/Aus-Schalter
    │   └── LearningReport.tscn / .gd    ✅ Bericht: Ampel, Fächer, Stärken/Übungsbedarf; Details mit Plan, Heatmap, Export
    │
    ├── domain/
    │   └── tasks/                        ✅ TaskTypeConfig, TaskDefaults, TaskValidator, TaskAnswerCalculator
    │
    ├── subjects/
    │   ├── fill_math/
    │   │   ├── MathGenerator.gd         ✅ CURRICULUM (71 Abschnitte), Grundrechenarten, Geometrie, Uhrzeit, Geld, Größen, schriftliche Verfahren, Körper, Zufall
    │   │   ├── MathRunner.tscn          ✅ Lektions-Runner (Numpad/Choice)
    │   │   └── MathRunner.gd            ✅ Runner-Logik mit section_progress
    │   ├── fill_deutsch/
    │   │   ├── LessonLoader.gd          ✅ JSON-Lehrpfade laden/validieren
    │   │   ├── DeutschRunner.tscn       ✅ Lektions-Runner (Tastatur/Choice)
    │   │   └── DeutschRunner.gd         ✅ Runner-Logik
    │   ├── fill_english/
    │   │   ├── EnglishRunner.tscn       ✅ Lektions-Runner (Choice)
    │   │   └── EnglishRunner.gd         ✅ Runner-Logik
    │   └── fill_code/
    │       ├── CodeRunner.tscn / .gd    ✅ Orchestrierung: Versuche, Sterne, Hilfe, Einzelschritt, Tipp-/Spurmodus
    │       ├── CodeSimulator.gd         ✅ reine Spielregeln, Ereignisse, Löser (Dijkstra)
    │       ├── CodeBoard.gd             ✅ Garten-Spielfeld, Fill als Figur, Animationen
    │       ├── CodeProgramBar.gd        ✅ Programmleiste: Felder, Marke, Blöcke, Ziehen, Zurück
    │       ├── CodeBlock.gd             ✅ gezeichneter Symbol-Block (Palette, Chip, Kopf, Feld)
    │       ├── CodeStarRow.gd           ✅ Bewertungssterne
    │       ├── CodeTutorial.gd          ✅ Vorführung mit Hand (einmal pro Konzept und Kind, „?“-Knopf)
    │       ├── CodeLevelMap.gd          ✅ Level-Karte: 10 feste Level je Abschnitt, Sterne, „Level bauen“
    │       ├── CodeBonusView.gd         ✅ Feier-Bildschirm: 10 perfekte Level = 3 Münzen
    │       ├── CodeLevelEditor.gd       ✅ „Bau dein Level“: Werkzeuge, Löser-Prüfung, Speichern pro Kind
    │       ├── CodeConcepts.gd          ✅ Konzepte und Ampel für „Programmieren genauer“ (Elternbericht)
    │       └── CodeLessonLoader.gd      ✅ Code-Lehrpfade laden/validieren, Gärten (`starts`), eigene Level
    │
    ├── minigames/
    │   ├── shared/
    │   │   ├── game_fx.gd               ✅ Partikel, Shake, Flash, Pause, Countdown, Medaillen
    │   │   ├── pickup_star.gd           ✅ sammelbarer Stern (Lemon Jump)
    │   │   └── cloud_puff.gd            ✅ Wolkenform für Hintergründe
    │   ├── fill_flight/
    │   │   ├── FillFlight.tscn / .gd    ✅ Minigame-Szene, HUD, Overlays
    │   │   ├── PlayerFill.tscn / .gd    ✅ Fill-Flight-Physik & Kollision
    │   │   └── ObstacleSpawner.gd       ✅ Lücken, Tempo, vertikale Bewegung
    │   ├── lemon_jump/
    │   │   ├── LemonJump.tscn / .gd     ✅ vertikaler Endless-Jumper, Kamera, Score
    │   │   └── JumpPlatform.gd          ✅ statisch/bewegt/zerbrechlich/Feder
    │   ├── fill_catcher/
    │   │   ├── FillCatcher.tscn / .gd   ✅ Drop-Catcher, Timer/Leben, Score
    │   │   └── FallingItem.gd           ✅ Zitrone/Stern/Münze/Zeituhr/Hindernis
    │   └── wimmel/
    │       ├── WimmelWorld.tscn / .gd    ✅ Katalog, Fundbuch, eigener Spielstart
    │       ├── WimmelGame.tscn / .gd     ✅ Suche, Hörsuche, Faktenkarten, Sterne, Fortschritt
    │       ├── WimmelCanvas.gd           ✅ Pan/Zoom, Hotspots, Hinweise, Tastatur
    │       ├── WimmelSchema.gd           ✅ Task-Schema, Normalisierung, Validierung
    │       ├── WimmelProgress.gd         ✅ child-scoped Fortschritt + Fundbuch
    │       ├── WimmelCatalog.gd          ✅ eingebaute Szenen laden
    │       ├── WimmelPack.gd             ✅ .fillwimmel Export/Import
    │       └── WimmelViewMath.gd         ✅ Koordinaten-/Zoom-Mathematik
```

## 3. Autoloads (Reihenfolge in `project.godot`)

1. `SaveManager` – muss zuerst laden.
2. `CoinManager` – nutzt SaveManager.
3. `TaskLibrary` – eigene Aufgaben-JSONs, Toggle `parent_settings.task_generator_enabled`.
4. `ContentPacks` – Offline-Content-Pakete, unabhängig vom Generator-Toggle.
5. `SubjectRegistry` – Default-Fächer, bindet eigene Sammlungen ein.
6. `AnalyticsManager` – nutzt SaveManager + SubjectRegistry.
7. `SFXManager` – nutzt SaveManager (Volume).
8. `MusicManager` – lädt den 72-s-Lern-Loop sowie die drei Mini-Game-Loops,
   spielt sie über einen eigenen `AudioStreamPlayer` mit Loop und Fade-in,
   wechselt per `play_track()` und regelt `settings.music_volume`.
9. `AnimalSounds` – liest `data/animal_sounds.json`, liefert Labels, Bilder und
   Kategorien und spielt Tierstimmen/Geräusche über SFXManager.
10. `TTSManager` – nutzt SaveManager (TTS-Toggle).
11. `LayoutManager` – Fenster-/Rand-Anpassung (Desktop), Safe-Area (Mobile).
12. `ReviewManager` – Spacing-Queue für falsch beantwortete JSON-Aufgaben
    (`review_queue`), Intervall 1/3/7/14/30 Tage, tägliche Wiederholungsrunde.
    Speichert Prompt/Abschnitt/Fach/Klasse und liefert über
    `get_pending_entries()`/`get_weakest_entries()` die konkrete Aufgabenliste
    für das Eltern-Cockpit.
13. `RewardManager` – sammelt Abschnittsfortschritt, vergibt 29 Fach-Sticker,
    5 Klassen-Medaillen, 6 Meister-Sticker und 4 Code-Sterne-Sticker
    (`check_code_star_stickers`, einmalige Münzbelohnung),
    Wochenauftrag (3 Abschnitte → Wochen-Trophäe + Münzen), Wochenstatistik;
    `StickerAlbum` zeigt Katalog, gesperrte Plätze und neue Sticker mit Shader;
    `StickerUnlockView` inszeniert neue Sticker nach der Aufgabe.
14. `FuehrerscheinManager` – lädt `data/fuehrerscheine/*.json`, berechnet den
    Modulfortschritt aus `section_progress`/Stickern, startet Module oder
    Prüfungen über einen einmaligen Launch und stellt Zertifikate lokal aus.
15. `BreakReminder` – zählt fokussierte Nutzungszeit und zeigt nach der
    Elterneinstellung ein nicht-blockierendes Pausen-Banner; `reset_timer()`.
16. `SceneTransition` – zentraler Szenenwechsel mit Wasserfarben-Reveal; alle
    `change_scene`-Aufrufe laufen darüber. Klassenauswahl und „Meine Lektionen“
    nutzen denselben Wipe über `run_wipe()` als Overlay-Übergang.
17. `LessonLaunchManager` – Katalog eigener Lektionen + Direktstart über
    `section_id`.
18. `WeeklyPlanManager` – adaptiver 7-Tage-Plan aus offenen Wiederholungen,
    nächsten Lernzielen und dem kindbezogenen `daily_learning_minutes`.
19. `WimmelStore` – lokaler Bildspeicher für die Wimmel-Werkstatt
    (`user://wimmel/`), Import/Re-Encoding/Cleanup, keine Netzwerkübertragung.

### Führerschein-Schicht

- Die JSONs referenzieren **nur bestehende Section-IDs** aus
  `data/lessons/medien_k*.json` und `code_k*.json`; es gibt keine doppelten
  Aufgaben und keine neue Engine.
- Ein Modul gilt als geschafft, wenn sein Abschnitt einen Sticker besitzt oder
  der lineare Abschnittsfortschritt ihn überschritten hat. Dadurch funktionieren
  alte Spielstände weiter.
- Eine Prüfung zieht 10 gemischte Aufgaben aus allen Modulen der Stufe; die
  Bestehensgrenze steht in der JSON (`pass_ratio`, Standard 0,6).
- Die Oberfläche ist eine ruhige Wasserfarben-Reise: Der breite, warm gelbe
  Weg mit weißen Strichen und Papier-Schatten ist von Recraft direkt in die
  Bühne gemalt; `tools/extract_fuehrerschein_paths.py` liest die Wegmitte aus
  den weißen Strichen in `data/fuehrerschein_paths.json`, damit die Knoten
  exakt darauf sitzen. Gelbe erledigte Module mit Haken, violette aktuelle
  Module mit Nummer,
  gesperrte Papierknoten mit Schloss und eine Prüfungs-Flagge. Die Bühnen
  zeigen nur Pflanzen in den Ecken. Kein Zahnrad, keine Titelzeile, kein
  Scheme-Tab und kein Modul-starten-Button; das aktuelle Modul startet direkt
  über den Kreis. Erledigte und aktuelles Modul sind klickbar, zukünftige
  gesperrt. Oben sitzt das Zertifikat-Emblem: grau mit Schloss, bis das
  Zertifikat ausgestellt ist; danach bunt und klickbar.
- Zertifikate liegen lokal unter `certificates`, Prüfungsergebnisse unter
  `fuehrerscheine` im Save. Es gibt keine Cloud, keine Konten und keine
  personenbezogenen Daten außer dem Profilnamen.
- `LessonControllerBase` und `CodeRunner` konsumieren den Launch einmalig und
  behalten ihn für „Nochmal“. Ein später gestartetes Modul überspringt den
  linearen Pfad nicht; nur das tatsächlich nächste Modul zählt weiter.

### Skalierung / Auflösung

Basis ist `1280×720` mit `window/stretch/mode="canvas_items"` und
`window/stretch/aspect="expand"`. Die Basis ist nur das Layout-Raster; gerendert
wird in voller Fenster-/Displayauflösung, Texte und UI bleiben scharf. Bei
breiteren Fenstern wächst die logische Breite, bei schmaleren die Höhe (nie
unter 720 logischen Pixeln). `LayoutManager` öffnet das Desktop-Fenster mit 90 %
des nutzbaren Bildschirms, zentriert es (Minimum 960×540) und setzt die äußeren
Ränder adaptiv (18–56 px). Auf Android/iOS kommen die Insets der Safe Area
(Notch/Statusleiste) auf die markierten `RootMargin`-Container und die
LessonShell-Ränder. Opt-in über `metadata/responsive_margins = true` (adaptiv)
bzw. `"safe"` (nur Safe Area).

**Layout-Regel für Aufgabenbereiche:** Karten und Eingabefelder dürfen ihre
Höhe nie aus einer Größe ableiten, die sie selbst beeinflussen
(`column.size.y`, `card.size` o. ä.). Das erzeugt eine Rückkopplung: Die
Mindesthöhe wächst bei jedem Layout-Durchlauf, bis der Inhalt Kopfzeile,
Seitenleiste und Ziel-Leiste verdeckt. Verfügbare Höhe immer aus der festen
Shell-/Viewport-Größe minus feste Offsets berechnen, die Karte auf
`min(Inhalt, verfügbar)` begrenzen und `Control.SIZE_EXPAND_FILL` in einem
`ScrollContainer` vermeiden. `tools/check_puzzle.gd` prüft diese Grenzen für
alle Puzzle-Arten automatisch.

### SaveManager

Pfade: `user://save_data.json`, `user://save_data.json.tmp`, `user://save_data.bak`.

Schreiben: JSON → `.tmp` → Parse-Prüfung → altes Save nach `.bak` → `.tmp` per
`rename` nach `save_data.json`. Bei Rename-Fehler wird **nicht** direkt über den
alten Stand geschrieben: Das Backup wird zurückgeholt, `.tmp` bleibt für den
nächsten Start liegen und `save_data()` liefert `false`.
Laden: `save_data.json` → `.bak` → `.tmp` → Defaults. Geladene Daten werden
rekursiv mit den Defaults gemerged (fehlende neue Felder werden ergänzt).

Signale: `data_loaded`, `data_saved`, `data_reset`, `child_switched`, `children_changed`.

Wichtige API:

```gdscript
SaveManager.get_data() -> Dictionary
SaveManager.get_root(key, default_value) -> Variant
SaveManager.set_root(key, value, save_now := false)
SaveManager.get_section(section) -> Dictionary
SaveManager.get_section_value(section, key, default_value)
SaveManager.set_section_value(section, key, value, save_now := false)
SaveManager.request_save()
SaveManager.save_data() -> bool
SaveManager.load_data()
SaveManager.reset_data()
SaveManager.get_selected_grade() / set_selected_grade(0..4)
SaveManager.get_section_index(subject_id, grade) -> int
SaveManager.advance_section(subject_id, grade) -> int   # Erfolg; Runner wrappen
SaveManager.is_pin_set() / set_pin(pin) / verify_pin(pin)
SaveManager.register_pin_failure() -> int        # Sperrsekunden, 0 = keine Sperre
SaveManager.get_pin_lock_remaining() -> int
SaveManager.get_pin_attempts_left() -> int
SaveManager.reset_pin_failures()
SaveManager.is_minigames_enabled() / set_minigames_enabled(bool)
SaveManager.is_tts_enabled() / set_tts_enabled(bool)
SaveManager.is_tts_autoplay() / set_tts_autoplay(bool)
SaveManager.is_reduced_motion() / set_reduced_motion(bool)
SaveManager.get_break_reminder_minutes() / set_break_reminder_minutes(0..120)
SaveManager.get_sfx_volume() / set_sfx_volume(0..1)
SaveManager.get_media_volume() / set_media_volume(0..1)   # Tierstimmen/Geräusche/Audio
SaveManager.get_highscore(game_id) / submit_highscore(game_id, score)
SaveManager.get_subject_stats(subject_id) / set_subject_stats(...)
SaveManager.get_grade_stats(subject_id, grade) / set_grade_stats(...)
SaveManager.get_completed_sections() / set_completed_sections(int)
SaveManager.get_daily_history() / get_recent_days(n) / get_recent_totals(n)
SaveManager.record_daily_time(seconds)
SaveManager.get_daily_learning_minutes() / set_daily_learning_minutes(5..60)
SaveManager.get_child_profiles() / get_active_child_id() / get_child_limit()
SaveManager.add_child_profile(name, avatar, grade) -> child_id
SaveManager.switch_child(child_id) -> bool
SaveManager.remove_child_profile(child_id) -> bool   # letztes Kind bleibt geschützt
```

### ContentPacks

```gdscript
ContentPacks.install_from_path(path) -> Dictionary
ContentPacks.install_from_text(text) -> Dictionary
ContentPacks.validate_payload(payload) -> Dictionary
ContentPacks.get_sections(subject_id, grade) -> Array[Dictionary]
ContentPacks.get_all_lessons() -> Array[Dictionary]
ContentPacks.get_section_by_id(subject_id, grade, section_id) -> Dictionary
ContentPacks.merge_sections(base_sections, subject_id, grade) -> Array[Dictionary]
ContentPacks.get_installed_packs() -> Array[Dictionary]
ContentPacks.get_pack(pack_id) -> Dictionary
ContentPacks.build_pack_from_section(subject, grade, section, title, author) -> Dictionary
ContentPacks.save_pack_to(payload, path) -> Dictionary
ContentPacks.remove_pack(pack_id) -> bool
ContentPacks.get_storage_root() -> String
```

Format `fill.contentpack`, Version 1; Ablage `user://content_packs/<pack_id>/pack.json`
mit `pack.json.bak` beim Ersetzen. Gleiche Abschnitts-ID ersetzt den
Basisabschnitt, neue IDs werden angehängt. `LessonLoader`, `CodeLessonLoader`,
`SubjectRegistry` (Mathe) und `ReviewManager` binden die Abschnitte ein;
`ContentPacks.changed` leert die Caches. Importierte Pakete können über
`PackEditorView` lokal geändert werden (Aufgaben ergänzen/ändern/löschen);
gespeichert wird über `install_from_text` mit `pack.json.bak`.
Format/Runbook: `CONTENT_UPDATES.md`.

### LessonLaunchManager

```gdscript
LessonLaunchManager.get_catalog(include_disabled_parent := false) -> Array[Dictionary]
LessonLaunchManager.get_counts(include_disabled_parent := false) -> Dictionary
LessonLaunchManager.get_latest_parent_key() -> String
LessonLaunchManager.build_launch(entry) -> Dictionary
LessonLaunchManager.start_lesson(entry, return_to_catalog := true) -> bool
LessonLaunchManager.consume_launch(subject_id, grade) -> Dictionary
LessonLaunchManager.is_custom_launch(launch) -> bool
LessonLaunchManager.load_tasks(launch) -> Array[Dictionary]
LessonLaunchManager.should_reopen_catalog() -> bool
```

Der Katalog vereinigt `TaskLibrary`-Sammlungen (Quelle `parent`) und
`ContentPacks`-Abschnitte (Quelle `creator`). Die neueste Eltern-Lektion wird
über `created_at`/`updated_at` markiert und in `MyLessonsView` mit dem
`certificate_shine.gdshader` hervorgehoben. `start_lesson` setzt einen
`mode: "custom"`-Launch und wechselt in die Runner-Szene; die Runner laden die
Aufgaben über `load_tasks` direkt aus der gespeicherten `section_id`. Der
normale `SaveManager.advance_section`-Pfad wird dabei übersprungen.

### TaskPreviewOverlay

```gdscript
TaskPreviewOverlay.setup(subject, task)
signal closed
```

Öffnet genau eine Aufgabe in der echten `LessonShell`, prüft Antworten über
`LessonAnswerCheck.is_correct()` und schließt sich nach richtigem Feedback,
„Weiter“ oder Zurück. Der Aufgaben-Generator behält dabei seinen Entwurf und
das Bearbeiten-Fenster; es findet kein Szenenwechsel statt.

### CoinManager

Signale: `coins_changed(coins)`, `coins_added(amount, coins)`,
`coins_spent(amount, coins)`, `purchase_failed(required, missing)`.

```gdscript
CoinManager.get_coins() -> int
CoinManager.can_afford(amount) -> bool
CoinManager.add_coins(amount) -> int
CoinManager.spend_coins(amount) -> bool   # speichert sofort
```

### SubjectRegistry

Default-Fächer: `fill_math` (aktiv, Numpad), `fill_deutsch` (aktiv, Tastatur),
`fill_english` (aktiv, Choice, Klassen 1–4), `fill_code` (aktiv, Code, Klassen 0–4).

```gdscript
SubjectRegistry.register_subject(config: Dictionary) -> bool
SubjectRegistry.get_subjects() -> Array[Dictionary]          # sortiert nach order
SubjectRegistry.get_active_subjects() -> Array[Dictionary]
SubjectRegistry.get_subject(id) -> Dictionary
SubjectRegistry.is_active(id) / set_subject_active(id, bool)
SubjectRegistry.get_scene_path(id) / has_scene(id)
SubjectRegistry.is_grade_supported(id, grade)
```

Config-Felder: `id`, `display_name`, `tagline`, `description`, `color`,
`scene`, `active`, `order`, `grades` (0=Vorschule … 4), `input_mode`
(`numpad`, `keyboard`, `choice`, `drag`, `audio`, `code`).

Neues Fach = `register_subject({...})` aufrufen; UI und Analytics-Tabs entstehen
automatisch aus der Registry. Keine Fächer-Logik in `MainMenu` oder Dashboard hartcodieren.

```gdscript
SubjectRegistry.register_subject({
	"id": "fill_english",
	"display_name": "FillEnglish",
	"tagline": "Erste englische Wörter",
	"color": "#E33B3B",
	"scene": "res://src/subjects/fill_english/EnglishRunner.tscn",
	"active": true,
	"order": 3,
	"grades": [1, 2, 3, 4],
	"input_mode": "choice"
})
```

Icon-Konvention: Die sichtbaren Fächer-Icons sind app-weit dieselben sechs
Wasserfarben-Icons wie im Hauptmenü
(`res://assets/ui/home/icons/animated/{deutsch,englisch,mathe,code_small,sach,medien}.png`).
Sie stehen zentral in `FillTheme.SUBJECT_STYLES[subject_id]["illustration"]`
und werden über `FillTheme.subject_icon(subject_id)` bzw.
`FillTheme.subject_illustration(subject_id)` geladen (Klassenauswahl,
Lektionskopf, Fachkacheln, „Weiter“-Karte, eigene Lektionen, Sticker,
Lernbericht und Führerschein). Für Erweiterungen mit eigener Fach-ID greift
`res://assets/ui/icon_<id-ohne-"fill_">.png` als Fallback. Die Kachel und der
Analytics-Tab erscheinen automatisch; fehlt das Icon, bleibt die Kachel ohne
Icon. Erst nach `active = true` wird die Runner-Szene geladen, sonst öffnet
sich `ComingSoonView`.

### AnalyticsManager

Signale: `analytics_updated(subject_id)`, `learning_time_added(subject_id, seconds)`.

```gdscript
AnalyticsManager.record_answer(subject_id, correct, grade := -1)
AnalyticsManager.record_section_started(subject_id, grade := -1)
AnalyticsManager.record_section_completed(subject_id, grade := -1)   # erhöht auch completed_sections
AnalyticsManager.start_session(subject_id, grade := -1) / end_session(subject_id)
AnalyticsManager.get_stats(subject_id) / get_accuracy(subject_id)
AnalyticsManager.get_grade_stats(subject_id, grade) / get_grade_accuracy(subject_id, grade)
AnalyticsManager.get_overall_accuracy() / get_total_learning_time()
```

### WeeklyPlanManager

```gdscript
WeeklyPlanManager.build_weekly_plan(day_count := 7) -> Dictionary
# -> { days: [...], totals: {reviews, new_sections, minutes, open_reviews, unscheduled_reviews},
#      daily_minutes, today }
```

Verteilt offene Wiederholungen nach Fälligkeit/Fehlversuchen und danach die
nächsten Abschnitte je Fach auf die Plantage. Pro Tag gilt
`daily_learning_minutes` pro Kind (5–60, UI: 5/10/15/20/30), maximal
zwei neue Abschnitte; Restzeit wird als Puffer bzw. freier Tag ausgewiesen.
Der Plan wird bei jedem Report-Aufbau neu berechnet und ist damit adaptiv.

### TTSManager

```gdscript
TTSManager.speak(text, language := "de")
TTSManager.stop()
TTSManager.is_speaking() -> bool
```

Signale: `speak_started(text)`, `speak_finished`, `speak_unavailable(reason)`.
Standard ist die System-Sprachausgabe: Linux `spd-say`, Android/Windows/macOS
`DisplayServer.tts_*` mit `_find_voice(language)` (inkl. `en`), Web die
Browser-Stimme (`_speak_web_browser`). **Web-Release:** Piper-WASM mit Thorsten
(de) und Cori (en) ist **fest eingebaut**; die Brücke nutzt zuerst die
Browser-Stimme und fällt auf Piper zurück. Das Paket enthält espeak-ng
(GPLv3+); Quellenangebot `SOURCE-OFFER.md`, Lizenz `LICENSES/GPL-3.0.txt`.
**Android/F-Droid:** System-TTS, kein Piper/GPL in der APK. **Linux:** Piper
optional aus `user://piper` → `res://assets/tts/piper`
(`tools/fetch_piper.sh`), auto-aktiv bei vorhandenem Paket
(`settings.neural_voice_initialized`).
Ist Piper aktiv und vorhanden, nutzt Linux Piper, sonst `spd-say`.
`tools/build_web.sh` kopiert das Piper-Paket **standardmäßig** (WASM, ONNX
Runtime, beide Stimmen) nach `build/web/tts-assets/`, dazu
`build/web/SOURCE-OFFER.md` und `build/web/LICENSES/`. `FILL_NO_PIPER=1`
erzeugt einen rein permissiven Web-Build (43 MB) und setzt
`window.FILL_PIPER_ENABLED=false`. Die Stimmen laden erst nach der ersten
Interaktion (`fillPreload` → `pointerdown`/`keydown`), nicht beim Seitenstart.
Automatisches Vorlesen ist optional über `settings.tts_autoplay` (Standard
aus). Ist keine Stimme verfügbar (`speak_unavailable`), zeigen LessonShell
und CodeRunner einen Hinweis („Vorlesen nicht verfügbar – lies den Text“), heben
den Aufgabentext kurz hervor und spielen einen SFX; nichts stürzt ab.
Lizenzübersicht: `NOTICE`, `THIRD-PARTY-NOTICES.md`, `LICENSES/`
(inkl. `ART-ASSETS.md` und Fill Art License 1.0).

### SFXManager

Prozedurale Retro-Sounds (keine Binärdateien nötig): `click`, `pop`, `success`,
`error`, `coin`, `jump`, `point`, `hit`, `spring`, `break`, `fall`, `catch`,
`gameover`. Eigene Dateien unter `res://assets/audio/<name>.ogg` bzw. `.wav`
überschreiben den Built-in-Sound.

```gdscript
SFXManager.play("coin")
SFXManager.play_animal("hund")   # nutzt settings.media_volume
SFXManager.set_volume(0.8)       # speichert in settings.sfx_volume
SFXManager.set_media_volume(1.0) # Tierstimmen/Geräusche/Audio-Aufgaben, settings.media_volume
TTSManager.set_volume(0.9)       # settings.tts_volume (Piper/Web/System-TTS)
MusicManager.set_volume(0.7)     # settings.music_volume (Eltern-Regler Ton → Musik)
```

### MusicManager

Der Autoload lädt `assets/audio/music/fill_study_loop.ogg` (72 s, 80 BPM,
C-Dur) und spielt ihn über einen eigenen `AudioStreamPlayer` mit
`loop = true` und 2,5 s Fade-in. Er läuft über Szenenwechsel hinweg weiter.
Für die Mini-Games liegen `minigame_flight_loop.ogg`, `minigame_jump_loop.ogg`
und `minigame_catcher_loop.ogg` bereit; `play_track("flight" | "jump" |
"catcher")` wechselt den Loop, und die Spiele schalten in `_exit_tree()`
über `play_track("study")` zum Lern-Loop zurück.

- **Lautstärke:** `settings.music_volume`, Standard 0.2 (20 %); die App
  mischt alle Loops mit `BASE_GAIN_DB = -9.0` bewusst unter die Effekte.
- **Elternbereich:** Regler **Ton → Musik** (Prozentanzeige, direkte
  Reaktion). Beim Einstellen wird `MusicManager.set_volume()` aufgerufen.
- **Headless-Tests:** Im Headless-Modus wird der Stream geladen und geprüft,
  aber nicht abgespielt (kein Audio-Thread-Leak).
- **Quelle:** vollständig synthetisch mit `tools/generate_study_music.py`
  (Lern-Loop; MIDI unter `music_source/fill_study_loop.mid`) und
  `tools/generate_minigame_audio.py` (Mini-Game-Loops und `mg_*`-Sounds,
  Mix/Export mit Ardour 9); Lizenz MIT, Copyright (c) 2026 Fill contributors.
  Lizenztext: `LICENSES/MUSIC.md` und `assets/audio/music/LICENSE`; Details:
  `assets/audio/music/README.md` und `assets/audio/minigames/README.md`.
- **Check:** `tools/check_audio.gd` prüft OGG, Loop-Flags, Längen,
  Mini-Game-Sounddateien, Track-Wechsel und Lautstärke-Speicherung.

## 4. Speicherschema

```json
{
  "save_version": 1,
  "coins": 0,
  "selected_grade": 0,
  "completed_sections": 0,
  "daily_learning_minutes": 15,
  "children": [
    {"id": "child_1", "name": "Lena", "avatar": "avatar_001", "grade": 2}
  ],
  "active_child_id": "child_1",
  "child_snapshots": {},
  "daily_stats": {
    "date": "2026-12-13",
    "questions": 0,
    "correct": 0,
    "sections": 0,
    "time_seconds": 0
  },
  "daily_history": {},
  "section_progress": {
    "fill_deutsch": {
      "0": 0,
      "1": 0
    }
  },
  "parent_settings": {
    "pin_hash": "",
    "pin_salt": "",
    "pin_iterations": 50000,
    "pin_version": 2,
    "pin_failed_attempts": 0,
    "pin_lock_until": 0,
    "pin_setup_completed": false,
    "minigames_enabled": true,
    "task_generator_enabled": false
  },
  "grade_analytics": {},
  "subject_analytics": {
    "fill_math": {
      "sections_completed": 0,
      "sections_attempted": 0,
      "total_questions": 0,
      "correct_answers": 0,
      "total_time_seconds": 0,
      "last_played": 0
    }
  },
  "highscores": {
    "fill_flight": 0,
    "lemon_jump": 0,
    "fill_catcher": 0
  },
  "review_queue": {},
  "review_history": {},
  "stickers": {},
  "weekly_quest": {},
  "weekly_stats": {},
  "settings": {
    "tts_enabled": true,
    "tts_autoplay": false,
    "reduced_motion": false,
    "break_reminder_minutes": 0,
    "neural_voice_enabled": false,
    "neural_voice_initialized": false,
    "sfx_volume": 0.2,
    "tts_volume": 1.0,
    "media_volume": 1.0,
    "music_volume": 0.2
  }
}
```

Hinweise:
- JSON-Zahlen werden beim Laden als `float` gelesen → immer `int()`/`float()` casten.
- `section_progress[subject_id][grade]` ist der aktuelle Abschnittsindex
  (JSON-Schlüssel als Strings). `advance_section()` erhöht ihn bei Erfolg; die
  Runner wrappen ihn beim Laden über die Abschnittsanzahl des Fachs.
- PIN ist eine Kindersicherung, keine Kryptografie (Spec-Vorgabe).
- Neue Save-Felder zuerst in `SaveManager._build_defaults()` ergänzen; der Merge
  versorgt bestehende Spielstände automatisch.
- `children`/`active_child_id`/`child_snapshots` bilden bis zu vier getrennte
  Kinder-Spielstände. Die Top-Level-Felder sind immer das aktive Kind;
  `child_snapshots[child_id]` enthält die inaktiven Werte der Schlüssel aus
  `SaveManager.CHILD_SCOPED_KEYS` (inkl. `daily_learning_minutes`).
  `switch_child()` tauscht sie atomar; `remove_child_profile()` löscht ein
  Kind samt Snapshot und schaltet bei Bedarf auf das nächste um. Das letzte
  Kind kann nicht gelöscht werden.
- `daily_history` speichert bis zu 90 Tageswerte; `grade_analytics` hält
  Aufgaben, richtige Antworten, Zeit und Abschnitte pro Fach und Klasse.
  Der Lernreport (`src/parent_zone/LearningReport.gd`) liest daraus
  Wochenwerte, Zeitverlauf und Heatmap und exportiert CSV/Markdown nach
  `user://reports/`. Der adaptive Wochenplan (`WeeklyPlanManager`) verteilt
  offene Wiederholungen und nächste Abschnitte auf 7 Tage; die konkrete
  Aufgabenliste kommt aus `ReviewManager.get_weakest_entries()`.
- `ReviewManager.get_pending_entries(only_due, max_count)` liefert
  `{task_id, subject, grade, prompt, section_title, due, interval, lapses}`
  für alte und neue Queue-Einträge (alte werden über den Aufgabenindex
  aufgelöst).

## 5. UI-Framework & Assets

- `FillTheme.gd` (class_name `FillTheme`) liefert das globale Theme:
  `FillTheme.get_theme()`, `apply_button_skin()`, `style_label()`,
  `style_button_text()`, `rounded_style()`, `card_style()`.
- Jede UI-Szene setzt in `_ready()` `theme = FillTheme.get_theme()`.
- Schriften: `assets/fonts/NotoSans-Regular.ttf` (Standard) und
  `NotoSans-Bold.ttf` (Titel/Buttons).
- Die Fill-Posen sind eine Mischung aus drei handgezeichneten Posen
  (`fill_cheer`, `fill_idle`, `fill_back`; MIT, 22.12.2026) und der
  bisherigen Wasserfarben-Serie (256/512 px, Mipmaps). Ihre
  Nodes nutzen `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`; der globale
  Nearest-Filter bleibt für Pixelart-Icons erhalten. Die früheren
  `.aseprite`-Posen der ersetzten Handzeichnungen sind Altbestand; die
  verbliebenen Wasserfarben-PNGs werden mit Recraft erzeugt (siehe
  `assets/mascot/README.md`).
- `PaperEffects.gd` erzeugt kleine Rauschtexturen und ShaderMaterialien für
  `paper_grain`, `certificate_shine` und `watercolor_reveal`. Die Shader
  nutzen keine Screen-Textur und respektieren `reduced_motion` (Glanz wird
  dann statisch, Szenenwechsel erfolgen ohne Wipe). Papierkorn liegt nur auf
  großen Hintergründen, nicht auf Text oder Bedienelementen.
- `MainMenu._open_overlay(scene)` legt Vollbild-Overlays als letztes Kind mit
  `z_index = 100` ab. Overlays melden `back_requested`/`cancelled` und werden über
  `MainMenu._close_overlay()` per `queue_free()` entfernt.
- Das Hauptmenü erzeugt die Fächer-Kacheln dynamisch aus `SubjectRegistry`; ein
  neues Fach erhält automatisch eine Kachel, sofern ein Icon unter
  `assets/ui/icon_<id-suffix>.png` liegt (sonst ohne Icon).
- PIN-Pad (`PinPad`) wird von `PinDialog` und `PinSetup` wiederverwendet; es
  maskiert die Eingabe mit vier Punkten und unterstützt Tastatur-Eingabe.
- Der Lesson Runner besteht aus `LessonShell` (UI) und `LessonControllerBase`
  (Ablauf). Math/Deutsch liefern nur ihre Aufgabenliste über `_build_tasks()`.

## 6. Navigationsfluss

```text
main.tscn → MainMenu
  ├─ aktives Fach → GradeSelector → <Subject>Runner → Ergebnis (Belohnung/Neustart)
  ├─ inaktives Fach → ComingSoonView → MainMenu
  ├─ Spiel-Icon → MinigameHub → FillFlight / LemonJump / FillCatcher
  │                 (je eine Münze pro Versuch; Eltern-Toggle sperrt)
  └─ Eltern-Icon
       ├─ kein PIN → PinSetup → ParentDashboard
       ├─ PIN vorhanden → PinDialog → ParentDashboard (Bericht)
       ├─ ParentDashboard → Aufgaben-Generator → eigene JSON-Sammlung
       └─ „PIN vergessen?“ → AdultMathReset (17 × 4 = 68) → PinSetup → ParentDashboard
```

Jeder Lektionsdurchgang hat exakt 10 Aufgaben. Abbruch vor Aufgabe 10 setzt den
Durchgang zurück (keine Belohnung, kein Abschnitts-Fortschritt). Bei ≥ 6/10 richtig:
eine Münze + Belohnungsanimation; sonst 0 Münzen und Neustart-Aufforderung.

### 6.1 Lektionsablauf

1. `LessonControllerBase._start_session()` holt die Klassenstufe, lädt 10 Aufgaben
   über `_build_tasks()` und startet Analytics-Session + Abschnittsversuch.
   Bei Aufgabenpools mit mehr als 10 Einträgen wählt `LessonLoader` typbewusst:
   kein Typ erhält mehr als fünf Plätze, solange der Pool genug andere Typen
   bietet. `python3 tools/validate_lessons.py --report` zeigt die Verteilung.
2. `LessonShell.set_task()` wählt anhand `task.type` den Eingabemodus:
   `numpad` (Math), `visual_numpad` (Icon-Gruppen + Numpad, auch eine einzelne
   Gruppe mit `right: 0`/`operator: ""`), `visual_choice` (Icon-Gruppen +
   Zahlen-/Text-Choice, Bild-Antworten werden ignoriert), `color_choice`
   (Farbfelder, Direktantwort per Tap, `choices` mit `color`/`hide_label`),
   `order` (Kacheln in eine Slot-Reihe, Tippen/Drag), `dictation`
   (JSON-Diktat), `choice`, `drag`, `drag_count` (Mengen-Drag mit mehreren
   Items), `place_parts` (Teile an die richtige Stelle im Bild ziehen oder
   antippen), `puzzle` (Zahlenhaus, fehlende Zahl, Uhrzeit lesen, Zahl
   nachspuren, Geräusch zu Bild ziehen) oder `audio`. Alle Typen können
   `prompt_image` (max. ~96 px, Nearest) und `passage` (scrollbar, 22 px) tragen;
   der Vorlese-Button liest Passage + Prompt. Aufgaben mit `scratchpad: true`
   zeigen rechts den Button **Notizblatt**; er öffnet `ScratchpadOverlay`
   (z_index 200) über der gesamten LessonShell. Die normierten Striche in
   `ScratchpadCanvas` bleiben beim Schließen/Öffnen innerhalb der Aufgabe
   erhalten; `LessonShell.set_task()` entfernt das Overlay und leert damit
   die Zeichnung. Der Radierer entfernt Punktfolgen aus den Strichen, statt
   weiß darüberzumalen, damit das Kästchenraster sichtbar bleibt. Schriftliche
   Mathe-Aufgaben setzen `scratchpad: true` in `MathGenerator._numpad_task()`;
   alle anderen Aufgaben können es explizit setzen.
   Choice-Objekte mit `color` werden
   als Farbfelder dargestellt (`hide_label` blendet die Beschriftung aus, das
   Antippen liest das Label). FillCode nutzt einen eigenen Runner mit
   `task.type = code` (5x5-Grid) und den Modi `move`, `collect`, `debug` und
   `loop` auf Stufe 1–5; dort lesen zwei Speaker-Buttons Aufgabe und Tipp vor
   (kein automatisches Vorlesen).
3. Antworten werden getrimmt, kleingeschrieben, `ß`→`ss` normalisiert; Zahlen
   werden numerisch verglichen (führende Nullen sind erlaubt).
4. Feedback: 1 s grüner Haken/rotes X + Fill-Freude/traurig; Fortschritts-Zitrone
   wird grün/rot markiert. Danach automatisch die nächste Aufgabe.
5. Nach Aufgabe 10: 60%-Schwelle (≥ 6/10). Erfolg = Abschnitt zählt, eine Münze,
   fliegende Münze; Misserfolg = Aufmunterung und „Nochmal versuchen“.
6. Vorlesen nur auf Klick (Fill oder „Vorlesen“); Antwort-Elemente werden beim
   Antippen vorgelesen. Kein automatisches Vorlesen.

### 6.2 Fill Flight

- `CoinManager.spend_coins(1)` beim Start; ohne Münze oder bei gesperrten
  Mini-Games startet das Spiel nicht.
- Screen-Tap/Maus/Space = Hüpfen. Kollision mit Röhre oder Boden = Permadeath.
- 3-2-1-Countdown, Pause (Button/Esc/P, `get_tree().paused`), Medaillen
  (5/15/30) und „Neuer Bestwert!“.
- 1 Punkt pro passierter Lücke; zusätzliche Sammel-Zitronen in den Lücken
  geben +1. Lücken werden mit dem Score schmaler, Röhren schneller und
  schwingen ab Score 5 vertikal; die ersten Röhren sind ruhig.
- Partikel an Flap/Tod, Trail am Spieler, Screenshake, roter Treffer-Blitz,
  Sonne/Hügel im Hintergrund. Highscore unter `highscores.fill_flight`.
  „Nochmal“ kostet wieder eine Münze; der Eltern-Toggle blockiert Start/Retry.

### 6.3 Lemon Jump

- `CoinManager.spend_coins(1)` beim Start/Retry; Eltern-Toggle blockiert.
- Fill springt automatisch ab; links/rechts über Pfeile, A/D, Touch-Buttons
  oder (Android) den Neigungssensor. `project.godot` aktiviert
  `input_devices/sensors/enable_gravity`; Godot remappt die Sensorachsen auf
  die Bildschirmausrichtung. Kalibrierung 0,35 s, Deadzone 0,045, weiche
  Rückstellung; ohne Sensordaten erscheinen die Touch-Buttons wieder.
- Prozedurale Plattformen: statisch (Gras), horizontal bewegt
  (`AnimatableBody2D`), zerbrechlich (wechselt beim Landen auf
  `platform_breakable_broken.png` und löst sich per
  `break_dissolve.gdshader` sichtbar auf), Trampolin/Federplattform (gerade rosa
  im Ruhezustand, Bounce-Animation mit gebogener Federplattform, starker
  Sprung). Höhenabstand 96–132 px und waagerechter Versatz werden anhand der
  Sprungphysik (inkl. Schwingbereich beweglicher Plattformen) begrenzt, damit
  jede Folgeplattform erreichbar bleibt. Kamera folgt nur nach oben; Wolken
  parallaxen zur Kamera.
- Sterne über Plattformen (+2), perfekte Landungen (+2 und höherer Sprung),
  Meilensteine alle 250 Höhenpunkte; Countdown, Pause, Medaillen (80/200/400),
  Kamerashake, Partikel und „Neuer Bestwert!“.
- Sturz unter den Bildschirm = Game Over; Score = Höhe + Bonus.
- `highscores.lemon_jump`; SFX `jump`, `spring`, `break`, `fall`.

### 6.4 Fill Catcher

- `CoinManager.spend_coins(1)` beim Start/Retry; Eltern-Toggle blockiert.
- Fill am unteren Rand; Steuerung per Pfeilen, A/D, Touch, Ziehen oder
  (Android) dem Neigungssensor. `project.godot` aktiviert
  `input_devices/sensors/enable_gravity`; Kalibrierung 0,35 s, Deadzone
  0,045, weiche Rückstellung. Touch-Pfeile bleiben als Alternative sichtbar.
- Countdown, Pause, Medaillen (30/70/120), „Neuer Bestwert!“.
- Fallende Objekte (alle handgezeichnet in `FallingItem.gd`): Zitrone +1
  (`item_lemon.png`), Stern +2 (`item_star.png`), Münze +3, goldene Zitrone
  +5 und +1 Leben, Zeituhr +1 Punkt und +2 s Extrazeit (12 % der Spawns nach
  1,5 s), seltene Zeituhr +1 Punkt und +10 s Extrazeit (3 % der Spawns nach
  5 s; beide Uhren mit wachsendem Zeitbalken und Sound `mg_time`), Hindernis
  −1 Leben.
- Combo-Multiplikator bis ×5; ab 12 Fängen 6 s Fieber-Modus (×2, Gold-Tint).
  Beste Serie im Ergebnis; Glow/Wobble der Objekte, Fangkurz-Partikel,
  Screenshake/Blitz, Hintergrund mit Sonne, Wolken und Theke.
- 30 Sekunden (durch Zeituhren verlängerbar) oder 3 Leben; danach
  `highscores.fill_catcher`.
- SFX `mg_catch_lemon`/`mg_catch_star` beim Fangen, `mg_coin` bei Münzen,
  `mg_golden` bei golden, `mg_time` bei der Zeituhr, `mg_hit`/`mg_error` bei
  Treffern, `mg_fever` beim Fieber, `mg_fanfare` am Ende.

### 6.5 FillCode-Lehrpfad

- Vier Lehrpfade `code_k1`–`code_k4`, je 6–8 Abschnitte à 12 Aufgaben; neu:
  Pfeil-Wege (K1), Muster mit Wiederhole-Blöcken (K2–K4) und Zaubersprüche (K4).
- Progression: Sequenz → Drehen → Ecken → Schleifen → Fehlersuche; ab Klasse 2
  Hindernisse/Sammeln/Sparprogramm, ab Klasse 3 längere Wege/Sammeln+Schleifen/
  zwei Fehler, ab Klasse 4 Labyrinth/Sammelpfad/Debug-Profi/enge Limits.
- Didaktische Orientierung: **Code.org CS Fundamentals** (Happy Maps, Maze
  Sequence, Maze Debugging, Bee Loops) und **Bee-Bot**-Progression
  (Digital Technologies Hub, „Getting to Know Bee-Bot“), reduziert auf
  Vorwärts/Links/Rechts/Wiederholen.
- Jeder Abschnitt ist aufsteigend sortiert; der Validator prüft Lösbarkeit,
  Debug-Startprogramme (dürfen nicht lösen) und ob Loop-Aufgaben ohne Schleife
  lösbar wären.

#### Bedienung und Ablauf (seit der Überarbeitung)

- **Aufbau:** `CodeRunner` verbindet `CodeSimulator` (reine Regeln), `CodeBoard`
  (Garten-Spielfeld mit Fill als freier Figur), `CodeProgramBar` (feste Felder,
  Einfügemarke, Wiederhole-Blöcke) und die Palette aus `CodeBlock`-Symbolen.
  Der Simulator berechnet einen Lauf vorab als Ereignisliste (`turn`, `move`,
  `place_*`, `crash` mit `path`/`scope`); der Runner spielt sie ab und
  hebt den laufenden Befehl hervor.
- **Programm-Format:** Befehle `forward`, `left`, `right`, `go` (feste Pfeile,
  `dir`), `place_jump`, `place_ice`, `call` (Zauberspruch) und der
  Wiederhole-Block `{"kind":"repeat","times":2–5,"body":[…]}` (eine Ebene, kein
  `call` darin). Das Altformat `"repeat": n` an einem Einzelbefehl wird beim
  Laden in einen Block umgewandelt. **Zählregel:** der Block zählt selbst nicht
  gegen `max_commands`, nur seine Befehle.
- **Versuche:** bis zu 3 (`MAX_ATTEMPTS`); ein Fehlversuch lässt Fill
  zurückgleiten, das Programm bleibt stehen (nach dem 2. kommt der Tipp).
  Danach „Lösung zeigen“ oder „Weiter“. Prüfungen und Vorhersagen: 1 Versuch.
  `AnalyticsManager.record_answer` wird pro Aufgabe **einmal** aufgerufen und
  zählt nur den ersten Versuch; Münzen/60-%-Regel zählen „innerhalb der
  Versuche gelöst“.
- **Sterne:** `par` (kürzestes Programm) pro Aufgabe; ≤ par = 3, ≤ par+2 = 2,
  sonst 1 Stern, nur Bonus. Bestwert pro Kind in `SaveManager` (`code_stars`).
- **Steuerung/Tempo:** „Los!“ ↔ „Stopp“, „Schritt“ (ab Klasse 3: ein Ereignis
  pro Tippen), drei Tempi (`settings.code_speed`), `reduced_motion` ohne Hüpfer,
  Konfetti und Wackeln.
- **Neue Aufgabenfelder:** `controls` (`turn`|`absolute`), `loops` (Bool,
  Abschnitt oder Aufgabe), `par`, `solution` (auch für normale Aufgaben),
  `function_limit` (Zauberspruch-Leiste, 0 = keiner), `function` (vorgegebener
  Zauberspruch), `solution_function`, Abschnittsfelder `story` und
  `story_done`. Die Sammelobjekte heißen jetzt **Zitronen**.
- **Inhalte erzeugen:** `tools/generate_code_content.py` (Lösungen, `par`,
  Geschichten, neue Abschnitte; `--check`, `--regenerate`) und
  `tools/generate_code_specials.py` (Fluss-Abschnitte). Beide teilen
  `tools/code_content_data.py`; `tools/code_model.py` spiegelt den Simulator,
  `check_code_simulator.gd` vergleicht `par` mit dem GDScript-Löser.

#### Erweiterungen (Plan 2)

- **Hilfe-Leiter:** Glühbirne = Stufe 1 Text, Stufe 2 ein Befehl pulsiert
  (`CodeSimulator.first_off_track`), Stufe 3 Fill legt die ersten Befehle hin.
  Stufe 3 begrenzt auf 2 Sterne, „Lösung zeigen“ gibt 0. Bei Bedingungs-Aufgaben nur Stufe 1.
- **Vorführung:** `CodeTutorial` zeigt pro Konzept (`program`, `turn`, `edit`, `repeat`,
  `until_goal`, `if`, `winter`, `wait`, `stones`, `function`, `step`) einmal eine Hand
  (`assets/ui/code/hand_point.png`), gespeichert pro Kind (`code_tutorials`). Tempo:
  Standard „Selbst weiter“ (wartet auf **Weiter**, für langsame Leser); **Vorlesen**
  liest den Satz jederzeit, **Automatisch: An/Aus** (`settings.code_tutorial_auto`)
  lässt die Vorführung mit textlängenabhängiger Wartezeit von selbst laufen.
- **Level-Karte:** Jeder eingebaute Abschnitt hat genau 10 feste Level (`map` 1–10,
  Reserve-Aufgaben nur für Prüfungen). `SaveManager.record_code_level` speichert
  gelöst/perfekt/Sterne pro Kind (`code_levels`, `code_perfect`). **Perfekt** = erster
  Versuch, 3 Sterne, keine Hilfe ab Stufe 2. Je 10 perfekte Level gibt
  `claim_code_bonus` einmalig +3 Münzen (`CodeBonusView`). Code-Sterne-Sticker
  (`code_stars_k1`–`k4`): alle Abschnitte einer Klasse mit ≥ 25 Sternen
  (`RewardManager.check_code_star_stickers`).
- **Bedingungen (K4):** `until_goal` (Körper wiederholt, bis Fill am Ziel steht; Schutz
  nach 40 Durchläufen: „im_kreis“) und `if` (`cond` = `path_ahead|bush_ahead|water_ahead|
  lemon_ahead`, `then`/`else` mit höchstens einem Einzelbefehl; Ereignis `check`). Aufgaben
  können mehrere Gärten haben (`starts`); das Programm muss in allen gewinnen
  (`CodeSimulator.variant_tasks`, `CodeRunner._execute_program`). Zählregel: `if` zählt
  seine Zweigbefehle (mindestens 1). Der Validator verlangt, dass die Aufgabe ohne
  Bedingungen im Limit nicht lösbar ist (`code_model.solve_all`).
- **Winter-Welt** (`world: winter`, Abschnitte K2 s08, K3 s08, K4 s11): `keys`/`doors`
  (ein Schlüssel öffnet alle Türen), `switches`/`bridges`, Eisfuchs `fox_path`
  (zyklisch, zieht nach jedem Bewegungs- oder Warten-Befehl ein Feld; gleiches Feld
  oder Tausch = Zusammenstoß „fuchs“) und der Block `wait` (Abschnittsfeld `wait: true`).
  Ereignisse `fox_move`, `wait`; Zustand und Löser in `code_model.solve_winter`;
  Generator `tools/code_winter.py`; Grafiken `assets/ui/code/board/winter_*.webp`.
- **Bau dein Level:** `CodeLevelEditor` (Fill, Glas, Busch, Zitrone, Teich, Radierer;
  Name aus vorgegebenen Wörtern). Speichern nur, wenn `CodeSimulator.solve` ein
  Programm findet; `max_commands` = kürzeste Lösung + 2. Ablage `code_my_levels`
  (pro Kind, höchstens 12), Export als Content-Pack für Eltern. Gespielt über
  `CodeRunner._on_my_level_play` als eigene Sitzung (kein Bonus, keine Sterne).
- **Elternbericht:** `AnalyticsManager.record_code_task` zählt je Aufgabe Konzept,
  Erstversuch, Tipps und gezeigte Lösung (`grade_analytics.fill_code.<Klasse>.concepts`).
  `CodeConcepts` leitet Ampel („sitzt“, „übt noch“, „hakt“; ab 3 Aufgaben) ab;
  `LearningReport` zeigt „Programmieren genauer“ samt Satz und Übungstipp, der Export
  enthält die Tabelle, `WeeklyPlanManager.get_code_focus` nennt das schwächste Konzept.
- **Töne:** 18 `code_*`-Töne (`assets/audio/code/`, `tools/generate_code_audio.py`,
  `SFXManager.play_code` mit Ersatzton). Fill hat eine Rückansicht (`fill_back.png`).

## 7. Lesson-JSON-Schema (`data/lessons/<subject>_k<grade>.json`)

```json
{
  "subject": "fill_deutsch",
  "grade": 1,
  "language": "de",
  "sections": [
    {
      "id": "de_k1_s01",
      "title": "Wörter mit A",
      "type": "dictation",
      "instruction": "Höre Fill zu und schreibe das Wort.",
      "tasks": [
        {
          "id": "de_k1_s01_t01",
          "type": "dictation",
          "prompt": "Schreibe das Wort, das Fill vorliest.",
          "spoken": "Affe",
          "context": "Der Affe klettert auf den Baum.",
          "answer": "Affe"
        },
        {
          "type": "choice",
          "prompt": "Drücke auf die Ente.",
          "answer": "Ente",
          "choices": [
            {"value": "Ente", "label": "Ente", "image": "res://assets/ui/animals/ente.png"},
            {"value": "Elefant", "label": "Elefant", "image": "res://assets/ui/animals/elefant.png"},
            {"value": "Löwe", "label": "Löwe", "image": "res://assets/ui/animals/loewe.png"},
            {"value": "Möwe", "label": "Möwe", "image": "res://assets/ui/animals/moewe.png"}
          ]
        }
      ]
    }
  ]
}
```

Aufgabentypen: `dictation` (Voll-Tastatur), `choice` (Text-, Bild- oder
Farbfeld-Buttons), `drag` (Snap-in/Tap-to-place, Text oder Bild), `audio`
(Custom-Sound oder Tierstimme + Choice; `animal: "<id>"` spielt
`res://assets/audio/animals/<id>.ogg` aus `data/animal_sounds.json`). Vorschul-Aufgaben nutzen zusätzlich `visual_numpad`
(Icon-Gruppen + Numpad; `right: 0` und `operator: ""` für eine Zähl-Gruppe),
`visual_choice` (Icon-Gruppen + Zahlen-/Text-Buttons; Bild-/Farb-Antworten
werden als Text behandelt), `color_choice` (Farbfelder aus
`choices[{value,label,color,hide_label}]`, Direktantwort ohne Prüfen-Knopf),
`order` (gemischte Kacheln in
eine Reihe von Slots; Tippen = nächster freier Slot, Tippen im Slot = zurück,
Drag-and-Drop; Antwort = Slot-Werte mit `joiner` verbunden; max. 6 Kacheln) und
`drag_count` (mehrere DragTiles in eine zählende DropZone; Antwort = Anzahl).
`order` nutzt `tiles`, `joiner` (z. B. `"-"`, `" "`, `", "`) und `answer`.
Neue Interaktionen (Antwort bleibt ein String über `answer_submitted`):
`match_pairs`/`memory` (`pairs`, Antwort `links:rechts|…`),
`sort_bins` (`bins`, `tiles`, Antwort `bin:wert,wert|…`),
`scene_tap` (`items` oder `scene_image`+`hotspots` auf 720×400-Bühne, `command`, Antwort = id),
`story` (`cards` + `questions`, Antwort = Kartenreihenfolge `>` + `|` + Antworten),
`spot_error` (`tokens`, `wrong_index`, `fix_choices`, Antwort `index:fix`),
`teach_fill` (Choice mit Begründung), `number_line` (`min/max/target/tolerance`;
Slider mit großer Live-Anzeige „Aktuelle Zahl“ und Skala mit Zwischenwerten),
`balance` (`left/weights`), `bar_model` (`parts/total/unknown`),
`clock_set` (`hour` 0–23 für 12h/24h, `minute` in 5er-Schritten, Antwort `HH:MM`; Ziffernblatt mit 24h-Innenring), `money_pay` (`price_cents/coins`),
`trace` (`glyph/waypoints`), `tap_rhythm` (`taps`) und
`place_parts` (`pieces`, `slots`, `prefilled`, `board_image`, `board_aspect`,
`show_ghosts`, `explanation`; Antwort = sortierte Zuordnung
`slot_id:value|…`). Jedes Teil wird genau einem Feld zugeordnet; `rect` ist
`[x,y,breite,höhe]` normalisiert auf 0–1. Ein Teil kann optional `value` tragen;
Feld-`piece` verweist dann auf diesen Wert statt auf die Teil-ID. Teile mit
gleichem `value` sind austauschbar (z. B. zwei Arme), die Anzahl der Teile und
Felder pro Wert muss übereinstimmen. `prefilled` enthält Slot-IDs, die schon
mit ihrem richtigen Teil belegt starten; diese Teile liegen nicht in der
Ablage. `explanation` öffnet den seitlichen „Warum?“-Button.
`puzzle` bündelt fünf Arten über `puzzle_kind`: `number_house` (`roof`, `left`,
`right`, `missing`), `missing_number` (`equation` mit genau einem `?`),
`clock_read` (`clock_hour`, `clock_minute`, `choices` im Format `HH:MM`),
`number_trace` (`glyph`, `waypoints`, `min_coverage`, `trace_tolerance`) und
`sound_picture` (`animal`, `choices` mit Bildern; Antwort = Tiername).
Zahlenhaus und fehlende Zahl nutzen den Zahlenblock, Uhrzeit lesen das
Ziffernblatt mit Auswahl, Zahl nachspuren die TraceCanvas und Geräusch zu Bild
den Tierstimmen-Button plus Drag-and-Drop.
Optionale Felder:
`prompt_image` (Bild über/neben dem Prompt), `passage` (scrollbarer Lesetext,
22 px; Vorlesen liest Passage + Prompt), Choice-`color`/`hide_label`.
FillCode-JSONs (`code_k1`–`code_k4.json`) verwenden `type: code` mit `start`,
`goal`, `facing`, `walls`, `max_commands`, `level` (1–5), `mode`
(`move`, `collect`, `debug`, `loop`, `parsons`, `predict`, `trace_path`,
`modify`), `hint` sowie optional `collectibles`
(Zitronen zum Einsammeln) und `initial_commands` (vorbelegtes, fehlerhaftes
Programm für Debug-Aufgaben). Befehle sind `{"kind":"forward|left|right"}`,
`{"kind":"go","dir":"east"}` (feste Pfeile, `controls: "absolute"`),
`{"kind":"call"}` und Wiederhole-Blöcke
`{"kind":"repeat","times":3,"body":[…]}`; ältere Dateien nutzen `"repeat": n` am
Einzelbefehl. Zusätzlich möglich: `solution`, `par`, `loops`, `controls`,
`function_limit`, `function`, `solution_function` und je Abschnitt `story`,
`story_done`.
`choices` dürfen Strings oder Objekte `{"value","label","image","color","hide_label"}` sein. `spoken`
ist der Vorlesetext für Diktate; fehlt er bei `dictation` (z. B. bei
Eltern-Generator-Aufgaben), wird `answer` als Diktatwort gesprochen. `context`
ist ein optionaler Kontextsatz, den der Vorlese-Button zusammen mit dem Wort
über TTS vorliest. `LessonLoader` übernimmt die
Lesson-`language` in jede Aufgabe. `spoken_language` steuert gesprochene
Diktat-/Audio-Texte (Default: `de` bei Diktat/Mathe, Lesson-Sprache bei `audio`);
`choice_language` steuert Choice-/Drag-Labels (Default: Lesson-Sprache).
Prompt, Passage und Kontext werden standardmäßig auf Deutsch vorgelesen;
`prompt_language` überschreibt das (z. B. englische Hörbefehle), `spoken_language`
bleibt für Diktat/Keyboard/Töne zuständig. `keyboard_layout: "en"` und
`max_length` konfigurieren die Voll-Tastatur (QWERTY, längere Sätze).
`case_sensitive: true` (Aufgabe oder Abschnitt) vergleicht ohne `to_lower`;
`ß`/`ẞ` werden weiterhin zu `ss`/`SS`, Leerraum wird normalisiert. Default
`false`; Abschnittswerte werden an Aufgaben ohne eigenes Feld vererbt. Die
Voll-Tastatur hat eine ⇧-Taste (einmal groß, Doppeltipp = feststellen, ≥64 px)
und zeigt die Buchstaben in Großschreibung. Für Audio-Aufgaben zusätzlich
`audio_path: "res://assets/audio/..."` setzen; fehlt die Datei, nutzt der Runner
TTS als Fallback. Alternativ setzt `animal: "<id>"` (z. B. `"hund"`) eine
Tierstimme aus `data/animal_sounds.json`; sie hat Vorrang vor `audio_path` und
`spoken`. Gültige IDs und Labels liefert der Autoload `AnimalSounds`
(`all()`, `label()`, `image_path()`, `choice()`, `play()`). Antwortvergleich: getrimmt, standardmäßig Groß-/Kleinschreibung
ignoriert (`case_sensitive: true` behält sie), `ß` = `ss`, Zahlen numerisch
(führende Nullen erlaubt). Abschnitte enthalten
mindestens 10 Aufgaben (Pools); der Loader zieht bei mehr als 10 zufällig 10 und
mischt die Aufgabenreihenfolge (außer `section.ordered: true`, dann die ersten 10
in Dateireihenfolge). Choice-Optionen werden gemischt, außer
`task.shuffle: false`. CodeLessonLoader zieht bei mehr als 10 Leveln 10 und
sortiert sie nach `level`.

### Eigene Aufgaben-Sammlungen (Aufgaben-Generator)

Der Elternbereich kann eigene Lesson-JSONs erzeugen. Sie liegen unter
`user://generated_lessons/<subject>/k<grade>/<id>.json` (nicht im Export-Paket)
und haben dasselbe Schema wie die eingebauten Dateien. Eine Sammlung enthält
genau einen Abschnitt mit beliebig vielen Aufgaben. `TaskLibrary` liest,
schreibt, löscht und validiert diese Dateien (atomar über `.tmp`);
`get_all_collections()` und `get_section_by_id()` versorgen den
Lektionskatalog. Für Tests setzt `FILL_LESSONS_DIR` das Wurzelverzeichnis. Bei
aktivem `parent_settings.task_generator_enabled` hängt `LessonLoader` die
Sammlungen an die Abschnitte des Fachs an; `MathRunner`, `CodeLessonLoader`,
`SubjectRegistry` und `ReviewManager` binden sie ebenfalls ein. Beim
Ausschalten bleiben die Dateien erhalten, werden aber nicht mehr geladen.
Der Generator-Editor unterstützt alle Lesson-Typen aus `LessonShell`
(`choice`, `dictation`, `keyboard`, `audio`, `drag`, `numpad`, `order`,
`visual_numpad`, `visual_choice`, `drag_count`, `match_pairs`, `memory`,
`sort_bins`, `size_tap`, `scene_tap`, `story`, `spot_error`, `teach_fill`,
`number_line`, `balance`, `bar_model`, `clock_set`, `money_pay`, `trace`,
`tap_rhythm`, `experiment`, `scenario`, `source_check`, `learn_quiz`,
`puzzle`) sowie `code` für FillCode. **`place_parts`** ist für neue Aufgaben
im Eltern-Generator ausgeblendet (JSON-Teile/Felder zu technisch);
`_fill_task_form()` nimmt den eigenen Typ aber in `_available_types(task_type)`
auf, sodass bestehende `place_parts`-Aufgaben weiter bearbeitbar bleiben.
Die Typdefinitionen liegen gemeinsam in `data/task_types.json` (erzeugt aus
`TaskGenerator.TASK_TYPES`); `tools/generate_creator_task_types.py` schreibt
daraus `creator/task_types.js`. Der eigenständige HTML-Creator rendert daraus
alle Typen: häufige Felder als echte Eingaben, komplexe Feldtypen als
JSON-Editor mit Vorlage. `puzzle` heißt in beiden Editoren jetzt
**„Zahlenhaus“**: Für neue Aufgaben zeigt der Eltern-Generator nur Dachzahl,
linkes/rechtes Fenster und fehlende Seite (`PUZZLE_NUMBER_HOUSE_FIELDS`), der
HTML-Creator blendet die Arten-Auswahl aus. Bestehende Aufgaben/Entwürfe
anderer Puzzle-Arten bleiben editierbar; `LessonShell`, Validator und
Mathe-Generator unterstützen weiterhin alle fünf Arten (`number_house`,
`missing_number`, `clock_read`, `number_trace`, `sound_picture`).
`place_parts` und `size_tap` haben zusätzlich eigene Formulare und automatische
Lösungsberechnung. Die gemeinsame Option `scratchpad` (Wahrheitswert) ist in
`COMMON_KEYS` und im HTML-Creator als Checkbox **„Notizblatt anbieten“**
verfügbar, wird im Aufgabeneditor immer angezeigt, in der Vorschau als
Notizblatt-Hinweis dargestellt und von `ContentPacks`/`validate_lessons.py`
als Boolean geprüft.
Der Eltern-Generator zeigt außerdem eine Live-Vorschau der aktuellen Aufgabe
(Prompt, Antworten, Zahlenhaus, Uhr, Nachspur-Ziffer, Tierstimme) und berechnet
die Lösung während der Eingabe. Die Masken sind klick-/listenbasiert (Körbe und Karten,
Bilder, Paare, Fragen, Schritte, Prüfpunkte, Münzen, Start/Ziel); für
`place_parts` werden Teile und Felder als JSON eingetragen, die Antwort wird
automatisch aus den Feldern berechnet. Ein optionaler Expertenmodus blendet
zusätzliches JSON für Sonderfälle ein. Jede Aufgabe kann
einzeln gelöscht werden; ist die letzte Aufgabe entfernt, wird die JSON-Datei
mit entfernt. Bilder werden über `AssetPicker` aus `data/picture_index.json`,
`assets/ui` und `assets/mascot` gewählt.

Der Generator kann eine Sammlung über **„Als Paket exportieren“** direkt in
ein `fill.contentpack`-JSON (v1) mit Prüfsumme umwandeln; der Export nutzt
`ContentPacks.build_pack_from_section` + `save_pack_to`.

### Gemeinsame Aufgaben-Typdefinition

`data/task_types.json` ist die gemeinsame Quelle für Typ-ID, Label,
Beschreibung, Felder und Defaults. Sie wird aus den Konstanten in
`src/domain/tasks/TaskTypeConfig.gd` erzeugt (in `TaskGenerator.gd` als
`TASK_TYPES`/`TYPE_ORDER` weitergereicht, damit Tools und Export unverändert
bleiben):

```bash
godot --headless --path . --script res://tools/export_task_types.gd
python3 tools/generate_creator_task_types.py
```

Neue Aufgabentypen: Checkliste in `docs/ADDING_TASK_TYPES.md`.

`creator/task_types.js` ist die Offline-Kopie für den HTML-Creator;
`tools/generate_creator_task_types.py --check` und
`export_task_types.gd -- --check` laufen in `tools/run_checks.sh`. So können
Generator und Creator nicht auseinanderlaufen.

`data/picture_index.json` ist eine Autoren-/Validator-Hilfe (nicht zur Laufzeit):
eine Liste mit `id`, `path`, `category`, `de`, `article`, `plural`, `syllables`,
`anlaut` und `en` für alle 159 Bilder. Der Validator prüft die `res://`-Pfade;
die Laufzeit liest den Index nicht.

Sachunterricht (349 Aufgaben in 34 Abschnitten): Natur, Technik, Körper,
Lebensräume, Wetter, Karten, Berufe; Lernkarten-Quiz mit Merksatz-Popup und
fünf `place_parts`-Abschnitte (Schneemann K0, Körperteile K1, Organe K2,
Auto-Teile K3, Computer/Programmieren K4).
Medienkompetenz (260 Aufgaben in 26 Abschnitten): Medienarten, Werbung,
Privatsphäre, Passwörter, Quellen, Fake News, Netiquette, KI.
Gesamt: **2.262 Aufgaben in 197 Abschnitten** (Deutsch 712, Englisch 483,
Code 458, Sach 349, Medien 260).
Deutsch-Inhalte (712 Aufgaben in 58 Abschnitten, didaktisch geprüft): phonologische Bewusstheit
(Anlaute, Silben, Reime), Bild-Wort-Zuordnung, Hörverstehen, Diktate im
Kontextsatz, Drag-and-Drop-Satzbausteine, Wortarten/Wortfamilien,
Rechtschreibung, Satzzeichen, ABC, Zeitformen, vier Fälle, wörtliche Rede,
Leseverstehen und zehn Geräusch-zu-Bild-Ziehaufgaben im neuen
`puzzle`-Abschnitt „Tierstimmen ziehen“. Quelle der Aufgabenformen: Grundschul-Didaktik (ZUM
Grundschullernportal, Medienwerkstatt Joguri, Kleine Schule,
Bildungsbibel/Fluxlernen) – siehe Web-Recherche vom 14.11.2026.
Englisch-Inhalte (483 Aufgaben in 40 Abschnitten): K1/K2 Hören mit englischer
TTS und Bildern/Farbfeldern, ab K3 Lesen, Order, Questions, Reading, Spelling,
Phonics/TPR/Memory/Story-Prototyp.
Code-Inhalte (458 Aufgaben in 39 Abschnitten): Labyrinth, Sammeln mit
Schleifen, Fehlersuche, Sparprogramm, Pfeil-Wege, Muster mit Wiederhole-Blöcken,
Zaubersprüche (Unterprogramm), Bedingungen („Bis zum Ziel“, „Wenn-Dann“
mit mehreren Gärten), Winter-Welt (Schlüssel/Tür, Schalter/Brücke, Eisfuchs)
sowie Programm-Puzzle (Parsons, Vorhersage, Weg-Tippen). Math ist mit 71 generativen
Themenabschnitten im `CURRICULUM` strukturiert; `tools/check_math.gd` prüft
3.550 Abschnitte/35.500 Aufgaben.

## 8. UI-Palette (aus den Referenzbildern)

| Rolle | Hex |
|---|---|
| Fill-Gelb | `#FFE14D` |
| Zitronen-Schatten | `#FFC928` |
| Tiefes Teal (Text/Dark) | `#0F4A54` |
| Teal (Header) | `#1FB6C9` |
| Aqua (Lektions-Hintergrund) | `#3BE0DC` |
| FillMath Blau | `#1769E0` |
| FillDeutsch Orange | `#F28C00` |
| FillEnglish Rot | `#E33B3B` |
| FillCode Lila | `#8B3FE8` |
| Erfolg | `#4CAF50` |
| Fehler | `#E53935` |
| Off-White | `#F4F6F8` |
| Ink | `#24323A` |

Stil: große abgerundete Karten, weiße Aufgaben-Kacheln, dicker dunkler Rand,
Fill sitzt links neben der Aufgabenbox, 10 Zitronen oben. Fonts: Noto Sans
Regular/Bold. Touch-Ziele mindestens 56×56 px; Hauptaktionen (Weiter/Prüfen)
≥ 60 px, kleine Sekundär-Buttons (Tipp, Info) dürfen kompakter sein.

## 9. Qualitätssicherung

- Import/Parse-Check: `godot --headless --path . --editor --quit` (bzw.
  Godot-MCP `godot_run_project` und Debug-Ausgabe prüfen).
- Inhaltscheck: `python3 tools/validate_lessons.py` prüft JSON-Struktur, IDs,
  Pfade, Tippfehler und die Code-Lösbarkeit per BFS; muss 0 Fehler liefern.
  `tools/check_math.gd` prüft zusätzlich 71 Math-Abschnitte × 50 Durchläufe ×
  10 Aufgaben (35.500 Aufgaben) auf Duplikate, Antworttypen und Grenzen.
  `tools/check_credits.gd` baut den Credits-Screen, liest alle Lizenzdateien
  und öffnet/schließt das Overlay über den Elternbereich-Button.
  `tools/check_save.gd` prüft PIN-Hashing/Migration/Sperre und den
  Backup-Fallback; `tools/check_content_packs.gd` validiert, installiert,
  ersetzt und entfernt Content-Pakete inkl. Loader-Einbindung;
  `tools/check_scenes.gd` instanziiert alle Hauptszenen;
  `tools/check_fuehrerschein.gd` prüft Metadaten gegen die Lesson-JSONs,
  Fortschritt, Prüfung, Zertifikat, Modul-/Prüfungs-Launches und die Pfad-UI;
  `tools/check_lesson_ui.gd` prüft die ausblendbare Kopfzeile und
  `accessibility_name` von Memory-Bildkarten; `tools/check_shaders.gd` lädt
  die drei Wasserfarben-Shader, prüft ihre Materialparameter und den
  `SceneTransition`-Übergang; `tools/check_placement.gd`
  prüft alle 21 `place_parts`-Aufgaben (Felder, Vorbelegung, Drag-Nutzlast,
  Zielfeld-Fokus, Schneemann-Kopf-Erreichbarkeit,
  Antippen, Antwort, Lösungsboard und LessonShell-Anbindung).
  `tools/check_puzzle.gd` prüft die fünf `puzzle`-Arten im LessonShell
  (Zahlenblock, Ziffernblatt, Nachspurfläche, Tierstimmen-Drag), die acht
  neuen Generator-Abschnitte und dass die Aufgabenkarte bei 1280×800 innerhalb
  des Hauptbereichs bleibt (kein Überdecken von Seitenleiste/Ziel-Leiste).
  `tools/run_checks.sh` bündelt alles, die CI nutzt denselben Einstieg.
  `tools/build_content_pack.py --check` prüft ausgelieferte Pakete.
- Szenen-/Pfadcheck über Godot-MCP (`get_project_info`, `run_project`).
- Jeder Schritt wird erst abgeschlossen, wenn das Projekt fehlerfrei startet.
- Export-Presets liegen in `export_presets.cfg`: **Web**, **Android APK**,
  **Android AAB** (Package `org.fill.learning`). `assets/tts/*` wird nicht in die
  PCK gepackt; die Web-TTS-Dateien werden separat über `tools/build_web.sh`
  bereitgestellt, Android nutzt System-TTS.
- F-Droid: unsigniertes Preset `Android F-Droid` exportiert
  `build/android/fill-unsigned.apk` (keine GPL-Dateien, System-TTS); F-Droid
  signiert selbst. Build-Skripte/Metadaten unter `fdroid/`.
- Mini-Games: Countdown/Pause (Esc/P, `get_tree().paused`), Medaillen,
  Sammel-Zitronen (Flight), Sterne/Perfekt/Feder (Jump), Combo/Fieber/goldene
  Zitrone (Catcher) in Headless-Tests und 1280×720-Screenshots geprüft.
- Getestete Abläufe: Save/Backup, PIN-Setup/-Dialog/Reset, Menü-Navigation,
  Eltern-Toggle/Reset, alle Fächer-/Klassen-Lehrpfade, 10-Aufgaben-Flow inkl.
  Erfolg/Misserfolg, Feedback, Münzvergabe, Fill-Flight-Score/Highscore/Gate,
  FillCode-Lösungsdurchlauf, Minigame-Hub-Sperre, Lemon-Jump-Sprung/Highscore,
  Fill-Catcher-Fangen/Leben/Timer, Vorschul-Bilder-Rechnen und Mengen-Drag
  (Hinzufügen/Leeren/Prüfen), FillCode-Stufen 1–5 inkl. Sammeln, Debug,
  Schleifen und Vorlese-/Tipp-Buttons. Aufgaben-Generator: alle Formulare,
  JSON-Speichern/-Laden, Einzel-Löschen, Mathe-/Code-Einbindung und
  Aktivieren/Deaktivieren headless geprüft.
- Szenenwechsel `MainMenu → MathRunner → MainMenu → FillFlight → MainMenu`
  per Integrationstest geprüft; Web-Build (268 MB) und Android-Debug-APK
  (41 MB, signiert) erfolgreich erzeugt (`build/web/`,
  `build/android/fill-debug.apk`). Der Web-Build wurde über einen lokalen
  HTTP-Server mit 200/`index.html` und TTS-Einbindung geprüft; der APK-Start auf
  einem Gerät wurde nicht geprüft (adb nicht erreichbar/kein Gerät). Piper-WASM
  wurde zuvor im Browser (Firefox ohne
  Web-Speech-Stimmen) synthetisiert und abgespielt; das Android-AAB-Preset ist
  fertig, die Release-Signatur erfolgt mit dem Keystore des Betreibers.

## 10. Fahrplan-Status

| Schritt | Inhalt | Status |
|---|---|---|
| 1 | Struktur, Doku, Autoloads, Speichersystem | ✅ |
| 2 | UI-Framework, 2x2-Menü, ComingSoon, PIN | ✅ |
| 3 | Elternbereich, dynamische Tabs, Reset | ✅ |
| 4 | Lesson Runner, Eingabemodi, Progress, Belohnung | ✅ |
| 5 | Fill Flight, Export-Presets, Endprüfung | ✅ |
| 6 | FillCode, FillEnglish, Lemon Jump, Fill Catcher, Minigame-Hub | ✅ |
| 7 | `place_parts`: Bildpuzzle-Boards, Sach-Abschnitte K0–K4, Assets, Test | ✅ |
| 8 | `puzzle`: Zahlenhäuser, fehlende Zahlen, Uhrzeit lesen, Zahlen schreiben, Geräusch zu Bild | ✅ |
