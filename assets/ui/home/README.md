# Garten-Assets

Diese Dateien bilden den Startbildschirm „Fill's Limonaden-Garten“. Die
aktive Bühne ist ein **einziges gebackenes Bild** mit Stand, Fill links
daneben und sieben leeren Schildern; Text, Icons, Fortschritt und
Klickflächen werden in Godot darübergelegt.

> **Altbestand (19.12.2026, ergänzt 22.12.2026):** Nicht mehr aktive Bühnen,
> Kandidaten, alte Welt-Requisiten/Layer, flache Icons und Platzhalter wurden
> nach `assets/alt/ui/home/` verschoben (siehe `assets/alt/README.md`). Die
> aktiven Bühnen- und Generator-Eingaben (`home_bg_garden_mainmenu*.webp`,
> `limonadenstand.png`, `fill_standard_drawn.png`, `world/cta_weiter.png`,
> `source/mainmenu_outpaint_*`) bleiben hier. Am 22.12.2026 wurden die
> frühere Recraft-Cheer-Pose (`fill_cheer_watercolor.png`) und die alten
> Fassungen von `home_bg_garden_mainmenu_baked.webp` bzw.
> `home_bg_garden_mainmenu_bleed.webp` unter `assets/alt/ui/home/` archiviert;
> die aktive Fill-Pose im Hauptmenü ist jetzt die handgezeichnete
> Standard-Pose (`fill_standard_drawn.png`, MIT, aus `fillStandard`).

## Aktive Bühne

| Datei | Größe | Verwendung |
|---|---|---|
| `home_bg_garden_mainmenu_bleed.webp` | 3456×1944 | **aktiver Bildschirmhintergrund**: 2560×1440-Sicherheitsbereich (unverändert) + **mit Recraft weitergemalter Rand** für 16:10, 4:3 und 20:9 |
| `source/mainmenu_outpaint_recraft.webp` | 4096×2286 | Recraft-Rohbild des weitergemalten Gartens (nicht im Build, `.gdignore`) |
| `source/mainmenu_outpaint_input.webp` | 1728×972 | Eingabe fürs Weitermalen: Bühne 1280×720 mittig auf weißem Rand |
| `home_bg_garden_mainmenu_baked.webp` | 2752×1536 | 16:9-Sicherheitsbereich der Hauptmenü-Bühne: ausgewähltes Gartenbild mit sechs leeren Schildern + Stand/Fill/leerem Weiter-Schild – ohne Schrift/Icons/UI |
| `home_bg_garden_mainmenu.webp` | 2752×1536 | ausgewähltes Quellbild mit den sechs leeren Schildern (ohne Stand/Fill/CTA) |
| `limonadenstand.png` | 1024×1024, transparent | Quell-Asset für den Stand |
| `fill_standard_drawn.png` | 513×640, transparent | handgezeichnete Standard-Pose (`fillStandard`, MIT, 22.12.2026); Quell-Asset für die Home-Bühne, frühere Recraft-Cheer-Pose unter `assets/alt/ui/home/` |
| `world/cta_weiter.png` | 1421×742, transparent | Quell-Asset für das leere Weiter-Schild |
| `world/brush_dab.png` | 128×128 | Wasserfarben-Kreis für optionale Icon-Medaillons |
| `icons/animated/*.png` | ca. 391×512 – 512×480, transparent | **aktive** Fächer-Icons: alle sechs handgezeichnet (Deutsch, Englisch, Mathe, Sachunterricht, Medien, Code als Laptop), mit 29 px Rand; alte Wasserfarben-Icons und Rohquellen unter `assets/alt/ui/home/icons/animated/` |
| `icons/animated/source/` | 1024×1024 | Recraft-Rohbilder und Freisteller (nicht im Build, `.gdignore`) |
| `world/glow_soft.png` | 512×512 | Fokus-/Hover-Glow der Code-Overlays |
| `tools/generate_home_mainmenu_stage.py` | – | reproduzierbare Komposition der aktiven Hauptmenü-Bühne |
| `tools/generate_home_painted_bleed.py` | – | erzeugt den Hauptmenü-Hintergrund: richtet den gemalten Recraft-Rand auf die Bühne aus, gleicht Farben an und blendet nur an der Bühnenkante weich über |
| `tools/generate_screen_bleed.py` | – | Spiegel-/Unschärfe-Rand für die übrigen Bühnen (Führerschein, Lernraum) |

### Icon-Animationen

- Die sechs Schilder tragen standardmäßig **nur ihr Fächer-Icon**, keinen
  Titel. Die Namen stehen als `sign_label`/`sign_spoken_label` im Inspector
  des jeweiligen Schilds für Tooltip, Vorlesen und Barrierefreiheit.
