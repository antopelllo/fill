# Herkunftsnachweis für Medien und Inhalte

**Stand:** 01.01.2027 (App 1.0.0)

Dieses Dokument belegt die Herkunft der Grafiken, Klänge, Schriften und Texte
in Fill. Alle Bilder, die eigene Musik, die eigenen Sounds und die
Lerninhalte sind eigene Arbeiten von Antonino Filippello unter
**CC BY-NC-SA 4.0** (© 2026-2027 Antonino Filippello,
`LICENSES/CC-BY-NC-SA-4.0.txt`); der Quellcode und die Generator-Skripte in
`tools/` stehen unter MIT (`LICENSE`). Kurzfassung und Lizenzgruppen:
`LICENSES/ART-ASSETS.md`; Fremdkomponenten: `THIRD-PARTY-NOTICES.md`.

## 1. Handzeichnungen

Die Handzeichnungen stammen von Antonino Filippello. Die Papiervorlagen
wurden gescannt; die Scans liegen lokal unter `assets/scan/` (gitignoriert,
nicht im Repo, nicht im Build). Aufbereitung: freistellen (Papier bzw.
weißer Hintergrund entfernt), auf den Inhalt zuschneiden, per Lanczos
(premultipliziert) verkleinern, transparenter Rand, Import mit Mipmaps.
Freigestellte Vollauflösungen für die Werkzeuge liegen in den
`source/`-Ordnern (nicht im Build).

Fünf Sticker-Motive (Laptop, Lautsprecherbox, Sonne, Tipi, Bildschirm-Mann)
und die seltene Zeituhr im Fill Catcher (`assets/ui/minigames/sprites/item_clock_rare.png`)
hat **Dante Filippello** gezeichnet: **© 2026 Dante Filippello, CC BY-NC-SA 4.0**.

## 2. Asset-Gruppen

Lizenz aller Zeilen: **CC BY-NC-SA 4.0** (Motive von Dante
Filippello mit seinem Vermerk). Genannte Skripte und Shader sind Code (MIT).

