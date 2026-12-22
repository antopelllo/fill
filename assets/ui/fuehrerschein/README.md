# Führerschein-Reise

Der Führerschein ist eine ruhige Wasserfarben-Reise: ein geschwungener,
warm gelber Weg mit weißen Strichen (Code mit teal-farbener Kontur),
Modul-Knoten, Prüfungs-Flagge und ein Zertifikat-Emblem oben. Die Seite ist
bewusst **wenig UI**: Home + Klassenwechsel oben links, Emblem oben mittig,
Weg in der Mitte, kleine Notiz unten links. Kein Zahnrad, keine separate
Titelzeile, kein Scheme-Umschalter, kein „Modul starten“-Button, keine großen
weißen Flächen.

Vorschau: `docs/fuehrerschein_journey_preview.jpg` und
`docs/fuehrerschein_certificate_preview.jpg`.

## Aktive Reise-Assets

| Datei | Größe | Verwendung |
|---|---|---|
| `bg_journey_medien_bleed.webp` | 3456×1944 | aktiver Medien-Hintergrund: 2560×1440-Sicherheitsbereich + weicher Rand für 16:10, 4:3 und 20:9 |
| `bg_journey_code_bleed.webp` | 3456×1944 | aktiver Code-Hintergrund: 2560×1440-Sicherheitsbereich + weicher Rand |
| `bg_journey_medien.webp` | 2560×1440 | 16:9-Sicherheitsbereich Medien: nur Pflanzen in den Ecken + gemalter Weg; Quelle für die Pfadextraktion |
| `bg_journey_code.webp` | 2560×1440 | 16:9-Sicherheitsbereich Code; Quelle für die Pfadextraktion |
| `source/bg_journey_*_plants.webp` | 2560×1440 | Pflanzen-Quellen ohne Weg; Basis für den Recraft-Image-Edit |
| `emblem_medien.png` | 512×512, transparent | farbiges Zertifikat-Emblem Medien |
| `emblem_code.png` | 512×512, transparent | farbiges Zertifikat-Emblem Code |
| `emblem_medien_gray.png`, `emblem_code_gray.png` | 512×512 | graue, gesperrte Variante |
| `node_paper.png` | 256×256, transparent | zukünftige, gesperrte Module (handgezeichnete „Deaktiv“-Basis) |
| `node_current.png` | 256×256, transparent | erledigte Module (handgezeichnete „Deaktiv“-Basis + Haken) |
| `node_exam.png` | 256×256, transparent | aktuelles Modul (handgezeichnete „Aktiv“-Basis) |
| `decor/leaf_sprig.png` | 96×128 | handgezeichnetes Blattwerk (drei `Blatt`-Kopien, um 90° nach links gedreht) unter aktuellen/erledigten Knoten |
| `decor/node_glow.png` | 256×256, transparent | lila Highlight hinter der aktuellen Station |
| `decor/flag_finish.png` | 150×150 | handgezeichnete Prüfungsflagge am Wegende (Kombination `Fahne_schraeg` + `Wiese`; alte Recraft-Flagge unter `assets/alt/ui/fuehrerschein/decor/`) |
| `decor/nummernschild.png` | 286×140, transparent | handgezeichnetes Nummernschild als Hintergrund des kleinen Modulnummer-Schilds am aktuellen Knoten (`FuehrerscheinNode.gd`) |
| `icons/*.png` | 256×256, transparent | Modul-Icons in den Kreisen; handgezeichnete Ersetzungen: `bug`, `chat`, `clock`, `copyright`, `flag`, `heart`, `key`, `loop`, `magnifier`, `media`, `megaphone`, `photo`, `shield`; übrige eigene Pillow-Icons |
| `badges/check.png`, `badges/lock.png` | 64×64 | handgezeichnete Haken-/Schloss-Badges (ersetzen die Pillow-Badges) |

## Zertifikat

| Datei | Größe | Verwendung |
|---|---|---|
| `certificate_bg_medien.webp` | 1280×832 | aktives Zertifikatspapier Medien |
| `certificate_bg_code.webp` | 1280×832 | aktives Zertifikatspapier Code |
| `certificate_seal.png` | 160×160 | Recraft-Aquarell-Siegel mit Zitrone, unten rechts |
| `certificate_bg_recraft.png` | 1280×832 | älterer Testrahmen, nur Fallback |

Das Papier wird auf 920×598 angezeigt; Text, Name, Module und Datum kommen
aus `CertificateView.gd`. Die Innenabstände bleiben wie bisher (168 px
seitlich, 142 px oben). Die dekorativen Bänder oben wurden am 09.12.2026 auf
etwa 78 % verkleinert, damit sie die Titelzeile nicht bedrängen. Das
Zertifikat ist bewusst ein **Fill-Spaß-Zertifikat**, kein offizieller
Abschluss.

## Archiviert unter `assets/alt/ui/fuehrerschein/`

Am 19.12.2026 wurden die nicht mehr genutzten Dateien aus dem aktiven Ordner
entfernt und nach `assets/alt/ui/fuehrerschein/` verschoben:

