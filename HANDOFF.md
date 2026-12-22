# HANDOFF – Fill (Stand 23.12.2026)

Diese Datei ist der Einstieg für eine neue Sitzung. Für Details nur zusätzlich
`ARCHITECTURE.md` lesen; nicht den gesamten Quellbaum scannen.
Für Release/Aktualisierung/Uploads: `MAINTENANCE.md` (Abhakliste).

## Projektstatus

- **Fill Catcher: Zitrone, Stern & seltene Uhr (23.12.2026):** Die
  handgezeichneten fallenden Items sind jetzt vollständig eingebaut:
  `item_lemon.png` (96×185 px, dieselbe Zeichnung wie `pickup_lemon.png`) und
  `item_star.png` (128×128 px, wie `icon_stern_gezeichnet.png`) ersetzen in
  `FallingItem.gd` die Code-Zeichnungen (Punkte unverändert +1/+2). Die neue
  seltene Uhr `item_clock_rare.png` (`uhrDante.png` aus
  `assets/scan/scan0008/`, 128×166 px, Mipmaps) fällt als
  `FallingItem.Kind.RARE_CLOCK` mit 3 % der Spawns nach 5 s und gibt
  +10 Sekunden Extrazeit und +1 Punkt (Meldungen „Zeit +10“/„Seltene Uhr!“,
  violetter Lichthof, 20 Partikel). Die bisherige `item_clock.png` bleibt als
  `Kind.CLOCK` (12 % nach 1,5 s), wurde aber auf +2 Sekunden Extrazeit
  abgeschwächt. Originale zusätzlich unter
  `assets/ui/minigames/sprites/source/item_{lemon,star,clock_rare}_original.png`
  (nicht im Build); Details `assets/ui/minigames/sprites/README.md`,
  `ASSET_PROVENANCE.md`; `test_minigame_animations` prüft Assets, Spawns,
  +2 s/+10 s und Zeitbalken.
- **Organe-Puzzle handgezeichnet (22.12.2026):** Vier Teile des
  `place_parts`-Puzzles „Wo sitzen die Organe?“ (K2) sind durch die
  Zeichnungen des Projektauftraggebers ersetzt: `brain.png` (104×100),
  `heart.png` (72×91), `lungs.png` (120×154) und `stomach.png` (104×63) unter
  `assets/ui/place/organs/`. Originale unter
  `assets/ui/source/organ_*_drawn_original.png` (MIT); alte Pillow-Teile unter
  `assets/alt/ui/place/organs/`. `board_organs.png` und `intestines.png`
  (Darm) bleiben unverändert, da für den Darm keine Zeichnung geliefert wurde;
  `tools/generate_place_assets.py` erzeugt für die Organe nur noch den Darm.
  Die Organ-Slots in `data/lessons/sachunterricht_k2.json` /
  `tools/author_place_sections.py` wurden an die neuen Seitenverhältnisse
  angepasst und überlappungsfrei von oben nach unten angeordnet: Gehirn im
  Kopf, Lunge in der Brust, Herz mittig unter der Lunge, Magen rechts
  darunter, Darm ganz unten. Geprüft mit `check_placement` und Screenshot.
- **Schneemann-Puzzle handgezeichnet (22.12.2026):** Alle sechs Teile des
  `place_parts`-Puzzles „Schneemann bauen“ (K0) sind durch die Zeichnungen des
  Projektauftraggebers ersetzt: `head.png`, `hat.png`, `nose.png`,
  `ball_bottom.png` (mit drei Knöpfen), `ball_middle.png` und `arms.png`
  (aus linkem und rechtem Arm komponiert), jeweils unter
  `assets/ui/place/snowman/` in den bisherigen Zielgrößen. Originale unter
  `assets/ui/source/schneemann_*_drawn_original.png` (MIT); alte Pillow-Teile
  unter `assets/alt/ui/place/snowman/`. `board_snowman.png` bleibt
  unverändert; `tools/generate_place_assets.py` überschreibt die
  handgezeichneten Teile nicht mehr. `nose.png` ist 88° gedreht
  (dickes Ende oben mittig, Spitze nach unten zum Mund) und sitzt mit Slot
  `[0,499, 0,3137, 0,0164, 0,0628]` (Karotte ca. 50 px lang; Trefferfläche bleibt per `MIN_HIT_SIZE` 56 px) zentriert im Gesicht (Original unverändert in `assets/ui/source/`). Geprüft mit `check_placement`.
- **Handgezeichnete Fill-Posen (22.12.2026):** Die drei gelieferten
  Zeichnungen (`filljubel`, `fillStandard`, `fillVonHinten`) ersetzen die
  bisherigen Recraft-Posen `fill_cheer`, `fill_idle` und `fill_back` samt
  HD-Fassungen unter `assets/mascot/` bzw. `assets/mascot/hd/` (256/512 px
  mit Mipmaps, MIT). Die transparenten Vollauflösungen liegen unter
  `assets/mascot/source/*_drawn_original.png`; alte Recraft-PNGs, `.aseprite`-
  und `.json`-Quellen unter `assets/alt/mascot/`. Im Hauptmenü steht Fill
  jetzt in der handgezeichneten Standard-Pose (`fillStandard`, als
  `assets/ui/home/fill_standard_drawn.png`, 513×640 px, MIT);
  `home_bg_garden_mainmenu_baked.webp` sowie `..._bleed.webp` wurden neu
  gebacken (frühere Home-Cheer-Pose und alte Bühnenfassungen unter
  `assets/alt/ui/home/`). Die neuen Posen sind in FillCode (`CodeBoard`),
  Erfolgs-/Ergebnis-Overlays, Lernreport und Hauptmenü sichtbar; die übrigen
  Wasserfarben-Posen bleiben bis zum Ersatz unter FAL 1.0. Details: `assets/mascot/README.md`,
  `ASSET_PROVENANCE.md`, `LICENSES/ART-ASSETS.md`.
- **Fill Catcher: Zeituhr (21.12.2026):** Neues fallendes Item
  `FallingItem.Kind.CLOCK` mit der handgezeichneten Uhr
  (`assets/ui/minigames/sprites/item_clock.png`, 128×128, Mipmaps; Original
  `source/item_clock_original.png` bzw. `assets/ui/source/uhr_drawn_original.png`).
  Sie erscheint nach 1,5 s mit 12 % Wahrscheinlichkeit, gibt +5 Sekunden
  Extrazeit und +1 Punkt, zeigt „Zeit +5“, lässt den Zeit-Zähler pulsieren
  und spielt den neuen Sound `mg_time.ogg`; der Zeitbalken wächst mit und
  wird beim Neustart zurückgesetzt. Tutorial, Starttext und Mini-Spiele-Hub
  nennen jetzt Zeituhr und Bombe. Tests: `test_minigame_animations`
  (Asset, Spawn, Extrazeit, Punkte, Zeitbalken) und `check_audio`
  (`mg_time`). Details: `assets/ui/minigames/sprites/README.md`,
  `ASSET_PROVENANCE.md`.

Die komplette MVP-App ist umgesetzt:

- Godot 4.7.2, GDScript, Landscape 1280×720, GL Compatibility
- Startbildschirm **Fills Limonaden-Garten** (`HomeView`): Die aktive
  Hauptmenü-Bühne ist **ein einziges gebackenes Bild**
  (`assets/ui/home/home_bg_garden_mainmenu_baked.webp`, 2752×1536) auf Basis
  des ausgewählten Gartenbilds (`home_bg_garden_mainmenu.webp`) mit
  Limonadenstand, Fill links daneben und leerem Weiter-Schild unten mittig.
  Die sechs leeren
  Fächer-Schilder: Mathe am runden Kranz, Deutsch hängend über der Baumtür,
  Sachunterricht am Stumpf-Schild, Code am kleineren oberen Wandbrett,
  Englisch am größeren unteren Wandbrett, Medien am Blumenschild. Jedes
  Schild trägt jetzt ein **großes eigenes handgezeichnetes Fächer-Icon**
  (Buch, Abakus, Erde+Sprechblase, Lupe+Blatt – um 180° gedreht –, Laptop, Kamera) ohne Titel.
  Tooltip, Vorlesen und Accessibility nennen weiterhin das Fach. `HomeSignOverlay` legt Icon,
  Fokus-Glow, Klickfläche und eine fachspezifische Showcase-Animation über
  die Bühne. Die Titel lassen sich mit `show_label: true` und dem dann
  automatisch genutzten `icon_rect_with_label` schnell wieder einblenden.
  Die Fortschrittsbalken sind vorerst visuell deaktiviert; Tooltip/
  Accessibility bleiben. Stand und Fill sind im Bild statisch, Fill hat eine
  unsichtbare Klickfläche für die Vorlese-Funktion.
  Die Hauptmenü-Bühne ist über `tools/generate_home_mainmenu_stage.py`
  reproduzierbar. Die aktiven Icons liegen unter
  `assets/ui/home/icons/animated/`: alle sechs (Deutsch, Englisch, Mathe,
  Sachunterricht, Medien, Code) sind handgezeichnete Ersetzungen (Originale
  unter `assets/ui/source/`, alte Wasserfarben-Fassungen samt Rohquellen
  unter `assets/alt/`; Herkunft in `ASSET_PROVENANCE.md`). Der frühere Satz
  flacher Icons unter `icons/*.png` bleibt als Alternative.
  Eine Aufmerksamkeits-Schleife spielt die sechs Icon-Animationen **einzeln
  nacheinander** ab (Deutsch → Code → Englisch → Medien → Sachunterricht →
  Mathe), pausiert bei Interaktion und respektiert `reduced_motion`.
  Durchgängige HUD-Leiste mit Profil, Tagesziel (10 handgezeichneten Zitronen
  mit Krone), Münzen,
  Sticker, Spielplatz, Wiederholen-Icon für fällige Aufgaben und Eltern; der
  große „Weiter“-Button ist Teil der gebackenen Bühne. Keine Sprechblase. Das
  klassische Fächer-Grid (`MainMenu`) bleibt testbar, ist aber nicht mehr der
  Einstieg.
- **Weitere Handzeichnungen (21.12.2026):** Zusätzlich zu den bereits
  ersetzten Icons sind jetzt auch Play, Haken/Kreuz, Schloss, Wiederholen,
  Herz, alle sechs Hauptmenü-Fachicons (inkl. Code-Laptop), fünf
  Bildbibliotheks-Motive, neun
  Führerschein-Icons, beide Führerschein-Badges, Blattornament/-zweig und die
  Führerschein-Flagge (`Fahne_schraeg` + `Wiese`) handgezeichnet; alte
  Dateien liegen gespiegelt unter `assets/alt/`. Die Sticker wurden mit
  `Mathe_Trophaee`, `Kamera_Trophaee`, `radio_Trophaee` (allein im
  Medien-Meister), der rechteckigen Sprechblase (allein in `set_medien_k1`)
  sowie dem neuen Laptop neu komponiert. Details in `ASSET_PROVENANCE.md`.
- **FillCode Plan 2 (20.12.2026):** Hilfe-Leiter, Vorführung (`CodeTutorial`), Level-Karte
  (`CodeLevelMap`, `map` 1–10) mit Münz-Bonus (`CodeBonusView`, `claim_code_bonus`),
  Code-Sterne-Sticker, Bedingungen K4 (`until_goal`, `if`, `starts`), Winter-Welt
  (`code_winter.py`, `world: winter`), Level-Editor (`CodeLevelEditor`), Konzept-Bericht
  (`CodeConcepts`), 18 `code_*`-Töne (`generate_code_audio.py`, braucht numpy, scipy,
  soundfile, imageio-ffmpeg und das Ardour-Flatpak). Details: `ARCHITECTURE.md` §6.5
  „Erweiterungen (Plan 2)“. **Offen:** Gerätetest auf Handy/Tablet (Touch, Größen, Töne).
- **FillCode (Programmieren) neu (20.12.2026):** Fill läuft als Figur durch
  einen Garten-Spielfeld (`CodeBoard`, Grafiken `assets/ui/code/board/`); das
  Programm besteht aus festen Feldern mit Einfügemarke (`CodeProgramBar`) und
  Symbol-Blöcken (`CodeBlock`). Spielregeln stehen in `CodeSimulator`, der
  einen Lauf vorab als Ereignisliste berechnet; `CodeRunner` spielt sie ab
  (aktiver Befehl leuchtet, Fehler rot). Bis zu 3 Versuche (Prüfung 1), danach
  „Lösung zeigen“/„Weiter“; Analytics nur erster Versuch. Wiederhole-Block mit
  mehreren Befehlen (zählt selbst nicht gegen `max_commands`), Richtungspfeile
  in K1 (`controls: absolute`), Zaubersprüche in K4 (`function_limit`),
  Einzelschritt ab K3, drei Tempi, bis zu 3 Sterne (`par`, `SaveManager.
  get_code_stars`). Neue Abschnitte K1 s08, K2–K4 s07, K4 s08; jeder Abschnitt
  hat `story`/`story_done`; Sammelobjekte heißen Zitronen. Inhalte erzeugen:
  `tools/generate_code_content.py` (+ `generate_code_specials.py`), Regeln in
  Python: `tools/code_model.py`. Tests: `check_code_simulator/program_bar/retry/
  blocks/board/grades/tap/specials`. Details: `ARCHITECTURE.md` §6.5.
- **Meine Lektionen:** Das kleine Schild unter dem Medien-Blumenschild öffnet
  `MyLessonsView` mit allen aktiven Eltern-Sammlungen und Creator-Paketen als
  Wasserfarben-Karten. Der neue Autoload `LessonLaunchManager` vereinigt
  `TaskLibrary` und `ContentPacks`, markiert die neueste Eltern-Lektion
  (`certificate_shine.gdshader` + „Neu“) und startet Lektionen direkt über
  ihre `section_id`, ohne den normalen Lehrpfad zu verschieben. Zugänge auch
  im Elternbereich und als „Starten“ im Aufgaben-Generator. Hintergrund:
  `assets/ui/lessons/lesson_room.webp` (Recraft), Kartenpapier
  `lesson_card.png` (Pillow).
