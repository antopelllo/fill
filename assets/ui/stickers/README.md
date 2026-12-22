# Sammel-Sticker

Vorschau: `docs/sticker_album_preview.jpg` und `docs/sticker_unlock_preview.jpg`.

Die Sticker sind keine Einzelbelohnung pro Abschnitt mehr, sondern ein
kompaktes Sammel-Set aus **44 festen Stickern**:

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
Bereits vorhandene Abschnitts-Sticker aus älteren Spielständen schalten die
passenden Sets **ohne rückwirkende Münzen** frei.

## Neue Sticker

Neue, noch nicht angesehene Sticker tragen im Album:

- den Shader `assets/shaders/sticker_new.gdshader` (wandernder Goldglanz),
- einen goldenen Kartenrahmen,
- ein `NEU`-Badge.

Ein Klick auf den Sticker markiert ihn als gesehen; danach verschwinden
Shader und Badge. Der Zähler im Album zeigt weiterhin `gesammelt/44` und die
Anzahl der neuen Sticker.

## Dateien

| Datei | Verwendung |
|---|---|
| `source/frame_common.png` | Recraft-Rahmen für common-Sticker |
| `source/frame_rare.png` | Recraft-Rahmen für rare-Sticker |
| `source/frame_legendary.png` | Recraft-Rahmen für legendary-Sticker |
| `source/grade_medal.png` | Recraft-Klassenmedaille |
| `source/mastery_laurel.png` | Recraft-Meisterkranz |
| `source/weekly_trophy.png` | Recraft-Wochen-Trophäe |
| `assets/ui/source/mathe_trophaee_drawn_original.png` | handgezeichnetes Mathe-Motiv (`Mathe_Trophaee`) für Mathe-Fach- und -Meister-Sticker |
| `assets/ui/source/kamera_trophaee_drawn_original.png` | handgezeichnetes Kamera-Motiv (`Kamera_Trophaee`) für `set_medien_k2`–`k4` |
| `assets/ui/source/radio_trophaee_drawn_original.png` | handgezeichnetes Radio-Motiv (`radio_Trophaee`) für `mastery_medien` |
| `assets/ui/source/sprechblase_medien_drawn_original.png` | handgezeichnete rechteckige Sprechblase (`Sprechblase`) allein im Medien-Fach-Sticker `set_medien_k1` |
| `assets/ui/source/roboter_drawn_original.png` | handgezeichneter Roboter (`Kleiner roboter`, Scan `scan0024`) allein im Code-Fach-Sticker `set_code_k1` |
| `assets/ui/source/laptop_sticker_drawn_original.png` | handgezeichneter Laptop von Dante Filippello (`laptopSticker`, Scan `scan0005`) für `set_code_k0`, `set_code_k2`–`k4`, `mastery_code` und `code_stars_k1`–`k4` |
| `assets/ui/source/box_sticker_drawn_original.png` | handgezeichnete Lautsprecherbox von Dante Filippello (`boxSticker`, Scan `scan0005`) für `set_medien_k0` |
| `assets/ui/source/sonne_sticker_drawn_original.png` | handgezeichnete Sonne von Dante Filippello (`sonneSticker`, Scan `scan0005`) für `set_sach_k1` |
| `assets/ui/source/tippi_drawn_original.png` | handgezeichnetes Tipi von Dante Filippello (`tippi`, Scan `scan0005`) für `set_sach_k4` |
| `set_*.png` | 29 komponierte Fach-Sticker |
| `grade_k*.png` | 5 komponierte Klassen-Medaillen |
| `mastery_*.png` | 6 komponierte Meister-Sticker |
| `weekly_trophy.png` | Trophäen-Art für Wochenaufträge |
| `unlock_rays.png` | prozeduraler Wasserfarben-Sonnenkranz für den Freischalt-Screen |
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

Das Skript schneidet die Recraft-Quellen frei, komponiert die 44 Sticker
(inkl. Code-Sterne K1–K4) mit den Fach-Icons bzw. den handgezeichneten
Motiven (Mathe_Trophaee, Kamera_Trophaee, radio_Trophaee allein im
Medien-Meister-Sticker, Sprechblase allein in `set_medien_k1`, Roboter
allein in `set_code_k1`, Sticker-Laptop, Lautsprecherbox, Sonne und Tipi
von Dante Filippello) und schreibt den Katalog. Die früheren Fassungen der
geänderten Sticker liegen unter `assets/alt/ui/stickers/`. Die Fach-Icons
und Rahmen bleiben separat austauschbar.
