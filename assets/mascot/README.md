# Fill-Maskottchen

Die aktuelle Fill-Serie ist eine durchgängige **Wasserfarben-Serie** aus sieben
Posen. Die PNGs sind die Laufzeit-Assets; die `.aseprite`-Dateien daneben sind
die Arbeitsquellen der aktuellen Serie und stehen wie die PNGs unter der
**Fill Art License 1.0**. Die früheren Pixelart-Posen sind nur noch in der
Git-Historie erhalten.

## Aktive Posen

| Datei | Größe | Verwendung |
|---|---|---|
| `fill_wave.png` | 256×256, transparent | Begrüßung, Lektionsleiste, Klassenwahl, Profil, Credits, Elternbereich |
| `fill_cheer.png` | 256×256, transparent | Erfolg, Belohnung, Ergebnis-Overlay |
| `fill_sad.png` | 256×256, transparent | Fehler, Ergebnis-Overlay, Mini-Game-Ende |
| `fill_thinking.png` | 256×256, transparent | Code-Runner, PIN-/Eltern-Dialoge |
| `fill_sign.png` | 256×256, transparent | „Bald verfügbar“-Screen mit leerem Holzschild |
| `fill_idle.png` | 256×256, transparent | neutrale Reserve-Pose (noch nicht referenziert) |
| `fill_point.png` | 256×256, transparent | Zeige-/Erklär-Pose (Reserve, noch nicht referenziert) |

Unter `hd/` liegen dieselben Posen mit 512×512 px für große Darstellungen.

## Registrierung

- Alle sieben Posen stehen auf derselben quadratischen 2048er-Leinwand.
- Die Füße liegen einheitlich auf derselben Grundlinie; die Körpermitte ist
  horizontal ausgerichtet. Dadurch springt Fill beim Wechsel zwischen den
  Zuständen nicht.
- Die Posen **nicht** einzeln auf ihren Inhalt zuschneiden. Für die Home-Bühne
  gibt es separat `assets/ui/home/fill_cheer_watercolor.png` (513×640,
  eng zugeschnitten); die Zeige-Pose liegt als
  `assets/ui/home/candidates/fill_point_watercolor.png` (398×512).
- Import: Mipmaps sind für alle Fill-PNGs aktiviert. Die Fill-Nodes in den
  Szenen nutzen `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`; der globale
  Nearest-Filter bleibt für die Pixelart-Icons erhalten.

## Lizenz

Die PNGs, `.json`-Pixeldaten und `.aseprite`-Arbeitsquellen dieser Serie stehen
unter der **Fill Art License 1.0** (die `.json`-Dateien enthalten die
Pixeldaten der Wasserfarben-Serie)
(`../../LICENSES/FILL-ART-LICENSE-1.0.txt`). Die Lizenz erlaubt Nutzung,
Bearbeitung, Weitergabe und kommerzielle Nutzung; untersagt ist das Training
von KI-Modellen mit den Assets. Die Posen sind aus der vom Projektauftraggeber
gelieferten Wasserfarben-Referenz abgeleitet; die schriftliche Freigabe für die
Weitergabe unter der FAL ist in `../../ASSET_PROVENANCE.md` dokumentiert bzw.
dort einzutragen.

## Herkunft und Neuerzeugung

Die Serie wurde mit Recraft `image_edit` (Modell `nano_banana_pro`, je
20 Credits) aus der gelieferten Wasserfarben-Referenz erzeugt und anschließend
mit `remove_background` (je 1 Credit) freigestellt. Sieben Posen ergeben
zusammen 147 Credits. Danach wurden Alpha-Werte unter 8 auf 0 gesetzt, damit
Papierkörnungs-Reste verschwinden, und die Bilder mit Lanczos auf 256 bzw. 512
px reduziert. Details stehen in `ASSET_PROVENANCE.md`.

Zum Neuerzeugen einer Pose:

1. dieselbe Referenz und denselben Stil verwenden,
2. Pose und Gesichtsausdruck nur gezielt ändern,
3. Hintergrund mit `remove_background` entfernen,
4. auf der gemeinsamen Leinwand ausrichten, Alpha unter 8 bereinigen,
5. als 256er- und 512er-PNG speichern und neu importieren.

Die aktuelle Serie ist ein KI-Asset und steht unter der Fill Art License 1.0.
Eine spätere handgemalte Fassung ist möglich, aber nicht Voraussetzung für die
Veröffentlichung; die Freigabe der gelieferten Referenz ist oben dokumentiert.
