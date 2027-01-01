# ARCHITECTURE – Fill

Technische Referenz: Aufbau, Autoloads, Datenformate, Aufgabentypen,
Speicherstand, Wimmelwelt, Mini-Spiele, Content-Pakete und Tests. Für den
Projektstand und offene Punkte siehe [`HANDOFF.md`](HANDOFF.md).

**Engine:** Godot 4.7.2 (GDScript, voll typisiert), GL Compatibility,
Querformat, Basisauflösung 1280×720, `window/stretch/mode="canvas_items"`,
`aspect="expand"`. Einstieg: `main.tscn` → `HomeView`.

## 1. Grundregeln

- Pfade relativ zu `res://`; jede Szene hat ein gleichnamiges Skript daneben.
- Speichern/Laden nur über `SaveManager`, Münzen nur über `CoinManager`,
  Vorlesen nur über `TTSManager`, Töne über `SFXManager`/`MusicManager`,
  Fächer nur über `SubjectRegistry`, Fortschritt/Lernzeit über
  `AnalyticsManager`, Szenenwechsel über `SceneTransition`.
- UI-Texte deutsch und kindgerecht; Touch-Ziele mindestens 56 px,
  Hauptaktionen mindestens 60 px.
- Keine Netzwerkzugriffe; Links öffnen nur aus dem Elternbereich den Browser.

## 2. Ordnerstruktur

```text
res://
├── project.godot, export_presets.cfg   Autoloads, Version, Exporte (Web, Android APK/AAB/F-Droid)
├── main.tscn                           Einstieg (HomeView)
├── assets/
│   ├── mascot/                         elf Fill-Posen (256 px, HD 512 px unter hd/), Originale unter source/
│   ├── ui/                             Icons, Fächer-Icons (home/icons/animated/), Bildbibliothek
│   │                                   (animals/, pictures/<kategorie>/), place/<thema>/, stickers/,
│   │                                   stickerbook/, minigames/sprites/, code/drawn/, fuehrerschein/
│   ├── wimmel/                         scenes/ (Laufzeit), thumbs/ (Karten), source/ (Originale)
│   ├── audio/, shaders/, fonts/        Töne und Musik; Papier-/Glanz-/Sticker-Shader; NotoSans (OFL)
│   ├── scan/                           eingescannte Zeichnungen (Quelle, .gdignore)
│   └── tts/                            Piper (Linux) und Web-TTS; nicht in der PCK
├── data/
│   ├── lessons/<fach>_k<stufe>.json    24 Lesson-Dateien
│   ├── picture_index.json, task_types.json, animal_sounds.json, stickers.json
│   ├── fuehrerscheine/{medien,code}.json
│   ├── wimmel/catalog.json, wimmel/scenes/*.json
│   └── content_packs/                  Paket-Specs für Content-Releases
├── creator/                            eigenständiger HTML-Aufgaben-Editor
├── src/
│   ├── autoload/                       Autoloads; save/ (SaveStore, PinService, ProfileStore,
│   │                                   DailyStatsStore), storage/ (JsonFileStore)
│   ├── core_ui/                        HomeView + home/, LessonShell + lesson/ (+ handlers/),
│   │                                   stickerbook/, Führerschein, Hubs, Eingabe-Controls
│   ├── domain/tasks/                   TaskTypeConfig, TaskDefaults, TaskValidator, TaskAnswerCalculator
│   ├── data/                           AvatarCatalog, AvatarComposer
│   ├── subjects/                       fill_math, fill_deutsch, fill_english, fill_code,
│   │                                   fill_sachunterricht, fill_medienkompetenz
│   ├── minigames/                      fill_flight, lemon_jump, fill_catcher, shared, wimmel
│   └── parent_zone/                    Dashboard, PIN, Generator (+ task_generator/), Report,
│                                       Content-Pakete, Paket-Editor, Wimmel-Werkstatt
├── tools/                              Prüfungen, Generatoren, Build-/Release-Skripte
├── store/, docs/                       Store-Grafiken, Screenshots, GitHub Pages
└── fdroid/, .github/workflows/         F-Droid-Metadaten/Build, CI und Content-Release
```

`alt/` ist ein lokaler, gitignorierter Ablageordner (`.gdignore`, Exportfilter
`alt/*`) und gehört nicht zum Projekt.

## 3. Autoloads (Reihenfolge in `project.godot`)