- `background_medien.webp`, `background_code.webp`: ältere, unruhigere Bühnen
- `cta_button.png`, `play.png`: aus der ersten Iteration; aktuell kein
  Start-Button mehr (der tote `theme.cta`-Eintrag wurde aus den
  Führerschein-Schemata entfernt)
- `node_done.png` (grüner Kreis): nicht nötig, weil erledigte Knoten gelb sind
- `stamp_done.png`: alter Platzhalter-Stempel
- `certificate_bg.png`: alter Platzhalter für das Zertifikatspapier

## Reproduktion

Die verbliebenen Icons, `decor/node_glow.png` und `alt/ui/fuehrerschein/play.png` sind
deterministische Pillow-Zeichnungen. Die handgezeichneten Icons, Badges,
`decor/leaf_sprig.png` und `decor/flag_finish.png` werden vom Generator
bewusst nicht überschrieben (Originale unter `assets/ui/source/`; alte
Fassungen unter `assets/alt/ui/fuehrerschein/`):

```bash
python3 tools/generate_fuehrerschein_icons.py
python3 tools/extract_fuehrerschein_paths.py
python3 tools/generate_screen_bleed.py
```

`generate_screen_bleed.py` erzeugt aus den 16:9-Bühnen die übergroßen
`*_bleed.webp`-Hintergründe mit gespiegeltem, weichem Rand.

Die Pflanzen-Bühnen, Embleme, Knotenbasen und Zertifikatspapiere stammen aus
Recraft. Der Weg wurde mit Recraft `image_edit` (`nano_banana_pro`, je
20 Credits) direkt in die Bühnen gemalt; die gelbe Guide-Linie diente nur als
Positionsvorlage. `tools/extract_fuehrerschein_paths.py` liest die weißen
Striche aus den fertigen Bühnen und schreibt
`data/fuehrerschein_paths.json`, damit die Knoten exakt auf dem gemalten Weg
sitzen. Herkunft und Credits
stehen in `ASSET_PROVENANCE.md`. Alle neuen Assets verwenden Mipmaps und
linearen Filter.

**Lizenz:** Die Recraft-basierten Bühnen, Embleme, Knoten und
Zertifikatspapiere stehen unter der Fill Art License 1.0
(`../../../LICENSES/FILL-ART-LICENSE-1.0.txt`); die handgezeichnete
Prüfungsflagge, eigenen Icons, Badges und Deko unter MIT (die archivierte
alte Recraft-Flagge unter `assets/alt/` bleibt FAL). Dateiliste:
`../../../LICENSES/ART-ASSETS.md`.

Screenshots für alle Zustände lassen sich mit dem internen Werkzeug aufnehmen:

```bash
FILL_SAVE_DIR=/tmp/fs-shot FILL_SCHEME=medien FILL_GRADE=2 FILL_DONE=1 \
FILL_SHOT_PATH=/tmp/fuehrerschein.png DISPLAY=:0 \
godot --path . --script res://tools/_shot_fuehrerschein.gd
```

`FILL_EXAM=1` und `FILL_CERT=1` simulieren Prüfung/Zertifikat;
`FILL_OPEN_CERT=1` öffnet die Zertifikatsansicht direkt.

## Regeln

- **Kein Text, keine Buttons, keine Requisiten, kein Fill im Hintergrund.**
  Die Bühne enthält nur Pflanzen in den Ecken und den gemalten Weg.
  Kreise und Flagge bleiben separate UI-Assets.
- Der Weg ist Teil der Recraft-Illustration. Die Knotenkurve wird aus den
  weißen Strichen extrahiert (`data/fuehrerschein_paths.json`); bei einer
  neuen Bühne muss `extract_fuehrerschein_paths.py` erneut laufen.
- Die Stationen werden kompakt um die Bildmitte gruppiert (max. 200 px
  Abstand, min. 135 px), damit auch Stufen mit wenigen Modulen nicht über die
  ganze Breite auseinandergezogen wirken. Der Weg läuft an beiden Enden weich
  aus.
- Die Reise liegt auf einer festen 1280×720-Bühne, die als Ganzes in den
  sicheren Bildbereich skaliert wird. Nur so bleiben Knoten und gemalter Weg
  bei jeder Fenstergröße deckungsgleich.
- Der Hintergrund ist mit 1728×972 größer als die Bühne und liegt bei
  `(-224, -126)`; sein zentraler 1280×720-Bereich ist die gemalte Szene. Der
  weiche Rand füllt 16:10, 4:3 und 20:9 ohne doppelte Bildkanten.
- Icons und Icon-Scheibe sitzen mittig im 104-px-Knoten. Nur die aktuelle
  Station trägt den lila `decor/node_glow.png`-Hof.
- Das Programm wird im Hauptmenü gewählt; auf der Reise gibt es keinen
  Medien/Code-Umschalter.
- Erledigte und aktuelles Modul sind klickbar, zukünftige sind gesperrt.
- Das Zertifikat-Emblem ist grau mit Schloss, bis das Zertifikat ausgestellt
  ist; danach bunt und klickbar.
- Die vollständige Modulliste steht im Zertifikat, nicht auf der Reise.
