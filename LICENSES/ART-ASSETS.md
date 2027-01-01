# Kunst-Assets und Lizenzen

**Stand:** 01.01.2027

Alle Bilder in Fill sind eigene Arbeiten von Antonino Filippello und stehen
unter **CC BY-NC-SA 4.0** (© 2026-2027 Antonino Filippello,
`LICENSES/CC-BY-NC-SA-4.0.txt`). Ausnahme mit eigenem Vermerk: fünf
Sticker-Motive von Dante Filippello (Abschnitt 2). Der Quellcode steht unter
MIT (`LICENSE`). Ausführlicher Herkunftsnachweis: `ASSET_PROVENANCE.md`.

Namensnennung: „Fill“ von Antonino Filippello,
https://github.com/antopelllo/fill – CC BY-NC-SA 4.0.

## 1. Lizenzgruppen

| Gruppe | Lizenz | Lizenztext |
|---|---|---|
| Quellcode (`src/`, `tools/`, `creator/`, `fdroid/`, Shader) | **MIT** | `LICENSE` |
| Alle Bilder (Abschnitte 2–5) | **CC BY-NC-SA 4.0** | `LICENSES/CC-BY-NC-SA-4.0.txt` |
| Eigene Musik und Sounds | **CC BY-NC-SA 4.0** | `LICENSES/MUSIC.md` |
| Lerninhalte in `data/` | **CC BY-NC-SA 4.0** | `LICENSES/CC-BY-NC-SA-4.0.txt` |
| Noto Sans, Noto Sans Math, Noto Sans Symbols 2 | SIL OFL 1.1 | `LICENSES/OFL-1.1.txt` |
| Tierstimmen | CC0 / Public Domain / CC BY | `LICENSES/ANIMAL-SOUNDS.md` |
| Geräusche | CC0 1.0 | `LICENSES/SOUNDS.md` |
| Wimmel-Suchgeräusche | CC0 / CC BY-SA / Public Domain | `LICENSES/WIMMEL_SOUNDS.md` |
| Godot Engine | MIT | `LICENSES/MIT-Godot.txt` |
| Sprachausgabe (Piper, Web-TTS / espeak-ng nur Web) | MIT / GPLv3+ | `THIRD-PARTY-NOTICES.md` |

## 2. Handzeichnungen (gescannt und digitalisiert)

Gezeichnet von Antonino Filippello. Fünf Sticker-Motive (Laptop,
Lautsprecherbox, Sonne, Tipi, Bildschirm-Mann) und die seltene Zeituhr im
Fill Catcher (`assets/ui/minigames/sprites/item_clock_rare.png`) zeichnete
Dante Filippello:
**© 2026 Dante Filippello, CC BY-NC-SA 4.0**.

- Fill-Maskottchen: `assets/mascot/` (11 Posen), `assets/mascot/hd/`,
  `assets/ui/home/fill_standard_drawn.png`
- Hauptmenü „Mein Heft“, Garten: `assets/ui/home/hand/home_bg_hand.webp`
- Fächer-Icons: `assets/ui/home/icons/animated/`
- Leisten-Icons: `assets/ui/icon_*_gezeichnet.png` sowie u. a.
  `icon_bulb.png`, `icon_coin.png`, `icon_home.png`, `icon_speaker.png`
- Blattornament: `assets/ui/home/ornament_leaf.png`
- Sammel-Sticker: `assets/ui/stickers/` (aus Handzeichnungen komponiert mit
  `tools/generate_sticker_assets.py`, Schildchen mit Pillow gezeichnet)
- Wochen-Trophäen: `assets/ui/stickers/weekly_trophy.png`,
  `weekly_trophy_alt.png`
- Minigame-Sprites: `assets/ui/minigames/sprites/`
- Führerschein: Stationen `assets/ui/fuehrerschein/node_*.png`, Teile von
  `icons/`, `badges/` und `decor/`