| Gruppe | Pfad | Herkunft | Werkzeug / Quelle | Lizenz |
|---|---|---|---|---|
| Fill-Maskottchen (11 Posen, 7 davon auch 512 px) | `assets/mascot/`, `assets/mascot/hd/` | Handzeichnung | Originale `assets/mascot/source/`; `assets/mascot/README.md` | CC BY-NC-SA 4.0 |
| Fill-Standard-Pose (Hauptmenü) | `assets/ui/home/fill_standard_drawn.png` | Handzeichnung | – | CC BY-NC-SA 4.0 |
| Garten „Mein Heft“ | `assets/ui/home/hand/home_bg_hand.webp` | Handzeichnung, ausgemalt | Scan `scan0031`; `assets/ui/home/README.md` | CC BY-NC-SA 4.0 |
| Fächer-Icons | `assets/ui/home/icons/animated/` | Handzeichnung | – | CC BY-NC-SA 4.0 |
| Blattornament | `assets/ui/home/ornament_leaf.png` | Handzeichnung | – | CC BY-NC-SA 4.0 |
| Leisten- und UI-Icons (gezeichnet) | `assets/ui/icon_*_gezeichnet.png`, `icon_bulb.png`, `icon_coin.png`, `icon_home.png`, `icon_speaker.png`, `icon_check.png`, `icon_cross.png`, `icon_play*.png`, `icon_lock.png` | Handzeichnung | – | CC BY-NC-SA 4.0 |
| Sammel-Sticker (44) | `assets/ui/stickers/set_*`, `grade_k*`, `mastery_*`, `code_stars_k*` | aus Handzeichnungen komponiert, Klassen-Schildchen mit Pillow | `tools/generate_sticker_assets.py`; Motive `assets/ui/source/`, Fill-Posen `assets/mascot/source/`; `assets/ui/stickers/README.md` | CC BY-NC-SA 4.0; 5 Motive © 2026 Dante Filippello |
| Wochen-Trophäen | `assets/ui/stickers/weekly_trophy.png`, `weekly_trophy_alt.png` | Handzeichnung (Scan `scan0037`) | Quellen `assets/ui/stickers/source/`; `tools/generate_sticker_assets.py` | CC BY-NC-SA 4.0 |
| Freischalt-Strahlen | `assets/ui/stickers/unlock_rays.png` | prozedural | Pillow | CC BY-NC-SA 4.0 |
| Stickerbuch | `src/core_ui/StickerAlbum.gd`, `src/core_ui/stickerbook/`, `assets/shaders/sticker_*.gdshader`, `stickerbook_cover.gdshader` | im Code gezeichnet; austauschbar durch Zeichnungen | `assets/ui/stickerbook/README.md`, `assets/ui/stickers/drawn/README.md` | CC BY-NC-SA 4.0 |
| Minigame-Sprites | `assets/ui/minigames/sprites/` | Handzeichnung | `assets/ui/minigames/sprites/README.md` | CC BY-NC-SA 4.0 |
| Minigame-Cover | `assets/ui/minigames/covers/` | Aufnahmen aus dem Spiel (gezeichnete Sprites + Karo-Himmel) | `tools/capture_minigame_covers.gd` | CC BY-NC-SA 4.0 |
| Minigame-Himmel und -Boden | `assets/shaders/game_paper.gdshader`, `src/minigames/shared/` | im Code gezeichnet | – | CC BY-NC-SA 4.0 |
| Führerschein: Stationen, Teile der Icons/Badges/Deko | `assets/ui/fuehrerschein/node_*.png`, `icons/`, `badges/`, `decor/` | teils Handzeichnung, teils Pillow | `tools/generate_fuehrerschein_icons.py` (überspringt Handzeichnungen); `assets/ui/fuehrerschein/README.md` | CC BY-NC-SA 4.0 |
| Führerschein-Reise und Zertifikat | `src/core_ui/Fuehrerschein*.gd`, `JourneyDecor.gd`, `CertificateEmblem.gd`, `CertificateView.gd`, `assets/shaders/card_shine.gdshader` | im Code gezeichnet (Heft-Look) | – | CC BY-NC-SA 4.0 |
| FillCode-Spielfeld | `src/subjects/fill_code/CodeBoardArt.gd`, `CodeStyle.gd`; Schlüssel `assets/ui/code/drawn/key.png` | im Code gezeichnet; Schlüssel Handzeichnung | `assets/ui/code/README.md` | CC BY-NC-SA 4.0 |
| Heft-/Karopapier-Look | `src/core_ui/` (u. a. `HubDecor.gd`, `home/`, `MyLessonsView.gd`), `assets/shaders/` | im Code gezeichnet | – | CC BY-NC-SA 4.0 |
| Bildbibliothek und Tiere (159 Bilder) | `assets/ui/pictures/`, `assets/ui/animals/` | eigene Pixelart; einzelne Motive Handzeichnung | `.aseprite`-Quellen daneben, `data/picture_index.json`; Essen: `tools/generate_essen_assets.py` | CC BY-NC-SA 4.0 |
| Pinguin | `assets/ui/animals/pinguin.png` | eigene Pixelart, in Aseprite gezeichnet | `.aseprite`-Quelle | CC BY-NC-SA 4.0 |
| Platz-/Puzzle-Grafiken | `assets/ui/place/` | Boards und Teile mit Pillow; Schneemann- und Organe-Teile Handzeichnung | `tools/generate_place_assets.py` | CC BY-NC-SA 4.0 |
| Avatare (300 Presets + Baukasten) | `assets/ui/profile/avatars/`, `assets/ui/profile/avatar_*.png` | eigene Pixelart, deterministisch | `tools/generate_avatars.lua`, `tools/validate_avatars.lua`; `assets/ui/profile/avatars/README.md` | CC BY-NC-SA 4.0 |
| Pixelart-Icons, App-Icon | `assets/ui/icon_{calendar,lemon,parent,trophy}.png` mit `.aseprite`, `assets/ui/icon_app.aseprite`, `icon_app_192.png`, `store/icon-512.png` | eigene Pixelart | Aseprite | CC BY-NC-SA 4.0 |
| Deko Hauptmenü | `assets/ui/home/world/glow_soft.png`, `brush_dab.png` | prozedural | Pillow | CC BY-NC-SA 4.0 |
| Wimmelwelt-Szenen | `assets/wimmel/` | Handzeichnung | siehe Abschnitt 3 | CC BY-NC-SA 4.0 |
| Store-Grafiken | `store/feature-graphic-1024x500.png`, `store/itch-cover-630x500.png` | Komposition aus Zitronengarten, `assets/mascot/hd/fill_cheer.png` und Noto Sans | `tools/generate_store_graphics.py` | CC BY-NC-SA 4.0 (Schrift OFL) |
| Screenshots | `store/screenshots/` = `docs/screenshots/` | Aufnahmen aus der App | `tools/_shot_product.gd` | CC BY-NC-SA 4.0 |
| Vorstellungsvideo | `store/video/fill-promo-1080p.mp4` (nicht im Git) | App-Aufnahmen, Musik `minigame_jump_loop.ogg` | `tools/make_promo_video.sh`, `tools/_promo_video.gd` | CC BY-NC-SA 4.0 (Schrift OFL) |

## 3. Wimmelwelt

**„Im Zitronengarten“** (Vorschule)

- Laufzeit: `assets/wimmel/scenes/zitronengarten.webp` (Linienzeichnung,
  2560×1822) und `zitronengarten_color.webp` (ausgemalte Fassung, gleiche
  Größe und Lage; das Bild färbt sich beim Finden ein); Vorschau
  `assets/wimmel/thumbs/zitronengarten.webp`.
- Originale: `assets/wimmel/source/zitronengarten_drawn_original.webp` und
  `zitronengarten_color_original.webp` (per `.gdignore` nicht im Build).
