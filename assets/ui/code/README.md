# FillCode – Spielfeld-Grafiken

Diese Dateien gehören zum Programmier-Abschnitt (`CodeRunner`, `CodeBoard`).
Das Spielfeld ist ein 5×5-Garten: eine Wiese als Untergrund, darauf Büsche und
Felsen als Hindernisse, Teiche (Wasser), vereiste Teiche, Sprungsteine,
Zitronen zum Sammeln und das Limonadenglas als Ziel. Fill läuft als freie
Figur darüber (Posen aus `assets/mascot/`).

## Aktive Dateien (`board/`)

| Datei | Größe | Verwendung |
|---|---|---|
| `board_meadow.webp` | 1024×1024, runde Ecken | Untergrund des Spielfelds |
| `obj_bush.webp` | ≈365×299 | Hindernis (Busch) |
| `obj_rock.webp` | ≈372×307 | Hindernis (Fels, abwechselnd mit dem Busch) |
| `obj_pond.webp` | ≈357×199 | Wasserfeld (Teich mit Seerose) |
| `obj_ice.webp` | ≈352×208 | Eisfeld (vereister Teich) |
| `obj_jump.webp` | ≈346×231 | Sprungstein (Pfeil nach oben) |
| `obj_glass.webp` | ≈338×339 | Ziel: Limonadenglas |
| `obj_lemon.webp` | ≈277×270 | Sammelobjekt: Zitrone |
| `obj_sign.webp` | ≈231×362 | Startschild (sichtbar, sobald Fill losgelaufen ist) |
| `../hand_point.png` | 256×256, transparent | Zeigefinger-Hand der Vorführung (`CodeTutorial`); fehlt sie, zeichnet `CodeTutorial` eine einfache Hand |
| `winter_*.webp` | siehe Winter-Welt | Winter-Welt (`world: winter`): Wiese, Busch, Fels, Schlüssel, Tür zu/offen, Brücke, Schalter oben/unten, Eisfuchs (ohne Datei zeichnet `CodeBoard` Ersatzformen) |
| `source/` | – | Recraft-Rohbilder und Freisteller (nicht im Build, `.gdignore`) |

## Regeln

- **Kein Text, keine UI** in den Grafiken. Zähler, Pfeile, Spur, Konfetti und
  Markierungen zeichnet `CodeBoard.gd` selbst.
- Fehlt eine Datei, zeichnet das Brett eine einfache Ersatzgrafik; es bleibt
  immer benutzbar (`tools/check_code_board.gd` prüft beides).
- Objekte werden seitenverhältnistreu gezeichnet (`_draw_fitted`), unten
  bündig auf dem Feld; Wasser/Eis/Sprungstein mittig.
- Die Befehls-Blöcke (Pfeile, Drehen, Schleife, Steine, Zauber) sind **keine**
  Bilddateien: `CodeBlock.gd` zeichnet sie.

## Reproduktion

```bash
python3 tools/generate_code_board_assets.py          # schneidet obj_*.webp und die Wiese
python3 tools/generate_code_board_assets.py --check  # prüft, ob alle Dateien vorhanden sind
```

Der Objekt-Bogen entstand in **einem** Recraft-Aufruf (`recraftv4_1_raster`,
Stil `Fill Watercolor Storybook`, 2:1, acht Objekte auf weißem Grund) und wurde
mit Recraft `remove_background` freigestellt (zusammen 3 Credits). Die Wiese
(1:1) kostete 2 Credits. Mit Pillow werden die Objekte an den Lücken der
Projektion getrennt, auf höchstens 420 px skaliert; die Wiese wird in Farbton und
Sättigung Richtung Grün verschoben und bekommt runde Ecken.

## Lizenz

- Alle Bilder und Recraft-Quellen: **Fill Art License 1.0**
  (`LICENSES/FILL-ART-LICENSE-1.0.txt`).
- `tools/generate_code_board_assets.py`: **MIT**.
- Vollständige Liste: `LICENSES/ART-ASSETS.md`; Herkunft und Credits:
  `ASSET_PROVENANCE.md`.