- **Eltern-Cockpit und Lernreport:** Der Elternbereich hat als ersten
  Analytics-Tab **„Übersicht“** mit Wochenübersicht (Aufgaben, Trefferquote,
  Lernzeit, aktive Tage), 7-Tage-Zeitverlauf, Stärken/Lücken („Was sitzt
  schon?“, „Wo hakt es?“) und einer Kompetenz-Heatmap (Fächer ×
  Vorschule/Klasse 1–4). Der Report lässt sich als **CSV und Markdown** nach
  `user://reports/` exportieren (Desktop öffnet den Ordner, Web lädt herunter);
  „Text kopieren“ legt den Markdown-Bericht in die Zwischenablage.
  `SaveManager.daily_history` speichert bis zu 90 Tage, `grade_analytics`
  trennt Aufgaben/Zeit/Abschnitte pro Fach und Klasse. Der **adaptive
  Wochenplan** (`WeeklyPlanManager`) verteilt offene Wiederholungen und die
  nächsten Lernziele auf 7 Tage; das Zeitbudget pro Tag (5/10/15/20/30 Min)
  steht pro Kind in `daily_learning_minutes` (der Plan ist damit für jedes
  Kind anders). Die Karte **„Aufgaben,
  die noch haken“** listet konkrete Review-Aufgaben mit Fach, Thema, Prompt,
  Fehlversuchen und Fälligkeit; `ReviewManager.get_pending_entries()` löst
  auch alte Queue-Einträge über den Aufgabenindex auf. Test:
  `check_weekly_plan.gd`.
- **Mehrere Kinder:** Bis zu vier getrennte Spielstände pro Gerät. Jedes Kind
  besitzt Profil, Münzen, Klasse, Fortschritt, Analysen, Sticker, Zertifikate
  und Wiederholungsqueue; PIN, Ton und globale Einstellungen bleiben gemeinsam.
  Das Kinder-Kärtchen oben rechts im Elternbereich wechselt das aktive Kind,
  „Kind hinzufügen“ legt einen leeren Spielstand an und öffnet den
  Profil-Editor; „Löschen“ entfernt das aktive Kind nach Bestätigung samt
  Snapshot, das letzte Kind bleibt geschützt und beim Löschen des aktiven
  Kindes wird automatisch das nächste aktiv. Die Daten der inaktiven Kinder
  liegen als Snapshots im Save, `SaveManager.switch_child()` tauscht sie
  atomar, `remove_child_profile()` löscht. Tests:
  `check_multichild.gd`, `check_learning_report.gd`.
- **Notizblatt-Modus (`scratchpad`):** Schriftliche Mathe-Aufgaben (K3/K4)
  erhalten automatisch `scratchpad: true`; in der LessonShell öffnet der
  Button **Notizblatt** dann ein Vollbild-Kästchenpapier
  (`ScratchpadOverlay`/`ScratchpadCanvas`) mit Stift, Radieren, Löschen und
  Fertig (Finger, Stylus, Maus; Zeichnung bleibt innerhalb der Aufgabe
  erhalten). Im Eltern-Generator und HTML-Creator gibt es die Checkbox
  **„Notizblatt anbieten“** für jede Aufgabe; ContentPacks/Validator prüfen
  den Boolean. Test: `tools/check_scratchpad.gd`.
- **Stellenwert-Fix (Mathe-Generator):** `place_value_100`, `place_value_1000`
  und `place_value_million` ziehen die Zahl jetzt passend zur gefragten Stelle
  (mindestens 4-/5-/6-stellig je nach Frage) und stellen eine Ziffer ungleich 0
  an der gefragten Stelle sicher. Fragen wie „Wie viele Zehntausender hat
  2445?“ sind damit ausgeschlossen; Zahlwörter bleiben erhalten. Test:
  `tools/check_place_value.gd`.
- **Waage-Fix:** Der „✓ Prüfen“-Knopf der `balance`-Aufgabe wurde bisher nie
  aktiviert. Er wird jetzt nach dem ersten Gewicht freigeschaltet und bei
  leerer Waage wieder gesperrt; Test `tools/check_balance.gd`.
- **„Puzzle“ → „Zahlenhaus“:** Der Eltern-Generator und der HTML-Creator
  nennen den Typ jetzt „Zahlenhaus“ und bieten für neue Aufgaben nur noch
  Dachzahl, linkes/rechtes Fenster und fehlende Seite an. Bestehende Aufgaben
  anderer Puzzle-Arten (Uhr, fehlende Zahl, Nachspuren, Geräusch) bleiben
  editierbar; `LessonShell`/Mathe-Generator unterstützen weiter alle fünf
  Arten. Test `tools/check_puzzle.gd`.
- **`place_parts` im Eltern-Generator ausgeblendet:** „An die richtige Stelle“
  erscheint nicht mehr in der Typauswahl für neue Aufgaben (JSON-Teile/Felder
  zu technisch). Bestehende Aufgaben bleiben über die Typauswahl bearbeitbar;
  HTML-Creator, Spielinhalte und `LessonShell` bleiben unverändert. Tests:
  `check_puzzle.gd`, `check_placement.gd`.
- **Generator-Bild-Fix:** In „Weitere Optionen“ gibt es jetzt „Entfernen“ für
  das Aufgabebild; ausgeschaltete „Weitere Optionen“ schließen Vorlesetext,
  Hinweis, Lesetext und Bild aus (auch beim Typwechsel), und neue Aufgaben
  erben das Bild nicht mehr. Test `tools/check_task_image.gd`.
- **Geld-bezahlen-Fix:** Im Eltern-Generator wurden die `CheckButton`-Münzen
  fälschlich als `CheckBox` gelesen („mindestens eine Münze angeben“ trotz
  Auswahl). Außerdem blieb in der LessonShell der Prüfen-Knopf nach dem Legen
  von Münzen gesperrt. Beides behoben; `money_pay` ist damit im Mathe-Pfad K2
  („Geld bezahlen“, `k2_s15`) und für eigene Lektionen spielbar. Ab Klasse 2
  blendet der Mathe-Generator die laufende „Bezahlt“-Summe aus (Aufgabe:
  `show_paid_total: false`); in K0/K1 bleibt sie als Hilfe an. Im
  Eltern-Generator/Creator ist „Bezahlt-Summe anzeigen“ optional wählbar.
  Test `tools/check_money_pay.gd`.
- **Gemeinsame Aufgaben-Typdefinition:** `data/task_types.json` wird aus
  `TaskGenerator.TASK_TYPES` erzeugt; `creator/task_types.js` ist die
  Offline-Kopie für den HTML-Creator. Der Creator bietet jetzt alle Typen,
  `size_tap` ist auch im Eltern-Generator verfügbar. Checks:
  `tools/export_task_types.gd -- --check`,
  `tools/generate_creator_task_types.py --check`, `check_my_lessons.gd`,
  `check_lesson_launch.gd`. Beide Editoren haben einen **„Testen“**-Knopf:
  im Eltern-Generator über `TaskPreviewOverlay` in der echten `LessonShell`,
  im HTML-Creator als interaktive Testansicht; danach geht es zurück ins
  Bearbeiten-Fenster. Test: `check_task_preview.gd`.
- **Wasserfarben-Fill-Serie:** Sieben Posen (idle, wave, cheer, thinking,
  sad, sign, point) unter `assets/mascot/` (256 px) und `hd/` (512 px),
  erzeugt mit Recraft aus der gelieferten Referenz, freigestellt und mit
  Mipmaps/linearem Filter eingebunden. Die Home-Cheer-Pose wurde neu
  gebacken, die Mini-Spiel-Thumbnails aktualisiert. Details:
  `assets/mascot/README.md`, Credits in `ASSET_PROVENANCE.md`.
- **Medien- und Code-Führerschein** (`FuehrerscheinManager`,
  `FuehrerscheinView`, `CertificateView`): jetzt eine ruhige
  Wasserfarben-Reise mit geschwungenem Pfad, sequenziellen Modul-Knoten,
  Prüfungs-Flagge und grau/buntem Zertifikat-Emblem. Kein Scheme-Tab und kein
  Modul-starten-Button; erledigte und aktuelles Modul klickbar, zukünftige
  gesperrt. Oben rechts benennt eine Papier-Pille das Programm („Medien“ bzw.
  „Code“) mit Wasserfarben-Icon und dem Zusatz „Führerschein“. Klassenwechsel
  K0–K4 bleibt. 5 Stufen pro Programm, Module referenzieren die bestehenden
  658 Medien-/Code-Aufgaben, Prüfungen mit 10 gemischten Aufgaben, lokale
  Stempel und Zertifikate. Kein neuer Content, keine neue Engine.
- Lesson Runner: 10 Zitronen, Numpad, Voll-Tastatur, Choice, Bild-Choice,
  Drag-and-Drop (Text/Bild), Audio-Modus, Größen-Tipp (`size_tap`),
  1-s-Feedback, 60 %-Regel, Münzbelohnung
- Deutsch-Inhalte: **712 Aufgaben in 58 Abschnitten** (`data/lessons/deutsch_k0–k4.json`),
  inkl. neuem `puzzle`-Abschnitt „Tierstimmen ziehen“ (Geräusch zu Bild)
- Englisch-Inhalte: **483 Aufgaben in 40 Abschnitten** (Audio/Bild in K1–K2,
  Lesen/Schreiben ab K3, neuer Phonics/TPR/Story-Prototyp, Wochentage in K1);
  Code: **458 Aufgaben in 39 Abschnitten** (inkl. Vorschule „Tippe den Weg“,
  Fluss/Spezialsteine, Pfeil-Wege, Muster-Abschnitte, Zaubersprüche,
  Bedingungen „Bis Ziel“/„Wenn-Dann“ und drei Winter-Abschnitte)
- Sachunterricht: **349 Aufgaben in 34 Abschnitten** (`sachunterricht_k0–k4`),
  inkl. fünf `place_parts`-Abschnitte (Schneemann, Körperteile, Organe,
  Auto-Teile, Computer/Programmieren)
- Medienkompetenz: **260 Aufgaben in 26 Abschnitten** (`medien_k0–k4`)
- Gesamt: **2.262 JSON-Aufgaben in 197 Abschnitten**
- Bildbibliothek: **159 Bilder** (127 Basis + 15 neue Medien-/Forschungs-Icons + 1 Pinguin + 16 Obst/Gemüse; 21 Tiere in
  `assets/ui/animals/`, weitere in `assets/ui/pictures/<kategorie>/`) für
  Bild-Auswahl und Bild-Drag; Diktate besitzen `context`, den der Vorlese-Button
  zusammen mit dem Wort liest
- FillMath: **71 generative Themenabschnitte** in `MathGenerator.CURRICULUM`
  (neu: interaktiver Zahlenstrahl, Waage, Uhr, Geld, Streifenmodell, Zahlenhaus,
  fehlende Zahl, Uhrzeit lesen, Zahlen nachspuren),
  Fortschritt pro Klasse über `section_progress`
- Mini-Games **Fill Flight, Lemon Jump, Fill Catcher** mit Münzabzug,
  Highscore, Eltern-Toggle, Medaillen, „So geht's“-Tutorial, Touch-Gesten,
  Vorlesen-Button, Safe-Area, Auto-Pause und Rückweg zum Mini-Spiele-Hub;
  Lemon Jump und Fill Catcher nutzen auf Android den Neigungssensor
  (Gravitation); Lemon Jump blendet die Touch-Pfeile bei verfügbarem Sensor
  aus, Fill Catcher behält sie als Alternative
- TTS: **itch.io-Web-Release** enthält Piper mit den Medium-Stimmen
  (Thorsten de, CC0; Cori en, CC BY 4.0; GPLv3+ wegen espeak-ng,
  `SOURCE-OFFER.md`); Linux Piper optional/auto mit High-Stimmen
  (`tools/fetch_piper.sh`); Android/F-Droid nutzt System-TTS (kein GPL).
  Toggle im Elternbereich (`settings.neural_voice_enabled`).
- Speichern: atomar mit `.tmp` + `.bak`, Save-Schema in `ARCHITECTURE.md`
- Content-Updates: Offline-Pakete (`fill.contentpack` v1) über den Elternbereich;
  neue Abschnitte werden angehängt, gleiche IDs ersetzen Basisabschnitte.
  Format/Workflow: `CONTENT_UPDATES.md`.

## Builds

- Web: `build/web/` – itch.io-Build 1.5.0 **120 MB** permissiv (nur
  Browser-TTS), ZIP 88 MB; Quellenangebot `SOURCE-OFFER.md`, Lizenzen in
  `LICENSES/`. Piper-Medium-Build (GPLv3) weiterhin über
  `tools/build_web.sh` ohne `FILL_NO_PIPER=1` reproduzierbar.
- Android Debug: `build/android/fill-debug.apk` – **30 MB** (Stand 1.1.0; ohne TTS-Paket,
  mit `LICENSES/`, Credits-Screen), Debug-signiert, arm64, System-TTS,
  Package `org.fill.learning`, targetSdk 36, keine Internet-Berechtigung.
- F-Droid: `build/android/fill-unsigned.apk` – **105 MB**, unsigniert (F-Droid
  signiert), keine GPL-Binaries, System-TTS; Preset `Android F-Droid`,
  Metadaten/Build-Skripte unter `fdroid/`.
- AAB/APK: Gradle-Buildvorlage installiert (`android/build/`, per `.gitignore`
  ausgeschlossen); Release-Keystore liegt unter
  `~/.config/fill/fill-release.keystore` (Alias `fill`, Passwort separat).
  1.5.0 signiert gebaut und geprüft (`apksigner`/`jarsigner`), siehe
  `dist/fill-1.5.0/` und `RELEASE.md`; Release-APK 105 MB, Play-AAB/F-Droid 105 MB, itch-ZIP 88 MB, Web 120 MB.
- Export-Templates installiert unter `~/.local/share/godot/export_templates/4.7.2.stable`
- Java-SDK in Godot: `/home/anto/android-studio/jbr`
- Debug-Keystore: `~/.local/share/godot/keystores/debug.keystore`

## Letzte Änderungen

- **Release 1.5.0 (23.12.2026):** versionCode 13. Handgezeichnete Kunst in der
  ganzen App (Fill-Posen, Fächer-Icons, Icons, Bildbibliothek, Führerschein,
  Schneemann-/Organe-Puzzle, Sticker, Minigame-Items, Bruchplattform); FillCode
  zweite Ausbaustufe (Garten-Spielfeld, Block-Programmleiste, Hilfestufen,
  Vorführung, Level-Karte, Code-Sterne, Bedingungen, Winter-Welt, Level-Editor,
  18 Töne); Fill-Catcher-Zeituhren (+2 s, seltene Uhr +10 s); Lemon-Jump-
  Trampolin und sichere Plattformen; 44 Sammel-Sticker; 2.262 Aufgaben in 197
  Abschnitten. Builds: Release-APK 105 MB, Play-AAB/F-Droid 105 MB, itch-ZIP
  88 MB, Web-Build 120 MB (permissiv). GitHub-Tag/Release `v1.5.0`; itch.io
  html5/android auf 1.5.0 und Beschreibung aktualisiert; F-Droid-Metadaten auf
  1.5.0/`v1.5.0` (Einreichung braucht GitLab-Login).
