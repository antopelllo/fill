# FEATURES – Fill

Funktions- und Inhaltsinventar der App (Stand 1.0.0). Vor neuen Ideen hier
prüfen, ob es die Funktion schon gibt. Module, Pfade und Speicherschema stehen
in [`ARCHITECTURE.md`](ARCHITECTURE.md).

**Engine:** Godot 4.7 (GDScript), GL Compatibility, Landscape 1280×720,
`canvas_items`-Stretch. **Inhalte:** 2.262 JSON-Aufgaben in 197 Abschnitten,
dazu 35.500 Mathe-Aufgaben aus dem Generator; Bildbibliothek mit 159 Bildern.
Alle Bilder sind Handzeichnungen, eigene Pixelart oder im Code gezeichnet
(CC BY-NC-SA 4.0, siehe [`NOTICE`](NOTICE)).

## 1. Hauptmenü „Mein Heft“

- Aufgeschlagene Heft-Doppelseite auf Karopapier mit Falz, Spiralbindung und
  rotem Heftrand; alles außer den Handzeichnungen zeichnet Godot selbst.
- **Links:** Gartenzeichnung als eingeklebtes Foto (Boot, Leuchtturm, Haus und
  Zitronen reagieren auf Antippen), Fill mit Papier-Sprechblase, Wimmelwelt
  als Haftnotiz mit Lupe.
- **Rechts:** gelber Zettel „Weiter lernen“ (nächste Station des zuletzt
  genutzten Fachs) und sechs Fächer-Karteikarten mit Klebestreifen in
  Fachfarbe, handgezeichnetem Icon, nacheinander laufender Icon-Animation und
  Textmarker-Fortschritt. Medien und Programmieren öffnen ihren Führerschein.
- **Obere Leiste:** Profil, Tagesziel (10 Zitronen, ohne Streak-Druck), Münzen,
  Lektionen, Sticker, Spiele, Wiederholen (fällige Aufgaben) und Eltern.
- Layout in `HomeView.tscn` (`HomeCard`, `HomeGardenPhoto`, `HomeNotebook`)
  per Inspector anpassbar. Reduced Motion stoppt die Animationen.
- **Android-Zurück:** schließt Overlays und führt schrittweise nach Hause;
  erst im Hauptmenü beendet es die App (`quit_on_go_back=false`).
- **Onboarding:** Name, Avatar und Klasse beim ersten Start; später über den
  Profil-Button änderbar. Avatar-Editor mit Live-Vorschau und Presets.

## 2. Fächer

Alle Fächer registriert `SubjectRegistry`; Kacheln, Klassenauswahl und
Analytics-Tabs entstehen daraus automatisch.

### FillMath (`fill_math`, Klassen 0–4)

- Plus, Minus, Mal, Geteilt mit wachsendem Zahlenraum; Sachaufgaben,
  Geometrie (Ecken/Kanten), Uhrzeit (digital/analog, Zeitsprünge), Geld und
  Wechselgeld, Einmaleins-Trainer (`generate_times_table`).
- Vorschule: Bilder-Rechnen mit Icon-Gruppen und Mengen-Drag in eine zählende
  DropZone.
- Zahlen-Puzzles: Zahlenhäuser, fehlende Zahl, Uhrzeit lesen, Zahlen
  nachspuren. Interaktiv: Zahlenstrahl mit Live-Wert, Waage, Streifenmodell,
  Zeiger stellen, Münzen legen (`money_pay`, „Bezahlt“-Summe ab K2
  ausgeblendet).
- Adaptiv: `MathGenerator.difficulty` (0,8–1,15) folgt der Erfolgsquote.
- Zahlen über 20 stehen als Ziffern in Text und Vorlesetext.

### FillDeutsch (`fill_deutsch`, Klassen 0–4)

