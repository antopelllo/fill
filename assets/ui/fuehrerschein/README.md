# Führerschein-Reise

Die Reise ist im **Heft-Look** gezeichnet, wie Spiele-Auswahl, Stickerbuch
und „Meine Lektionen“: Papier, Weg, Kritzeleien, Führerscheinkarte und
Zertifikat entstehen im Code. Die handgezeichneten Stationen, Icons und Deko aus diesem Ordner liegen
darauf.

Jeder Führerschein hat seine eigene Welt:

| | Medien: „Stadtrundfahrt durch die Medienstadt“ | Code: „Eisenbahn auf Rechenpapier“ |
|---|---|---|
| Papier | Karopapier (32 px) | feines Rechenpapier (16 px, blau-grün) |
| Weg | weiche Filzstift-Straße mit Mittelstreifen | Gleise mit Schwellen, Höhenwechsel als 45°-Rampen, Loop über jeder Schleifen-Station, Prellbock am Ende |
| Fortschritt | geschaffte Strecke mit lila Textmarker ausgemalt | geschaffte Gleise farbig, mit braunen Schwellen |
| Fahrzeug | gelber Medien-Bus mit Antenne | kleine Lok mit Dampf |
| Kritzeleien | Stadt-Silhouette mit Funkturm und Kino, Zeitungsschnipsel, Sprechblasen, Litfaßsäule, Filmstreifen, Kamera, Noten | Zahnräder, `{ }`, Pfeil-Befehle, Roboter, Schaltkreis-Bäume, Bahnsignal, Roboterarm, Lineal, Bleistift-Notizen |
| Notiz „Was du jetzt kannst“ | Sprechblase | Karteikarte |
| Führerscheinkarte | Presseausweis am Umhängeband | Lochkarte, ein Loch pro geschafftem Modul |
| Zertifikat | Heftzettel mit Filmstreifen oben und unten | Heftzettel mit Schaltkreis-Rand und Zahnrädern |

## Code

| Datei | Inhalt |
|---|---|
| `src/core_ui/FuehrerscheinView.gd` | Seite: Papier (`HubDecor`), Bühne, Kopfzeile mit Papierknöpfen, Fach-Schild auf Klebeband, Notiz (`NoteBack`) |
| `src/core_ui/FuehrerscheinPath.gd` | Weg bzw. Gleise mit Fortschritt, Stationen, Bus/Lok (`VehicleLayer` über den Stationen) |
| `src/core_ui/JourneyDecor.gd` | Kritzeleien am Wegrand je Welt |
| `src/core_ui/CertificateEmblem.gd` | Führerscheinkarte (`LicenseCard`): Presseausweis oder Lochkarte |
| `src/core_ui/CertificateView.gd` | Zertifikat (`CertificatePaper`), Stempel, jubelnder Fill, Glanz `assets/shaders/card_shine.gdshader` |

## Aktive Assets in diesem Ordner

| Datei | Größe | Verwendung |
|---|---|---|
| `node_paper.png` | 256×256, transparent | zukünftige, gesperrte Module (handgezeichnete „Deaktiv“-Basis) |
| `node_current.png` | 256×256, transparent | erledigte Module (handgezeichnete „Deaktiv“-Basis + Haken) |
| `node_exam.png` | 256×256, transparent | aktuelles Modul (handgezeichnete „Aktiv“-Basis) |
| `decor/leaf_sprig.png` | 96×128 | handgezeichnetes Blattwerk unter aktuellen/erledigten Knoten |
| `decor/node_glow.png` | 256×256, transparent | lila Highlight hinter der aktuellen Station (eigene Pillow-Grafik) |
| `decor/flag_finish.png` | 150×150 | handgezeichnete Prüfungsflagge am Wegende; auch Icon der Notiz, wenn die Prüfung dran ist oder alles geschafft ist |
| `decor/nummernschild.png` | 286×140, transparent | handgezeichnetes Nummernschild am aktuellen Knoten |
| `icons/*.png` | 256×256, transparent | Modul-Icons in den Kreisen, in der Notiz und auf dem Presseausweis; handgezeichnet: `bug`, `chat`, `clock`, `copyright`, `flag`, `heart`, `key`, `loop`, `magnifier`, `media`, `megaphone`, `path`, `photo`, `puzzle`, `robot`, `shield`; übrige eigene Pillow-Icons |
| `badges/check.png`, `badges/lock.png` | 64×64 | handgezeichnete Haken-/Schloss-Badges |

Fill-Posen (handgezeichnet): `fill_point` am Start der Reise, `fill_idle` als
Passfoto auf der Führerscheinkarte, `fill_cheer` auf dem Zertifikat.

## Reproduktion

Die Pillow-Icons und `decor/node_glow.png` erzeugt
`python3 tools/generate_fuehrerschein_icons.py`; handgezeichnete Dateien
überschreibt der Generator nicht.

## Regeln

- Die Reise liegt auf einer festen 1280×720-Bühne, die als Ganzes in den
  sicheren Bildbereich skaliert wird; das Papier füllt den ganzen Bildschirm.
- Weg und Stationen kommen aus derselben Rechnung (`FuehrerscheinPath._path_y`),
  deshalb sitzen die Stationen immer auf Straße bzw. Gleis.
- Kritzeleien bleiben dünn und blass, damit die handgezeichneten Stationen
  das Wichtigste bleiben. Freie Flächen: zwischen Kopfzeile und Weg sowie
  unten rechts neben der Notiz.
- Bus bzw. Lok fahren beim Öffnen einmal zur aktuellen Station; bei
  reduzierter Bewegung stehen sie sofort dort.
- Die Stationen werden kompakt um die Bildmitte gruppiert (max. 200 px
  Abstand, min. 135 px; bei vielen Modulen enger und kleiner, mindestens 66 %).
- Icons und Icon-Scheibe sitzen mittig im 104-px-Knoten. Nur die aktuelle
  Station trägt den lila `decor/node_glow.png`-Hof.
- Das Programm wird im Hauptmenü gewählt; auf der Reise gibt es keinen
  Medien/Code-Umschalter.
- Erledigte und aktuelles Modul sind klickbar, zukünftige sind gesperrt.
- Die Führerscheinkarte ist eine graue Bleistiftskizze mit Schloss, bis das
  Zertifikat ausgestellt ist; danach bunt, pulsierend und antippbar.
- Knöpfe ≥ 64 px, Schrift ≥ 16 px.
- Das Zertifikat ist bewusst ein **Fill-Spaß-Zertifikat**, kein offizieller
  Abschluss. Die vollständige Modulliste steht im Zertifikat, nicht auf der Reise.

## Lizenz

Alle Dateien: eigene Zeichnungen bzw. Pillow-Grafiken, **CC BY-NC-SA 4.0**,
© 2026-2027 Antonino Filippello; das Generator-Skript ist MIT
(`../../../LICENSES/ART-ASSETS.md`).