| # | Autoload | Aufgabe |
|---|---|---|
| 1 | `SaveManager` | Speicherstand (atomar), PIN, Einstellungen, Kinderprofile; lädt zuerst |
| 2 | `CoinManager` | Münzstand (max. 9999), `add_coins`, `spend_coins`, `can_afford` |
| 3 | `TaskLibrary` | eigene Sammlungen unter `user://generated_lessons/` |
| 4 | `ContentPacks` | Offline-Pakete unter `user://content_packs/` |
| 5 | `SubjectRegistry` | sechs Fächer, Klassenstufen, Runner-Szenen |
| 6 | `AnalyticsManager` | Antworten, Abschnitte, Lernzeit pro Fach/Klasse, FillCode-Konzepte |
| 7 | `SFXManager` | prozedurale Töne, eigene Dateien, Tierstimmen, Code-Töne |
| 8 | `MusicManager` | Lern-Loop und drei Mini-Spiel-Loops, `play_track()` |
| 9 | `AnimalSounds` | Tierstimmen-/Geräusch-Manifest, Labels, Bilder |
| 10 | `TTSManager` | System-TTS, Browser-TTS, Piper (Linux/Web) |
| 11 | `LayoutManager` | Fenstergröße, adaptive Ränder, Safe Area |
| 12 | `ReviewManager` | Wiederholungs-Queue (1/3/7/14/30 Tage) |
| 13 | `RewardManager` | Sticker, Wochenauftrag, Wochen-Trophäe, Code-Sterne-Sticker |
| 14 | `FuehrerscheinManager` | Medien-/Code-Führerschein, Prüfungen, Zertifikate |
| 15 | `BreakReminder` | Pausen-Banner nach Elterneinstellung |
| 16 | `SceneTransition` | Szenenwechsel mit Wasserfarben-Wipe (`run_wipe()`) |
| 17 | `LessonLaunchManager` | Katalog eigener Lektionen, Direktstart per `section_id` |
| 18 | `WeeklyPlanManager` | adaptiver 7-Tage-Plan |
| 19 | `WimmelStore` | lokaler Bildspeicher der Wimmel-Werkstatt (`user://wimmel/`) |

### SaveManager

Dateien: `user://save_data.json`, `.tmp`, `save_data.bak`. Schreiben: JSON →
`.tmp` → Parse-Prüfung → altes Save nach `.bak` → `rename`. Schlägt das
Umbenennen fehl, wird das Backup zurückgeholt und `save_data()` liefert
`false`. Laden: `save_data.json` → `.bak` → `.tmp` → Defaults; geladene Daten
werden rekursiv mit `_build_defaults()` zusammengeführt. `FILL_SAVE_DIR` lenkt
den Speicherort für Tests um.

Signale: `data_loaded`, `data_saved`, `data_reset`, `child_switched`,
`children_changed`.

```gdscript
SaveManager.get_root(key, default) / set_root(key, value, save_now := false)
SaveManager.request_save() / save_data() -> bool / load_data() / reset_data()
SaveManager.get_section_index(subject_id, grade) / advance_section(subject_id, grade)
SaveManager.is_pin_set() / set_pin(pin) / verify_pin(pin) / register_pin_failure()
SaveManager.get_highscore(game_id) / submit_highscore(game_id, score)
SaveManager.add_child_profile(name, avatar, grade) / switch_child(id) / remove_child_profile(id)
SaveManager.get_code_stars(...) / record_code_level(...) / claim_code_bonus(...)
```

### SubjectRegistry

| ID | Klassen | Eingabe |
|---|---|---|
| `fill_math` | 0–4 | Numpad (generativ) |
| `fill_deutsch` | 0–4 | Tastatur/Choice |
| `fill_english` | 1–4 | Choice |
| `fill_code` | 0–4 | Code |
| `fill_sachunterricht` | 0–4 | Choice |
| `fill_medienkompetenz` | 0–4 | Choice |

Config-Felder: `id`, `display_name`, `tagline`, `color`, `scene`, `active`,
`order`, `grades`, `input_mode`. Ein neues Fach entsteht über
`register_subject({...})`; Kacheln und Analytics-Tabs folgen automatisch.
Fächer-Icons: `FillTheme.SUBJECT_STYLES` → `FillTheme.subject_icon()` /
`subject_illustration()` (Dateien unter `assets/ui/home/icons/animated/`).
Inaktive Fächer öffnen `ComingSoonView`.

### TTSManager

`speak(text, language := "de")`, `speak_sequence(parts)`, `stop()`,
`is_speaking()`; Signale `speak_started`, `speak_finished`,
`speak_unavailable(reason)`.

- Android/Windows/macOS: `DisplayServer.tts_*`; Linux: `spd-say` oder Piper
  (`tools/fetch_piper.sh`). Web: Browser-Stimme, im Piper-Build zusätzlich
  Piper-WASM (Thorsten de, Cori en); `FILL_NO_PIPER=1 tools/build_web.sh`
  baut permissiv.
