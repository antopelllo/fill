# Sammel-Sticker

Die Sticker sind ein kompaktes Sammel-Set aus **44 festen Stickern**:

- **29 Fach-Sticker**: ein Sticker pro Fach und Klasse, wenn alle Abschnitte
  dieses Fachs in der Klasse geschafft sind.
- **5 Klassen-Medaillen**: wenn alle Fächer einer Klasse komplett sind.
- **6 Meister-Sticker**: wenn alle Klassen eines Fachs komplett sind.
- **4 Code-Sterne-Sticker**: wenn in jedem Code-Abschnitt einer Klasse
  mindestens 25 von 30 Sternen erreicht sind.
- Dazu kommen **Wochen-Trophäen** für den Wochenauftrag (3 Abschnitte pro
  Woche). Sie sind wiederholbar und werden im Album separat gezeigt.

## Belohnungen

| Sticker | Seltenheit | Münzen |
|---|---|---|
| Fach-Sticker K0/K1 | common | 2 / 3 |
| Fach-Sticker K2/K3 | rare | 4 / 5 |
| Fach-Sticker K4 | legendary | 6 |
| Klassen-Medaille | rare/legendary | 15 |
| Meister-Sticker | legendary | 30 |
| Wochen-Trophäe | legendary | 3 |

Die Münzen werden nur beim tatsächlichen Freischalten gutgeschrieben.
Bereits vorhandene Abschnitts-Sticker im Spielstand schalten die
passenden Sets **ohne rückwirkende Münzen** frei.

## Neue Sticker im Stickerbuch

Neue, noch nicht eingeklebte Sticker liegen im Stickerbuch
(`src/core_ui/StickerAlbum.gd`) schräg und lose auf ihrem Platz:

- Goldglanz und `NEU`-Badge, an ihrem Register-Reiter ein Stern.
- Tippen klebt sie mit Andrück-Animation und Konfetti ein und markiert sie
  als gesehen.
- Ist danach die ganze Seite voll, erscheint der Stempel „Seite voll!“.

Eingeklebte Sticker zeichnet `assets/shaders/sticker_cut.gdshader` mit
weißem Stanzrand und Schatten; `legendary`-Sticker glitzern leicht.
`sticker_new.gdshader` nutzt weiterhin der Freischalt-Screen.

**Nur Zeichnung:** Jeder Sticker ist die Handzeichnung selbst. Dazu kommt ein kleines Papier-Schildchen:

- „K0“…„K4“: Papier bei common, Himmelblau bei rare, Gold bei legendary.
- Bei den Meister-Stickern steht „Meister“ darauf.

Die Klassen-Sticker zeigen je eine gezeichnete Fill-Pose: K0 winkt, K1
zeigt, K2 springt, K3 fliegt, K4 jubelt.

Gezeichnete Fassungen: einzelne Sticker nach `drawn/<sticker_id>.png`, die
beiden Wochen-Trophäen als `source/weekly_trophy_drawn.png` und
`source/weekly_trophy_alt_drawn.png` (siehe `assets/ui/stickerbook/README.md`).
Die Varianten wechseln sich je Wochennummer ab.

## Dateien

