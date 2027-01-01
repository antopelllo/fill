# Mini-Game-Art

## Hub-Cover

| Datei | Spiel |
|---|---|
| `covers/fill_flight.png` | Fill Flight |
| `covers/lemon_jump.png` | Lemon Jump |
| `covers/fill_catcher.png` | Fill Catcher |

Die Cover sind **herangezoomte Bilder aus dem echten Spiel**, mit Fill in der Mitte (640 × 360, 16:9). Sie bestehen nur aus den
gezeichneten Sprites und dem Karo-Himmel. Aufgenommen werden sie mit
`tools/capture_minigame_covers.gd`, das die Spiele kurz automatisch spielen
lässt und die Szene für das Foto anordnet:

- Fill Flight: vor einer Röhrenlücke mit Zitrone
- Lemon Jump: im Sprung zwischen Plattformen
- Fill Catcher: unter einem Regen aus Zitronen, Stern, Münze und Uhr

Danach den Godot-Import laufen lassen:

```sh
FILL_SAVE_DIR=/tmp/fill_covers godot --path . --resolution 2560x1440 \
  --script res://tools/capture_minigame_covers.gd
```

Nach neuen Zeichnungen oder Spieländerungen einfach neu aufnehmen. Der Hub
(`MinigameHub.gd`) zeigt die Cover als eingeklebte Polaroids
(`HubDecor.Photo`).

## Spielflächen

Die Spiele laufen auf Karopapier (`PaperSky`, `PaperGround`) mit den
gezeichneten Sprites aus `sprites/` (Handzeichnungen, siehe
`sprites/README.md`).

## Lizenz

Die Cover unter `covers/` und die Sprites unter `sprites/` sind eigene
Arbeiten (**CC BY-NC-SA 4.0**, © 2026-2027 Antonino Filippello). Details in
`ASSET_PROVENANCE.md` und
`LICENSES/ART-ASSETS.md`.