- Ohne Stimme zeigen LessonShell und CodeRunner „Vorlesen nicht verfügbar“.
- Einstellungen: `tts_enabled`, `tts_autoplay` (Standard aus),
  `neural_voice_enabled`, `tts_volume`.

### SFXManager und MusicManager

- `SFXManager.play(name)` (prozedural oder `res://assets/audio/<name>.ogg`),
  `play_animal(id)` und Audio-Aufgaben über `settings.media_volume`,
  `play_code(name)` für die 18 `code_*`-Töne.
- `MusicManager` spielt `assets/audio/music/fill_study_loop.ogg` und
  `minigame_{flight,jump,catcher}_loop.ogg`; `play_track("study"|"flight"|
  "jump"|"catcher")`, Lautstärke `settings.music_volume` (Standard 0,2),
  `BASE_GAIN_DB = -9.0`. Headless wird geladen, aber nicht abgespielt.

### Weitere Autoload-APIs

```gdscript
ContentPacks.install_from_path(path) / validate_payload(payload) / remove_pack(id)
ContentPacks.get_sections(subject_id, grade) / merge_sections(base, subject_id, grade)
ContentPacks.build_pack_from_section(subject, grade, section, title, author) / save_pack_to(payload, path)
LessonLaunchManager.get_catalog() / start_lesson(entry) / consume_launch(subject_id, grade) / load_tasks(launch)
AnalyticsManager.record_answer(subject_id, correct, grade) / start_session(...) / record_code_task(...)

ReviewManager.get_pending_entries(only_due, max_count) / get_weakest_entries(...)
WeeklyPlanManager.build_weekly_plan(day_count := 7) / get_code_focus()
RewardManager.get_sticker_progress() / mark_sticker_seen(id) / weekly_trophy_art(...)
```

- `LessonLaunchManager` vereinigt `TaskLibrary` (Quelle `parent`) und
  `ContentPacks` (Quelle `creator`); `start_lesson` setzt einen
  `mode: "custom"`-Launch, der normale Abschnittsfortschritt bleibt unberührt.
- `WeeklyPlanManager` verteilt offene Wiederholungen und nächste Abschnitte
  nach `daily_learning_minutes` (höchstens zwei neue Abschnitte pro Tag).
- `RewardManager`: 29 Fach-Sticker, 5 Klassen-Medaillen, 6 Meister-Sticker,
  4 Code-Sterne-Sticker (44 gesamt, `data/stickers.json`); Wochenauftrag
  3 Abschnitte → Wochen-Trophäe (zwei Zeichnungen, je nach Wochennummer).

## 4. Speicherschema (Auszug)

```json
{
  "save_version": 1,
  "coins": 0,
  "selected_grade": 0,
  "completed_sections": 0,
  "daily_learning_minutes": 15,
  "children": [{"id": "child_1", "name": "Lena", "avatar": "avatar_001", "grade": 2}],
  "active_child_id": "child_1",
  "child_snapshots": {},
  "daily_stats": {"date": "2027-01-01", "questions": 0, "correct": 0, "sections": 0, "time_seconds": 0},
  "daily_history": {},
  "section_progress": {"fill_deutsch": {"0": 0, "1": 0}},
  "parent_settings": {
    "pin_hash": "", "pin_salt": "", "pin_iterations": 50000, "pin_version": 2,
    "pin_failed_attempts": 0, "pin_lock_until": 0, "pin_setup_completed": false,
    "minigames_enabled": true, "task_generator_enabled": false
  },
  "grade_analytics": {},
  "subject_analytics": {},
  "highscores": {"fill_flight": 0, "lemon_jump": 0, "fill_catcher": 0},
  "review_queue": {}, "review_history": {},
  "stickers": {}, "weekly_quest": {}, "weekly_stats": {},
  "certificates": {}, "fuehrerscheine": {},
  "settings": {
    "tts_enabled": true, "tts_autoplay": false, "reduced_motion": false,
    "break_reminder_minutes": 0, "neural_voice_enabled": false,
    "sfx_volume": 0.2, "tts_volume": 1.0, "media_volume": 1.0, "music_volume": 0.2
  }
}
```

- JSON-Zahlen kommen als `float` zurück → immer `int()`/`float()` casten.
- `section_progress[subject][grade]` ist der Abschnittsindex; Runner wrappen
  ihn über die Abschnittsanzahl.
- Neue Felder zuerst in `SaveManager._build_defaults()` anlegen; der Merge
  ergänzt bestehende Spielstände.