- Wiedereinblenden: in der jeweiligen Schild-Konfiguration
  `"show_label": true` setzen. Die Label-Rechtecke und Schriftgrößen bleiben
  dafür unverändert im Code; zusätzlich greift automatisch
  `icon_rect_with_label`, damit das kleinere Icon nicht mit dem Titel kollidiert.
- Jedes Icon hat eine eigene Showcase-Animation:
  - Deutsch: Buch kippt und glitzert
  - Englisch: Globus ploppt auf, Sprechblasen-Punkte steigen
  - Mathe: Abakus hüpft, `+` und `−` schweben auf
  - Code: Laptop wackelt, `<` und `>` fliegen
  - Sachunterricht: Lupe schwenkt, Blätter segeln
  - Medien: Kamera zoomt mit Lichtblitz
- Die Animationen laufen **nacheinander**, nie gleichzeitig:
  `HomeView._start_attention_loop()` ruft `HomeSignOverlay.play_showcase()`
  im Takt von 1,35 s reihum auf (Deutsch → Code → Englisch → Medien →
  Sachunterricht → Mathe), dazwischen liegen 4,2 s Ruhe. Hover/Fokus pausiert
  die Runde und setzt sie nach 5 s fort.
- `SaveManager.is_reduced_motion()` schaltet alle Showcase-Animationen aus.
- Das mittlere Weiter-Schild und der schmale Lektionen-Button bleiben
  bewusst text-only.

### Text und Interaktion in Code

- `HomeView` lädt `home_bg_garden_mainmenu_bleed.webp` als übergroßen
  Bildschirmhintergrund. Der zentrale 1280×720-Bereich entspricht exakt der
  gebackenen Bühne; der weiche Rand wird nur auf Nicht-16:9-Bildschirmen
  sichtbar und verhindert doppelte Bildkanten.
- `HomeSignOverlay` legt über jede gebackene Schildfläche:
  - das große Fächer-Icon als eigenständige Wasserfarben-Grafik
  - optional einen Titel (bei den Fächerschildern standardmäßig aus)
  - optionalen Fortschrittsbalken (aktuell **visuell deaktiviert**, `SHOW_SIGN_PROGRESS=false`)
  - unsichtbare Klickfläche, Fokus-/Hover-Glow und eine kurze Showcase-Animation
- Belegung der sechs Schilder im ausgewählten Bild:
  - rundes Kranzschild links: Mathe
  - hängendes Schild über der Baumtür: Deutsch
  - Stumpf-Schild unten links: Sachunterricht
  - kleines oberes Wandbrett am Cottage: Code
  - größeres unteres Wandbrett am Cottage: Englisch
  - Blumenschild unten rechts: Medien (große Fläche); der kleine Namensplate
    darunter ist das Namensschild **„Medien“**
- Die Fächernamen stehen auf eigenen Namensschildern unter den Schildern;
  das Icon behält so die volle Schildfläche (`show_label` bleibt `false`).
- Das Weiter-Schild unten mittig ist zusätzlich in die Bühne komponiert.
- Die sieben Schilder im Bild sind **leer**; es gibt keinen eingebrannten Text.
- **Bearbeiten im Godot-Editor:** Die komplette Hauptmenü-Bühne (Hintergrund,
  Fill, Deko-Flächen, Fächer-Schilder, Namensschilder, Medien-Brett,
  Wimmel-Tür, Weiter-Schild mit Inhalt, Sprechblase und die obere Leiste)
  steht als echte Szene in `src/core_ui/HomeView.tscn` und lässt sich dort
  frei verschieben. Die Positionen werden nicht mehr im Code überschrieben.
  - Jedes Fächer-Schild ist ein `HomeSignOverlay`; Icon, Flächen (`icon_rect`,
    `label_rect` …), Label und Hover-Art stehen im Inspector unter „Schild“.
  - Namensschilder sind `HomeNameTag`-Knoten mit Label, `ProgressTrack` und
    `ProgressFill`; `subject_id` verbindet sie mit dem Fach.
  - Deko-Flächen heißen `Decor_*`; ihr Kind `FxAnchor` (Marker2D) bestimmt,
    wo der Effekt beim Antippen erscheint.
  - `HomeView.gd` verdrahtet die Knoten nur noch und füllt dynamische Werte
    (Name, Münzen, Tagesziel-Zitronen, Fortschritt, Themen-Titel).
- Der Lektionen-Button und das Weiter-Schild bleiben text-only; das
  Lektionen-Schild ist zu schmal für ein Icon.
