# Herkunftsnachweis für Medien und Inhalte

Dieses Dokument belegt die Herkunft aller in Fill enthaltenen Grafiken, Texte
und Klänge und ordnet sie den jeweiligen Lizenzen zu. Es ergänzt `LICENSE`,
`NOTICE`, `LICENSE_AUDIT.md` und `LICENSES/ART-ASSETS.md`.

**Stand:** 14.12.2026

## 1. Übersicht

| Kategorie | Pfad | Herkunft | Nachweis |
|---|---|---|---|
| Maskottchen „Fill“ | `assets/mascot/` | aktuelle Wasserfarben-Serie, mit Recraft aus der gelieferten Fill-Referenz erzeugt | 7 Posen als 256-/512-px-PNG mit Transparenz; `.aseprite`-Arbeitsquellen der Serie ebenfalls FAL; Client-Freigabe erforderlich; Herkunft unten |
| UI-Symbole | `assets/ui/*.png` | eigene Pixelart | `.aseprite`-Quelldateien |
| Gezeichnetes Herz-Icon | `assets/ui/icon_herz_gezeichnet.png` | handgezeichnet von Antonino Filippello | eigene Zeichnung (MIT); auf 96×136 px verkleinert, transparent |
| Handgezeichneter Stern (Hauptmenü) | `assets/ui/icon_stern_gezeichnet.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (gelber Stern mit Hilfslinien) | 128×128 px RGBA mit Mipmaps; ersetzt den Stern am Sticker-Button im Hauptmenü (`HomeView.gd`, Altansicht `MainMenu.gd`), nicht den Bildbibliotheks-Stern `assets/ui/pictures/dinge/stern.png`; Original `assets/ui/source/stern_drawn_original.png` (624×518, nicht im Build); eigene Zeichnung (MIT) |
| Handgezeichnetes Gamepad und Schloss (Hauptmenü) | `assets/ui/icon_gamepad_gezeichnet.png`, `assets/ui/icon_lock_gezeichnet.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (türkises Gamepad; dunkles Schloss) | je 128×128 px RGBA mit Mipmaps; ersetzen im Hauptmenü (`HomeView.gd`, Altansicht `MainMenu.gd`) den Spielplatz-Button und das Schloss am Eltern-Button; Originale `assets/ui/source/gamepad_drawn_original.png` (491×372) und `lock_drawn_original.png` (194×300, nicht im Build); eigene Zeichnungen (MIT) |
| Handgezeichneter Tennisball (Bildbibliothek) | `assets/ui/pictures/dinge/ball.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (Tennisball mit typischer Naht) | 96×96 px RGBA mit Mipmaps; ersetzt den bisherigen Pixelart-Ball in der Bildbibliothek (`data/picture_index.json`: Ball/ball), damit in Deutsch-/Englisch-Lektionen, Vorlese-/Bildaufgaben, Vorschauen und beim Geräusch „Ball“; Originale `assets/ui/source/tennisball_drawn_original.png` (233×249) und `ball_pixel_original.png` (nicht im Build); eigene Zeichnung (MIT) |
| Profil-Avatare (Baukasten + 300 Presets) | `assets/ui/profile/avatars/` | eigene, deterministisch mit Aseprite/Lua erzeugte Pixelart | 379 Bausteine + 300× PNG + 300× `.aseprite`, `manifest.json`, Generator `tools/generate_avatars.lua`; keine Fremdmaterialien |
| Mini-Game-Hintergründe | `assets/ui/minigames/backgrounds/` | mit Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook` erzeugt | 3× WebP 1344×756 (16:9), ohne Figuren/Text; `catcher` nach einem leeren Neuentwurf; 8 Credits |
| Fill-Animationen | `assets/mascot/fill_flight.png`, `fill_run_side.png`, `fill_jump_side.png` | mit Recraft `image_edit` (`nano_banana_2p1`) aus der Fill-Serie abgeleitet, per `remove_background` freigestellt | je 256×256, transparent; 38 Credits; Flamme/Rauch/Flip/Squash zur Laufzeit |
| Mini-Game-Cover | `assets/ui/minigames/fill_flight.png`, `lemon_jump.png`, `fill_catcher.png` | Recraft `image_edit` (`nano_banana_2p1`) aus Fill-Pose + Bühne, textlos | 600×338 (16:9), 21 Credits + 29 Credits Korrekturversuche für Lemon Jump; Originale in `assets/ui/minigames/source/` (nicht im Build) |
| Münze (handgezeichnet) | `assets/ui/icon_coin.png`, `assets/ui/minigames/sprites/item_coin.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (goldene Münze mit „G“, Hilfslinien sichtbar) | 128×128 px RGBA mit Mipmaps; ersetzt die frühere 32×32-Pixelart-Münze app-weit (HUD, Lektionen, Belohnung, Mini-Games/Hub); Original `assets/ui/minigames/sprites/source/coin_drawn_original.png` (222×209, nicht im Build); eigene Zeichnung (MIT); Details `assets/ui/minigames/sprites/README.md` |
| Fill-Flight-Sprites (handgezeichnet) | `assets/ui/minigames/sprites/pipe_body.png`, `pipe_cap.png`, `bee.png`, `balloon.png`, `cloud_1.png`, `cloud_2.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (Röhren, Biene als Gegner, Heißluftballon, zwei Wolken); keine Fremdmaterialien | Laufzeitfassungen mit Mipmaps (192×613, 256×141, 192×142, 192×367, 512×280, 512×288); Originale unter `source/*_original.png` (nicht im Build); eigene Zeichnungen (MIT); Details `assets/ui/minigames/sprites/README.md` |
| Lemon-Jump-Sprites (handgezeichnet) | `assets/ui/minigames/sprites/platform_static.png`, `platform_moving.png`, `platform_breakable.png`, `platform_spring.png`, `star_pickup.png`, `pickup_lemon.png`, `butterfly.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (Gras-, Wolken-, angerissene Gras-Bruch- und rosa Federplattform, Stern, Bonuszitrone, Schmetterling); keine Fremdmaterialien | Laufzeitfassungen mit Mipmaps (512×103, 512×92, 512×100, 512×149, 192×230, 96×185, 192×171); Originale unter `source/*_original.png` (nicht im Build); eigene Zeichnungen (MIT); Details `assets/ui/minigames/sprites/README.md` |
| Fill-Catcher-Sprites (handgezeichnet) | `assets/ui/minigames/sprites/item_obstacle.png`, `item_golden.png`, `heart_full.png`, `heart_empty.png` | vom Projektauftraggeber handgezeichnet und digitalisiert (Bombe als Hindernis, goldene Zitrone mit Krone, volles und leeres Herz); keine Fremdmaterialien | Laufzeitfassungen mit Mipmaps (128×176, 128×161, 96×88, 96×88); Originale unter `source/*_original.png` (nicht im Build); eigene Zeichnungen (MIT); Details `assets/ui/minigames/sprites/README.md` |
| Bildbibliothek | `assets/ui/pictures/`, `assets/ui/animals/` | eigene Pixelart | `.aseprite`-Quelldateien, `data/picture_index.json` |
| An-die-richtige-Stelle-Boards | `assets/ui/place/` | eigene Illustrationen | `tools/generate_place_assets.py` (deterministisch, ohne Fremdmaterial) |
| Limonadenstand | `assets/ui/home/limonadenstand.png` | vom Projektauftraggeber gelieferte Aquarell-Illustration | 1024×1024-PNG mit Transparenz; Client-Freigabe erforderlich; Pixelart-Original weiterhin unter `pixelart/limonadenstand/` |
| Ruhige Home-Bühne (Quelle) | `assets/ui/home/home_bg_garden.webp` | mit Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook` neu generiert | 2560×1440; 4 Credits + 1 Credit Upscale; dient als Quell-Bühne |
| Aktive Hauptmenü-Bühne | `assets/ui/home/home_bg_garden_mainmenu_baked.webp` | eigene Komposition aus dem ausgewählten Bild, Stand, Fill und leerem Weiter-Schild; keine neue KI-Generierung | `tools/generate_home_mainmenu_stage.py`; 2752×1536; 16:9-Sicherheitsbereich; Text/Icons/Fortschritt/Klickflächen sind Code; enthält den gelieferten Limonadenstand (Client-Freigabe erforderlich) |
| Übergroßer Home-Hintergrund | `assets/ui/home/home_bg_garden_mainmenu_bleed.webp`, Quellen `assets/ui/home/source/mainmenu_outpaint_*.webp` | Rand mit Recraft `image_edit` (`nano_banana_2p1`) aus der Baked Stage weitergemalt (Bühne mittig auf weißem Rand, 1376×768), Recraft `crisp_upscale` auf 4096×2286; mit Pillow ausgerichtet, farblich angeglichen und an der Bühnenkante weich übergeblendet | `tools/generate_home_painted_bleed.py`; 3456×1944; zentraler 2560×1440-Sicherheitsbereich unverändert; 7 + 1 Credits (ein erster Aufruf brach ohne Abbuchung ab); FAL |
| Leisten-Icons „Lektionen“ & „Wiederholen“ | `assets/ui/icon_lektionen_gezeichnet.png`, `assets/ui/icon_wiederholen_gezeichnet.png`; Rohbilder `assets/ui/source/icon_*_gezeichnet_recraft.jpg` | Recraft `image_edit` (`nano_banana_2p1`) mit den handgezeichneten Leisten-Icons (Stern, Gamepad, Schloss, Herz) als Stilreferenz; Hintergrund lokal per Flood-Fill freigestellt, zugeschnitten, 256×256 | je 7 Credits; Mipmaps wie der Stern; FAL; Stilreferenz sind Zeichnungen des Projektauftraggebers bzw. von Antonino Filippello |
| Ausgewähltes Hauptmenü-Quellbild | `assets/ui/home/home_bg_garden_mainmenu.webp` | Kopie des ausgewählten Recraft-Kandidaten mit sechs leeren Schildern (ursprünglich `candidates/home_bg_garden_signs_blank.webp`) | 2752×1536; 20 Credits; ohne Stand/Fill/CTA/Text |
| Vorherige Baked Stage (Altbestand) | `assets/ui/home/home_bg_garden_baked.webp` | eigene Komposition der vorherigen Home-Variante | `tools/generate_home_baked_stage.py`; 2560×1440; nicht mehr aktive Hauptmenü-Bühne; enthält den gelieferten Limonadenstand (Client-Freigabe erforderlich) |
| Home-Bühnen-Variante mit Halbkreis + leerem Weiter-Schild | `assets/ui/home/candidates/home_bg_garden_signs_blank_with_cta.webp` | eigene Komposition aus dem Recraft-Kandidaten `home_bg_garden_signs_blank.webp`, dem neuen Kandidaten-Log `sach_fallen_log_sign_blank.png` und der vorhandenen leeren CTA-Requisite `world/cta_weiter.png` | 2752×1536; exakt 6 Fächer-Schilder + 1 leeres Weiter-Schild; Sach als umgefallener Baumstamm; nicht in `HomeView` eingebunden |
| Fallen-Log-Sach-Schild (Kandidat) | `assets/ui/home/candidates/sach_fallen_log_sign_blank.png` | mit Recraft im Fill-Stil generiert (2 Entwürfe, 4 Credits), per `remove_background` freigestellt (1 Credit), für die Bühne maskiert/skaliert | 640×288; leere Schildfläche; im ausgewählten Hauptmenü nicht aktiv (dort Stumpf-Schild) |
| Home-Weltbuttons (Quell-Requisiten) | `assets/ui/home/world/button_*.png`, `assets/ui/home/world/cta_weiter.png` | mit Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook` erzeugt und freigestellt | 7 Requisiten (655–1421 px breit); ca. 31 Credits inkl. Freisteller; in der aktiven Baked Stage verwendet |
| Welt-Layer (Schatten, Vordergrund, Nagel, langer Mathe-Pfosten) | `assets/ui/home/world/shadow_*.png`, `foreground_*.png`, `nail_iron.png`, `brush_dab.png`, `button_mathe_long.png` | eigene, mit Python/Pillow aus vorhandenen Assets/Bühne abgeleitete Layer; soweit aus Recraft-Assets abgeleitet, FAL | `tools/generate_home_world_layers.py`; deterministisch |
| Wasserfarben-Platten (Alternative) | `assets/ui/home/world/plate_*.png` | eigene, mit Python/Pillow deterministisch erzeugte Wasserfarben-Flächen | `tools/generate_home_assets.py`; 140×36 bis 340×114; auf dem aktiven Home-Screen nicht verwendet |
| Fächer-Icons Home (Altbestand) | `assets/ui/home/icons/*.png` | eigene, mit Python/Pillow deterministisch gezeichnete Icons | `tools/generate_home_icons.py`; 512×512, transparent; nicht mehr aktiv |
| Animierte Fächer-Icons Home | `assets/ui/home/icons/animated/*.png`; Rohbilder unter `.../animated/source/` | sechs Wasserfarben-Icons mit Recraft `generate_image` (`recraftv4_1_raster`, eigener Stil `Fill Watercolor Storybook`, 1024×1024, ohne Text) erzeugt, per `remove_background` freigestellt, anschließend mit Pillow tight zugeschnitten, leicht entsättigt/geschärft und auf max. 512 px skaliert | 9 Generierungen + 8 Freisteller = 26 Credits (inkl. verworfener Roboterkopf-Variante und Code-Zahnrad-Alternativen); aktiv: Buch, Abakus, Globus+Sprechblase, Lupe+Pflanze, Laptop mit `</>` und Kamera; FAL 1.0 |
| Holzschild-Rahmen (Altbestand) | `assets/ui/home/sign_frame_wood.png` | mit Recraft im selben Stil generiert und freigestellt | 512×573; 4 Credits + 1 Credit `remove_background`; auf dem Home-Screen nicht mehr verwendet |
| Blattornament | `assets/ui/home/ornament_leaf.png` | eigene, mit Python/Pillow deterministisch gezeichnete Grafik | 128×128; Altbestand/andere Screens |
| Belebte Home-Karte (Alternative) | `assets/ui/home/garden_bg_watercolor.webp` | vom Projektauftraggeber gelieferte Orientierungskarte, per Recraft-Image-Edit vom zentralen Stand befreit | 2752×1536; KI-Bearbeitung FAL, Client-Freigabe für die Karte erforderlich; Kandidat B unter `assets/ui/home/candidates/` |
| Fill-Pose „Cheer“ | `assets/ui/home/fill_cheer_watercolor.png` | mit Recraft aus der gelieferten Wasserfarben-Referenz erzeugt und per `remove_background` freigestellt | 513×640, transparent; Quell-Asset für die aktive Home-Bühne |
| Fill-Pose „Point“ | `assets/ui/home/candidates/fill_point_watercolor.png` | mit Recraft aus derselben Referenz erzeugt und freigestellt | 398×512, transparent; Kandidat für Lektionsbühnen |
| Garten-/Führerschein-Platzhalter | `assets/ui/home/garden_bg.png`, `garden_foreground.png`, `location_*.png`, `assets/ui/fuehrerschein/stamp_done.png`, `certificate_bg.png` | eigene Illustrationen | `tools/generate_home_assets.py` (deterministisch, ohne Fremdmaterial) |
| Führerschein-Reise: Hintergründe, Embleme, Knoten, CTA, Zertifikatspapier | `assets/ui/fuehrerschein/bg_journey_*.webp`, `emblem_*.png`, `node_*.png`, `cta_button.png`, `certificate_bg_*.webp`, `certificate_seal.png`, `decor/flag_finish.png` | Pflanzen-Bühnen mit Recraft `recraftv4_1_raster`; breiter, warm gelber Weg per Recraft `image_edit` (`nano_banana_pro`) direkt in die Bühne gemalt; Embleme/Knoten/Siegel/Flagge freigestellt | Details unten; CTA aktuell nicht aktiv |
| Führerschein-Icons, Badges und Deko | `assets/ui/fuehrerschein/icons/`, `badges/`, `decor/leaf_sprig.png`, `decor/node_glow.png` | eigene, mit Python/Pillow deterministisch gezeichnete Icons | `tools/generate_fuehrerschein_icons.py` |
| Lernraum „Meine Lektionen“ | `assets/ui/lessons/lesson_room.webp`, `lesson_room_bleed.webp`, `source/lesson_room_recraft_*.webp` | mit Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook` erzeugt; erster Entwurf gewählt, mit Pillow auf 2560×1440 gebracht | 2 Entwürfe, 4 Credits; `tools/generate_screen_bleed.py`; Details in `assets/ui/lessons/README.md`; FAL |
| Lektionskarten-Papier | `assets/ui/lessons/lesson_card.png` | eigene, mit Python/Pillow deterministisch gezeichnete Wasserfarben-Karte | `tools/generate_lesson_card.py`; 1024×600, transparent; MIT |
| Store-Grafiken Wimmelwelt | `store/feature-graphic-1024x500.png`, `store/itch-cover-630x500.png` | aus der Wimmel-Szene `assets/wimmel/scenes/hafen.webp` (Recraft, FAL) und Noto Sans lokal komponiert | `tools/generate_store_graphics.py`; ältere Bühnen `store/source/*watercolor*.webp` als Reserve (8 Credits) |
| Fächer-Kacheln | `assets/ui/subjects/` | eigene Pixelart | `.aseprite`-Quelldateien |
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
| Mini-Game-Sounds | `assets/audio/minigames/mg_*.ogg` | eigene, vollständig synthetische Soundeffekte, in Ardour 9 exportiert; keine Samples | `tools/generate_minigame_audio.py`; 20 Sounds (Countdown, Flug, Sprung, Feder, Sammeln, Fieber, Fanfare); **MIT**, `LICENSES/MUSIC.md`, `assets/audio/minigames/README.md` |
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
> gerade rosa Plattform bleibt als Reserve-Original
> `source/platform_extra_pink_original.png` archiviert (nicht eingebaut).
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
> `assets/ui/subjects/` wurden in Aseprite neu gezeichnet (140×140 px,
> 70×70-Quellen, einheitliche Palette). `subject_base.aseprite` ist die leere
> Vorlage und wird nicht ausgeliefert.
>
> **Hinweis place_parts (29.11.2026):** Alle Boards und Puzzle-Teile unter
> `assets/ui/place/` sind eigene, mit `tools/generate_place_assets.py` aus
> geometrischen Formen erzeugte Illustrationen. Es wurden keine externen
> Bilder, Vorlagen oder KI-Bildgeneratoren verwendet. Das Skript ist die
> reproduzierbare Quelle; die PNGs werden bei Bedarf neu erzeugt.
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
> `assets/ui/home/home_bg_garden.webp` wurde mit dem eigenen Recraft-Stil
> `Fill Watercolor Storybook` neu generiert (Modell `recraftv4_1_raster`,
> 4 Credits), per `crisp_upscale` vergrößert (1 Credit) und auf 2560×1440
> gebracht. Sie enthält bewusst keinen Stand, Fill, keine Schilder und keine
> UI. Der Holzschild-Rahmen wurde ebenfalls mit diesem Stil generiert und per
> `remove_background` freigestellt (4 + 1 Credits).
>
> Die ältere belebte Karte `assets/ui/home/garden_bg_watercolor.webp` ist aus
> der gelieferten Orientierungskarte per `image_edit` (Modell
> `nano_banana_pro`, 40 Credits) entstanden und bleibt als Alternativ-Kandidat.
> Beide Karten sind KI-Assets, keine handgemalten finalen Fassungen.
>
> **Hinweis Home-Bühnen-Variante (06.12.2026):** Der Kandidat
> `assets/ui/home/candidates/home_bg_garden_signs_blank.webp` wurde mit
> Recraft `image_edit` (`nano_banana_pro`, 20 Credits) aus der aktiven
> Home-Bühne erzeugt. Er zeigt sechs leere, direkt in die Illustration gemalte
> Schilder ohne Text, Icons, Stand, Fill oder UI. Der Kandidat ist **nicht**
> in `HomeView` referenziert und ersetzt die aktive Bühne nicht.
>
> Die Variante
> `assets/ui/home/candidates/home_bg_garden_signs_blank_with_cta.webp` ist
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
> **Hinweis Fill-Posen (06.12.2026):** Die aktuelle Wasserfarben-Serie
> (`fill_idle`, `fill_wave`, `fill_cheer`, `fill_thinking`, `fill_sad`,
> `fill_sign`, `fill_point`) wurde mit Recraft `image_edit`
> (`nano_banana_pro`, je 20 Credits) aus der gelieferten Wasserfarben-Referenz
> erzeugt und mit `remove_background` (je 1 Credit) freigestellt; insgesamt
> 147 Credits. Die Posen liegen als 256-px- und 512-px-PNG unter
> `assets/mascot/` bzw. `assets/mascot/hd/` auf einer gemeinsamen
> 2048er-Leinwand registriert; Alpha-Werte unter 8 wurden entfernt. Die
> Home-Pose `assets/ui/home/fill_cheer_watercolor.png` (513×640) und die
> Zeige-Pose `assets/ui/home/candidates/fill_point_watercolor.png` (398×512)
> sind eng zugeschnitten. Die drei Mini-Spiel-Vorschaubilder wurden aus den
> aktuellen Spielszenen neu aufgenommen. Die `.aseprite`-Dateien unter
> `assets/mascot/` sind die Arbeitsquellen der aktuellen Wasserfarben-Serie
> und stehen wie die PNGs unter der Fill Art License 1.0; die früheren
> Pixelart-Posen sind nur noch in der Git-Historie erhalten.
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
> `tools/generate_sticker_assets.py` deterministisch 40 Sticker mit den
> vorhandenen Fach-Icons; der Katalog steht in `data/stickers.json`.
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
      `tools/generate_place_assets.py` reproduzierbar; die aktuelle
      Wasserfarben-Fill-Serie ist über die Recraft-Herkunft oben belegt.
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