- Bis zu vier Kinder (`CHILD_LIMIT`): Top-Level-Felder gehören dem aktiven
  Kind, `child_snapshots[id]` hält die Schlüssel aus `CHILD_SCOPED_KEYS` der
  anderen. Das letzte Kind kann nicht gelöscht werden.
- `daily_history` hält bis zu 90 Tage; `grade_analytics` Aufgaben, Treffer,
  Zeit und Abschnitte pro Fach und Klasse (FillCode zusätzlich `concepts`).
- PIN: PBKDF2-HMAC-SHA256 mit Salt, Sperre nach 5 Fehlversuchen (30 s bis
  5 min). Eine Kindersicherung, kein Schutz gegen Gerätezugriff.

## 5. Oberfläche

- `FillTheme` liefert Theme, Palette, Schriften (NotoSans Regular/Bold),
  Button-Skins und `apply_icon_filter()` (lineare Filterung mit Mipmaps für
  Zeichnungen; Pixelart bleibt Nearest).
- **Hauptmenü „Mein Heft“** (`HomeView.tscn`): `HubDecor` als Karopapier,
  `home/HomeNotebook` (Falz, Spirale), `home/HomeGardenPhoto` (Gartenzeichnung
  als eingeklebtes Foto), `home/HomeCard` (Karteikarten, Zettel, Haftnotiz).
  `HomeSignOverlay` legt Icons und Klickflächen über die Karten,
  `HomeNameTag` zeigt Fachname und Fortschritt, die Karte des nächsten Fachs
  leuchtet (`HomeCard.highlighted`). Die Icon-Animationen laufen nacheinander
  und respektieren `reduced_motion`. Das klassische Fächer-Grid `MainMenu`
  dient den Tests.
- **Heft-Look** in GradeSelector, LessonShell (`GameCard.dress_card`),
  MyLessonsView (`LessonPaper`), MinigameHub (Polaroids `HubDecor.Photo`),
  Führerschein (`FuehrerscheinPath`, `JourneyDecor`, `CertificateEmblem`),
  `CertificateView` und Stickerbuch (`stickerbook/StickerbookDecor`,
  `PaperDraw`, `StickerbookArt`).
- `PaperEffects` erzeugt Shader-Materialien (bei `reduced_motion` statisch);
  `TouchScrollContainer` scrollt auch über Buttons/Karten (Deadzone 12 px).
- Overlays (`MainMenu._open_overlay`) liegen mit `z_index = 100` oben und
  melden `back_requested`/`cancelled`.
- **Layout-Regel:** Aufgabenkarten leiten ihre Höhe nie aus Größen ab, die sie
  selbst beeinflussen; verfügbare Höhe immer aus Shell/Viewport minus feste
  Offsets, Karte auf `min(Inhalt, verfügbar)` begrenzen (`check_puzzle.gd`,
  `check_task_layout.gd`).
- **Skalierung:** `LayoutManager` öffnet das Desktop-Fenster mit 90 % des
  Bildschirms (mindestens 960×540), Ränder 18–56 px; auf Mobilgeräten kommen
  die Safe-Area-Insets auf Container mit `metadata/responsive_margins`.

## 6. Lektionen und Aufgabentypen

### 6.1 Ablauf

1. `LessonControllerBase._start_session()` lädt 10 Aufgaben über
   `_build_tasks()`. Bei Pools über 10 wählt `LessonLoader` typbewusst
   (höchstens fünf gleiche Typen), mischt Aufgaben (außer
   `section.ordered: true`) und Choice-Optionen (außer `shuffle: false`).
2. `LessonShell.set_task()` wählt über `LessonTaskRegistry` den Handler aus
   `src/core_ui/lesson/handlers/`.
3. Antwortvergleich (`LessonAnswerCheck`): getrimmt, ohne Groß-/Kleinschreibung
   (außer `case_sensitive: true`), `ß` = `ss`, Zahlen numerisch. Bei Auswahl-,
   Zieh- und Fehler-finden-Aufgaben exakt, wenn die Lösung wörtlich unter den
   Optionen steht.
4. Nach einer falschen Antwort: „Neuer Versuch“, „Richtige Lösung anzeigen“
   oder „Weiter“; falsche Aufgaben gehen in die Wiederholungs-Queue.
5. Nach Aufgabe 10: ab 6/10 richtig zählt der Abschnitt, eine Münze; sonst
   „Nochmal versuchen“. Abbruch setzt die Runde zurück.

### 6.2 Lesson-JSON (`data/lessons/<fach>_k<stufe>.json`)

