# Fill Content Creator

Ein einzelnes HTML-Tool zum Bauen von Aufgaben-Paketen. Keine Installation,
kein Build, keine Netzwerkverbindung. Alles läuft im Browser.

## Öffnen

- **Einfach:** `creator/index.html` doppelklicken.
- **Mit Bildern:** Im Fill-Projektordner einen Server starten und
  <http://127.0.0.1:8000/creator/index.html> öffnen:

  ```bash
  python3 -m http.server 8000
  ```

  Dann werden die Bildpfade (`res://assets/...`) in der Vorschau geladen.
  Der Creator sollte deshalb im Fill-Repo bleiben; die Bilddateien werden
  nicht kopiert.

## In drei Schritten

1. **Aufgabe bauen** (links): Fach, Klasse, Typ, Frage, Bild, Antworten.
   Die richtige Antwort links ankreuzen. „Aufgabe übernehmen“ sammelt sie ein.
   Der Typ-Dropdown kommt aus `task_types.js` und enthält **alle**
   Lesson-Typen. Häufige Typen haben eigene Formulare; bei komplexen Typen
   erscheinen die Spezialfelder als JSON-Editor mit einer Vorlage, die du
   direkt bearbeiten kannst.
   **Bild:** Auf „Bild wählen“ klicken, im Fenster suchen (z. B. „Apfel“)
   oder eine Kategorie wählen und das Vorschaubild anklicken. Der Pfad wird
   automatisch gesetzt; tippen ist nicht nötig. Bei „Bild-Auswahl“ hat jede
   Antwort ein eigenes Bild-Kästchen.
   **Geräusch:** Typ „Geräusch (Hören → Bild)“ wählen, Tier oder Geräusch aus
   der nach Kategorien sortierten Liste suchen, „🔊 Anhören“ testen und
   „4 Bilder einsetzen“ klicken.
   **Zahlenhaus:** Typ „Zahlenhaus“ wählen, Dachzahl, linkes und rechtes
   Fenster eintragen und die fehlende Seite auswählen. Die Lösung wird
   automatisch berechnet. Bestehende Entwürfe mit anderen Puzzle-Arten
   (fehlende Zahl, Uhr, Nachspuren, Geräusch) bleiben bearbeitbar, neue
   Aufgaben werden nur noch als Zahlenhaus angeboten.
   **An die richtige Stelle:** Typ „An die richtige Stelle“ wählen, Teile und
   Felder als JSON eintragen; die Lösung wird automatisch berechnet.
   **Notizblatt:** Die Checkbox „Notizblatt anbieten (Kästchenpapier zum
   Rechnen)“ gilt für jeden Aufgabentyp und exportiert `scratchpad: true`.
   Im Kinderbereich erscheint dann der Button „Notizblatt“ mit Vollbild-
   Kästchenpapier, Stift, Radieren, Löschen und Fertig.
2. **Vorschau prüfen** (Mitte): so sieht es auf dem Kinder-Display aus.
   Mit **„Testen“** öffnet sich die aktuelle Aufgabe in einer interaktiven
   Testansicht; „Zurück zum Bearbeiten“ bringt dich ohne Datenverlust in das
   Formular zurück.
3. **Paket exportieren** (rechts): Paketname, ID, Version, Autor prüfen,
   „Paket prüfen“, dann „JSON herunterladen“.

Der Entwurf bleibt automatisch im Browser gespeichert. „Entwurf leeren“
löscht ihn.

## Ergebnis in die Haupt-App bringen

Die heruntergeladene Datei heißt z. B.
`mein-aufgabenpaket-20261124-1.0.0.fillpack.json`.

**Direkt importieren:** Elternbereich → Inhalte → „Paket importieren …“.
Danach kann das Paket dort über **„Bearbeiten“** geändert werden (lokal,
ohne erneuten Creator-Export).

**Für alle über GitHub:**

1. Datei als `data/content_packs/<paket-id>.json` ins Repo legen.
2. Prüfen:
   ```bash
   python3 tools/build_content_pack.py --check data/content_packs/<paket-id>.json
   ```
3. Committen und taggen:
   ```bash
   git add data/content_packs/<paket-id>.json
   git commit -m "Content: <paket-id>"
   git tag content-<paket-id>@<version>
   git push origin HEAD "content-<paket-id>@<version>"
   ```
4. Der Workflow hängt die Datei an das GitHub-Release. Der Link kann an
   Eltern/Schulen weitergegeben werden.

## Grenzen

- Ein Paket enthält **einen Abschnitt** mit bis zu 50 Aufgaben.
- Der Creator rendert alle Typen aus `data/task_types.json`. Für sehr
  verschachtelte Felder (`pairs`, `sort_bins`, `story_questions`,
  `scenario_steps`, `criteria`, `code`-Sonderfelder) nutzt er einen
  JSON-Editor mit Vorlage; der Eltern-Generator bleibt für diese Fälle der
  komfortablere Editor.
- `puzzle` (Zahlenhaus), `place_parts` und `size_tap` haben eigene Formulare
  und berechnen die Lösung automatisch. Bei `place_parts` werden Teile und
  Felder als JSON eingetragen; im Eltern-Generator ist `place_parts` für neue
  Aufgaben ausgeblendet, bestehende Aufgaben bleiben bearbeitbar.
- Die Notizblatt-Option (`scratchpad`) ist eine gemeinsame Checkbox außerhalb
  der Typparameter und wird in Vorschau, Testmodus und Export berücksichtigt.
- Nach Änderungen an der Typdefinition:
  `godot --headless --path . --script res://tools/export_task_types.gd` und
  `python3 tools/generate_creator_task_types.py`.
- Bilder werden nur **referenziert** (`res://assets/...`); es werden keine
  neuen Bilddateien hochgeladen.
- **Tierstimmen und Geräusche** werden ebenfalls nur referenziert. Bei
  „Geräusch“ wählst du einen Eintrag, hörst die Aufnahme an und setzt mit einem
  Klick vier Bilder als Antworten ein. Exportiert wird eine `audio`-Aufgabe mit
  `animal`.
- Die Bildliste liegt in `creator/images.js`. Der Generator liest
  `data/picture_index.json`, `data/animal_sounds.json` **und** scannt
  `assets/ui/pictures/` sowie `assets/ui/animals/`. Nach neuen Bildern oder
  Tierstimmen/Geräusche: `python3 tools/generate_creator_images.py`.
  Einträge in `data/picture_index.json` sind optional, geben aber schönere
  Namen/Artikel/Englisch ab.
- **Neue Bilddateien brauchen ein App-Update.** Ein Content-Paket enthält nur
  Pfade, keine Bilder. Wenn ein Paket neue Bilder verwendet, im Export
  „Mindest-App-Version“ auf die App-Version setzen, die die Bilder enthält.
- Für mehrere Abschnitte, Drag-and-Drop, Memory, Sortieren usw. den
  Aufgaben-Generator in der Haupt-App oder den Builder
  (`tools/build_content_pack.py`) nutzen. `place_parts` ist im Creator als
  eigenes Formular verfügbar; im Eltern-Generator werden neue `place_parts`-
  Aufgaben nicht mehr angeboten.
- Die App prüft Pakete beim Import. Es wird nichts automatisch hochgeladen.

## Update-Benachrichtigung

Dieses Tool und der Import funktionieren **komplett offline**. Eine Anzeige
„Update verfügbar“ in der Haupt-App würde einen Netzwerkabruf brauchen. Das ist
ein separater, bewusster Schritt (Opt-in im Elternbereich), weil die App
bisher keine Internet-Berechtigung hat. Siehe `CONTENT_UPDATES.md`.