- `deutsch_k0.json` … `deutsch_k4.json`: Anlaute, Silben, Reime,
  Bild-Wort-Zuordnung, Hörverstehen, Diktate mit Kontextsatz, Satzbausteine,
  Wortarten/Wortfamilien, Rechtschreibung, Leseverstehen, Memory, Silben
  klopfen, Geschichten ordnen, Fehler finden, „Erklär es Fill“.

### FillEnglish (`fill_english`, Klassen 1–4)

- `english_k1.json` … `english_k4.json`: Wortschatz (Animals, Colours,
  Numbers, Family, Clothes …), Phonics, Sight Words, Satzbau, Story Time,
  a/an und Plural, Reading; deutscher Prompt, englische Antwort und
  englische Vorlesestimme.

### FillSach (`fill_sachunterricht`, Klassen 0–4)

- Sinne, Wetter, Tiere/Pflanzen, Körper, Wasser/Luft, Magnete/Strom,
  Verkehr, Kräfte, Karten, Berufe, Recycling, Ernährung, Technik.
- **An die richtige Stelle** (`place_parts`): Bildpuzzles Schneemann (K0),
  Körperteile (K1), Organe (K2), Auto-Teile (K3), Computer (K4) mit
  Schattenbildern, Hervorhebung passender Felder und „Warum?“-Erklärung.
- **Lernkarten-Quiz** (`learn_quiz`): Frage im Zentrum, seitlicher
  „Wissen“-Button mit vorgelesenen Merksätzen.
- Echte Tierstimmen und Geräusche in Hör-Aufgaben.

### FillMedien (`fill_medienkompetenz`, Klassen 0–4)

- Medienarten, Werbung, Bildschirmzeit, Privatsphäre, Passwörter,
  Fotos/Einverständnis, Quellen, Fake News, Netiquette, Urheberrecht,
  Algorithmen, KI/Deepfakes – als Lernkarten-Quiz, Sortieren und
  Erklärfragen, ohne echte Konten, URLs oder personenbezogene Daten.

### FillCode (`fill_code`, Klassen 0–4)

- `code_k0.json` … `code_k4.json` mit Stufe 1–5. Spielfeld im Heft-Look:
  eingeklebtes Buntstift-Blatt (Wiese oder Schnee) mit Büschen, Felsen,
  Teichen, Eis und Limonadenglas; Aufgabe, Programm und Befehle als
  Papierzettel und -kärtchen.
- Vorschule: „Tippe den Weg“ (`tap_path`). Ab Klasse 1: Programmleiste mit
  Einfügemarke, Antippen/Ziehen, „Los!“/„Stopp“, drei Tempi, Einzelschritt ab
  Klasse 3; laufender Befehl leuchtet, fehlerhafter wird rot.
- Konzepte: Sequenz, Drehen, Wiederhole-Block, Fehlersuche, Parsons,
  Vorhersage, Weg nachtippen, Zaubersprüche (Unterprogramm, K4), „Wiederhole
  bis Ziel“ und „Wenn … dann … sonst“ (K4), Winter-Welt mit Schlüssel/Tür,
  Schalter/Brücke, Eisfuchs und Warten-Block, Spezialsteine Wasser/Eis/Sprung.
- Bis zu drei Versuche, Glühbirnen-Hilfe in drei Stufen, Vorführung mit
  gezeichneter Zeigehand, bis zu 3 Sterne pro Level.
- Level-Karte auf Gleisen mit 10 festen Leveln pro Abschnitt; 10 perfekte Level
  geben 3 Münzen, volle Klassen einen Code-Sterne-Sticker.
- **Bau dein Level:** Kinder bauen eigene, lösbare Level.
- Elternbericht „Programmieren genauer“ mit Ampel je Konzept und Export.

## 3. Aufgabentypen

Gemeinsame Typdefinition in `data/task_types.json` (Generator und Creator).

