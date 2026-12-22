# Meine Lektionen – Hintergrund und Kartenpapier

Diese Assets gehören zum Fenster **„Meine Lektionen“** (`MyLessonsView`). Die
Bühne ist ein ruhiger Wasserfarben-Lernraum; die eigentlichen Lektionskarten
werden in Godot darübergelegt.

## Aktive Assets

| Datei | Größe | Verwendung |
|---|---|---|
| `lesson_room.webp` | 2560×1440 | 16:9-Sicherheitsbereich des Lernraums: Bücherregal links, Fenster rechts, leere Wand in der Mitte |
| `lesson_room_bleed.webp` | 3456×1944 | übergroßer Hintergrund mit gespiegeltem, weichem Rand für 16:10, 4:3 und 20:9 |
| `lesson_card.png` | 1024×600, transparent | Wasserfarben-Papier für die Lektionskarten; der Gold-Shine liegt als Shader darüber |
| `source/lesson_room_recraft_a.webp` | 1344×768 | gewählter Recraft-Entwurf (Quelle) |
| `assets/alt/ui/lessons/source/lesson_room_recraft_b.webp` | 1344×768 | verworfener Recraft-Entwurf (archiviert) |

## Regeln

- **Kein Text, keine UI, keine Karten im Hintergrund.** Die Karten, Icons,
  Badges und der „Neu“-Hinweis kommen aus `MyLessonsView.gd`.
- Die leere Mitte bleibt ruhig, damit die Karten und die Abschnittsüberschriften
  lesbar bleiben.
- `lesson_room.webp` ist exakt 2560×1440. `lesson_room_bleed.webp` wird nur über
  `tools/generate_screen_bleed.py` erzeugt.
- `lesson_card.png` wird deterministisch über
  `tools/generate_lesson_card.py` erzeugt. Der Shine verwendet
  `assets/shaders/certificate_shine.gdshader` über `PaperEffects`.
- Die neueste Eltern-Lektion bekommt den Shine und das goldene „Neu“-Badge.
  Bei reduzierter Bewegung bleibt der Glanz statisch.

## Reproduktion

```bash
python3 tools/generate_lesson_card.py
python3 tools/generate_screen_bleed.py
```

Der Lernraum wurde mit Recraft im eigenen Stil **Fill Watercolor Storybook**
(`recraftv4_1_raster`) erzeugt. Zwei Entwürfe kosteten 4 Credits; der erste
Entwurf wurde mit Pillow/Lanczos auf 2560×1440 gebracht. Die Kartenpapier-Textur
ist eine eigene Pillow-Zeichnung (MIT).

## Lizenz

- `lesson_room.webp`, `lesson_room_bleed.webp` und die Recraft-Quellen:
  **Fill Art License 1.0** (`LICENSES/FILL-ART-LICENSE-1.0.txt`).
- `lesson_card.png` und die Generatorskripte: **MIT**.
- Die vollständige Dateiliste steht in `LICENSES/ART-ASSETS.md`; Herkunft und
  Credits in `ASSET_PROVENANCE.md`.