| Datei | Verwendung |
|---|---|
| `source/weekly_trophy_drawn.png` | handgezeichnete Wochen-Trophäe, Variante 1 (Scan `scan0037`) |
| `source/weekly_trophy_alt_drawn.png` | handgezeichnete Wochen-Trophäe, Variante 2 (Scan `scan0037`) |
| `assets/mascot/source/fill_{wave,point,jump_side,flight,cheer}_drawn_original.png` | handgezeichnete Fill-Posen für die Klassen-Sticker `grade_k0`–`k4` |
| `assets/ui/source/stern_drawn_original.png` | handgezeichneter Stern für die Code-Sterne-Sticker |
| `assets/ui/source/mathe_trophaee_drawn_original.png` | handgezeichnetes Mathe-Motiv (`Mathe_Trophaee`) für Mathe-Fach- und -Meister-Sticker |
| `assets/ui/source/kamera_trophaee_drawn_original.png` | handgezeichnetes Kamera-Motiv (`Kamera_Trophaee`) für `set_medien_k3`–`k4` |
| `assets/ui/source/radio_trophaee_drawn_original.png` | handgezeichnetes Radio-Motiv (`radio_Trophaee`) für `mastery_medien` |
| `assets/ui/source/sprechblase_medien_drawn_original.png` | handgezeichnete rechteckige Sprechblase (`Sprechblase`) allein im Medien-Fach-Sticker `set_medien_k1` |
| `assets/ui/source/ps5_mann_sticker_drawn_original.png` | handgezeichneter Bildschirm-Mann von Dante Filippello (`ps5Mann_Sticker`, Scan `scan0007`, Signatur entfernt) allein im Code-Fach-Sticker `set_code_k1` |
| `assets/ui/source/laptop_sticker_drawn_original.png` | handgezeichneter Laptop von Dante Filippello (`laptopSticker`, Scan `scan0005`) für `set_code_k0`, `set_code_k3`–`k4`, `mastery_code` und `code_stars_k1`–`k4` |
| `assets/ui/source/box_sticker_drawn_original.png` | handgezeichnete Lautsprecherbox von Dante Filippello (`boxSticker`, Scan `scan0005`) für `set_medien_k0` |
| `assets/ui/source/sonne_sticker_drawn_original.png` | handgezeichnete Sonne von Dante Filippello (`sonneSticker`, Scan `scan0005`) für `set_sach_k1` |
| `assets/ui/source/tippi_drawn_original.png` | handgezeichnetes Tipi von Dante Filippello (`tippi`, Scan `scan0005`) für `set_sach_k4` |
| `assets/ui/source/fotograf_sticker_drawn_original.png` | handgezeichneter Fotograf (Scan `scan0039/04_motiv.webp`) für `set_medien_k2` (Fotos & Einverständnis) |
| `assets/ui/source/handy_sticker_drawn_original.png` | handgezeichnetes Handy (Scan `scan0040/Handy.webp`) für `set_code_k2` |
| `assets/ui/source/maus_sticker_drawn_original.png` | handgezeichnete Maus (Scan `scan0038/Maus.webp`) für `set_sach_k0` (Tiere & Pflanzen) |
| `assets/ui/source/dusche_sticker_drawn_original.png` | handgezeichnete Dusche (Scan `scan0040/Dusche.webp`) für `set_sach_k2` (Zähne & Gesundheit) |
| `assets/ui/source/sonne_rot_sticker_drawn_original.png` | handgezeichnete rot-gelbe Sonne (Scan `scan0038/Sonne.webp`) für `set_english_k3` (Weather) |
| `set_*.png` | 29 Fach-Sticker: Zeichnung + Klassen-Schildchen |
| `grade_k*.png` | 5 Klassen-Sticker: Fill-Zeichnung + Klassen-Schildchen |
| `mastery_*.png` | 6 Meister-Sticker: Zeichnung + „Meister“-Schildchen |
| `code_stars_k*.png` | 4 Code-Sterne-Sticker: Laptop + Stern + Klassen-Schildchen |
| `weekly_trophy.png` | Trophäen-Art für Wochenaufträge, Variante 1 (aus `source/weekly_trophy_drawn.png`) |
| `weekly_trophy_alt.png` | Trophäen-Art für Wochenaufträge, Variante 2 (aus `source/weekly_trophy_alt_drawn.png`, abwechselnd je Woche) |
| `unlock_rays.png` | prozeduraler Sonnenkranz für den Freischalt-Screen (Pillow) |
| `data/stickers.json` | Katalog mit IDs, Titeln, Seltenheit, Münzen und Art-Pfaden |

## Freischalt-Screen

`src/core_ui/StickerUnlockView.tscn` erscheint nach einer Aufgabe, wenn neue
Sticker freigeschaltet wurden:

- großer Sticker mit Gold-Shader, Rarität und Münzwert,
- Konfetti, Sonnenkranz und weiches Aufpoppen,
- bei mehreren Stickern eine Reihe/Grid aller neuen Sticker,
- „Weiter üben“ startet direkt eine neue Runde,
- „Zum Hauptmenü“ führt zurück ins Hauptmenü.

Der Screen wird von `LessonShell` und `CodeRunner` über
`RewardManager.sticker_unlocked` gefüllt. Bei reduzierter Bewegung entfallen
Rotation und Konfetti.

## Reproduktion

```bash
python3 tools/generate_sticker_assets.py
```

Das Skript schneidet die gezeichneten Trophäen frei, komponiert die 44
Sticker (inkl. Code-Sterne K1–K4) mit den Fach-Icons bzw. den
handgezeichneten Motiven (Mathe_Trophaee, Kamera_Trophaee, radio_Trophaee
allein im Medien-Meister-Sticker, Sprechblase allein in `set_medien_k1`,
Bildschirm-Mann („PS5-Mann“) allein in `set_code_k1`, Sticker-Laptop,
Lautsprecherbox, Sonne und Tipi von Dante Filippello) und erzeugt beide
Wochen-Trophäen (`weekly_trophy.png`, `weekly_trophy_alt.png`) sowie
`data/stickers.json`. Die Fach-Icons bleiben separat austauschbar.

Die Scans (`scan00xx`) liegen lokal unter `assets/scan/` (gitignoriert);
`source/` ist per Exportfilter nicht im Build.

## Lizenz

Alle Sticker sind Handzeichnungen, **CC BY-NC-SA 4.0**, © 2026-2027
Antonino Filippello; die fünf Motive von Dante Filippello: © 2026 Dante
Filippello, CC BY-NC-SA 4.0. Details: `../../../LICENSES/ART-ASSETS.md`.
