# Fill-Maskottchen

Die aktiven Fill-Posen bestehen aus **drei handgezeichneten Posen** des
Projektauftraggebers (MIT) und den weiteren Posen der bisherigen
**Wasserfarben-Serie** aus Recraft (Fill Art License 1.0). Die PNGs sind die
Laufzeit-Assets; die alten Dateien der drei ersetzten Posen liegen archiviert
unter `assets/alt/mascot/`.

## Aktive Posen

| Datei | Größe | Verwendung | Herkunft / Lizenz |
|---|---|---|---|
| `fill_wave.png` | 256×256, transparent | Begrüßung, Lektionsleiste, Klassenwahl, Profil, Credits, Elternbereich | Wasserfarben-Serie, Recraft (FAL 1.0) |
| `fill_cheer.png` | 256×256, transparent | Erfolg, Belohnung, Ergebnis-Overlay, FillCode, Mini-Games | handgezeichnet (MIT) |
| `fill_idle.png` | 256×256, transparent | neutrale Pose in FillCode (`CodeBoard`) und Lernreport (`none`) | handgezeichnet (MIT) |
| `fill_back.png` | 256×256, transparent | Rückansicht in FillCode, wenn Fill nach Norden schaut | handgezeichnet (MIT) |
| `fill_sad.png` | 256×256, transparent | Fehler, Ergebnis-Overlay, Mini-Game-Ende | Wasserfarben-Serie, Recraft (FAL 1.0) |
| `fill_thinking.png` | 256×256, transparent | Code-Runner, PIN-/Eltern-Dialoge | Wasserfarben-Serie, Recraft (FAL 1.0) |
| `fill_sign.png` | 256×256, transparent | „Bald verfügbar“-Screen mit leerem Holzschild | Wasserfarben-Serie, Recraft (FAL 1.0) |
| `fill_point.png` | 256×256, transparent | Zeige-/Erklär-Pose | Wasserfarben-Serie, Recraft (FAL 1.0) |
| `fill_flight.png` | 256×256, transparent | Fill Flight: Flugpose mit Jetpack, Flamme/Rauch zur Laufzeit | Recraft (FAL 1.0) |
| `fill_run_side.png` | 256×256, transparent | Lemon Jump: Seitenlaufpose, wird für links/rechts gespiegelt | Recraft (FAL 1.0) |
| `fill_jump_side.png` | 256×256, transparent | Lemon Jump: Sprungpose für die Luftphase | Recraft (FAL 1.0) |

Unter `hd/` liegen dieselben Posen mit 512×512 px für große Darstellungen
(die drei handgezeichneten Posen ebenfalls als MIT, die übrigen als FAL 1.0).

Die Standard-Pose (`fill_idle`) wird für die aktive Hauptmenü-Bühne separat
als `assets/ui/home/fill_standard_drawn.png` (513×640, transparent,
handgezeichnet, MIT) verwendet. Die frühere Recraft-Cheer-Pose
`assets/ui/home/fill_cheer_watercolor.png` liegt unter
`assets/alt/ui/home/fill_cheer_watercolor.png`. Die Home-Bühne selbst bleibt
als Komposition mit dem Recraft-Gartenbild unter FAL 1.0.

## Registrierung

- Die alten Wasserfarben-Posen stehen auf einer gemeinsamen quadratischen
  Leinwand; die Füße liegen auf derselben Grundlinie und die Körpermitte ist
  horizontal ausgerichtet.
- Die drei handgezeichneten Posen sind ebenfalls auf 256×256 bzw. 512×512 px
  registriert: Füße unten auf derselben Grundlinie (unterer Rand 8 px bei
  256 px, 19 px bei 512 px), horizontal zentriert, transparenter Rand,
  Alpha-Werte unter 8 auf 0 gesetzt.
- Import: Mipmaps sind für alle Fill-PNGs aktiviert. Die Fill-Nodes in den
  Szenen nutzen `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`; der globale
  Nearest-Filter bleibt für die Pixelart-Icons erhalten.

## Herkunft und Lizenz

### Handgezeichnete Posen (MIT)

Die Posen `fill_cheer.png`, `fill_idle.png`, `fill_back.png` sowie
`hd/fill_cheer.png`, `hd/fill_idle.png`, `hd/fill_back.png` und
`assets/ui/home/fill_standard_drawn.png` sind eigene Zeichnungen des
Projektauftraggebers und stehen unter **MIT**. Die unbearbeiteten
Digitalisate wurden auf weißen Papierhintergrund freigestellt (Flood-Fill vom
Bildrand, Außenkante leicht entrauscht/entweißt), auf die Laufzeitgrößen
verkleinert und mit transparentem Rand platziert. Die transparenten
Vollauflösungen liegen unter `source/fill_cheer_drawn_original.png`,
`source/fill_idle_drawn_original.png` und `source/fill_back_drawn_original.png`
(per `.gdignore` nicht im Build). Die früheren Recraft-Fassungen samt
`.aseprite`-/`.json`-Quellen dieser drei Posen liegen unter
`assets/alt/mascot/`.

### Wasserfarben-Serie und Mini-Game-Posen (FAL 1.0)

Die übrigen Posen (`fill_wave`, `fill_sad`, `fill_thinking`, `fill_sign`,
`fill_point`) wurden mit Recraft `image_edit` (Modell `nano_banana_pro`, je
20 Credits) aus der gelieferten Wasserfarben-Referenz erzeugt und anschließend
mit `remove_background` (je 1 Credit) freigestellt. Sieben Posen ergaben
zusammen 147 Credits. Die `.aseprite`- und `.json`-Dateien dieser verbliebenen
Posen sind die Arbeitsquellen der Wasserfarben-Serie und stehen unter der
**Fill Art License 1.0** (`../../LICENSES/FILL-ART-LICENSE-1.0.txt`).

Die drei Mini-Game-Posen `fill_flight`, `fill_run_side` und `fill_jump_side`
wurden im Dezember 2026 mit Recraft `image_edit` (`nano_banana_2p1`) aus
derselben Serie abgeleitet und mit `remove_background` freigestellt. Die
freigestellten Original-Downloads liegen in `source/` (per `.gdignore` nicht im
Build) und stehen wie die übrigen Recraft-Assets unter FAL 1.0.

### Lizenz der Wasserfarben-Serie

Die Wasserfarben-PNGs, ihre `.json`-Pixeldaten und `.aseprite`-Arbeitsquellen
stehen unter der **Fill Art License 1.0** (die `.json`-Dateien enthalten die
Pixeldaten der Wasserfarben-Serie). Die Lizenz erlaubt Nutzung, Bearbeitung,
Weitergabe und kommerzielle Nutzung; untersagt ist das Training von
KI-Modellen mit den Assets. Die Posen sind aus der vom Projektauftraggeber
gelieferten Wasserfarben-Referenz abgeleitet; die schriftliche Freigabe für
die Weitergabe unter der FAL ist in `../../ASSET_PROVENANCE.md` dokumentiert
bzw. dort einzutragen.