- **Lektionen-Button mit gezeichnetem blauem Buch (21.12.2026):** Das
  Hauptmenü-HUD zeigt am Lektionen-Button (`HomeView.tscn`, `LessonsButton`)
  jetzt das selbst gezeichnete blaue Buch mit Gesicht unter
  `assets/ui/icon_lektionen_gezeichnet.png` (256×256, Mipmaps, linear
  gefiltert; Original `assets/ui/source/lektionen_drawn_original.png`). Das
  alte Recraft-Icon liegt archiviert unter
  `assets/ui/source/lektionen_recraft_original.png`; Lizenz-/Herkunftsdoku
  und Handzeichnungs-Checkliste sind angepasst. Geprüft in
  `check_home_hud`.
- **Wissen-Button mit gezeichnetem Buch-Icon (21.12.2026):** Der
  „Wissen“-Button in Lernquiz-Aufgaben und der „Warum?“-Button bei
  Erklärungen (`LessonShell._add_knowledge_button()`) zeigen jetzt das
  aufgeschlagene gelbe Buch `assets/ui/icon_wissen_gezeichnet.png` (40×40,
  Mipmaps, linear gefiltert; Original
  `assets/ui/source/wissen_drawn_original.png`). Geprüft in
  `check_learn_quiz`.
- **Tagesziel-Zitrone & Lektionsleiste entfernt (21.12.2026):** Das Tagesziel
  im Hauptmenü zeigt jetzt `assets/ui/icon_zitrone_gezeichnet.png` (128×128,
  Mipmaps, linear gefiltert; Anzeige 40×40 px im vorhandenen Platz, HUD-Leiste
  bleibt 1240×82 px; Original
  `assets/ui/source/zitrone_drawn_original.png`) statt der kleinen
  `icon_lemon.png`-Pixelart; `icon_lemon.png` bleibt für Aufgaben/Generator.
  Die untere „Dein Übungsziel“-Leiste der `LessonShell` ist samt Code und
  Stylebox entfernt; die Aufgabenkarte reicht bis unten. Tests prüfen Icons,
  fehlende Leiste und Layout (`check_home_hud`, `check_lesson_ui`,
  `check_puzzle`).
- **Mini-Spiele: Haus-Icon als Zurück-Button (21.12.2026):** Im
  Mini-Spiele-Hub, in Fill Flight, Lemon Jump, Fill Catcher sowie in Fills
  Wimmelwelt und im Wimmel-Spiel ersetzen die Zurück-Buttons den „←“-Pfeil
  durch `assets/ui/icon_home.png` (40×40, Mipmaps, linear gefiltert,
  zentriert via `GameKit.add_home_icon()`); Tooltips/Barrierefreiheit
  gesetzt, Links-/Rechts-Steuerpfeile unverändert. `test_minigame_animations`
  und `check_wimmel` prüfen Icon, Filter und leeren Text.
- **Gezeichnete Icons Haus/Glühbirne/Lautsprecher (21.12.2026):** Die drei
  Handzeichnungen ersetzen app-weit `assets/ui/icon_home.png` (40×40),
  `icon_bulb.png` (40×40) und `icon_speaker.png` (32×32); Mipmaps aktiv,
  Filterung über `FillTheme.apply_icon_filter()`. Eingebaut in Start-/
  Zurück-zum-Start-Buttons, Tipp-Buttons, Vorlesen-/Lautsprecher-Buttons in
  Lektionen, Code-Runner, Wimmelwelt, Meine Lektionen, Führerschein, Klasse
  und Profil. Originale + alte Pixelart-PNGs unter `assets/ui/source/`.
- **Spendenhinweis im Elternbereich (21.12.2026, Platzhalter):** Karte
  „Fill unterstützen“ unten in den Einstellungen (`ParentDashboard.gd`):
  „Fill ist ein Hobbyprojekt. Wenn du etwas Gutes tun möchtest, spende doch an
  den Förderverein der Theodor-Heuss-Schule Hanau-Steinheim e. V.“ mit Knopf
  „Spendenlink öffnen“. **Offen:** `DONATION_URL` ist leer; der Knopf zeigt nur
  „Der Spendenlink wird noch ergänzt.“ Später dort die URL eintragen (dann
  öffnet erst der Klick den Browser, Fill bleibt offline). Verein vor
  Veröffentlichung um Einverständnis bitten; Wortlaut ggf. anpassen.
  Test: `check_credits.gd`. Siehe auch
  `/home/anto/.opencode/plan/fill-produktionsplan.md`.
- **Lemon Jump: erreichbare Plattformen & Trampolin (19.12.2026):** Die
  Plattformabstände liegen jetzt bei 96–132 px Höhe; der waagerechte Versatz
  wird aus Sprungzeit, Spielfigur-Tempo und Schwingbereich beweglicher
  Plattformen berechnet, sodass jede Folgeplattform sicher erreichbar ist
  (`_max_platform_offset` in `LemonJump.gd`). Das Trampolin nutzt im
  Ruhezustand die gerade rosa Plattform `platform_extra_pink.png`
  (aufbereitet aus `source/platform_extra_pink_original.png`, 512×62) und
  spielt beim Landen `JumpPlatform.gd` ab: `platform_spring.png` (nach unten)
  → `platform_extra_pink.png` → `platform_spring.png` um 180° gedreht →
  `platform_extra_pink.png`. `check_lemon_jump.gd` prüft die Erreichbarkeit
  über 200 Plattformen und die Trampolin-Bildfolge.
- **Sticker-Album per Finger scrollbar (19.12.2026):** `StickerAlbum.tscn`
  nutzt jetzt `TouchScrollContainer`; Wischgesten auf Sticker-Karten scrollen
  das Album (nicht mehr nur am Scrollbalken), Tippen markiert einen Sticker
  weiterhin als angesehen. Regressionstest `tools/check_sticker_scroll.gd`
  (in `run_checks`).
