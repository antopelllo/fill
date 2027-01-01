# Hauptmenü-Assets („Mein Heft“)

Das Hauptmenü ist eine aufgeschlagene Heft-Doppelseite auf Karopapier.
Papier, Falz, Spirale, Karteikarten, Klebeband und Rahmen zeichnet Godot
selbst; aus diesem Ordner kommen die Handzeichnungen und zwei kleine
Pillow-Grafiken.

## Aufbau

- **Ganzer Bildschirm:** Karopapier (`HubDecor`, ohne Kritzeleien).
- **Mitte:** Falz mit Spiralbindung und je Seite ein roter Heftrand
  (`src/core_ui/home/HomeNotebook.gd`). Falz und Spirale laufen auf 4:3 und
  16:10 über den ganzen Bildschirm (`overscan`).
- **Linke Seite:**
  - die Gartenzeichnung `hand/home_bg_hand.webp` als schräg eingeklebtes Foto
    mit Klebeband und der Unterschrift „Fills Garten“
    (`src/core_ui/home/HomeGardenPhoto.gd`),
  - Fill (`fill_standard_drawn.png`) vorne links mit Papier-Sprechblase,
  - die Wimmelwelt als Haftnotiz mit der gezeichneten Lupe
    (`assets/ui/fuehrerschein/icons/magnifier.png`),
  - die antippbaren Deko-Flächen `Decor_*` (Boot, Leuchtturm, Haus,
    Zitronen) liegen über dem Foto.
- **Rechte Seite:**
  - großer gelber Zettel „Weiter lernen“ (`ContinueSign`) mit Fach-Icon,
    Thema und grünem Startknopf,
  - die sechs Fächer als Karteikarten im 3×2-Raster (Deutsch, Mathe,
    Englisch / Sachunterricht, Medien, Code). Jede Karte hat einen
    Klebestreifen in der Fachfarbe, das handgezeichnete Fach-Icon, den Namen
    und den Fortschritt als Textmarker-Strich. Die Karte des Fachs, das als
    Nächstes dran ist, hat einen lila Hof.
- **Obere Leiste:** Profil, Tagesziel (10 Zitronen), Münzen, Lektionen,
  Sticker, Spiele, Eltern und bei fälligen Aufgaben „Wiederholen“; als
  Papierstreifen mit Papierknöpfen.

## Bearbeiten im Godot-Editor

Alles Sichtbare steht als echte Szene in `src/core_ui/HomeView.tscn` und
lässt sich frei verschieben. `HomeView.gd` verdrahtet die Knoten nur und
füllt die dynamischen Werte (Name, Münzen, Zitronen, Fortschritt, Thema).

| Knoten unter `Stage` | Klasse | Aufgabe |
|---|---|---|
| `Notebook` | `HomeNotebook` | Falz, Spirale, Heftränder (`fold_x`, `ring_gap`, `page_margin`, `overscan`) |
| `GardenPhoto` | `HomeGardenPhoto` | eingeklebtes Gartenfoto (`texture`, `tilt_degrees`, `caption`, `tape_color`, `veil`) |
| `CardArt_<Fach>`, `CardArt_Continue`, `CardArt_Wimmelwelt` | `HomeCard` | Papier hinter den Knöpfen: `kind` = `index` (Karteikarte), `note` (gelber Zettel), `postit` (Haftnotiz); dazu `paper_color`, `tape_color`, `tilt_degrees`, `seed_value`, `highlighted` |
| `Sign<Fach>`, `WimmelDoor` | `HomeSignOverlay` | Fach-Icon, Showcase-Animation, Fokus-Glow, Klickfläche (`icon_rect`, `content_rect` …); Titel aus (`show_label = false`) |
| `Tag<Fach>`, `TagWimmelwelt` | `HomeNameTag` | Name und Fortschritt (`ProgressTrack`/`ProgressFill`); tippen öffnet das Fach |
| `ContinueSign` | `HomeSignOverlay` | „Weiter lernen“ mit `CtaContent` (Icon, Titel, Thema, Startknopf) |
| `FillArt`, `Fill`, `FillBubble` | – | Fill-Zeichnung, Klickfläche zum Vorlesen, Sprechblase |
| `Decor_*` mit `FxAnchor` | – | Deko-Flächen; `FxAnchor` (Marker2D) bestimmt, wo der Effekt erscheint |

Godot setzt die Rotation von Container-Kindern zurück. Die Schräglage der
Karten und des Fotos wird deshalb in `_draw()` gezeichnet (`tilt_degrees`),
nicht über `rotation`.

## Icon-Animationen

- Die sechs Fächer-Knöpfe zeigen nur ihr Icon; der Name steht auf der Karte
  (`HomeNameTag`). `sign_label`/`sign_spoken_label` bleiben für Tooltip,
  Vorlesen und Barrierefreiheit.
- Jedes Icon hat eine eigene Showcase-Animation (Buch kippt, Globus ploppt,
  Abakus hüpft, Laptop wackelt, Lupe schwenkt, Kamera blitzt).
- Die Animationen laufen **nacheinander**, nie gleichzeitig:
  `HomeView._start_attention_loop()` ruft `HomeSignOverlay.play_showcase()`
  reihum auf (Deutsch → Code → Englisch → Medien → Sachunterricht → Mathe).
  Hover/Fokus pausiert die Runde.
- „Bewegung reduzieren“ (`SaveManager.is_reduced_motion()`) schaltet die
  Showcase-Animationen ab und dämpft die Deko-Effekte.

## Aktive Dateien

| Datei | Größe | Verwendung |
|---|---|---|
| `hand/home_bg_hand.webp` | 3456×2490 | handgezeichneter Garten (Scan `scan0031`, lokal unter `assets/scan/`), als Foto im Heft |
| `fill_standard_drawn.png` | 513×640, transparent | handgezeichnete Standard-Pose von Fill (`FillArt`) |
| `icons/animated/*.png` | ca. 391×512 – 512×480, transparent | die sechs handgezeichneten Fach-Icons |
| `world/glow_soft.png` | 512×512 | weicher Fokus-/Hover-Glow (Pillow) |
| `world/brush_dab.png` | 128×128 | Farbkreis für optionale Icon-Medaillons (Pillow) |
| `ornament_leaf.png` | 128×128, transparent | handgezeichnetes Blatt-Ornament |

## Lizenz

Alle Dateien hier sind eigene Zeichnungen von Antonino Filippello oder
eigene Pillow-Grafiken, **CC BY-NC-SA 4.0**, © 2026-2027 Antonino
Filippello. Dateiliste:
`../../../LICENSES/ART-ASSETS.md`, Herkunft: `../../../ASSET_PROVENANCE.md`.