```json
{
  "subject": "fill_deutsch",
  "grade": 1,
  "language": "de",
  "sections": [{
    "id": "de_k1_s01",
    "title": "Wörter mit A",
    "type": "dictation",
    "tasks": [
      {"id": "de_k1_s01_t01", "type": "dictation", "prompt": "Schreibe das Wort, das Fill vorliest.",
       "spoken": "Affe", "context": "Der Affe klettert auf den Baum.", "answer": "Affe"},
      {"id": "de_k1_s01_t02", "type": "choice", "prompt": "Drücke auf die Ente.", "answer": "Ente",
       "choices": [{"value": "Ente", "label": "Ente", "image": "res://assets/ui/animals/ente.png"}]}
    ]
  }]
}
```

Abschnitte enthalten mindestens 10 Aufgaben. `choices` sind Strings oder
Objekte `{value, label, image, color, hide_label}`.

**Gemeinsame optionale Felder:** `prompt_image`, `passage` (scrollbarer
Lesetext), `spoken`, `context` (Diktat: Kontext + Wort), `speech_prompt`,
`prompt_language`, `spoken_language`, `choice_language`, `passage_language`,
`case_sensitive` (auch am Abschnitt), `keyboard_layout: "en"`, `max_length`,
`hint`, `explanation` („Warum?“), `scratchpad` (Notizblatt), `audio_path`,
`animal` (Tierstimme aus `data/animal_sounds.json`, Vorrang vor `audio_path`).

### 6.3 Aufgabentypen

| Typ | Kernfelder / Antwort |
|---|---|
| `choice`, `teach_fill`, `learn_quiz` | `choices`; `learn_quiz` mit Merksätzen im „Wissen“-Popup |
| `dictation`, `keyboard` | Voll-Tastatur (QWERTZ, ⇧), `spoken`, `context` |
| `numpad`, `visual_numpad` | Ziffernblock; Icon-Gruppen (`right: 0`, `operator: ""` = Zählen) |
| `visual_choice` | Icon-Gruppen + Zahlen-/Text-Buttons |
| `color_choice` | Farbfelder, Antwort direkt beim Antippen |
| `drag`, `drag_count`, `order` | Snap-in; Anzahl; Kacheln in Slots (`tiles`, `joiner`, max. 6) |
| `audio` | Ton/Tierstimme + Auswahl |
| `match_pairs`, `memory` | `pairs`, Antwort `links:rechts\|…` |
| `sort_bins` | `bins`, `tiles`, Antwort `bin:wert,wert\|…` |
| `size_tap` | Größen-Tipp (groß/klein/dick/dünn) |
| `scene_tap` | `items` oder `scene_image` + `hotspots` (720×400-Bühne) |
| `story` | `cards` + `questions` |
| `spot_error` | `tokens`, `wrong_index`, `fix_choices`, Antwort `index:fix` |
| `experiment`, `scenario`, `source_check` | mehrschrittige Sachaufgaben, Schritte mit „Weiter“ |
| `number_line` | `min/max/target/tolerance`, Live-Anzeige „Aktuelle Zahl“ |
| `balance`, `bar_model` | `left/weights`; `parts/total/unknown` |
| `clock_set` | `hour` 0–23, `minute` (5er), Antwort `HH:MM` |
| `money_pay` | `price_cents`, `coins`, `show_paid_total` |
| `trace`, `tap_rhythm` | `glyph/waypoints`; `taps` |
| `place_parts` | `pieces`, `slots` (`rect` normiert 0–1), `prefilled`, `board_image`, `show_ghosts`; Antwort `slot:wert\|…`; Teile mit gleichem `value` tauschbar |
| `puzzle` | `puzzle_kind`: `number_house`, `missing_number`, `clock_read`, `number_trace`, `sound_picture` |
| `code` | FillCode-Level (siehe 6.5) |
| `wimmel` | Wimmel-Szene (siehe 7) |

Die Typdefinitionen (Label, Felder, Defaults) stehen in
`src/domain/tasks/TaskTypeConfig.gd`; `tools/export_task_types.gd` schreibt
`data/task_types.json`, `tools/generate_creator_task_types.py` daraus
`creator/task_types.js`. Neue Typen: [`docs/ADDING_TASK_TYPES.md`](docs/ADDING_TASK_TYPES.md).

### 6.4 Inhalte