- **Release 1.4.0 (19.12.2026):** versionCode 12. Neues, im Editor
  verschiebbares Hauptmenü mit Namensschildern, Wimmel-Tür, „Weiter“-Schild
  und beschrifteter Leiste; gemalte Bildränder für 4:3/16:10/20:9. Fills
  Wimmelwelt mit fünf Szenen, Hörsuche und Wimmel-Werkstatt ist direkt aus dem
  Garten erreichbar. Elternbereich mit Bericht/Einstellungen/Werkzeuge,
  Alltagssprache-Ampel, Stärken/Lücken, Kompetenz-Heatmap, adaptivem
  Wochenplan und Export. Handgezeichnete Minigames (Fill Flight, Lemon Jump,
  Fill Catcher) mit drei Ardour-Musik-Loops und 20 Sounds; neue Münze, Stern,
  Gamepad, Schloss und Fallschutz. 16 neue Produkt-Screenshots; Feature-Grafik
  und itch-Cover bewerben jetzt Fills Wimmelwelt. Builds: Release-APK 104 MB, Play-AAB/F-Droid 103 MB, itch-ZIP 87 MB, Web-Build 118 MB; Store-Screenshot-ZIP 6,8 MB.
  GitHub-Tag/Release `v1.4.0` und itch.io (html5 #2781627, android #2781630) auf 1.4.0;
  F-Droid-Metadaten auf 1.4.0/`v1.4.0` (Einreichung braucht GitLab-Login).
- **Fill Flight Bonuszitrone (19.12.2026):** Die einsammelbaren Zitronen
  nutzen jetzt die handgezeichnete Zitrone `pickup_lemon.png` (wie in Lemon
  Jump) statt des winzigen `icon_lemon.png`: ca. 27 × 52 px groß
  (`LEMON_SCALE = 0.28`, linear mit Mipmaps), Einsammel-Box 38 × 56 px.
- **Tennisball in der Bildbibliothek (19.12.2026):** Die zusätzliche
  Handzeichnung ersetzt `assets/ui/pictures/dinge/ball.png` (96×96,
  Mipmaps; Originale `assets/ui/source/tennisball_drawn_original.png` und
  `assets/alt/ui/source/ball_pixel_original.png`). Damit erscheint der Tennisball als „Ball“ in
  Lektionen (Deutsch/Englisch), Vorschauen und beim Geräusch „Ball“;
  `FillTheme.apply_icon_filter()` filtert ihn linear mit Mipmaps in
  Aufgaben-, Prompt- und Vorschau-Nodes.
- **Weitere gezeichnete Assets (19.12.2026):** Fill Catcher nutzt jetzt die
  handgezeichnete goldene Zitrone (`item_golden.png`, 128×161, +5 Punkte/+1
  Leben) sowie volle und leere Herzen (`heart_full.png`/`heart_empty.png`,
  96×88, in `HeartArt.gd`) statt der Code-Zeichnungen. Lemon Jump zeigt einen
  flatternden Schmetterling (`butterfly.png`, 192×171) über
  `ButterflyDecor.gd` im `Background/Butterflies`-Layer (Deko, keine
  Plattform). Originale unter `assets/ui/minigames/sprites/source/`;
  `test_minigame_animations` prüft Assets, Herzen und Schmetterlings-Node.
- **Lemon Jump: gezeichnete Assets (19.12.2026):** Aufbereitete
  Handzeichnungen unter `assets/ui/minigames/sprites/` (Originale unter
  `source/`): vier Plattform-Texturen (`platform_static` = Gras,
  `platform_moving` = Wolkenplattform, begehbar, `platform_breakable` =
  angerissene Grasplattform mit Bruchfassung `platform_breakable_broken`
  (aus `assets/scan/scan0006/Zerbrochene_platform.png`, löst sich per Shader
  `break_dissolve.gdshader` auf), `platform_spring` = gebogene rosa
  Federplattform), `star_pickup.png` für den Sammelstern und
  `pickup_lemon.png` als seltene Bonuszitrone (+4, Sound `mg_lemon`).
  Keine Deko-Wolken im Hintergrund (alle sichtbaren Plattformen sind
  benutzbar); die gerade rosa Plattform ist seit dem Trampolin-Umbau als
  `platform_extra_pink.png` eingebaut (Original unter
  `source/platform_extra_pink_original.png`). `JumpPlatform.gd` zeichnet die
  Texturen mit linearer Filterung/Mipmaps; `check_lemon_jump.gd` prüft
  Asset-Dateien, Zitronen-Bonus, Plattform-Erreichbarkeit und die
  Trampolin-Bildfolge.
- **Fill Catcher: gezeichnetes Hindernis (19.12.2026):** Die Bombe des
  Auftraggebers (zunächst für Lemon Jump geliefert) liegt als
  `assets/ui/minigames/sprites/item_obstacle.png` (128×176, Mipmaps) mit
  Original unter `source/` vor und ersetzt in `FallingItem.gd` das
  gezeichnete rote Stachel-Hindernis (−1 Leben bleibt).
- **Feinschliff Mini-Games (18.12.2026):** Obere Röhren-Kappe überlappt den
  180°-Schaft um 20 px (kein Spalt durch transparente Texturränder). Pause im
  TV-Cabinet pausiert das Spiel jetzt wirklich: `MinigameCabinet` setzt das
  geladene Spiel auf `PROCESS_MODE_PAUSABLE` (Container bleibt `ALWAYS` für
  Klick-Weiterleitung); `test_minigame_pause` prüft `can_process()`. Biene
  kleiner (60 × 44, Trefferfläche 40 × 28) und seltener (6 s Start, dann
  6,5–9,5 s). Münz-Icon im Hauptmenü größer (32 px in `HomeView`, 30 px in
  `MainMenu`).
- **Fill Flight: gezeichnete Assets & Biene (18.12.2026):** Aufbereitete
  Handzeichnungen unter `assets/ui/minigames/sprites/` (Originale unter
  `source/`): `pipe_body.png`/`pipe_cap.png` für die Röhren (Texturen statt
  Code-Rechtecke, Bodenkontakt bleibt), `bee.png` als neuer Gegner (spawnt
  zwischen Röhren, fliegt mit Röhrentempo nach links, sanftes Auf und Ab;
  Berührung = sofort Game Over), `balloon.png` in `FlightDecor` und
  `cloud_1.png`/`cloud_2.png` als langsam driftende Wolken in der
  `Clouds`-Ebene. Tests: `check_fill_flight.gd` prüft Bienen-Spawn,
  Flugrichtung und Kollision; `test_minigame_animations` prüft Wolken und
  Ballon-Node.
- **Handgezeichnete Münze (18.12.2026):** Vom Projektauftraggeber geliefertes
  Münz-PNG aufbereitet als `assets/ui/minigames/sprites/item_coin.png`
  (128×128, RGBA, Mipmaps, Original unter `source/`). Eingesetzt in der
  HUD-Münzanzeige von Fill Flight, Lemon Jump, Fill Catcher und im
  Mini-Spiele-Hub, als fallende Münze in Fill Catcher (`FallingItem.gd`) und
  als Ersatz der alten Pixelart-Münze app-weit in `assets/ui/icon_coin.png`
  (Hauptmenü/Home, Lektionen, Code-Runner, Münzbelohnung). Münz-Icons nutzen
  `FillTheme.apply_icon_filter()` bzw. `texture_filter = 4`
  (linear + Mipmaps).
- **Mini-Game-Fixes (17.12.2026):** Lemon Jump und Fill Catcher nutzen auf
  Android den Gravitationssensor mit Beschleunigungssensor-Fallback
  (`enable_accelerometer` in `project.godot`, Tiefpass, feinfühligere
  Deadzone); Fill Flight zeichnet die untere Röhre bis unter den
  Bildschirmrand, ist deutlich langsamer (160–260 px/s) und lässt nur noch
  jede 5. Röhre mit fester Frequenz/Phase schwingen (kein Positionssprung
  beim Passieren mehr). Neuer Test `tools/check_fill_flight.gd`, erweiterter
  `tools/check_lemon_jump.gd`.
- **Mini-Game-Audio mit Ardour (17.12.2026):** Drei eigene nahtlose
  Musik-Loops (`minigame_flight_loop.ogg`, `minigame_jump_loop.ogg`,
  `minigame_catcher_loop.ogg`, je −16,0 LUFS) und 20 synthetische
  Soundeffekte (`assets/audio/minigames/mg_*.ogg`) für Fill Flight, Lemon
  Jump und Fill Catcher. Stems und Mix/Export entstehen über
  `tools/generate_minigame_audio.py` in echten Ardour-9-Projekten
  (`~/FillAudioArdour`). `MusicManager.play_track()` wechselt pro Spiel den
  Loop und kehrt danach zum Lern-Loop zurück; `check_audio.gd` prüft Tracks,
  Sounds und Track-Wechsel.
- **Release 1.3.1 (17.12.2026):** versionCode 11. Enthält das Monolithen-
  Refactoring, die neuen Golden-Master-Tests, Fills Wimmelwelt, Notizblatt,
  adaptiven Wochenplan/Lernreport, bis zu vier Kinder und 15 komplett neue
  Produkt-Screenshots (1280×720, `tools/_shot_product.gd`). Builds: Web 113 MB
  permissiv (ZIP 82 MB), APK/AAB/F-Droid je 98 MB, SHA256 im dist-Ordner.
  GitHub-Tag/Release `v1.3.1`; itch.io `html5` und `android` per butler auf
  1.3.1 (Builds #2755350/#2755354); F-Droid-Metadaten auf 1.3.1/`v1.3.1`
  vorbereitet (MR/Kommentar #4891 braucht GitLab-Login).
- **Refactoring der Monolithen (17.12.2026):** Reine Aufgaben-Domänenlogik
  liegt in `src/domain/tasks/` (`TaskTypeConfig`, `TaskDefaults`,
  `TaskValidator`, `TaskAnswerCalculator`). `TaskGenerator.gd` ist eine
  Fassade; Formular, Vorschau und Sammlungs-Sidebar liegen in
  `src/parent_zone/task_generator/`. `LessonShell.gd` delegiert Aufgaben-UI
  an Handler-Familien in `src/core_ui/lesson/handlers/` (Registry:
  `LessonTaskRegistry`); Hinweis-/Text-/Sprachhelfer liegen in
  `src/core_ui/lesson/`. Persistenz: `src/autoload/storage/JsonFileStore.gd`
  und `src/autoload/save/` (`SaveStore`, `PinService`, `ProfileStore`,
  `DailyStatsStore`), `SaveManager.gd` bleibt Autoload-Fassade mit
  unverändertem Dateiformat und Test-Seams. Neue Golden-Master- und
  Vertragstests: `check_internal_contract.py`, `check_task_domain.gd`,
  `check_lesson_logic.gd`, `check_save_roundtrip.gd` (Fixtures unter
  `tools/fixtures/`). Alle bestehenden Tests blieben unverändert grün.
- **Neuer Aufgabentyp „Farben wählen“ (15.12.2026):** `color_choice` zeigt
  große Farbfelder und antwortet direkt beim Antippen (kein Prüfen-Knopf).
  Namen sind standardmäßig verdeckt, Tooltip/Accessibility und optionale
  Anzeige bleiben möglich. Eigener Farb-Editor im Eltern-Generator mit
  Palette, Richtig-Markierung, automatischer Frage „Drücke auf <Farbe>.“;
  HTML-Creator, ContentPacks und ReviewManager unterstützen den Typ.
  `data/task_types.json` und `creator/task_types.js` neu erzeugt (34 Typen);
  Test `tools/check_color_choice.gd` (in `run_checks`).
- **Bilder + Auswahl mit Zahlen (15.12.2026):** `visual_choice` nutzt im
  Eltern-Generator jetzt eine reine Zahlenauswahl (Standard 3 + 2 mit 4/5/6,
  Operator `+`, Frage „Wie viele sind es zusammen?“) ohne Bild-/Farbfelder;
  die Validierung lehnt Bild-Antworten und Nicht-Zahlen ab (außer bei `?` für
  Vergleichsaufgaben). Die LessonShell entfernt Bild-/Farb-Antworten auch bei
  alten Aufgaben und zeigt sie als Text-/Zahl-Buttons. Beim Typwechsel im
  Generator wird der passende Standardtext gesetzt, solange noch kein eigener
  Text eingegeben wurde. Test: `tools/check_visual_choice.gd` (in
  `run_checks`).
- **Diktat-Kontext (15.12.2026):** Bei Diktaten ohne eigenes `spoken` – z. B.
  aus dem Eltern-Generator, wo Kontextsatz und Lösung eingetragen werden –
  liest die Sprachausgabe jetzt **Kontext + Lösung (Diktatwort)** vor. Vorher
  fiel `_speech_text()` auf den allgemeinen Aufgabentext zurück, sodass das
  Kontextfeld trotz Label „wird mit vorgelesen“ stumm blieb. Test:
  `tools/check_dictation_context.gd` (in `run_checks`).
- **Aufgaben-Audit + scene_tap-Fix (15.12.2026):** Alle 34 Aufgabentypen
  geprüft. `tools/audit_task_types.gd` spielt 41 Interaktionsfälle in der
  LessonShell durch (u. a. alle 64 Diktat- und 51 Tastaturaufgaben, Audio,
  Drag, Memory, Sortieren, Story, Spot-Error, Trace per Touch, Rhythmus,
  Experiment, Szenario, Quellencheck, Lernquiz, Zahlenstrahl, Waage, Uhr,
  Geld); `tools/audit_task_generator.gd` prüft alle 32 wählbaren Typen plus
  Code/Wimmel im Eltern-Generator. Puzzle, Place-Parts, Code und Wimmel
  laufen über ihre vorhandenen Spezialtests. Dabei einen latenten Bug in der
  `scene_tap`-Hotspot-Variante gefunden und behoben: Bühne 720×400,
  Bild `STRETCH_SCALE`, Hotspots exakt normiert (vorher ragten sie aus dem
  620×360-Rahmen). Beide Audit-Tools sind in `run_checks`.
- **Zahlenstrahl-Aufgaben (14.12.2026):** Bei `number_line` zeigt die
  LessonShell jetzt groß die **„Aktuelle Zahl“** über dem Schieberegler an
  und aktualisiert sie beim Ziehen; darunter zeigt eine Skala Zwischenwerte.
  Der Startwert (Minimum) ist vorbelegt, „Prüfen“ sofort aktiv. Die Aufgaben
  existieren in Mathe K1 `k1_s12` „Am Zahlenstrahl“, K2 `k2_s13`
  „Interaktiv: Strahl, Waage, Uhr, Geld“, in den Mix-Abschnitten sowie in K4
  `k4_s12` „Schätzen bis 100“ (dynamisch aus `MathGenerator`, nicht als
  statische JSON). Neuer Test `tools/check_number_line.gd` (in `run_checks`).
- **Wimmelwelt – Hörsuche (17.12.2026):** Jede Wimmel-Szene hat jetzt einen
  Auftrag `Hörsuche` (`mode: "listen"`) mit je fünf natürlichen
  Suchgeräuschen (u. a. Dampflokomotive, Möwen, Buntspecht, Eule, Feuerwehr,
  Wasserrad, Filmklappe). Neuer Ton-Knopf, automatische Tonwiedergabe,
  verdeckte Zielkarten mit Ton-/Gefunden-Symbolen, freundlicher Hinweis bei
  falschem Ton, erzwungene Trefferreihenfolge und Fortschritt wie bisher.
  16 neue OGG-Dateien unter `assets/audio/wimmel/` (13× CC0, 2× CC BY-SA,
  1× Public Domain), 9 bestehende CC0-Töne wiederverwendet; Quellen,
  Urheber und Bearbeitung in `LICENSES/WIMMEL_SOUNDS.md` (neuer Eintrag im
  Credits-Bildschirm). Schema (`WimmelSchema.gd`), Validator
  (`tools/validate_wimmel.py`), Spiel (`WimmelGame.gd`) und Test
  (`tools/check_wimmel.gd`) erweitert. Katalog: 23 Aufträge, 78 Objekte.
  Details in `docs/WIMMEL_PLAN.md`.
- **Wimmelwelt – vier weitere 4K-Szenen (16.12.2026):** Siehe Punkt 12.
  „Wald und Wiese“ (Klasse 2, 15 Ziele/3 Aufträge), „Unsere Stadt“
  (Klasse 3, 13/3), „Wasser, Energie und Klima“ (Klasse 4, 13/4) und
  „Medienwerkstatt“ (Klasse 3, 16/3) sind im Katalog. Erzeugt mit
  `nano_banana_pro_4k` und der Hafen-Referenz (4 × 40 = 160 Credits;
  noch 69 Credits übrig). 4K-Quellen unter
  `docs/candidates/wimmel_{wald,stadt,klima,medien}_4k.webp`, Laufzeitfassungen
  unter `assets/wimmel/scenes/`. Alle 78 Objekte validiert und
  alle Missionen headless durchgespielt; Schriften in Stadt/Klima/Medien
  lokal retuschiert. Katalogkarten kompakter (3 + 2, alle fünf ohne Scrollen
  sichtbar). Details in `docs/WIMMEL_PLAN.md` und
  `docs/candidates/README.md`.
- **Wimmelwelt – Hafen-Szene (14.12.2026):** Siehe Punkt 12. Neue Dateien:
  `src/minigames/wimmel/*`, `src/parent_zone/WimmelEditorView.*`,
  `WimmelEditorCanvas.gd`, `src/autoload/WimmelStore.gd`,
  `data/wimmel/*`, `assets/wimmel/*`, `tools/check_wimmel.gd`,
  `tools/validate_wimmel.py`, `docs/WIMMEL_QUALITY_RECIPE.md`.
- **Audio-Standard (13.12.2026):** Musik (`settings.music_volume`) und
  Systemtöne (`settings.sfx_volume`) starten jetzt mit **20 %**. Die Regler
  im Elternbereich zeigen beim ersten Öffnen ebenfalls 20 %; Tierstimmen,
  Medien und Sprache bleiben bei ihren bisherigen Werten. Bestehende
  Spielstände behalten ihre gespeicherten Lautstärken.
- **Touch-Scroll in Editoren + Wochenreport (13.12.2026):** Der
  Aufgaben-Generator (Sammlungsliste, Formular, Vorschau), der Paket-Editor,
  die Asset-Auswahl, die Content-Paket-Liste, die Analytics-Seiten und der
  Wochenreport nutzen jetzt `TouchScrollContainer`. Damit lässt sich auch mit
  dem Finger scrollen, wenn die Geste auf Buttons, Panels, Karten oder
  Formularflächen beginnt – nicht mehr nur am Scrollbalken oder Rand. Slider,
  Textfelder und verschachtelte Scroller bleiben eigenständig bedienbar.
  Neue Tests `tools/check_task_generator_scroll.gd` und
  `tools/check_learning_report_scroll.gd` (beide in `run_checks`).
- **Release 1.3.0 (13.12.2026):** versionCode 10. Avatar-Editor mit 379
  Bausteinen, 40 Sammel-Sticker, Lernmusik und TV-Modus für die Minigames.
  GitHub-Tag/Release `v1.3.0`; itch.io `html5` und `android` per butler auf
  1.3.0 (Builds #2698905/#2698908). Web 259 MB mit Piper, permissiv 92 MB;
  APK/AAB/F-Droid je 77 MB, itch-ZIP 61 MB. Neue Store-Aufnahme der
  Minigames mit den drei Covern; F-Droid-Metadaten auf `v1.3.0` vorbereitet.
- **Lern-Musik (13.12.2026):** Neuer ruhiger Hintergrund-Loop
  **„Fill's Lernzeit“** (72 s, 80 BPM, C-Dur, nahtlos) als
  `assets/audio/music/fill_study_loop.ogg`. Vollständig synthetisch erzeugt
  mit `tools/generate_study_music.py` (Rhodes, Bass, Marimba, Fläche, leise
  Drums, Vinyl-Textur; keine Samples); MIT, Copyright (c) 2026 Fill
  contributors, Lizenztext `LICENSES/MUSIC.md` und
  `assets/audio/music/LICENSE`. Bearbeitbare MIDI-Quelle unter
  `music_source/fill_study_loop.mid` für Ardour. Neuer Autoload
  `MusicManager` mit Loop-Player, 2,5 s Fade-in und etwa 9 dB Abstand zu den
  Effekten. Elternbereich **Ton** hat jetzt den Regler **Musik**
  (`settings.music_volume`). `tools/check_audio.gd` prüft Datei, Loop-Flag,
  Länge und Regler.
- **HUD-Touchziele (12.12.2026):** Die obere Hauptmenü-Leiste ist wieder
  78 px hoch; der Führerschein-Button ist aus der HUD entfernt (erreichbar
  über Medien/Code). Sticker, Spielplatz, Wiederholen und Eltern haben
  64×64-Ziele mit weißen Kreisflächen und 12 px Abstand. Die Münzen-Pille
  wächst dynamisch (ab 84 px) und ist bei **9999** gedeckelt
  (`CoinManager.MAX_COINS`). Test: `check_home_hud.gd`.
- **Fachliche Tipps & Sprechblase (11.12.2026):** Grammatikbegriffe
  (Adjektiv, Nomen, Verb, Artikel, Fälle, Zeitformen, Satzglieder usw.)
  werden im Tipp erklärt, statt nur „Lies alle Antworten durch“ zu zeigen.
  Die Sprechblase bleibt kompakt und scrollt lange Tipps intern; der
  vollständige Text wird weiter vorgelesen. Test: `check_grammar_hints.gd`.
- **Hauptmenü-Weiter-Schild (11.12.2026):** Das „Weiter“-Schild zeigt jetzt
  Fach, Klasse und Abschnittstitel der zuletzt gestarteten regulären Lektion.
  Die Lektion wird in `SaveManager` gespeichert; das Schild aktualisiert sich bei
  jedem Wechsel ins Hauptmenü, beim App-Fokus und nach Overlays. Der
  verzögerte `HomeSignOverlay`-Aufbau überschreibt den berechneten Text nicht
  mehr. Test: `tools/check_home_next.gd`.
- **Lesson-Flow & Medien-Fix (11.12.2026):** Mehrschritt-Situationen
  (`scenario`, u. a. die beiden Medien-Fragen) bestätigen jeden Schritt mit
  **„Weiter“**; die erste Antwort wird nur markiert, der zweite Schritt
  erscheint erst nach der Bestätigung. Sortieraufgaben zeigen und lesen ihren
  Beitext (`passage`) vor; der Hinweis erklärt das Einsortieren und
  Bestätigen. Die Füllkachel „Das stimmt nicht.“ ist entfernt. Faktenbasierte
  `teach_fill`-Aufgaben tragen kein „Grund:“-Präfix mehr, sondern fragen
  „Was stimmt über …?“ oder behalten ihre ursprüngliche Frage. Sortieraufgaben
  sind kompakter (kürzerer Beitext, kleinere Körbe/Kacheln) und passen ohne
  Scrollen in die Aufgabenkarte; `check_sort_bins_layout.gd` und
  `check_task_layout.gd` sichern das ab. Die Voll-Tastatur skaliert mit der
  Bildschirmgröße; der Prüfen-Button sitzt rechts neben der Tastatur und
  überdeckt die Leertaste nicht. Sie passt bei 1280×720, 1024×600, 960×540
  und 800×480 ohne Scrollen und ohne Abschneiden
  (`check_keyboard_layout.gd`, echte SubViewports). Das Radio-Icon wurde als klar erkennbare
  96×96-Pixelart in Aseprite neu gezeichnet (`tools/radio_asset.lua`).
- **Aufgaben-Vielfalt (11.12.2026):** Die 24 Lesson-Dateien mischen jetzt
  24 statische Aufgabentypen statt 21; `experiment`, `scenario` und
  `source_check` sind erstmals mit Inhalten gefüllt. Medien-Duplikate wurden
  entfernt, Sachunterricht von 70 % `learn_quiz` auf rund 30 % gebracht,
  Deutsch/Englisch um `keyboard`, `drag`, `order`, `match_pairs`, `story`,
  `spot_error`, `trace` und `tap_rhythm` ergänzt. `LessonLoader` wählt
  typbewusst; `python3 tools/validate_lessons.py --report` zeigt die
  Verteilung. FillMath-Mix enthält zusätzlich Zahlenstrahl, Waage, Uhr, Geld
  und Streifenmodell.
- **Release 1.2.0 (10.12.2026):** versionCode 9. Der Limonaden-Garten ist der
  Startbildschirm, Medien- und Code-Führerschein sind als Wasserfarben-Reise
  mit Prüfungen und Zertifikat fertig, Fill erscheint in der neuen
  Wasserfarben-Reihe. Lizenzteilung: Code MIT, Recraft-Kunst unter Fill Art
  License 1.0 (Dateiliste `LICENSES/ART-ASSETS.md`). Neue Store-Screenshots
  01–06; `dist/fill-1.2.0/` enthält APK, AAB, F-Droid-APK, itch-ZIP und
  SHA256. GitHub-Tag/Release `v1.2.0` und itch.io (html5 + android) per butler
  aktualisiert; der html5-Channel wurde am 11.12.2026 auf den Piper-Medium-Build
  (Build #2676935) gehoben.
  F-Droid-Metadaten stehen auf `v1.2.0`; die Einreichung im GitLab
  (RFP #4891/MR) braucht weiterhin den Nutzer-Login.
- **Führerschein-MVP + Limonaden-Garten (05.12.2026):** Startbildschirm von
  Fächer-Grid auf die Garten-Szene umgestellt; den gelieferten
  Aquarell-Limonadenstand als `assets/ui/home/limonadenstand.png` eingebunden
  (Pixelart-Fassung bleibt unter `pixelart/limonadenstand/`). Der Screen wurde
  nach Feedback auf eine ruhige Aquarell-Bühne
  (`assets/ui/home/home_bg_garden.webp`, 4+1 Credits) und eine durchgängige
  HUD-Leiste umgebaut. Die schwebenden Holzschilder wurden anschließend durch
  eine **einzige Hauptmenü-Bühne**
  (`assets/ui/home/home_bg_garden_mainmenu_baked.webp`) auf Basis des
  ausgewählten Gartenbilds ersetzt; darin sind die sechs leeren Schilder, der
  Stand, Fill und das leere Weiter-Schild. Die sechs Schriften pulsieren im
  Uhrzeigersinn (Deutsch → Code → Englisch → Medien → Sachunterricht → Mathe).
  Text, Icons, Fortschritt und Klickflächen legt `HomeSignOverlay` in Godot
  über die leeren Flächen. Die Bühne ist über
  `tools/generate_home_mainmenu_stage.py` reproduzierbar. Der alte Rahmen
  (`sign_frame_wood.png`, 4+1 Credits) bleibt für andere Screens. Die
  Sprechblase ist entfernt; Fill steht geerdet mit Kontaktschatten, ist aber
  in der Bühne statisch und hat nur eine unsichtbare Klickfläche. Die
  Cheer-Pose wurde per `remove_background` freigestellt (1 Credit). Die ältere
  belebte Karte
  (`garden_bg_watercolor.webp`, 40 Credits) und Variante B bleiben als
  Alternativen. Medien- und Code-Führerschein
  mit fünf Stufen, Modulpfad, Prüfungs-Runner, Stempeln und lokalem
  Papier-Zertifikat ergänzt. Module starten gezielt ihren Abschnitt; der
  lineare Fortschritt wird dabei nicht übersprungen. Neuer Test
  `tools/check_fuehrerschein.gd`, `check_scenes` prüft 30 Szenen. Tagesziel
  steht jetzt auf 10 Aufgaben (10 Zitronen-Segmente im Garten). Asset-Plan und
  Formatentscheidung (Wasserfarben = Raster 2×/3×, SVG nur für flache
  UI/Logo-Teile) stehen in `docs/ASSET_PRODUCTION_PLAN.md`. Die aktiven
  Zertifikatspapiere liegen unter
  `assets/ui/fuehrerschein/certificate_bg_medien.webp` und
  `certificate_bg_code.webp`; der ältere Testrahmen
  `certificate_bg_recraft.png` bleibt nur Fallback.
- **Führerschein-Reise (07.12.2026):** Der Führerschein ist jetzt eine
  ruhige Wasserfarben-Reise statt einer Karten-Ansicht. Der breite, warm
  gelbe Weg mit weißen Strichen und Papier-Schatten ist von Recraft direkt in
  die Bühne gemalt; die Hintergründe zeigen nur noch Pflanzen in den Ecken,
  keine Requisiten. Gelbe erledigte Module mit Haken, violette aktuelle
  Module mit Nummer, gesperrte Papierknoten mit Schloss und eine
  Prüfungs-Flagge. Oben sitzt das Zertifikat-Emblem: grau mit Schloss, bis
  alle Module und die Prüfung geschafft sind; danach bunt und klickbar.
  Zahnrad, separate Titelzeile, Scheme-Tab und Modul-starten-Button sind
  entfernt; das aktuelle Modul startet direkt über den Kreis. Die Notiz
  unten bleibt bewusst klein. Der Klassenwechsel K0–K4 bleibt erhalten.
  Neue Assets: Pflanzen-Bühnen `bg_journey_medien/code.webp` mit von Recraft
  gemaltem Weg, farbige/graue Embleme, gelbe Knotenbasis mit abgeleiteten
  Varianten, Blattwerk und Flagge. Modul-Icons, Haken/Schloss und Deko kommen
  aus `tools/generate_fuehrerschein_icons.py`; die Knotenkurve wird mit
  `tools/extract_fuehrerschein_paths.py` aus den weißen Strichen gelesen. Die
  Zertifikatspapiere
  `certificate_bg_medien.webp` und `certificate_bg_code.webp` ersetzen den
  Recraft-Testrahmen, der nur noch Fallback ist. Neue Checks prüfen
  Klassenwechsel, Sperren, Prüfungs-Flagge und Emblem-Klick.
- Release 1.1.0 (03.12.2026): versionCode 8; neuer Aufgabentyp `size_tap`
  („Groß, klein, dick, dünn“), Programmieren ab Klasse 0 mit „Tippe den Weg“
  (`tap_path`), Wasser/Eis/Sprungstein als Felder und vier neue
  Vorschul-Abschnitte plus „Der Fluss“ in Klasse 1. Gesamtstand 2.142
  Aufgaben in 187 Abschnitten (Code 338/29, Sach 349/34). Signierte APK/AAB,
  F-Droid-APK und itch-Web-ZIP unter `dist/fill-1.1.0/`; alle Checks grün.
- Release 1.0.6 (01.12.2026): versionCode 7; 16 neue Obst-/Gemüsebilder
  (96×96, `.aseprite`-Quellen), Bildkacheln in den Obst/Gemüse-Sortieraufgaben
  und eine neue Sortieraufgabe in Deutsch K2. Bildbibliothek 159 Bilder,
  Gesamtstand 2.080 Aufgaben in 181 Abschnitten. Signierte APK/AAB, F-Droid-APK
  und itch-Web-ZIP unter `dist/fill-1.0.6/`; GitHub-Release `v1.0.6` und
  itch.io aktualisiert; alle Checks grün.
- Neu: `MAINTENANCE.md` als Abhakliste für Aktualisierung, Release und Uploads;
  `tools/check_docs_sync.py` prüft Version, Zähler und Screenshot-Kopien
  (in `tools/run_checks.sh` und CI).
- Release 1.0.5 (30.11.2026): versionCode 6; neuer Aufgabentyp `puzzle`
  (Zahlenhaus, fehlende Zahl, Uhrzeit, Nachspuren, Geräusch zu Bild),
  acht neue Mathe-Abschnitte, Deutsch „Tierstimmen ziehen“ und
  Generator-Live-Vorschau. Signierte APK/AAB (je 29 MB), F-Droid-APK und
  itch-Web-ZIP (13 MB) unter `dist/fill-1.0.5/`; alle Checks grün.
- **Puzzle-Pakete + Tippziele (30.11.2026):** `ContentPacks` akzeptiert den
  Aufgabentyp `puzzle` jetzt auch im Paketimport und im Generator-Export
  (`tools/check_content_packs.gd` deckt beides ab). Der Zahlenblock schrumpft
  nicht mehr unter 56 px pro Taste, Uhr-Antworten sind 64 px hoch;
  `tools/check_puzzle.gd` prüft zusätzlich Antwortabgabe, Tippzielhöhen und das
  Layout bei 1280×720. Doku auf 60 %-Regel und Version 1.0.4 gebracht.
- **Layout-Fix Aufgabenkarte (30.11.2026):** Die `puzzle`-Karte wuchs durch
  eine Rückkopplung in `_sync_input_host_height` über den ganzen Bildschirm
  und verdeckte Kopfzeile, Seitenleiste und Ziel-Leiste. Die verfügbare Höhe
  wird jetzt aus der festen Shell-Größe (nicht aus `column.size.y`) berechnet,
  die Karte bleibt auf `min(Inhalt, verfügbar)` begrenzt und der Eingabe-Host
  dehnt sich nicht mehr vertikal aus. `tools/check_puzzle.gd` prüft die Grenzen
  für alle fünf Puzzle-Arten bei 1280×800; Regel in `ARCHITECTURE.md`.
- **Neu: Aufgabentyp `place_parts` („An die richtige Stelle“, 29.11.2026).**
  Kindgerechtes Bildpuzzle: Teile per Drag-and-Drop oder Antippen in
  markierte Felder setzen, mit Schattenbildern, großen Touch-Zielen,
  Vorbelegung (`prefilled`), „Warum?“-Erklärung und eigener Lösungsansicht.
  Neue Controls `PlacementBoard`, `PlacementSlot`, `PlacementPiece`; Einbau in
  `LessonShell`, Validator, ContentPacks und Aufgaben-Generator (JSON-Felder).
  Fünf neue Sach-Abschnitte: Schneemann (K0), Körperteile (K1), Organe (K2),
  Auto-Teile (K3), Computer/Programmieren (K4); 21 Aufgaben insgesamt.
  Eigene Boards/Teile unter `assets/ui/place/` (reproduzierbar über
  `tools/generate_place_assets.py`), Inhalte über
  `tools/author_place_sections.py`, Test `tools/check_placement.gd`.
  **Zielfeld-Fokus:** Bei ausgewähltem/gezogenem Teil bleiben nur passende,
  freie Felder aktiv; alle anderen werden gedimmt und ignorieren Eingaben.
  Das macht den Schneemann-Kopf trotz benachbarter Hut-/Nasen-Trefferflächen
  erreichbar und gilt für alle Boards.
  Austauschbare Teile: `place_parts` unterstützt `value`-Gruppen (z. B. beide
  Arme = „Arm“, beide Beine = „Bein“); gleiche Werte dürfen beliebig in den
  passenden Feldern getauscht werden.
- **Eigener Medien-Regler (29.11.2026):** Tierstimmen und `audio_path`-Aufgaben
  nutzen jetzt `settings.media_volume` statt `settings.sfx_volume`. Im
  Elternbereich unter **Ton** gibt es dafür den Regler **Medien** mit
  Tierstimmen-Probe; Systemtöne und Sprache bleiben unabhängig.
  `SFXManager.set_media_volume`/`get_media_volume`, Save-Default 1.0,
  Test `tools/check_audio.gd`.
- Release 1.0.4 (29.11.2026): versionCode 5; neuer Aufgabentyp `place_parts`
  und eigener Medien-Regler. Web- und Android-Artefakte unter
  `dist/fill-1.0.4/`; GitHub-Tag `v1.0.4`, itch.io aktualisiert.
- Release 1.0.3 (29.11.2026): versionCode 4; signierte APK/AAB (je 29 MB),
  F-Droid-APK (29 MB) und itch-Web-ZIP (13 MB) unter `dist/fill-1.0.3/`,
  Prüfsummen und Signaturen kontrolliert.
- Assets (29.11.2026): sechs Fächer-Icons neu gezeichnet (140×140 px,
  Aseprite-Quellen 70×70) und der Pinguin (96×96) in die Bildbibliothek
  aufgenommen (`data/picture_index.json`, 143 Bilder). `creator/images.js`
  neu erzeugt; Exportfilter schließt jetzt `dist/` aus; `main.tscn` ohne
  1-px-Versatz gespeichert (Godot-4.7-`unique_id`).
- Pinguin in Inhalte eingebunden: Deutsch K0 „Tiere erkennen“/„Tiere ziehen“,
  Englisch K1 „Animals“ und Sachunterricht K1 „Tiere & Lebensräume“.
- Assets (01.12.2026): 16 Obst-/Gemüsemotive (Kirsche, Pfirsich, Zitrone,
  Paprika, Aubergine, Ananas, Kiwi, Mais, Gurke, Brokkoli, Zwiebel, Kürbis,
  Radieschen, Himbeere, Heidelbeere, Pflaume) als 96×96-Pixelart mit
  `.aseprite`-Quelle ergänzt (`tools/generate_essen_assets.py`,
  Bildbibliothek jetzt 159 Bilder). Zwei Deutsch-K2-Sortieraufgaben zeigen
  Bildkacheln, eine neue Aufgabe nutzt sechs der neuen Motive.
- Doku-Zahlen abgeglichen: 2.019 Aufgaben in 175 Abschnitten
  (Deutsch 701, Englisch 483, Code 288, Sach 287, Medien 260); Abschnitts-
  zahlen in `ARCHITECTURE.md` und `FEATURES.md` korrigiert.
- CI stabilisiert: `creator/images.js` enthält kein Tagesdatum mehr; der
  Generator ist deterministisch, `tools/run_checks.sh` bleibt grün.
- Lesson-Header ist jetzt über ▲/▼ ausblendbar (Safe-Area-aware); die
  Memory-Karten haben für reine Bildkarten Tooltip/`accessibility_name`.
- Musik-Regler aus dem Elternbereich entfernt (keine Musik vorhanden);
  `settings.music_volume` bleibt im Save-Schema.
- Deutsch: K1-Diktate und K2-Rechtschreibsektionen prüfen jetzt
  Groß-/Kleinschreibung (`case_sensitive`), inkl. Hinweis im Prompt.
- Englisch K1: neue Section „Days of the week“ inkl. Sunday (10 Aufgaben).
- Hauptmenü aufgeräumt: sechs Fächer in einer Reihe (breite Screens),
  Untertitel nur noch im Tooltip, reduzierte Sidebar (kein Quest/„Alle
  Sticker“), kompakter Wiederholen-Button, zweizeiliger Tagesring-Text und
  klickbare Sprechblase statt separatem Vorlesen-Button.
- Content-Paket-Import weist auf vertrauenswürdige Quellen hin; README
  präzisiert Browser-/System-TTS und die PIN als Kindersperre.
- Paket-Editor im Elternbereich: importierte Content-Pakete unter
  Zusatzinhalte → Bearbeiten öffnen, Aufgaben ändern/ergänzen/löschen,
  lokal speichern (`PackEditorView`, `ContentPacks.get_pack`).
- Fill Content Creator: eigenständiges Browser-Tool (`creator/index.html`)
  mit Formular, Live-Vorschau und `.fillpack`-Export; keine Installation,
  kein Netzwerk. Anleitung: `creator/README.md`.
- Aufgaben-Generator exportiert Sammlungen jetzt als `.fillpack.json`
  (`ContentPacks.build_pack_from_section`/`save_pack_to`, Desktop-Dateidialog,
  Android-Downloads, Web-Download); fertige Pakete können als
  `data/content_packs/<pack_id>.json` ins Repo und über den Tag-Workflow
  veröffentlicht werden.
- Content-Release-Wege dokumentiert und automatisiert:
  `tools/release_content_pack.sh`, `tools/bump_app_version.sh`,
  `.github/workflows/content-release.yml` (GitHub-Release per
  `content-<pack_id>@<version>`-Tag) und `CONTENT_UPDATES.md` §5
  (Git vs. Play Store).
- Content-Update-Strategie umgesetzt: `ContentPacks`-Autoload, Import-UI
  (`ContentPacksView`), Offline-Paketformat v1, Overrides per Abschnitts-ID,
  `tools/build_content_pack.py`, `tools/check_content_packs.gd` und
  `CONTENT_UPDATES.md` (Workflow, Verteilung, Rollback, Sicherheit).
  Im Browser getestet: Import per Dateiauswahl (FileReader), Liste, Entfernen;
  `pack_id`/Abschnitts-IDs gegen Pfad-Traversal gehärtet.
- P1 Sicherheit: Eltern-PIN als PBKDF2-HMAC-SHA256 (50.000 Runden) mit Salt;
  Migration alter Klartext-PINs; Fehlversuch-Sperre (5 Versuche, 30 s bis
  5 min); Fallback beim atomaren Speichern überschreibt nie den alten Stand,
  sondern stellt das Backup wieder her und lässt `.tmp` für den nächsten Start.
- P1 Tests/CI: `tools/check_save.gd` (PIN, Migration, Sperre, Backup),
  `tools/check_scenes.gd` (25 Szenen), `tools/run_checks.sh` und
  `.github/workflows/ci.yml`. Alle Läufe grün.
- P1 Barrierefreiheit: „Bewegung reduzieren“ (GameFx, RewardCoin, PIN-Shake,
  ComingSoon), „Aufgaben vorlesen“ (autoplay, Standard aus) und
  Pausen-Erinnerung (10/15/20/30 min, Banner oben, nicht blockierend).
- P1 Performance: Piper-Stimmen werden erst nach der ersten Interaktion
  vorgeladen (vorher 109 MB beim Seitenstart); der permissive Build fragt
  keine Piper-Dateien mehr an.
- Bugfix: Englisch/Code klemmen die Klassenstufe jetzt auf den unterstützten
  Bereich (keine `english_k0.json`-Warnung mehr in der Vorschule).
- Lizenz-/Credits-Bildschirm: `src/core_ui/CreditsView.tscn/.gd`, erreichbar
  über Elternbereich → „Über Fill & Lizenzen“. Zwei Reiter (Über Fill /
  Lizenztexte), Versionsnummer aus `application/config/version`,
  vollständige Texte aus `res://LICENSES/` + `LICENSE` + `THIRD-PARTY-NOTICES.md`.
  Zusätzlich „Kontakt & Rechtliches“ mit GitHub-Issues, Datenschutz-URL und
  Quellcode (Buttons öffnen den Browser; nur im Elternbereich).
  Rauchtest: `godot --headless --path . --script res://tools/check_credits.gd`.
- Exportfilter um `LICENSE`, `NOTICE` und `LICENSES/*` erweitert
  (Web/APK/AAB/F-Droid), damit der Credits-Screen die MIT-Lizenz, die Fill Art
  License 1.0 und die Kunst-Asset-Herkunft auch in Builds lesen kann.
- `tools/build_web.sh`: Timeout ist kein Fehler mehr, wenn `index.html`,
  `index.js`, `index.pck` und `index.wasm` frisch geschrieben wurden.
- Web-Export-Hänger nicht reproduzierbar (2–3 s, Exit 0, auch bei laufendem
  Editor); Piper im Chromium getestet (DE 63.532 B, EN 83.500 B, 0 Fehler).
- `RELEASE.md` (P0-Abhakliste), `ASSET_PROVENANCE.md` (Herkunftsnachweis),
  `tools/build_android_release.sh`, `tools/create_release_keystore.sh`,
  `tools/install_android_template.sh`.
- Mathe-Texte: Zahlen über 20 werden in Aufgaben und Vorlesetexten als
  Ziffern ausgegeben (Zahlen bis 20 bleiben ausgeschrieben); Uhrzeiten,
  Preise mit großen Cent-Beträgen und Einheiten bleiben dadurch lesbar.
- Aufgaben-Generator im Elternbereich: eigener An/Aus-Schalter, Sammlungen pro
  Fach/Klasse, Aufgabeneditor für alle Lesson-Typen + FillCode, Asset-Picker,
  eigene JSON-Dateien unter `user://generated_lessons/`, Einzel-Löschen und
  Einbindung in LessonLoader/MathRunner/CodeLessonLoader/ReviewManager
  (`TaskLibrary`, `TaskGenerator`, `AssetPicker`).
- Mini-Games auf Touch-/Android-Niveau ausgebaut: eigene Bühnen (Sonne,
  Ballon, Garten, Marktstand), Tutorial-Karten mit animierten Gesten,
  TTS-Vorlesen, Medaillen-Icons, Herzen/Zeitbalken, Safe-Area,
  Android-Zurück, Auto-Pause und `MinigameHubScreen` als Rückweg.
- Minigame-Hub: echte Gameplay-Screenshots als 16:9-Kartenbilder,
  spielspezifische Icons als Fallback, Vorlesen-Button, „Öffnen“ statt
  doppeltem Münz-Button, weicher Hintergrund.
- Web-Build neu exportiert (permissiv ohne Piper, `FILL_NO_PIPER=1`), damit
  die neue Mini-Game-UI auch im Browser getestet werden kann.
- Deutsch stark erweitert: Anlaute, Silben, Reime, Bild-Wort-Zuordnung,
  Kontext-Diktate, Satz-Drag, Wortarten/-familien, Leseverstehen
- `LessonShell.gd`: Bild-Choice (4 Bilder nebeneinander), Bild-Drag,
  ein Vorlese-Button für Diktate (Kontext + Wort)
- `DragTile.gd`: Text-/Bild-Tiles inkl. Bild-Drag-Preview
- `FillTheme.gd`: NotoSans + Symbol-/Math-Fallbacks (behebt fehlende `− ← ✓`
  im Web); `allow_system_fallback=false`
- `TTSManager.gd`: optionales Piper-Paket (`user://piper` → `res://assets/tts/piper`),
  Settings-Toggle `neural_voice_enabled`, Browser-Stimme als Standard im Web;
  englische Stimme auf `en_GB-cori-high` (public domain) gewechselt
- Lizenzlage bereinigt: espeak-ng/Piper/Modelle aus dem Repo (`.gitignore`),
  `LICENSES/` + `THIRD-PARTY-NOTICES.md`, Export schließt Referenzbilder aus
- `MathGenerator.gd`: ASCII-Minus im Prompt
- Web-TTS-Assets: `assets/tts/web/`, Build-Helfer `tools/build_web.sh`
- Web-Export `index.html` enthält `<script src="tts-assets/fill_tts.js">` über
  `html/head_include` im Export-Preset
- WP01: `tools/validate_lessons.py` (nur Python-Stdlib) prüft alle Lesson-JSONs,
  IDs/Pfade/Typen und die Code-BFS-Semantik; Laufzeit ~0,07 s, aktuell
  **0 Fehler / 28 Warnungen** (nur Loop-Hinweise).
- WP02: `LessonLoader` und `CodeLessonLoader` mischen Choice-Optionen
  (außer `shuffle: false`), mischen Aufgaben (außer `section.ordered: true`) und
  ziehen aus Pools >10 zufällig 10; Code wird nach `level` sortiert.
  `de_k0_s03_t05` (Silben 2/3/4) bleibt fest geordnet.
- WP03: `section_progress[subject][grade]` im SaveManager inkl. Merge für alte
  Saves; `get_section_index`/`advance_section`. Deutsch/English/Code wählen den
  Abschnitt pro Klasse und wrappen; Erfolg (≥6/10) erhöht den Index, Fehler
  nicht. Math bleibt bis WP11 generativ, speichert aber den Index über die Basis.
- WP04: LessonShell unterstützt `prompt_image` (96 px, Nearest), scrollbare
  `passage` (22 px, Vorlesen inklusive), Farbfeld-Choices (`color`/`hide_label`),
  `visual_choice` sowie `visual_numpad` als Einzelgruppe. Layout 1280×720 geprüft.
- WP05: LessonShell wählt die TTS-Sprache pro Aufruf (Prompt/Passage/Kontext de,
  Diktat/Audio über `spoken_language`, Choices/Drag über `choice_language`);
  LessonLoader übernimmt `language` in jede Aufgabe. Linux-Piper und Web-Piper-WASM
  haben jetzt Deutsch + Englisch (englische Stimme lazy). Web-Build mit
  Piper-Paket ca. 270 MB, ohne Paket 41 MB.
- WP06: `FullKeyboardUI` mit ⇧ (einmal groß, Doppeltipp = feststellen, ≥64 px),
  Großbuchstaben-Anzeige und erweitertem Zeichensatz; `case_sensitive` in
  LessonControllerBase (ß=ss bleibt) inkl. Vererbung vom Abschnitt über den
  LessonLoader. Bestand bleibt standardmäßig case-insensitiv.
- WP07: Neuer Aufgabentyp `order`: gemischte DragTiles, Slot-Reihe mit Antippen/
  Zurücklegen und Drag-and-Drop, Antwort über `joiner`, max. 6 Kacheln;
  DropZone um order-Slots erweitert; Validator kannte `order` bereits.
- WP08: 40 neue 96×96-Bilder (8 Tiere, 6 Essen, 17 Dinge, 2 Schule, 3 Körper,
  4 Formen) als `.aseprite` + `.png`; `data/picture_index.json` mit allen
  48 Bildern (8 alte Tiere + 40 neue). Aseprite-Lint: 0 losgelöste/lone Pixel
  (Teddy: 3 bewusste Detailpixel); Validator 0 Fehler (damals 56 Warnungen);
  Godot-Import 40 Assets, Headless-Start fehlerfrei.
- WP10: Mathe-Sofortkorrekturen. Die verwirrende Frage „Wie viele Ecken und
  Kanten … zusammen?“ ist entfernt; ebene Figuren fragen nur noch getrennt nach
  „Ecken“ oder „Seiten“, der Kreis wird nicht gezählt. Klasse 1 zeigt Uhrzeiten
  nur mit :00/:30 und rechnet in 30-/60-Minuten-Schritten; Mal/Geteilt bleibt
  überall bei maximal 10 × 10. Geometrie: K0 nur Formen erkennen, K1 Ecken/
  Seiten, K2+ erst mit den späteren Themen (K3-Körper in WP13). 200 Aufgaben je
  Klasse geprüft, keine alten Formulierungen.
- WP11–WP13: `MathGenerator.CURRICULUM` mit 55 Abschnitten (K0–K4), 10
  Aufgaben je Abschnitt aus den Abschnittsthemen, Mix-Abschnitte, `section_title`
  in jeder Aufgabe; `MathRunner` nutzt `section_progress`. `tools/check_math.gd`
  prüft 2.750 Durchläufe/27.500 Aufgaben ohne Fehler.
- WP14–WP19: Deutsch auf 48 Abschnitte/588 Aufgaben erweitert und bereinigt:
  keine Deutsch-Dublettenwarnungen mehr, K0-Anlaute/Silben/Reime/Farben/
  Buchstaben, K1 O/I/U/Silben-Order/Nomen/Sätze/Bild-Diktat, K2 Doppelmitlaute/
  ck-tz/Artikel/Plural/Satzzeichen/ABC/Kurztexte, K3 Verlängern/Ableiten/
  Dehnungs-h/Zeitformen/Komposita/Steigern/wörtliche Rede/Sachtexte, K4
  das/dass/s-ss-ß/Satzglieder/Fälle/Perfekt-Futur/Kommas/Wortfelder/lange Texte.
- WP20–WP23: Englisch auf 28 Abschnitte/336 Aufgaben erweitert; K1/K2
  Höraufträge mit englischer TTS, Bildern/Farbfeldern, K3/K4 Lesen, Order,
  Questions, Reading, Spelling; Stufe-B-Bilder in den Pools.
- WP24: Code auf 20 Abschnitte/240 Aufgaben erweitert; neue Section-Pools auf
  12; Validator prüft Lösbarkeit, Debug-Startprogramme lösen nicht.
- WP09/WP26: 56 Stufe-B-Motive (4 Tiere, 13 Essen, 16 Dinge, 6 Schule, 7 Körper,
  6 Wetter, 4 Formen), Index 104; Aseprite-Lint 0 losgelöste/lone Pixel;
  Godot-Import 56 Assets; alle JSON-Abschnitte mindestens 12 Aufgaben.
- WP28: Abschlussprüfung: Validator 0 Fehler/28 Loop-Hinweise, `check_math`
  27.500 Aufgaben grün, Headless-Start grün, Web-Build 268 MB und
  Android-Debug-APK 41 MB gebaut; Doku/Pläne aktualisiert.
- Diktat-Kontexte: 144 Kontextsätze ergänzt (120 Deutsch, 24 Englisch); der
  Vorlese-Button liest **Kontext + Wort** in einem Schritt;
  Diktatsprache folgt jetzt dem Fach (Deutsch `de`, Englisch `en`). Das frühere
  „Ost“ wurde zu „Obst“ (kindgerechter).
- FillCode-Lehrpfad neu: 4×5 Abschnitte à 12 Aufgaben (240 Level), Progression
  Sequenz → Drehen → Ecken → Schleife → Debug; ab Kl. 2 Hindernisse/Sammeln/
  Sparprogramm, Kl. 3 lange Wege/Sammeln+Schleife/2 Fehler, Kl. 4 Labyrinth/
  Sammelpfad/Debug/enge Limits. Orientierung: Code.org CS Fundamentals und
  Bee-Bot/DTH. Validator: 0 Fehler/0 Warnungen.
- Rechtschreib-/Artikel-Audit: 356k-Wörterliste + manuelle Prüfung; alle
  Wortdiktat-Kontexte enthalten das Zielwort; Artikel der Bildliste und der
  Artikelaufgaben geprüft. Verbleibende Auffälligkeiten sind bewusste
  Distraktoren (z. B. „Fens-ter“, „gehn“, „HofSchul“) oder gültige Nebenformen
  („der Drohn“). „das Haar“ bleibt korrekt (Plural „die Haare“).
- Mini-Game-Überarbeitung: gemeinsame `src/minigames/shared/` (GameFx, CloudPuff,
  PickupStar) mit Partikeln, Screenshake, Flash, Pause-Overlay (Esc/P,
  `get_tree().paused`), 3-2-1-Countdown und Medaillen. Fill Flight: ruhigerer
  Start, Sammel-Zitronen, Trail, Sonne/Hügel. Lemon Jump: Sterne, perfekte
  Landungen, Federplattformen, Meilensteine, Wolken-Parallaxe, runde Plattformen.
  Fill Catcher: Combo ×5, Fieber-Modus, goldene Zitrone (+Leben), Objekt-Glow/
  Wobble, Theke/Sonne/Wolken. Alle drei mit „Neuer Bestwert!“ und Pause.
- Textzahlen: „1“ in Fließtexten/UI grammatikalisch ersetzt (1 Elefant → ein
  Elefant, 1 Zitrone → eine Zitrone, 1 Münze → eine Münze, Füge einen Elefanten,
  Aufgabe 1 → Aufgabe eins, Noch ein Befehl, Noch einen Stern). IDs und
  Antworten bleiben Ziffern; die Sachaufgaben-Zahlen beginnen bei 2.
- Sachaufgaben-Difficulty-Pass: K2–K4 deutlich angehoben (K2 Übertrag/Borgen,
  Zwei-Schritt, Wechselgeld, Teilen; K3 dreistellige Zwei-Schritt-Aufgaben,
  Division mit Rest, Längen/Gewicht/Zeit; K4 Rabatt, Bus-Rundung, Durchschnitt,
  Zaun, km/m, 2×2-Multiplikation, Brüche, Budget, Skalierung). K1 bleibt
  altersgerecht einstufig im ZR 20. Zusätzlich Unit-Lokalisierungsbug behoben,
  der „läuft“ zu „Literäuft“ machen konnte.
- Numpad-Layout: `NumpadUI.apply_fit()` skaliert Tasten/Tastatur bei
  zweizeiligen oder langen Mathe-Prompts (0,68–1,0) anhand der freien Höhe;
  LessonShell misst Karte + Viewport und verhindert das Hinausschieben unter
  den Bildschirmrand (auch bei `visual_numpad` mit Bild-Gleichung).
- Interaktions-P0: Neue Task-Typen `match_pairs`, `memory`, `sort_bins`,
  `scene_tap`, `story`, `spot_error`, `teach_fill`, `number_line`, `balance`,
  `bar_model`, `clock_set`, `money_pay`, `trace`, `tap_rhythm` in LessonShell,
  Validator und (teilweise) MathGenerator; englische Tastatur (QWERTY,
  `max_length`), Toleranz-Check im Controller, `prompt_language`.
- Englisch-Prototyp: 10 neue Abschnitte/120 Aufgaben (Phonics, TPR, Memory,
  Sight Words, Satzbau, Story, a/an, Reading: Why?, Write & Explain).
- Interaktive Mathe: K2 „Interaktiv: Strahl, Waage, Uhr, Geld“, K3
  „Streifenmodell“; check_math 31.500 Aufgaben grün.
- Sticker/Quests: `RewardManager` (Autoload) mit `stickers`, `weekly_quest`,
  `weekly_stats`; ein Sticker pro Abschnitt, drei Abschnitte/Woche →
  Bonus-Sticker + Münze; `StickerAlbum` (Stern im Hauptmenü), Wochenzeile im
  Elternbereich. Review-Antworten zählen in die Wochenstatistik.
- Review/Spacing: `ReviewManager` (Autoload) mit `review_queue` und Intervallen
  1/3/7/14/30 Tage; `LessonControllerBase` meldet Ergebnisse, ReviewRunner
  (LessonShell) spielt fällige JSON-Aufgaben fächerübergreifend, Hauptmenü-Button
  „Wiederholen (n)“, Eltern-Stat „Wiederholen“.
- CodeRunner-P0b: `parsons`, `predict`, `trace_path` und `modify` (Debug-Alias)
  inkl. Loader/Validator; neue K2-Section „Programm-Puzzle“ (6 Parsons,
  3 Vorhersagen, 3 Weg-Tippen).
- Trace-Aufgaben: Erfolg bei 45 % der Wegpunkte innerhalb 0,22 (statt
  0,65/0,16); nur der graue Buchstabe dient als Vorlage (kein zusätzlicher
  Guide-Pfad/Startpunkt). „Fertig“ bei zu wenig Tinte markiert nicht mehr
  sofort falsch, sondern zeigt „Spure weiter“; Löschen setzt den Hinweis zurück.
- Prompt-Cleanup FillMedien/FillSach: Abschnitts-/Klassen-Einleitungen wie
  „K3 Quellen prüfen:“ entfernt; Sachkunde ohne Abschnittsklammer. Memory-,
  Tipp-, Szenario-, Quellen-Check- und Experiment-Aufgaben entfernt, weil sie
  zwei Antworten am Stück verlangten oder verneint waren. Lernkarten-Quiz
  (`learn_quiz`) mit seitlichem „Wissen“-Button: Quizfrage direkt im Zentrum,
  Merksätze im Popup als separate Vorlese-Buttons und automatisch beim Öffnen
  vorgelesen; der Haupt-Vorlese-Button liest nur die aktuelle Frage. Generator-
  Vorschau und Creator zeigen Titel und Merksätze direkt an. Pro Abschnitt 10 gemischte Aufgaben.
  Duplikatprüfung zählt pro Abschnitt.
- Fehlerdialog in LessonShell-Fächern: Nach einer falschen Antwort erscheint
  die Auswahl „Neuer Versuch“, „Richtige Lösung anzeigen“ (zeigt die Lösung,
  bleibt bis zum eigenen Klick auf „Weiter“) oder „Weiter“. ReviewRunner
  nutzt denselben Dialog; die Lösung wird nicht als richtig gewertet.
- P0–P8 neue Fächer: **FillSach** (28 Abschnitte/280 Aufgaben) und
  **FillMedien** (26/260) inkl. SubjectRegistry, Runner, JSONs, Icons,
  Validator, Review/Sticker, Elternanalyse. MainMenu 3×2; 15 neue
  Medien-/Forschungs-Icons. Gesamt 2.002 JSON-Aufgaben, Validator 0/0,
  check_math 31.500. Lernkarten-Quiz (`learn_quiz`) mit seitlichem
  „Wissen“-Button: Quizfrage direkt im Zentrum, Merksätze im Popup als
  separate Vorlese-Buttons; Haupt-Vorlesen liest nur die aktuelle Frage.
- P2-Abschluss: Deutsch +3 Abschnitte (Anlaut-Memory, Buchstaben nachspuren,
  Fälle im Satz), Mathe +6 interaktive Abschnitte, Code +3 Sections, neue
  Bildkategorien Kleidung/Berufe/Gefühle/Räume (23 Einträge, 6 neue Berufe-
  PNGs) und Englisch-Section „Clothes, Jobs & Feelings“. Validator 0/0,
  check_math 31.500 Aufgaben.
- Adaptive Mathe: `MathGenerator.difficulty` (0,8–1,15) aus der Erfolgsquote
  skaliert Zahlenräume, Faktoren, Preise, Streifen-Teile und Zahlenstrahl sanft;
  Review/Spacing, Sticker/Quests und Wochenreport sind umgesetzt.
- Tierstimmen (26.11.2026): 17 Aufnahmen in `assets/audio/animals/` (14× CC0,
  1× Public Domain, 2× CC BY), Manifest `data/animal_sounds.json`, API
  `SFXManager.play_animal("<id>")` / `has_animal(id)`, Import über Godot
  geprüft (17/17 laden). Credits unter **Über Fill & Lizenzen → Tierstimmen**,
  Herkunft in `LICENSES/ANIMAL-SOUNDS.md`. Fisch, Schnecke und Maus haben
  bewusst keinen Ton (keine hörbare Lautäußerung bzw. Ultraschall).
  In Aufgaben: `type: "audio"` + `animal: "<id>"` (`AnimalSounds`-Autoload,
  Button „Tierstimme anhören“), enthalten in `de_k0_s01`, `en_k1_s01`,
  `su_k0_s03`, `su_k1_s02`; auswählbar im Aufgaben-Generator (Elternbereich),
  im Paket-Editor und im Web-Creator („Tierstimme“, 4 Bilder per Klick).
- Geräusche (10.12.2026): 18 weitere CC0-Aufnahmen in `assets/audio/sounds/`
  (BigSoundBank: Auto, Fahrrad, Schiff, Feuerwehr-Sirene, Traktor, Flugzeug,
  Herzschlag, Gewitter, Regen, Wind, Handy, Uhr, Schlüssel, Kanne, Ball,
  Radio, Haustür-Klingel, Computer-Tastatur). Manifest und `AnimalSounds`
  führen Kategorien und Bildpfade; bei Nicht-Tieren heißt der Button
  „Geräusch anhören“. Lizenz: `LICENSES/SOUNDS.md`. Der Creator gruppiert
  beide Auswahlen (Tierstimme und Puzzle „Geräusch zu Bild“) nach Tieren,
  Fahrzeugen, Berufen, Natur und Alltag.
- Audio-Einstellungen: Elternbereich hat jetzt getrennte Lautstärkeregler für
  Systemtöne (`settings.sfx_volume`) und Sprache (`settings.tts_volume`), inkl.
  Prozentanzeige sowie SFX-/Sprach-Probe beim Loslassen. TTS-Lautstärke wirkt auf
  Piper/Web-Wrapper, Browser-Speech und den System-TTS-Parameter (`spd-say -i`,
  Android-Volume). Damals wurde der unfertige Musik-Regler zugunsten einer
  klaren Tonkarte entfernt; seit dem 13.12.2026 gibt es den fertigen
  Lern-Loop und den Regler **Musik** wieder. Die dekorative SideMascot-Leiste
  im Elternbereich entfiel zugunsten der Tonkarte; Fill bleibt im Header.
- Inhalts-/UI-Audit: K0-Bildaufgaben nutzen jetzt den Akkusativ
  („Drücke auf den Elefanten/Löwen/Hasen/Affen“, „Ziehe den …“), K2-Mehrzahl
  „eine Maus/Hand/Blume“, eindeutige K4-Fall-/Kommaaufgaben, großgeschriebene
  Satzantworten und korrigierte Kleinigkeiten (Zahl Sieben, Wichtiges, Iah,
  Schule/Sonne als Grundwort, saisonale Fragen). Diktate haben nur noch einen
  Vorlese-Button (Kontext + Wort). `validate_lessons.py` prüft zusätzlich
  Artikel/Gender, schwache Nomen, Akkusativ-Templates und deutsche
  Anführungszeichen; 0 Fehler/0 Warnungen.
- Skalierung/Positionierung: neuer Autoload `LayoutManager` öffnet das
  Desktop-Fenster mit 90 % des nutzbaren Bildschirms, zentriert und mindestens
  960×540; äußere Ränder wachsen mit dem Fenster (18–56 px), Android/iOS
  bekommen Safe-Area-Insets. Basis bleibt 1280×720 (`canvas_items`/`expand`,
  Rendering in voller Displayauflösung); markiert sind MainMenu, GradeSelector,
  MinigameHub, ParentDashboard sowie LessonShell (nur Safe Area). Geprüft bei
  1280×720, 1024×768, 1920×800 und 1728×1044.
- Elternbereich-Layout: Der Inhalt war 846 px hoch und wurde bei 720 px
  zentriert, wodurch das Fill-Bild oben abgeschnitten war. Seitenleiste
  kompakter (Maskottchen 104 px, kleinere Abstände/Ränder/Schriften), jetzt
  exakt 720 px; Kopf und Sprachblase vollständig sichtbar.
- Elternbereich-Scrollen (28.11.2026): `SideScroll` und die Credits-Info nutzen
  `TouchScrollContainer` (`src/core_ui/TouchScrollContainer.gd`). Drag startet
  auch auf Buttons/Panels, `scroll_deadzone=12` (global
  `gui/common/default_scroll_deadzone`) trennt Tipp und Scrollen; Slider,
  Textfelder und verschachtelte Scroller bleiben STOP. Dynamisch ergänzte
  Karten (z. B. „Barrierefreiheit“) werden über `child_entered_tree` erfasst.
  Test:
  `FILL_SAVE_DIR=/tmp/fill tools/check_parent_scroll.gd` (in `run_checks`).
- Zahlwörter: Alle Zahlen in Mathe-Prompts außer reinen Rechenaufgaben
  (Grundrechenarten, schriftliches Rechnen, Überschlagen) stehen jetzt als
  deutsche Zahlwörter: Uhrzeiten („Es ist drei Uhr dreißig“), Geld („einen Euro
  fünfzig Cent“, „neunzig Cent“), Einheiten („fünfzehn Zentimeter“), Stellenwerte
  („einen Zehner und zwei Einer“), Zahlenfolgen, Nachbarzahlen („vor der Elf“),
  Runden, Geometrie und Sachaufgaben. Ein/eine/einen, Satzanfänge und
  Großschreibung der Zahlwörter als Nomen werden angepasst; K4-Großzahlen
  bleiben aus Lesbarkeitsgründen Ziffern. Prompt-Schrift skaliert (30/24/20 px),
  check_math-Limit 180 Zeichen; check_math 0 Fehler, Validator 0/0.
- Piper fest im itch.io-Web-Release: `tools/build_web.sh` kopiert mit
  `FILL_WEB_VOICE=medium` Piper-WASM, ONNX Runtime und beide Medium-Stimmen;
  `SOURCE-OFFER.md` + GPL-Text liegen im Build. Web 247 MB (permissiv 42 MB
  über `FILL_NO_PIPER=1`). Android/F-Droid bleibt ohne GPL (System-TTS);
  unsigniertes Preset `Android F-Droid` + `fdroid/` (Metadaten,
  prebuild/build) angelegt. Web-TTS auf Web standardmäßig aktiv.
- Marken-/TTS-Nacharbeit: Mini-Game → **Fill Flight** (Ordner, Szene, IDs,
  `highscores.fill_flight`, Save-Migration); Piper aktiviert sich beim ersten
  Start automatisch, wenn das Paket vorhanden ist (Toggle bleibt); Fallback
  „Vorlesen nicht verfügbar“ mit Texthervorhebung + SFX in LessonShell und
  CodeRunner; `tools/check_brands.py` (0 Treffer); Asset-Herkunft in
  `THIRD-PARTY-NOTICES.md`. Web 41 MB/APK 29 MB neu gebaut, ohne GPL/Referenzen.
- Lizenz-/TTS-Umbau (permissiv): englische Stimme `en_GB-cori-high` (public
  domain) statt CC-BY-SA; Piper optional (`settings.neural_voice_enabled`,
  Elternbereich-Toggle); GPLv3-Paket per `.gitignore` aus dem Repo,
  `tools/fetch_piper.sh`, `LICENSES/` + `THIRD-PARTY-NOTICES.md`, Export
  schließt `beispiel bilder/` und `bug screenshots/` aus. Web 42 MB, APK 29 MB;
  beide Builds enthalten Lizenztexte, keine Stimmen/WASM und keine Referenzbilder.

## Wichtige Befehle

```bash
cd "/home/anto/projekte/Fill Famaliy"

# Schneller Parse-/Szenencheck
"/home/anto/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64" --headless --path . --editor --quit

# Spiel starten
"/home/anto/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64" --path .

# Web bauen (Standard: MIT Piper/GPLv3)
GODOT_BIN="/home/anto/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64" tools/build_web.sh
# Permissiver Web-Build ohne Piper
FILL_NO_PIPER=1 GODOT_BIN="/home/anto/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64" tools/build_web.sh
# Piper/Stimmen laden (nicht im Repo)
tools/fetch_piper.sh              # Linux
tools/fetch_piper.sh --user-dir   # exportierte Linux-Builds
tools/fetch_piper.sh --web        # Web-Paket

# Web lokal testen
cd build/web && python3 -m http.server 8000

# itch.io aktualisieren (butler)
tools/install_butler.sh          # einmalig bzw. zum Aktualisieren
butler login                     # einmalig
tools/publish_itch.sh --build --with-apk  # Web + APK (--dry-run zum Prüfen)

# Lesson-Inhalte und Code-Level prüfen
python3 tools/validate_lessons.py

# Mathe-Generator prüfen
"/home/anto/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64" --headless --path . \
  --script res://tools/check_math.gd

# Marken-Check (Inhalte + UI)
python3 tools/check_brands.py

# Android Debug-APK (System-TTS)
"/home/anto/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64" --headless --path . \
  --export-debug "Android APK" build/android/fill-debug.apk

# F-Droid: unsignierte Release-APK (F-Droid signiert)
ANDROID_HOME=/home/anto/Android/Sdk JAVA_HOME=/home/anto/android-studio/jbr \
  ./fdroid/prebuild.sh
./fdroid/build.sh
```

## Vor einer Veröffentlichung (Lizenz)

- **Lizenzteilung:** Quellcode und eigene Pixelart MIT; mit Recraft erstellte
  Kunst-Assets Fill Art License 1.0 (`LICENSES/FILL-ART-LICENSE-1.0.txt`,
  Dateiliste `LICENSES/ART-ASSETS.md`); gelieferte Aquarelle nur mit separater
  Client-Freigabe. Kurzübersicht `NOTICE`. Keine pauschale „alles MIT“-Aussage.
- `.gitignore` prüfen: `assets/tts/piper/linux-x86_64/`, `assets/tts/piper/voices/*.onnx*`,
  `assets/tts/web/{ort,piper_phonemize.*}`, `beispiel bilder/`, `bug screenshots/`
  bleiben aus dem Git-Repo; der Web-Build holt sie über `tools/fetch_piper.sh`.
- **Web-Release:** enthält GPLv3 (espeak-ng); `SOURCE-OFFER.md` +
  `LICENSES/GPL-3.0.txt` müssen mit veröffentlicht werden. Keine MIT-only-Aussage.
  `NOTICE`, `LICENSES/FILL-ART-LICENSE-1.0.txt` und
  `LICENSES/ART-ASSETS.md` müssen im Build liegen.
- **Android/F-Droid:** keine GPL-Dateien; System-TTS; `fdroid/` nutzen.
- `FILL_NO_PIPER=1 tools/build_web.sh` erzeugt den permissiven Web-Build.
- Marken-Check vor Release: `python3 tools/check_brands.py` (0 Treffer).
- Mini-Game heißt jetzt **Fill Flight** (vorher Flappy Fill); Highscore-Schlüssel
  `fill_flight` inkl. Save-Migration (alter Schlüssel nur noch im Migrationscode).
  „Fill“ selbst ist markenrechtlich nicht geprüft.

### Mini-Game-Balancing (nach Spieltests)

- Schwellen: Fill Flight Medaillen 5/15/30, Lemon Jump 80/200/400, Fill Catcher
  30/70/120; Federplattform ab Score 140; Fieber ab Serie 12 (6 s, ×2).
- Werte stehen in `FillFlight.gd` / `LemonJump.gd` / `FillCatcher.gd` und
  `GameFx.medal_for(...)`; bei Bedarf dort anpassen.

## Bekannte Punkte / nächste sinnvolle Aufgaben

1. **Web-Export-Hänger:** Am 24.11.2026 nicht reproduzierbar (2–3 s, Exit 0,
   auch bei laufendem Editor). `tools/build_web.sh` behandelt einen Timeout
   jetzt nur dann als Erfolg, wenn alle Export-Artefakte frisch sind.
2. **Play-Upload:** Keystore, APK/AAB und Vorlage sind fertig (1.1.0 gebaut).
   Der geschlossene Test läuft; Upload/Update in der Play Console erst zum
   offiziellen Release. Details in `RELEASE.md`.
3. **Web-Größe:** Mit Piper-Medium 247 MB, ohne Piper (`FILL_NO_PIPER=1`)
   43 MB. Die High-Stimmen bleiben dem optionalen Linux-Paket vorbehalten;
   der Web-Build nutzt bereits die kleinere Medium-Stufe. Pfade:
   `TTSManager.PIPER_VOICE_FILES`, `assets/tts/web/fill_tts.js`,
   `tools/build_web.sh`. Android bleibt bei System-TTS (kein Piper-Binary).
4. **PIN-Erststart:** Aktuell beim ersten Öffnen des Elternbereichs, nicht beim
   App-Start. Das ist bewusst so umgesetzt.
5. **Lesson-Header:** ~~Kompakt/dezent, aber nicht ausblendbar.~~ Erledigt:
   ▲ blendet die Kopfzeile aus, ▼ zeigt sie wieder; Safe-Area wird beachtet.
6. **Weitere Inhalte:** `CONTENT_PLAN.md` ist auf dem erreichten Stand;
   `CONTENT_TASKS.txt` hat alle Pflicht-WPs erledigt. Optional und bewusst offen:
   WP25 (predict/Vorschule) und WP27 (Lernpfad-Ansicht/Sticker/Eltern-Details).
7. **Automatisierte Tests:** `tools/run_checks.sh` bündelt Validator (0/0),
   Marken-Check, Import, `check_save.gd`, `check_scenes.gd` (25 Szenen),
   `check_lesson_ui.gd`, `check_credits.gd`, `check_math.gd`
   (35.500 Aufgaben), `check_size_tap.gd`, `check_code_tap.gd`,
   `check_code_grades.gd` und `check_code_specials.gd`. CI:
   `.github/workflows/ci.yml`. Visuelle Abnahme bleibt ad hoc.
8. **Remote/Release-Tags:** `origin` zeigt auf GitHub; `v1.0.0`–`v1.5.0` sind
   veröffentlicht. Die Content-Workflows laufen bei `content-*`-Tags.
9. **Asset-Quellen:** 23 PNGs (u. a. App-/Ziel-/Glühbirnen-Icon,
   Minigame-Karten, Medien/Forschen) haben noch keine `.aseprite`-Quelle;
   siehe `ASSET_PROVENANCE.md` §3.
10. **Technische Schuld:** `TaskGenerator.gd` (3.769 Zeilen),
    `LessonShell.gd` (3.322) und `MathGenerator.gd` (1.901) in kleinere
    Services/Controls aufteilen; 409 `Color(...)`-Stellen in
    `FillTheme`-Tokens überführen; TaskGenerator/PackEditor funktional testen.
11. **itch.io:** 1.5.0 ist per butler auf `html5` (#2781627) und `android`
    (#2781630) veröffentlicht; die Seite hat jetzt die aktuelle Beschreibung
    (Wimmelwelt, FillCode, Handzeichnungen, 44 Sticker), 16 neue Screenshots
    in Reihenfolge 01–16, das Wimmelwelt-Cover und die Tags `wimmelbild` und
    `lernspiel`. Der frühere 403-Fehler vom 03.12.2026 trat bei 1.4.0/1.5.0
    nicht mehr auf.
12. **Wimmelwelt (umgesetzt, fünf Launch-Szenen):** „Fills Wimmelwelt“ ist
    als Mini-Spiel und Aufgabentyp `wimmel` eingebaut: Suchen, Pan/Zoom,
    Wissenskarten mit TTS, Sterne/Münzen, Fortschritt, Fundbuch und die
    PIN-geschützte **Wimmel-Werkstatt** für eigene Bilder (Upload, Hotspots,
    Fakten, Test, Speichern unter „Meine Lektionen“, `.fillwimmel`-Export/
    Import). Im Katalog stehen **fünf dichte Wasserfarben-Szenen**:
    - **„Am Hafen“** (Klasse 2): 20 Ziele in 6 Aufträgen (inkl. „Genau
      hinschauen“ mit sechs kleinen Dingen und „Hörsuche“), 40 Credits,
      14.12.2026.
    - **„Wald und Wiese“** (Klasse 2): 15 Ziele in 4 Aufträgen
      (Tiere im Wald; Natur entdecken; Genau hinschauen; Hörsuche),
      40 Credits.
    - **„Unsere Stadt“** (Klasse 3): 13 Ziele in 4 Aufträgen (Sicher
      unterwegs; Orte in der Stadt; Menschen bei der Arbeit; Hörsuche),
      40 Credits.
    - **„Wasser, Energie und Klima“** (Klasse 4): 13 Ziele in 5 Aufträgen
      (Erneuerbare Energie; Wasser sparen; Klimafreundlich unterwegs; Natur
      und Klima schützen; Hörsuche), 40 Credits.
    - **„Medienwerkstatt“** (Klasse 3): 16 Ziele in 4 Aufträgen (Medien
      machen; Geschichten und Bilder; Digital und sicher; Hörsuche),
      40 Credits.
    Alle vier neuen Szenen (16.12.2026) entstanden mit `nano_banana_pro_4k`
    und der Hafen-Szene als Referenz (je 40 Credits = 160 Credits; noch
    **69 Credits übrig**). 4K-Quellen je 5504×3072 unter
    `docs/candidates/wimmel_*_4k.webp`, Laufzeitfassungen 2560×1429 unter
    `assets/wimmel/scenes/`. Geprüft: 78 Objekte (77 Ziele + 1 Nicht-Ziel) in
    23 Aufträgen (5 Hörsuchen mit 25 Suchgeräuschen: 16 neue Dateien unter
    `assets/audio/wimmel/`, 9 CC0-Wiederverwendungen; Quellen in
    `LICENSES/WIMMEL_SOUNDS.md`); alle Missionen headless durchgespielt;
    Ziel-Ausschnitte und Anatomie stichprobenartig geprüft; Schrift-/
    Textreste in Stadt, Klima und Medien lokal retuschiert. Zwei frühere
    Szenen („Fills bunter Garten“, „Auf dem Bauernhof“) wurden verworfen und
    entfernt. Ziele lassen sich über die Vorschauleiste groß ansehen; in der
    Hörsuche zeigen die Karten nur Ton-Symbole, der Ton wird automatisch
    abgespielt und kann per Knopf wiederholt werden. Die Wimmelwelt läuft im
    Vollbild statt im TV-Gehäuse. Der vollständige Plan steht in
    `docs/WIMMEL_PLAN.md`; Rezept/Learnings in
    `docs/WIMMEL_QUALITY_RECIPE.md`. **Offen:** Android-/Web-Dateidialog für
    Uploads, optionale Quiz-/Statistik-Erweiterungen; weitere Szenen nur auf
    Wunsch.

## Token-Regel für die nächste Sitzung

Starte mit: „Lies `HANDOFF.md`; arbeite nur am gewählten offenen Punkt und
lies zusätzlich nur die dort betroffenen Dateien aus `ARCHITECTURE.md`.“
