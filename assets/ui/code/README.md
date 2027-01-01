# FillCode – Spielfeld im Heft-Look

Das FillCode-Spielfeld ist ein eingeklebtes Blatt mit 5×5 Buntstift-Feldern; Büsche, Felsen, Teiche,
Eis, Sprungsteine, Limonadenglas, Startfähnchen und die Winter-Dinge (Tür,
Hebel, Brücke, Eisfuchs) zeichnet `src/subjects/fill_code/CodeBoardArt.gd`
mit Filzstift-Konturen. Das passt zum Rechenpapier im Hintergrund und zum
Code-Führerschein („Eisenbahn auf Rechenpapier“).

## Handzeichnungen auf dem Brett

| Datei | Herkunft | Verwendung |
|---|---|---|
| `drawn/key.png` (320×157) | Handzeichnung von Antonino Filippello, zugeschnitten und verkleinert | Schlüssel in der Winter-Welt |
| `assets/ui/minigames/sprites/item_lemon.png` | Handzeichnung aus dem Fill-Catcher | Zitronen zum Sammeln, Zähler oben links |
| `assets/mascot/*.png` | Handzeichnungen | Fill auf dem Brett und neben der Aufgabe |

Fehlt eine dieser Dateien, zeichnet `CodeBoardArt` eine einfache Ersatzform;
das Brett bleibt immer benutzbar (`tools/check_code_board.gd` prüft beides).

## Bedienung im Heft-Look

`src/subjects/fill_code/CodeStyle.gd` bündelt Zettel (`paper`, `note`),
Papierknöpfe (`button`) und Klebestreifen (`tape`). Alle FillCode-Karten
(Aufgabe, Programm, Befehle, Level-Karte, Bonus, Level-Editor, Ergebnis)
nutzen ihn. Die Befehlsblöcke (`CodeBlock.gd`) sind ausgeschnittene
Papierkärtchen mit Filzstift-Rand; ihre Farben je Befehlsart bleiben gleich.
Die Level-Karte zeigt die Level auf Gleisen. Die Zeigehand der Vorführung
(`CodeTutorial._draw_hand`) ist ebenfalls gezeichnet.

## Regeln

- Kein Text in den Zeichnungen; Zähler, Pfeile, Spur, Konfetti und
  Markierungen zeichnet `CodeBoard.gd` selbst.
- Das Brett bleibt achsenparallel (Tippen auf Felder), nur Klebestreifen sind
  schräg.
- Gras ohne Pfeil-ähnliche Striche: Auf einem Programmierbrett lesen Kinder
  kleine „v“ sonst als Richtungspfeile.

## Lizenz

Alle Grafiken sind eigene Zeichnungen bzw. im Code gezeichnet,
**CC BY-NC-SA 4.0**, © 2026-2027 Antonino Filippello; der zeichnende Code ist
MIT (`../../../LICENSES/ART-ASSETS.md`).
