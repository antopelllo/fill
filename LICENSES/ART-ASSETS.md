# Kunst-Assets und Lizenzen

**Stand:** 22.12.2026

Diese Datei ist die vollständige Übersicht über die Kunst-Assets in Fill. Sie
ergänzt `LICENSE`, `NOTICE`, `THIRD-PARTY-NOTICES.md` und
`ASSET_PROVENANCE.md`. Der Quellcode bleibt MIT; die mit Recraft erstellten
Kunst-Assets stehen unter der **Fill Art License 1.0** (FAL 1.0).

## 1. Lizenzgruppen

| Gruppe | Lizenz | Wo |
|---|---|---|
| Quellcode, eigene Pixelart, eigene Handzeichnungen, Texte | **MIT** | `LICENSE`, `LICENSES/ART-ASSETS.md` |
| Mit Recraft erstellte Kunst-Assets | **Fill Art License 1.0** | `LICENSES/FILL-ART-LICENSE-1.0.txt` |
| Vom Auftraggeber gelieferte Aquarelle | separate schriftliche Freigabe | `ASSET_PROVENANCE.md` |
| Noto-Schriften | SIL OFL 1.1 | `LICENSES/OFL-1.1.txt` |
| Tierstimmen | CC0 / Public Domain / CC BY | `LICENSES/ANIMAL-SOUNDS.md` |
| Geräusche | CC0 1.0 | `LICENSES/SOUNDS.md` |
| Piper / espeak-ng | MIT / GPLv3+ | `THIRD-PARTY-NOTICES.md` |

**Wichtig:** Die Fill Art License 1.0 ist **keine OSI-/Open-Source-Lizenz**.
Der Code ist MIT; die App als Paket ist „MIT-Code + separate Kunst-Lizenz“.
Die FAL erlaubt Nutzung, Bearbeitung, Weitergabe und kommerzielle Nutzung;
untersagt ist das Training von KI-Modellen mit den Assets.

## 2. Fill Art License 1.0 (Recraft-basiert)

Die folgenden Dateien wurden mit Recraft erstellt oder daraus abgeleitet. Sie
stehen unter der FAL 1.0. Die Bedingung „kein KI-Training“ gibt die
Recraft-AGB weiter (Paid-Plan; Rechte werden zum Zeitpunkt der Generierung
festgelegt).

### 2.1 Fill-Maskottchen (verbliebene Wasserfarben- und Mini-Game-Posen)

- `assets/mascot/fill_wave.png`, `fill_sad.png`, `fill_thinking.png`,
  `fill_sign.png`, `fill_point.png`
- `assets/mascot/hd/fill_wave.png`, `hd/fill_sad.png`, `hd/fill_thinking.png`,
  `hd/fill_sign.png`, `hd/fill_point.png`
- zugehörige `.aseprite`- und `.json`-Dateien unter `assets/mascot/` bzw.
  `assets/mascot/hd/` (Pixel-/Metadaten der Wasserfarben-Serie)
- `assets/alt/ui/home/candidates/fill_point_watercolor.png`
- `assets/mascot/fill_flight.png` (Flugpose mit Jetpack)
- `assets/mascot/fill_run_side.png` (Seitenlaufpose)
- `assets/mascot/fill_jump_side.png` (Sprungpose)
- `assets/mascot/source/fill_flight.png`, `source/fill_run_side.png`,
  `source/fill_jump_side.png` (Recraft-Rohdownloads, nicht im Build)
- archivierte frühere Fassungen (22.12.2026 durch Handzeichnungen ersetzt):
  `assets/alt/mascot/fill_cheer.png`, `fill_idle.png`, `fill_back.png`,
  `assets/alt/mascot/hd/fill_cheer.png`, `hd/fill_idle.png`, `hd/fill_back.png`,
  die zugehörigen `.aseprite`-/`.json`-Quellen unter `assets/alt/mascot/`
  sowie `assets/alt/ui/home/fill_cheer_watercolor.png` (frühere
  Recraft-Cheer-Pose für die Home-Bühne)
- `assets/mascot/fill_back.png` und `assets/mascot/hd/fill_back.png` waren
  bis 22.12.2026 die Recraft-Rückansicht (`nano_banana_3`, 7 + 1 Credits);
  die aktive Rückansicht ist jetzt eine Handzeichnung unter MIT (Abschnitt 4).

