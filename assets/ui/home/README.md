# Garten-Assets

Diese Dateien bilden den Startbildschirm „Fill's Limonaden-Garten“. Die
aktive Bühne ist ein **einziges gebackenes Bild** mit Stand, Fill links
daneben und sieben leeren Schildern; Text, Icons, Fortschritt und
Klickflächen werden in Godot darübergelegt.

## Aktive Bühne

| Datei | Größe | Verwendung |
|---|---|---|
| `home_bg_garden_mainmenu_baked.webp` | 2752×1536 | **aktive Hauptmenü-Bühne**: ausgewähltes Gartenbild mit sechs leeren Schildern + Stand/Fill/leerem Weiter-Schild – ohne Schrift/Icons/UI |
| `home_bg_garden_mainmenu.webp` | 2752×1536 | ausgewähltes Quellbild mit den sechs leeren Schildern (ohne Stand/Fill/CTA) |
| `home_bg_garden_baked.webp` | 2560×1440 | vorherige Baked Stage, nur noch Altbestand |
| `home_bg_garden.webp` | 2560×1440 | saubere Quell-Bühne ohne Stand/Fill/Schilder/UI |
| `limonadenstand.png` | 1024×1024, transparent | Quell-Asset für den Stand |
| `fill_cheer_watercolor.png` | 513×640, transparent | eng zugeschnittene Cheer-Pose der neuen Wasserfarben-Fill-Serie |
| `world/cta_weiter.png` | 1421×742, transparent | Quell-Asset für das leere Weiter-Schild |
| `world/brush_dab.png` | 128×128 | Wasserfarben-Kreis für die Icon-Medaillons in Code |
| `icons/*.png` | 512×512, transparent | sechs separate, wiederverwendbare Fächer-Icons für die Code-Overlays |
| `world/glow_soft.png` | 512×512 | Fokus-/Hover-Glow der Code-Overlays |
| `generate_home_mainmenu_stage.py` | – | reproduzierbare Komposition der aktiven Hauptmenü-Bühne |

### Text und Interaktion in Code

- `HomeView` lädt `home_bg_garden_mainmenu_baked.webp` als Bühne.
- `HomeSignOverlay` legt über jede gebackene Schildfläche:
  - Fächer-Icon auf Wasserfarben-Kreis
  - Titel in dunkler Tinte, mittig im Schriftfeld
  - optionalen Fortschrittsbalken (aktuell **visuell deaktiviert**, `SHOW_SIGN_PROGRESS=false`)
  - unsichtbare Klickfläche und Fokus-/Hover-Glow
- Belegung der sechs Schilder im ausgewählten Bild:
  - rundes Kranzschild links: Mathe
  - hängendes Schild über der Baumtür: Deutsch
  - Stumpf-Schild unten links: Sachunterricht
  - kleines oberes Wandbrett am Cottage: Code
  - größeres unteres Wandbrett am Cottage: Englisch
  - Blumenschild unten rechts: Medien (große Fläche; der kleine Namensplate darunter bleibt leer)
- Das Weiter-Schild unten mittig ist zusätzlich in die Bühne komponiert.
- Die sieben Schilder im Bild sind **leer**; es gibt keinen eingebrannten Text.
- Die Positionen und Schriftflächen stehen in `HomeView.gd` unter
  `_world_button_configs()` und in der CTA-Konfiguration.
- Die Fortschrittsbalken sind vorerst nur visuell ausgeschaltet; die
  Fortschrittswerte bleiben im Tooltip und in der Accessibility-Ausgabe
  erhalten und können über `SHOW_SIGN_PROGRESS` wieder eingeblendet werden.
- Der gebackene Fill hat eine unsichtbare Klickfläche für die Vorlese-Funktion;
  die HUD-Leiste bleibt dynamisch in Godot.
- Der gebackene Stand/die gebackene Fill-Pose sind statisch; die frühere
  Fill-Idle-Animation entfällt in dieser Variante.

## Quell- und Alternativ-Assets