- FillCode-Schlüssel: `assets/ui/code/drawn/key.png`
- Bildbibliothek: einzelne Motive in `assets/ui/pictures/`; Puzzle-Teile
  Schneemann und Organe in `assets/ui/place/`
- Wimmelwelt „Im Zitronengarten“ (Vorschule):
  `assets/wimmel/scenes/zitronengarten.webp` (Linien),
  `zitronengarten_color.webp` (ausgemalt, färbt sich beim Finden ein),
  `assets/wimmel/thumbs/zitronengarten.webp`
- Wimmelwelt „Medienwerkstatt“ (Klasse 3):
  `assets/wimmel/scenes/medien.webp`, `assets/wimmel/thumbs/medien.webp`

## 3. Eigene Pixelart

- Bildbibliothek und Tiere: `assets/ui/pictures/`, `assets/ui/animals/`
  (159 Bilder, `data/picture_index.json`), `.aseprite`-Quellen daneben;
  Essen-Motive mit `tools/generate_essen_assets.py`
- Avatare: `assets/ui/profile/avatars/` (300 Presets + Baukasten,
  `tools/generate_avatars.lua`) und `assets/ui/profile/avatar_*.png`
- Icons: `assets/ui/icon_{calendar,lemon,parent,trophy}.png` mit
  `.aseprite`-Quelle, App-Icon `assets/ui/icon_app.aseprite`,
  `store/icon-512.png`

## 4. Im Code oder mit Pillow gezeichnet

Die Skripte und Shader sind Code (MIT); die erzeugten Bilder stehen unter
CC BY-NC-SA 4.0.

- Heft-/Karopapier-Look (Hauptmenü, Lektionen, Stickerbuch, Minigames):
  `src/core_ui/`, `assets/shaders/`
- Führerschein-Reise und Zertifikat: `src/core_ui/Fuehrerschein*.gd`,
  `CertificateView.gd`; Icons/Badges `tools/generate_fuehrerschein_icons.py`
- FillCode-Spielfeld: `src/subjects/fill_code/CodeBoardArt.gd`
- Platz-/Puzzle-Grafiken: `assets/ui/place/`
  (`tools/generate_place_assets.py`)
- Deko: `assets/ui/home/world/`, `assets/ui/stickers/unlock_rays.png`
- Minigame-Cover: `assets/ui/minigames/covers/` (Aufnahmen aus dem Spiel,
  `tools/capture_minigame_covers.gd`)
- Stickerbuch: im Code gezeichnet; optionale Zeichnungen gemäß
  `assets/ui/stickerbook/README.md`

## 5. Nicht im Build (ebenfalls CC BY-NC-SA 4.0)

- Originale für Werkzeuge: `assets/ui/source/`, `assets/mascot/source/`,
  `assets/ui/stickers/source/`, `assets/wimmel/source/` (per `.gdignore`
  bzw. Exportfilter ausgeschlossen)
- `store/` (Store-Grafiken, Screenshots), `docs/`, `tools/`
- Store-Grafiken: `store/feature-graphic-1024x500.png`,
  `store/itch-cover-630x500.png` (`tools/generate_store_graphics.py`, nur
  Handzeichnungen + Noto Sans); Screenshots `store/screenshots/` =
  `docs/screenshots/` (`tools/_shot_product.gd`)

## 6. Neues Asset hinzufügen

1. Nur eigene Arbeiten (Zeichnung, Pixelart, Code) oder Material mit
   passender Lizenz aufnehmen; eigene Bilder stehen unter CC BY-NC-SA 4.0,
   Code unter MIT.
2. Original bzw. Quelle (`.aseprite`, Scan-Aufbereitung, Skript) in den
   passenden `source/`-Ordner bzw. nach `tools/` legen.
3. Asset-Gruppe hier und in `ASSET_PROVENANCE.md` eintragen.
4. Fremdmaterial zusätzlich in `THIRD-PARTY-NOTICES.md` und `LICENSES/`
   mit Quelle, Urheber und Lizenz dokumentieren.