- Die Fortschrittsbalken sind vorerst nur visuell ausgeschaltet; die
  Fortschrittswerte bleiben im Tooltip und in der Accessibility-Ausgabe
  erhalten und können über `SHOW_SIGN_PROGRESS` wieder eingeblendet werden.
- Der gebackene Fill hat eine unsichtbare Klickfläche für die Vorlese-Funktion;
  die HUD-Leiste bleibt dynamisch in Godot.
- Der gebackene Stand/die gebackene Fill-Pose sind statisch; die frühere
  Fill-Idle-Animation entfällt in dieser Variante.

## Bildschirmgrößen

Die Bühne bleibt bewusst 1280×720 und wird als Ganzes in den sicheren
Bildbereich skaliert. Der Hintergrund ist mit 1728×972 (Referenz) größer und
wird bei `(-224, -126)` in die Bühne gelegt. Sein zentraler 1280×720-Bereich
ist die bisherige Szene; der Rand besteht aus gespiegelten, weichgezeichneten
Bildkanten. Dadurch füllt der Hintergrund 16:9, 16:10, 4:3 und 20:9, ohne dass
die Szene doppelt erscheint oder HUD/Schalter beschnitten werden.

## Aktive Quell-Assets

| Datei | Größe | Verwendung |
|---|---|---|
| `source/mainmenu_outpaint_recraft.webp`, `source/mainmenu_outpaint_input.webp` | 4096×2286 / 1728×972 | Recraft-Rohbild und Eingabe für den gemalten Rand (nicht im Build, `.gdignore`) |
| `world/cta_weiter.png` | 1421×742 | Quelle für das aktive leere Weiter-Schild |
| `sign_frame_wood.png` | 512×573, transparent | älterer modularer Holzschild-Rahmen; für `HomeSignButton`/andere Screens |
| `ornament_leaf.png` | 128×128, transparent | Blatt-Ornament (u. a. für `HomeSignOverlay`) |

## Archivierter Altbestand (`assets/alt/ui/home/`)

Die folgenden früheren Dateien sind nicht mehr im aktiven Spiel oder in den
aktiven Generatoren referenziert und wurden am 19.12.2026 nach
`assets/alt/ui/home/` verschoben:

- `home_bg_garden.webp`, `home_bg_garden2.png`, `home_bg_garden_baked.webp`:
  frühere Bühnen
- `garden_bg.png`, `garden_foreground.png`, `location_*.png`: alte
  Platzhalter/Fallbacks
- `garden_bg_watercolor.webp` und `candidates/*`: frühere Karten- und
  Poskandidaten (inklusive des ausgewählten Quellbilds
  `candidates/home_bg_garden_signs_blank.webp`, das als
  `home_bg_garden_mainmenu.webp` übernommen wurde)
- `world/button_*.png`, `world/plate_*.png`, `world/shadow_*.png`,
  `world/foreground_*.png`, `world/nail_iron.png`: alte Welt-Requisiten und
  Layer der früheren Baked Stage
- `icons/*.png`: ältere, flache Fächer-Icons
- `icons/animated/code.png`, `icons/animated/code_gear.png`: nicht verwendete
  Icon-Alternativen; ihre Rohquellen und Freisteller (`code-*`, `code_gear-*`)
  liegen ebenfalls archiviert unter `assets/alt/ui/home/icons/animated/source/`

## Austausch-Regeln

- **Hauptmenü-Bühne:** `home_bg_garden_mainmenu_baked.webp` nur über
  `tools/generate_home_mainmenu_stage.py` neu bauen, damit Stand/Fill/CTA und
  die sieben Schildpositionen zu den Code-Overlays passen. Danach
  `python3 tools/generate_home_painted_bleed.py` laufen lassen. Ändert sich
  die Bühne stark, muss auch der gemalte Rand neu entstehen (Recraft
  `image_edit` mit `source/mainmenu_outpaint_input.webp`) und
  `OUTPAINT_STAGE_BOX` im Skript neu bestimmt werden.
- **Text/Icon/Fortschritt:** Nie in die Bühne backen. Immer über
  `HomeSignOverlay` in Godot; so bleiben Lesbarkeit, Skalierung, Vorlesen und
  der Showcase-Reigen steuerbar.
- **Sieben Schilder:** exakt sechs Fächer (Deutsch, Mathe, Englisch,
  Sachunterricht, Code, Medien) plus ein leeres Weiter-Schild. Der kleine
  Namensplate unter dem Medien-Blumenschild ist das **Namensschild „Medien“**
  (`HomeView._build_medien_plate`). „Lektionen“ sitzt seit Dezember 2026 in
  der oberen Leiste – vorher wirkte das Brett wie die Beschriftung der Kamera.