- Lokale Quelle (gitignoriert): Scans `assets/scan/scan0029` (Linien) und
  `assets/scan/scan0031` (ausgemalt; derselbe Garten wie im Hauptmenü).
- Aufbereitung: `tools/prepare_wimmel_drawing.py zitronengarten` (Zuschnitt,
  Papier weiß) und `--color <scan>` (Ausrichtung der Farbfassung an den
  Linien). Szenendaten: `data/wimmel/scenes/zitronengarten.json`
  (17 Suchziele, 4 Aufträge).

**„Medienwerkstatt“** (Klasse 3)

- Laufzeit: `assets/wimmel/scenes/medien.webp` (2560×1534, Schwarz-Weiß);
  Vorschau `assets/wimmel/thumbs/medien.webp` (512×286).
- Original: `assets/wimmel/source/medien_drawn_original.webp`; lokale
  Quelle Scan `assets/scan/scan0039` (gitignoriert).
- Aufbereitung: `tools/prepare_wimmel_drawing.py medien`; Szenendaten
  `data/wimmel/scenes/medien.json` (16 Suchziele).

Die Szenen Hafen, Wald, Stadt und Klima stehen im Katalog
(`data/wimmel/catalog.json`) als „Coming soon“ ohne Bild.

## 4. Audio, Schriften, Sprachausgabe

| Bereich | Pfad | Herkunft | Lizenz / Nachweis |
|---|---|---|---|
| Lern-Musik | `assets/audio/music/fill_study_loop.ogg` | eigene synthetische Produktion, keine Samples; `tools/generate_study_music.py`, MIDI `music_source/` | CC BY-NC-SA 4.0, `LICENSES/MUSIC.md` |
| Mini-Game-Musik und -Sounds | `assets/audio/music/minigame_*_loop.ogg`, `assets/audio/minigames/mg_*.ogg` (21) | eigene synthetische Produktion, in Ardour 9 gemischt; `tools/generate_minigame_audio.py` | CC BY-NC-SA 4.0, `LICENSES/MUSIC.md` |
| FillCode-Töne | `assets/audio/code/code_*.ogg` (18) | eigene synthetische Produktion; `tools/generate_code_audio.py` | CC BY-NC-SA 4.0, `LICENSES/MUSIC.md` |
| Tierstimmen | `assets/audio/animals/` (17) | BigSoundBank, Wikimedia Commons | CC0 / PD / CC BY, `LICENSES/ANIMAL-SOUNDS.md`, `data/animal_sounds.json` |
| Geräusche | `assets/audio/sounds/` (18) | BigSoundBank | CC0, `LICENSES/SOUNDS.md` |
| Wimmel-Suchgeräusche | `assets/audio/wimmel/` (16) + Wiederverwendungen | BigSoundBank, Wikimedia Commons | CC0 / CC BY-SA / PD, `LICENSES/WIMMEL_SOUNDS.md` |
| Übrige Soundeffekte | `src/autoload/SFXManager.gd` | prozedural im Code | Code MIT |
| Schriften | `assets/fonts/` | Noto Sans, Noto Sans Math, Noto Sans Symbols 2 | SIL OFL 1.1, `LICENSES/OFL-1.1.txt` |
| Sprachausgabe | `assets/tts/web/`, `tools/fetch_piper.sh` | Piper (MIT), espeak-ng (GPLv3+, nur Web), Stimmen | `THIRD-PARTY-NOTICES.md`, `LICENSES/TTS-VOICES.md`, `LICENSES/SOURCE-OFFER.md` |
| Lehrtexte und Aufgaben | `data/` (u. a. `data/lessons/`) | eigene Formulierungen | CC BY-NC-SA 4.0; Marken-Check `tools/check_brands.py` |

## 5. Nicht Teil der App

- `assets/scan/` (Scans): lokal, gitignoriert.
- `assets/ui/source/`, `assets/mascot/source/`, `assets/ui/stickers/source/`,
  `assets/wimmel/source/`: Originale für die Werkzeuge (per `.gdignore` bzw.
  Exportfilter nicht im Build).
- `store/`, `docs/`, `tools/`, `music_source/`: nicht im Build.
- `beispiel bilder/`, `bug screenshots/`: Referenzen, per `.gitignore` und
  Exportfilter ausgeschlossen.

## 6. Prüfungen vor Veröffentlichung

- [ ] `tools/run_checks.sh` ohne Fehler (u. a. `check_repo_hygiene.py`,
      `check_docs_sync.py`, `check_animal_sounds.py`, `validate_wimmel.py`,
      `check_brands.py`, `check_credits.gd`).
- [ ] `LICENSE`, `NOTICE`, `THIRD-PARTY-NOTICES.md` und `LICENSES/` liegen in
      jeder Auslieferung und sind unter **Elternbereich → Über Fill &
      Lizenzen** lesbar.
- [ ] Neue Assets sind in `LICENSES/ART-ASSETS.md` und hier eingetragen.