| Typ | Eingabe |
|---|---|
| `numpad`, `visual_numpad` | Ziffernblock, optional mit Icon-Gruppen |
| `choice`, `visual_choice`, `color_choice` | Text-, Bild-, Mengen- oder Farbauswahl |
| `dictation`, `keyboard` | Kinder-Tastatur (QWERTZ, englisch) |
| `drag`, `drag_count` | Drag-and-Drop oder Tap-to-place, Zählmodus |
| `audio` | Ton/Tierstimme anhören, dann auswählen |
| `match_pairs`, `memory`, `sort_bins` | Paare finden, in Körbe sortieren |
| `scene_tap`, `story` | Hotspot antippen, Geschichte ordnen |
| `spot_error`, `teach_fill` | Fehler finden, Begründung wählen |
| `number_line`, `balance`, `bar_model` | Zahlenstrahl, Waage, Streifenmodell |
| `clock_set`, `money_pay` | Zeiger stellen, Münzen legen |
| `trace`, `tap_rhythm` | Nachspuren, Silben klopfen |
| `experiment`, `scenario`, `source_check` | Sach- und Medienaufgaben |
| `learn_quiz` | Merksätze + Quizfrage |
| `place_parts` | Bildteile an die richtige Stelle |
| `puzzle` | Zahlenhaus, fehlende Zahl, Uhrzeit, Nachspuren, Geräusch zu Bild |
| `code` (inkl. `parsons`, `predict`, `trace_path`, `tap_path`) | FillCode |
| `wimmel` | Wimmelbild-Suche in Lektionen |

Antwortvergleich: getrimmt, ohne Groß-/Kleinschreibung, `ß` = `ss`, Zahlen
numerisch. Neue Typen: [`docs/ADDING_TASK_TYPES.md`](docs/ADDING_TASK_TYPES.md).

## 4. Lektionen (Kinder)

- Kopfzeile mit Start-Button, Fach-Pille, Fortschritt x/y und Münzstand;
  zentrale Aufgabenkarte im Heft-Look.
- Fill rechts mit Sprechblase, **Vorlesen**, **Tipp** (Denkanstoß ohne
  Lösung, bei Bedarf automatisch erzeugt) und bei Lernkarten **Wissen**.
- **Notizblatt** (`scratchpad: true`): Kästchenpapier mit Stift und Radierer,
  automatisch bei schriftlichem Rechnen in K3/K4.
- Zählhilfe zum Abstreichen in Bild-Zählaufgaben.
- Feedback 1 s, Fehlerdialog mit „Nochmal versuchen“, „Lösung zeigen“ und
  „Weiter“; Abbruch fragt nach und setzt die Runde zurück.
- **Regeln:** 10 Aufgaben pro Runde; ab 6 richtig eine Münze, sonst
  Aufmunterung und neuer Versuch.
- **Wiederholen:** falsche Aufgaben landen in einer Spacing-Queue
  (1/3/7/14/30 Tage); die Wiederhol-Runde mischt Fächer und gibt ab 60 % eine
  Münze.
- **Meine Lektionen:** Eltern- und Creator-Lektionen als eingeklebte Zettel
  im Heft-Look, Filter nach Quelle und Fach, Direktstart ohne Verschieben des
  Lehrpfads, neueste Eltern-Lektion mit „Neu!“ und Glanzstreifen.

## 5. Medien- und Code-Führerschein

- Je fünf Stufen (K0–K4) mit eigenem Zertifikatstitel; Module verweisen auf
  vorhandene Abschnitte (`data/fuehrerscheine/`), nichts wird dupliziert.
- Reise im Heft-Look: Medien als Stadtrundfahrt mit gelbem Bus, Code als
  Eisenbahn auf Rechenpapier mit Lok. Geschaffte Strecke ausgemalt,
  Stationen erledigt/aktuell/gesperrt, jederzeit wiederholbar.
- Prüfungs-Flagge nach allen Modulen: 10 gemischte Aufgaben, 60 % zum
  Bestehen, beliebig wiederholbar.
- Führerscheinkarte (Presseausweis bzw. Lochkarte) und Papier-Zertifikat mit
  Stempel und Fill-Signatur, lokal als Bild speicherbar
  (`user://zertifikate/`). Kein offizieller Abschluss.

