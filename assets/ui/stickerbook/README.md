# Stickerbuch – austauschbare Grafiken

Das Stickerbuch (`src/core_ui/StickerAlbum.gd`) zeichnet im Moment alles selbst:

- Pappeinband (`assets/shaders/stickerbook_cover.gdshader`)
- Karopapier (`assets/shaders/sticker_page.gdshader`)
- Filzstift-Rahmen, Klebeband, Stempel, Kritzeleien, Tonpapier-Reiter und
  Notizzettel (`src/core_ui/stickerbook/StickerbookDecor.gd`)

**Jede dieser Grafiken kann durch eine Zeichnung ersetzt werden.** Lege eine
PNG-Datei mit dem passenden Namen in diesen Ordner. Beim nächsten Start nimmt
das Stickerbuch automatisch die Zeichnung (`StickerbookArt.custom()`). Fehlt die
Datei, bleibt die im Code gezeichnete Fassung. Du kannst also nach und nach
einzelne Teile liefern.

Alle Dateien als **PNG mit transparentem Hintergrund**, außer Papier und
Einband. Die Größen sind Richtwerte, etwa doppelte Anzeigegröße.

| Datei | Was | Quellgröße (ideal) | Hinweise |
|---|---|---|---|
| `cover.png` | Einband des ganzen aufgeschlagenen Buchs (Pappe, Filz, bemalt …) | 2300 × 1300 px | wird auf die Buchgröße gestreckt; Rand ringsum ca. 40 px, dort liegen keine Seiten |
| `page_left.png` / `page_right.png` | Papier der Seiten, z. B. ein leeres eingescanntes Karopapier | 1120 × 1180 px | ohne Ränder zuschneiden; wird gestreckt |
| `tape_1.png` … `tape_3.png` | Klebeband-Streifen (Washi-Tape) | 400 × 90 px | hell/weiß zeichnen, das Spiel färbt in der Kapitelfarbe ein |
| `slot_empty.png` | leerer Klebeplatz (Rahmen zum Einkleben) | 300 × 300 px | nur der Rahmen, innen transparent |
| `slot_filled.png` | Klebeplatz mit eingeklebtem Sticker | 300 × 300 px | zarter als `slot_empty` |
| `tab.png` | Register-Reiter aus Tonpapier | 160 × 120 px | weiß/hellgrau, wird eingefärbt; Lasche zeigt nach rechts |
| `stamp_complete.png` | Stempel „Seite voll!“ | 300 × 300 px | rund, Stempelfarbe nach Wahl |
| `note.png` | Notizzettel für Sticker-Infos | 720 × 600 px | wird gestreckt; innen ca. 30 px Rand frei lassen |
| `doodle_star.png`, `doodle_heart.png`, `doodle_spiral.png`, `doodle_sun.png`, `doodle_flower.png`, `doodle_arrow.png` | kleine Kritzeleien am Seitenrand | je 160 × 160 px | Filzstift oder Buntstift |
| `title_banner.png` | Schriftzug „Mein Stickerbuch“ | 900 × 200 px | ersetzt den Titel auf Klebeband |
| `empty_new_slot.png` | Platz für die nächste Wochen-Trophäe | 300 × 300 px | z. B. ein Trophäen-Umriss |

## Gezeichnete Sticker und Medaillen

- **Einzelne Sticker:** `assets/ui/stickers/drawn/<sticker_id>.png`, z. B.
  `grade_k1.png` oder `set_math_k2.png`. Die IDs stehen in
  `data/stickers.json`. Die Zeichnung ersetzt das komponierte Bild im
  Stickerbuch. Quellgröße 512 × 512 px, transparent, Motiv bis ca. 5 % an den
  Rand. Den weißen Stanzrand und den Schatten macht das Spiel.
- **Ohne Rahmen oder Medaillen:** Jeder Sticker ist nur die Zeichnung selbst, mit kleinem Klassen- bzw. „Meister“-Schildchen.
  `tools/generate_sticker_assets.py` setzt die Sticker aus den Zeichnungen
  zusammen.
- **Wochen-Trophäe:** `weekly_trophy_drawn.png` und
  `weekly_trophy_alt_drawn.png` nach `assets/ui/stickers/source/` legen und
  danach `python3 tools/generate_sticker_assets.py` ausführen. Die beiden
  Varianten wechseln sich je Wochennummer ab.

Nach dem Einlegen neuer Dateien einmal den Godot-Import laufen lassen (Editor
öffnen oder `godot --headless --path . --import`). Herkunft und Lizenz bitte
wie bei den anderen Zeichnungen in `ASSET_PROVENANCE.md` und
`LICENSES/ART-ASSETS.md` eintragen.
