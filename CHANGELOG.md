# Changelog

Alle wichtigen Änderungen an Fill. Das Format orientiert sich an
[Keep a Changelog](https://keepachangelog.com/de/1.1.0/), die Versionen an
[Semantic Versioning](https://semver.org/lang/de/).

## [1.5.0] – 2026-12-23

### Highlights

- **Handgezeichnete Kunst durchgezogen:** Fill-Posen (Jubel, Standard,
  Rückansicht), alle sechs Hauptmenü-Fächer-Icons, Haus/Glühbirne/Lautsprecher,
  Play/Haken/Kreuz/Schloss/Wiederholen/Herz, fünf Bildbibliotheks-Motive,
  Führerschein-Icons, Badges, Blattwerk und Nummernschild, Schneemann- und
  Organe-Puzzle, Sticker sowie Fill-Catcher-Items und Lemon-Jump-Bruchplattform
  sind jetzt eigene Zeichnungen (MIT). Alte Fassungen liegen unter `assets/alt/`.
- **FillCode, zweite Ausbaustufe:** Garten-Spielfeld mit Fill als Figur,
  Block-Programmleiste, drei Hilfestufen, Vorführung, Level-Karte mit
  Münz-Bonus, Code-Sterne-Sticker, Bedingungen in Klasse 4, Winter-Welt,
  Level-Editor „Bau dein Level“, 18 eigene `code_*`-Töne und
  Programmieren-Karte im Elternbericht.
- **Fill Catcher mit Zeituhren:** Regelmäßige Uhr (+2 s) und seltene Uhr
  (+10 s) mit eigenem Sound; Zitrone und Stern als Handzeichnungen.
- **44 Sammel-Sticker**, einheitliche Fächer-Icons in allen Ansichten,
  Spendenhinweis-Karte im Elternbereich (Platzhalter) und weitere
  Handzeichnungen in der ganzen App.

### Features

- **Fill Catcher: handgezeichnete Zitrone, Stern und seltene Uhr:** Die
  gelieferten Zeichnungen sind in Fill Catcher eingebaut. `item_lemon.png`
  (96×185 px, Original `source/item_lemon_original.png`, identisch mit
  `pickup_lemon.png`) und `item_star.png` (128×128 px, Original
  `source/item_star_original.png`, identisch mit
  `assets/ui/source/stern_drawn_original.png`) ersetzen in `FallingItem.gd`
  die Code-Zeichnungen (+1/+2 Punkte unverändert). Die neue seltene Uhr
  `item_clock_rare.png` (128×166 px, Mipmaps; Original
  `source/item_clock_rare_original.png` aus `assets/scan/scan0008/uhrDante.png`)
  ist als `FallingItem.Kind.RARE_CLOCK` eingebaut: Sie fällt mit 3 % der
  Spawns nach 5 s und gibt +10 Sekunden Extrazeit, +1 Punkt, die Meldungen
  „Zeit +10“ und „Seltene Uhr!“, einen violetten Lichthof und einen
  stärkeren Partikel-Burst. Die bestehende Zeituhr `item_clock.png` bleibt
  regelmäßig (12 % nach 1,5 s), wurde aber auf +2 Sekunden Extrazeit
  abgeschwächt; beide Uhren nutzen `mg_time`. Start-/Tutorial-Texte nennen
  die seltene Uhr; `test_minigame_animations` prüft Assets, Spawns, +2 s,
  +10 s und Zeitbalken. Details: `assets/ui/minigames/sprites/README.md`,
  `ASSET_PROVENANCE.md`.
- **Vier neue Sticker-Motive von Dante Filippello (MIT):** Die
  handgezeichneten Zeichnungen aus `assets/scan/scan0005` liegen als
  Originale unter `assets/ui/source/` und sind mit
  `tools/generate_sticker_assets.py` in die Sammel-Sticker komponiert:
  - `laptopSticker.png` → `laptop_sticker_drawn_original.png`: blauer Laptop
    in `set_code_k0`, `set_code_k2`–`k4`, `mastery_code` und
    `code_stars_k1`–`k4` (in `set_code_k1` bleibt der Roboter);
  - `boxSticker.png` → `box_sticker_drawn_original.png`: Lautsprecherbox in
    `set_medien_k0`;
  - `sonneSticker.png` → `sonne_sticker_drawn_original.png`: Sonne in
    `set_sach_k1` (Wetter);
  - `tippi.png` → `tippi_drawn_original.png`: Tipi in `set_sach_k4`
    (Zeit & Geschichte).

  Die Zeichnungen von Dante Filippello stehen unter **MIT** (Copyright (c)
  2026 Dante Filippello); die Sticker-Kompositionen bleiben wegen der
  Recraft-Rahmen FAL-1.0-Mischkompositionen. Details:
  `ASSET_PROVENANCE.md`, `LICENSES/ART-ASSETS.md`.
- **Organe-Puzzle mit handgezeichneten Teilen (MIT):** Vier vom
  Projektauftraggeber gelieferte Zeichnungen ersetzen die bisherigen
  Pillow-Teile des Organe-Puzzles (Sachunterricht K2) unter
  `assets/ui/place/organs/`: `brain.png` (Gehirn, 104×100 px), `heart.png`
  (Herz, 72×91 px), `lungs.png` (Lunge, 120×154 px) und `stomach.png`
  (Magen, 104×63 px). Die transparenten Originale liegen unter
  `assets/ui/source/organ_*_drawn_original.png`; die früheren Pillow-Teile
  unter `assets/alt/ui/place/organs/`. Die Slot-Rechtecke wurden an die neuen
  Seitenverhältnisse angepasst und überschneidungsfrei angeordnet (Gehirn,
  Lunge, Herz, Magen, Darm von oben nach unten; das Herz sitzt mittig unter
  der Lunge statt neben dem Magen);
  `board_organs.png` und der Darm `intestines.png` bleiben unverändert (für
  den Darm wurde keine Zeichnung geliefert). `tools/generate_place_assets.py`
  erzeugt für die Organe nur noch den Darm. Details:
  `ASSET_PROVENANCE.md`, `LICENSES/ART-ASSETS.md`.
- **Schneemann-Puzzle mit handgezeichneten Teilen (MIT):** Die sieben vom
  Projektauftraggeber gelieferten Zeichnungen ersetzen alle Teile des
  Schneemann-Puzzles unter `assets/ui/place/snowman/`: `head.png` (Kopf mit
  Gesicht), `hat.png` (Hut mit rotem Band), `nose.png` (Karotte), `ball_bottom.png`
  (untere Kugel mit drei Knöpfen), `ball_middle.png` (glatte Kugel) und
  `arms.png` (Komposition aus linkem und rechtem Arm). Die Laufzeitfassungen
  wurden auf die bisherigen Zielgrößen (168×168, 192×104, 88×36, 320×300,
  232×230, 560×160 px) verkleinert; die transparenten Originale liegen unter
  `assets/ui/source/schneemann_*_drawn_original.png`. Das Board
  `board_snowman.png` bleibt unverändert, die früheren Pillow-Teile liegen
  unter `assets/alt/ui/place/snowman/`; `tools/generate_place_assets.py`
  überschreibt die handgezeichneten Teile nicht mehr, und
  `generate_handdraw_checklist.py` führt sie als erledigt. Die Karottennase
  ist um 88° gedreht: das dicke Ende sitzt mittig zwischen den Augen, die
  dünne Spitze zeigt nach unten zum Mund (Slot `[0,499, 0,3137, 0,0164, 0,0628]`; Karotte ca. 50 px lang, damit sie auf dem kleinen Touch-Board gut sichtbar bleibt).
  Details: `ASSET_PROVENANCE.md`, `LICENSES/ART-ASSETS.md`.
- **Handgezeichnete Fill-Posen (MIT):** Die drei vom Projektauftraggeber
  gelieferten Zeichnungen (Jubel-Pose mit Funkeln, Standard-/Idle-Pose,
  Rückansicht) ersetzen die bisherigen Recraft-Fassungen unter denselben
  Pfaden: `assets/mascot/fill_cheer.png`, `fill_idle.png`, `fill_back.png`
  sowie die HD-Fassungen unter `assets/mascot/hd/` (256×256 bzw. 512×512 px
  RGBA mit Mipmaps, Füße auf gemeinsamer Grundlinie). Die digitalisierten
  Zeichnungen wurden freigestellt, entweißt und mit transparentem Rand
  platziert; die transparenten Vollauflösungen liegen unter
  `assets/mascot/source/*_drawn_original.png` (nicht im Build). Damit sind
  diese drei Posen eigene Zeichnungen unter **MIT**; die alten
  Recraft-Fassungen samt `.aseprite`-/`.json`-Quellen liegen unter
  `assets/alt/mascot/`. Im Hauptmenü steht Fill jetzt in der handgezeichneten
  Standard-Pose (`fillStandard`, als `assets/ui/home/fill_standard_drawn.png`,
  513×640 px, MIT); die aktive Hauptmenü-Bühne
  (`home_bg_garden_mainmenu_baked.webp` und
  `home_bg_garden_mainmenu_bleed.webp`) wurde mit
  `tools/generate_home_mainmenu_stage.py` bzw.
  `tools/generate_home_painted_bleed.py` neu gebacken. Die frühere
  Home-Cheer-Pose `assets/ui/home/fill_cheer_watercolor.png` und alte
  Bühnenfassungen liegen unter `assets/alt/ui/home/`. Die übrigen Wasserfarben-Posen
  (`fill_wave`, `fill_sad`, `fill_thinking`, `fill_sign`, `fill_point`) und
  Mini-Game-Posen bleiben bis zum Ersatz unter FAL 1.0. Details:
  `assets/mascot/README.md`, `ASSET_PROVENANCE.md`, `LICENSES/ART-ASSETS.md`.
- **Medien-Führerschein: handgezeichnete Modul-Icons, Knotenkreise und Nummernschild:** Die Zeichnungen aus `assets/scan/scan0025` ersetzen die bisherigen Vorlagen: `icons/media.png` ← `Tablet.png`, `icons/photo.png` ← `Foto.png`, `icons/megaphone.png` ← `Megafon.png`, `icons/shield.png` ← `Schild.png` (Medien-Module), `node_exam.png` ← `Führerschein_aktiv.png` (aktuelles Modul, violett) sowie `node_current.png` und `node_paper.png` ← `Führerschein_Deaktiv.png` (erledigte und gesperrte Module, gelb; beide Führerscheine nutzen die gemeinsamen Knoten). Das neue `decor/nummernschild.png` ← `NummernschildFührerschein.png` bildet den Hintergrund des kleinen Modulnummer-Schilds am aktuellen Knoten (`FuehrerscheinNode.gd`, Ziffer weiß mit dunkler Kontur); das Programm-Badge oben rechts bleibt die weiße Pille. Originale unter `assets/ui/source/*_drawn_original.png`, alte Fassungen unter `assets/alt/ui/fuehrerschein/`; `tools/generate_fuehrerschein_icons.py` überspringt die Handzeichnungen, `tools/generate_handdraw_checklist.py` führt sie als erledigt.
- **Roboter im Programmier-Sticker:** Die handgezeichnete Zeichnung „Kleiner
  roboter“ (`assets/scan/scan0024/Kleiner roboter.png`, Original
  `assets/ui/source/roboter_drawn_original.png`) ziert jetzt allein den
  Code-Fach-Sticker `set_code_k1.png` (Programmieren · Klasse 1); die übrigen
  Code-Sticker (`set_code_k*`, `mastery_code`, `code_stars_k1..k4`) zeigen
  weiterhin den Laptop. Komponiert mit `tools/generate_sticker_assets.py`;
  Details in `ASSET_PROVENANCE.md`.
- **Lemon Jump: zerbrechliche Plattform zerbricht mit Bruch-Asset und Shader:**
  Die unveränderte angerissene Grasplattform `platform_breakable.png`
  wechselt beim Landen auf die neue handgezeichnete Bruchfassung
  `platform_breakable_broken.png` (512×122 px mit Mipmaps; komplette Zeichnung mit beiden
  Hälften aus `assets/scan/scan0006/Zerbrochene_platform.png`, Original unter `source/`). Statt sofort
  zu verschwinden, bleibt die zerbrochene Plattform kurz sichtbar und löst
  sich dann über den neuen Shader `assets/shaders/break_dissolve.gdshader`
  mit kleinem Blitz beim Zerbrechen, goldener leuchtender Kante und Funken auf, während
  sie leicht kippt und absinkt (`JumpPlatform._play_break_apart()`).
  `check_lemon_jump.gd` prüft Bruch-Asset, Shader, Kollisionsausfall und
  Ablauf.
- **Fill Catcher: Zeituhr für Extrazeit:** Die handgezeichnete Uhr des
  Projektauftraggebers (`assets/ui/minigames/sprites/item_clock.png`,
  128×128 px mit Mipmaps; Original `source/item_clock_original.png` bzw.
  `assets/ui/source/uhr_drawn_original.png`) fällt als neues Item
  `FallingItem.Kind.CLOCK` herunter (12 % der Spawns nach 1,5 s Spielzeit).
  Beim Fangen gibt sie +5 Sekunden Extrazeit, +1 Punkt, die Meldung
  „Zeit +5“, einen pulsierenden Zeit-Zähler und den neuen Sound
  `mg_time.ogg`; der Zeitbalken wächst mit der verlängerten Restzeit und
  wird beim Neustart zurückgesetzt. Start-/Tutorial-Texte und der
  Mini-Spiele-Hub erwähnen die Zeituhr und die Bombe;
  `test_minigame_animations` prüft Asset, Spawn, Extrazeit, Punkte und
  Zeitbalken, `check_audio` den neuen Sound. Details:
  `assets/ui/minigames/sprites/README.md`.
- **Sprechblase als eigener Medien-Sticker:** Die handgezeichnete rechteckige Sprechblase (`assets/scan/scan0023/Sprechblase.png`, Original `assets/ui/source/sprechblase_medien_drawn_original.png`) bildet jetzt allein den Fach-Sticker `set_medien_k1.png`; `mastery_medien.png` zeigt nur `radio_Trophaee` allein.
- **Lupe im Medien-Führerschein gedreht:** `assets/ui/fuehrerschein/icons/magnifier.png` wurde um 180° gedreht, sodass die Linse oben links und der Griff unten rechts liegt – passend zur bereits gedrehten Lupe im Sachkunde-Icon.
- **Herz-Icon im Bereich „Über Fill & Lizenzen“ gedreht:** `assets/ui/icon_herz_gezeichnet.png` wurde um 180° gedreht, sodass die Herzbögen oben und die Spitze unten liegen.
- **Sachkunde-Icon gedreht:** Das kombinierte Sachunterricht-Icon (`assets/ui/home/icons/animated/sach.png`, Lupe + Blatt) wurde um 180° gedreht; die Sach-Sticker (`set_sach_k*`, `mastery_sach`) wurden entsprechend neu komponiert.
- **Auch der Code-Laptop im Hauptmenü ist handgezeichnet:** Das gelbe Laptop-Icon mit grünem Bildschirm und `<`/`>` (Original `assets/ui/source/laptop_drawn_original.png`, Scan `assets/scan/scan0020/Laptop.png`) ersetzt `assets/ui/home/icons/animated/code_small.png` (424×512 px RGBA mit Mipmaps, linear gefiltert). Damit sind alle sechs Hauptmenü-Fächer-Icons handgezeichnet; das frühere Recraft-Icon und seine Rohquellen `code_laptop-*` liegen unter `assets/alt/ui/home/icons/animated/`. Die Code-Sticker (`set_code_k*`, `mastery_code`, `code_stars_k1..k4`) wurden neu komponiert; ihre alten Fassungen liegen unter `assets/alt/ui/stickers/`. `tools/generate_handdraw_checklist.py` führt das Icon als erledigt.
- **Zweite Runde Handzeichnungen: Icons, Fächer, Bildbibliothek, Führerschein, Sticker:** Die neuen gelieferten Zeichnungen ersetzen app-weit die bisherigen Vorlagen: Play- und Haken-/Kreuz-Icons (`icon_play.png`, `icon_play_white.png`, `icon_check.png`, `icon_cross.png`), Schloss, Wiederholen und Herz (`icon_lock.png`, `icon_wiederholen_gezeichnet.png`, `icon_herz_gezeichnet.png`), die fünf Hauptmenü-Fachicons Deutsch (Buch), Englisch (Erde + Sprechblase), Mathe (Abakus), Sachunterricht (Lupe + Blatt) und Medien (Kamera), das Blattornament, fünf Bildbibliotheks-Motive (Buch, Uhr, Schlüssel, Handy, Radio) sowie neun Führerschein-Icons (Käfer, Sprechblase, Uhr, Urheberrecht, Flagge, Herz, Schlüssel, Schleife, Lupe), beide Führerschein-Badges, den Blattzweig und die Prüfungsflagge (Kombination aus `Fahne_schraeg` und `Wiese`). Die ersetzten Dateien und alten Rohquellen liegen unter `assets/alt/`, die unbearbeiteten Zeichnungen unter `assets/ui/source/`. `tools/generate_fuehrerschein_icons.py` überschreibt die handgezeichneten Dateien nicht mehr; `FillTheme.apply_icon_filter()` filtert die neuen Pfade linear mit Mipmaps. Die Sticker wurden mit `tools/generate_sticker_assets.py` neu komponiert: Mathe nutzt `Mathe_Trophaee`, Medien `Kamera_Trophaee` (Fach-Sticker) bzw. `radio_Trophaee` (Meister-Sticker). Details: `ASSET_PROVENANCE.md`.
- **Lektionen-Button im Hauptmenü mit handgezeichnetem blauem Buch:** Das
  selbst gezeichnete blaue Buch mit lächelndem Gesicht ersetzt im
  Hauptmenü-HUD (`HomeView.tscn`, `LessonsButton`) das bisherige
  Recraft-Lektionen-Icon unter demselben Pfad
  (`assets/ui/icon_lektionen_gezeichnet.png`, 256×256 px mit Mipmaps, linear
  gefiltert). Original unter `assets/ui/source/lektionen_drawn_original.png`;
  das alte Recraft-Icon ist unter
  `assets/ui/source/lektionen_recraft_original.png` archiviert. Geprüft in
  `tools/check_home_hud.gd`.
- **Wissen-Button mit handgezeichnetem Buch-Icon:** Der „Wissen“-Button in
  Lernquiz-Aufgaben (und der „Warum?“-Button bei Erklärungen) zeigt jetzt das
  handgezeichnete aufgeschlagene gelbe Buch
  (`assets/ui/icon_wissen_gezeichnet.png`, 40×40 px mit Mipmaps, linear
  gefiltert). Original unter `assets/ui/source/wissen_drawn_original.png`.
  Geprüft in `tools/check_learn_quiz.gd`.
- **Tagesziel mit gezeichneter Krone-Zitrone, aufgeräumte Lektionsansicht:**
  Die zehn Tagesziel-Segmente im Hauptmenü-HUD nutzen jetzt die handgezeichnete
  Zitrone mit Krone (`assets/ui/icon_zitrone_gezeichnet.png`, 128×128 px mit
  Mipmaps, linear gefiltert), angezeigt in 40×40 px im freien Platz der
  bestehenden HUD-Leiste (Leiste bleibt 1240×82 px);
  `assets/ui/icon_lemon.png` bleibt für Aufgaben-
  und Generator-Standardicons erhalten. Die untere Leiste „Dein Übungsziel“
  in der Lektionsansicht entfällt, weil das Tagesziel bereits im Hauptmenü
  angezeigt wird; die Aufgabenkarte nutzt den frei gewordenen Platz. Geprüft
  in `tools/check_home_hud.gd`, `tools/check_lesson_ui.gd` und
  `tools/check_puzzle.gd`.
- **Handgezeichnete Icons für Haus, Tipp und Vorlesen:** Die drei neu
  gelieferten Zeichnungen ersetzen app-weit die bisherigen Pixelart-Icons
  unter demselben Pfad: `assets/ui/icon_home.png` (Haus, 40×40) für
  Start-/Zurück-zum-Start-Buttons (`LessonShell`, `CodeRunner`,
  `MyLessonsView`, `FuehrerscheinView`), `assets/ui/icon_bulb.png`
  (Glühbirne, 40×40) für alle Tipp-Buttons (`LessonShell`, `CodeRunner`) und
  `assets/ui/icon_speaker.png` (Lautsprecher mit Schallwellen, 32×32) für
  alle Vorlesen-/Lautsprecher-Buttons (`SpeakerButton`, Lektionen-Handler,
  `CodeRunner`, `GradeSelector`, `ProfileSetup`, `MyLessonsView`,
  `FuehrerscheinView`, `WimmelGame`). Mipmaps importiert, linear gefiltert
  über `FillTheme.apply_icon_filter()`; Originale und alte Pixelart-PNGs
  unter `assets/ui/source/`.
- **Spendenhinweis im Elternbereich (Platzhalter):** Karte „Fill unterstützen“
  in den Einstellungen mit dem Text „Fill ist ein Hobbyprojekt. Wenn du etwas
  Gutes tun möchtest, spende doch an den Förderverein der Theodor-Heuss-Schule
  Hanau-Steinheim e. V.“ und dem Knopf „Spendenlink öffnen“. Der Link
  (`DONATION_URL` in `ParentDashboard.gd`) ist noch leer; der Knopf meldet
  „Der Spendenlink wird noch ergänzt.“ und öffnet nichts. Sobald ein Link
  eingetragen ist, öffnet erst der Klick den Browser; Fill bleibt offline.
  Geprüft in `tools/check_credits.gd`.

### Bugfixes

- **Führerschein-Knoten: Blattwerk gedreht:** In beiden Führerscheinen
  (Medien und Code) ist das handgezeichnete Blattwerk
  (`assets/ui/fuehrerschein/decor/leaf_sprig.png`) um 90° nach links gedreht
  und sitzt wieder unter dem aktuellen bzw. erledigten Modul-Knoten
  (`src/core_ui/FuehrerscheinNode.gd`).
- **Mini-Spiele: Haus-Icon als Zurück-Button:** Im Mini-Spiele-Hub und in
  Fill Flight, Lemon Jump, Fill Catcher sowie in Fills Wimmelwelt und im
  Wimmel-Spiel ersetzen die Zurück-Buttons den bisherigen „←“-Pfeil durch
  das handgezeichnete Haus-Icon (`assets/ui/icon_home.png`, 40×40 px,
  linear mit Mipmaps gefiltert, zentriert über `GameKit.add_home_icon()`).
  Tooltips und Barrierefreiheitsnamen sind gesetzt; die Links-/Rechts-
  Steuerpfeile der Spiele bleiben unverändert.
- **Lemon Jump: keine unerreichbaren Plattformen mehr:** Der Höhenabstand
  zwischen aufeinanderfolgenden Plattformen sinkt auf 96–132 px, und der
  waagerechte Versatz wird aus Sprungdauer, Lauftempo und Schwingbereich
  beweglicher Plattformen begrenzt. Damit ist die nächste Plattform immer
  sicher mit einem normalen Sprung erreichbar. `tools/check_lemon_jump.gd`
  prüft die Erreichbarkeit über 200 erzeugte Plattformen.
- **Sticker-Album mit dem Finger scrollbar:** Das Album nutzt jetzt den
  `TouchScrollContainer` statt eines einfachen `ScrollContainer`. Damit lässt
  sich die Sticker-Liste überall per Wischgeste scrollen – auch wenn der Finger
  auf einer Sticker-Karte beginnt – und nicht mehr nur am Scrollbalken.
  Tippen markiert einen Sticker weiterhin als angesehen. Neuer
  Regressionstest `tools/check_sticker_scroll.gd` (in `run_checks`).

### Features

- **Einheitliche Fächer-Icons aus dem Hauptmenü:** Alle Ansichten nutzen jetzt
  dieselben sechs Wasserfarben-Fächer-Icons wie das Hauptmenü
  (`assets/ui/home/icons/animated/*.png`). `FillTheme.SUBJECT_STYLES`
  (`illustration`) und `FillTheme.subject_icon()`/`subject_illustration()`
  liefern zentral die Icons für Klassenauswahl, Lektionskopf, Fachkacheln,
  „Weiter“-Karte, eigene Lektionen, Sticker-Album, Lernbericht und
  Führerschein; die alten Pixelart-Icons `assets/ui/subjects/*.png` und
  `assets/ui/icon_{math,deutsch,english,code,sachunterricht,medienkompetenz}.png`
  sind Altbestand und nach `assets/alt/ui/` verschoben. Die Wasserfarben-Icons
  sind mit Mipmaps importiert und werden linear gefiltert. Die Sticker unter
  `assets/ui/stickers/` wurden mit `tools/generate_sticker_assets.py` neu
  komponiert.
- **Unbenutzte Assets ins Alt-Archiv verschoben:** Zusätzlich zu den alten
  Fächer-Icons (samt `.aseprite`-Quellen) wanderten die veraltete
  Coin-Quelle `ui/icon_coin.aseprite`, die Rohquellen der bereits archivierten
  Icon-Alternativen (`ui/home/icons/animated/source/code-*` und `code_gear-*`)
  sowie das Original des früheren Pixelart-Balls
  (`ui/source/ball_pixel_original.png`) nach `assets/alt/`. Das Archiv ist per
  `.gdignore` und Exportfilter vom Build ausgeschlossen; aktive Assets,
  Quellen und Generator-Eingaben bleiben im aktiven Baum.
- **FillCode, zweite Ausbaustufe:** Drei Hilfestufen (Glühbirne), Vorführung mit Hand
  für jedes neue Konzept, Level-Karte mit 10 festen Leveln je Abschnitt, Münz-Bonus
  für 10 perfekte Level und vier Code-Sterne-Sticker (Katalog: 44 Sticker). Fill hat
  eine Rückansicht, wackelt beim Laufen und 18 eigene `code_*`-Töne (Ardour-Export,
  MIT). Klasse 4: „Wiederhole bis Ziel“, „Wenn-Dann“ und mehrere Gärten je Aufgabe.
  Neue Winter-Welt (Schlüssel/Tür, Schalter/Brücke, Eisfuchs, Warten-Block) mit drei
  Abschnitten. „Bau dein Level“ für Kinder (nur lösbare Level, Eltern-Paket) und im
  Elternbericht die Karte „Programmieren genauer“ mit Ampel, Satz, Export und
  Wochenplan-Tipp. Neue Tests: `check_code_hints/tutorial/levelmap/bonus/conditions/
  level_editor/concepts` (GDScript) und `check_code_conditions.py` (Regeln und
  Validator-Negativtests).
- **FillCode komplett überarbeitet (Programmieren):** Neues Spielfeld im
  Garten-Stil mit Fill als Figur, Zitronen zum Sammeln und Limonadenglas als
  Ziel (Recraft-Grafiken, `assets/ui/code/board/`). Fill gleitet, dreht sich,
  stößt an Hindernisse, rutscht über Eis, springt und jubelt am Ziel; die
  Befehlsleiste leuchtet beim Ablauf mit, der fehlerhafte Befehl wird rot.
  Das Programm besteht aus festen Feldern mit Einfügemarke; Befehle lassen
  sich antippen (Weg, Tauschen, Davor) und ziehen. Neuer Wiederhole-Block mit
  mehreren Befehlen, „Zurück“, „Alles weg“, „Los!“/„Stopp“ und drei Tempi.
  Ein Fehlversuch führt nicht mehr zur nächsten Aufgabe: bis zu drei
  Versuche (Prüfungen einer), danach „Lösung zeigen“ oder „Weiter“;
  der Lernreport zählt nur den ersten Versuch. Kurze Programme bringen bis zu
  drei Sterne (`par`, pro Kind gespeichert). Klasse 1 beginnt mit
  Richtungspfeilen. Neue Abschnitte: Pfeil-Wege (K1), Muster mit
  Wiederhole-Blöcken (K2–K4) und Zaubersprüche mit Unterprogramm (K4); jede
  Abschnitts-Geschichte spricht Fill zu Beginn. Spiellogik in
  `CodeSimulator.gd`, Python-Spiegel `tools/code_model.py`; Inhalte und
  Lösungen erzeugt `tools/generate_code_content.py`.
  Gesamtstand: 2.262 JSON-Aufgaben in 197 Abschnitten.

- **Lemon Jump: Trampolin mit Bounce-Animation:** Das Trampolin zeigt im
  Ruhezustand die bisher ungenutzte gerade rosa Plattform
  (`platform_extra_pink.png`, aufbereitet aus
  `source/platform_extra_pink_original.png`, 512×62). Bei der Landung wechselt
  die Darstellung nacheinander zu `platform_spring.png` (nach unten gewölbt),
  zurück zur geraden Plattform, zu `platform_spring.png` um 180° gedreht
  (Rückschwung nach oben) und wieder zur geraden Plattform. Der stärkere
  Feder-Sprung bleibt unverändert.

## [1.4.0] – 2026-12-19

### Highlights

- **Neues Hauptmenü:** Namensschilder mit Fortschritt an allen sechs Fächern,
  Wimmel-Tür, „Weiter“-Schild mit Startknopf und beschriftete Leiste
  (Lektionen, Sticker, Spiele, Üben, Eltern); alle Elemente im Godot-Editor
  verschiebbar, gemalte Bildränder für 4:3, 16:10 und 20:9.
- **Fills Wimmelwelt im Garten erreichbar:** fünf Wasserfarben-Szenen mit
  Hörsuche, Wissenskarten, Sternen und Wimmel-Werkstatt für eigene Bilder.
- **Elternbereich neu aufgebaut:** Bericht in Alltagssprache, Stärken/Lücken,
  Kompetenz-Heatmap, adaptiver Wochenplan, Export und bis zu vier Kinder.
- **Handgezeichnete Minigames & Musik:** neue Figuren, Plattformen und Effekte
  in Fill Flight, Lemon Jump und Fill Catcher, drei eigene Musik-Loops,
  20 neue Sounds und 20 % Standardlautstärke für Musik und Systemtöne.

### Features

- **Hauptmenü im Godot-Editor frei verschiebbar:** Alle sichtbaren Elemente
  des Hauptmenüs stehen jetzt als Knoten in `src/core_ui/HomeView.tscn`:
  Hintergrund, Fill, Deko-Flächen (`Decor_*` mit `FxAnchor`), die sechs
  Fächer-Schilder (`Sign*`), Namensschilder (`Tag*`, neues Skript
  `HomeNameTag.gd`), Medien-Brett, Wimmel-Tür, Weiter-Schild mit Inhalt,
  Sprechblase und die obere Leiste mit Profil, Tagesziel, Münzen und Buttons.
  `HomeView.gd` baut nichts mehr im Code, sondern verdrahtet die Knoten und
  füllt nur noch dynamische Werte. `HomeSignOverlay.gd` ist jetzt `@tool` und
  zeigt seine Konfiguration (Icon, Label, Flächen) im Inspector unter
  „Schild“; die Icons erscheinen direkt im Editor. Die Leiste ist am oberen
  Rand verankert und passt sich weiter der Fensterbreite an.
- **Hauptmenü überarbeitet – selbsterklärend für Kinder:** Alle Fächer haben
  jetzt Namensschilder mit kleinem Fortschrittsbalken; das Brett unter der
  Kamera heißt „Medien“ (vorher stand dort „Lektionen“ und wirkte wie die
  Beschriftung der Kamera). Das Weiter-Schild zeigt Fach-Icon, „Weiter“, das
  Thema und einen grünen Start-Knopf, der sanft pulsiert; Fill sagt in einer
  Sprechblase „Weiter mit Mathe?“. Die Baumtür führt direkt in die
  **Wimmelwelt**. Boot, Leuchtturm, Limonadenstand, Fenster und Zitronen
  reagieren beim Antippen (Ton + kleiner Effekt, gedämpft bei „Bewegung
  reduzieren“). Die obere Leiste klebt am echten Bildschirmrand, hat größere
  Schrift, Zitronen als Tagesziel („6 von 10“, Jubel bei „Geschafft!“) und
  beschriftete, handgezeichnete Knöpfe: Lektionen (neu in der Leiste),
  Sticker, Spiele, Üben (mit Zahl der fälligen Aufgaben) und ein dezenter
  Eltern-Knopf. Neue Icons `icon_lektionen_gezeichnet.png` und
  `icon_wiederholen_gezeichnet.png` (Recraft, im Stil der Leisten-Icons).
- **Gemalter Bildrand statt Unschärfe für alle Bildschirmformate:** Der
  Hauptmenü-Garten wurde mit Recraft über den 16:9-Bereich hinaus
  weitergemalt. Auf 4:3-Tablets, 16:10 und 20:9-Handys sieht man jetzt echten
  Garten statt gespiegelter, verwaschener Ränder; der 16:9-Bereich bleibt
  unverändert. Neues Skript `tools/generate_home_painted_bleed.py`;
  `generate_screen_bleed.py` baut nur noch die übrigen Bühnen. Neuer Test
  `tools/check_home_world.gd`.
- **Elternbereich neu aufgebaut – Bericht für alle verständlich:** Der
  Elternbereich hat jetzt drei Tabs: **Bericht**, **Einstellungen** und
  **Werkzeuge**. Das Kind wechselt man an einer Stelle im Header. Der Bericht
  nutzt die volle Breite und beginnt mit einer Ampel-Zusammenfassung in
  Alltagssprache („Lena ist gut dabei!“, Lerntage, Minuten pro Tag, richtige
  Antworten, Vergleich zur Vorwoche). Danach folgen „So läuft es in den
  Fächern“ (Ampel-Stufen *Sehr gut / Gut / Übt noch / Braucht Hilfe*, Balken =
  geschaffte Themen), die Karten „Das kann … schon gut“ und „Hier braucht …
  noch Übung“ auf Themen-Ebene, ein Tipp für heute und die Lernzeit der Woche.
  Wochenplan, einzelne Aufgaben, die Klassen-Übersicht (Heatmap) und der
  Export liegen eingeklappt unter „Mehr Details“. Die Einstellungen sind in
  einheitliche Karten gruppiert (Kinder & Profil, Lernen & Spielen,
  Barrierefreiheit, Ton, Führerscheine, Info & Daten) und haben echte
  Ein/Aus-Schalter statt „An/Aus“-Buttons. Generator, Wimmel-Werkstatt,
  Zusatzinhalte und Lektionen liegen als Kacheln im Tab „Werkzeuge“. Neue
  Bausteine: `ParentUI.gd` und `ParentSwitch.gd`. Die alte `AnalyticsView`
  (Fach-Tabs) ist entfallen.
- **Fill Flight: große gezeichnete Bonuszitrone:** Die in Fill Flight
  einsammelbaren Zitronen nutzen jetzt die handgezeichnete Zitrone
  (`assets/ui/minigames/sprites/pickup_lemon.png`, dieselbe wie in Lemon
  Jump) statt des winzigen `icon_lemon.png` (24 px × 0,4 ≈ 10 px). Die
  Darstellung ist ca. 27 × 52 px groß (`LEMON_SCALE = 0.28`), linear mit
  Mipmaps gefiltert; die Einsammel-Box beträgt faire 38 × 56 px.
- **Handgezeichneter Tennisball in der Bildbibliothek:** Der zusätzlich
  gelieferte Tennisball ersetzt `assets/ui/pictures/dinge/ball.png` (96×96,
  Mipmaps) und damit den bisherigen Pixelart-Ball in Lektionen (u. a.
  Deutsch/Englisch rund um „Ball/ball“), Bildvorschauen und beim Geräusch
  „Ball“. Pfad und `data/picture_index.json` bleiben unverändert;
  `FillTheme.apply_icon_filter()` filtert den Ball in Prompt-, Aufgaben- und
  Vorschau-Nodes linear mit Mipmaps. Originale unter `assets/ui/source/`.
- **Weitere handgezeichnete Assets für Fill Catcher & Lemon Jump:** In
  Fill Catcher ersetzen `item_golden.png` (goldene Zitrone mit Krone,
  128×161, +5 Punkte/+1 Leben) in `FallingItem.gd` und `heart_full.png` /
  `heart_empty.png` (96×88) in `HeartArt.gd` die bisherigen Code-Zeichnungen
  (Lebensanzeige mit drei Herzen). In Lemon Jump flattert `butterfly.png`
  (192×171) über `ButterflyDecor.gd` als Garten-Deko im
  `Background/Butterflies`-Layer (keine Plattform). Originale unter
  `assets/ui/minigames/sprites/source/`; Tests prüfen Assets, Herzen und
  Schmetterlings-Node.
- **Lemon Jump: handgezeichnete Plattformen, Stern & Bonuszitrone:** Die
  gelieferten Zeichnungen liegen aufbereitet unter
  `assets/ui/minigames/sprites/` (Originale unter `source/`):
  `platform_static.png` (Gras), `platform_moving.png` (Wolkenplattform,
  begehbar), `platform_breakable.png` (angerissene Grasplattform, bricht
  nach einem Sprung) und `platform_spring.png` (gebogene rosa
  Federplattform) ersetzen die Code-Plattformen in `JumpPlatform.gd`.
  `star_pickup.png` ersetzt den gezeichneten Stern; `pickup_lemon.png` ist
  eine seltene Bonuszitrone (+4 Punkte, Sound `mg_lemon`).
  `tools/check_lemon_jump.gd` prüft die Asset-Dateien und den Zitronen-Bonus.
  Auf Wunsch des Auftraggebers gibt es keine driftenden Deko-Wolken im
  Hintergrund: Alle sichtbaren Plattformen (auch die Wolke) sind begehbar;
  die gerade rosa Plattform bleibt nur als Reserve-Original archiviert.
- **Fill Catcher: handgezeichnetes Hindernis:** Die vom Auftraggeber
  gelieferte Bombe (zunächst für Lemon Jump gedacht, dann Fill Catcher
  zugeordnet) liegt als `assets/ui/minigames/sprites/item_obstacle.png`
  (128×176, Mipmaps) mit Original unter `source/` vor und ersetzt in
  `FallingItem.gd` das gezeichnete rote Stachel-Hindernis; Fangen kostet
  weiterhin ein Leben.
- **Fill Flight: handgezeichnete Assets & Bienen-Gegner:** Die vom
  Projektauftraggeber gelieferten Zeichnungen liegen aufbereitet unter
  `assets/ui/minigames/sprites/` (Originale unter `source/`):
  `pipe_body.png` und `pipe_cap.png` ersetzen die Code-Rechtecke der Röhren
  (inkl. Bodenkontakt), `bee.png` ist ein neuer Gegner (spawnt zwischen zwei
  Röhren, fliegt mit dem Röhrentempo nach links, sanftes Auf und Ab;
  Berührung beendet das Spiel sofort), `balloon.png` ersetzt den
  gezeichneten Ballon in `FlightDecor`, `cloud_1.png` und `cloud_2.png`
  driften langsam in der `Clouds`-Ebene. `tools/check_fill_flight.gd` prüft
  jetzt auch Bienen-Spawn, Flugrichtung und Kollision;
  `test_minigame_animations` prüft Wolken und Ballon-Node.
- **Handgezeichneter Stern im Hauptmenü:** Die gelieferte Zeichnung liegt
  aufbereitet als `assets/ui/icon_stern_gezeichnet.png` (128×128, RGBA,
  Mipmaps) mit Original unter `assets/ui/source/` (nicht im Build). Sie
  ersetzt den Pixelart-Stern am Sticker-Button in `HomeView.gd` (und in der
  Altansicht `MainMenu.gd`); der Bildbibliotheks-Stern
  `assets/ui/pictures/dinge/stern.png` bleibt unverändert. Der Stern wird
  linear mit Mipmaps gefiltert (`FillTheme.apply_icon_filter()`).
- **Handgezeichnetes Gamepad und Schloss im Hauptmenü:** Die beiden
  gelieferten Zeichnungen liegen aufbereitet als
  `assets/ui/icon_gamepad_gezeichnet.png` und
  `assets/ui/icon_lock_gezeichnet.png` (je 128×128, RGBA, Mipmaps) mit
  Originalen unter `assets/ui/source/` (nicht im Build). Sie ersetzen im
  Hauptmenü (`HomeView.gd`, Altansicht `MainMenu.gd`) den bisherigen
  Pixelart-Spielplatz-Button und das Schloss am Eltern-Button (per
  `icon_max_width`-Theme-Konstante auf 18 px Breite begrenzt); beide Icons
  werden linear mit Mipmaps gefiltert (`FillTheme.apply_icon_filter()`).
  Das Schloss in `StickerAlbum.gd` bleibt unverändert.
- **Handgezeichnete Münze ersetzt die alte Münze:** Das vom
  Projektauftraggeber gelieferte Münz-PNG (goldene Münze mit „G“) liegt
  aufbereitet als `assets/ui/minigames/sprites/item_coin.png` (128×128, RGBA,
  Mipmaps) mit Original unter `source/`. Es ersetzt die Münzanzeige in Fill
  Flight, Lemon Jump, Fill Catcher und im Mini-Spiele-Hub, die bisher im Code
  gezeichnete fallende Münze in Fill Catcher (`FallingItem.gd`) sowie
  app-weit die alte 32×32-Pixelart-Münze `assets/ui/icon_coin.png`
  (Hauptmenü/Home, Lektionen, Code-Runner, Münzbelohnung). Münz-Icons werden
  linear mit Mipmaps gefiltert (`FillTheme.apply_icon_filter()` bzw.
  `texture_filter = 4`); Pixelart-Icons bleiben unverändert.
- **Mini-Game-Audio mit Ardour:** Drei eigene, nahtlos loopbare Musikstücke
  für Fill Flight (`minigame_flight_loop.ogg`, 120 BPM, D-Dur), Lemon Jump
  (`minigame_jump_loop.ogg`, 126 BPM, G-Dur) und Fill Catcher
  (`minigame_catcher_loop.ogg`, 112 BPM, F-Dur) sowie 20 synthetische
  Soundeffekte (`assets/audio/minigames/mg_*.ogg`: Countdown, Flug, Sprung,
  Feder, Zerbrechen, Stern, Münze, Goldzitrone, Treffer, Fieber, Fanfare).
  Die Stems werden von `tools/generate_minigame_audio.py` erzeugt, in echten
  Ardour-9-Projekten gemischt/exportiert (Projekte unter `~/FillAudioArdour`)
  und als OGG kodiert. `MusicManager.play_track()` wechselt pro Mini-Game
  den Loop und schaltet am Ende zurück auf „Fill's Lernzeit“; `SFXManager`
  lädt die `mg_*`-Sounds aus `assets/audio/minigames/`, ohne die allgemeinen
  Built-in-Töne zu überschreiben. `tools/check_audio.gd` prüft Tracks, Loops,
  Sounddateien und den Track-Wechsel.

### Bugfixes

- **Pause im TV-Cabinet:** `MinigameCabinet` läuft selbst mit
  `PROCESS_MODE_ALWAYS`, damit Klicks im pausierten Zustand weitergeleitet
  werden. Das geladene Mini-Game erbt dadurch aber ebenfalls `ALWAYS` und lief
  trotz Pause weiter. Es wird jetzt beim Laden explizit auf
  `PROCESS_MODE_PAUSABLE` gesetzt (nur das Pause-Overlay bleibt `ALWAYS`);
  `tools/test_minigame_pause.gd` prüft `can_process()` vor/nach der Pause.
- **Fill Flight – Kappe, Biene, Münze:** Die obere `pipe_cap` überlappt den
  `pipe_body` jetzt um 20 px, damit die transparenten Texturränder keinen
  Spalt mehr zeigen. Die Biene ist kleiner (60 × 44 px, Trefferfläche
  40 × 28 px) und seltener (erst nach 6 s, danach alle 6,5–9,5 s). Im
  Hauptmenü ist das Münz-Icon größer (32 × 32 px in `HomeView`, 30 × 30 px im
  klassischen `MainMenu` statt 24 × 24 px).
- **Android-Neigung (Lemon Jump, Fill Catcher):** Zusätzlich zu
  `input_devices/sensors/enable_gravity` ist jetzt
  `input_devices/sensors/enable_accelerometer` aktiv. Beide Spiele lesen
  primär den Gravitationssensor und fallen auf den tiefpassgefilterten
  Beschleunigungssensor zurück, wenn der Gravitationssensor fehlt oder
  `Vector3.ZERO` liefert. Deadzone (0,03) und maximale Neigung (0,34) sind
  etwas feinfühliger; `tools/check_lemon_jump.gd` prüft den Fallback.
- **Fill Flight – Röhren:** Die untere Röhre wird bis unter den
  Bildschirmrand gezeichnet und kollidiert dort, sodass sie auch beim
  vertikalen Schwingen nicht mehr über dem Boden schwebt. Das Tempo ist
  deutlich reduziert (160–260 px/s statt 235–410 px/s) und der Abstand
  bleibt konstanter. Statt aller Röhren ab Score 5 schwingt nur noch jede
  5. Röhre, mit eigener Phase und fester Frequenz; die frühere
  Score-Abhängigkeit von Frequenz/Amplitude ließ Röhren beim Passieren
  springen und ist behoben. Neuer Test `tools/check_fill_flight.gd`.
- **Pause in Mini-Games (Fill Flight, Lemon Jump, Fill Catcher):** Im
  TV-Cabinet pausieren die Spiele den gesamten SceneTree; dadurch konnte der
  `SubViewportContainer` keine Klicks mehr an das Pause-Overlay weiterleiten
  und „Weiter“ sowie „Zum Menü“ reagierten nicht. `MinigameCabinet` läuft
  jetzt mit `PROCESS_MODE_ALWAYS`, sodass das Pause-Overlay Eingaben erhält.
  Neuer Regressionstest `tools/test_minigame_pause.gd` (in `run_checks`).

## [1.3.1] – 2026-12-17

### Architektur, Wartbarkeit & Tests

- **Große Monolithen in wartbare Module aufgeteilt:** Reine Aufgabenlogik
  liegt in `src/domain/tasks/` (`TaskTypeConfig`, `TaskDefaults`,
  `TaskValidator`, `TaskAnswerCalculator`). `TaskGenerator.gd` delegiert
  Formular, Vorschau und Sammlungs-Sidebar an `src/parent_zone/task_generator/`
  (`TaskFormEditor`, `TaskPreviewPanel`, `CollectionBrowser`, `CollectionStore`).
  `LessonShell.gd` nutzt Handler-Familien in `src/core_ui/lesson/handlers/`
  mit zentraler `LessonTaskRegistry`; Hinweis-, Text- und Sprachhelfer liegen
  in `src/core_ui/lesson/`. `SaveManager.gd` bleibt Autoload-Fassade für
  `SaveStore`, `PinService`, `ProfileStore`, `DailyStatsStore` und den
  gemeinsamen `JsonFileStore`. Save-Format, Migrationen, Test-Seams und
  Verhalten bleiben unverändert.
- **Neue Golden-Master- und Vertragstests:** `check_internal_contract.py`,
  `check_task_domain.gd`, `check_lesson_logic.gd`, `check_save_roundtrip.gd`
  mit Fixtures unter `tools/fixtures/`; alle in `tools/run_checks.sh`
  eingebunden. Erweiterungshilfe: `docs/ADDING_TASK_TYPES.md`.
- **Theme-Tokens & Aufräumen:** wiederkehrende UI-Farben als Konstanten in
  `FillTheme` (`SOFT_TEAL`, `NEUTRAL_BG`, `BORDER_MUTED`, `PANEL_SOFT`,
  `PANEL_LIGHT`, `PALE_TEAL`), Leerzeilen bereinigt, Dokumentation aktualisiert.

### Produkt-Screenshots & Store

- **15 komplett neue Screenshots (1280 × 720):** Hauptmenü, Mathe, Deutsch,
  Englisch, Tierstimme, FillCode, Wimmelwelt, Minigames, Führerschein,
  Zertifikat, Avatar-Editor, Sticker-Album, Elternbereich (adaptiver
  Wochenplan), Lernreport-Heatmap und „Aufgaben, die noch haken“. Reproduzierbar
  über `tools/_shot_product.gd`; synchron in `store/screenshots/` und
  `docs/screenshots/`, eingebunden in README, Website und Store-Texte.
- Release 1.3.1 (versionCode 11): GitHub-Release mit APK/AAB/itch-Web-ZIP/
  SHA256, itch.io-Update und aktualisierte F-Droid-Metadaten.

### Lektions-UI

- **Ziffernfeld mit Prüfen-Knopf rechts daneben:** Bei Numpad-Aufgaben sitzt
  der **„✓ Prüfen“**-Button nicht mehr als volle Leiste direkt unter der
  untersten Ziffernreihe, sondern rechts neben dem Ziffernfeld. So wird er
  beim Tippen einer Zahl nicht versehentlich ausgelöst. Neuer Test
  `tools/check_numpad_layout.gd` prüft Abstand, seitliche Position, Tippziele
  und Scrollfreiheit auf 1280×720, 1024×600, 960×540 und 800×480 (in
  `run_checks.sh`).

### Aufgaben-Audit

- **Neuer Aufgabentyp „Farben wählen“ (`color_choice`):** Zeigt große
  Farbfelder; das Kind tippt die gesuchte Farbe direkt an (ohne zusätzlichen
  Prüfen-Knopf). Namen sind standardmäßig verdeckt, Tooltip und
  Screenreader nennen sie; optional können Namen angezeigt werden. Im
  Eltern-Generator gibt es einen eigenen Farb-Editor mit Palette (Rot, Gelb,
  Blau, Grün, Orange, Lila, Rosa, Braun, Schwarz, Weiß, Türkis, Grau),
  Richtig-Markierung und optionaler Namensanzeige; beim Markieren wird die
  Standardfrage automatisch auf „Drücke auf <Farbe>.“ gesetzt. Der HTML-Creator
  unterstützt den Typ ebenfalls; ContentPacks und Wiederholungs-Queue sind
  eingebunden. Neuer Test: `tools/check_color_choice.gd` (in `run_checks`).
- **Diktat-Kontext bei eigenen Aufgaben:** Bei Diktaten aus dem
  Eltern-Generator (ohne separaten Vorlesetext) wird jetzt der Kontextsatz
  zusammen mit der Lösung als Diktatwort vorgelesen. Bisher fiel die
  Sprachausgabe in diesem Fall auf den allgemeinen Aufgabentext zurück.
  Neuer Test: `tools/check_dictation_context.gd` (in `run_checks`).
- **„Bilder + Auswahl“ (`visual_choice`) mit Zahlenauswahl:** Im
  Eltern-Generator werden für diesen Typ jetzt **Zahlen** als
  Antwortmöglichkeiten bearbeitet (Standard 3 + 2 → 4, 5, 6; Rechenzeichen
  standardmäßig `+`, Frage „Wie viele sind es zusammen?“); Bild-/Farbfelder
  als Antworten sind dort entfernt und werden abgelehnt. Die LessonShell
  zeigt bei `visual_choice` grundsätzlich nur Text-/Zahl-Buttons – auch bei
  älteren Aufgaben mit Bild-Antworten. Vergleichsaufgaben (`?`, z. B.
  links/rechts/gleich viele) bleiben erhalten. Neuer Test:
  `tools/check_visual_choice.gd` (in `run_checks`).

- **Alle 34 Aufgabentypen geprüft:** 41 LessonShell-Interaktionsfälle
  (inkl. aller 64 Diktat- und 51 Tastaturaufgaben, Text-/Bild-/Farb-Auswahl,
  Audio, Drag, Numpad, Order, visuelle Typen, Memory, Sortieren, Story,
  Spot-Error, Zahlenstrahl, Waage, Uhr, Geld, Trace, Rhythmus, Experiment,
  Szenario, Quellencheck, Lernquiz und Größen-Tipp) laufen fehlerfrei;
  Puzzle, Place-Parts, Code und Wimmelbild sind über ihre Spezialtests
  abgedeckt. Audit-Tools: `tools/audit_task_types.gd`,
  `tools/audit_task_generator.gd` (beide in `run_checks`).
- **Bugfix `scene_tap` mit Hotspots:** Die Bühne ist jetzt 720×400 und füllt
  das Bild ohne Letterbox; Hotspot-Rechtecke liegen exakt auf dem Bild statt
  rechts unten herauszuragen. Statische `scene_tap`-Aufgaben mit `items`
  waren nicht betroffen.

### Wimmelwelt

- **Neues Spiel „Fills Wimmelwelt“:** Szenenbild mit Pan/Zoom, normalisierten
  Hotspots, Ziel-Leiste, Tipps, Sterne, einmaligen Münzen und Fortschritt.
  Jeder Fund öffnet eine Wissenskarte mit Bildausschnitt; der Fakt wird über
  `TTSManager` vorgelesen. Dazu ein Fundbuch im Wimmel-Katalog.
- **Wimmel-Aufgabentyp:** `wimmel` in `TaskGenerator`, `ContentPacks`,
  `LessonLoader` und `LessonShell`; Aufgaben laufen als normale Lektion und
  erscheinen unter „Meine Lektionen“.
- **Wimmel-Werkstatt für Eltern:** PIN-geschützt, lokaler Bildimport
  (PNG/JPG/WebP, Re-Encoding ohne EXIF), Rechteck-Hotspots, Fakten, Ziele,
  Testmodus, Speichern/Bearbeiten/Löschen sowie `.fillwimmel`-Export/Import.
  Eigene Wimmelbilder landen ausschließlich in `TaskLibrary`/„Meine
  Lektionen“, nicht im frei zugänglichen Wimmel-Katalog.
- **Launch-Szene „Am Hafen“ (Klasse 2):** dichtes Wimmelbild-Panorama mit
  vielen parallelen Mini-Szenen, mit `nano_banana_pro_4k` aus einer
  Nutzer-Referenz erzeugt (5504×3072, 40 Credits), als Laufzeitfassung auf
  2560×1429 optimiert und mit 20 Zielen in 5 Aufträgen und Fakten in den
  Katalog eingebaut. Der Zusatzauftrag „Genau hinschauen“ fordert zum Finden
  von sechs kleinen Dingen heraus: Ball, Buch, Schubkarre, Eimer, Handwagen
  und Wippe. Die Zielvorschauen sind antippbar und öffnen eine große
  Bildansicht mit Vorlese-Knopf; die Wimmelwelt läuft im Vollbild statt im
  TV-Gehäuse. Zwei zuvor getestete Szenen („Fills bunter Garten“, „Auf dem
  Bauernhof“) wurden verworfen und entfernt.
- **Vier weitere 4K-Szenen (16.12.2026):** „Wald und Wiese“ (Klasse 2,
  15 Ziele / 3 Aufträge), „Unsere Stadt“ (Klasse 3, 13 Ziele / 3 Aufträge),
  „Wasser, Energie und Klima“ (Klasse 4, 13 Ziele / 4 Aufträge) und
  „Medienwerkstatt“ (Klasse 3, 16 Ziele / 3 Aufträge) wurden nach dem
  Qualitätsrezept mit `nano_banana_pro_4k` und der Hafen-Szene als Referenz
  erzeugt (je 40 Credits, Quellen 5504×3072, Laufzeitfassung 2560×1429).
  Alle Hotspots wurden anhand von Ziel-Ausschnitten geprüft; Text-/Schrift-
  reste in Stadt, Klima und Medien wurden lokal retuschiert. Katalog jetzt:
  5 Szenen, 78 Objekte, 18 Aufträge, 77 Ziele; die Katalogkarten sind so
  kompakt, dass alle fünf Szenen (3 + 2) ohne Scrollen sichtbar sind.
- **Hörsuche (17.12.2026):** Jede der fünf Wimmel-Szenen hat einen
  zusätzlichen Auftrag `Hörsuche` (`mode: "listen"`) mit je fünf natürlichen
  Suchgeräuschen (z. B. Dampflokomotive, Möwen, Buntspecht, Eule, Feuerwehr,
  Wasserrad, Filmklappe). Das Spiel lädt den Ton, spielt ihn automatisch ab
  und wiederholt ihn per „Ton abspielen“; die Zielkarten zeigen keine Bilder
  oder Namen, sondern Ton-/Gefunden-Symbole. Ein falscher Ton gibt einen
  Hinweis und öffnet keine Wissenskarte. 16 neue Aufnahmen unter
  `assets/audio/wimmel/` (13× BigSoundBank CC0, 2× Wikimedia Commons
  CC BY-SA 3.0/4.0, 1× Public Domain) und 9 bestehende CC0-Töne
  wiederverwendet; Quellen und Bearbeitung in `LICENSES/WIMMEL_SOUNDS.md`.
  Katalog jetzt 23 Aufträge; Schema/Validator prüfen `mode` und `sound`,
  `check_wimmel.gd` prüft Ablauf, falschen Ton und Audio-Laden.
- **Tests:** `check_wimmel.gd` (Katalog, Spiel, Hörsuche, Wissenskarten,
  Fortschritt, Münzen, Lektion, Editor, Import/Export) und
  `validate_wimmel.py`.

### Audio

- Standard-Lautstärke für **Musik** und **Systemtöne** auf **20 %** gesenkt
  (`settings.music_volume` / `settings.sfx_volume`). Die Regler im
  Elternbereich starten ebenfalls bei 20 %; Tierstimmen, Medien und Sprache
  bleiben unverändert.

### Notizblatt (Rechenweg)

- **Vollbild-Notizblatt für schriftliches Rechnen:** Aufgaben mit
  `scratchpad: true` zeigen in der LessonShell rechts den Button
  **Notizblatt**. Er öffnet ein fast bildschirmfüllendes Kästchenpapier
  (7-mm-Raster, ca. 38 px auf 1280×720) mit vier großen Touch-Knöpfen:
  **Stift**, **Radieren**, **Löschen** und **Fertig**. Gezeichnet wird per
  Finger, Stylus oder Maus; der Radierer entfernt Strichstücke und lässt das
  Raster stehen. Die Zeichnung bleibt beim Schließen/erneuten Öffnen innerhalb
  der Aufgabe erhalten und wird bei der nächsten Aufgabe geleert.
- **Automatisch bei schriftlichen Mathe-Aufgaben:** `written_add`,
  `written_sub` (K3), `written_add_sub`, `written_mul` und `written_div` (K4)
  setzen die Option im Mathe-Generator automatisch.
- **Eltern-Generator und HTML-Creator:** Die Checkbox **„Notizblatt anbieten
  (Kästchenpapier zum Rechnen)“** speichert die Option für jede Aufgabe,
  erscheint in der Vorschau und wird in Content-Paketen/Validator als Boolean
  geprüft. Neuer Test: `tools/check_scratchpad.gd` (in `run_checks`).

### Mathe

- **Stellenwert-Aufgaben mit passender Zahl:** Bei `place_value_100`,
  `place_value_1000` und `place_value_million` wird die Zahl jetzt passend
  zur gefragten Stelle erzeugt. Fragen wie „Wie viele Zehntausender hat
  2445?“ kommen nicht mehr vor: Die Zahl hat die Stelle tatsächlich, und
  die Ziffer an dieser Stelle ist ungleich 0 (z. B. „Wie viele
  Zehntausender hat 24450?“ → 2). Die Sprachlokalisierung (Zahlwörter)
  bleibt erhalten. Neuer Test: `tools/check_place_value.gd` (in `run_checks`).
- **Uhr stellen (`clock_set`) im 24-Stunden-Format:** Die Stundenauswahl
  umfasst jetzt 0–23 statt 1–12; das Ziffernblatt zeigt zusätzlich einen
  Innenring mit 13–24. Der Eltern-Generator, der HTML-Creator und der
  Inhalte-Validator akzeptieren 24h-Zeiten wie `14:30` und `00:15`, und die
  Minuten sind auf 5er-Schritte begrenzt. Neuer Test:
  `tools/check_clock_set.gd`.
- **Zahlenstrahl-Aufgaben (`number_line`):** Über dem Schieberegler wird
  jetzt groß die **„Aktuelle Zahl“** angezeigt und beim Ziehen live
  aktualisiert. Eine Skala unter dem Strahl zeigt Zwischenwerte (z. B. 0, 5,
  10, 15, 20); der Startwert ist vorbelegt und die Aufgabe sofort prüfbar.
  Neuer Test
  `tools/check_number_line.gd` prüft Anzeige, Auswahl, Layout sowie die
  echten Zahlenstrahl-Abschnitte in K1 (`k1_s12`) und K4 (`k4_s12`).

### Elternbereich

- **Neuer Lernreport-Tab „Übersicht“:** Wochenübersicht (Aufgaben, Trefferquote,
  Lernzeit, aktive Tage), 7-Tage-Zeitverlauf, „Was sitzt schon?“, „Wo hakt
  es?“, Kompetenz-Heatmap (Fächer × Vorschule/Klasse 1–4) und eine
  Kinderauswahl direkt im Elternbereich.
- **Bis zu vier Kinder:** getrennte Spielstände für Profil, Münzen, Klasse,
  Fortschritt, Analysen, Sticker, Zertifikate und Wiederholungen. PIN, Ton und
  globale Einstellungen bleiben gemeinsam. Neues Kind anlegen öffnet direkt
  den Profil-Editor; das aktive Kind steht im Kopf des Elternbereichs.
  Kinder lassen sich mit Bestätigungsdialog löschen (inkl. komplettem
  Spielstand); das letzte verbleibende Kind ist geschützt. Beim Löschen des
  aktiven Kindes wird automatisch das nächste aktiv.
- **Adaptiver Wochenplan:** Neuer Autoload `WeeklyPlanManager` verteilt
  offene Wiederholungen (nach Fehlversuchen/Fälligkeit) und die nächsten
  Lernziele je Fach auf 7 Tage. Die verfügbare Zeit pro Tag ist im Plan
  wählbar (5/10/15/20/30 Min) und **pro Kind** in `daily_learning_minutes`
  gespeichert; freie Tage und Zeitpuffer werden angezeigt. Der Plan wird für
  jedes Kind aus dessen eigenem Fortschritt, Wiederholungen und Zeitbudget
  berechnet.
- **„Aufgaben, die noch haken“:** Konkrete Aufgabenliste aus der
  Wiederholungs-Queue mit Fach, Thema, Aufgabentext, Fehlversuchen und
  Fälligkeit; die schwächsten sechs Aufgaben sind sichtbar, der Rest
  lässt sich aufklappen. Die Review-Queue speichert dafür Prompt, Abschnitt
  und Typ; bestehende Einträge werden über den Aufgabenindex aufgelöst.
- **Bericht-Export:** CSV + Markdown mit Wochenwerten, Wochenplan, Tagesverlauf,
  offenen Aufgaben und Heatmap unter `user://reports/`; auf Desktop mit
  Ordner-Öffnen, auf Web als Download; zusätzlich „Text kopieren“. Die
  Tageshistorie speichert bis zu 90 Tage, `grade_analytics` trennt die Werte
  pro Fach und Klasse.
- **Neue Tests:** `check_multichild.gd` (Anlegen, Wechsel, Isolation,
  Obergrenze, Persistenz), `check_learning_report.gd` (Übersicht,
  Kinderwechsel, Historie, CSV/MD-Export) und `check_weekly_plan.gd`
  (Wiederholungen, neue Ziele, Zeitbudget, Aufgabenauflösung), alle in
  `run_checks.sh`.
- **Touch-Scrollen im Aufgaben-Editor und Wochenreport:** Aufgaben-Generator
  (Sammlungsliste, Formular, Vorschau), Paket-Editor, Asset-Auswahl,
  Content-Paket-Liste, Analytics-Seiten und der Lernreport nutzen jetzt
  `TouchScrollContainer`. Scroll-Gesten dürfen auf Buttons, Panels, Karten
  und Formularflächen beginnen; Slider, Textfelder und verschachtelte
  Scroller bleiben eigenständig bedienbar.
- Neue Regressionstests `tools/check_task_generator_scroll.gd` und
  `tools/check_learning_report_scroll.gd`, eingebunden in
  `tools/run_checks.sh`.

## [1.3.0] – 2026-12-13

### Lern-Musik

- Neuer ruhiger Hintergrund-Loop **„Fill's Lernzeit“** für die App:
  72 s, 80 BPM, C-Dur, nahtlos loopbar. Vollständig synthetisch erzeugt
  (Rhodes, Bass, Marimba, Fläche, leise Drums, Vinyl-Textur) – keine fremden
  Samples. Datei: `assets/audio/music/fill_study_loop.ogg`, Lizenz **MIT**
  (Copyright (c) 2026 Fill contributors, Lizenztext `LICENSES/MUSIC.md` und
  `assets/audio/music/LICENSE`).
- Neuer Autoload `MusicManager`: eigener Loop-Player, 2,5 s Fade-in,
  szenenübergreifend, etwa 9 dB unter den Effekten.
- Elternbereich **Ton** hat jetzt einen Regler **Musik** für
  `settings.music_volume`; der bisher ungenutzte Wert ist damit aktiv.
- Bearbeitbare MIDI-Quelle für Ardour/andere DAWs:
  `music_source/fill_study_loop.mid`. Reproduktion über
  `tools/generate_study_music.py`; Details in
  `assets/audio/music/README.md`.
- `tools/check_audio.gd` prüft Musikdatei, Loop-Flag, Länge und Regler.

### Sammel-Sticker

- Das Sticker-System ist zu **40 festen Sammel-Stickern** zusammengefasst:
  29 Fach-Sticker (Fach + Klasse), 5 Klassen-Medaillen und 6 Meister-Sticker.
  Dazu kommen wiederholbare Wochen-Trophäen.
- Jeder Sticker gibt eine einmalige Münzbelohnung (2–30 Münzen, je nach
  Seltenheit). Bereits vorhandene Abschnitts-Sticker schalten die passenden
  Sets bei der Migration frei, ohne rückwirkende Münzen.
- Neue Sticker werden im Album mit einem Gold-Shader, goldenem Rahmen und
  `NEU`-Badge markiert, bis sie angesehen wurden; das Hauptmenü zeigt die
  Anzahl neuer Sticker.
- Neuer Freischalt-Screen `StickerUnlockView`: zeigt neue Sticker groß mit
  Gold-Shader, Konfetti und Sonnenkranz, Rarität und Münzwert; „Weiter üben“
  startet eine neue Runde, „Zum Hauptmenü“ führt zurück ins Hauptmenü.
  Unterstützt ein oder mehrere gleichzeitig freigeschaltete Sticker,
  reduzierte Bewegung und 960×540/1280×720.
- Die Sticker-Art und die Rahmen/Medaillen/Trophäe stammen aus Recraft;
  Komposition und Katalog sind mit `tools/generate_sticker_assets.py`
  reproduzierbar. Neuer Test: `tools/check_stickers.gd`.

### Mini-Game-Art & TV-Modus

- Drei neue Recraft-Wasserfarben-Bühnen für **Fill Flight**, **Lemon Jump**
  und **Fill Catcher** (`assets/ui/minigames/backgrounds/`), ohne Figuren,
  Text oder UI.
- Fill bleibt Hauptcharakter und wird animiert:
  - **Fill Flight:** neue Flugpose mit Jetpack; Flamme und Rauch werden bei
    jedem Tipp zur Laufzeit verstärkt, dazu Neigung und Squash.
  - **Lemon Jump:** neue Seitenlauf- und Sprungpose; eine Textur wird für
    links/rechts gespiegelt, dazu Lauf-Bob, Neigung, Sprungstaub und
    Lande-Squash.
  - **Fill Catcher:** ruhiger Atem-Bob und weicher Bodenschatten auf der
    neuen Stand-Bühne. Auf Android zusätzlich Gyro-/Neigungssteuerung mit
    Kalibrierung, Deadzone und weiterhin verfügbaren Touch-Pfeilen.
- **TV-Modus:** Auf Desktop/large screens laufen die Mini-Games in einem
  echten 1280×720-SubViewport innerhalb eines prozedural gezeichneten
  Retro-TV-Gehäuses mit Zimmer, Standfuß und Knöpfen. Auf Mobilgeräten
  bleibt die volle Spielfläche erhalten.
- Der Mini-Game-Hub startet die Spiele jetzt über
  `MinigameCabinet.tscn`; Eingaben werden über den SubViewport korrekt
  weitergegeben (getestet mit einem echten Button-Klick).
- Neue Tests: `tools/test_minigame_cabinet.tscn` in
  `tools/run_checks.sh`; Szenen-Rauchtest jetzt 31 Szenen.
- Drei neue **textlose Recraft-Spiel-Cover** für den Hub (Fill Flight,
  Lemon Jump, Fill Catcher), 600×338, je 7 Credits.
- Lemon-Jump-Cover korrigiert: Der erste Entwurf hatte einen zweiten Mund;
  nach zwei Korrekturversuchen und einer Gesichtsprüfung ist genau ein Mund
  vorhanden.
- Neue Recraft-Assets: 3 Hintergründe + 3 Fill-Posen + 3 Cover, zusammen
  96 Credits inklusive Korrekturversuchen; Herkunft in
  `ASSET_PROVENANCE.md` und `LICENSES/ART-ASSETS.md`.

### Profil-Avatare

- Die Profilauswahl ist jetzt ein **Avatar-Editor** statt einer festen
  Auswahl: 2 Geschlechter, 8 Hauttöne, 12 Frisuren, 10 Haarfarben,
  5 Augenfarben, 4 Gesichter, 8 Outfits, 10 Accessoires und 4 Hintergründe
  lassen sich frei kombinieren.
- Live-Vorschau, Kategorie-Tabs „Körper“, „Haare“, „Gesicht“ und
  „Kleidung“, „Zufällig“ und „Zurücksetzen“. Hüte/Kopfhörer werden bei
  Dutt, Space Buns, Afro und Pferdeschwanz automatisch deaktiviert.
- Die Konfiguration wird als `avatar_config` im Profil gespeichert;
  bestehende Preset-IDs (`avatar_###`) und die klassischen Avatare
  (`girl`, `boy`, `neutral`) bleiben kompatibel.
- **379 modulare Bausteine** unter `assets/ui/profile/avatars/parts/`
  werden zur Laufzeit von `AvatarComposer` zusammengesetzt. Die 300
  fertigen Avatare bleiben als Presets, Katalog und Aseprite-Quellen
  erhalten.
- Neue Prüfungen: `tools/check_avatars.py` (inkl. Baustein-Abdeckung),
  `tools/generate_avatar_data.py --check` und
  `tools/test_avatar_builder.tscn` in `tools/run_checks.sh`.

### Web-TTS (itch.io)

- Der itch.io-Web-Build enthält jetzt **Piper mit den Medium-Stimmen**
  `de_DE-thorsten-medium` (CC0) und `en_GB-cori-medium` (CC BY 4.0,
  Namensnennung in `LICENSES/TTS-VOICES.md`). Android/F-Droid bleibt ohne
  Piper; Linux nutzt weiterhin die optionalen High-Stimmen.
- Bei aktivierter neuronaler Stimme bevorzugt der Web-Build Piper und fällt
  bei einem Ladefehler auf die Browser-Stimme zurück. Die LessonShell zeigt
  während des ersten Modell-Ladens „Lädt …“ und meldet echte Fehler als
  „Vorlesen nicht verfügbar“.
- Neue Build-Optionen: `tools/fetch_piper.sh --web-medium`,
  `FILL_WEB_VOICE=medium tools/build_web.sh` und
  `tools/publish_itch.sh --build` (Medium-Standard). Der permissive Build
  bleibt über `FILL_NO_PIPER=1` verfügbar.

### Hauptmenü

- **Neue animierte Wasserfarben-Fächer-Icons:** sechs eigene Recraft-Icons
  (Buch, Abakus, Globus, Lupe, Laptop, Kamera) ersetzen die flachen
  Platzhalter. Die Fächertitel sind vorerst ausgeblendet, damit das Icon
  allein auf dem Schild wirkt; `show_label: true` + `icon_rect_with_label`
  holen die Beschriftung jederzeit überlappungsfrei zurück.
- **Showcase-Reigen:** Jedes Icon spielt im Hauptmenü eine eigene kurze
  Animation, immer nur eines nach dem anderen (Deutsch → Code → Englisch →
  Medien → Sachunterricht → Mathe). Hover/Fokus pausiert den Reigen,
  Reduced Motion schaltet ihn ab. Neuer Test `check_home_icons.gd` prüft
  Icons, Zentrierung, ausgeblendete Titel und „maximal ein Icon gleichzeitig“.
- **Medien-/Code-Führerschein:** Oben rechts benennt eine Papier-Pille das
  Programm samt Icon und „Führerschein“; die Store-/Doku-Screenshots 01 und
  05 wurden auf den neuen Stand gebracht.
- Die obere HUD-Leiste ist wieder **78 px** hoch. Der Führerschein-Button
  ist aus der HUD entfernt; der Führerschein bleibt über die Fächer
  (Medien/Code) erreichbar.
- **64×64-Touchziele** für Sticker, Spielplatz, Wiederholen und Eltern,
  **12 px Abstand** und sichtbare weiße Kreisflächen mit feiner Kontur.
- Die **Münzen-Pille wächst dynamisch** mit der Zahl (ab 84 px) und zeigt
  maximal **9999** Münzen; `CoinManager` begrenzt den Stand auf 9999.
- Neuer Test `check_home_hud.gd` prüft Größen, Abstände, dynamisches
  Wachstum und die 9999-Grenze.

- Das **„Weiter“-Schild** zeigt jetzt die konkrete nächste Lektion
  (Fach, Klasse und Abschnittstitel) statt nur das Fach. Es wird bei jedem
  Wechsel ins Hauptmenü, beim App-Fokus und nach dem Schließen von Overlays
  neu berechnet.
- Die zuletzt gestartete **reguläre** Lektion wird in `SaveManager`
  gespeichert; dadurch bleibt das Schild auch bei gleichen Zeitstempeln oder
  nach einem Klassenwechsel zuverlässig. Eigene Lektionen und der
  Führerschein behalten ihre eigenen Einstiege. Neuer Test:
  `check_home_next.gd`.

### Tipps & Sprechblase

- Fachliche Tipps für Grammatikbegriffe: **Adjektiv, Nomen, Verb, Artikel,
  Pronomen, Präposition, Konjunktion, Adverb, Subjekt, Prädikat, Objekt,
  Fälle, Zeitformen, Einzahl/Mehrzahl, Silben, Vokale/Konsonanten, Anlaut,
  Reim, wörtliche Rede, Satzzeichen, Groß-/Kleinschreibung, das/dass,
  s/ss/ß, Komma, Steigern, zusammengesetzte Nomen, Wortfamilie, Wortarten,
  Satzglieder und Satzbau** werden im Tipp erklärt.
- Die **Sprechblase** bleibt kompakt: kurze Texte passen sich an, lange
  Tipps werden auf ca. 140 px begrenzt und **innerhalb der Blase
  scrollbar**. Der komplette Tipp wird weiter vorgelesen.
- Neuer Test `check_grammar_hints.gd` prüft 16 Begriffstipps sowie
  Scrollbar-/Größenverhalten der Sprechblase.

### Lesson-Flow

- Mehrschritt-Situationen (`scenario`, u. a. die beiden Medien-Fragen)
  bestätigen jeden Schritt jetzt mit **„Weiter“**. Die erste Antwort wird
  nur markiert; erst nach „Weiter“ erscheint der zweite Schritt. So kann
  das Kind die Auswahl noch ändern und den Beitext hören.
- Sortieraufgaben zeigen und lesen jetzt ihren **Beitext** (`passage`) vor;
  der Hinweis erklärt, dass erst alle Karten einsortiert und dann mit
  „Prüfen“ bestätigt wird.
- Medien-Sortieraufgaben enthalten keine Füllkachel „Das stimmt nicht.“
  mehr; die Distraktoren sind echte falsche Aussagen aus dem Thema.
- Faktenbasierte `teach_fill`-Aufgaben tragen kein „Grund:“-Präfix mehr.
  Sie fragen natürlich „Was stimmt über …?“ oder behalten die ursprüngliche
  Frage (z. B. „Welches Wort ist richtig geschrieben?“).
- Sortieraufgaben wurden kompakter: kürzerer Beitext, einzeiliger Hinweis,
  kleinere Körbe und Kacheln. Alle 70 `sort_bins`-Aufgaben passen jetzt ohne
  Scrollen in die Aufgabenkarte (1280×720). Neue Regressionstests:
  `check_sort_bins_layout.gd` prüft alle Sortieraufgaben, `check_task_layout.gd`
  den aufwändigsten Fall jedes Aufgabentyps.
- Die **Voll-Tastatur** skaliert jetzt mit der Bildschirmgröße
  (60/40/36/34/32-px-Tasten), der Prompt wird auf kleinen Screens kleiner
  (28/23/20/18 px) und die Antwortanzeige flacher. Der **„Prüfen“-Button
  sitzt rechts neben der Tastatur** und wird ebenfalls mitskaliert
  (180×200 bis 130×100). Nichts wird abgeschnitten; Diktat- und
  Tastaturaufgaben passen auf 1280×720, 1024×600, 960×540 und 800×480 ohne
  Scrollen. Der Test `check_keyboard_layout.gd` rendert dafür echte
  SubViewports und prüft Scrollen, seitliche Position und Abschneiden.
- Das **Radio**-Icon wurde als klar erkennbare 96×96-Pixelart in Aseprite
  neu gezeichnet (`tools/radio_asset.lua`, `radio.aseprite`/`radio.png`).

### Aufgaben-Vielfalt

- Die statischen Lesson-Inhalte nutzen jetzt **24 der 32 Aufgabentypen**
  (vorher 21); die acht Mathe-Typen kommen weiterhin zur Laufzeit aus dem
  Generator. `experiment`, `scenario` und `source_check` sind nicht mehr leer.
- **Medien:** 84 doppelte Aufgaben ersetzt; die Abschnitte mischen jetzt
  `scenario`, `source_check`, `spot_error`, `story`, `sort_bins`, `teach_fill`
  und `learn_quiz` statt nur Quiz und Sortieren.
- **Sachunterricht:** `experiment`, `sort_bins`, `story`, `spot_error`,
  `numpad` und `place_parts` ergänzt; `learn_quiz` von 70 % auf rund 30 %
  reduziert.
- **Deutsch/Englisch:** `keyboard`, `drag`, `order`, `match_pairs`, `story`,
  `spot_error`, `trace` und `tap_rhythm` in den mono­typen Abschnitten
  ergänzt. Kein Abschnitt in Deutsch, Englisch oder Medien hat noch nur
  einen Aufgabentyp.
- `LessonLoader` wählt Aufgaben typbewusst (maximal fünf gleiche Typen pro
  10er-Runde, wenn der Pool es zulässt).
- `tools/validate_lessons.py --report` zeigt Typverteilung, effektive
  Typenzahl, Top-3-Anteil und monotypische Abschnitte.
- FillMath-Mix-Abschnitte enthalten zusätzlich `number_line`, `balance`,
  `bar_model`, `clock_set` und `money_pay`.

### Meine Lektionen

- Neues Wasserfarben-Fenster **„Meine Lektionen“**: Das kleine Schild unter
  Medien im Garten öffnet alle aktiven Eltern-Sammlungen und importierten
  Creator-Pakete als anklickbare Papierkarten. Filter nach Quelle und Fach,
  Direktstart über `section_id`, Rückkehr ins Lektionsmenü; der normale
  Lehrpfad wird nicht verschoben.
- Die neueste Eltern-Lektion bekommt ein goldenes „Neu“-Badge und den
  vorhandenen `certificate_shine.gdshader` als langsamen Gold-Loop; bei
  reduzierter Bewegung statisch.
- Zugänge im Elternbereich (Button **Lektionen**) und im Aufgaben-Generator
  (**Starten**).
- Neuer Lernraum-Hintergrund `assets/ui/lessons/lesson_room.webp` (Recraft,
  Stil „Fill Watercolor Storybook“) plus Bleed-Version und deterministisches
  Kartenpapier (`lesson_card.png`).

### Aufgaben-Erstellung

- Gemeinsame Typdefinition `data/task_types.json`; `creator/task_types.js`
  wird daraus erzeugt. Der HTML-Creator bietet jetzt **alle** Lesson-Typen:
  häufige Typen als Formulare, komplexe Feldtypen als JSON-Editor mit Vorlage.
- `size_tap` ist im Eltern-Generator und im Creator verfügbar (Form, Ziel,
  Farbe, automatisch angeordnete Formen, Lösung und Validierung).
- `ContentPacks` akzeptiert `visual_choice`; neue Typdefinitions-Checks in
  `tools/run_checks.sh`.
- **„Testen“-Knopf** im Aufgaben-Generator und im HTML-Creator: Die aktuelle
  Aufgabe wird einmal geöffnet, danach geht es zurück ins Bearbeiten-Fenster.
  Im Eltern-Generator läuft der Test in der echten `LessonShell`
  (`TaskPreviewOverlay`); der Creator hat eine interaktive Testansicht für die
  häufigen Typen und eine Lösungsansicht für komplexe Typen.
- Neuer Test `check_my_lessons.gd` (Katalog, neueste Eltern-Lektion,
  Creator-Pakete, Shine), `check_lesson_launch.gd` (Direktstart) und
  `check_task_preview.gd` (Testmodus).

### Eltern-Aufgabengenerator: „Puzzle“ wird „Zahlenhaus“

- Der Aufgabentyp `puzzle` heißt im Eltern-Generator und im HTML-Creator jetzt
  **„Zahlenhaus“**.
- Für neue Aufgaben werden nur noch die Zahlenhaus-Optionen angeboten:
  Dachzahl, linkes Fenster, rechtes Fenster und fehlende Seite. Die Auswahl
  anderer Puzzle-Arten ist ausgeblendet.
- Bestehende Aufgaben und Entwürfe anderer Puzzle-Arten (fehlende Zahl, Uhr,
  Nachspuren, Geräusch zu Bild) bleiben in der App und im HTML-Creator
  bearbeitbar; `LessonShell` und der Mathe-Generator unterstützen weiterhin
  alle fünf Puzzle-Arten. Test `check_puzzle.gd` entsprechend erweitert.

### Eltern-Aufgabengenerator: „An die richtige Stelle“ ausgeblendet

- Der Aufgabentyp **`place_parts`** („An die richtige Stelle“) ist nicht mehr
  in der Typauswahl für neue Aufgaben im Eltern-Generator, weil die JSON-Eingabe
  für Teile/Felder zu technisch ist.
- Bestehende `place_parts`-Aufgaben in Eltern-Sammlungen bleiben vollständig
  bearbeitbar, spielbar und in „Meine Lektionen“ verfügbar.
- Der HTML-Creator und alle eingebauten Bildpuzzle-Aufgaben (Schneemann,
  Körper, Organe, Auto, Computer) bleiben unverändert.

### Eltern-Aufgabengenerator: Bild in „Weitere Optionen“

- **Bild entfernen:** Neben „Asset wählen“ gibt es jetzt **„Entfernen“**;
  auch manuelles Leeren des Pfads aktualisiert Vorschau und Aufgabe.
  Dynamische Bild-/Audio-Felder anderer Aufgabentypen haben ebenfalls einen
  Entfernen-Knopf.
- **Schalter gilt wirklich:** Ist „Weitere Optionen“ ausgeschaltet, werden
  Vorlesetext, Hinweis, Lesetext und Bild nicht mehr in die Aufgabe übernommen
  – auch nicht beim Typwechsel. Beim Speichern und beim Testen fehlt das Bild.
- **Kein Erben:** Neue Aufgaben starten ohne Bild und mit geschlossenen
  optionalen Feldern; beim Schließen des Editors werden Bildpfad und Vorschau
  geleert. Neuer Test `check_task_image.gd`.

### Geld bezahlen

- **Eltern-Generator:** Die Münz-Auswahl (`coins`) wurde beim Einsammeln fälschlich
  als `CheckBox` gelesen, obwohl die Schalter `CheckButton` sind. Dadurch kam
  immer die Meldung „Bitte mindestens eine Münze angeben“, obwohl alle Münzen
  ausgewählt waren. Behoben.
- **Im Spiel spielbar:** Bei `money_pay` blieb der „✓ Prüfen“-Knopf nach dem
  Legen von Münzen deaktiviert. Er wird jetzt nach der ersten Münze aktiv,
  beim Entfernen/Zurücksetzen wieder gesperrt. Der Mathe-Abschnitt
  „Geld bezahlen“ (K2, `k2_s15`) ist damit vollständig spielbar; auch eigene
  `money_pay`-Lektionen funktionieren in „Meine Lektionen“ und im Testmodus.
- **Schwerer ab Klasse 2:** Der Mathe-Generator blendet in K2+ die laufende
  „Bezahlt“-Summe aus; die gelegten Münzen bleiben sichtbar. In K0/K1 bleibt
  die Summe als Hilfe eingeschaltet. Im Eltern-Generator und im Creator ist
  das über die Option **„Bezahlt-Summe anzeigen“** frei wählbar
  (`show_paid_total`).
- Neuer Test `check_money_pay.gd` (Generator-Münzen, Prüfen-Knopf,
  Zurücksetzen, Antwort, K2-Abschnitt und ausgeblendete Bezahlt-Summe).

### Waage-Aufgabe

- **Prüfen-Knopf repariert:** Bei `balance` blieb „✓ Prüfen“ nach dem Legen
  von Gewichten dauerhaft deaktiviert. Der Knopf wird jetzt aktiv, sobald
  mindestens ein Gewicht liegt, und wieder gesperrt, wenn alle entfernt
  werden. Neuer Test `check_balance.gd`.

### An-die-richtige-Stelle

- **Zielfeld-Fokus:** Sobald ein Teil ausgewählt oder gezogen wird, sind nur
  noch die passenden, freien Felder antippbar; alle anderen werden gedimmt und
  ignorieren Eingaben. Das behebt insbesondere den Schneemann-Kopf, der
  vorher von Hut- und Nasen-Trefferflächen verdeckt wurde, und gilt für alle
  `place_parts`-Aufgaben (Körper, Organe, Auto, Computer) ohne Datenänderung.
- Beim Drag-and-Drop wird das passende Teil automatisch vorausgewählt; nach
  dem Loslassen wird der Fokus wieder aufgehoben.
- `check_placement.gd` prüft zusätzlich die Schneemann-Kopf-Erreichbarkeit
  und die Fokus-Umschaltung.

### Lemon Jump auf Android

- **Neigungssteuerung:** Auf Android steuert jetzt der Bewegungssensor Fill
  nach links und rechts. `Input.get_gravity()` liefert dank Godots
  Achsen-Remapping direkt die Bildschirm-X-Achse; 0,35 s Kalibrierung,
  Deadzone, weiche Rückstellung und automatischer Rückfall auf die
  Touch-Pfeile, wenn kein Sensor Daten liefert.
- `project.godot` aktiviert dafür `input_devices/sensors/enable_gravity`;
  neuer Test `tools/check_lemon_jump.gd` (Neigung, Deadzone, Kalibrierung,
  Sensor-Fallback) läuft in `tools/run_checks.sh`.
- „So geht's“-Karte und Touch-Illustration zeigen auf Android „Gerät neigen“.

### Geräusche

- 18 neue **CC0-Geräusche** in `assets/audio/sounds/` (BigSoundBank):
  Auto, Fahrrad, Schiff, Feuerwehr-Sirene, Traktor, Flugzeug, Herzschlag,
  Gewitter, Regen, Wind, Handy, Uhr, Schlüssel, Kanne, Ball, Radio,
  Haustür-Klingel und Computer-Tastatur.
- `data/animal_sounds.json` führt jetzt Tierstimmen und Geräusche mit
  Kategorie, Bildpfad und Audio-Datei. `AnimalSounds` liefert Kategorien,
  Menü-Labels und den passenden Wiedergabe-Button („Tierstimme“ bzw.
  „Geräusch anhören“).
- Das Hörspiel „Geräusch → Bild“ und der Aufgaben-Typ „Geräusch
  (Hören → Bild)“ bieten alle 35 Aufnahmen an. Der Web-Creator gruppiert
  die Auswahl in Tiere, Fahrzeuge, Berufe, Natur und Alltag.
- Lizenzliste erweitert: `LICENSES/SOUNDS.md` (18× CC0), Credits-Eintrag,
  `THIRD-PARTY-NOTICES.md`, `ASSET_PROVENANCE.md` und `LICENSE_AUDIT.md`
  nachgezogen.

### Bugfixes

- **Lernkarten-Quiz (`learn_quiz`):** Merksätze werden jetzt im
  Aufgaben-Generator als Wissen-Kasten in der Vorschau angezeigt und können
  dort angehört werden. Der Wissen-Kasten in der Lernansicht filtert leere
  Einträge, fällt sauber auf `info` zurück, liest die Merksätze beim Öffnen
  automatisch vor und bietet „Alle Merksätze anhören“. Creator-Vorschau und
  Testmodus zeigen die Merksätze samt Browser-Vorlesen; leere Merksätze werden
  in Generator, Creator und Validator abgelehnt, und `info` wird beim Speichern
  aus `info_items` ergänzt. Neuer Test `tools/check_learn_quiz.gd`.
- **Fehler finden (`spot_error`):** Die Lösungsanzeige im Aufgaben-Generator
  zählt jetzt wie das Dropdown ab 1 („4: Fehler“ statt „3: Fehler“); intern
  bleibt das kompatible 0-basierte Format für bestehende Lektionen und
  Content-Pakete erhalten. Bestehende Aufgaben ohne `fix_answer` laden ihre
  Korrektur wieder aus `answer`, und die Satz-Tokenisierung erhält Wortnummern
  auch bei Satzzeichen und Anführungszeichen. Neuer Test
  `tools/check_spot_error.gd` prüft alle bestehenden Aufgaben, den
  Screenshot-Fall und die Vorbelegung im Editor.
- Story-/Reihenfolge-Aufgaben ordnen Karten jetzt über den tatsächlichen
  Anzeigeindex zu. Nach dem Mischen führte ein Klick auf eine Karte
  (z. B. „Hut“) vorher zur Auswahl einer anderen Karte (z. B. „Jacke“).
  Regressionstest in `tools/check_lesson_ui.gd`.
- Tages-/Wochenstatistik nutzt jetzt durchgängig die lokale Zeitzone. Rund um
  Mitternacht (wenn UTC noch der Vortag ist) zählte `get_recent_totals()`
  frische Antworten sonst als 0. Betroffen waren u. a. der Lernreport und
  `check_multichild.gd`.

### Aufgaben-Qualität

- Alle 2.142 Aufgaben geprüft und korrigiert: generische Anweisungen ohne
  Frage, „Ziehe“-Aufgaben mit falschem UI-Typ, Hör-Aufgaben ohne Zielwort,
  unvollständige „Welches Wort passt?“-Aufgaben und Tier-Geräusche ohne
  Tierzuordnung.
- Hör-Aufgaben im Drag-/Auswahlmodus haben jetzt einen „Wort anhören“-Button;
  das Vorlesen nennt das Zielwort. Drag-Tipps verweisen nicht mehr aufs
  Sortieren.
- `validate_lessons.py` prüft Prompt, Aufgabentyp und Hörziel; der
  Eltern-Generator und der Content-Paket-Import lehnen generische Aufgaben ab.

### Gesamtstand

- Gesamtstand: 2.142 JSON-Aufgaben in 187 Abschnitten, 159 Bilder.
- 300 Avatar-Presets, 379 modulare Avatar-Bausteine und 40 Sammel-Sticker.
- 31 Szenen, davon drei Minigames mit TV-Modus auf großen Bildschirmen.
- Android: versionName 1.3.0, versionCode 10, minSdk 24, targetSdk 36.
- Keine Änderung an den Berechtigungen: keine Internet-Berechtigung, keine
  Werbung, kein Tracking.

## [1.2.0] – 2026-12-10

### Lizenztransparenz

- Quellcode und eigene Pixelart bleiben **MIT**. Die mit Recraft erstellten
  Kunst-Assets (Fill-Posen, Home-Bühnen, Führerschein- und Zertifikatsbilder,
  Welt-Requisiten) stehen unter der neuen **Fill Art License 1.0**
  (`LICENSES/FILL-ART-LICENSE-1.0.txt`): Nutzung, Bearbeitung, Weitergabe und
  kommerzielle Nutzung erlaubt; kein Training von KI-Modellen mit den Assets.
- Dateiliste, Herkunft, Modelle und KI-Transparenz in `LICENSES/ART-ASSETS.md`;
  Kurzübersicht in `NOTICE`. Die App ist damit „MIT-Code + separate
  Kunst-Lizenz“. Vom Auftraggeber gelieferte Aquarelle bleiben von der FAL
  ausgenommen, bis die separate Freigabe vorliegt.
- In-App-Credits nennen die KI-Unterstützung und die neue Lizenz; der
  Exportfilter schließt `candidates/` und `source/` aus und nimmt `NOTICE` mit.
- `README`, `THIRD-PARTY-NOTICES`, `LICENSE_AUDIT`, `ASSET_PROVENANCE`,
  F-Droid- und Store-Texte auf die Lizenzteilung umgestellt.

### Mathe-Zählhilfe

- In Bild-Zählaufgaben lassen sich die abgebildeten Dinge antippen und mit
  einem Strich abstreichen. Der Mathe-Tipp „Zähle langsam und in kleinen
  Gruppen“ verweist nur dann aufs Abstreichen, wenn diese Bilder tatsächlich
  sichtbar sind.

### Wasserfarben-Shader

- Drei kleine Shader ergänzen die Optik ohne Screen-Textur und ohne
  Fullscreen-Postprozess: dezentes Papierkorn auf Home- und
  Führerschein-Hintergründen, ein goldener Lichtstreifen über dem Zertifikat
  und ein weicher Wasserfarben-Reveal bei Szenenwechseln.
- Der neue Autoload `SceneTransition` bündelt alle Szenenwechsel. Er blockiert
  Eingaben während des Übergangs, schützt vor Doppelwechseln und respektiert
  die reduzierte Bewegung (statischer Glanz, direkter Szenenwechsel ohne Wipe).
  Auch die Klassenauswahl im Hauptmenü und der neue Bereich „Meine Lektionen“
  öffnen sich über denselben Sand-Wipe.
- `PaperEffects` erzeugt die kleinen Rauschtexturen und Materialien einmalig;
  `tools/check_shaders.gd` prüft Shader, Materialparameter und den Übergang.

### Deutsch-Hörwörter

- „Welches Wort hörst du?“-Aufgaben in Deutsch K1–K4 sind jetzt echte
  Audio-Aufgaben mit einem sichtbaren **Wort anhören**-Button. Die
  Drag-Varianten („Ziehe es in das Feld“) erhalten denselben Button.
- Der automatische Tipp für Audio-Aufgaben spricht nicht mehr pauschal von
  einem Geräusch, sondern bei Wort-Aufgaben vom gehörten Wort.
- `tools/check_lesson_ui.gd` prüft den Button für Choice- und Drag-Aufgaben;
  `tools/validate_lessons.py` verhindert, dass neue Hör-Aufgaben wieder ohne
  Audio-Typ angelegt werden.

### Limonaden-Garten & Führerschein-MVP

- Neuer Startbildschirm `HomeView`: Die aktive Hauptmenü-Bühne ist jetzt
  **ein einziges gebackenes Bild**
  (`assets/ui/home/home_bg_garden_mainmenu_baked.webp`, 2752×1536) auf Basis
  des vom Nutzer ausgewählten Gartenbilds
  (`home_bg_garden_mainmenu.webp`). Darauf sind Limonadenstand, Fill und das
  leere Weiter-Schild unten mittig komponiert. Die sechs leeren Fächer-Schilder
  aus dem ausgewählten Bild sind: Mathe am runden Kranz, Deutsch hängend über
  der Baumtür, Sachunterricht am Stumpf-Schild, Code am kleineren oberen
  Wandbrett, Englisch am größeren unteren Wandbrett und Medien am Blumenschild.
  Text, Icons, Fortschritt, Fokus-Glow und Klickflächen werden von
  `HomeSignOverlay` in Godot über die leeren Flächen gelegt; die dunkle Tinte
  sitzt mittig im jeweiligen Schriftfeld. Die Fortschrittsbalken unter den
  Schildern sind vorerst visuell deaktiviert; die Werte bleiben in Tooltip
  und Accessibility erhalten. Die Bühne ist über
  `tools/generate_home_mainmenu_stage.py` reproduzierbar; es wurde keine neue
  KI-Generierung verwendet. Sechs separate 512×512-Fächer-Icons
  (`assets/ui/home/icons/`) bleiben wiederverwendbar. Eine
  Aufmerksamkeits-Schleife pulsiert die sechs Schriften im Uhrzeigersinn
  (Deutsch → Code → Englisch → Medien → Sachunterricht → Mathe) nacheinander
  um 20 %, pausiert bei Interaktion und respektiert `reduced_motion`. Die
  durchgängige HUD-Leiste enthält Profil, Tagesziel mit 10 Segmenten, Münzen,
  Führerschein, Sticker, Spielplatz und Eltern. Keine Sprechblase mehr. Die
  ältere belebte Home-Karte und Variante B bleiben als Alternativen. Icons,
  Hauptmenü-Bühne, Welt-Layer, alternative Platten und alte Platzhalter
  bleiben über die Generator-Skripte reproduzierbar. Fill steht jetzt links
  neben dem Limonadenstand; Bühne und unsichtbare Klickfläche wurden
  gemeinsam verschoben. Der Wiederholen-Button für falsche Aufgaben sitzt
  jetzt als dezentes Icon in der rechten HUD-Aktionsgruppe statt als farbige
  Fläche im Tagesziel.
- **Neue Wasserfarben-Fill-Serie:** Sieben Posen (idle, wave, cheer,
  thinking, sad, sign, point) mit Recraft aus der gelieferten Referenz
  erzeugt, per `remove_background` freigestellt und als 256-/512-px-PNG mit
  Mipmaps eingebunden. Sie ersetzen die Pixelart-Posen in Lektionen,
  Elternbereich, Code, „Bald verfügbar“, Mini-Spielen und auf der
  Home-Bühne; die Home-Cheer-Pose wurde neu gebacken und die
  Mini-Spiel-Vorschaubilder wurden aktualisiert. Herkunft: 147 Credits,
  Details in `ASSET_PROVENANCE.md` und `assets/mascot/README.md`.
- Medien- und Code-Führerschein mit je fünf Stufen. Die Metadaten unter
  `data/fuehrerscheine/` referenzieren nur bestehende Section-IDs; Module
  starten gezielt ihren Abschnitt und überspringen den linearen Pfad nicht.
- **Führerschein-Reise:** Der Führerschein ist jetzt eine ruhige
  Wasserfarben-Reise mit gemaltem Weg, Modul-Knoten, Prüfungs-Flagge und
  grau/buntem Zertifikat-Emblem. Kein Zahnrad, keine separate Titelzeile,
  kein Scheme-Tab und kein Modul-starten-Button; das aktuelle Modul wird
  direkt über den Kreis gestartet, zukünftige sind gesperrt. Erledigte und
  aktuelles Modul bleiben anklickbar. Das Zertifikat-Emblem ist grau mit
  Schloss, bis das Zertifikat ausgestellt ist; dann bunt und klickbar.
  Klassenwechsel K0–K4 bleibt; die Notiz unten bleibt klein. Die Bühnen
  zeigen nur Pflanzen in den Ecken, keine Requisiten. Der Weg wurde mit
  Recraft `image_edit` als breites, warm gelbes Wasserfarben-Band mit weißen
  Strichen, Papier-Schatten und teal-farbener Code-Kontur direkt in die
  Bühnen gemalt. `tools/extract_fuehrerschein_paths.py` liest die Wegmitte
  aus den weißen Strichen, damit die Knoten exakt darauf sitzen. Embleme, Knotenbasen, Blattwerk, Flagge und Zertifikatspapiere
  sind neu; Modul-Icons, Badges und Deko kommen aus
  `tools/generate_fuehrerschein_icons.py`.
- Prüfungs-Runner mit 10 gemischten Aufgaben pro Stufe (60 % zum Bestehen),
  lokalen Stempeln und Papier-Zertifikat (`CertificateView`) inklusive
  „Als Bild speichern“.
- Elternbereich zeigt den Führerschein-Status pro Programm.
- Tagesziel von 3 auf 10 Aufgaben angehoben; Farbtrennung Mathe/Code und
  Art-Bible-Palette in `FillTheme` nachgezogen.
- Neuer Test `tools/check_fuehrerschein.gd`; `check_scenes` prüft jetzt
  28 Szenen.

### Gesamtstand

- 2.142 Aufgaben in 187 Abschnitten, 159 Bilder, 71 generative
  Mathe-Themenabschnitte.
- Android: versionName 1.2.0, versionCode 9, minSdk 24, targetSdk 36.
- Keine Änderung an den Berechtigungen: weiterhin keine
  Internet-Berechtigung, keine Werbung, kein Tracking.

## [1.1.0] – 2026-12-03

### Vorschulspiel „Groß, klein, dick, dünn“

- Neuer Aufgabentyp `size_tap`: Punkte, Balken, Ringe und Bildmotive werden in
  verschiedenen Größen bzw. Dicken gezeichnet. Das Kind tippt die kleinste,
  größte, dickste oder dünnste Form an.
- Neuer Sachunterricht-K0-Abschnitt `su_k0_s06` mit 12 Aufgaben: sechs
  Punktfelder (bis 12 Punkte), vier Balken-/Ringaufgaben und zwei
  Apfel-/Kirschenaufgaben.
- Eigene Zeichenfläche `src/core_ui/SizeTapBoard.gd`; Trefferflächen sind
  mindestens 44×44 px groß, überlappen nicht und die Zielform ist eindeutig.
- Demo-Szene `tools/SizeTapDemo.tscn`, Prüfung `tools/check_size_tap.gd`;
  der Inhalt ist über `tools/generate_size_tap_section.py` reproduzierbar.
- 159 Bilder insgesamt (unverändert gegenüber 1.0.6).

### Programmieren für die Vorschule

- `fill_code` ist jetzt auch für Klasse 0 freigeschaltet (`CodeRunner`,
  `SubjectRegistry`, `ContentPacks`).
- Neuer Abschnitt `code_k0_s01` „Tippe den Weg“ mit 10 Aufgaben im Modus
  `tap_path`: Das Kind tippt ein Nachbarfeld an, Fill springt genau einen Stein
  weiter und dreht sich automatisch in die Laufrichtung.
- Mauern blockieren den Weg; nicht benachbarte Felder werden sanft abgelehnt.
  Die nächsten gültigen Felder sind dezent hervorgehoben, der kürzeste Weg zum
  Ziel wird als Hinweis eingeblendet.
- Der Pfeil zeigt zuverlässig nach oben, unten, links oder rechts. Die Drehung
  liegt in einer eigenen Ebene, damit das Raster-Layout sie nicht zurücksetzt.
- Der Befehlsspeicher und die Vorwärts-/Dreh-/Start-Knöpfe sind im Tipp-Modus
  ausgeblendet; es gibt keine Eingabe von Wiederholungen oder Programmen.
- Eigene Prüfung `tools/check_code_tap.gd`, Demo `tools/CodeTapDemo.tscn`,
  Validator prüft `tap_path` und die Erreichbarkeit des Ziels.

### Wasser, Eis und Sprungstein

- Neue Feldtypen `water`, `ice` und `jump`: Wasser blockiert, Eis lässt Fill
  in Laufrichtung rutschen, ein Sprungstein trägt über ein Feld hinweg.
- Drei neue Vorschul-Abschnitte in `code_k0`: „Der Fluss“ (`s02`), „Der breite
  Fluss“ (`s03`) und „Sprung über den Fluss“ (`s04`) mit je 10 Aufgaben.
- Neuer Klasse-1-Abschnitt `code_k1_s07` „Der Fluss“ mit dem Befehl
  **Eisstein** im Programmaufbau: zur Bank laufen, Eisstein setzen, über das
  Eis zum Ziel.
- Neue Spezialstein-Leiste: im Tipp-Modus rechts mit Beschreibung, Anzahl und
  „Neu starten“; im Programmmodus kompakt oberhalb der Bewegungsknöpfe. Sie
  bleibt zusätzlich zur Vorlese- und Tipp-Funktion sichtbar.
- Validator und `tools/check_code_specials.gd` simulieren alle 40 neuen
  Lösungen in Python und in der echten CodeRunner-Engine.
- Startpfeil-Fix: Das Raster zeichnet nach dem Layout erneut, damit die
  Drehung exakt um die Feldmitte erfolgt. Auch bei Blickrichtung West sitzt
  der Pfeil jetzt zentriert im Startfeld (Regressionstest in
  `tools/check_code_grades.gd`).
- Gesamtstand: 2.142 JSON-Aufgaben in 187 Abschnitten
  (Code 338/29, Sach 349/34).

### Release

- versionCode 8, versionName 1.1.0 (Android APK/AAB, F-Droid, itch.io-Web-ZIP).
- Gesamtstand 2.142 Aufgaben in 187 Abschnitten, 71 generative
  Mathe-Abschnitte.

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