| Fach | Aufgaben | Abschnitte | Schwerpunkte |
|---|---|---|---|
| Deutsch | 712 | 58 | Anlaute, Silben, Reime, Diktate, Wortarten, Rechtschreibung, Fälle, Lesen |
| Englisch | 483 | 40 | Hören mit Bildern (K1/K2), Lesen, Schreiben, Phonics, Story |
| Code | 458 | 39 | Sequenz, Drehen, Schleifen, Fehlersuche, Muster, Zaubersprüche, Bedingungen, Winter |
| Sachunterricht | 349 | 34 | Natur, Körper, Technik, Wetter, Karten, fünf `place_parts`-Puzzles |
| Medien | 260 | 26 | Medienarten, Werbung, Privatsphäre, Quellen, Netiquette, Algorithmen und KI |

Gesamt: **2.262 Aufgaben in 197 Abschnitten**.

Mathe ist generativ: `MathGenerator.CURRICULUM` hat 71 Themenabschnitte
(K0–K4), je 10 Aufgaben; Schwierigkeit passt sich an (`difficulty` 0,8–1,15).
Schriftliche Aufgaben setzen `scratchpad: true`. `tools/check_math.gd` prüft
71 × 50 Durchläufe, also 35.500 Aufgaben.

`data/picture_index.json` beschreibt alle 159 Bilder (`id`, `path`,
`category`, `de`, `article`, `plural`, `syllables`, `anlaut`, `en`). Die
Laufzeit liest den Index nicht; Validator und Creator (`creator/images.js`,
`tools/generate_creator_images.py`) nutzen ihn.

### 6.5 FillCode

- `CodeRunner` verbindet `CodeSimulator` (reine Regeln, Löser, Ereignisliste),
  `CodeBoard`/`CodeBoardArt` (gezeichnetes Spielfeld, Fill als Figur),
  `CodeProgramBar` (Felder, Einfügemarke), `CodeBlock` (Papierkärtchen) und
  `CodeStyle` (Zettel, Knöpfe, Klebeband).
- Aufgabenfelder: `start`, `goal`, `facing`, `walls`, `max_commands`,
  `level`, `mode` (`move`, `collect`, `debug`, `loop`, `parsons`, `predict`,
  `trace_path`, `modify`), `collectibles` (Zitronen), `initial_commands`,
  `controls` (`turn`|`absolute`), `loops`, `par`, `solution`,
  `function_limit`, `function`, `solution_function`; Abschnitt: `story`,
  `story_done`, `world: winter`, `wait`.
- Befehle: `{"kind":"forward|left|right"}`, `{"kind":"go","dir":"east"}`,
  `{"kind":"call"}`, `{"kind":"repeat","times":2–5,"body":[…]}` (zählt selbst
  nicht gegen `max_commands`), Bedingungen `until_goal` und `if`
  (`cond`: `path_ahead|bush_ahead|water_ahead|lemon_ahead`), mehrere Gärten
  über `starts`.
- Winter-Welt: `keys`/`doors`, `switches`/`bridges`, Eisfuchs `fox_path`,
  Block `wait`.
- Ablauf: bis zu 3 Versuche (Prüfungen 1), Hilfe-Leiter in drei Stufen,
  Sterne über `par`, Analytics zählt nur den ersten Versuch.
  `CodeTutorial` führt jedes Konzept einmal pro Kind vor; `CodeLevelMap` zeigt
  10 Level je Abschnitt, 10 perfekte Level geben über `CodeBonusView`
  +3 Münzen; `CodeLevelEditor` speichert bis zu 12 eigene Level pro Kind;
  `CodeConcepts` liefert die Ampel für den Elternbericht.
- Inhalte erzeugen: `tools/generate_code_content.py`,
  `tools/generate_code_specials.py`, `tools/code_winter.py`; Python-Spiegel der
  Regeln: `tools/code_model.py` (Vergleich in `check_code_simulator.gd`).

### 6.6 Führerschein

`data/fuehrerscheine/{medien,code}.json` verweisen nur auf bestehende
Abschnitts-IDs. Ein Modul gilt als geschafft, wenn sein Abschnitt einen Sticker
hat oder der Abschnittsfortschritt darüber liegt. Prüfung: 10 gemischte
Aufgaben, Grenze `pass_ratio` (Standard 0,6). Zertifikate liegen im Save unter
`certificates`, Prüfungen unter `fuehrerscheine`.

### 6.7 Eigene Aufgaben

- **Aufgaben-Generator** (`TaskGenerator` + `task_generator/`): Sammlungen
  unter `user://generated_lessons/<fach>/k<stufe>/<id>.json` (gleiches Schema,
  ein Abschnitt), aktiv über `parent_settings.task_generator_enabled`.
  Live-Vorschau, „Testen“ in der echten LessonShell (`TaskPreviewOverlay`),
  Export als Content-Paket. `place_parts` ist für neue Aufgaben ausgeblendet,
  bestehende bleiben bearbeitbar; `puzzle` heißt dort „Zahlenhaus“.
  `FILL_LESSONS_DIR` lenkt den Ordner für Tests um.
