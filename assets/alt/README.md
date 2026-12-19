# Altbestand / nicht mehr genutzte Assets

Dieser Ordner ist ein Archiv. Alle Dateien hier sind **nicht im Spiel**
referenziert und werden weder von Godot importiert (`.gdignore`) noch
exportiert (`assets/alt/*` in `export_presets.cfg`). Die ursprüngliche
Ordnerstruktur unterhalb von `assets/` bleibt erhalten, damit eine Datei
leicht zurückgeholt werden kann.

**Stand:** 19.12.2026

## Verschobene Gruppen

| Ursprünglicher Pfad | Inhalt |
|---|---|
| `ui/home/` | Frühere Home-Bühnen und Platzhalter (`garden_bg.png`, `garden_foreground.png`, `garden_bg_watercolor.webp`, `home_bg_garden2.png`, `home_bg_garden.webp`, `home_bg_garden_baked.webp`), alte Orts-Icons (`location_*.png`), alte flache Fächer-Icons (`icons/*.png`), nicht verwendete animierte Alternativen (`icons/animated/code.png`, `code_gear.png`), alte Welt-Requisiten und -Layer (`world/button_*.png`, `world/plate_*.png`, `world/shadow_*.png`, `world/foreground_*.png`, `world/nail_iron.png`) sowie der komplette frühere Kandidatenordner `candidates/` |
| `ui/fuehrerschein/` | Frühere Hintergründe (`background_code.webp`, `background_medien.webp`), nicht aktiver CTA (`cta_button.png`), altes `play.png`, `node_done.png` sowie die alten Platzhalter `stamp_done.png` und `certificate_bg.png` |
| `ui/lessons/source/` | Verworfener Entwurf `lesson_room_recraft_b.webp` |
| `ui/icon_gamepad.*` | Früheres Pixelart-Spielpad-Icon samt `.aseprite`- und `.pxo`-Quelle; ersetzt durch `ui/icon_gamepad_gezeichnet.png` |
| `ui/logo_fill.*` | Nicht mehr verwendetes altes Fill-Logo samt `.aseprite`-Quelle |

## Was bewusst im aktiven Baum bleibt

- Alle Assets, die von Szenen, Skripten, Autoloads, Datenkatalogen, Tests oder
  Build-Skripten geladen werden.
- Arbeits- und Quellstände, die zur Pflege oder Reproduktion aktiver Assets
  gebraucht werden: `.aseprite`-/`.json`-Quellen, `source/`-Ordner sowie die
  Eingaben der aktiven Home- und Führerschein-Generatoren (z. B.
  `ui/home/home_bg_garden_mainmenu.webp`, `ui/home/limonadenstand.png`,
  `ui/home/fill_cheer_watercolor.png`, `ui/home/world/cta_weiter.png`).
- Der lesbare Avatar-Katalog (`ui/profile/avatars/index.html` und `catalog/`).

## Wiederherstellen

Datei aus `assets/alt/<pfad>` zurück nach `assets/<pfad>` verschieben, bei
Bedarf die zugehörige `.import`-Datei mitnehmen und den Exportfilter in
`export_presets.cfg` anpassen. Vor dem Entfernen aus dem Archiv prüfen, ob
die Datei im Spiel oder von einem Werkzeug referenziert wird.