| Datei | Größe | Verwendung |
|---|---|---|
| `world/button_*.png` | Requisitengröße | Quell-Requisiten der alten Baked Stage; nicht mehr die aktiven Hauptmenü-Schilder |
| `world/cta_weiter.png` | 1421×742 | Quelle für das aktive leere Weiter-Schild |
| `world/plate_*.png` | 140×36 – 340×114 | **Alternative:** Wasserfarben-Platten, nicht im aktiven Home |
| `world/foreground_*.png` | – | Quell-Layer der alten Baked Stage |
| `world/shadow_*.png`, `shadow_soft.png`, `nail_iron.png` | – | Quell-Schatten/Nagel der alten Baked Stage |
| `sign_frame_wood.png` | 512×573, transparent | älterer modularer Holzschild-Rahmen; für andere Screens |
| `ornament_leaf.png` | 128×128, transparent | Blatt-Ornament für ältere Screens |
| `garden_bg_watercolor.webp` | 2752×1536 | ältere belebte Karte, Alternativ-Kandidat |
| `candidates/garden_bg_watercolor_b.webp` | 2752×1536 | alternative belebte Karte |
| `candidates/home_bg_garden_signs_blank.webp` | 2752×1536 | **ausgewähltes Quellbild**; als `home_bg_garden_mainmenu.webp` übernommen |
| `candidates/home_bg_garden_signs_blank_with_cta.webp` | 2752×1536 | früherer KI-Kandidat mit Halbkreis + Weiter-Schild, nicht aktiv |
| `candidates/sach_fallen_log_sign_blank.png` | 640×288, transparent | Fallen-Log-Kandidat; nicht im ausgewählten Hauptmenü aktiv |
| `candidates/fill_point_watercolor.png` | 398×512, transparent | Zeige-Pose der neuen Wasserfarben-Serie als Kandidat für Lektionsbühnen |
| `garden_bg.png`, `garden_foreground.png`, `location_*.png` | – | alte Platzhalter/Fallbacks |

## Austausch-Regeln

- **Hauptmenü-Bühne:** `home_bg_garden_mainmenu_baked.webp` nur über
  `tools/generate_home_mainmenu_stage.py` neu bauen, damit Stand/Fill/CTA und
  die sieben Schildpositionen zu den Code-Overlays passen.
- **Text/Icon/Fortschritt:** Nie in die Bühne backen. Immer über
  `HomeSignOverlay` in Godot; so bleiben Lesbarkeit, Skalierung, Vorlesen und
  der Puls im Uhrzeigersinn steuerbar.
- **Sieben Schilder:** exakt sechs Fächer (Deutsch, Mathe, Englisch,
  Sachunterricht, Code, Medien) plus ein leeres Weiter-Schild. Keine
  zusätzlichen Dekoschilder.
- **Sachunterricht:** Im ausgewählten Bild ist es der Stumpf-Schild; die
  Beschriftung ist zweizeilig („Sach- / unterricht“), damit sie in die kleine
  Fläche passt. Der Fallen-Log-Kandidat ist separat vorhanden, aber nicht
  aktiv.
- **Englisch/Code:** Das größere untere Wandbrett trägt Englisch, das kleinere
  obere Wandbrett Code; so bleiben beide Wörter lesbar. Der Puls läuft
  entsprechend Deutsch → Code → Englisch → Medien → Sach → Mathe.
- **Icons:** separat und 512×512; über `tools/generate_home_icons.py`
  reproduzierbar.
- **HUD:** dynamisch in Godot; nicht in die Bühne backen.
- **Fill/Stand:** im gebackenen Bild; Fill hat eine unsichtbare Klickfläche.
- Die Quell-Requisiten und die Bühne sind **Recraft-KI-Assets**; Herkunft und
  Credits stehen in `ASSET_PROVENANCE.md`. Text, Icons und
  Wasserfarben-Kreise sind eigene, deterministische Godot-/Pillow-Artefakte.
- **Lizenz:** Die Recraft-basierten Bühnen, Requisiten und Fill-Posen stehen
  unter der Fill Art License 1.0 (`../../../LICENSES/FILL-ART-LICENSE-1.0.txt`);
  eigene Icons/Layer unter MIT. Der gelieferte Limonadenstand ist separat
  freizugeben. Dateiliste: `../../../LICENSES/ART-ASSETS.md`.

Reproduktion:

```bash
python3 tools/generate_home_mainmenu_stage.py
python3 tools/generate_home_baked_stage.py
python3 tools/generate_home_assets.py
python3 tools/generate_home_icons.py
python3 tools/generate_home_world_layers.py
```

Die Fill-Posen unter `assets/mascot/` und die eng zugeschnittene Home-Pose
stammen aus derselben Wasserfarben-Serie; Herkunft und Neuerzeugung stehen in
`assets/mascot/README.md` und `ASSET_PROVENANCE.md`.
