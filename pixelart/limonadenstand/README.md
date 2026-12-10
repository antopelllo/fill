# Limonadenstand – Pixel-Art 1:1

Umsetzung der Limonadenstand-Illustration (`image.png`, 1024×1024) als Pixel-Art.
Das Motiv sitzt exakt an derselben Stelle wie im Original, inklusive transparentem
Hintergrund. Die native Arbeitsauflösung ist **256×256** (also exakt 1/4 der
Originalgröße); die 4×-Datei ist nur eine hochskalierte Anzeige-Vorschau.

## Dateien

| Datei | Inhalt |
|---|---|
| `limonadenstand_256.aseprite` | Aseprite-Datei, 256×256, indiziert, 62 Farben + Transparenz |
| `limonadenstand_256.png` | natives Pixel-Art-PNG, 256×256, RGBA |
| `limonadenstand_256_4x.png` | 1024×1024 Vorschau (Nearest-Neighbor, transparent) |
| `limonadenstand_128.aseprite` | kleinere Variante, 128×128, indiziert |
| `limonadenstand_128.png` | natives PNG, 128×128, RGBA |
| `limonadenstand_128_8x.png` | 1024×1024 Vorschau der 128er-Version |
| `limonadenstand.svg` | Vektor-Pixel-Version (echte Pfade, kein eingebettetes Bitmap) |

## Technische Hinweise

- **Aseprite:** Die `.aseprite`-Dateien wurden mit Aseprite 1.3.18.6 erstellt und
  sind im Indexed-Modus mit eingebetteter Palette gespeichert.
- **Transparenz:** Der Hintergrund ist vollständig transparent (`0,0,0,0`),
  keine schwarzen Restflächen.
- **Pixelisierung:** 4:1-Downscale mit premultiplied Alpha, danach Paletten-
  Quantisierung (256er: 62 Farben, 128er: 45 Farben) ohne Dithering, harte
  Alpha-Kante. Dadurch bleibt das Bild 1:1 zum Original, ohne Farb-Gries.
- **SVG:** Aseprite kann selbst kein SVG exportieren. Das SVG wurde deshalb aus
  demselben Pixelraster erzeugt: `viewBox="0 0 256 256"`, angezeigt mit 1024×1024,
  jede Pixelreihe als Pfad, `shape-rendering="crispEdges"`.
- **Godot:** Der Ordner `pixelart/` ist über eine `.gdignore` vom Godot-Import
  ausgenommen. Zum Einbinden ins Spiel die gewünschten Dateien nach `assets/`
  verschieben (dann greift der normale Godot-Import).

## Verwendung

- Zum Bearbeiten: `limonadenstand_256.aseprite` in Aseprite öffnen.
- Fürs Spiel/Web: `limonadenstand_256.png` (native Pixel) oder
  `limonadenstand.svg` (beliebig skalierbar) verwenden.
- Für Screenshots/Präsentationen ohne Hochskalierungs-Artefakte:
  `limonadenstand_256_4x.png`.