## 6. Fills Wimmelwelt

- Eigenes Suchspiel im Spiele-Hub (kostenlos, ohne Münze) und Aufgabentyp
  `wimmel`; Katalog `data/wimmel/catalog.json`.
- **Spielbar:** „Im Zitronengarten“ (Vorschule, 17 Ziele, 4 Aufträge) und
  „Medienwerkstatt“ (Klasse 3, 16 Ziele, 4 Aufträge), beide Handzeichnungen
  mit Hörsuche. Der Zitronengarten startet schwarz-weiß, färbt jeden Fund ein
  und ist am Ende ganz bunt; für die Medienwerkstatt folgt die ausgemalte
  Fassung (`scene_image_color`).
- **Coming soon:** „Am Hafen“, „Wald und Wiese“, „Unsere Stadt“, „Wasser,
  Energie und Klima“ als Karten ohne Bild hinter den spielbaren Szenen.
- Auswahl im Heft-Look (Polaroids, Papierknöpfe), Vollbild mit Pan/Zoom,
  Ziel-Leiste mit Großansicht, Tipps, Tastatur-Fadenkreuz.
- Wissenskarte mit vorgelesenem Fakt pro Fund; Sterne (3/2/1 nach Tipps),
  einmalige Münzen, Fortsetzen, Fundbuch.
- **Hörsuche:** Ton abspielen, passendes Ding finden (Quellen:
  `LICENSES/WIMMEL_SOUNDS.md`).
- **Wimmel-Werkstatt (PIN):** eigene Bilder importieren (PNG/JPG/WebP, lokal,
  EXIF entfernt), Hotspots und Fakten anlegen, testen, als `.fillwimmel`
  exportieren/importieren; Ergebnis erscheint unter „Meine Lektionen“. Im
  Web-Build ist der Bildimport gesperrt.

## 7. Minigames

- **Fill Flight:** Tippen zum Hüpfen, handgezeichnete Röhren und Biene,
  Sammel-Zitronen, Medaillen 5/15/30.
- **Lemon Jump:** Endless Jumper mit statischen, beweglichen, zerbrechlichen
  und Feder-Plattformen (immer erreichbar, geprüft von
  `tools/check_lemon_jump.gd`), Sterne und Bonuszitronen, Medaillen 80/200/400.
- **Fill Catcher:** Zitronen, Sterne, Münzen, goldene Zitrone, Zeituhren
  (+2 s, selten +10 s) und Bomben; Combo bis ×5 und Fieber-Modus; 30 s oder
  3 Leben; Medaillen 30/70/120.
- **Gemeinsam:** Vollbild über `MinigameCabinet` auf mitwanderndem
  Karopapier mit Tageszeiten (4:3 bis 21:9), Heftkarten für Start, Pause und
  Ergebnis, „So geht's“ mit animierter Vorschau und Vorlesen, Countdown,
  Pause, Auto-Pause, Safe-Area, Android-Zurück, Bestwerte
  (`highscores.*`), eigene Musik-Loops und `mg_*`-Sounds. Lemon Jump und Fill
  Catcher optional mit Neigungssensor (Fallback auf Touch).
- **Spiele-Hub:** Karten mit echten Spiel-Covers
  (`tools/capture_minigame_covers.gd`), Bestwert und „Öffnen“. Ein Versuch
  kostet eine Münze; der Eltern-Schalter sperrt alle Minigames.

## 8. Belohnungen

- Münzen über `CoinManager`; Bestwerte über `SaveManager`.
- **Stickerbuch:** 44 Sammel-Sticker (29 Fach-, 5 Klassen-, 6 Meister-,
  4 Code-Sterne-Sticker) plus wiederholbare Wochen-Trophäen (zwei
  handgezeichnete Pokale, wechseln je nach Woche). Buch mit Pappeinband,
  Spiralbindung und Reitern; neue Sticker werden mit Konfetti eingeklebt,
  leere Plätze zeigen Fortschrittszettel, volle Seiten den Stempel „Seite voll!“.