Herkunft: Recraft `image_edit` (Modell `nano_banana_pro`) aus der vom
Projektauftraggeber gelieferten Wasserfarben-Referenz, freigestellt mit
`remove_background`. Die **`.aseprite`-Dateien** der verbliebenen Posen unter
`assets/mascot/` sind die Arbeitsquellen der Wasserfarben-Serie und damit
ebenfalls FAL; die früheren Pixelart-Posen sind nur noch in der Git-Historie
erhalten. Die drei aktiven Handzeichnungen `fill_cheer`, `fill_idle`,
`fill_back` (inkl. `hd/`), ihre Originale unter `assets/mascot/source/` und
`assets/ui/home/fill_standard_drawn.png` stehen unter **MIT** (Abschnitt 4
und `ASSET_PROVENANCE.md`, Hinweis 22.12.2026).

**Freigabe:** Die Weitergabe der aus der gelieferten Referenz abgeleiteten
Posen unter der FAL setzt die schriftliche Freigabe des Auftraggebers voraus
(Bearbeitung, Weitergabe, kommerzielle Nutzung). Siehe `ASSET_PROVENANCE.md`.

### 2.2 Home-Bühnen und Kandidaten

- `assets/alt/ui/home/home_bg_garden.webp`
- `assets/alt/ui/home/home_bg_garden2.png` (PNG-Export derselben Bühne; nicht im
  Build)
- `assets/alt/ui/home/home_bg_garden_baked.webp`
- `assets/ui/home/home_bg_garden_mainmenu.webp`
- `assets/ui/home/home_bg_garden_mainmenu_baked.webp` (Komposition mit
  Recraft-Gartenbild und seit 22.12.2026 handgezeichneter Fill-Pose unter MIT)
- `assets/ui/home/home_bg_garden_mainmenu_bleed.webp` (Rand mit Recraft
  weitergemalt, `tools/generate_home_painted_bleed.py`; enthält die aktuelle
  Baked Stage mit handgezeichneter Fill-Pose)
- `assets/alt/ui/home/home_bg_garden_mainmenu_baked.webp`,
  `assets/alt/ui/home/home_bg_garden_mainmenu_bleed.webp` (frühere Fassungen
  mit Recraft-Fill-Pose)
- `assets/ui/home/source/mainmenu_outpaint_recraft.webp`,
  `assets/ui/home/source/mainmenu_outpaint_input.webp` (nicht im Build)
- `assets/alt/ui/home/garden_bg_watercolor.webp`
- `assets/alt/ui/home/candidates/garden_bg_watercolor_b.webp`
- `assets/alt/ui/home/candidates/home_bg_garden_signs_blank.webp`
- `assets/alt/ui/home/candidates/home_bg_garden_signs_blank_with_cta.webp`
- `assets/alt/ui/home/candidates/sach_fallen_log_sign_blank.png`
- `assets/ui/home/sign_frame_wood.png`

- `assets/alt/ui/source/icon_wiederholen_gezeichnet_recraft.jpg` (früheres
  Recraft-Wiederholen-Icon; ersetzt durch die Handzeichnung
  `assets/ui/icon_wiederholen_gezeichnet.png`, MIT)
- `assets/ui/source/icon_lektionen_gezeichnet_recraft.jpg`,
  `assets/ui/source/lektionen_recraft_original.png` (früheres
  Recraft-Lektionen-Icon, durch die handgezeichnete Fassung ersetzt; nicht im
  Build, aber weiterhin FAL)