- **HTML-Creator** (`creator/index.html`): alle Typen, Export als
  `.fillpack.json`, ohne Installation und Netzwerk.

## 7. Wimmelwelt (`src/minigames/wimmel/`)

| Datei | Aufgabe |
|---|---|
| `WimmelWorld` | Szenenauswahl (Polaroids), Fundbuch, „Coming soon“-Karten |
| `WimmelGame` | Suche, Hörsuche, Wissenskarten mit TTS, Sterne, Münzen |
| `WimmelCanvas` | Pan/Zoom, Hotspots, Hinweise, Tastatur, Einfärben |
| `WimmelSchema` | Normalisierung und Validierung |
| `WimmelCatalog` | `get_scenes()` (spielbar), `get_coming_soon()` |
| `WimmelProgress` | Fortschritt und Fundbuch pro Kind |
| `WimmelPack` | `.fillwimmel`-Export/Import (ZIP mit `manifest.json` + `scene.png`) |
| `WimmelViewMath` | Koordinaten und Zoom |

- `data/wimmel/catalog.json`: spielbare Einträge mit `id`, `path`,
  `thumbnail`; Einträge mit `"coming_soon": true` tragen nur `id`, `title`,
  `grade` und erscheinen als Karte ohne Bild hinter den spielbaren.
- Szenen (`data/wimmel/scenes/<id>.json`, `type: "wimmel"`): `title`,
  `grade`, `scene_image`, optional `scene_image_color`, `image_size`,
  `items[]` (`id`, `label`, `hitbox` normiert, `fact`, `fact_more`,
  `wrong_hint`, `sound`), `missions[]` (`targets`, `prompt`, `hint`,
  `mode: "listen"` für die Hörsuche), `rewards`, `meta`.
- Spielbar: `zitronengarten` (Vorschule, 17 Ziele, 4 Aufträge, mit
  ausgemalter Fassung) und `medien` (Klasse 3, 16 Ziele, 4 Aufträge).
- **Einfärben:** Hat die Szene `scene_image_color` (gleiche Größe), blendet
  `WimmelCanvas` für jedes gefundene Objekt dessen Bereich weich aus dem
  Farbbild ein (Funde aus dem Fundbuch sofort, neue animiert); sind alle
  gefunden, färbt sich das ganze Bild. Kleinere, noch nicht gefundene Objekte
  innerhalb eines eingefärbten Bereichs bleiben grau. Die Animation läuft
  über die eigene Spieluhr `_clock_msec` (Summe der Frame-Deltas).
- Neue Szene aus einem Scan: `tools/prepare_wimmel_drawing.py <szene>
  [--color <scan>]`, Hitboxen in der JSON pflegen, `tools/validate_wimmel.py`.
- Die Wimmel-Werkstatt (`WimmelEditorView`, `WimmelEditorCanvas`) speichert
  eigene Bilder über `WimmelStore` lokal.

## 8. Mini-Spiele (`src/minigames/`)

- Start und „Nochmal“ kosten je eine Münze (`CoinManager.spend_coins(1)`);
  der Eltern-Schalter sperrt. Die Wimmelwelt ist kostenlos.
- `MinigameCabinet` stellt das Spiel als SubViewport dar und passt die Größe
  ans Format an (16:9 = 1280×720, bis 1680×720 bzw. 1280×960).
- Gemeinsam (`shared/`): `game_fx` (Partikel, Shake, Countdown, Pause,
  Medaillen), `game_card` (Start-/Ergebnis-/Pausenzettel), `game_how_to`
  („So geht's“), `paper_sky` (Karopapier mit Tageszeit, Shader
  `game_paper`), `paper_ground`, `minigame_art`, `game_kit`, `heart_art`,
  `medal_art`, `flight_decor`.
- **Fill Flight:** Tippen = Hüpfen, Röhren und Bienen, Sammel-Zitronen;
  handgezeichnete Jetpack-Abgase hinter Fill. Medaillen 5/15/30.
- **Lemon Jump:** automatisches Springen, Plattformen statisch/bewegt/
  zerbrechlich/Trampolin mit garantiert erreichbaren Abständen
  (96–132 px Höhe), Sterne, Bonuszitrone, Neigungssensor. Medaillen
  80/200/400.
- **Fill Catcher:** Zitrone +1, Stern +2, Münze +3, goldene Zitrone +5 und
  Leben, Zeituhr +2 s, seltene Uhr +10 s, Bombe −1 Leben; Combo bis ×5,
  Fieber ab Serie 12. 30 s oder 3 Leben. Medaillen 30/70/120.
