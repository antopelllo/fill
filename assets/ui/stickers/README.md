# Sammel-Sticker

Vorschau: `docs/sticker_album_preview.jpg` und `docs/sticker_unlock_preview.jpg`.

Die Sticker sind keine Einzelbelohnung pro Abschnitt mehr, sondern ein
kompaktes Sammel-Set aus **40 festen Stickern**:

- **29 Fach-Sticker**: ein Sticker pro Fach und Klasse, wenn alle Abschnitte
  dieses Fachs in der Klasse geschafft sind.
- **5 Klassen-Medaillen**: wenn alle Fächer einer Klasse komplett sind.
- **6 Meister-Sticker**: wenn alle Klassen eines Fachs komplett sind.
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
Shader und Badge. Der Zähler im Album zeigt weiterhin `gesammelt/40` und die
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

Das Skript schneidet die Recraft-Quellen frei, komponiert die 40 Sticker mit
den bestehenden Fach-Icons und schreibt den Katalog. Die Fach-Icons und
Rahmen bleiben separat austauschbar.
