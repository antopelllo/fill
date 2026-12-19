# Kunst-Assets und Lizenzen

**Stand:** 14.12.2026

Diese Datei ist die vollständige Übersicht über die Kunst-Assets in Fill. Sie
ergänzt `LICENSE`, `NOTICE`, `THIRD-PARTY-NOTICES.md` und
`ASSET_PROVENANCE.md`. Der Quellcode bleibt MIT; die mit Recraft erstellten
Kunst-Assets stehen unter der **Fill Art License 1.0** (FAL 1.0).

## 1. Lizenzgruppen

| Gruppe | Lizenz | Wo |
|---|---|---|
| Quellcode, eigene Pixelart, Texte | **MIT** | `LICENSE` |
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

### 2.1 Fill-Maskottchen

- `assets/mascot/*.png`
- `assets/mascot/hd/*.png`
- `assets/mascot/**/*.json` (Pixel-/Metadaten der Wasserfarben-Serie)
- `assets/ui/home/fill_cheer_watercolor.png`
- `assets/ui/home/candidates/fill_point_watercolor.png`
- `assets/mascot/fill_flight.png` (Flugpose mit Jetpack)
- `assets/mascot/fill_run_side.png` (Seitenlaufpose)
- `assets/mascot/fill_jump_side.png` (Sprungpose)

Herkunft: Recraft `image_edit` (Modell `nano_banana_pro`) aus der vom
Projektauftraggeber gelieferten Wasserfarben-Referenz, freigestellt mit
`remove_background`. Die **`.aseprite`-Dateien** unter `assets/mascot/` sind
die Arbeitsquellen der aktuellen Wasserfarben-Serie und damit ebenfalls FAL;
die früheren Pixelart-Posen sind nur noch in der Git-Historie erhalten.

**Freigabe:** Die Weitergabe der aus der gelieferten Referenz abgeleiteten
Posen unter der FAL setzt die schriftliche Freigabe des Auftraggebers voraus
(Bearbeitung, Weitergabe, kommerzielle Nutzung). Siehe `ASSET_PROVENANCE.md`.

### 2.2 Home-Bühnen und Kandidaten

- `assets/ui/home/home_bg_garden.webp`
- `assets/ui/home/home_bg_garden2.png` (PNG-Export derselben Bühne; nicht im
  Build)
- `assets/ui/home/home_bg_garden_baked.webp`
- `assets/ui/home/home_bg_garden_mainmenu.webp`
- `assets/ui/home/home_bg_garden_mainmenu_baked.webp`
- `assets/ui/home/home_bg_garden_mainmenu_bleed.webp` (Rand mit Recraft
  weitergemalt, `tools/generate_home_painted_bleed.py`)
- `assets/ui/home/source/mainmenu_outpaint_recraft.webp`,
  `assets/ui/home/source/mainmenu_outpaint_input.webp` (nicht im Build)
- `assets/ui/home/garden_bg_watercolor.webp`
- `assets/ui/home/candidates/garden_bg_watercolor_b.webp`
- `assets/ui/home/candidates/home_bg_garden_signs_blank.webp`
- `assets/ui/home/candidates/home_bg_garden_signs_blank_with_cta.webp`
- `assets/ui/home/candidates/sach_fallen_log_sign_blank.png`
- `assets/ui/home/sign_frame_wood.png`

- `assets/ui/icon_lektionen_gezeichnet.png`,
  `assets/ui/icon_wiederholen_gezeichnet.png` (Recraft `image_edit` im Stil
  der handgezeichneten Leisten-Icons; Rohbilder unter `assets/ui/source/`)