Herkunft: Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook`,
`image_edit` (`nano_banana_pro`, für Rand und Leisten-Icons `nano_banana_2p1`)
und eigene Kompositionen
(`tools/generate_home_baked_stage.py`,
`tools/generate_home_mainmenu_stage.py`). Die Baked Stages enthalten
zusätzlich den vom Auftraggeber gelieferten Limonadenstand (siehe Abschnitt 3).

### 2.2.1 Ehemalige animierte Home-Fächer-Icons (Altbestand)

- `assets/alt/ui/home/icons/animated/{deutsch,englisch,mathe,sach,medien,code_small}.png`
  (frühere Recraft-Icons, am 21.12.2026 vollständig durch Handzeichnungen
  ersetzt)
- `assets/alt/ui/home/icons/animated/*.png` (nicht verwendete Alternativen)
- `assets/alt/ui/home/icons/animated/source/*` (Rohquellen der Alternativen
  und der ersetzten Icons)

Herkunft: Recraft `generate_image` (`recraftv4_1_raster`, eigener Stil
`Fill Watercolor Storybook`), Freistellung mit `remove_background`, danach
eigene Pillow-Nachbearbeitung (Zuschnitt, Farb-/Kontrastanhebung, Skalierung).
9 Generierungen und 8 Freisteller (26 Credits) inklusive verworfener
Roboterkopf-Variante und Code-Zahnrad-Alternative. Die aktiven sechs
Fächer-Icons (Buch, Abakus, Globus+Sprechblase, Lupe+Pflanze, Kamera,
Laptop) sind inzwischen eigene Handzeichnungen unter MIT (Originale in
`assets/ui/source/`, siehe `ASSET_PROVENANCE.md`); die alten Recraft-PNGs,
Alternativen und Rohquellen liegen archiviert unter
`assets/alt/ui/home/icons/animated/`. Lizenz der archivierten
Recraft-Dateien: FAL 1.0.

### 2.3 Welt-Requisiten und abgeleitete Layer

- `assets/alt/ui/home/world/button_code.png`
- `assets/alt/ui/home/world/button_code_wall.png`
- `assets/alt/ui/home/world/button_deutsch.png`
- `assets/alt/ui/home/world/button_englisch.png`
- `assets/alt/ui/home/world/button_mathe.png`
- `assets/alt/ui/home/world/button_mathe_long.png`
- `assets/alt/ui/home/world/button_medien.png`
- `assets/alt/ui/home/world/button_sach.png`
- `assets/ui/home/world/cta_weiter.png`
- `assets/alt/ui/home/world/shadow_code_wall.png`
- `assets/alt/ui/home/world/shadow_deutsch.png`
- `assets/alt/ui/home/world/shadow_englisch.png`
- `assets/alt/ui/home/world/shadow_medien.png`
- `assets/alt/ui/home/world/foreground_flowers_left.png`
- `assets/alt/ui/home/world/foreground_flowers_right.png`
- `assets/alt/ui/home/world/foreground_flowers_right_side.png`
- `assets/alt/ui/home/world/foreground_lemons_left.png`

Herkunft: Recraft-Requisiten. `button_mathe_long.png`, `shadow_*` und
`foreground_*` sind Pillow-Ableitungen aus diesen Assets
(`tools/generate_home_world_layers.py`) und daher ebenfalls FAL.

### 2.4 Führerschein und Zertifikat

- `assets/ui/fuehrerschein/bg_journey_code.webp`
- `assets/ui/fuehrerschein/bg_journey_medien.webp`
- `assets/ui/fuehrerschein/source/bg_journey_code_plants.webp`
- `assets/ui/fuehrerschein/source/bg_journey_medien_plants.webp`
- `assets/alt/ui/fuehrerschein/background_code.webp` (frühere Fassung, nicht aktiv)
- `assets/alt/ui/fuehrerschein/background_medien.webp` (frühere Fassung, nicht aktiv)
- `assets/ui/fuehrerschein/certificate_bg_code.webp`
- `assets/ui/fuehrerschein/certificate_bg_medien.webp`
- `assets/ui/fuehrerschein/certificate_bg_recraft.png` (Fallback)
- `assets/ui/fuehrerschein/certificate_seal.png`
- `assets/ui/fuehrerschein/emblem_code.png`
- `assets/ui/fuehrerschein/emblem_medien.png`
- `assets/ui/fuehrerschein/emblem_code_gray.png`
- `assets/ui/fuehrerschein/emblem_medien_gray.png`
- `assets/alt/ui/fuehrerschein/node_current.png` (frühere Knotenbasis, nicht aktiv)
- `assets/alt/ui/fuehrerschein/node_done.png` (nicht aktiv)
- `assets/alt/ui/fuehrerschein/node_exam.png` (frühere Knotenbasis, nicht aktiv)
- `assets/alt/ui/fuehrerschein/node_paper.png` (frühere Knotenbasis, nicht aktiv)
- `assets/alt/ui/fuehrerschein/decor/flag_finish.png` (frühere Recraft-Flagge)
- `assets/alt/ui/fuehrerschein/cta_button.png` (nicht aktiv)

Herkunft: Recraft `recraftv4_1_raster`, `image_edit` (`nano_banana_pro`),
`crisp_upscale`, `remove_background`, `erase_region`. Die Knotenbasen und die
grauen Embleme sind Pillow-Ableitungen aus den Recraft-Assets. Die aktive
Prüfungsflagge `assets/ui/fuehrerschein/decor/flag_finish.png` ist seit
21.12.2026 eine eigene Handzeichnungs-Komposition (MIT). Die aktiven
Knotenbasen `node_current.png`, `node_exam.png` und `node_paper.png` sind
seit 22.12.2026 eigene Handzeichnungen (MIT, siehe Abschnitt 4).

### 2.5 Sammel-Sticker

- `assets/ui/stickers/source/frame_common.png`
- `assets/ui/stickers/source/frame_rare.png`
- `assets/ui/stickers/source/frame_legendary.png`
- `assets/ui/stickers/source/grade_medal.png`
- `assets/ui/stickers/source/mastery_laurel.png`
- `assets/ui/stickers/source/weekly_trophy.png`
- `assets/ui/stickers/set_*.png`
- `assets/ui/stickers/grade_k*.png`
- `assets/ui/stickers/mastery_*.png`
- `assets/ui/stickers/weekly_trophy.png`

Herkunft: Rahmen, Medaille, Meisterkranz und Wochen-Trophäe mit Recraft
`generate_image` im Stil `Fill Watercolor Storybook` (je vier Entwürfe,
zusammen 48 Credits) und `remove_background` (6 Credits). Die 44 fertigen
Sticker komponiert `tools/generate_sticker_assets.py` deterministisch aus
diesen Recraft-Basen, den Fach-Icons bzw. den handgezeichneten
Trophaee-Motiven (Mathe, Medien, Roboter für Code – MIT) und den vier
Sticker-Motiven von Dante Filippello (Laptop, Lautsprecherbox, Sonne, Tipi –
MIT). Die Mischkompositionen stehen weiterhin unter der FAL 1.0; die
früheren Sticker-Fassungen liegen unter `assets/alt/ui/stickers/`. Der
Gold-Shader für neue Sticker ist eigenes MIT-Asset.

### 2.6 Meine Lektionen

- `assets/ui/lessons/lesson_room.webp`
- `assets/ui/lessons/lesson_room_bleed.webp`
- `assets/ui/lessons/source/lesson_room_recraft_a.webp`
- `assets/alt/ui/lessons/source/lesson_room_recraft_b.webp`

Herkunft: Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook`
(zwei Entwürfe, 4 Credits); der erste Entwurf wurde mit Pillow/Lanczos auf
2560×1440 gebracht, der Bleed-Rand mit `tools/generate_screen_bleed.py`
erzeugt. Kein Text, keine UI, keine Karten im Hintergrund. Details:
`assets/ui/lessons/README.md`.

### 2.6a FillCode-Spielfeld

- `assets/ui/code/hand_point.png` (Zeigefinger-Hand der Vorführung, Recraft `recraftv4_1_raster`, freigestellt)
- `assets/ui/stickers/code_stars_k1.png` bis `code_stars_k4.png` (Code-Sterne-Sticker, aus vorhandener Medaille und Code-Icon komponiert)
- `assets/ui/code/board/obj_bush.webp`, `obj_rock.webp`, `obj_pond.webp`,
  `obj_ice.webp`, `obj_jump.webp`, `obj_glass.webp`, `obj_lemon.webp`,
  `obj_sign.webp`
- `assets/ui/code/board/board_meadow.webp`
- `assets/ui/code/board/winter_bush.webp`, `winter_rock.webp`, `winter_key.webp`, `winter_door_closed.webp`,
  `winter_door_open.webp`, `winter_bridge.webp`, `winter_switch_up.webp`, `winter_switch_down.webp`,
  `winter_fox.webp`, `winter_meadow.webp`
- `assets/ui/code/board/source/winter_sheet_cut.webp`, `source/winter_meadow_recraft.webp`
- `assets/ui/code/board/source/objects_sheet_recraft.webp`,
  `source/objects_sheet_cut.webp`, `source/meadow_recraft.webp`

Herkunft: Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook`
(ein Objekt-Bogen mit acht Garten-Objekten, 2 Credits, per Recraft
`remove_background` freigestellt, 1 Credit; eine Wiese, 2 Credits). Mit
`tools/generate_code_board_assets.py` zugeschnitten, skaliert, die Wiese
Richtung Grün getönt und mit runden Ecken versehen. Kein Text, keine UI.
Details: `assets/ui/code/README.md`.

### 2.7 Screenshots, Vorschauen und Store-Grafiken

- `assets/ui/minigames/fill_catcher.png` (Recraft-Cover)
- `assets/ui/minigames/fill_flight.png` (Recraft-Cover)
- `assets/ui/minigames/lemon_jump.png` (Recraft-Cover)
- `docs/*preview.jpg`
- `store/screenshots/*`, `docs/screenshots/*` (Kopien)
- `store/source/feature_bg_watercolor.webp`
- `store/source/itch_cover_bg_watercolor.webp`
- `store/feature-graphic-1024x500.png`
- `store/itch-cover-630x500.png`

Herkunft: Die drei Hub-Cover wurden im Dezember 2026 mit Recraft
`image_edit` (`nano_banana_2p1`) aus Fill-Pose + Bühne als textlose
16:9-Cover erzeugt (je 7 Credits, zusammen 21 Credits), dann auf 600×338
gebracht. Für Lemon Jump waren wegen eines doppelten Mundes im ersten
Entwurf zwei Korrekturversuche nötig (14 + 1 + 14 = 29 Credits); das finale
Cover wurde am Gesicht geprüft. Die übrigen Screenshots/Kompositionen sind eigene und enthalten
FAL-Assets. Die beiden Store-Grafiken werden mit
`tools/generate_store_graphics.py` aus der Wimmel-Szene „Am Hafen“
(`assets/wimmel/scenes/hafen.webp`, Recraft) und Noto Sans lokal komponiert;
die früheren Recraft-Bühnen unter `store/source/*watercolor*.webp` bleiben als
Reserve. Für die enthaltenen Kunst-Assets gilt die FAL; die Komposition selbst
ist eine eigene Leistung.

### 2.8 Mini-Game-Hintergründe

- `assets/ui/minigames/backgrounds/flight.webp`
- `assets/ui/minigames/backgrounds/jump.webp`
- `assets/ui/minigames/backgrounds/catcher.webp`

Herkunft: Recraft `recraftv4_1_raster` im Stil
`Fill Watercolor Storybook`, 16:9, ohne Figuren/Text/UI. `catcher.webp`
wurde nach einem ersten Entwurf mit zu vielen fliegenden Zitronen einmal
neu erzeugt. Lizenz: Fill Art License 1.0.

### 2.9 Wimmelwelt-Szene Hafen

- `assets/wimmel/scenes/hafen.webp` (Laufzeit, 2560×1429)
- `assets/wimmel/thumbs/hafen.webp`
- 4K-Quelle: `docs/candidates/wimmel_hafen_4k.webp` (5504×3072, nicht im Build)

Herkunft: Recraft `image_edit` mit externem Modell `nano_banana_pro_4k`,
40 Credits, Dezember 2026. Die vom Nutzer bereitgestellte Wimmelbild-Vorlage
diente als Referenz für Dichte und Stil; die Ausgabe ist eine neue Hafenszene.
Lizenz: Fill Art License 1.0. Die Laufzeitfassung ist Teil des Katalogs; die
4K-Quelle liegt nur zur Dokumentation unter `docs/candidates/`.

### 2.10 Weitere Wimmelwelt-Szenen

- `assets/wimmel/scenes/wald.webp`, `assets/wimmel/thumbs/wald.webp`
  (4K-Quelle: `docs/candidates/wimmel_wald_4k.webp`)
- `assets/wimmel/scenes/stadt.webp`, `assets/wimmel/thumbs/stadt.webp`
  (4K-Quelle: `docs/candidates/wimmel_stadt_4k.webp`)
- `assets/wimmel/scenes/klima.webp`, `assets/wimmel/thumbs/klima.webp`
  (4K-Quelle: `docs/candidates/wimmel_klima_4k.webp`)
- `assets/wimmel/scenes/medien.webp`, `assets/wimmel/thumbs/medien.webp`
  (4K-Quelle: `docs/candidates/wimmel_medien_4k.webp`)

Herkunft: Recraft `image_edit` mit externem Modell `nano_banana_pro_4k`,
je 40 Credits (zusammen 160 Credits), Dezember 2026. Als Referenz für Dichte
und Wasserfarben-Stil diente die integrierte Hafen-Szene
(`docs/candidates/wimmel_hafen_4k.webp`). Die 4K-Quellen liegen (5504×3072)
nur zur Dokumentation unter `docs/candidates/`; die Laufzeitfassungen sind
2560×1429. Kleine Schrift-/Textreste in Stadt, Klima und Medien wurden lokal
retuschiert (siehe `docs/candidates/README.md`). Lizenz: Fill Art License 1.0.

## 3. Vom Auftraggeber gelieferte Aquarelle

- `assets/ui/home/limonadenstand.png` – vom Projektauftraggeber gelieferte
  Aquarell-Illustration.
- Die Wasserfarben-Referenz, aus der die Fill-Posen abgeleitet wurden (nicht
  als Laufzeit-Asset im Build).
- `assets/alt/ui/home/garden_bg_watercolor.webp` und
  `assets/alt/ui/home/candidates/garden_bg_watercolor_b.webp` basieren auf einer
  gelieferten Orientierungskarte und wurden mit Recraft bearbeitet. Die
  Recraft-Bearbeitung ist in 2.2 als FAL gelistet; die zugrunde liegende
  gelieferte Karte braucht zusätzlich die Client-Freigabe.

Diese Dateien sind **nicht automatisch** unter der FAL. Für die Weitergabe
unter der FAL braucht es die schriftliche Freigabe des Auftraggebers
(Bearbeitung, Weitergabe, kommerzielle Nutzung). Der Nachweis ist in
`ASSET_PROVENANCE.md` zu dokumentieren; ohne Freigabe bleiben sie von der FAL
ausgenommen.

Die vom Projektauftraggeber handgezeichneten Icons und Motive (siehe
`ASSET_PROVENANCE.md`, Hinweis 21.12.2026) sind dagegen eigene Zeichnungen
unter **MIT** und keine gelieferten Aquarelle im Sinne dieses Abschnitts.

## 4. MIT-Assets (eigene Pixelart, Handzeichnungen und deterministische Grafiken)

**Nicht MIT:** Von `assets/mascot/**` stehen die verbliebenen
Wasserfarben-Posen (`fill_wave`, `fill_sad`, `fill_thinking`, `fill_sign`,
`fill_point`), die Mini-Game-Posen (`fill_flight`, `fill_run_side`,
`fill_jump_side`), deren `.json`-/`.aseprite`-Quellen, die Recraft-Rohbilder
unter `assets/mascot/source/` sowie die archivierten Altfassungen unter
`assets/alt/mascot/**` unter der FAL (siehe 2.1). Die drei aktiven
Handzeichnungen `fill_cheer`, `fill_idle`, `fill_back` (inkl. `hd/`), ihre
Originale `assets/mascot/source/*_drawn_original.png` und
`assets/ui/home/fill_standard_drawn.png` sind dagegen MIT (siehe unten).
Auch die Sticker-Kompositionen unter `assets/ui/stickers/set_*.png`,
`mastery_*.png`, `grade_k*.png`, `code_stars_*.png` und `weekly_trophy.png`
sind wegen der Recraft-Rahmen/Medaillen FAL-1.0-Mischkompositionen (siehe
2.5). Die folgenden Dateien sind eigene Arbeiten und stehen unter MIT:

- `assets/ui/animals/**`
- `assets/ui/pictures/**`
- `assets/ui/minigames/sprites/**` (handgezeichnete Mini-Game-Sprites inkl. Zeituhren `item_clock.png`/`item_clock_rare.png`; Originale unter `source/` nicht im Build; Cover und Hintergründe unter `assets/ui/minigames/` stehen weiterhin unter FAL)
- `assets/mascot/fill_cheer.png`, `fill_idle.png`, `fill_back.png`,
  `assets/mascot/hd/fill_cheer.png`, `hd/fill_idle.png`, `hd/fill_back.png`,
  `assets/mascot/source/fill_cheer_drawn_original.png`,
  `source/fill_idle_drawn_original.png`, `source/fill_back_drawn_original.png`
  und `assets/ui/home/fill_standard_drawn.png` (handgezeichnete
  Fill-Posen vom Projektauftraggeber, 22.12.2026; Details
  `ASSET_PROVENANCE.md`, Hinweis 22.12.2026)
- `assets/ui/source/*_drawn_original.png` (handgezeichnete Originale; die dort ebenfalls liegenden Recraft-Quellen `*.jpg` und `*_recraft_original.png` stehen unter FAL)
- Die vier von **Dante Filippello** handgezeichneten Sticker-Motive
  `assets/ui/source/laptop_sticker_drawn_original.png`,
  `box_sticker_drawn_original.png`, `sonne_sticker_drawn_original.png` und
  `tippi_drawn_original.png` (Originale `assets/scan/scan0005/laptopSticker.png`,
  `boxSticker.png`, `sonneSticker.png`, `tippi.png`; Copyright (c) 2026
  Dante Filippello, **MIT**). Sie werden in den Sticker-Kompositionen
  `set_code_k0`, `set_code_k2`–`k4`, `mastery_code`, `code_stars_k1`–`k4`,
  `set_medien_k0`, `set_sach_k1` und `set_sach_k4` verwendet; die
  Sticker-PNGs selbst bleiben wegen der Recraft-Rahmen und -Medaillen
  FAL-1.0-Mischkompositionen (siehe 2.5)
- `assets/ui/place/**` (davon die Schneemann-Teile `assets/ui/place/snowman/{arms,ball_bottom,ball_middle,head,hat,nose}.png` und die Organe-Teile `assets/ui/place/organs/{brain,heart,lungs,stomach}.png` seit 22.12.2026 handgezeichnet; Originale `assets/ui/source/schneemann_*_drawn_original.png` und `assets/ui/source/organ_*_drawn_original.png`; die Boards und die übrigen Puzzle-Teile, u. a. `intestines.png`, bleiben deterministisch mit `tools/generate_place_assets.py` erzeugt)
- `assets/ui/profile/**`
- `assets/alt/ui/subjects/**`
- `assets/ui/icon_*.png`, `assets/ui/icon_app*.png`,
  `assets/alt/ui/icon_*.png`, `assets/alt/ui/logo_fill.png`
  (davon `assets/ui/icon_stern_gezeichnet.png`: handgezeichnet von
  Antonino Filippello; `assets/ui/icon_herz_gezeichnet.png`,
  `assets/ui/icon_gamepad_gezeichnet.png`,
  `assets/ui/icon_lock_gezeichnet.png`, `assets/ui/icon_zitrone_gezeichnet.png`,
  `assets/ui/icon_wissen_gezeichnet.png`,
  `assets/ui/icon_lektionen_gezeichnet.png`, `assets/ui/icon_check.png`,
  `assets/ui/icon_cross.png`, `assets/ui/icon_play.png`,
  `assets/ui/icon_play_white.png`, `assets/ui/icon_lock.png`,
  `assets/ui/icon_wiederholen_gezeichnet.png` und
  `assets/ui/home/icons/animated/{deutsch,englisch,mathe,sach,medien,code_small}.png`:
  handgezeichnet vom Projektauftraggeber; die frühere Herz-Fassung von
  Antonino Filippello liegt unter `assets/alt/ui/icon_herz_gezeichnet.png`)
- `store/icon-512.png` (eigener App-Icon-Export)
- `assets/alt/ui/home/icons/*.png` und `assets/alt/ui/home/icons/animated/**`
  (ältere flache und frühere animierte Wasserfarben-Fächer-Icons; die sechs
  aktiven handgezeichneten Icons unter `assets/ui/home/icons/animated/**`
  stehen unter MIT, siehe 2.2.1)
- `assets/ui/stickers/unlock_rays.png`
- `assets/shaders/sticker_new.gdshader`
- `assets/alt/ui/home/garden_bg.png`
- `assets/alt/ui/home/garden_foreground.png`
- `assets/alt/ui/home/location_*.png`
- `assets/ui/home/ornament_leaf.png`
- `assets/alt/ui/home/world/plate_*.png`
- `assets/ui/home/world/glow_soft.png`
- `assets/ui/home/world/brush_dab.png`
- `assets/alt/ui/home/world/nail_iron.png`
- `assets/alt/ui/home/world/shadow_soft.png`
- `assets/ui/fuehrerschein/icons/**`
- `assets/ui/fuehrerschein/badges/**`
- `assets/ui/fuehrerschein/node_current.png`
- `assets/ui/fuehrerschein/node_exam.png`
- `assets/ui/fuehrerschein/node_paper.png`
- `assets/ui/fuehrerschein/decor/leaf_sprig.png`
- `assets/ui/fuehrerschein/decor/flag_finish.png` (Handzeichnungs-Komposition aus Fahne + Wiese)
- `assets/ui/fuehrerschein/decor/nummernschild.png`
- `assets/ui/fuehrerschein/decor/node_glow.png`
- `assets/alt/ui/fuehrerschein/stamp_done.png`
- `assets/alt/ui/fuehrerschein/certificate_bg.png`
- `assets/ui/lessons/lesson_card.png` (eigene Pillow-Wasserfarben-Karte,
  `tools/generate_lesson_card.py`)
- `assets/alt/ui/fuehrerschein/play.png` (einfaches eigenes Icon; keine
  Recraft-Herkunft erkennbar; nicht im Build)
- `pixelart/**` (eigene Quellen/Alternativen, nicht im Build)
- alle übrigen `.aseprite`-Quellen unter `assets/ui/` bzw. `assets/alt/ui/`

Die eigene Pixelart ist mit Aseprite bzw. deterministischen
Pillow-Skripten erstellt. Für einzelne ältere PNGs ohne `.aseprite`-Quelle
(u. a. `icon_target`, `icon_bulb` sowie einzelne Medien-/Forschen-Bilder) ist
die Quelle noch nachzuziehen; sie sind eigene Arbeiten, siehe
`LICENSE_AUDIT.md`. Der Pinguin wurde aus einem PixelLab-Entwurf in Aseprite
neu gezeichnet; der Entwurf ist nicht Bestandteil der Auslieferung.

## 5. Schriften und Audio

- `assets/fonts/`: Noto Sans, Noto Sans Math, Noto Sans Symbols 2 – SIL OFL
  1.1 (`LICENSES/OFL-1.1.txt`).
- `assets/audio/animals/`: 17 Tierstimmen – CC0 1.0, Public Domain, CC BY
  3.0/4.0. Quellen und Urheber: `LICENSES/ANIMAL-SOUNDS.md` und
  `data/animal_sounds.json`.
- `assets/audio/sounds/`: 18 Geräusche – CC0 1.0. Quellen:
  `LICENSES/SOUNDS.md` und `data/animal_sounds.json`.
- `assets/audio/music/fill_study_loop.ogg`: eigener, vollständig
  synthetischer Lern-Loop – **MIT**, Copyright (c) 2026 Fill contributors.
  Erzeugt mit `tools/generate_study_music.py`; MIDI-Quelle unter
  `music_source/fill_study_loop.mid`; keine Samples. Details:
  `assets/audio/music/README.md`; Lizenztext: `LICENSES/MUSIC.md` und
  `assets/audio/music/LICENSE`.
- Soundeffekte: prozedural in `src/autoload/SFXManager.gd`, keine Samples.
- TTS/Piper: siehe `THIRD-PARTY-NOTICES.md`.

## 6. Nicht Teil der App

- `beispiel bilder/` (Gemini-Mockups) und `bug screenshots/`: nur Referenz,
  per `.gitignore` und Exportfilter ausgeschlossen; keine Weitergabe.
- `assets/alt/**` (Altbestand und nicht mehr genutzte Alternativen),
  `assets/ui/source/**` (handgezeichnete Originale und frühere Recraft-Quellen),
  `assets/ui/fuehrerschein/source/**`, `assets/ui/lessons/source/**`,
  `assets/ui/code/board/source/**`,
  `assets/ui/minigames/source/**`, `assets/ui/minigames/backgrounds/source/**`,
  `assets/mascot/source/**`: Quell-/Referenzbilder; per `.gdignore` bzw.
  Exportfilter aus dem Build ausgeschlossen. Die FAL gilt trotzdem für die
  Recraft-Dateien, solange sie im Repository liegen.
- `pixelart/**`: eigene Quellen/Alternativen, nicht im Build.
- `docs/*preview.jpg`: Dokumentations-Vorschauen; die gezeigten Kunst-Assets
  stehen unter der FAL.

## 7. KI-Transparenz

- Die Fill-Posen, Home-Bühnen, Führerschein- und Zertifikatsbilder wurden im
  Dezember 2026 mit Recraft auf einem **Basic-/Paid-Plan** erstellt. Modelle:
  `recraftv4_1_raster`, `image_edit` mit `nano_banana_pro` und
  `nano_banana_2p1` (externe Modelle über Recraft), `crisp_upscale`,
  `remove_background`, `erase_region`.
- Die Mini-Game-Hintergründe und die drei zusätzlichen Fill-Posen
  (`fill_flight`, `fill_run_side`, `fill_jump_side`) wurden im Dezember 2026
  im selben Lauf erzeugt; Credits und Einzelheiten stehen in
  `ASSET_PROVENANCE.md`.
- Die Assets sind KI-unterstützt. Eine spätere handgemalte Fassung ist
  möglich, aber nicht Voraussetzung für die Veröffentlichung; bis dahin gilt
  die FAL.
- Recraft kann Metadaten/Watermarks einbetten. Die Original-Downloads werden
  aufbewahrt; vorhandene Metadaten nicht entfernen.
- Für `nano_banana_pro` können zusätzlich die Bedingungen des
  Drittanbieters gelten. Vor einer kommerziellen Veröffentlichung prüfen;
  Details in `ASSET_PROVENANCE.md`.

## 8. Neues Asset hinzufügen

1. **Eigene Pixelart** → MIT; wenn möglich `.aseprite`-Quelle danebenlegen.
2. **Recraft/KI** → FAL; hier mit Modell, Datum und Credits eintragen.
3. **Fremdmaterial** → `THIRD-PARTY-NOTICES.md` und `LICENSES/` ergänzen.
4. **Vom Auftraggeber geliefert** → separate Freigabe; nicht ohne Erlaubnis
   unter die FAL stellen.
5. **Nicht ausliefern:** `candidates/`, `source/` und Referenzbilder.

## 9. Prüfung

- `LICENSES/FILL-ART-LICENSE-1.0.txt` und diese Datei sind über
  `LICENSES/*` in jedem Build enthalten.
- `src/core_ui/CreditsView.gd` listet beide unter „Lizenztexte“.
- `tools/check_credits.gd` prüft den Lizenz-/Credits-Bildschirm.
- `export_presets.cfg` schließt `assets/alt/*` sowie die aktiven Quellordner
  (`assets/ui/fuehrerschein/source/*`, `assets/ui/lessons/source/*`,
  `assets/ui/code/board/source/*`,
  `assets/ui/stickers/source/*`, `assets/mascot/source/*`,
  `assets/ui/minigames/source/*`, `assets/ui/minigames/backgrounds/source/*`)
  und die aktiven Home-Generator-Eingaben aus dem Build aus.
