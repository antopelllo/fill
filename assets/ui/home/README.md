# Garten-Assets

Diese Dateien bilden den Startbildschirm „Fill's Limonaden-Garten“. Die
aktive Bühne ist ein **einziges gebackenes Bild** mit Stand, Fill links
daneben und sieben leeren Schildern; Text, Icons, Fortschritt und
Klickflächen werden in Godot darübergelegt.

## Aktive Bühne

| Datei | Größe | Verwendung |
|---|---|---|
| `home_bg_garden_mainmenu_bleed.webp` | 3456×1944 | **aktiver Bildschirmhintergrund**: 2560×1440-Sicherheitsbereich (unverändert) + **mit Recraft weitergemalter Rand** für 16:10, 4:3 und 20:9 |
| `source/mainmenu_outpaint_recraft.webp` | 4096×2286 | Recraft-Rohbild des weitergemalten Gartens (nicht im Build, `.gdignore`) |
| `source/mainmenu_outpaint_input.webp` | 1728×972 | Eingabe fürs Weitermalen: Bühne 1280×720 mittig auf weißem Rand |
| `home_bg_garden_mainmenu_baked.webp` | 2752×1536 | 16:9-Sicherheitsbereich der Hauptmenü-Bühne: ausgewähltes Gartenbild mit sechs leeren Schildern + Stand/Fill/leerem Weiter-Schild – ohne Schrift/Icons/UI |
| `home_bg_garden_mainmenu.webp` | 2752×1536 | ausgewähltes Quellbild mit den sechs leeren Schildern (ohne Stand/Fill/CTA) |
| `home_bg_garden_baked.webp` | 2560×1440 | vorherige Baked Stage, nur noch Altbestand |
| `home_bg_garden.webp` | 2560×1440 | saubere Quell-Bühne ohne Stand/Fill/Schilder/UI |
| `limonadenstand.png` | 1024×1024, transparent | Quell-Asset für den Stand |
| `fill_cheer_watercolor.png` | 513×640, transparent | eng zugeschnittene Cheer-Pose der neuen Wasserfarben-Fill-Serie |
| `world/cta_weiter.png` | 1421×742, transparent | Quell-Asset für das leere Weiter-Schild |
| `world/brush_dab.png` | 128×128 | Wasserfarben-Kreis für optionale Icon-Medaillons |
| `icons/*.png` | 512×512, transparent | ältere, flache Fächer-Icons (weiterhin als Alternativen im Repo) |
| `icons/animated/*.png` | 481×512 – 512×355, transparent | **aktive** sechs Wasserfarben-Fächer-Icons, tight zugeschnitten und leicht nachgeschärft |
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
  die kleine Fläche passt. Der Fallen-Log-Kandidat ist separat vorhanden, aber
  nicht aktiv.
- **Englisch/Code:** Das größere untere Wandbrett trägt Englisch, das kleinere
  obere Wandbrett Code. Beide zeigen aktuell nur ihr Icon; Code nutzt den
  kleinen Laptop mit `<`/`>` auf dem Schirm, Englisch den Globus mit
  Sprechblase.
- **Icons:** Die aktiven Fächer-Icons liegen unter `icons/animated/` als
  tight zugeschnittene Wasserfarben-PNGs. Die älteren flachen Icons unter
  `icons/*.png` sind weiterhin als Alternativen vorhanden
  (`tools/generate_home_icons.py`, MIT).
- **Animationen:** `HomeSignOverlay.play_showcase()` spielt pro Schild eine
  eigene kurze Bewegung; `HomeView._start_attention_loop()` taktet sie
  nacheinander. Reduced Motion schaltet sie ab.
- **HUD:** dynamisch in Godot; nicht in die Bühne backen.
- **Fill/Stand:** im gebackenen Bild; Fill hat eine unsichtbare Klickfläche.
- Die Quell-Requisiten und die Bühne sind **Recraft-KI-Assets**; Herkunft und
  Credits stehen in `ASSET_PROVENANCE.md`. Die neuen Fächer-Icons sind
  ebenfalls Recraft-Assets (FAL); die älteren flachen Icons und
  Wasserfarben-Kreise sind eigene, deterministische Pillow-Artefakte (MIT).
- **Lizenz:** Die Recraft-basierten Bühnen, Requisiten, Icons und Fill-Posen
  stehen unter der Fill Art License 1.0
  (`../../../LICENSES/FILL-ART-LICENSE-1.0.txt`); eigene Icons/Layer unter MIT.
  Der gelieferte Limonadenstand ist separat freizugeben. Dateiliste:
  `../../../LICENSES/ART-ASSETS.md`.

Reproduktion:

```bash
python3 tools/generate_home_mainmenu_stage.py
python3 tools/generate_home_baked_stage.py
python3 tools/generate_home_assets.py
python3 tools/generate_home_icons.py
python3 tools/generate_home_world_layers.py
```

Die sechs aktiven Wasserfarben-Icons unter `icons/animated/` werden mit
Recraft erzeugt (Rohbilder in `icons/animated/source/`) und anschließend
zugeschnitten/nachgeschärft. Die genauen Prompts, Credits und Freisteller
stehen in `ASSET_PROVENANCE.md`.