Herkunft: Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook`,
`image_edit` (`nano_banana_pro`, für Rand und Leisten-Icons `nano_banana_2p1`)
und eigene Kompositionen
(`tools/generate_home_baked_stage.py`,
`tools/generate_home_mainmenu_stage.py`). Die Baked Stages enthalten
zusätzlich den vom Auftraggeber gelieferten Limonadenstand (siehe Abschnitt 3).

### 2.2.1 Animierte Home-Fächer-Icons

- `assets/ui/home/icons/animated/*.png`
- `assets/ui/home/icons/animated/source/*`

Herkunft: Recraft `generate_image` (`recraftv4_1_raster`, eigener Stil
`Fill Watercolor Storybook`), Freistellung mit `remove_background`, danach
eigene Pillow-Nachbearbeitung (Zuschnitt, Farb-/Kontrastanhebung, Skalierung).
9 Generierungen und 8 Freisteller (26 Credits) inklusive verworfener
Roboterkopf-Variante und Code-Zahnrad-Alternative. Die aktiven Icons zeigen
Buch, Abakus, Globus mit Sprechblase, Lupe mit Pflanze, Laptop mit `</>` und
Kamera. Als Alternativen liegen zusätzlich ein Code-Zahnrad und ein
Zahnrad-mit-Cursor im selben Ordner. Lizenz: FAL 1.0.

### 2.3 Welt-Requisiten und abgeleitete Layer

- `assets/ui/home/world/button_code.png`
- `assets/ui/home/world/button_code_wall.png`
- `assets/ui/home/world/button_deutsch.png`
- `assets/ui/home/world/button_englisch.png`
- `assets/ui/home/world/button_mathe.png`
- `assets/ui/home/world/button_mathe_long.png`
- `assets/ui/home/world/button_medien.png`
- `assets/ui/home/world/button_sach.png`
- `assets/ui/home/world/cta_weiter.png`
- `assets/ui/home/world/shadow_code_wall.png`
- `assets/ui/home/world/shadow_deutsch.png`
- `assets/ui/home/world/shadow_englisch.png`
- `assets/ui/home/world/shadow_medien.png`
- `assets/ui/home/world/foreground_flowers_left.png`
- `assets/ui/home/world/foreground_flowers_right.png`
- `assets/ui/home/world/foreground_flowers_right_side.png`
- `assets/ui/home/world/foreground_lemons_left.png`

Herkunft: Recraft-Requisiten. `button_mathe_long.png`, `shadow_*` und
`foreground_*` sind Pillow-Ableitungen aus diesen Assets
(`tools/generate_home_world_layers.py`) und daher ebenfalls FAL.

### 2.4 Führerschein und Zertifikat

- `assets/ui/fuehrerschein/bg_journey_code.webp`
- `assets/ui/fuehrerschein/bg_journey_medien.webp`
- `assets/ui/fuehrerschein/source/bg_journey_code_plants.webp`
- `assets/ui/fuehrerschein/source/bg_journey_medien_plants.webp`
- `assets/ui/fuehrerschein/background_code.webp` (frühere Fassung, nicht aktiv)
- `assets/ui/fuehrerschein/background_medien.webp` (frühere Fassung, nicht aktiv)
- `assets/ui/fuehrerschein/certificate_bg_code.webp`
- `assets/ui/fuehrerschein/certificate_bg_medien.webp`
- `assets/ui/fuehrerschein/certificate_bg_recraft.png` (Fallback)
- `assets/ui/fuehrerschein/certificate_seal.png`
- `assets/ui/fuehrerschein/emblem_code.png`
- `assets/ui/fuehrerschein/emblem_medien.png`
- `assets/ui/fuehrerschein/emblem_code_gray.png`
- `assets/ui/fuehrerschein/emblem_medien_gray.png`
- `assets/ui/fuehrerschein/node_current.png`
- `assets/ui/fuehrerschein/node_done.png`
- `assets/ui/fuehrerschein/node_exam.png`
- `assets/ui/fuehrerschein/node_paper.png`
- `assets/ui/fuehrerschein/decor/flag_finish.png`
- `assets/ui/fuehrerschein/cta_button.png` (nicht aktiv)

Herkunft: Recraft `recraftv4_1_raster`, `image_edit` (`nano_banana_pro`),
`crisp_upscale`, `remove_background`, `erase_region`. Die Knotenbasen und die
grauen Embleme sind Pillow-Ableitungen aus den Recraft-Assets.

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
zusammen 48 Credits) und `remove_background` (6 Credits). Die 40 fertigen
Sticker komponiert `tools/generate_sticker_assets.py` deterministisch aus
diesen Recraft-Basen und den bestehenden Fach-Icons. Der Gold-Shader für
neue Sticker ist eigenes MIT-Asset.

### 2.6 Meine Lektionen

- `assets/ui/lessons/lesson_room.webp`
- `assets/ui/lessons/lesson_room_bleed.webp`
- `assets/ui/lessons/source/lesson_room_recraft_a.webp`
- `assets/ui/lessons/source/lesson_room_recraft_b.webp`

Herkunft: Recraft `recraftv4_1_raster` im Stil `Fill Watercolor Storybook`
(zwei Entwürfe, 4 Credits); der erste Entwurf wurde mit Pillow/Lanczos auf
2560×1440 gebracht, der Bleed-Rand mit `tools/generate_screen_bleed.py`
erzeugt. Kein Text, keine UI, keine Karten im Hintergrund. Details:
`assets/ui/lessons/README.md`.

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
- `assets/ui/home/garden_bg_watercolor.webp` und
  `assets/ui/home/candidates/garden_bg_watercolor_b.webp` basieren auf einer
  gelieferten Orientierungskarte und wurden mit Recraft bearbeitet. Die
  Recraft-Bearbeitung ist in 2.2 als FAL gelistet; die zugrunde liegende
  gelieferte Karte braucht zusätzlich die Client-Freigabe.

Diese Dateien sind **nicht automatisch** unter der FAL. Für die Weitergabe
unter der FAL braucht es die schriftliche Freigabe des Auftraggebers
(Bearbeitung, Weitergabe, kommerzielle Nutzung). Der Nachweis ist in
`ASSET_PROVENANCE.md` zu dokumentieren; ohne Freigabe bleiben sie von der FAL
ausgenommen.

## 4. MIT-Assets (eigene Pixelart und deterministische Grafiken)

**Nicht MIT:** `assets/mascot/**/*.png`, `assets/mascot/**/*.json` und
`assets/mascot/**/*.aseprite` stehen unter der FAL (siehe 2.1). Die folgenden
Dateien sind eigene Arbeiten und stehen unter MIT:

- `assets/ui/animals/**`
- `assets/ui/pictures/**`
- `assets/ui/place/**`
- `assets/ui/subjects/**`
- `assets/ui/profile/**`
- `assets/ui/icon_*.png`, `assets/ui/icon_app*.png`, `assets/ui/logo_fill.png`
  (davon `assets/ui/icon_herz_gezeichnet.png` und
  `assets/ui/icon_stern_gezeichnet.png`: handgezeichnet von
  Antonino Filippello; `assets/ui/icon_gamepad_gezeichnet.png` und
  `assets/ui/icon_lock_gezeichnet.png`: handgezeichnet vom
  Projektauftraggeber; ausgenommen `assets/ui/icon_lektionen_gezeichnet.png`
  und `assets/ui/icon_wiederholen_gezeichnet.png`, siehe unten)
- `store/icon-512.png` (eigener App-Icon-Export)
- `assets/ui/home/icons/*.png` (ältere flache Fächer-Icons; die animierten
  Wasserfarben-Icons unter `assets/ui/home/icons/animated/**` stehen unter
  der FAL, siehe 2.2.1)
- `assets/ui/stickers/unlock_rays.png`
- `assets/shaders/sticker_new.gdshader`
- `assets/ui/home/garden_bg.png`
- `assets/ui/home/garden_foreground.png`
- `assets/ui/home/location_*.png`
- `assets/ui/home/ornament_leaf.png`
- `assets/ui/home/world/plate_*.png`
- `assets/ui/home/world/glow_soft.png`
- `assets/ui/home/world/brush_dab.png`
- `assets/ui/home/world/nail_iron.png`
- `assets/ui/home/world/shadow_soft.png`
- `assets/ui/fuehrerschein/icons/**`
- `assets/ui/fuehrerschein/badges/**`
- `assets/ui/fuehrerschein/decor/leaf_sprig.png`
- `assets/ui/fuehrerschein/decor/node_glow.png`
- `assets/ui/fuehrerschein/stamp_done.png`
- `assets/ui/fuehrerschein/certificate_bg.png`
- `assets/ui/lessons/lesson_card.png` (eigene Pillow-Wasserfarben-Karte,
  `tools/generate_lesson_card.py`)
- `assets/ui/fuehrerschein/play.png` (einfaches eigenes Icon; keine
  Recraft-Herkunft erkennbar; nicht im Build)
- `pixelart/**` (eigene Quellen/Alternativen, nicht im Build)
- alle übrigen `.aseprite`-Quellen unter `assets/ui/`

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
- `assets/ui/home/candidates/**`, `assets/ui/fuehrerschein/source/**`,
  `assets/ui/lessons/source/**`, `assets/ui/minigames/source/**`,
  `assets/ui/minigames/backgrounds/source/**`, `assets/mascot/source/**`,
  `assets/ui/home/home_bg_garden2.png` und
  `assets/ui/fuehrerschein/play.png`: Quell-/Referenzbilder; per Exportfilter
  aus dem Build ausgeschlossen. Die FAL gilt trotzdem für die Recraft-Dateien,
  solange sie im Repository liegen.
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
- `export_presets.cfg` schließt `assets/ui/home/candidates/*`,
  `assets/ui/home/home_bg_garden2.png`, `assets/ui/fuehrerschein/source/*`
  und `assets/ui/fuehrerschein/play.png` aus.