- Highscores unter `highscores.<spiel>`; Audio über `MusicManager` und
  `assets/audio/minigames/mg_*.ogg`.

## 9. Content-Pakete

Format `fill.contentpack`, Version 1; Ablage
`user://content_packs/<pack_id>/pack.json` (Backup `pack.json.bak`). Gleiche
Abschnitts-ID ersetzt den Basisabschnitt, neue IDs werden angehängt.
`LessonLoader`, `CodeLessonLoader`, `SubjectRegistry` (Mathe) und
`ReviewManager` binden die Abschnitte ein; `ContentPacks.changed` leert die
Caches. Grenzen: 2 MB, 100 Abschnitte, 50 Aufgaben pro Abschnitt, höchstens
5000 Aufgaben insgesamt; erlaubte Typen in `ContentPacks.SUPPORTED_TASK_TYPES`.
Bauen, prüfen, veröffentlichen: [`CONTENT_UPDATES.md`](CONTENT_UPDATES.md).

## 10. Tests und Qualitätssicherung

`GODOT_BIN=… tools/run_checks.sh` führt alle Prüfungen aus; die CI
(`.github/workflows/ci.yml`) nutzt denselben Einstieg. Jeder Godot-Test läuft
mit eigenem `FILL_SAVE_DIR`.

| Bereich | Prüfungen |
|---|---|
| Inhalte | `validate_lessons.py`, `validate_wimmel.py`, `check_animal_sounds.py`, `check_code_conditions.py`, `check_avatars.py`, `check_brands.py` |
| Doku/Repo | `check_docs_sync.py`, `check_repo_hygiene.py`, `check_internal_contract.py` |
| Generatoren | `generate_creator_task_types.py --check`, `generate_creator_images.py --check`, `generate_code_specials.py --check`, `generate_avatar_data.py --check`, `export_task_types.gd -- --check` |
| Golden Master | `check_task_domain.gd`, `check_lesson_logic.gd`, `check_save_roundtrip.gd` (Snapshots in `tools/fixtures/`, neu schreiben mit `-- --write-golden`) |
| Speicher | `check_save.gd`, `check_multichild.gd` |
| Pakete/Lektionen | `check_content_packs.gd`, `check_my_lessons.gd`, `check_lesson_launch.gd`, `check_lesson_launch_code.gd`, `check_task_preview.gd` |
| Wimmelwelt | `check_wimmel.gd`, `check_wimmel_color_reveal.gd` |
| Hauptmenü | `check_home_next.gd`, `check_home_hud.gd`, `check_home_icons.gd`, `check_home_world.gd` |
| Elternbereich | `check_learning_report.gd`, `check_weekly_plan.gd`, `check_parent_scroll.gd`, `check_credits.gd` |
| Szenen/Plattform | `check_scenes.gd`, `check_android_back.gd`, `check_shaders.gd` |
| Mini-Spiele | `test_minigame_cabinet.tscn`, `test_minigame_pause.tscn`, `test_minigame_animations.tscn`, `check_lemon_jump.gd`, `check_fill_flight.gd` |
| Aufgaben-UI | `audit_task_types.gd`, `audit_task_generator.gd`, `check_lesson_ui.gd`, `check_task_layout.gd`, `check_keyboard_layout.gd`, `check_numpad_layout.gd`, `check_puzzle.gd`, `check_placement.gd` und je Typ `check_<typ>.gd` |
| Mathe | `check_math.gd`, `check_place_value.gd` |
| FillCode | `check_code_*.gd` (Simulator, Programmleiste, Versuche, Blöcke, Spielfeld, Klassen, Tippen, Spezialfelder, Hilfe, Tutorial, Level-Karte, Bonus, Editor, Bedingungen, Konzepte) |
| Sticker/Audio | `check_stickers.gd`, `check_sticker_book.gd`, `check_audio.gd` |

Weitere Werkzeuge:

- Screenshots: `tools/_shot_product.gd` (Modi im Dateikopf, braucht Display).
- Store-Grafiken: `tools/generate_store_graphics.py`; Vorstellungsvideo:
  `tools/make_promo_video.sh` + `tools/_promo_video.gd` → `store/video/`.
- Builds: `tools/build_web.sh`, `tools/build_android_release.sh`,
  `tools/package_releases.sh`, `fdroid/prebuild.sh` + `fdroid/build.sh`.
- Export-Presets: **Web**, **Android APK**, **Android AAB**, **Android
  F-Droid** (unsigniert). `assets/tts/*`, Quellordner und `alt/*` sind
  ausgeschlossen; Android enthält keine GPL-Dateien.
