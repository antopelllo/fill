# Herkunftsnachweis für Medien und Inhalte

Dieses Dokument belegt die Herkunft aller in Fill enthaltenen Grafiken, Texte
und Klänge und ordnet sie den jeweiligen Lizenzen zu. Es ergänzt `LICENSE`,
`NOTICE`, `LICENSE_AUDIT.md` und `LICENSES/ART-ASSETS.md`.

**Stand:** 22.12.2026

> **Altbestand:** Nicht mehr genutzte Assets wurden am 19.12.2026 nach
> `assets/alt/` verschoben (Spiegel der bisherigen Pfade unterhalb `assets/`).
> Die Typtabelle unten nennt für diese Dateien den aktuellen Archivpfad;
> historische Abschnitte können noch die frühere Ablage nennen.

## 1. Übersicht

| Kategorie | Pfad | Herkunft | Nachweis |
|---|---|---|---|
| Maskottchen „Fill“ | `assets/mascot/` | Mischung aus drei handgezeichneten Posen (MIT, 22.12.2026) und der bisherigen Wasserfarben-Serie aus Recraft (FAL) | handgezeichnet: `fill_cheer`, `fill_idle`, `fill_back` (256/512 px, Originale unter `source/*_drawn_original.png`); übrige Posen und `.aseprite`/`.json`-Arbeitsquellen FAL; alte Fassungen der drei Posen unter `assets/alt/mascot/`; Details unten |
| Handgezeichnete Fill-Posen (22.12.2026) | `assets/mascot/{fill_cheer,fill_idle,fill_back}.png`, `assets/mascot/hd/{fill_cheer,fill_idle,fill_back}.png`, `assets/ui/home/fill_standard_drawn.png`; Originale `assets/mascot/source/{fill_cheer,fill_idle,fill_back}_drawn_original.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (Jubel-Pose mit Funkeln, Standard-/Idle-Pose, Rückansicht); ersetzt die früheren Recraft-Fassungen (archiviert unter `assets/alt/mascot/` bzw. `assets/alt/ui/home/`) | 256×256 und 512×512 px RGBA mit Mipmaps bzw. 513×640 px für die Home-Bühne (Standard-Pose); Vollauflösungen 1524×2000, 1415×1996, 1322×1998 px (nicht im Build); eigene Zeichnungen (MIT); Details im Hinweis 22.12.2026 |
| UI-Symbole | `assets/ui/*.png` | teils eigene Pixelart, teils handgezeichnete Ersetzungen (siehe Hinweise 21.12.2026) | `.aseprite`-Quelldateien bzw. `assets/ui/source/*_drawn_original.png` |
| Gezeichnetes Herz-Icon | `assets/ui/icon_herz_gezeichnet.png` | handgezeichnet und digitalisiert (rosa Herz; die frühere Fassung von Antonino Filippello liegt unter `assets/alt/ui/icon_herz_gezeichnet.png`) | 96×136 px RGBA mit Mipmaps; Original `assets/ui/source/herz_umgedreht_drawn_original.png` (Anzeige entspricht dem Original, Herzbogen oben, Spitze unten); eigene Zeichnung (MIT) |
| Handgezeichneter Stern (Hauptmenü) | `assets/ui/icon_stern_gezeichnet.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (gelber Stern mit Hilfslinien) | 128×128 px RGBA mit Mipmaps; ersetzt den Stern am Sticker-Button im Hauptmenü (`HomeView.gd`, Altansicht `MainMenu.gd`), nicht den Bildbibliotheks-Stern `assets/ui/pictures/dinge/stern.png`; Original `assets/ui/source/stern_drawn_original.png` (624×518, nicht im Build); eigene Zeichnung (MIT) |
| Handgezeichnetes Haus-Icon | `assets/ui/icon_home.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (gelbes Haus mit rotem Dach, Schornstein, blauen Fenstern) | 40×40 px RGBA mit Mipmaps; ersetzt die bisherige 32×32-Pixelart app-weit und die „←“-Pfeile der Mini-Spiele (Start-/Zurück-zum-Start-Buttons in `LessonShell.tscn`, `CodeRunner.tscn`, Meine Lektionen, Führerschein; Zurück-Buttons in `MinigameHub.tscn`, `FillFlight.tscn`, `LemonJump.tscn`, `FillCatcher.tscn`, `WimmelWorld.gd`, `WimmelGame.gd`); Original `assets/ui/source/house_drawn_original.png` (383×542) und `house_pixel_original.png` (nicht im Build); eigene Zeichnung (MIT) |
| Handgezeichnete Zitrone mit Krone (Tagesziel) | `assets/ui/icon_zitrone_gezeichnet.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (gelbe Zitrone mit Krone, Gesicht und Funkeln) | 128×128 px RGBA mit Mipmaps; ersetzt die zehn kleinen Pixelart-Zitronen `assets/ui/icon_lemon.png` im Tagesziel des Hauptmenü-HUDs (`HomeView.gd`, `HomeView.tscn`); `icon_lemon.png` bleibt für Aufgaben-/Generator-Standardicons; Original `assets/ui/source/zitrone_drawn_original.png` (354×448, nicht im Build); eigene Zeichnung (MIT) |
| Handgezeichnetes Glühbirnen-Icon | `assets/ui/icon_bulb.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (gelbe Glühbirne mit Strahlen und blauem Gewinde) | 40×40 px RGBA mit Mipmaps; ersetzt die bisherige 32×32-Pixelart überall beim Tipp (`LessonShell.gd` HintButton, `CodeRunner.gd` Tipp-Button); Original `assets/ui/source/bulb_drawn_original.png` (676×831) und `bulb_pixel_original.png` (nicht im Build); eigene Zeichnung (MIT) |
| Handgezeichnetes Lautsprecher-Icon | `assets/ui/icon_speaker.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (blauer Lautsprecher/Box mit Schallwellen) | 32×32 px RGBA mit Mipmaps; ersetzt die bisherige 24×24-Pixelart app-weit (Vorlesen-Buttons in `SpeakerButton.tscn`, Lektionen, `CodeRunner`, `GradeSelector`, `ProfileSetup`, `MyLessonsView`, `FührerscheinView`, Wimmelwelt); Original `assets/ui/source/speaker_drawn_original.png` (389×259) und `speaker_pixel_original.png` (nicht im Build); eigene Zeichnung (MIT) |
| Handgezeichnetes Wissen-Buch-Icon | `assets/ui/icon_wissen_gezeichnet.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (aufgeschlagenes gelbes Buch) | 40×40 px RGBA mit Mipmaps; Icon am Wissen-Button (`LessonShell._add_knowledge_button()`, „Wissen“ in Lernquiz-Aufgaben und „Warum?“ bei Erklärungen); Original `assets/ui/source/wissen_drawn_original.png` (506×431, nicht im Build); eigene Zeichnung (MIT) |
| Handgezeichnetes Lektionen-Icon | `assets/ui/icon_lektionen_gezeichnet.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (blaues Buch mit lächelndem Gesicht) | 256×256 px RGBA mit Mipmaps; ersetzt das frühere Recraft-Icon am Lektionen-Button der Hauptmenü-Leiste (`HomeView.tscn`, `LessonsButton`); Original `assets/ui/source/lektionen_drawn_original.png` (340×403, nicht im Build), altes Recraft-Icon archiviert unter `assets/ui/source/lektionen_recraft_original.png`; eigene Zeichnung (MIT) |
| Handgezeichnetes Gamepad und Schloss (Hauptmenü) | `assets/ui/icon_gamepad_gezeichnet.png`, `assets/ui/icon_lock_gezeichnet.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (türkises Gamepad; dunkles Schloss) | je 128×128 px RGBA mit Mipmaps; ersetzen im Hauptmenü (`HomeView.gd`, Altansicht `MainMenu.gd`) den Spielplatz-Button und das Schloss am Eltern-Button; Originale `assets/ui/source/gamepad_drawn_original.png` (491×372) und `lock_drawn_original.png` (194×300, nicht im Build); eigene Zeichnungen (MIT) |
| Handgezeichneter Tennisball (Bildbibliothek) | `assets/ui/pictures/dinge/ball.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (Tennisball mit typischer Naht) | 96×96 px RGBA mit Mipmaps; ersetzt den bisherigen Pixelart-Ball in der Bildbibliothek (`data/picture_index.json`: Ball/ball), damit in Deutsch-/Englisch-Lektionen, Vorlese-/Bildaufgaben, Vorschauen und beim Geräusch „Ball“; Originale `assets/ui/source/tennisball_drawn_original.png` (233×249) und `assets/alt/ui/source/ball_pixel_original.png` (nicht im Build); eigene Zeichnung (MIT) |
| Handgezeichnete Icons, Fächer-Icons, Bildbibliotheks-Motive & Führerschein-Ersetzungen (21.12.2026) | `assets/ui/icon_check.png`, `icon_cross.png`, `icon_play.png`, `icon_play_white.png`, `icon_lock.png`, `icon_wiederholen_gezeichnet.png`; `assets/ui/home/icons/animated/{code_small,deutsch,englisch,mathe,sach,medien}.png`; `assets/ui/home/ornament_leaf.png`; `assets/ui/pictures/{schule/buch,dinge/uhr,dinge/schluessel,medien/handy,medien/radio}.png`; `assets/ui/fuehrerschein/icons/{bug,chat,clock,copyright,flag,heart,key,loop,magnifier}.png`, `badges/{check,lock}.png`, `decor/{flag_finish,leaf_sprig}.png`; regenerierte Sticker unter `assets/ui/stickers/` | vom Projektauftraggeber handgezeichnet und digitalisiert; `flag_finish` aus Fahne + Wiese komponiert | Details im Hinweis 21.12.2026 unten; alte Dateien unter `assets/alt/`; eigene Zeichnungen (MIT) |
| Handgezeichnete Medien-Führerschein-Assets (22.12.2026) | `assets/ui/fuehrerschein/icons/{media,megaphone,photo,shield}.png`, `node_exam.png`, `node_current.png`, `node_paper.png`, `decor/nummernschild.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (aus `assets/scan/scan0025`) | Originale `assets/ui/source/{tablet,megafon,foto,schild,fuehrerschein_aktiv,fuehrerschein_deaktiv,nummernschild_fuehrerschein}_drawn_original.png` (nicht im Build); alte Fassungen unter `assets/alt/ui/fuehrerschein/`; Details im Hinweis 22.12.2026 unten; eigene Zeichnungen (MIT) |
| Profil-Avatare (Baukasten + 300 Presets) | `assets/ui/profile/avatars/` | eigene, deterministisch mit Aseprite/Lua erzeugte Pixelart | 379 Bausteine + 300× PNG + 300× `.aseprite`, `manifest.json`, Generator `tools/generate_avatars.lua`; keine Fremdmaterialien |
| Mini-Game-Hintergründe | `assets/ui/minigames/backgrounds/` | mit Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook` erzeugt | 3× WebP 1344×756 (16:9), ohne Figuren/Text; `catcher` nach einem leeren Neuentwurf; 8 Credits |
| Fill-Animationen | `assets/mascot/fill_flight.png`, `fill_run_side.png`, `fill_jump_side.png` | mit Recraft `image_edit` (`nano_banana_2p1`) aus der Fill-Serie abgeleitet, per `remove_background` freigestellt | je 256×256, transparent; 38 Credits; Flamme/Rauch/Flip/Squash zur Laufzeit |
| Fill-Rückansicht (FillCode, handgezeichnet) | `assets/mascot/fill_back.png`, `assets/mascot/hd/fill_back.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (Rückansicht mit grüner Latzhose); ersetzt die frühere Recraft-Rückansicht (archiviert unter `assets/alt/mascot/`) | 512×512 (hd) und 256×256, transparent, Mipmaps; Original `assets/mascot/source/fill_back_drawn_original.png` (1322×1998, nicht im Build); eigene Zeichnung (MIT); Fill läuft damit nach Norden (`CodeBoard._apply_facing_visual`) |
| Zeigefinger-Hand (FillCode-Vorführung) | `assets/ui/code/hand_point.png` | mit Recraft `recraftv4_1_raster` (ohne Stilvorlage, weil der Stil Hintergrund und Gelbton einfärbte) erzeugt, per `remove_background` freigestellt | 256×256, transparent; 2 + 2 + 1 Credits (ein verworfener Versuch); `CodeTutorial` zeichnet sie als Hand; Fingerspitze bei (0,47 | 0,02) |
| FillCode-Töne | `assets/audio/code/code_*.ogg` (18 Dateien) | eigene, vollständig synthetische Produktion mit NumPy/SciPy, in Ardour 9 (Flatpak) als Stem importiert, gemischt und mit `ardour9-export` gerendert; ffmpeg kodiert OGG Vorbis (mono, 44,1 kHz, q5) | `tools/generate_code_audio.py` (baut auf `tools/generate_minigame_audio.py` auf); Projekte unter `~/FillAudioArdour/CodeSFX`; keine fremden Samples; MIT; Steckbrief `assets/audio/code/SOUNDS_SPEC.md` |
| Code-Sterne-Sticker | `assets/ui/stickers/code_stars_k1.png` bis `k4.png` | aus der vorhandenen Klassen-Medaille, dem Sticker-Laptop von Dante Filippello und einem gezeichneten Stern mit Pillow komponiert (`tools/generate_sticker_assets.py`) | 256×256; kein neuer Recraft-Aufruf |
| Sammel-Sticker (Fach- & Meister-Sticker) | `assets/ui/stickers/set_*.png`, `mastery_*.png` | Kompositionen aus den vorhandenen Rahmen/Medaillen und den handgezeichneten Fach-/Trophäen-Motiven (Mathe: Mathe_Trophaee; Medien: Kamera_Trophaee für `set_medien_k2`–`k4`, radio_Trophaee für `mastery_medien`, Sprechblase allein in `set_medien_k1`, Lautsprecherbox von Dante Filippello in `set_medien_k0`; Code: Sticker-Laptop von Dante Filippello, Roboter allein in `set_code_k1`; Sachunterricht: Sonne in `set_sach_k1` und Tipi in `set_sach_k4` von Dante Filippello; übrige Fächer: aktuelle Hauszeichnungen) | `tools/generate_sticker_assets.py`; alte 39 Sticker-Fassungen unter `assets/alt/ui/stickers/`; FAL/MIT-Mischkomposition (Rahmen/Medaillen FAL, handgezeichnete Motive MIT) |
| Mini-Game-Cover | `assets/ui/minigames/fill_flight.png`, `lemon_jump.png`, `fill_catcher.png` | Recraft `image_edit` (`nano_banana_2p1`) aus Fill-Pose + Bühne, textlos | 600×338 (16:9), 21 Credits + 29 Credits Korrekturversuche für Lemon Jump; Originale in `assets/ui/minigames/source/` (nicht im Build) |
| Münze (handgezeichnet) | `assets/ui/icon_coin.png`, `assets/ui/minigames/sprites/item_coin.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (goldene Münze mit „G“, Hilfslinien sichtbar) | 128×128 px RGBA mit Mipmaps; ersetzt die frühere 32×32-Pixelart-Münze app-weit (HUD, Lektionen, Belohnung, Mini-Games/Hub); Original `assets/ui/minigames/sprites/source/coin_drawn_original.png` (222×209, nicht im Build); eigene Zeichnung (MIT); Details `assets/ui/minigames/sprites/README.md` |
| Fill-Flight-Sprites (handgezeichnet) | `assets/ui/minigames/sprites/pipe_body.png`, `pipe_cap.png`, `bee.png`, `balloon.png`, `cloud_1.png`, `cloud_2.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (Röhren, Biene als Gegner, Heißluftballon, zwei Wolken); keine Fremdmaterialien | Laufzeitfassungen mit Mipmaps (192×613, 256×141, 192×142, 192×367, 512×280, 512×288); Originale unter `source/*_original.png` (nicht im Build); eigene Zeichnungen (MIT); Details `assets/ui/minigames/sprites/README.md` |
| Lemon-Jump-Sprites (handgezeichnet) | `assets/ui/minigames/sprites/platform_static.png`, `platform_moving.png`, `platform_breakable.png`, `platform_breakable_broken.png`, `platform_extra_pink.png`, `platform_spring.png`, `star_pickup.png`, `pickup_lemon.png`, `butterfly.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (Gras-, Wolken-, angerissene Gras-Bruch- und rosa Trampolinplattform in gerader und gebogener Form, Stern, Bonuszitrone, Schmetterling; Bruchfassung der zerbrechlichen Plattform aus `assets/scan/scan0006/Zerbrochene_platform.png` (ganzes Bild)); keine Fremdmaterialien | Laufzeitfassungen mit Mipmaps (512×103, 512×92, 512×100, 512×122, 512×62, 512×149, 192×230, 96×185, 192×171); Originale unter `source/*_original.png` (nicht im Build); eigene Zeichnungen (MIT); Bruch-Shader `assets/shaders/break_dissolve.gdshader`; Details `assets/ui/minigames/sprites/README.md` |
| Fill-Catcher-Sprites (handgezeichnet) | `assets/ui/minigames/sprites/item_lemon.png`, `item_star.png`, `item_obstacle.png`, `item_golden.png`, `item_clock.png`, `item_clock_rare.png`, `heart_full.png`, `heart_empty.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (Zitrone, Stern, Bombe als Hindernis, goldene Zitrone mit Krone, regelmäßige Zeituhr mit +2 s, seltene Uhr mit +10 s, volles und leeres Herz); keine Fremdmaterialien | Laufzeitfassungen mit Mipmaps (96×185, 128×128, 128×176, 128×161, 128×128, 128×166, 96×88, 96×88); Originale unter `source/*_original.png` (nicht im Build); eigene Zeichnungen (MIT); Details `assets/ui/minigames/sprites/README.md` |
| Bildbibliothek | `assets/ui/pictures/`, `assets/ui/animals/` | eigene Pixelart; fünf Motive (Buch, Uhr, Schlüssel, Handy, Radio) am 21.12.2026 durch Handzeichnungen ersetzt | `.aseprite`-Quelldateien, `data/picture_index.json`, Hinweis 21.12.2026 |
| An-die-richtige-Stelle-Boards | `assets/ui/place/` | eigene Illustrationen; die Schneemann-Puzzle-Teile und vier Organe-Puzzle-Teile (Gehirn, Lunge, Herz, Magen) sind seit 22.12.2026 vom Projektauftraggeber handgezeichnet | `tools/generate_place_assets.py` (Boards und übrige Teile deterministisch, ohne Fremdmaterial); Schneemann-Teile: Originale `assets/ui/source/schneemann_*_drawn_original.png` (nicht im Build), alte Fassungen unter `assets/alt/ui/place/snowman/`; Organe: Originale `assets/ui/source/organ_*_drawn_original.png`, alte Fassungen unter `assets/alt/ui/place/organs/`; Details in den Hinweisen 22.12.2026 |
| Limonadenstand | `assets/ui/home/limonadenstand.png` | vom Projektauftraggeber gelieferte Aquarell-Illustration | 1024×1024-PNG mit Transparenz; Client-Freigabe erforderlich; Pixelart-Original weiterhin unter `pixelart/limonadenstand/` |
| Ruhige Home-Bühne (Quelle) | `assets/alt/ui/home/home_bg_garden.webp` | mit Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook` neu generiert | 2560×1440; 4 Credits + 1 Credit Upscale; dient als Quell-Bühne |
| Aktive Hauptmenü-Bühne | `assets/ui/home/home_bg_garden_mainmenu_baked.webp` | eigene Komposition aus dem ausgewählten Bild, Stand, handgezeichneter Fill-Standard-Pose (MIT) und leerem Weiter-Schild; keine neue KI-Generierung | `tools/generate_home_mainmenu_stage.py`; 2752×1536; 16:9-Sicherheitsbereich; Text/Icons/Fortschritt/Klickflächen sind Code; enthält den gelieferten Limonadenstand (Client-Freigabe erforderlich); Komposition mit Recraft-Gartenbild unter FAL |
| Übergroßer Home-Hintergrund | `assets/ui/home/home_bg_garden_mainmenu_bleed.webp`, Quellen `assets/ui/home/source/mainmenu_outpaint_*.webp` | Rand mit Recraft `image_edit` (`nano_banana_2p1`) aus der Baked Stage weitergemalt (Bühne mittig auf weißem Rand, 1376×768), Recraft `crisp_upscale` auf 4096×2286; mit Pillow ausgerichtet, farblich angeglichen und an der Bühnenkante weich übergeblendet | `tools/generate_home_painted_bleed.py`; 3456×1944; zentraler 2560×1440-Sicherheitsbereich unverändert; 7 + 1 Credits (ein erster Aufruf brach ohne Abbuchung ab); FAL |
| Leisten-Icon „Wiederholen“ | `assets/ui/icon_wiederholen_gezeichnet.png`; Original `assets/ui/source/wiederholen_blau_drawn_original.png`; früheres Recraft-Rohbild `assets/alt/ui/source/icon_wiederholen_gezeichnet_recraft.jpg` | handgezeichnet und digitalisiert (blauer Kreis-Pfeil, 256×256 mit Mipmaps); ersetzt das bisherige orange Recraft-Icon | eigene Zeichnung (MIT); altes Recraft-Bild archiviert (FAL) |
| Ausgewähltes Hauptmenü-Quellbild | `assets/ui/home/home_bg_garden_mainmenu.webp` | Kopie des ausgewählten Recraft-Kandidaten mit sechs leeren Schildern (ursprünglich `candidates/home_bg_garden_signs_blank.webp`) | 2752×1536; 20 Credits; ohne Stand/Fill/CTA/Text |
| Vorherige Baked Stage (Altbestand) | `assets/alt/ui/home/home_bg_garden_baked.webp` | eigene Komposition der vorherigen Home-Variante | `tools/generate_home_baked_stage.py`; 2560×1440; nicht mehr aktive Hauptmenü-Bühne; enthält den gelieferten Limonadenstand (Client-Freigabe erforderlich) |
| Home-Bühnen-Variante mit Halbkreis + leerem Weiter-Schild | `assets/alt/ui/home/candidates/home_bg_garden_signs_blank_with_cta.webp` | eigene Komposition aus dem Recraft-Kandidaten `home_bg_garden_signs_blank.webp`, dem neuen Kandidaten-Log `sach_fallen_log_sign_blank.png` und der vorhandenen leeren CTA-Requisite `world/cta_weiter.png` | 2752×1536; exakt 6 Fächer-Schilder + 1 leeres Weiter-Schild; Sach als umgefallener Baumstamm; nicht in `HomeView` eingebunden |
| Fallen-Log-Sach-Schild (Kandidat) | `assets/alt/ui/home/candidates/sach_fallen_log_sign_blank.png` | mit Recraft im Fill-Stil generiert (2 Entwürfe, 4 Credits), per `remove_background` freigestellt (1 Credit), für die Bühne maskiert/skaliert | 640×288; leere Schildfläche; im ausgewählten Hauptmenü nicht aktiv (dort Stumpf-Schild) |
| Home-Weltbuttons (Quell-Requisiten) | `assets/alt/ui/home/world/button_*.png`, `assets/ui/home/world/cta_weiter.png` | mit Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook` erzeugt und freigestellt | 7 Requisiten (655–1421 px breit); ca. 31 Credits inkl. Freisteller; in der aktiven Baked Stage verwendet |
| Welt-Layer (Schatten, Vordergrund, Nagel, langer Mathe-Pfosten) | `assets/alt/ui/home/world/shadow_*.png`, `assets/alt/ui/home/world/foreground_*.png`, `assets/alt/ui/home/world/nail_iron.png`, `assets/alt/ui/home/world/button_mathe_long.png`, `assets/ui/home/world/brush_dab.png` | eigene, mit Python/Pillow aus vorhandenen Assets/Bühne abgeleitete Layer; soweit aus Recraft-Assets abgeleitet, FAL | `tools/generate_home_world_layers.py`; deterministisch |
| Wasserfarben-Platten (Alternative) | `assets/alt/ui/home/world/plate_*.png` | eigene, mit Python/Pillow deterministisch erzeugte Wasserfarben-Flächen | `tools/generate_home_assets.py`; 140×36 bis 340×114; auf dem aktiven Home-Screen nicht verwendet |
| Fächer-Icons Home (Altbestand) | `assets/alt/ui/home/icons/*.png` | eigene, mit Python/Pillow deterministisch gezeichnete Icons | `tools/generate_home_icons.py`; 512×512, transparent; nicht mehr aktiv |
| Fächer-Icons Home | `assets/ui/home/icons/animated/{deutsch,englisch,mathe,sach,medien,code_small}.png` (alle sechs handgezeichnet, siehe Hinweis 21.12.2026); frühere Wasserfarben-PNGs und Rohbilder unter `assets/alt/ui/home/icons/animated/` | die sechs ursprünglichen Wasserfarben-Icons (Buch, Abakus, Globus+Sprechblase, Lupe+Pflanze, Kamera, Laptop) wurden mit Recraft `generate_image` erzeugt, freigestellt und skaliert und sind inzwischen vollständig durch eigene Handzeichnungen ersetzt | 9 Generierungen + 8 Freisteller = 26 Credits (historisch); aktive sechs Icons: eigene Zeichnungen (MIT); alte Recraft-Fassungen archiviert (FAL 1.0) |
| Holzschild-Rahmen (Altbestand) | `assets/ui/home/sign_frame_wood.png` | mit Recraft im selben Stil generiert und freigestellt | 512×573; 4 Credits + 1 Credit `remove_background`; auf dem Home-Screen nicht mehr verwendet |
| Blattornament | `assets/ui/home/ornament_leaf.png` | handgezeichnete Ersetzung (Original `assets/ui/source/blatt_drawn_original.png`; frühere Pillow-Fassung unter `assets/alt/ui/home/ornament_leaf.png`) | 128×128 RGBA mit Mipmaps; eigene Zeichnung (MIT) |
| Belebte Home-Karte (Alternative) | `assets/alt/ui/home/garden_bg_watercolor.webp` | vom Projektauftraggeber gelieferte Orientierungskarte, per Recraft-Image-Edit vom zentralen Stand befreit | 2752×1536; KI-Bearbeitung FAL, Client-Freigabe für die Karte erforderlich; Kandidat B unter `assets/alt/ui/home/candidates/` |
| Fill-Pose „Standard“ (Home) | `assets/ui/home/fill_standard_drawn.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (Standard-/Idle-Pose, `fillStandard`); ersetzt die frühere Recraft-Cheer-Pose `assets/ui/home/fill_cheer_watercolor.png` (archiviert unter `assets/alt/ui/home/fill_cheer_watercolor.png`) | 513×640, transparent; Quell-Asset für die aktive Home-Bühne; eigene Zeichnung (MIT); Details im Hinweis 22.12.2026 |
| Fill-Pose „Point“ | `assets/alt/ui/home/candidates/fill_point_watercolor.png` | mit Recraft aus derselben Referenz erzeugt und freigestellt | 398×512, transparent; Kandidat für Lektionsbühnen |
| Garten-/Führerschein-Platzhalter | `assets/alt/ui/home/garden_bg.png`, `assets/alt/ui/home/garden_foreground.png`, `assets/alt/ui/home/location_*.png`, `assets/alt/ui/fuehrerschein/stamp_done.png`, `assets/alt/ui/fuehrerschein/certificate_bg.png` | eigene Illustrationen | `tools/generate_home_assets.py` (deterministisch, ohne Fremdmaterial) |
| Führerschein-Reise: Hintergründe, Embleme, Knoten, CTA, Zertifikatspapier | `assets/ui/fuehrerschein/bg_journey_*.webp`, `emblem_*.png`, `node_*.png`, `assets/alt/ui/fuehrerschein/cta_button.png`, `certificate_bg_*.webp`, `certificate_seal.png`; `decor/flag_finish.png` jetzt handgezeichnet (siehe Hinweis 21.12.2026), alte Recraft-Flagge unter `assets/alt/ui/fuehrerschein/decor/flag_finish.png` | Pflanzen-Bühnen mit Recraft `recraftv4_1_raster`; breiter, warm gelber Weg per Recraft `image_edit` (`nano_banana_pro`) direkt in die Bühne gemalt; Embleme/Knoten/Siegel freigestellt | Details unten; CTA archiviert/nicht aktiv |
| Führerschein-Icons, Badges und Deko | `assets/ui/fuehrerschein/icons/`, `badges/`, `decor/leaf_sprig.png`, `decor/node_glow.png` | teils handgezeichnete Ersetzungen (bug, chat, clock, copyright, flag, heart, key, loop, magnifier; badges check/lock; leaf_sprig) und übrige eigene Pillow-Icons | `tools/generate_fuehrerschein_icons.py` überspringt die handgezeichneten Dateien; Details im Hinweis 21.12.2026 |
| Lernraum „Meine Lektionen“ | `assets/ui/lessons/lesson_room.webp`, `lesson_room_bleed.webp`, `source/lesson_room_recraft_a.webp`, `assets/alt/ui/lessons/source/lesson_room_recraft_b.webp` | mit Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook` erzeugt; erster Entwurf gewählt, mit Pillow auf 2560×1440 gebracht | 2 Entwürfe, 4 Credits; `tools/generate_screen_bleed.py`; Details in `assets/ui/lessons/README.md`; FAL |
| FillCode-Spielfeld (Garten-Objekte) | `assets/ui/code/board/obj_*.webp`, Quellen `assets/ui/code/board/source/objects_sheet_*.webp` | ein Recraft-Bogen mit acht Objekten (Busch, Fels, Teich, Eisteich, Sprungstein, Limonadenglas, Zitrone, Wegweiser) im Stil `Fill Watercolor Storybook` (`recraftv4_1_raster`, 2:1), per Recraft `remove_background` freigestellt, mit Pillow an den Lücken in einzelne Objekte geschnitten | `tools/generate_code_board_assets.py`; 2 + 1 Credits; FAL |
| FillCode-Winter-Welt | `assets/ui/code/board/winter_*.webp` (Busch, Fels, Schlüssel, Tür zu/offen, Brücke, Schalter oben/unten, Eisfuchs), Quelle `source/winter_sheet_cut.webp` | ein Recraft-Bogen (3×3 Objekte, Stil `Fill Watercolor Storybook`, `recraftv4_1_raster`), per `remove_background` freigestellt, mit Pillow über Zusammenhangskomponenten in einzelne Objekte geschnitten; Fuchs und Büsche leicht abgekühlt | `tools/generate_code_board_assets.py --world winter`; 2 + 1 Credits; FAL |
| FillCode-Winter-Wiese | `assets/ui/code/board/winter_meadow.webp`, Quelle `source/winter_meadow_recraft.webp` | mit Recraft `recraftv4_1_raster` ohne Stilvorlage (die Vorlage färbte gelb und setzte Zitronenbäume) erzeugt, mit Pillow bläulich getönt und mit runden Ecken versehen | 1024×1024; 2 + 2 Credits (ein verworfener Versuch); FAL |
| FillCode-Wiese | `assets/ui/code/board/board_meadow.webp`, Quelle `source/meadow_recraft.webp` | mit Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook` (1:1) erzeugt, mit Pillow Richtung Grün getönt (Farbton/Sättigung, Multiplikation) und mit runden Ecken versehen | `tools/generate_code_board_assets.py`; 1024×1024; 2 Credits; FAL |
| Lektionskarten-Papier | `assets/ui/lessons/lesson_card.png` | eigene, mit Python/Pillow deterministisch gezeichnete Wasserfarben-Karte | `tools/generate_lesson_card.py`; 1024×600, transparent; MIT |
| Store-Grafiken Wimmelwelt | `store/feature-graphic-1024x500.png`, `store/itch-cover-630x500.png` | aus der Wimmel-Szene `assets/wimmel/scenes/hafen.webp` (Recraft, FAL) und Noto Sans lokal komponiert | `tools/generate_store_graphics.py`; ältere Bühnen `store/source/*watercolor*.webp` als Reserve (8 Credits) |
| Fächer-Kacheln (Altbestand) | `assets/alt/ui/subjects/` | eigene Pixelart | `.aseprite`-Quelldateien; app-weit durch die Wasserfarben-Fächer-Icons aus dem Hauptmenü ersetzt und nach `assets/alt/ui/` archiviert (siehe Hinweis 20.12.2026) |
| App-Icon | `assets/ui/icon_app.aseprite` | eigene Pixelart | `.aseprite`-Quelle, PNG-Export |
| Schriften | `assets/fonts/` | Noto-Projekt | SIL OFL 1.1, `LICENSES/OFL-1.1.txt` |
| Lehrplan-Aufgaben | `data/lessons/*.json` | eigene Formulierungen | Git-Historie, `CONTENT_PLAN.md` |
| Lernpfad-Generator | `src/subjects/fill_math/MathGenerator.gd` | eigener Code | Quellcode |
| Soundeffekte | `src/autoload/SFXManager.gd` | prozedural erzeugt | Quellcode, keine Samples |
| Tierstimmen | `assets/audio/animals/` | BigSoundBank (12× CC0), Wikimedia Commons (2× CC0, 1× Public Domain, 1× CC BY 3.0, 1× CC BY 4.0) | Quell-URL, Urheber und Lizenz pro Datei in `LICENSES/ANIMAL-SOUNDS.md` und `data/animal_sounds.json` |
| Geräusche | `assets/audio/sounds/` | BigSoundBank (18× CC0) | Quell-URL, Titel und Lizenz pro Datei in `LICENSES/SOUNDS.md` und `data/animal_sounds.json` |
| Wimmel-Suchgeräusche | `assets/audio/wimmel/` (16 neu) + 9 Wiederverwendungen aus `animals/` und `sounds/` | BigSoundBank (13× CC0 neu), Wikimedia Commons (2× CC BY-SA 3.0/4.0, 1× Public Domain) | Quell-URL, Urheber, Lizenz und Bearbeitung pro Datei in `LICENSES/WIMMEL_SOUNDS.md` |
| Lern-Musik | `assets/audio/music/fill_study_loop.ogg` | eigene, vollständig synthetische Produktion (Rhodes, Bass, Marimba, Fläche, Drums, Vinyl-Textur); keine Samples | `tools/generate_study_music.py`; 72-s-Loop, 80 BPM, C-Dur; MIDI-Quelle unter `music_source/`; **MIT**, Copyright (c) 2026 Fill contributors, Lizenztext `LICENSES/MUSIC.md` |
| Mini-Game-Musik | `assets/audio/music/minigame_flight_loop.ogg`, `minigame_jump_loop.ogg`, `minigame_catcher_loop.ogg` | eigene, vollständig synthetische Produktion (Stems mit NumPy/SciPy, Mix/Export mit Ardour 9); keine Samples | `tools/generate_minigame_audio.py`; 32,0 s / 45,7 s / 42,9 s, nahtlos loopbar, −16,0 LUFS; Ardour-Projekte unter `~/FillAudioArdour`; **MIT**, `LICENSES/MUSIC.md` |
| Mini-Game-Sounds | `assets/audio/minigames/mg_*.ogg` | eigene, vollständig synthetische Soundeffekte, in Ardour 9 exportiert; keine Samples | `tools/generate_minigame_audio.py`; 21 Sounds (Countdown, Flug, Sprung, Feder, Sammeln, Zeituhr, Fieber, Fanfare); **MIT**, `LICENSES/MUSIC.md`, `assets/audio/minigames/README.md` |
| Sprachausgabe | `assets/tts/web/`, `tools/fetch_piper.sh` | Fremdkomponenten | `LICENSES/`, `THIRD-PARTY-NOTICES.md` |
| Referenzbilder | `beispiel bilder/`, `bug screenshots/` | Moodboards/Screenshots | **nicht** Teil der App, per `.gitignore` und Exportfilter ausgeschlossen |

### 1.1 Lizenzzuordnung

| Gruppe | Lizenz | Nachweis |
|---|---|---|
| Quellcode, eigene Pixelart, Texte, eigene Musik | **MIT** | `LICENSE`; für die Musik zusätzlich `LICENSES/MUSIC.md` |
| Mit Recraft erstellte Kunst-Assets | **Fill Art License 1.0** | `LICENSES/FILL-ART-LICENSE-1.0.txt`, Dateiliste `LICENSES/ART-ASSETS.md` |
| Vom Auftraggeber gelieferte Aquarelle | separate schriftliche Freigabe | Abschnitt 2 dieses Dokuments |
| Noto-Schriften | SIL OFL 1.1 | `LICENSES/OFL-1.1.txt` |
| Tierstimmen | CC0 / Public Domain / CC BY | `LICENSES/ANIMAL-SOUNDS.md` |
| Geräusche | CC0 1.0 | `LICENSES/SOUNDS.md` |
| Wimmel-Suchgeräusche | CC0 / CC BY-SA 3.0 & 4.0 / Public Domain | `LICENSES/WIMMEL_SOUNDS.md` |
| Piper / espeak-ng | MIT / GPLv3+ | `THIRD-PARTY-NOTICES.md` |
| Web-Stimmen (Piper medium) | CC0 / CC BY 4.0 | `LICENSES/TTS-VOICES.md` |

Die Fill Art License 1.0 erlaubt Nutzung, Bearbeitung, Weitergabe und
kommerzielle Nutzung; sie untersagt das Training von KI-Modellen mit den
Assets. Diese Bedingung gibt die Recraft-AGB weiter (Basic-/Paid-Plan,
Generierung im Dezember 2026). Die FAL ist keine OSI-Lizenz; der Quellcode
bleibt MIT.

### 1.2 Recraft-Nachweis

- Der verwendete Recraft-Account ist **Basic (paid)**; die dokumentierten
  Generierungen fanden im Dezember 2026 statt. Die Credits sind in den
  Hinweisen unten aufgeführt. Rechnung und Credit-Historie werden im
  Projektarchiv aufbewahrt.
- Nach den Recraft-Bedingungen (ToS §7.2, Developer Terms §6.2) besitzt das
  Projekt die damit erzeugten Assets und darf sie kommerziell nutzen. Die
  einzige Weitergabebedingung ist das Verbot, die Assets zum Training von
  KI-Modellen zu verwenden; die Fill Art License 1.0 gibt sie weiter.
- Einige Assets wurden über Recraft mit dem externen Modell `nano_banana_pro`
  erzeugt. Recraft weist darauf hin, dass zusätzlich die Bedingungen des
  Drittanbieters gelten können. Vor einer kommerziellen Veröffentlichung
  prüfen; die Dateiliste nennt die betroffenen Assets.
- Recraft kann Metadaten/Watermarks einbetten. Die Original-Downloads werden
  aufbewahrt; vorhandene Metadaten nicht entfernen.

> **Hinweis Mini-Game-Art (11.12.2026):** Die drei Hintergründe
> `assets/ui/minigames/backgrounds/*.webp` wurden mit
> `generate_image` (`recraftv4_1_raster`, Stil `Fill Watercolor Storybook`,
> 2 Credits je Bild) erzeugt; der Catcher-Entwurf wurde wegen fliegender
> Zitronen im Spielbereich einmal wiederholt (2 Credits). Die drei
> Fill-Posen `fill_flight`, `fill_run_side`, `fill_jump_side` entstanden mit
> `image_edit` (`nano_banana_2p1`, 14 + 14 + 7 Credits) aus der bestehenden
> Fill-Serie und wurden mit `remove_background` (3 Credits) freigestellt.
> Zusammen 46 Credits. Die freigestellten Original-Downloads liegen unter
> `assets/ui/minigames/backgrounds/source/` und `assets/mascot/source/`
> (nicht im Build); die finalen WebP-/PNG-Fassungen sind oben dokumentiert.
> Die Bühnen enthalten bewusst keine Figuren, keinen Text und keine UI.
>
> **Hinweis Münze (18.12.2026):** Die handgezeichnete Münze wurde vom
> Projektauftraggeber als transparentes PNG geliefert (Original 222×209 px
> unter `assets/ui/minigames/sprites/source/coin_drawn_original.png`, per
> `.gdignore` nicht im Build). Aufbereitung: Zuschnitt auf den Alphakanal-
> Inhalt (204×204), 6 px transparenter Rand, Lanczos-Verkleinerung auf
> 128×128. Sie liegt als `assets/ui/minigames/sprites/item_coin.png` und –
> auf Wunsch des Auftraggebers als Ersatz der alten Pixelart-Münze – auch
> als `assets/ui/icon_coin.png` vor. Damit wird sie in den Mini-Games (HUD in
> Fill Flight, Lemon Jump, Fill Catcher, Mini-Spiele-Hub sowie fallende
> Münze in Fill Catcher) und app-weit (Hauptmenü/Home, Lektionen,
> Code-Runner, Münzbelohnung) verwendet; Münz-Icons erhalten lineare
> Filterung mit Mipmaps, die Pixelart-Icons bleiben unverändert. Lizenz:
> eigene Zeichnung, MIT.
>
> **Hinweis Lektionen-Buch (21.12.2026):** Die vom Projektauftraggeber
> gelieferte Zeichnung eines blauen Buchs mit lächelndem Gesicht (transparentes
> PNG, 340×403 px, Original unter
> `assets/ui/source/lektionen_drawn_original.png`, per `.gdignore` nicht im
> Build) wurde auf den Alphakanal-Inhalt (333×397 px) zugeschnitten, per
> Lanczos auf 201×240 px verkleinert und mittig mit 8 px Rand auf 256×256 px
> platziert. Als `assets/ui/icon_lektionen_gezeichnet.png` mit Mipmaps ersetzt
> sie unter demselben Pfad das bisherige Recraft-Lektionen-Icon am
> Lektionen-Button der Hauptmenü-Leiste (`HomeView.tscn`, `LessonsButton`);
> `FillTheme.apply_icon_filter()` bzw. `texture_filter = 4` filtert es linear
> mit Mipmaps. Das alte Recraft-Icon liegt archiviert unter
> `assets/ui/source/lektionen_recraft_original.png` (Rohquelle
> `assets/ui/source/icon_lektionen_gezeichnet_recraft.jpg`, nicht im Build,
> weiterhin FAL). Lizenz der neuen Zeichnung: eigene Zeichnung, MIT.
>
> **Hinweis Wissen-Buch (21.12.2026):** Die vom Projektauftraggeber gelieferte
> Zeichnung eines aufgeschlagenen gelben Buchs (transparentes PNG, 506×431 px,
> Original unter `assets/ui/source/wissen_drawn_original.png`, per `.gdignore`
> nicht im Build) wurde auf den Alphakanal-Inhalt (500×425 px) zugeschnitten,
> per Lanczos auf 38×32 px verkleinert und mittig mit 1 px Rand auf 40×40 px
> platziert. Als `assets/ui/icon_wissen_gezeichnet.png` mit Mipmaps sitzt sie
> als Icon am Wissen-Button (`LessonShell._add_knowledge_button()`, für
> „Wissen“ in Lernquiz-Aufgaben und „Warum?“ bei Erklärungen) und wird über
> `FillTheme.apply_icon_filter()` linear mit Mipmaps gefiltert. Lizenz: eigene
> Zeichnung, MIT.
>
> **Hinweis Tagesziel-Zitrone (21.12.2026):** Die vom Projektauftraggeber
> gelieferte Zeichnung einer Zitrone mit Krone (transparentes PNG, 354×448 px,
> Original unter `assets/ui/source/zitrone_drawn_original.png`, per `.gdignore`
> nicht im Build) wurde auf den Alphakanal-Inhalt (340×434 px) zugeschnitten,
> per Lanczos auf 94×120 px verkleinert und mittig mit 4 px Rand auf 128×128 px
> platziert. Als `assets/ui/icon_zitrone_gezeichnet.png` mit Mipmaps ersetzt
> sie die zehn kleinen `assets/ui/icon_lemon.png`-Segmente im Tagesziel des
> Hauptmenü-HUDs (`HomeView.gd`/`HomeView.tscn`), dort 40 × 40 px groß ohne
> Vergrößerung der HUD-Leiste; `FillTheme.apply_icon_filter()`
> filtert sie linear mit Mipmaps. `icon_lemon.png` bleibt für Aufgabeninhalte
> und Generator-Standardwerte erhalten. Lizenz: eigene Zeichnung, MIT.
>
> **Hinweis Haus, Glühbirne, Lautsprecher (21.12.2026):** Die drei vom
> Projektauftraggeber gelieferten Zeichnungen wurden auf ihren
> Alphakanal-Inhalt zugeschnitten und per Lanczos auf 40×40 px (Haus,
> Glühbirne) bzw. 32×32 px (Lautsprecher) mit transparentem Rand und
> Mipmaps verkleinert. Sie ersetzen die bisherigen Pixelart-Icons
> `assets/ui/icon_home.png`, `icon_bulb.png` und `icon_speaker.png` unter
> demselben Pfad app-weit (Start/Zurück zum Start, Tipp-Buttons,
> Vorlesen-/Lautsprecher-Buttons in Lektionen, Code-Runner, Wimmelwelt,
> Meine Lektionen, Führerschein, Klasse/Profil). In den Mini-Spielen
> ersetzen die Zurück-Buttons im Mini-Spiele-Hub, in Fill Flight, Lemon Jump,
> Fill Catcher sowie in Fills Wimmelwelt und im Wimmel-Spiel den bisherigen
> „←“-Pfeil durch das gezeichnete Haus-Icon (`GameKit.add_home_icon()`,
> 40×40 px, zentriert, linear mit Mipmaps; Links-/Rechts-Steuerpfeile der
> Spiele bleiben). `FillTheme.apply_icon_filter()`
> filtert sie linear mit Mipmaps; die alten `.aseprite`-Quellen bleiben, die
> alten PNGs liegen unter `assets/ui/source/*_pixel_original.png`, die
> Original-Digitalisate unter `house_drawn_original.png`,
> `bulb_drawn_original.png`, `speaker_drawn_original.png` (nicht im Build).
> Lizenz: eigene Zeichnungen, MIT.
>
> **Hinweis Handzeichnungen 21.12.2026 (Icons, Home, Bildbibliothek,
> Führerschein, Flagge, Sticker):** Die vom Projektauftraggeber gelieferten
> Zeichnungen aus `assets/scan/scan0017` bis `scan0023` wurden auf ihren
> Alphakanal-Inhalt zugeschnitten, mit Lanczos skaliert und mit transparentem
> Rand sowie Mipmaps eingebaut. Die unbearbeiteten Originale liegen unter
> `assets/ui/source/*_drawn_original.png` (per `.gdignore` nicht im Build).
> Ersetzt und nach `assets/alt/` (gleicher relativer Pfad) verschoben wurden:
> - UI: `assets/ui/icon_play.png` ← `Play_schwarz` (32×32),
>   `icon_play_white.png` ← `Play_umriss` (32×32, Kontur weiß eingefärbt),
>   `icon_check.png` ← `Richtig_icon` (64×64), `icon_cross.png` ←
>   `Falsch_icon` (64×64), `icon_lock.png` ← `Schloss` (32×32),
>   `icon_wiederholen_gezeichnet.png` ← `Wiederholen_blau` (256×256),
>   `icon_herz_gezeichnet.png` ← `Herz_umgedreht` (96×136; im Credits-Screen „Über Fill & Lizenzen“ herzbogen-oben ausgerichtet).
> - Hauptmenü-Fächer-Icons (`assets/ui/home/icons/animated/`, je mit
>   29 px Rand und max. 512 px): `deutsch.png` ← `Buch_offen`;
>   `englisch.png` ← `Erde` + `Sprechblase_breit`; `mathe.png` ← `Abakus`;
>   `sach.png` ← `Lupe` + `Blatt` (der zusammengesetzte Sachkunde-Icon-Stand
>   wurde nachträglich um 180° gedreht); `medien.png` ← `Kamera_pink`;
>   `code_small.png` ← `Laptop` (Nachtrag 21.12.2026, Original
>   `assets/ui/source/laptop_drawn_original.png`). Damit sind alle sechs
>   Fächer-Icons handgezeichnet; die alten Wasserfarben-PNGs und ihre
>   Rohquellen liegen unter `assets/alt/ui/home/icons/animated/`. Außerdem
>   `assets/ui/home/ornament_leaf.png` ← `Blatt` (128×128).
> - Bildbibliothek (96×96 mit Mipmaps): `pictures/schule/buch.png` ←
>   `Buch_blau`; `pictures/dinge/uhr.png` ← `Uhr`; `pictures/dinge/schluessel.png`
>   ← `Schluessel`; `pictures/medien/handy.png` ← `Handy`;
>   `pictures/medien/radio.png` ← `Radio_gelb`. Die früheren Pixelart-PNGs
>   liegen unter `assets/alt/ui/pictures/`; die `.aseprite`-Quellen bleiben als
>   eigene Pixelart-Dokumentation im aktiven Baum.
> - Führerschein: `icons/bug.png` ← `Bug`; `icons/chat.png` ←
>   `Sprechblase_rund`; `icons/clock.png` ← `Uhr`; `icons/copyright.png` ←
>   `Copyright`; `icons/flag.png` ← `Fahne_stehend`; `icons/heart.png` ←
>   `Herz`; `icons/key.png` ← `Schluessel`; `icons/loop.png` ←
>   `Wiederholen_blau`; `icons/magnifier.png` ← `Lupe` (um 180° gedreht,
>   Linse oben links); `badges/check.png` ←
>   `Richtig_icon`; `badges/lock.png` ← `Schloss`; `decor/leaf_sprig.png` ←
>   drei gedrehte `Blatt`-Kopien (um 90° nach links gedreht und unter den
>   Modul-Knoten platziert). `decor/flag_finish.png` kombiniert
>   `Fahne_schraeg` (rotierte Fahne) mit `Wiese` (Grasplatte) als 150×150-
>   Prüfungsflagge; alle alten Dateien liegen unter `assets/alt/ui/fuehrerschein/`.
>   `tools/generate_fuehrerschein_icons.py` erzeugt diese handgezeichneten
>   Icons/Badges nicht mehr neu.
> - Sticker: `tools/generate_sticker_assets.py` nutzt für alle Mathe-Sticker
>   `Mathe_Trophaee`, für `set_medien_k*` überwiegend `Kamera_Trophaee` und
>   für `mastery_medien` `radio_Trophaee` allein. Der Medien-Fach-Sticker
>   `set_medien_k1` enthält die rechteckige Sprechblase allein
>   (`scan0023/Sprechblase.png`, Original
>   `assets/ui/source/sprechblase_medien_drawn_original.png`); die übrigen
>   Fach-Sticker verwenden die neuen Home-Icons. Mit dem handgezeichneten
>   Laptop wurden auch `set_code_k*`, `mastery_code` und `code_stars_k1..k4`
>   neu komponiert; die veränderten alten Sticker-PNGs liegen unter
>   `assets/alt/ui/stickers/`.
> - `FillTheme.apply_icon_filter()` filtert die neuen Pfade linear mit
>   Mipmaps; die betroffenen `.import`-Dateien sind auf
>   `mipmaps/generate=true` gesetzt. Nicht verwendet bleibt die Zeichnung
>   `Flagge_Grossbritannien.png` im Scan-Ordner; `scan0023/Sprechblase.png`
>   ist jetzt ein eigener Medien-Fach-Sticker (`set_medien_k1.png`), während
>   `mastery_medien.png` nur das Radio zeigt.
>
> **Lizenz:** Alle in diesem Hinweis beschriebenen Handzeichnungen – die
> aktiven PNGs und die unbearbeiteten Originale unter
> `assets/ui/source/*_drawn_original.png` – sind eigene Zeichnungen des
> Projektauftraggebers und stehen unter **MIT**. Die neu komponierten
> Sticker (`set_*`, `mastery_*`, `code_stars_*`) sind wegen der
> Recraft-Rahmen und -Medaillen weiterhin **FAL-1.0-Mischkompositionen**;
> die darin verwendeten handgezeichneten Motive sind MIT-Bestandteile.
>
> **Hinweis Handzeichnungen Medien-Führerschein (22.12.2026):** Die vom
> Projektauftraggeber gelieferten Zeichnungen aus `assets/scan/scan0025`
> liegen unbearbeitet unter `assets/ui/source/` (per `.gdignore` nicht im
> Build) und ersetzen die bisherigen Vorlagen:
> - Modul-Icons (256×256 mit 24 px Rand, Mipmaps, linear gefiltert):
>   `Foto.png` → `source/foto_drawn_original.png` → `icons/photo.png`;
>   `Megafon.png` → `source/megafon_drawn_original.png` → `icons/megaphone.png`;
>   `Tablet.png` → `source/tablet_drawn_original.png` → `icons/media.png`;
>   `Schild.png` → `source/schild_drawn_original.png` → `icons/shield.png`.
>   Die alten Pillow-Icons liegen unter `assets/alt/ui/fuehrerschein/icons/`.
> - Knotenkreise (256×256 mit 3 px Rand, Mipmaps): `Führerschein_aktiv.png`
>   → `source/fuehrerschein_aktiv_drawn_original.png` → `node_exam.png`
>   (aktuelles Modul, violett); `Führerschein_Deaktiv.png` →
>   `source/fuehrerschein_deaktiv_drawn_original.png` → `node_current.png`
>   und `node_paper.png` (erledigte und gesperrte Module, gelb). Die früheren
>   Recraft-Knoten liegen unter `assets/alt/ui/fuehrerschein/node_*.png`.
>   Beide Führerscheine nutzen die gemeinsamen Knotenkreise.
> - Nummernschild: `NummernschildFührerschein.png` →
>   `source/nummernschild_fuehrerschein_drawn_original.png` →
>   `decor/nummernschild.png` (286×140 mit 3 px Rand); dient als Hintergrund
>   des kleinen Nummernschilds am aktuellen Modul-Knoten
>   (`FuehrerscheinNode.gd`, Ziffer weiß mit dunkler Kontur). Das
>   Programm-Badge oben rechts bleibt die bisherige weiße Pille.
> Alle aktiven PNGs nutzen Mipmaps und linearen Filter;
> `tools/generate_fuehrerschein_icons.py` überspringt die neuen
> Handzeichnungen. Lizenz: eigene Zeichnungen des Projektauftraggebers, MIT.
>
> **Hinweis Roboter-Sticker (22.12.2026):** Die vom Projektauftraggeber
> gelieferte Zeichnung eines kleinen Roboters
> (`assets/scan/scan0024/Kleiner roboter.png`, transparentes PNG, 568×744 px)
> liegt unbearbeitet als `assets/ui/source/roboter_drawn_original.png` (per
> `.gdignore` nicht im Build). `tools/generate_sticker_assets.py` schneidet sie
> auf den Alphakanal-Inhalt zu, skaliert sie mit Lanczos auf 190 px Höhe und
> komponiert sie allein in den Code-Fach-Sticker `set_code_k1.png`
> (Programmieren · Klasse 1, 256×256 px). Die übrigen Code-Sticker
> (`set_code_k0`, `set_code_k2` bis `set_code_k4`, `mastery_code`,
> `code_stars_k1` bis `code_stars_k4`) nutzen einen Laptop (seit 22.12.2026
> die Zeichnung von Dante Filippello, siehe nächster Hinweis). Lizenz:
> eigene Zeichnung, MIT; die Sticker-Komposition bleibt wegen Rahmen und
> Medaille eine FAL-1.0-Mischkomposition.
>
> **Hinweis Sticker-Motive von Dante Filippello (22.12.2026):** Die vier vom
> Projektauftraggeber gelieferten Handzeichnungen von **Dante Filippello**
> liegen unbearbeitet unter `assets/ui/source/` (per `.gdignore` nicht im
> Build) und wurden mit `tools/generate_sticker_assets.py` auf den
> Alphakanal-Inhalt zugeschnitten, mit Lanczos auf maximal 190 px skaliert
> und in die Sammel-Sticker komponiert:
> - `assets/scan/scan0005/laptopSticker.png` →
>   `assets/ui/source/laptop_sticker_drawn_original.png`: blauer Laptop mit
>   gelber Tastatur; ersetzt das Home-Code-Icon in `set_code_k0`,
>   `set_code_k2` bis `set_code_k4`, `mastery_code` und `code_stars_k1` bis
>   `code_stars_k4` (in `set_code_k1` bleibt der Roboter).
> - `assets/scan/scan0005/boxSticker.png` →
>   `assets/ui/source/box_sticker_drawn_original.png`: Lautsprecherbox in
>   `set_medien_k0` (`set_medien_k1` behält die Sprechblase, `k2` bis `k4`
>   die Kamera, `mastery_medien` das Radio).
> - `assets/scan/scan0005/sonneSticker.png` →
>   `assets/ui/source/sonne_sticker_drawn_original.png`: Sonne im
>   Sachunterricht-Sticker `set_sach_k1` (Wetter).
> - `assets/scan/scan0005/tippi.png` →
>   `assets/ui/source/tippi_drawn_original.png`: Tipi im
>   Sachunterricht-Sticker `set_sach_k4` (Zeit & Geschichte).
>
> Lizenz: eigene Zeichnungen von **Dante Filippello**, Copyright (c) 2026
> Dante Filippello, **MIT**. Die damit komponierten Sticker bleiben wegen der
> Recraft-Rahmen und -Medaillen FAL-1.0-Mischkompositionen; die
> handgezeichneten Motive darin sind MIT-Bestandteile.
>
> **Hinweis Tennisball (19.12.2026):** Der vom Projektauftraggeber zusätzlich
> gelieferte handgezeichnete Tennisball (transparentes PNG, 233×249 px)
> wurde auf den Alphakanal-Inhalt zugeschnitten, auf 82×88 px verkleinert und
> mittig auf 96×96 px mit transparentem Rand platziert. Er ersetzt
> `assets/ui/pictures/dinge/ball.png` (bisherige Pixelart) in der
> Bildbibliothek; Pfad und Eintrag in `data/picture_index.json` bleiben
> unverändert. Die Lektionsbilder filtern den Ball linear mit Mipmaps
> (`FillTheme.apply_icon_filter()` in Aufgaben-, Vorschau- und
> Prompt-Bild-Nodes). Original und altes Pixelart-Bild liegen unter
> `assets/ui/source/` (per `.gdignore` nicht im Build). Lizenz: eigene
> Zeichnung, MIT.
>
> **Hinweis Stern (19.12.2026):** Die handgezeichnete Stern-Zeichnung wurde
> vom Projektauftraggeber als transparentes PNG geliefert (Original 624×518 px
> unter `assets/ui/source/stern_drawn_original.png`, per `.gdignore` nicht im
> Build). Aufbereitung: Zuschnitt auf den Alphakanal-Inhalt (584×472), auf
> 116×94 px verkleinert, zentriert auf 128×128 px mit transparentem Rand.
> Sie ersetzt als `assets/ui/icon_stern_gezeichnet.png` den bisherigen
> Pixelart-Stern am Sticker-Button im Hauptmenü (`HomeView.gd`) und in der
> Altansicht `MainMenu.gd`; der Stern in der Bildbibliothek
> (`assets/ui/pictures/dinge/stern.png`) bleibt unverändert. Filter: linear
> mit Mipmaps über `FillTheme.apply_icon_filter()`. Lizenz: eigene Zeichnung,
> MIT.
>
> **Hinweis Gamepad und Schloss (19.12.2026):** Die beiden weiteren
> handgezeichneten Hauptmenü-Icons wurden vom Projektauftraggeber als
> transparente PNGs geliefert (Originale `assets/ui/source/gamepad_drawn_original.png`
> mit 491×372 px und `lock_drawn_original.png` mit 194×300 px, per
> `.gdignore` nicht im Build). Aufbereitung: Zuschnitt auf den
> Alphakanal-Inhalt, auf 116×88 px (Gamepad) bzw. 74×116 px (Schloss)
> verkleinert und zentriert auf 128×128 px mit transparentem Rand. Sie
> ersetzen als `assets/ui/icon_gamepad_gezeichnet.png` und
> `assets/ui/icon_lock_gezeichnet.png` im Hauptmenü (`HomeView.gd`) den
> Spielplatz-Button und das Schloss am Eltern-Button (Icon-Höhe dort auf
> 18 px Breite begrenzt) sowie in der Altansicht `MainMenu.gd`. Filter:
> linear mit Mipmaps über `FillTheme.apply_icon_filter()`. Lizenz: eigene
> Zeichnungen, MIT.
>
> **Hinweis Fill-Flight-Sprites (18.12.2026):** Die vom Projektauftraggeber
> gelieferten Zeichnungen – Röhren-Schaft, Röhren-Kappe, Biene, pinker
> Heißluftballon, weiße Wolke und Wolke mit blauen Akzenten – wurden auf
> ihren Alphakanal-Inhalt zugeschnitten, mit 4 px Rand versehen, per Lanczos
> auf die Laufzeitgrößen verkleinert und mit Mipmaps importiert (Originale
> unter `assets/ui/minigames/sprites/source/`, per `.gdignore` nicht im
> Build). Eingebaut in Fill Flight: Röhren statt Code-Rechtecke, Biene als
> neuer Gegner (Berührung = Game Over, spawnt zwischen Röhren), Ballon in
> `FlightDecor`, zwei driftende Wolken in der `Clouds`-Ebene. Lizenz: eigene
> Zeichnungen, MIT; Details `assets/ui/minigames/sprites/README.md`.
>
> **Hinweis Lemon-Jump-Sprites (19.12.2026):** Die vom Projektauftraggeber
> gelieferten Zeichnungen (Grasplattform, weiße Wolke als bewegliche
> Plattform, angerissene Grasplattform für die zerbrechende Plattform,
> gebogene rosa Federplattform, gelber Stern, Bonuszitrone, Schmetterling)
> wurden auf ihren Alphakanal-Inhalt zugeschnitten, mit 4 px Rand bzw.
> einheitlicher Herz-Leinwand versehen, per Lanczos auf die Laufzeitgrößen
> verkleinert und mit Mipmaps importiert (Originale unter
> `assets/ui/minigames/sprites/source/`, per `.gdignore` nicht im Build).
> Eingebaut in Lemon Jump: vier Plattformtypen als Texturen, Stern- und
> Bonuszitronen-Pickups (+2/+4) sowie der flatternde Schmetterling
> (`ButterflyDecor.gd`, `Background/Butterflies`). Dieselbe gezeichnete
> Zitrone (`pickup_lemon.png`) wird auch in Fill Flight als große
> Bonuszitrone verwendet (ca. 27 × 52 px statt des bisherigen ca. 10-px-Icons,
> Trefferbox 38 × 56 px). Die Wolke ist
> ausschließlich die begehbare bewegliche Plattform; auf Wunsch des
> Auftraggebers gibt es keine wolkenförmige Hintergrund-Deko, damit keine
> sichtbare Wolke wie eine Plattform wirkt, die man nicht betreten kann. Die
> gerade rosa Plattform ist als Laufzeitfassung
> `assets/ui/minigames/sprites/platform_extra_pink.png` (512×62, Mipmaps)
> eingebaut und bildet den Ruhezustand des Trampolins; die gebogene
> `platform_spring.png` erscheint beim Aufprall und um 180° gedreht beim
> Rückschwung. Das Original liegt unter
> `source/platform_extra_pink_original.png` (nicht im Build).
> Lizenz: eigene Zeichnungen, MIT; Details
> `assets/ui/minigames/sprites/README.md`.
>
> **Hinweis Fill-Catcher-Sprites (19.12.2026):** Die handgezeichnete Bombe
> wurde zunächst als `bomb.png` für Lemon Jump aufbereitet und nach
> Korrektur des Auftraggebers zu **Fill Catcher** verschoben
> (`item_obstacle.png`, 128×176 px mit Mipmaps). Dort ersetzt sie in
> `FallingItem.gd` das im Code gezeichnete rote Stachel-Hindernis (Fangen
> kostet weiterhin ein Leben). Ebenso neu in Fill Catcher: die goldene
> Spezialzitrone mit Krone (`item_golden.png`, 128×161 px; ersetzt die
> Code-Zeichnung, +5 Punkte und +1 Leben) sowie das volle und leere Herz
> (`heart_full.png`/`heart_empty.png`, 96×88 px; ersetzen die Code-Herzen in
> `HeartArt.gd`). Originale: `source/item_obstacle_original.png` (437×600),
> `source/item_golden_original.png` (350×446),
> `source/heart_full_original.png` (341×312),
> `source/heart_empty_original.png` (345×319), alle nicht im Build. Lizenz:
> eigene Zeichnungen, MIT; Details `assets/ui/minigames/sprites/README.md`.
>
> **Hinweis Fill-Catcher-Items (23.12.2026):** Drei weitere gelieferte
> Handzeichnungen sind in Fill Catcher eingebaut. Die Zitrone
> (`assets/scan/scan0005/zitrone.png` = `zitrone.png`, 185×343 px) und der
> Stern (`assets/ui/source/stern_drawn_original.png` = `01_motiv.png`,
> 624×518 px) liegen zusätzlich als `source/item_lemon_original.png` bzw.
> `source/item_star_original.png` (nicht im Build) und ersetzen als
> `item_lemon.png` (96×185 px) und `item_star.png` (128×128 px, Mipmaps) die
> Code-Zeichnungen in `FallingItem.gd` (Punkte unverändert: +1/+2). Die neue
> seltene Uhr (`assets/scan/scan0008/uhrDante.png`, 591×779 px, Original
> `source/item_clock_rare_original.png`) ist als `item_clock_rare.png`
> (128×166 px, Mipmaps) eingebaut: `FallingItem.Kind.RARE_CLOCK` fällt mit
> 3 % der Spawns nach 5 s und gibt +10 Sekunden Extrazeit und +1 Punkt. Die
> bisherige Zeituhr `item_clock.png` bleibt als `Kind.CLOCK` (12 % nach
> 1,5 s), gibt jetzt aber nur noch +2 Sekunden Extrazeit. Beide Uhren spielen
> `mg_time.ogg`; Tests in `test_minigame_animations`. Lizenz: eigene
> Zeichnungen, MIT; Details `assets/ui/minigames/sprites/README.md`.
>
> **Hinweis Fill-Catcher-Zeituhr (21.12.2026):** Die vom
> Projektauftraggeber gelieferte handgezeichnete Uhr (dieselbe Zeichnung wie
> das Bildbibliotheks-Motiv „Uhr“; Original `assets/scan/scan0019/Uhr.png`
> bzw. `assets/ui/source/uhr_drawn_original.png`, 299×289 px, zusätzlich als
> `assets/ui/minigames/sprites/source/item_clock_original.png` archiviert,
> nicht im Build) wurde auf den Alphakanal-Inhalt (293×283 px) zugeschnitten,
> per Lanczos auf 120×116 px verkleinert und mittig mit transparentem Rand
> auf 128×128 px platziert. Als `assets/ui/minigames/sprites/item_clock.png`
> (Mipmaps) fällt sie in Fill Catcher als neues Item `FallingItem.Kind.CLOCK`
> (12 % der Spawns nach 1,5 s) und gibt beim Fangen +5 Sekunden Extrazeit
> (der Zeitbalken wächst mit), +1 Punkt und den neuen Sound `mg_time.ogg`.
> Lizenz: eigene Zeichnung, MIT; Details
> `assets/ui/minigames/sprites/README.md`.
>
> **Hinweis Mini-Game-Cover (11.12.2026):** Die drei Hub-Cover wurden mit
> Recraft `image_edit` (`nano_banana_2p1`) aus der jeweiligen Fill-Pose und
> Bühne als textlose 16:9-Cover erzeugt (3 × 7 = 21 Credits) und mit
> Pillow auf 600×338 gebracht. Der erste Lemon-Jump-Entwurf hatte einen
> zweiten Mund; zwei Korrekturversuche (14 + 1 + 14 = 29 Credits) und eine
> Gesichtsprüfung führten zum finalen Cover mit genau einem Mund. Gesamte
> Mini-Game-Art: 96 Credits. Originale: `assets/ui/minigames/source/`
> (per `.gdignore`/Exportfilter nicht im Build).
>
> **Hinweis Pinguin (29.11.2026):** `assets/ui/animals/pinguin.png` wurde in
> Aseprite neu gezeichnet (10-Farben-Palette, `.aseprite`-Quelle daneben). Als
> Vorlage diente ein PixelLab-Entwurf; dieser ist nicht Bestandteil der
> Auslieferung.
>
> **Hinweis Fächer-Icons (29.11.2026):** Die sechs Kachelbilder unter
> `assets/alt/ui/subjects/` wurden in Aseprite neu gezeichnet (140×140 px,
> 70×70-Quellen, einheitliche Palette). `subject_base.aseprite` ist die leere
> Vorlage und wird nicht ausgeliefert.
>
> **Hinweis Fächer-Icons vereinheitlicht (20.12.2026):** App-weit werden jetzt
> die sechs animierten Wasserfarben-Fächer-Icons aus dem Hauptmenü
> (`assets/ui/home/icons/animated/{deutsch,englisch,mathe,code_small,sach,medien}.png`,
> FAL 1.0, siehe `LICENSES/ART-ASSETS.md` 2.2.1) mit Mipmaps importiert und
> linear gefiltert. Zentrale Quelle ist `FillTheme.SUBJECT_STYLES`
> (`illustration`) mit `subject_icon()`/`subject_illustration()`, verwendet in
> Klassenauswahl, Lektionskopf, Fachkacheln, „Weiter“-Karte, eigenen Lektionen,
> Sticker-Album (Sticker mit `tools/generate_sticker_assets.py` neu komponiert),
> Lernbericht und Führerschein. Die früheren Pixelart-Fächer-Icons unter
> `assets/ui/subjects/` und `assets/ui/icon_*.png` sind Altbestand, werden
> nicht mehr aktiv verwendet und liegen archiviert unter `assets/alt/ui/`.
>
> **Hinweis place_parts (29.11.2026):** Die Boards und die übrigen
> Puzzle-Teile unter `assets/ui/place/` sind eigene, mit
> `tools/generate_place_assets.py` aus geometrischen Formen erzeugte
> Illustrationen. Es wurden keine externen Bilder, Vorlagen oder
> KI-Bildgeneratoren verwendet. Das Skript ist die reproduzierbare Quelle;
> die PNGs werden bei Bedarf neu erzeugt. Ausnahmen sind die seit 22.12.2026
> handgezeichneten Schneemann- und Organe-Teile (siehe die beiden nächsten
> Hinweise).
>
> **Hinweis Schneemann-Puzzle (22.12.2026):** Die sieben vom
> Projektauftraggeber gelieferten Handzeichnungen ersetzen die bisherigen
> Pillow-Teile des Schneemann-Puzzles unter `assets/ui/place/snowman/`
> (Board `board_snowman.png` bleibt unverändert):
> - `head.png` (168×168 px) ← `schneemannKopf.png` (866×860, Kopf mit Gesicht)
> - `hat.png` (192×104 px) ← `schneemannKopf_2.png` (649×506, Hut mit rotem Band)
> - `nose.png` (84×201 px, 88° im Uhrzeigersinn gedreht: dickes Ende oben, Spitze nach unten)
>   ← `schneemannNase.png` (618×256, Karotte mit Spitze rechts)
> - `ball_bottom.png` (320×300 px) ← `schneemannUntereKugel.png` (904×872, Kugel mit drei Knöpfen)
> - `ball_middle.png` (232×230 px) ← `schnemannMittlereKugel.png` (898×867, glatte Kugel)
> - `arms.png` (560×160 px) ← Komposition aus `schneemannLinkerArm.png`
>   (851×545) und `schnemannRechterArm.png` (807×579); beide Arme sind wie
>   bisher ein gemeinsames Puzzle-Teil.
>
> Die transparenten Original-Digitalisate liegen unverändert unter
> `assets/ui/source/schneemann_kopf_drawn_original.png`,
> `schneemann_hut_drawn_original.png`, `schneemann_nase_drawn_original.png`,
> `schneemann_kugel_unten_drawn_original.png`,
> `schneemann_kugel_mitte_drawn_original.png`,
> `schneemann_arm_links_drawn_original.png` und
> `schneemann_arm_rechts_drawn_original.png` (per `.gdignore` nicht im Build).
> Die Laufzeitfassungen wurden auf den Alphakanal-Inhalt zugeschnitten, per
> Lanczos premultipliziert auf die bisherigen Zielgrößen verkleinert und
> transparent platziert (Alpha unter 8 auf 0). Die früheren generierten
> Schneemann-Teile liegen unter `assets/alt/ui/place/snowman/`;
> `tools/generate_place_assets.py` erzeugt nur noch das Schneemann-Board und
> überschreibt die handgezeichneten Teile nicht mehr. Lizenz: eigene
> Zeichnungen des Projektauftraggebers, **MIT**; Details
> `LICENSES/ART-ASSETS.md`.
>
> **Hinweis Organe-Puzzle (22.12.2026):** Vier vom Projektauftraggeber
> gelieferte Handzeichnungen ersetzen die bisherigen Pillow-Teile des
> Organe-Puzzles unter `assets/ui/place/organs/` (Board `board_organs.png`
> bleibt unverändert; der Darm `intestines.png` bleibt vorerst die frühere
> Pillow-Fassung, da für ihn keine Zeichnung geliefert wurde):
> - `brain.png` (104×100 px) ← `gehirn.png` (1217×1174, Gehirn mit Falten)
> - `heart.png` (72×91 px) ← `herz_puzzelspiel.png` (927×1173, Herz mit Gefäßen)
> - `lungs.png` (120×154 px) ← `lunge.png` (1220×1568, Lunge mit Luftröhre)
> - `stomach.png` (104×63 px) ← `magen.png` (821×496, weißer Magen mit Falten)
>
> Die transparenten Original-Digitalisate (bereits freigestellt, Papierraster
> nur noch innerhalb der Zeichnung sichtbar) liegen unverändert unter
> `assets/ui/source/organ_gehirn_drawn_original.png`,
> `organ_herz_drawn_original.png`, `organ_lunge_drawn_original.png` und
> `organ_magen_drawn_original.png` (per `.gdignore` nicht im Build). Die
> Laufzeitfassungen wurden auf den Alphakanal-Inhalt zugeschnitten, per
> Lanczos premultipliziert auf die Slot-Größen verkleinert, mit 2 px Rand
> transparent platziert (Alpha unter 8 auf 0) und mit Mipmaps importiert. Die
> Slot-Rechtecke in `data/lessons/sachunterricht_k2.json` und
> `tools/author_place_sections.py` wurden an die neuen Seitenverhältnisse
> angepasst (überschneidungsfreie Felder im Körperschatten, von oben nach
> unten: Gehirn im Kopf, Lunge in der Brust, Herz mittig unter der Lunge,
> Magen rechts darunter, Darm ganz unten). Die
> früheren generierten Organe-Teile liegen unter
> `assets/alt/ui/place/organs/`; `tools/generate_place_assets.py` erzeugt für
> die Organe nur noch `intestines.png` und überschreibt die handgezeichneten
> Teile nicht mehr. Lizenz: eigene Zeichnungen des Projektauftraggebers,
> **MIT**; Details `LICENSES/ART-ASSETS.md`.
>
> **Hinweis Limonaden-Garten (05.12.2026):** Der Limonadenstand wurde vom
> Projektauftraggeber als Aquarell-Illustration geliefert (1024×1024 PNG mit
> Transparenz). Für das Spiel wird sie als `assets/ui/home/limonadenstand.png`
> verwendet. Die ältere Pixelart-Fassung bleibt unter
> `pixelart/limonadenstand/` als Alternative erhalten. Hintergrund, Vordergrund,
> sechs Orts-Icons, Stempel, Siegel und Zertifikatspapier sind Platzhalter und
> werden mit `tools/generate_home_assets.py` deterministisch aus geometrischen
> Formen und der Fill-Palette erzeugt. Sie sind ausdrücklich zum späteren
> Austausch gegen gelieferte Profi-Assets gedacht.
>
> **Hinweis Home-Bühne (05.12.2026):** Die aktive ruhige Bühne
> `assets/alt/ui/home/home_bg_garden.webp` wurde mit dem eigenen Recraft-Stil
> `Fill Watercolor Storybook` neu generiert (Modell `recraftv4_1_raster`,
> 4 Credits), per `crisp_upscale` vergrößert (1 Credit) und auf 2560×1440
> gebracht. Sie enthält bewusst keinen Stand, Fill, keine Schilder und keine
> UI. Der Holzschild-Rahmen wurde ebenfalls mit diesem Stil generiert und per
> `remove_background` freigestellt (4 + 1 Credits).
>
> Die ältere belebte Karte `assets/alt/ui/home/garden_bg_watercolor.webp` ist aus
> der gelieferten Orientierungskarte per `image_edit` (Modell
> `nano_banana_pro`, 40 Credits) entstanden und bleibt als Alternativ-Kandidat.
> Beide Karten sind KI-Assets, keine handgemalten finalen Fassungen.
>
> **Hinweis Home-Bühnen-Variante (06.12.2026):** Der Kandidat
> `assets/alt/ui/home/candidates/home_bg_garden_signs_blank.webp` wurde mit
> Recraft `image_edit` (`nano_banana_pro`, 20 Credits) aus der aktiven
> Home-Bühne erzeugt. Er zeigt sechs leere, direkt in die Illustration gemalte
> Schilder ohne Text, Icons, Stand, Fill oder UI. Der Kandidat ist **nicht**
> in `HomeView` referenziert und ersetzt die aktive Bühne nicht.
>
> Die Variante
> `assets/alt/ui/home/candidates/home_bg_garden_signs_blank_with_cta.webp` ist
> eine eigene Komposition aus diesem Kandidaten, dem neuen leeren
> Fallen-Log-Schild `sach_fallen_log_sign_blank.png` und der vorhandenen
> leeren CTA-Requisite `world/cta_weiter.png`: exakt sechs Fächer-Schilder im
> Halbkreis plus genau ein leeres Weiter-Schild unten mittig. Das
> Sachunterricht-Schild ist dort ein umgefallener, bemooster Baumstamm mit
> leerer Schildfläche, der auf dem Boden liegt. Das Log-Schild wurde mit
> Recraft im Fill-Stil generiert (2 Entwürfe, 4 Credits) und per
> `remove_background` freigestellt (1 Credit). CTA und Log sind dort
> Mockups, damit Anzahl und Position stimmen; die finale Fassung müsste noch
> einmal malerisch in die Bühne eingebettet werden. Auch diese Variante ist
> **nicht** in `HomeView` eingebunden.
>
> **Hinweis Store-Grafiken (19.12.2026):** Feature-Grafik und itch-Cover
> bewerben jetzt **Fills Wimmelwelt** und werden mit
> `tools/generate_store_graphics.py` aus der Wasserfarben-Szene „Am Hafen“
> (`assets/wimmel/scenes/hafen.webp`, Recraft/FAL) plus Noto Sans auf exakt
> 1024×500 bzw. 630×500 komponiert. Die früheren Garten-Bühnen
> `store/source/feature_bg_watercolor.webp` und
> `store/source/itch_cover_bg_watercolor.webp` (Recraft, 8 Credits inkl.
> verworfener Varianten) bleiben als Reserve erhalten.
>
> **Hinweis Home-Weltbuttons (05.12.2026):** Die sechs Fächer-Requisiten und
> der CTA-Rahmen wurden mit dem Stil `Fill Watercolor Storybook`
> (`recraftv4_1_raster`) erzeugt, per Flood-Fill bzw. `remove_background`
> freigestellt und als einzelne Assets unter `assets/ui/home/world/` abgelegt.
> Die leeren Schildflächen sind bewusst nicht mit Text gebacken. Das
> ausgewählte Hauptmenü-Bild `home_bg_garden_mainmenu.webp` enthält die sechs
> leeren Schilder; die Schrift wird als **dunkle Tinte auf der cremefarbenen
> Schildfläche** in `HomeSignOverlay` darübergelegt. Die Fachfarbe erscheint
> nur als gemalter Icon-Kreis und als schmaler Fortschrittsbalken. Die Icons
> unter `assets/ui/home/icons/` sind eigene,
> wiederverwendbare Pillow-Zeichnungen. Für die Einbettung wurden der lange
> Mathe-Pfosten, weiche Schatten, ein Nagel am Deutsch-Seil und
> Vordergrund-Zitronen/-Blumen aus den vorhandenen Assets bzw. der Bühne
> abgeleitet (`tools/generate_home_world_layers.py`). Die Wasserfarben-Platten
> unter `world/plate_*.png` bleiben als Alternative für andere Screens. Die
> KI-Requisiten stehen unter der Fill Art License 1.0; eine spätere
> handgemalte Fassung ist möglich, aber nicht Voraussetzung für die
> Veröffentlichung. Der alte Holzschild-Rahmen (`sign_frame_wood.png`) bleibt als modulares
> Asset für andere Screens erhalten, wird auf dem Home-Screen aber nicht mehr
> verwendet.
>
> **Hinweis aktive Hauptmenü-Bühne (06.12.2026):** Die aktive Hauptmenü-Bühne
> `assets/ui/home/home_bg_garden_mainmenu_baked.webp` ist eine eigene
> Komposition aus dem **vom Nutzer ausgewählten** Recraft-Bild
> `home_bg_garden_mainmenu.webp`, dem gelieferten Stand, der Fill-Pose und dem
> leeren Weiter-Schild (`tools/generate_home_mainmenu_stage.py`). Es wurde
> **keine neue KI-Generierung** für die Komposition verwendet. Das
> ausgewählte Bild enthält exakt sechs leere Fächer-Schilder; im aktiven
> Hauptmenü sind das Deutsch (hängend), Code (kleineres oberes Wandbrett),
> Englisch (größeres unteres Wandbrett), Medien (Blumenschild), Sachunterricht
> (Stumpf-Schild) und Mathe (Kranz). Das Weiter-Schild ist zusätzlich unten
> mittig komponiert. Text, Icons, Fortschritt, Fokus-Glow und Klickflächen
> kommen aus `HomeSignOverlay`/`HomeView`. Stand und Fill sind statisch im
> Bild; Fill hat nur noch eine unsichtbare Klickfläche für die
> Vorlese-Funktion. Die HUD-Leiste bleibt dynamisch. Die frühere Baked Stage
> `home_bg_garden_baked.webp` und der Fallen-Log-Kandidat sind nicht mehr
> aktiv; `HomeWorldButton` bleibt für andere Screens erhalten.
>
> **Hinweis Handgezeichnete Fill-Posen (22.12.2026):** Die vom
> Projektauftraggeber gelieferten drei Handzeichnungen (`filljubel.png`,
> `fillStandard.png`, `fillVonHinten.png`) ersetzen die bisherigen
> Recraft-Fassungen an denselben Pfaden: `fill_cheer.png` (Jubel-Pose mit
> Funkeln), `fill_idle.png` (Standard-/Idle-Pose) und `fill_back.png`
> (Rückansicht), jeweils auch unter `hd/` (256×256 und 512×512 px RGBA mit
> Mipmaps). Die Zeichnungen wurden auf weißem Papier freigestellt
> (Flood-Fill vom Bildrand, Außenkante entrauscht/entweißt, bei der
> Jubel-Pose schwarzer Scan-Rand rechts entfernt), per Lanczos auf die
> Laufzeitgrößen verkleinert und auf derselben Grundlinie registriert
> (unterer Rand 8 px bei 256 px, 19 px bei 512 px). Die transparenten
> Vollauflösungen liegen unter `assets/mascot/source/fill_cheer_drawn_original.png`
> (1524×2000), `fill_idle_drawn_original.png` (1415×1996) und
> `fill_back_drawn_original.png` (1322×1998), alle nicht im Build. Für die
> aktive Hauptmenü-Bühne wird die handgezeichnete Standard-Pose
> (`fillStandard`, `fill_idle`) als `assets/ui/home/fill_standard_drawn.png`
> (513×640 px, 6 px Rand) verwendet; die frühere Recraft-Cheer-Pose
> `assets/ui/home/fill_cheer_watercolor.png` liegt unter
> `assets/alt/ui/home/fill_cheer_watercolor.png`.
> `tools/generate_home_mainmenu_stage.py` und
> `tools/generate_home_painted_bleed.py` haben daraus
> `assets/ui/home/home_bg_garden_mainmenu_baked.webp` und
> `home_bg_garden_mainmenu_bleed.webp` neu erzeugt (weiterhin FAL-Komposition
> wegen des Recraft-Gartenbilds bzw. -Randbilds). Die früheren
> Recraft-Fassungen samt `.aseprite`-/`.json`-Quellen der drei ersetzten
> Posen sowie die alten Home-Dateien liegen gespiegelt unter
> `assets/alt/mascot/` bzw. `assets/alt/ui/home/` (weiterhin FAL; historische
> Credits: sieben Posen mit `nano_banana_pro` je 20 + 1 Credit Freisteller,
> Rückansicht 7 + 1 Credits `nano_banana_3`). Eingesetzt werden die neuen
> Posen in FillCode (`fill_idle`, `fill_back`, `fill_cheer`), in
> Erfolgs-/Ergebnis-Overlays und Ergebnisberichten (`fill_cheer`), im
> Lernreport (`fill_idle`) sowie auf der Hauptmenü-Bühne (`fill_idle` /
> `fill_standard_drawn.png`).
> Lizenz aller neuen Zeichnungen und ihrer Originale: **MIT**; die übrigen
> Wasserfarben-Posen (`fill_wave`, `fill_sad`, `fill_thinking`,
> `fill_sign`, `fill_point`) und Mini-Game-Posen bleiben bis zum Ersatz
> unter FAL 1.0. Details: `assets/mascot/README.md`.
>
> **Hinweis Fill-Posen (06.12.2026):** Die aktuelle Wasserfarben-Serie
> (`fill_idle`, `fill_wave`, `fill_cheer`, `fill_thinking`, `fill_sad`,
> `fill_sign`, `fill_point`) wurde mit Recraft `image_edit`
> (`nano_banana_pro`, je 20 Credits) aus der gelieferten Wasserfarben-Referenz
> erzeugt und mit `remove_background` (je 1 Credit) freigestellt; insgesamt
> 147 Credits. Die Posen liegen als 256-px- und 512-px-PNG unter
> `assets/mascot/` bzw. `assets/mascot/hd/` auf einer gemeinsamen
> 2048er-Leinwand registriert; Alpha-Werte unter 8 wurden entfernt. Die
> Home-Pose `assets/ui/home/fill_cheer_watercolor.png` (513×640) und die
> Zeige-Pose `assets/alt/ui/home/candidates/fill_point_watercolor.png` (398×512)
> sind eng zugeschnitten. Die drei Mini-Spiel-Vorschaubilder wurden aus den
> aktuellen Spielszenen neu aufgenommen. Die `.aseprite`-Dateien unter
> `assets/mascot/` sind die Arbeitsquellen der aktuellen Wasserfarben-Serie
> und stehen wie die PNGs unter der Fill Art License 1.0; die früheren
> Pixelart-Posen sind nur noch in der Git-Historie erhalten. Seit 22.12.2026
> sind `fill_cheer`, `fill_idle`, `fill_back` samt HD-Fassungen und die
> Home-Cheer-Pose durch eigene Handzeichnungen unter MIT ersetzt (siehe
> Hinweis 22.12.2026 oben); die alten Dateien liegen unter `assets/alt/`.
>
> **Hinweis Recraft-Test (05.12.2026, aktualisiert 07.12.2026):**
> `assets/ui/fuehrerschein/certificate_bg_recraft.png` war der erste
> Recraft-Testrahmen. Seit der Führerschein-Reise sind
> `certificate_bg_medien.webp` und `certificate_bg_code.webp` die aktiven
> Zertifikatspapiere; der Testrahmen bleibt nur als Fallback erhalten. Der
> vollständige Asset-Plan und die Formatentscheidung stehen in
> `docs/ASSET_PRODUCTION_PLAN.md`.
>
> **Hinweis Essen-Bibliothek (01.12.2026):** 16 neue Obst- und Gemüsemotive
> unter `assets/ui/pictures/essen/` – Kirsche, Pfirsich, Zitrone, Paprika,
> Aubergine, Ananas, Kiwi, Mais, Gurke, Brokkoli, Zwiebel, Kürbis,
> Radieschen, Himbeere, Heidelbeere und Pflaume. Alle Motive sind eigene,
> mit `tools/generate_essen_assets.py` deterministisch aus geometrischen
> Formen und der gemeinsamen Fill-Palette gezeichnete Pixelart (96×96 px,
> transparenter Hintergrund). Zu jedem PNG liegt eine `.aseprite`-Quelle mit
> eigener Palette. Es wurden keine externen Bilder, Vorlagen oder
> KI-Bildgeneratoren verwendet.

> **Hinweis Führerschein-Reise (07.12.2026):** Der Führerschein ist jetzt eine
> ruhige Wasserfarben-Reise mit geschwungenem Pfad, Modul-Knoten,
> Prüfungs-Flagge und grau/buntem Zertifikat-Emblem. Die neuen Hintergründe
> `bg_journey_medien.webp` und `bg_journey_code.webp` (2560×1440) basieren auf
> Pflanzen-Bühnen, die mit Recraft `generate_image` im Stil
> `Fill Watercolor Storybook` erzeugt und per `crisp_upscale` vergrößert
> wurden (je 2 + 1 Credits). Die Quellen unter
> `assets/ui/fuehrerschein/source/bg_journey_*_plants.webp` enthalten nur
> Pflanzen in den Ecken. Der Weg wurde anschließend mit Recraft `image_edit`
> (`nano_banana_pro`, je 20 Credits) als breites, warm gelbes Aquarellband mit
> weißen Strichen und kleinem Grasfleck am Start direkt in die Bühnen gemalt;
> eine gelbe Guide-Linie diente nur als Positionsvorlage. Die Knotenkurve wird
> mit `tools/extract_fuehrerschein_paths.py` aus den weißen Strichen gelesen
> und in `data/fuehrerschein_paths.json` gespeichert. Die farbigen
> Zertifikat-Embleme
> `emblem_medien.png` und `emblem_code.png` sind Recraft-Entwürfe (je 2 Credits)
> mit `remove_background` (je 1 Credit); die grauen Varianten sind
> desaturierte Pillow-Ableitungen. Die gelbe Knotenbasis stammt ebenfalls aus
> Recraft; Papier-, Violett- und Prüfungs-Basis wurden mit Pillow daraus
> abgeleitet. Mehrere frühere Bühnen-Entwürfe (u. a.
> `background_medien.webp`/`background_code.webp`) sind nicht aktiv; die
> finalen, flacheren Bühnen wurden nach dem Bildvergleich neu erzeugt.
> Der CTA-Button stammt aus der ersten Iteration und wird aktuell nicht
> verwendet; das einfache Play-Icon ist ein eigenes UI-Asset und ebenfalls
> nicht aktiv. Die Zertifikatspapiere
> `certificate_bg_medien.webp` und `certificate_bg_code.webp` sind Recraft-
> Assets (3 Entwürfe à 2 Credits). Am 09.12.2026 wurden ihre oberen Bänder
> verkleinert: Die Originalbänder wurden per `remove_background` freigestellt,
> die alten Bänder per `erase_region` aus den Papieren entfernt und die
> verkleinerten Bänder wieder eingesetzt (2× `remove_background`, 2×
> `erase_region`, je 1 Credit). Das neue Zertifikatssiegel
> `certificate_seal.png` stammt aus `generate_image` im Stil
> `Fill Watercolor Storybook` (4 Entwürfe, 8 Credits) und wurde mit
> `remove_background` (1 Credit) freigestellt. Die 22 Modul-Icons, Haken/Schloss-Badges
> und das grüne Blattwerk unter den Knoten sind eigene, deterministische
> Pillow-Zeichnungen aus `tools/generate_fuehrerschein_icons.py`; die
> Prüfungsflagge ist ein Recraft-Asset. Der Weg ist von Recraft in die Bühnen
> gemalt; die Knoten folgen der extrahierten Kurve aus `paths.json`. Keine
> Texte, Buttons oder Requisiten sind in die Hintergründe gebacken.
>
> **Hinweis Bildschirmgrößen (10.12.2026):** Für 16:10-, 4:3- und
> 20:9-Bildschirme wurden aus den 16:9-Bühnen übergroße
> `*_bleed.webp`-Hintergründe (3456×1944) erzeugt. Der zentrale
> 2560×1440-Sicherheitsbereich bleibt unverändert; der Rand besteht aus
> gespiegelten, weichgezeichneten Bildkanten und wird deterministisch mit
> `tools/generate_screen_bleed.py` erzeugt. Das betrifft
> `home_bg_garden_mainmenu_bleed.webp`, `bg_journey_medien_bleed.webp`,
> `bg_journey_code_bleed.webp` und `lesson_room_bleed.webp`. Keine neue
> KI-Generierung.
>
> **Hinweis „Meine Lektionen“ (10.12.2026):** Der Lernraum
> `assets/ui/lessons/lesson_room.webp` wurde mit Recraft `generate_image` im
> Stil `Fill Watercolor Storybook` erzeugt (zwei Entwürfe, 4 Credits); der
> erste Entwurf wurde mit Pillow/Lanczos auf 2560×1440 gebracht. Die
> Kartenpapier-Textur `lesson_card.png` ist eine eigene deterministische
> Pillow-Zeichnung (`tools/generate_lesson_card.py`, MIT). Der Gold-Shine auf
> der neuesten Eltern-Karte verwendet den vorhandenen
> `certificate_shine.gdshader`; es wurde kein neues KI-Asset für die Karten
> erzeugt. Details: `assets/ui/lessons/README.md`.
>
> **Hinweis Sammel-Sticker (12.12.2026):** Die Rahmen, Klassenmedaille,
> der Meisterkranz und die Wochen-Trophäe unter
> `assets/ui/stickers/source/` wurden mit Recraft `generate_image` im Stil
> `Fill Watercolor Storybook` erzeugt (je vier Entwürfe, zusammen 48 Credits)
> und mit `remove_background` freigestellt (6 Credits). Daraus komponiert
> `tools/generate_sticker_assets.py` deterministisch 44 Sticker mit den
> vorhandenen Fach-Icons (die vier Code-Sterne-Sticker K1–K4 entstehen aus der
> vorhandenen Klassen-Medaille, dem Code-Icon und einem Stern, ohne neue
> Recraft-Aufrufe); der Katalog steht in `data/stickers.json`.
> Der Gold-Shader für neue Sticker ist `assets/shaders/sticker_new.gdshader`.
> Der Sonnenkranz `assets/ui/stickers/unlock_rays.png` und der Freischalt-
> Screen sind deterministische Pillow-/Godot-Arbeiten ohne neue KI-Generierung.

### 1.3 Lern-Musik

- `assets/audio/music/fill_study_loop.ogg` („Fill's Lernzeit“) ist eine
  vollständig synthetische Eigenproduktion: Rhodes, E-Bass, Marimba, Fläche,
  leise Drums, Vinyl-Textur und ein synthetischer Raum. Es wurden **keine
  fremden Samples** verwendet.
- Der Loop ist 72 s lang (24 Takte bei 80 BPM), nahtlos loopbar und für
  ruhiges Lernen gemischt. Die bearbeitbare MIDI-Quelle liegt unter
  `music_source/fill_study_loop.mid`.
- Reproduktion und Sounddesign: `tools/generate_study_music.py`; Details:
  `assets/audio/music/README.md`.
- **Lizenz:** MIT, Copyright (c) 2026 Fill contributors. Der vollständige
  Lizenztext steht in `LICENSES/MUSIC.md` und `assets/audio/music/LICENSE`
  und gilt auch für `music_source/fill_study_loop.mid`.
- Die App spielt ihn über `MusicManager` mit etwa 9 dB Abstand zu den
  Systemtönen; der Eltern-Regler **Ton → Musik** steuert
  `settings.music_volume`.

### 1.3a Mini-Game-Musik und -Sounds

- `assets/audio/music/minigame_flight_loop.ogg` (32,0 s, 120 BPM, D-Dur),
  `minigame_jump_loop.ogg` (45,7 s, 126 BPM, G-Dur) und
  `minigame_catcher_loop.ogg` (42,9 s, 112 BPM, F-Dur) sind eigene,
  vollständig synthetische Produktionen ohne fremde Samples. Die Einzelspuren
  (Stems) werden von `tools/generate_minigame_audio.py` erzeugt, in echten
  Ardour-9-Projekten (Flatpak) mit Fadern und Master-Gain gemischt, über
  `ardour9-export` exportiert und mit ffmpeg/libvorbis als OGG kodiert.
  Alle drei Loops sind nahtlos loopbar auf −16,0 LUFS integriert (True Peak
  ≤ −1 dBFS). Die bearbeitbaren Ardour-Projekte liegen unter
  `~/FillAudioArdour` (nicht im Repository).
- Die 20 Soundeffekte unter `assets/audio/minigames/mg_*.ogg` (Countdown,
  „Los!“, Flug, Röhre, Zitrone, Sprung, Feder, Zerbrechen, Sturz, Stern,
  Perfekt, Meilenstein, Fangen, Münze, Goldzitrone, Treffer, Fehler, Fieber,
  Fanfare) sind ebenfalls vollständig synthetisch, in Ardour exportiert und
  ohne fremde Samples. `SFXManager` lädt sie aus
  `res://assets/audio/minigames/` und überschreibt damit nicht die
  allgemeinen Built-in-Töne.
- **Lizenz:** MIT, Copyright (c) 2026 Fill contributors; Lizenztext
  `LICENSES/MUSIC.md` und `assets/audio/music/LICENSE`. Details:
  `assets/audio/music/README.md` und `assets/audio/minigames/README.md`.

### 1.4 Wimmelwelt-Szene Hafen

- Laufzeit: `assets/wimmel/scenes/hafen.webp` (2560×1429)
- Vorschau: `assets/wimmel/thumbs/hafen.webp`
- 4K-Quelle: `docs/candidates/wimmel_hafen_4k.webp` (5504×3072, nur Doku)
- Erzeugt mit Recraft `image_edit` (`nano_banana_pro_4k`), 40 Credits,
  Dezember 2026. Referenz: vom Nutzer bereitgestelltes Wimmelbild
  (Gemini-Bild, nicht im Repo); diente als Stil-/Dichtereferenz.
- Neue Hafenszene mit Leuchtturm, Booten, Markt, Bäckerei, Buchladen, Zug,
  Spielplatz und Museum. Anatomie-Vorgaben im Prompt; Stichprobenprüfung in
  vier Ausschnitten ohne sichtbare zusätzliche Gliedmaßen.
- 20 Ziele in 6 Aufträgen (inkl. Hörsuche) und Fakten sind im Katalog; der Auftrag „Genau
  hinschauen“ enthält sechs kleine Dinge (Ball, Buch, Schubkarre, Eimer,
  Handwagen, Wippe). Zwei zuvor getestete Szenen (Garten, Bauernhof) wurden
  verworfen und entfernt. Lizenz: Fill Art License 1.0, Dateiliste:
  `LICENSES/ART-ASSETS.md` 2.9. Einzelne englische Schilder sind im Bild,
  aber keine Suchziele.

### 1.5 Wimmelwelt-Szenen Wald, Stadt, Klima und Medien

- Laufzeit: `assets/wimmel/scenes/{wald,stadt,klima,medien}.webp`
  (je 2560×1429); Vorschauen: `assets/wimmel/thumbs/{wald,stadt,klima,medien}.webp`
- 4K-Quellen: `docs/candidates/wimmel_{wald,stadt,klima,medien}_4k.webp`
  (je 5504×3072, nur Dokumentation)
- Erzeugt am 16.12.2026 mit Recraft `image_edit` (`nano_banana_pro_4k`),
  je 40 Credits (zusammen 160 Credits; noch 69 Credits übrig). Referenz war
  die Hafen-Szene als Dichte- und Stilvorlage; jede Ausgabe ist eine neue
  Szene.
- **Wald und Wiese** (Klasse 2): 15 Ziele in 4 Aufträgen inkl. Hörsuche (Buntspecht, Eule,
  Rehe, Igel, Biber, Schmetterling, Libelle, Ameisenhaufen, morscher
  Baumstamm, Farn, Baumkrone, Brücke, Bach, Förster, Picknickkorb).
- **Unsere Stadt** (Klasse 3): 13 Ziele in 4 Aufträgen inkl. Hörsuche (Rathaus, Bücherei,
  Bäckerei, Feuerwehr, Schule, Bus, Arztpraxis, Markt, Ampel, Zebrastreifen,
  Polizist am Zebrastreifen, blauer Fahrradhelm, Baustelle).
- **Wasser, Energie und Klima** (Klasse 4): 13 Ziele in 5 Aufträgen inkl. Hörsuche
  (Windräder, Solaranlage, Wasserrad, Regentonne, Gewächshaus,
  Insektenhotel, bunte Gießkanne, Wasserhahn, Brunnen, großer Baum,
  Mülltrennung, Lastenfahrrad, Elektrobus).
- **Medienwerkstatt** (Klasse 3): 16 Ziele in 4 Aufträgen inkl. Hörsuche (Filmkamera,
  Filmklappe, Puppentheater, Studiomikrofon, Radio, Bücherregal,
  Bilderbuch, Maltablet, Laptop, aufgeschlagene Zeitung, Druckerpresse,
  Plakat, Fernseher, Vorhängeschloss, Router, Kopfhörer).
- Anatomie-QA: Prompts mit expliziten Regeln (ein Kopf, zwei Arme, zwei
  Beine, fünf Finger/Zehen; Vierbeiner vier Beine; Vögel zwei Flügel und
  zwei Beine; keine zusätzlichen/verschmolzenen Gliedmaßen, keine schwebenden
  Figuren). Stichproben in hochauflösenden Ausschnitten zeigten keine
  sichtbaren zusätzlichen oder fehlenden Gliedmaßen.
- Retusche: In „Unsere Stadt“ wurden Schriftzüge auf Bäckerei-Schild und
  -Fenster, Busanzeige, Feuerwehrfront und Nummernschild lokal entfernt;
  in „Wasser, Energie und Klima“ die Anzeige der Busscheibe; in
  „Medienwerkstatt“ die Bildunterschrift im Bilderbuch und eine Kleingrafik
  im Zeitungskasten geglättet. Die 4K-Quellen und Laufzeitfassungen
  entsprechen diesem Stand.
- Lizenz: Fill Art License 1.0. Dateiliste: `LICENSES/ART-ASSETS.md`
  2.9 und 2.10. Dokumentation der Prompts/QA: `docs/candidates/README.md`.

### 1.6 Wimmel-Suchgeräusche (Hörsuche)

- 16 neue Aufnahmen unter `assets/audio/wimmel/wimmel_*.ogg`; 9 Töne aus
  `assets/audio/animals/` und `assets/audio/sounds/` werden wiederverwendet.
- Verwendung: je ein Auftrag „Hörsuche“ pro Wimmel-Szene (5 Ziele pro Szene,
  insgesamt 25 Suchziele mit Ton). Jeder Fund spielt den nächsten Ton ab.
- Herkunft: 13 neue Dateien von **BigSoundBank.com** unter **CC0 1.0**;
  Wikimedia Commons: `wimmel_buntspecht.ogg` von **T.Voekler** unter
  **CC BY-SA 3.0**, `wimmel_rehe.ogg` von **1bumer** unter **CC BY-SA 4.0**,
  `wimmel_schulglocke.ogg` von **ezwa** (PDSounds Nr. 691) unter
  **Public Domain**. Die neun Wiederverwendungen sind bereits in
  `LICENSES/ANIMAL-SOUNDS.md` bzw. `LICENSES/SOUNDS.md` dokumentiert.
- Bearbeitung: Ausschnitt bzw. kurze Zusammenstellung natürlicher Ereignisse,
  mono 44,1 kHz/16 Bit, auf −3 dBFS normiert, Fade-in/out, OGG Vorbis.
  Die beiden bearbeiteten CC-BY-SA-Dateien stehen unter derselben
  CC-BY-SA-Version wie ihre Originale.
- Vollständige Tabelle mit Quell-URLs, Titeln, Urhebern, Lizenzen und
  Bearbeitung: `LICENSES/WIMMEL_SOUNDS.md`. In der App unter
  **Elternbereich → Über Fill & Lizenzen** lesbar.
- Lizenz: CC0 1.0, CC BY-SA 3.0/4.0 und Public Domain; der Fill-Quellcode
  bleibt MIT.

## 2. Erklärung

> Ich bestätige, dass die oben als „eigene Pixelart“, „eigene Formulierungen“
> oder „eigener Code“ gekennzeichneten Inhalte von mir bzw. im Auftrag des
> Projekts erstellt wurden und keine Rechte Dritter verletzen. Die
> Aquarell-Assets wurden vom Projektauftraggeber geliefert bzw. daraus mit
> Recraft abgeleitet; das gilt auch für die aktuelle Fill-Posen-Serie. Die
> KI-Nutzung ist oben dokumentiert; die daraus entstandenen Assets stehen
> unter der Fill Art License 1.0. Die vom Auftraggeber gelieferten Aquarelle
> (Limonadenstand und Wasserfarben-Referenz) sind davon ausgenommen, bis die
> separate schriftliche Freigabe für Bearbeitung, Weitergabe und kommerzielle
> Nutzung vorliegt. Die Referenzbilder unter `beispiel bilder/`
> und `bug screenshots/` sind nicht Bestandteil der App-Auslieferung.
> Fremdkomponenten sind in `THIRD-PARTY-NOTICES.md` und `LICENSES/` vollständig
> aufgeführt.

| Feld | Eintrag |
|---|---|
| Name | ______________________________ |
| Rolle | ______________________________ |
| Ort, Datum | ______________________________ |
| Unterschrift | ______________________________ |

### 2.1 Freigabe der gelieferten Aquarelle (Vorlage)

Die Fill-Posen sind aus der gelieferten Wasserfarben-Referenz abgeleitet; der
Limonadenstand ist ebenfalls geliefert. Für die Weitergabe unter der FAL ist
diese Freigabe erforderlich. Ohne sie bleiben die Dateien von der FAL
ausgenommen.

| Feld | Eintrag |
|---|---|
| Name des Urhebers/Rechteinhabers | ______________________________ |
| Umfang | Wasserfarben-Referenz; `assets/ui/home/limonadenstand.png`; daraus abgeleitete Fill-Posen |
| Rechte | Bearbeitung, Vervielfältigung, Weitergabe, kommerzielle Nutzung und Unterlizenzierung unter der Fill Art License 1.0 |
| Ort, Datum | ______________________________ |
| Unterschrift | ______________________________ |

## 3. Prüfungen vor Veröffentlichung

- [ ] Quellen für alle ausgelieferten PNGs vorhanden
      (`tools/validate_lessons.py` prüft die JSON-Inhalte, nicht die Bilder).
      Die `place_parts`-Boards/Teile sind über
      `tools/generate_place_assets.py` reproduzierbar (die handgezeichneten
      Schneemann- und Organe-Teile über ihre Originale unter
      `assets/ui/source/`); die aktuelle Wasserfarben-Fill-Serie ist über die
      Recraft-Herkunft oben belegt.
      **Stand 10.12.2026:** Die drei Mini-Spiel-Vorschaubilder sind eigene
      Screenshots der aktuellen Spielszenen; `icon_app_192.png` ist der
      Export von `icon_app.aseprite`. Für die übrigen Pixelart-PNGs ohne
      `.aseprite`-Quelle (u. a. `icon_target`, `icon_bulb` sowie je ein Teil
      der Medien-/Forschen-Bilder) Quelle nachziehen oder die Herkunft anders
      belegen. Die Recraft-Assets sind in `LICENSES/ART-ASSETS.md` mit
      Herkunft, Modell und Lizenz gelistet.
- [ ] `python3 tools/check_brands.py` meldet 0 Treffer.
- [ ] `LICENSES/`, `NOTICE` und `THIRD-PARTY-NOTICES.md` liegen in jeder
      Auslieferung; darin enthalten sind `LICENSES/FILL-ART-LICENSE-1.0.txt`
      und `LICENSES/ART-ASSETS.md`.
- [ ] Die schriftliche Freigabe des Projektauftraggebers für Limonadenstand
      und Wasserfarben-Referenz liegt vor (Bearbeitung, Weitergabe,
      kommerzielle Nutzung) und ist unten unterschrieben.
- [ ] Tierstimmen: `LICENSES/ANIMAL-SOUNDS.md` ist in jeder Auslieferung
      enthalten und im Elternbereich unter **Über Fill & Lizenzen** lesbar
      (CC-BY-Namensnennung für Affe und Schwein).
- [ ] Geräusche: `LICENSES/SOUNDS.md` ist in jeder Auslieferung enthalten und
      im Elternbereich unter **Über Fill & Lizenzen** lesbar.
- [ ] Wimmel-Suchgeräusche: `LICENSES/WIMMEL_SOUNDS.md` ist in jeder
      Auslieferung enthalten und im Elternbereich unter **Über Fill &
      Lizenzen** lesbar (CC-BY-SA-Nennungen für Buntspecht und Rehe).
- [ ] In der App unter **Elternbereich → Über Fill & Lizenzen** sind alle
      Lizenztexte lesbar.
- [ ] Erklärung in Abschnitt 2 ausgefüllt und im Repository abgelegt.