- Freischalt-Screen mit Konfetti, Rarität und Münzwert.

## 9. Elternbereich

- **Zugang:** 4-stellige PIN (PBKDF2-Hash, Sperre nach Fehlversuchen),
  „PIN vergessen“ über eine Rechenaufgabe.
- **Lernbericht:** Wochenübersicht in Alltagssprache mit Ampel, Stärken und
  Lücken, Tagesverlauf, „Aufgaben, die noch haken“, Kompetenz-Heatmap
  (6 Fächer × 5 Klassen), Analytics pro Fach; Export als CSV/Markdown
  (`user://reports/`) oder Text kopieren.
- **Adaptiver Wochenplan:** Wiederholungen zuerst, dann neue Lernziele;
  Zeitbudget 5–30 Minuten pro Tag und Kind.
- **Mehrere Kinder:** bis zu vier getrennte Spielstände; PIN und
  App-Einstellungen gemeinsam.
- **Aufgaben-Generator:** eigene Sammlungen pro Fach und Klasse mit
  formularbasiertem Editor, Live-Vorschau, „Testen“ und Export als
  `.fillpack.json`; Bilder über den Asset-Picker.
- **Zusatzinhalte:** Content-Pakete importieren, bearbeiten, entfernen
  ([`CONTENT_UPDATES.md`](CONTENT_UPDATES.md)); HTML-Creator unter
  [`creator/`](creator/README.md).
- **Einstellungen:** Minigames an/aus, Lautstärke für Musik, Systemtöne,
  Medien und Sprache; Vorlesen an/aus, Bewegung reduzieren, Pausen-Erinnerung;
  Fortschritt löschen (PIN, Einstellungen und eigene Sammlungen bleiben).
- **Info:** „Über Fill & Lizenzen“, „Kontakt & Rechtliches“ und eine
  Spendenhinweis-Karte (Link `DONATION_URL` in `ParentDashboard.gd` ist noch
  nicht eingetragen).

## 10. Audio und Sprache

- **TTSManager:** Vorlesen nur auf Klick; System-TTS (Android, Windows,
  macOS, Linux `spd-say`) bzw. Browser-Stimme. Im itch.io-Web-Build Piper
  (Deutsch/Englisch, Medium), unter Linux optional. Android/F-Droid ohne
  Piper. Ohne Stimme: Hinweis, Texthervorhebung und Ton statt Absturz.
- **SFXManager:** prozedurale UI-Töne, 21 Minigame-Sounds
  (`assets/audio/minigames/`), Tierstimmen und Geräusche
  (`data/animal_sounds.json`, `assets/audio/animals/`, `assets/audio/sounds/`).
- **MusicManager:** Lern-Loop „Fill's Lernzeit“ und drei Minigame-Loops
  (`assets/audio/music/`), erzeugt mit `tools/generate_study_music.py` und
  `tools/generate_minigame_audio.py`.

## 11. Speicherung

- `SaveManager`: atomar über `save_data.json`, `.tmp` und `.bak`, Merge neuer
  Felder mit Defaults, Autosave mit Debounce. Daten pro Kind getrennt.
- Alles bleibt lokal; keine Konten, kein Netzwerk, kein Tracking.

## 12. Abgleich vor neuen Ideen

1. Gibt es das Thema schon in einem Fach oder Lehrpfad?
2. Deckt ein vorhandener Aufgabentyp die Eingabe ab (Abschnitt 3)?
3. Reicht `CoinManager`, `SaveManager` oder `AnalyticsManager`?
4. Gibt es eine ähnliche Spielmechanik schon?
5. Braucht es einen neuen Autoload, ein Save-Feld oder einen Aufgabentyp?
   Dann zuerst `ARCHITECTURE.md` und diese Datei ergänzen.