- **Namensschilder:** Alle anderen Fächer tragen ein kleines Papier-/Holz-
  Namensschild mit Fortschrittsbalken (`HomeNameTag`-Knoten `Tag*` unter
  `Stage`). Tippen öffnet das Fach.
- **Wimmel-Tür:** Die Baumtür ist ein Eingang in Fills Wimmelwelt
  (`WIMMEL_DOOR_RECT`, Namensschild „Wimmelwelt“).
- **Deko:** Boot, Leuchtturm, Limonadenstand, Fenster und Zitronenhaufen
  reagieren beim Antippen kurz (Ton + Wellen/Leuchten/Zitronen;
  `DECOR_SPOTS`). „Bewegung reduzieren“ dämpft die Effekte.
- **Weiter-Schild:** Fach-Icon, „Weiter“, aktuelles Thema und ein grüner
  Start-Knopf, der sanft „atmet“. Fill zeigt darüber eine Sprechblase
  („Weiter mit Mathe?“).
- **Sachunterricht:** Im ausgewählten Bild ist es der Stumpf-Schild; die
  optionale Beschriftung ist zweizeilig („Sach- / unterricht“), damit sie in
  die kleine Fläche passt. Der Fallen-Log-Kandidat ist archiviert
  (`assets/alt/ui/home/candidates/sach_fallen_log_sign_blank.png`) und nicht
  aktiv.
- **Englisch/Code:** Das größere untere Wandbrett trägt Englisch, das kleinere
  obere Wandbrett Code. Beide zeigen aktuell nur ihr Icon; Code nutzt den
  kleinen Laptop mit `<`/`>` auf dem Schirm, Englisch den Globus mit
  Sprechblase.
- **Icons:** Alle sechs aktiven Fächer-Icons unter `icons/animated/` sind
  handgezeichnete PNGs (Originale unter `assets/ui/source/`): Deutsch (Buch),
  Englisch (Erde + Sprechblase), Mathe (Abakus), Sachunterricht (Lupe +
  Blatt), Medien (Kamera) und Code (Laptop). Die älteren flachen Icons, die
  früheren Wasserfarben-Icons samt Rohquellen und die nicht verwendeten
  Alternativen liegen unter `assets/alt/ui/home/`.
- **Animationen:** `HomeSignOverlay.play_showcase()` spielt pro Schild eine
  eigene kurze Bewegung; `HomeView._start_attention_loop()` taktet sie
  nacheinander. Reduced Motion schaltet sie ab.
- **HUD:** dynamisch in Godot; nicht in die Bühne backen.
- **Fill/Stand:** im gebackenen Bild; Fill hat eine unsichtbare Klickfläche.
- Die Quell-Requisiten und die Bühne sind **Recraft-KI-Assets**; Herkunft und
  Credits stehen in `ASSET_PROVENANCE.md`. Die sechs aktiven Fächer-Icons
  sind eigene Handzeichnungen (MIT), ebenso die älteren flachen Icons und
  Wasserfarben-Kreise (Pillow, MIT).
- **Lizenz:** Die handgezeichnete Fill-Pose `fill_standard_drawn.png` steht
  unter MIT; die Recraft-basierten Bühnen, Requisiten und übrigen Fill-Posen
  stehen unter der Fill Art License 1.0
  (`../../../LICENSES/FILL-ART-LICENSE-1.0.txt`);
  die handgezeichneten Icons und eigenen Layer unter MIT.
  Der gelieferte Limonadenstand ist separat freizugeben. Dateiliste:
  `../../../LICENSES/ART-ASSETS.md`.

Reproduktion der aktiven Home-Bühne:

```bash
python3 tools/generate_home_mainmenu_stage.py
python3 tools/generate_home_painted_bleed.py
```

Die Skripte `generate_home_baked_stage.py`, `generate_home_assets.py`,
`generate_home_icons.py` und `generate_home_world_layers.py` gehören zum
archivierten Altbestand; ihre früheren Ergebnisse liegen unter
`assets/alt/ui/home/`.

Alle sechs handgezeichneten Icons werden aus ihren Originalen in
`assets/ui/source/` (`.gdignore`) auf ca. 454 px Inhaltsbreite gebracht und
mit 29 px transparentem Rand versehen; die Kombinationen Englisch (Erde +
Sprechblase) und Sachunterricht (Lupe + Blatt) sind Pillow-Kompositionen.
Für den Laptop liegt das Original unter
`assets/ui/source/laptop_drawn_original.png` (Scan
`assets/scan/scan0020/Laptop.png`). Die früheren Wasserfarben-Rohbilder
liegen unter `assets/alt/ui/home/icons/animated/source/`. Genaue Herkunft
und Credits stehen in `ASSET_PROVENANCE.md`.
