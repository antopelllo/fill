# Fills Wimmelwelt – Konzept, technischer Plan und TODO

**Status:** Alle 5 geplanten Recraft-Szenen umgesetzt (Hafen 14.12.2026,
vier weitere 16.12.2026); Hörsuche mit Natursuchgeräuschen ergänzt
(17.12.2026)

**Stand:** 17.12.2026

**Offen:** optionale Quiz-/Statistik-Ideen und die Gerätetests für den
Datei-Upload auf Android/Web; weitere Szenen nur auf Wunsch.

**Umgesetzt:**
- `wimmel`-Aufgabentyp, `LessonShell`-Einbindung, `ContentPacks`-Support
- `WimmelWorld`, `WimmelGame`, `WimmelCanvas`, Wissenskarten, TTS,
  Sterne, Münzen, Fortschritt, Fundbuch
- Wimmel-Werkstatt mit lokalem Bildimport, Hotspots, Fakten, Test,
  Speichern unter „Meine Lektionen“, `.fillwimmel`-Export/Import
- 5 dichte Launch-Szenen mit `nano_banana_pro_4k` (Laufzeitfassung je
  2560×1429, 4K-Quellen 5504×3072 unter `docs/candidates/`):
  **„Am Hafen“** (Klasse 2, 20 Ziele / 6 Aufträge, inkl. „Genau
  hinschauen“ und „Hörsuche“), **„Wald und Wiese“** (Klasse 2, 15 / 4),
  **„Unsere Stadt“** (Klasse 3, 13 / 4), **„Wasser, Energie und Klima“**
  (Klasse 4, 13 / 5) und **„Medienwerkstatt“** (Klasse 3, 16 / 4). Zusammen
  78 Objekte (77 Ziele + 1 Nicht-Ziel) in 23 Aufträgen. Die vier neuen Szenen
  (16.12.2026) nutzten die Hafen-Szene als Referenz (4 × 40 = 160 Credits;
  noch 69 Credits übrig). Die Zielvorschauen öffnen eine Großansicht; die
  Wimmelwelt läuft im Vollbild statt im TV-Gehäuse. Zwei zuvor getestete
  Szenen („Fills bunter Garten“, „Auf dem Bauernhof“) wurden verworfen und
  entfernt.
- **Hörsuche (17.12.2026):** Jede Szene hat einen Auftrag `Hörsuche`
  (`mode: "listen"`) mit 5 natürlichen Suchgeräuschen: Ton abspielen und
  das passende Ding im Bild finden. 16 neue OGG-Dateien in
  `assets/audio/wimmel/` (13× CC0, 2× CC BY-SA, 1× Public Domain) plus 9
  bestehende CC0-Töne; Herkunft und Bearbeitung in
  `LICENSES/WIMMEL_SOUNDS.md`. Zielkarten zeigen nur Ton-/Gefunden-Symbole,
  „Ton abspielen“ wiederholt den aktuellen Ton, falsche Töne geben einen
  freundlichen Hinweis und öffnen keine Wissenskarte.
- Tests: `tools/check_wimmel.gd`, `tools/validate_wimmel.py`; alle 23
  Aufträge zusätzlich headless durchgespielt (inkl. Hörsuche).

**Offen:**
- Android-/Web-Dateidialog für Uploads auf echten Geräten prüfen
- Alle 4K-Quellen (`docs/candidates/wimmel_*_4k.webp`, je 5504×3072) sind
  dokumentiert; Laufzeitfassungen 2560×1429 sind im Katalog
- optionale Mini-Quiz-/Statistik-Erweiterungen

**Wichtig:** Alle fünf Szenen sind eigene Recraft-Assets unter der
Fill Art License 1.0; die App zeigt ausschließlich kindgerechte Fill-Szenen.
QA/Retusche und Learnings stehen in `docs/WIMMEL_QUALITY_RECIPE.md` und
`docs/candidates/README.md`.

**Einstieg für eine spätere Sitzung:**  
`HANDOFF.md` → Abschnitt „Bekannte Punkte / nächste sinnvolle Aufgaben“ →
Eintrag „Wimmelwelt“ → dieses Dokument.

---

## 0. Kurzfassung

**Name:** Fills Wimmelwelt  
**Elternbereich:** Wimmel-Werkstatt  
**Wissenssammlung:** Fills Fundbuch

Kinder suchen in Wasserfarben-Wimmelbildern bestimmte Dinge. Jeder richtige
Fund öffnet eine kurze Wissenskarte, und der Fakt wird automatisch vorgelesen.
Eltern können eigene Bilder hochladen, Objekte markieren, Fakten hinterlegen
und daraus eigene Wimmelbild-Aufgaben bauen.

**Kernentscheidungen:**

- neuer Aufgabentyp `wimmel`; `scene_tap` wird nicht verbogen
- 5 kuratierte Szenen umgesetzt („Am Hafen“, „Wald und Wiese“,
  „Unsere Stadt“, „Wasser, Energie und Klima“, „Medienwerkstatt“)
- pro Szene mehrere Aufträge und 13–20 Ziele mit kurzen Fakten
- keine Zeitpflicht, keine Bestrafung, sanfte Tipps
- Sterne und Münzen, aber kein Grind
- Eltern-Editor mit Bild-Upload, Hotspot-Zeichnen, Fakten, Test, Export
- alles offline und lokal; keine Cloud, keine Konten, kein Tracking
- Recraft nur für die eingebauten Szenen während der Entwicklung; **keine
  KI-Bildgenerierung zur Laufzeit**
- grober Aufwand: Vertical Slice 8–12 Personentage, Release 25–35 PT

**Aktueller Stand:** Kein Blocker mehr – alle 5 Szenen sind umgesetzt
(16.12.2026); 69 Recraft-Credits sind noch übrig.

---

## 1. TODO- und Arbeitsliste

> **Hinweis:** Diese Checkliste ist der ursprüngliche Soll-Plan. Der aktuelle
> Umsetzungsstand steht oben; insbesondere sind Core-Spiel, Lektion, Editor,
> Export/Import und Fundbuch bereits umgesetzt. Offen sind vor allem die
> finalen Recraft-Szenen und die Gerätetests für den Upload.

### 1.1 Vor dem Start zu entscheiden

- [ ] Primärplattform festlegen: Desktop + Android zuerst, Web zunächst nur
      Spielmodus? **Empfehlung: ja.**
- [ ] Sollen eigene Eltern-Bilder nur lokal bleiben oder als `.fillwimmel`
      exportierbar sein? **Empfehlung: lokal + expliziter Export.**
- [ ] Launch-Umfang: 5 Szenen mit je 1 Mission im MVP und 2–3 Missionen in
      V1.0? **Empfehlung: ja.**
- [ ] Eigener Spielplatz-Einstieg „Fills Wimmelwelt“ plus „Meine Lektionen“?
      **Empfehlung: beides.**
- [ ] Lehrer-/Klassenmodus über Export/Import ohne Konten? **Empfehlung: ja.**
- [ ] Englische Inhalte sofort oder später? **Empfehlung: Datenmodell
      vorbereiten, Inhalte zuerst Deutsch.**
- [ ] Recraft-Budget und Freigabe für 1 Prototyp-Szene. **Erst danach die
      restlichen 4 Szenen.**
- [ ] Eltern-Editor im Web? **Zurückstellen, bis Dateidialog/JS-Brücke
      getestet ist.**

### 1.2 Phase 0 – Spike (2–3 PT)

Ziel: riskante Technik früh prüfen, bevor viel UI gebaut wird.

- [ ] Szenenbild mit Pan/Zoom in einem `Control` darstellen.
- [ ] Normalisierte Hotspots (0..1) korrekt treffen, auch nach Zoom und
      Bildschirmgrößenwechsel.
- [ ] Tap vs. Drag unterscheiden.
- [ ] TTS-Fakt starten, stoppen, erneut starten; Musik absenken.
- [ ] `Image.load_from_file()` für `user://`-Bilder testen.
- [ ] `FileDialog` auf Desktop und Android testen.
- [ ] Web-Dateiimport prüfen oder bewusst auf „Spielen“ begrenzen.
- [ ] Performance auf einem schwachen Android-Gerät messen.
- [ ] Entscheidung dokumentieren, falls Android/Web-Upload nicht zuverlässig
      ist.

### 1.3 Phase 1 – Core-Game (6–8 PT)

- [ ] Task-Schema `wimmel` mit `items`, `missions`, `scene_image`,
      `image_size`, `fact`, `hint`.
- [ ] `WimmelGame`, `WimmelCanvas`, `WimmelHud`, `WimmelFactCard`,
      `WimmelResult`.
- [ ] Eine Testszene mit 4–5 Zielen.
- [ ] Intro, Suche, Fund, Wissenskarte, Abschluss.
- [ ] Gefundene Objekte markieren, Ziel-Leiste füllen.
- [ ] Falscher Tipp: freundlich, kein Abzug.
- [ ] Tipp-System und Sterne.
- [ ] Fortschritt in `SaveManager` unter `wimmel`, child-scoped.
- [ ] Münzen genau einmal pro Auftrag.
- [ ] Resume nach Neustart.
- [ ] Fehlendes/kaputtes Bild freundlich abfangen.
- [ ] Headless-Test `tools/check_wimmel.gd`.
- [ ] Desktop-Test.

### 1.4 Phase 2 – Integration (3–4 PT)

- [ ] `wimmel` in `LessonShell` einhängen.
- [ ] `wimmel` in `TaskGenerator.TYPE_ORDER` und `TASK_TYPES`.
- [ ] `TaskGenerator`-Validierung und Testvorschau.
- [ ] `ContentPacks.SUPPORTED_TASK_TYPES` erweitern.
- [ ] `tools/validate_lessons.py` und `tools/build_content_pack.py`.
- [ ] `data/task_types.json` neu exportieren.
- [ ] `MinigameHub`-Karte „Fills Wimmelwelt“.
- [ ] `ParentDashboard`-Button „Wimmel-Werkstatt“.
- [ ] `SaveManager.CHILD_SCOPED_KEYS` um `wimmel` ergänzen.
- [ ] `WimmelStore` als Autoload.
- [ ] `tools/run_checks.sh` erweitern.

### 1.5 Phase 3 – Eltern-Werkstatt (8–10 PT)

- [ ] Bild-Upload per Dateidialog und Drag & Drop.
- [ ] Bildvalidierung: PNG/JPG/WebP, max. 15 MB, min. 800 px, max. 4096 px
      bzw. 12 MP.
- [ ] Re-Encoding, EXIF-Strip, max. 2560 px lange Kante, Thumbnail 512 px.
- [ ] Rechte-Checkbox und Datenschutzhinweis.
- [ ] Hotspot-Editor: Rechteck, Polygon, Zoom, Pan, Undo/Redo.
- [ ] Objektfelder: Label, Fakt, Tags, Zielobjekt, TTS-Test.
- [ ] Auftrags-Editor: 1–3 Missionen, Ziele auswählen, Prompt, Tipp.
- [ ] Testmodus in der echten Kinderansicht.
- [ ] Speichern über `TaskLibrary.save_collection`.
- [ ] Liste, Bearbeiten, Duplizieren, Löschen, Bild-Cleanup.
- [ ] Speicherplatzanzeige.
- [ ] `.fillwimmel`-Export/Import mit Sicherheitsvalidierung.
- [ ] Tests: `check_wimmel_store.gd`, `check_wimmel_editor.gd`,
      `check_wimmel_pack.gd`.
- [ ] Android-/Desktop-Test.

### 1.6 Phase 4 – Content (umgesetzt am 16.12.2026)

- [x] 4 weitere Szenen mit `nano_banana_pro_4k` und Hafen-Referenz
      generieren (je 40 Credits; Rezept `docs/WIMMEL_QUALITY_RECIPE.md`).
- [x] Anatomie, Dichte, Schrift/Flaggen und jedes Ziel als Crop prüfen.
- [x] WebP + Thumbnails erzeugen, EXIF entfernen.
- [x] Hotspots anhand der Ziel-Crops setzen und auf Überschneidungen prüfen.
- [x] Kurze Fakten (77 Ziele) schreiben und auf Länge prüfen.
- [ ] TTS-Test auf allen Zielgeräten (Gerätetest offen).
- [x] Pro Szene 3–5 Missionen zusammenstellen (23 Aufträge gesamt, inkl.
      5 Hörsuchen mit je 5 Suchgeräuschen).
- [x] QA-Checkliste pro Szene (inkl. lokaler Retusche kleiner Textreste).
- [x] Lizenz-/Provenance-Einträge.
- [ ] `docs/WIMMEL_PLAN.md` und Store-Material aktualisieren.

### 1.7 Phase 5 – Polish und Release (4–6 PT)

- [ ] Fundbuch.
- [ ] Mini-Quiz.
- [ ] Lokale Statistik im Elternbereich.
- [ ] Tastatur-/Controller-Bedienung.
- [ ] Reduced Motion, Farbenblind-Sicherheit, Kontrast.
- [ ] Eltern-Anleitung, Lehrerhandreichung.
- [ ] Screenshots und Store-Texte.
- [ ] `tools/run_checks.sh` grün.
- [ ] Android-Export und Web-Export.
- [ ] Doku und Lizenzen aktualisiert.
- [ ] Release-Version bumpen.

### 1.8 Definition of Done

- [ ] Kind spielt eine Szene von Intro bis Abschluss.
- [ ] Jeder Fund öffnet eine Wissenskarte und wird vorgelesen.
- [ ] „Nochmal hören“ funktioniert; TTS stoppt beim Schließen.
- [ ] Falsche Tipps sind freundlich; Tipp-System und Sterne funktionieren.
- [ ] Fortschritt bleibt; Münzen genau einmal; Resume funktioniert.
- [ ] `wimmel` läuft in `LessonShell` und „Meine Lektionen“.
- [ ] Eltern können Bild hochladen, Objekte markieren, Fakten eingeben,
      testen, speichern, bearbeiten, löschen und exportieren.
- [ ] `.fillwimmel`-Import ist sicher; unsichere Pakete werden abgelehnt.
- [ ] Keine Netzwerkaufrufe, keine externen Libraries, keine Runtime-KI.
- [ ] Desktop und Android getestet; Web-Einschränkungen dokumentiert.
- [ ] `tools/run_checks.sh` grün.
- [ ] Doku und Lizenzen aktualisiert.
- [ ] Tastatur/Controller und Zoom funktionieren.
- [ ] Fehlende/kaputte Assets führen zu einer freundlichen Meldung, nicht zu
      einem Crash.

---

## 2. Produktkonzept

### 2.1 Vision

Fill reist als kleiner Forscher durch aufregende Orte und hilft beim Suchen.
Jede Szene ist ein Auftrag von Fill:

> „Komm mit zum Hafen! Finde vier Dinge, die hierher gehören. Ich erzähle dir
> etwas über jedes Ding.“

Das gibt dem Spiel einen roten Faden, ohne eine große Geschichte zu erzwingen.
Die Kinder sind nicht „bei einer Prüfung“, sondern im Fundbüro von Fill.

### 2.2 Zielgruppe und Lernziele

| Bereich | Was gefördert wird |
|---|---|
| Wahrnehmung | Figur-Grund-Unterscheidung, visuelles Differenzieren, Muster erkennen |
| Konzentration | Ausdauer, gezieltes Suchen, Aufmerksamkeit für Details |
| Sprache | Wortschatz, Artikel, Präpositionen, Hörverstehen, Aussprache |
| Sachwissen | Tiere, Pflanzen, Berufe, Verkehr, Wasser, Energie, Klima |
| Medienkompetenz | Bilder lesen, Bilddetails deuten, Informationen entnehmen |
| Motivation | selbstständiges Entdecken, Erfolgserlebnisse, Wiederholung ohne Langeweile |

Das Besondere: **Finden → Hören → Verstehen → Behalten.**  
Erst mit den Augen finden, dann über Bildausschnitt und Sprache erklärt
bekommen, später im Fundbuch wiederholen.

### 2.3 Gameplay-Loop

1. **Intro:** Fill begrüßt, der Auftrag wird vorgelesen und als Text angezeigt.
2. **Suchen:** Zoomen, verschieben, tippen.
3. **Richtiger Fund:**
   - handgezeichneter Ring und „Gefunden“-Stempel,
   - Wissenskarte mit Bildausschnitt,
   - Fakt wird automatisch vorgelesen,
   - „Nochmal hören“ und „Weiter“.
4. **Falscher Tipp:** sanftes Wackeln, freundlicher Satz, kein negativer Sound,
   kein Punktabzug.
5. **Fortschritt:** Zielkarten füllen sich, Fortschrittspunkte werden grün.
6. **Hinweis:** nach Inaktivität und über Tipp-Knopf.
7. **Abschluss:** Fill jubelt, Sterne, Münzen, Fakten-Zusammenfassung,
   optional Mini-Quiz.
8. **Fundbuch:** Alle entdeckten Fakten bleiben erhalten und können beliebig
   oft angehört werden.

### 2.4 Spielmodi

#### A. Wimmelwelt
Der kuratierte Hauptmodus. 5 Szenen, pro Szene mehrere Aufträge. Start über den
Spielplatz/MinigameHub. Sterne und Fundbuch-Karten werden gesammelt.

#### B. Meine Wimmelbilder
Eltern erstellen eigene Szenen. Sie erscheinen ausschließlich unter „Meine
Lektionen“ (`TaskLibrary`) und bewusst nicht im frei zugänglichen
Wimmel-Katalog. Geeignet für eigene Fotos, Zeichnungen des Kindes,
Ausflugsbilder, thematische Bilder für Klasse oder Gruppe.

#### C. Fills Fundbuch
Die Wissenssammlung. Jede Karte zeigt Bildausschnitt, Begriff mit Artikel,
kurzen Fakt, Vorlese-Knopf und optional „Mehr erfahren“. Der ruhige Gegenpol
zum Suchen; die Fakten verschwinden nicht nach dem Abschluss.

#### D. Hörsuche
Ein eigener Auftrag (`mode: "listen"`) pro Szene. Das Spiel spielt den Ton
eines noch nicht gefundenen Ziels automatisch ab (z. B. Dampflokomotive,
Buntspecht, Schulglocke, Wasserrad, Filmklappe). Das Kind sucht das passende
Ding im Bild; die Zielkarten zeigen keine Bilder oder Namen, nur Ton- und
Gefunden-Symbole. „Ton abspielen“ wiederholt den aktuellen Ton. Ein Treffer
auf ein anderes Ziel gibt einen freundlichen Hinweis und öffnet keine
Wissenskarte. Nach jedem richtigen Fund folgt der nächste Ton; Sterne,
Fortschritt und Fundbuch funktionieren wie in den Suchaufträgen.

#### E. Klassen-/Lehrermodus
Kein Accountsystem, sondern:
- Eltern/Lehrkräfte erstellen ein `.fillwimmel`-Paket,
- Import auf ein anderes Gerät,
- Kinder spielen ohne Anmeldung,
- Fortschritt bleibt lokal,
- kurze Lehrerhandreichung mit Lernzielen und Gesprächsfragen.

Das passt zur bestehenden „keine Konten, keine Cloud“-Linie der App.

### 2.5 Differenzierung nach Klassenstufe

| Stufe | Ziele | Objektgröße | Anzahl Ziele | Faktenlänge | Besonderheiten |
|---|---|---|---|---|---|
| Vorklasse | 3–4 | groß, kontrastreich | 3–4 | max. 80–90 Zeichen | keine Lesepflicht, alles wird vorgelesen, eine Aufgabe pro Durchgang |
| Klasse 1 | 4–5 | mittelgroß | 4–5 | max. 110 Zeichen | erste Kategorien, Artikel und Plural, einfache Positionswörter |
| Klasse 2 | 5–6 | kleiner, mehr Ablenkung | 5–6 | max. 140 Zeichen | Wald, Wetter, Lebensräume, kleine Quizfrage möglich |
| Klasse 3 | 6–8 | klein, ähnliche Formen | 6–8 | max. 160 Zeichen | Kategorien mit Ausschluss, Berufe, Verkehr, Stadt, Medien |
| Klasse 4 | 7–10 | klein, viele Distraktoren | 7–10 | max. 180 Zeichen | Transferfragen, „Mehr erfahren“, optionale Herausforderung |

Wichtig: **Schwierigkeit über Anzahl, Größe und Ähnlichkeit der Objekte – nicht
über Zeitdruck.** Ein Timer ist standardmäßig aus.

### 2.6 Wissenssystem

#### Wissenskarte
- automatisch erzeugter Bildausschnitt,
- Begriff, z. B. „die Gießkanne“,
- Fakt, z. B. „Mit einer Gießkanne gibst du den Pflanzen Wasser. Wasser
  brauchen sie zum Wachsen.“,
- Vorlese-Knopf,
- optional „Mehr erfahren“ für Klasse 3/4.

#### Faktenregeln
- 1–2 kurze Sätze, maximal 160–180 Zeichen.
- Präsens, aktiv, konkret.
- keine Abkürzungen, keine Emojis, keine URLs.
- Zahlen für Vorklasse ausschreiben.
- keine Angstmache, keine komplizierten Fachwörter ohne Erklärung.
- ein Fakt = eine Idee.
- fachlich prüfen und intern eine Quelle hinterlegen.

Beispiele:

| Stufe | Fakt |
|---|---|
| Vorklasse | „Bienen sammeln Nektar aus Blüten. Daraus machen sie Honig.“ |
| Klasse 1 | „Eine Kuh gibt Milch. Aus Milch werden Butter und Käse gemacht.“ |
| Klasse 2 | „Ein Specht klopft mit dem Schnabel an den Baum. So findet er Insekten unter der Rinde.“ |
| Klasse 3 | „Die Ampel regelt den Verkehr. Rot heißt: stehen bleiben.“ |
| Klasse 4 | „Solarzellen machen aus Sonnenlicht Strom. Dieser Strom ist erneuerbar.“ |

#### Mini-Quiz
Nach dem Abschluss einer Szene 1–3 Fragen, die sich nur auf die gehörten Fakten
beziehen. Kein Timer, keine Bestrafung, Auflösung mit Erklärung. Für Vorklasse
standardmäßig aus, ab Klasse 2 optional an.

#### Fundbuch
Karten dauerhaft sammeln, Fakten erneut hören, nach Szene filtern, Fortschritt
sehen. Gleichzeitig Wiederholung, Motivation und Gesprächsanlass für Eltern.

### 2.7 Belohnungen

- **Forschersterne:** 3 Sterne ohne Tipp, 2 Sterne mit 1–2 Tipps, 1 Stern fürs
  Abschließen. Keine Abwertung wegen falscher Tipps.
- **Münzen:** einmalig pro Auftrag, keine Münzen für bloßes Wiederholen.
- **Sticker:** optional pro Szene ein Wimmel-Sticker für das Stickeralbum.
- **Fundbuch:** dauerhafte Sammlung als intrinsische Belohnung.
- **Fill-Feedback:** Jubel, ruhige Animation, keine laute Dauerbeschallung.
- **Kein Streak-Druck, keine Bestrafung, keine Werbung, keine Kaufanreize.**

Vorschlag Münzbalance: 2 Münzen pro Auftrag, +3 Bonus, wenn alle Aufträge einer
Szene geschafft sind. Gegen die bestehende Wirtschaft testen.

### 2.8 Barrierefreiheit und Kinderschutz

- Zoom bis 3×, Verschieben per Finger/Maus, Doppeltipp zum Zoomen.
- Große Touch-Ziele, auch wenn das Objekt klein ist.
- Vorlesen automatisch, Text optional; kein Lesen notwendig.
- Tastatur-/Controller-Modus mit freiem Fadenkreuz und Enter/A.
- Farbenblind-sichere Markierungen: Ring + Häkchen + Form, nicht nur Farbe.
- Reduced-Motion-Option; keine Blitze.
- Kein Zeitdruck; Pause jederzeit.
- „Tipp“-Knopf und sanfte automatische Hinweise.
- Keine externen Links im Kinderbereich.
- Elternbereich PIN-geschützt.
- Keine Uploads in die Cloud.
- Keine Fotos von Kindern als Upload empfehlen; Hinweis im Editor.
- Keine personalisierten Werbedaten, kein Tracking.

Für blinde Kinder ist ein Wimmelbild naturgemäß schwierig. Optionale spätere
Erweiterung: **Hör-Modus** mit Szenenbeschreibung und Positionshinweisen
(„oben links, neben dem Baum“). Nicht als Versprechen für Version 1 einplanen.

---

## 3. Inhalte und Recraft-Produktion

### 3.1 Szenenmatrix

**Umgesetzt:** 5 Szenen (Hafen, Wald und Wiese, Unsere Stadt, Wasser/Energie/
Klima, Medienwerkstatt) mit 78 Objekten (77 Ziele + 1 Nicht-Ziel) und
23 Aufträgen (davon 5 Hörsuchen mit je 5 Suchgeräuschen). Die früheren
Entwürfe „Fills bunter Garten“ und „Auf dem Bauernhof“ wurden verworfen und
entfernt. Weitere Themen nur auf Wunsch.

| Stufe | Szene | Aufträge | Ziele | Wissensfokus |
|---|---|---|---|---|
| Klasse 2 | **Am Hafen** | Hafen; Tiere am Hafen; Große Dinge; Freizeit; Genau hinschauen; Hörsuche | Leuchtturm, Fischerboote, Segelboote, Hafenkran, Fähre, Seehund, Möwen, Hafenhund, Ente, Dampflokomotive, Rutsche, Schaukel, Eiswagen, Museum; Ball, Buch, Schubkarre, Eimer, Handwagen, Wippe | Schiffe, Tiere, Hafenarbeit, Freizeit, genaues Beobachten, Hörverstehen |
| Klasse 2 | **Wald und Wiese** | Tiere im Wald; Natur entdecken; Genau hinschauen; Hörsuche | Buntspecht, Eule, Rehe, Igel, Biber; Schmetterling, Libelle, Ameisenhaufen, morscher Baumstamm, Farn, Baumkrone, Bach; Brücke, Förster, Picknickkorb | Waldtiere, Pflanzen, Lebensräume, genaues Beobachten, Naturgeräusche |
| Klasse 3 | **Unsere Stadt** | Sicher unterwegs; Orte in der Stadt; Menschen bei der Arbeit; Hörsuche | Ampel, Zebrastreifen, Polizist am Zebrastreifen, blauer Fahrradhelm, Bus; Rathaus, Bücherei, Schule, Markt; Feuerwehr, Arztpraxis, Bäckerei, Baustelle | Verkehr, Orte, Berufe, Gemeinschaft, Stadtgeräusche |
| Klasse 4 | **Wasser, Energie und Klima** | Erneuerbare Energie; Wasser sparen; Klimafreundlich unterwegs; Natur und Klima schützen; Hörsuche | Windräder, Solaranlage, Wasserrad; Regentonne, bunte Gießkanne, Wasserhahn, Brunnen; Lastenfahrrad, Elektrobus; Mülltrennung, großer Baum, Gewächshaus, Insektenhotel | Energie, Wasser, Mobilität, Klimaschutz, Hörverstehen |
| Klasse 3 | **Medienwerkstatt** (Klasse 3/4) | Medien machen; Geschichten und Bilder; Digital und sicher; Hörsuche | Filmkamera, Filmklappe, Puppentheater, Studiomikrofon, Radio, Druckerpresse; Bücherregal, Bilderbuch, Maltablet, Plakat, aufgeschlagene Zeitung, Fernseher; Laptop, Vorhängeschloss, Router, Kopfhörer | Medienarten, Gestaltung, Digitalität, Sicherheit, Medien-Geräusche |

**Erweiterungsideen:** Europa-Marktplatz, Bahnhof, Strand, Weltall,
Krankenhaus, Feuerwehrwache, Verkehrszentrum.

Pro Szene:
- 12–20 markierte Objekte,
- 3–8 Ziele pro Auftrag,
- 8–12 Fakten,
- 1–3 Distraktoren mit kurzem Label, aber ohne Faktkarte,
- 1–3 Aufträge.

### 3.2 Gestaltungsregeln für die Szenen

- 16:9, 4K-Quelle (5504×3072 mit `nano_banana_pro_4k`), Laufzeitfassung
  2560 px lange Kante (2560×1429).
- Wasserfarben-Storybook-Stil von Fill: warmes Papier, weiche Tuschekonturen,
  Teal/Gold/Terrakotta.
- Vordergrund, Mittelgrund, Hintergrund; Objekte dürfen teilweise verdeckt
  sein, müssen aber erkennbar bleiben.
- Keine Schrift, keine Buchstaben, keine Zahlen, keine Logos, keine
  Wasserzeichen im Bild.
- Keine erschreckenden Figuren, keine Waffen, keine Markenprodukte, keine
  kulturellen Klischees.
- Vielfalt: unterschiedliche Hautfarben, Rollstuhl, Brille, verschiedene
  Altersgruppen – selbstverständlich und nicht als „Deko“.
- Zielfläche nicht unter der HUD/Target-Leiste verstecken.
- Keine doppelten, verwechselbaren Zielobjekte.
- Objekte natürlich einbetten, nicht wie nachträglich hineinkopiert.

**Dichte-Regel (wichtig):** Ein Wimmelbild ist kein einzelnes Motivbild. Die
ganze Fläche muss mit vielen gleichzeitigen kleinen Geschichten gefüllt sein –
Zielgröße 30–80 Figuren/Tiere und hunderte Details, keine leeren Rasen- oder
Himmelsflächen als Bildmitte. Große Zielobjekte dürfen im Vordergrund stehen,
aber das Bild lebt von den parallelen Mikro-Szenen. Die Hafen-Szene nutzt
`nano_banana_pro_4k` mit einer Wimmelbild-Referenz und explizitem Dichte-Prompt;
die früheren Entwürfe Garten und Bauernhof wurden verworfen und entfernt.

### 3.3 Recraft-Workflow

**Verbindlich ist `docs/WIMMEL_QUALITY_RECIPE.md`.** Recraft wird nur während
der Entwicklung für die eingebauten Szenen genutzt. In der App gibt es
**keinen KI-Bildgenerator**. Eltern laden eigene Bilder hoch. Das bleibt
offline, datenschutzfreundlich und kostenfrei.

Der frühere Custom-Style-Workflow (aus ruhigen Fill-Landschaftsbildern) wurde
für Wimmelbilder verworfen, weil er zu aufgeräumte Szenen erzeugte.

#### Schritt 1: Referenz vorbereiten
Die Hafen-Szene (`docs/candidates/wimmel_hafen_4k.webp`) als Dichte-, Stil-
und Qualitätsreferenz hochladen (optional zusätzlich das ursprüngliche
Nutzer-Wimmelbild). Die Referenz nur für Stil/Dichte nutzen, nicht 1:1
kopieren.

#### Schritt 2: Szene generieren
Mit `recraft.image_edit` und `nano_banana_pro_4k` (16:9, `n=1`, 4K) eine
komplett neue Szene erzeugen. Prompt: Dutzende parallele Mikro-Geschichten,
„edge to edge“, „no single main subject“, erhöhter Blickwinkel, 15–25
Requisiten, 8–14 klare Zielobjekte, explizite Anatomie-Regeln (ein Kopf,
zwei Arme, zwei Beine, fünf Finger/Zehen; Vierbeiner vier Beine; Vögel zwei
Beine und zwei Flügel; nichts schwebend), keine Schrift, keine Logos, keine
Flaggen. 40 Credits pro Szene einplanen.

#### Schritt 3: Korrigieren
Mit `recraft.image_edit` gezielt Dinge ergänzen oder entfernen:
- „remove all text and signage“
- „remove all flags“
- „make the bee larger and more recognizable“

#### Schritt 4: Aufbereiten
- 4K-Quelle unter `docs/candidates/<name>_4k.webp` archivieren,
- Laufzeitfassung auf 2560 px lange Kante verkleinern,
- als WebP mit guter Qualität speichern,
- Thumbnail 512 px erzeugen,
- Metadaten/EXIF entfernen.

#### Schritt 5: Qualitätskontrolle
Checkliste pro Szene:
- [ ] Alle geplanten Zielobjekte sind vorhanden.
- [ ] Jedes Zielobjekt ist eindeutig erkennbar und vollständig im Hotspot.
- [ ] Keine Schrift, Logos, Flaggen, Wasserzeichen.
- [ ] Keine erschreckenden oder unpassenden Inhalte.
- [ ] Keine kulturellen Klischees.
- [ ] Hände, Tiere, Gesichter anatomisch korrekt; keine schwebenden Figuren.
- [ ] Zielflächen nicht am Rand oder unter UI.
- [ ] Wasserfarben-Stil passt zu Fill.
- [ ] Dichte wie ein klassisches Wimmelbild, keine leeren Flächen.

#### Schritt 6: Hotspots setzen
Recraft liefert keine Koordinaten. Die Hotspots werden **manuell im
Wimmel-Editor** gesetzt – mit demselben Editor, den auch Eltern nutzen. Ein
Editor, zwei Zielgruppen. Jedes Ziel wird zusätzlich als eigener Bildausschnitt
gegen Label und Fakt geprüft.

#### Lizenz und Provenance
- Recraft-Assets unter der bestehenden **Fill Art License 1.0** dokumentieren.
- Einträge in `ASSET_PROVENANCE.md`, `LICENSES/ART-ASSETS.md` und `NOTICE`
  ergänzen.
- Eltern-Uploads sind **nicht** Teil dieser Lizenz und bleiben lokal.
- Keine Recraft-Bilder ohne dokumentierte Herkunft ins Repo legen.

#### Budget
Pro 4K-Szene werden 40 Credits benötigt. Die 4 weiteren Szenen kosteten
zusammen 160 Credits und wurden ohne Modell-Wiederholung umgesetzt.
Stand 16.12.2026: 69 Credits übrig.

### 3.4 Redaktionelle Faktenprüfung

Für jede Szene eine kleine Content-Spezifikation anlegen:

```json
{
  "scene_id": "hafen",
  "title": "Am Hafen",
  "grade": 2,
  "facts": [
    {
      "item_id": "lighthouse",
      "label": "der Leuchtturm",
      "fact": "Ein Leuchtturm steht an der Küste. Sein Licht zeigt Schiffen den sicheren Weg.",
      "source": "Grundlagen Sachunterricht, redaktionell geprüft",
      "reviewed_by": "Name",
      "reviewed_at": "2026-12-14"
    }
  ]
}
```

Prüfkriterien:
- fachlich korrekt,
- altersgerecht formuliert,
- keine gefährlichen Handlungsempfehlungen (z. B. Pilze probieren),
- keine Werbung, keine Marken,
- TTS-Test: Wird alles verständlich vorgelesen?
- kürzen, wenn die Karte länger als ca. 8 Sekunden spricht.

---

## 4. Technischer Plan

### 4.1 Architekturentscheidung

**Empfehlung: neuer Aufgabentyp `wimmel` plus eigene Spielszene.**

Warum nicht `scene_tap` erweitern?
- `scene_tap` ist für „höre einen Befehl und tippe ein Bild an“ gedacht.
- Es hat ein einziges richtiges Ziel.
- Keine Ziel-Liste, keine mehreren Funde, keine Fakten, kein Zoomen, kein
  Fortschritt.
- Eine Erweiterung würde bestehende Aufgaben und die Validierung brechen.

Der neue Typ nutzt:
- `LessonShell` für den Einstieg aus Lektionen,
- `TaskLibrary` für Eltern-Aufgaben,
- `ContentPacks` für teilbare Inhalte,
- `SaveManager` für Fortschritt,
- `CoinManager` für Belohnungen,
- `TTSManager` für Fakten,
- `SFXManager` für sanfte Sounds,
- `FillTheme` für die UI,
- `MinigameHub` für den freien Einstieg.

### 4.2 Neue Dateien und Änderungen

```text
src/minigames/wimmel/
  WimmelGame.gd / .tscn          # Spielzustand, Intro, Hörsuche, Abschluss
  WimmelCanvas.gd                # Zoom, Pan, Hit-Test, Fadenkreuz
  WimmelHud.gd / .tscn           # Auftrag, Fortschritt, Tipps, Ziel-Leiste
  WimmelFactCard.gd / .tscn      # Wissenskarte mit Bildausschnitt + TTS
  WimmelResult.gd / .tscn        # Sterne, Münzen, Quiz, Fundbuch-Zugang
  WimmelAlbum.gd / .tscn         # Fills Fundbuch
  WimmelCatalog.gd               # Built-in- und Eltern-Szenen zusammenführen
  WimmelSchema.gd                # Parsen/Validieren des Task-Dicts

src/parent_zone/
  WimmelEditorView.gd / .tscn    # Wimmel-Werkstatt
  WimmelEditorCanvas.gd          # Hotspots zeichnen, verschieben, zoomen
  WimmelPackView.gd / .tscn      # Export/Import von .fillwimmel-Paketen

src/autoload/
  WimmelStore.gd                 # Bildimport, Optimierung, Speicher, Cleanup

data/wimmel/
  catalog.json
  scenes/
    hafen.json
    wald.json
    stadt.json
    klima.json
    medien.json

assets/wimmel/
  scenes/*.webp
  thumbs/*.webp
  ui/*.png
```

Änderungen an bestehenden Dateien:
- `src/core_ui/LessonShell.gd`: Branch für `"wimmel"`.
- `src/core_ui/MinigameHub.gd`: Karte/Einstieg „Fills Wimmelwelt“.
- `src/parent_zone/ParentDashboard.gd`: Button „Wimmel-Werkstatt“.
- `src/parent_zone/TaskGenerator.gd`: Typ `wimmel`, Default-Task, Validierung,
  Editor-Sprung, Vorschau.
- `src/autoload/ContentPacks.gd`: `wimmel` in `SUPPORTED_TASK_TYPES`.
- `src/autoload/SaveManager.gd`: `wimmel` in `CHILD_SCOPED_KEYS`.
- `project.godot`: `WimmelStore` als Autoload.
- `data/task_types.json`: neu generieren.
- `tools/validate_lessons.py`: `wimmel` in `KNOWN_TASK_TYPES` + Validierung.
- `tools/build_content_pack.py`: `wimmel` erlauben.
- `tools/run_checks.sh`: neue Wimmel-Tests einhängen.
- Doku: README, FEATURES, ARCHITECTURE, CHANGELOG, CONTENT_UPDATES, PRIVACY,
  LICENSES, ASSET_PROVENANCE.

### 4.3 Datenmodell

Ein Wimmelbild ist eine Aufgabe mit Szenenbild, Objekten und Aufträgen.
Koordinaten werden **normalisiert (0..1)** gespeichert, damit sie unabhängig
von Auflösung und Bildschirmgröße sind.

```json
{
  "id": "hafen",
  "type": "wimmel",
  "wimmel_version": 1,
  "title": "Am Hafen",
  "grade": 2,
  "subject": "fill_sachunterricht",
  "language": "de",
  "scene_image": "res://assets/wimmel/scenes/hafen.webp",
  "image_size": [2560, 1429],
  "items": [
    {
      "id": "lighthouse",
      "label": "der Leuchtturm",
      "hitbox": {
        "shape": "rect",
        "rect": [0.17, 0.02, 0.055, 0.24]
      },
      "tags": ["meer", "technik"],
      "fact": "Ein Leuchtturm steht an der Küste. Sein Licht zeigt Schiffen den sicheren Weg.",
      "fact_more": "Leuchttürme gibt es schon seit vielen hundert Jahren. Früher brannten darin Feuer.",
      "wrong_hint": ""
    },
    {
      "id": "bakery",
      "label": "die Bäckerei",
      "hitbox": {
        "shape": "rect",
        "rect": [0.7, 0.1, 0.115, 0.21]
      },
      "tags": ["hafen"],
      "fact": "",
      "wrong_hint": "Das ist die Bäckerei. Sie ist diesmal nicht gesucht."
    }
  ],
  "missions": [
    {
      "id": "hafen",
      "label": "Am Hafen",
      "prompt": "Finde 4 Dinge, die zum Hafen gehören.",
      "spoken": "Finde vier Dinge, die zum Hafen gehören.",
      "targets": ["lighthouse", "fishing_boat", "sailing_boat", "crane"],
      "hint": "Schau links zum Leuchtturm, aufs Wasser und zum großen Kran."
    }
  ],
  "quiz": [],
  "rewards": {
    "coins": 2
  },
  "meta": {
    "source": "builtin",
    "author": "Fill",
    "license": "Fill Art License 1.0",
    "reviewed_at": "2026-12-14"
  }
}
```

Wichtige Felder:
- `hitbox.shape`: `rect` oder `polygon`.
- `rect`: `[x, y, w, h]`, normalisiert.
- `points`: Liste normalisierter Punkte für freie Formen.
- `fact`: Pflicht für Zielobjekte, max. 160 Zeichen (Vorklasse 90).
- `wrong_hint`: optional für markierte Nicht-Ziele.
- `sound`: optionaler `res://assets/audio/...`-Pfad für die Hörsuche.
- `missions[].targets`: IDs der Zielobjekte.
- `missions[].mode`: `find` (Standard) oder `listen` (Hörsuche; jedes Ziel
  braucht dann `sound`).
- `crop_padding`: Rand um den Bildausschnitt der Wissenskarte.
- `meta.source`: `builtin`, `parent` oder `imported`.
- `wimmel_version`: Schema-Version für spätere Migrationen.

Für **mehrere Missionen** ist das Modell vorbereitet. Der MVP kann mit genau
einer Mission starten; UI und Fortschrittsstruktur sollten aber mehrere
Missionen von Anfang an zulassen.

### 4.4 Spiel-Laufzeit

#### WimmelGame
Zustände:  
`INTRO → MISSION_SELECT (optional) → SEARCH → FACT → COMPLETE → QUIZ → ALBUM`

- Signal `mission_completed(mission_id, stars, hints)`.
- Signal `scene_completed(scene_id)`.
- Signal `exit_requested`.
- Lädt Task-Dict, validiert es, löst `scene_image` auf.
- Bei fehlendem/kaputtem Bild: freundliche Fehlerkarte, kein Crash,
  Elternhinweis.
- Bei zu neuer `wimmel_version`: „Dieses Wimmelbild braucht eine neuere
  Fill-Version.“

#### WimmelCanvas
- Bild in den verfügbaren Bereich einpassen.
- Zoom 1×–3×, Pan mit Finger/Maus, Pinch, Mausrad, Doppeltipp.
- Klick/Tap vs. Drag unterscheiden (Bewegungsschwelle, z. B. 10–12 px).
- Normalisierte Koordinaten in Bildpixel und zurück umrechnen.
- Hit-Test von oben nach unten; bei Überlappung gewinnt das oberste Objekt.
- Tastatur-/Controller-Fadenkreuz: Pfeile bewegen, Enter/A tippt.
- Optionaler „Assistenzmodus“ für Kinder, die ein Raster zum Abscannen
  brauchen.
- Gefundene Objekte mit Ring/Häkchen markieren, nicht mit greller Farbe.
- Kein Dauer-Rendering von Overlays; nur bei Zustandsänderung.

#### WimmelHud
- oben: Zurück, Szenentitel, Ton an/aus, Fortschritt.
- darunter: Auftragstext + Vorlese-Knopf.
- unten: Ziel-Leiste mit Bildausschnitten oder Kategorie-Zähler.
- seitlich/unten: Tipp-Knopf, Pause.
- Auf kleinen Bildschirmen: Ziel-Leiste einklappbar, große Touchflächen.

#### WimmelFactCard
- Dimmt den Hintergrund leicht ab, blockiert Eingaben.
- Zeigt Bildausschnitt (aus der Szene berechnet), Label, Fakt.
- Startet TTS automatisch.
- „Nochmal hören“, „Weiter“.
- Beim Schließen: TTS stoppen, Musik wieder anheben.
- Wenn TTS nicht verfügbar: Text groß anzeigen, Vorlese-Knopf ausblenden.
- Keine automatische Weiterleitung; das Kind entscheidet.

#### TTS
- `TTSManager.speak(fact, language)`.
- Immer nur eine Sprachausgabe gleichzeitig.
- Bei neuem Fund: laufende Ausgabe stoppen, neue starten.
- `speak_finished` für UI-Status nutzen.
- Musik während der Wissenskarte absenken, danach wiederherstellen.
- TTS-Text von Markup/Emojis/URLs befreien.
- Sprache pro Szene (`de`/`en`) möglich; deutsche Inhalte zuerst.

#### Fortschritt und Speicherung
Neuer Save-Bereich `wimmel`, child-scoped:

```json
"wimmel": {
  "missions": {
    "hafen/hafen": {
      "found": ["lighthouse", "fishing_boat"],
      "completed": false,
      "stars": 0,
      "hints": 0,
      "coins_awarded": false,
      "last_played": 1760000000
    }
  },
  "album": {
    "hafen/lighthouse": {
      "label": "der Leuchtturm",
      "fact": "Ein Leuchtturm steht an der Küste. Sein Licht zeigt Schiffen den sicheren Weg.",
      "found_at": 1760000000
    }
  }
}
```

- Nach jedem Fund speichern (mit Debounce, nicht bei jedem Frame).
- Beim Verlassen fragen: „Weitermachen oder neu starten?“
- Beim Wiederöffnen gefundene Objekte wiederherstellen.
- Wenn ein Objekt aus der Aufgabe entfernt wurde, unbekannte IDs beim Laden
  ignorieren.
- Münzen nur einmal pro Auftrag; `coins_awarded` verhindert Doppelvergabe.
- Sterne pro Auftrag; Szenenabschluss zeigt die Summe.
- Fortschritt ist pro Kind getrennt; Eltern-Szenen sind für alle Kinder
  sichtbar.

#### Belohnungen
- `CoinManager.add_coins(amount)`.
- Einmalig pro Auftrag; keine Wiederholungs-Münzen.
- Optional Sticker über das bestehende Sticker-System.
- Keine doppelte Belohnung, wenn dieselbe Wimmel-Aufgabe in einer Lektion
  läuft.
- `SaveManager.is_minigames_enabled()` respektieren, wenn der Einstieg über den
  Spielplatz erfolgt; als Lernaufgabe in „Meine Lektionen“ bleibt es verfügbar.

### 4.5 Eltern-Werkstatt

#### Einstieg
Elternbereich → PIN → **Wimmel-Werkstatt**.

Liste:
- Thumbnail, Titel, Stufe, Anzahl Aufträge, Status
- Aktionen: Bearbeiten, Testen, Duplizieren, Exportieren, Löschen
- „Neues Wimmelbild“

#### Wizard

**Schritt 1: Bild**
- „Bild auswählen“ (PNG/JPG/WebP) oder „Vorlage verwenden“.
- Vorschau, Drehen, optional zuschneiden.
- Hinweis: „Bilder bleiben auf diesem Gerät. Es wird nichts hochgeladen.“
- Checkbox: „Ich habe das Recht, dieses Bild zu verwenden.“
- Warnung: „Bitte keine Fotos anderer Kinder oder personenbezogene Bilder
  hochladen.“

**Schritt 2: Objekte markieren**
- Rechteck-Werkzeug, Polygon-Werkzeug, Auswahl/Verschieben.
- Zoom/Pan, Undo/Redo.
- Pro Objekt:
  - Label mit Artikel („die Gießkanne“),
  - Fakt (Pflicht, wenn Ziel),
  - Tags (z. B. „meer“, „tier“),
  - „Ist Zielobjekt?“,
  - optional `wrong_hint`,
  - TTS-Vorschau.
- Objektliste mit Auswahl-Synchronisation.
- Validierung:
  - Hotspot innerhalb des Bildes,
  - Mindestgröße für Touch,
  - keine komplett überlappenden Objekte ohne Warnung,
  - Faktenlänge,
  - keine URLs/Emojis,
  - Zielobjekte haben Fakten.

**Schritt 3: Aufträge bauen**
- 1–3 Aufträge.
- Pro Auftrag: Titel, Prompt (Text + gesprochene Version), Ziele aus den
  markierten Objekten auswählen, optionaler Tipp.
- Vorschau: „So sieht der Auftrag für das Kind aus.“
- Kategorie-Auftrag: alle Objekte mit einem Tag als Ziele.

**Schritt 4: Testen**
- Startet die echte Kinderansicht mit dem aktuellen Entwurf.
- Nach dem Test zurück in den Editor.
- Test auf verschiedenen Bildschirmgrößen (Handy/Tablet/Desktop).

**Schritt 5: Speichern und freigeben**
- Stufe und Fach wählen.
- Als Sammlung in `TaskLibrary` speichern.
- Erscheint unter „Meine Lektionen“ und im Wimmel-Katalog bei „Eigene Bilder“.
- Optional: nur für ausgewählte Kinder freigeben (Phase 2).
- Export als `.fillwimmel`-Datei.
- Löschen mit Bestätigung und Bild-Cleanup.

#### Bildimport-Pipeline

```text
FileDialog / Drag & Drop
  → Datei lesen
  → Größe prüfen (max. 15 MB)
  → Image.load_from_file()
  → Maße prüfen (min. 800 px, max. 4096 px, max. 12 MP)
  → EXIF/Metadaten durch Re-Encoding entfernen
  → auf max. 2560 px lange Kante skalieren
  → als WebP/PNG in user://wimmel/assets/<uuid>/scene.webp speichern
  → Thumbnail 512 px erzeugen
  → Task-Dict mit scene_image-Pfad speichern
```

Wichtig:
- **Kein `load()` für user://-Bilder**, sondern `Image.load_from_file()` +
  `ImageTexture.create_from_image()`.
- Dateinamen nie vom Nutzer übernehmen; UUID verwenden.
- Schreiben atomar: `.tmp` schreiben, dann umbenennen.
- Bei Fehler: ursprüngliche Datei nicht beschädigen, klare Fehlermeldung.
- Speicherplatz anzeigen; verwaiste Bilder beim Löschen aufräumen.
- Auf Web/Android früh testen, ob der native Dateidialog funktioniert.
  Falls nicht: erst Desktop/Android-lokal freigeben, Web nur zum Spielen.

#### Export/Import `.fillwimmel`

Ein eigenes Paketformat, weil Content-Packs reine JSON-Dateien sind und keine
Binärbilder enthalten können.

```text
mein-wimmelbild.fillwimmel  (ZIP)
  manifest.json
  scene.webp
  thumb.webp
  audio/... (optional, später)
```

`manifest.json`:
```json
{
  "format": "fill.wimmel",
  "version": 1,
  "min_app_version": "1.4.0",
  "task": { "...": "das komplette Wimmel-Task-Dict" },
  "checksums": {
    "scene.webp": "sha256..."
  }
}
```

Sicherheit beim Import:
- Nur erlaubte Einträge: `manifest.json`, `scene.webp`, `thumb.webp`, später
  Audio.
- Keine absoluten Pfade, kein `..`, keine Backslashes.
- Maximale Anzahl Einträge, maximale Gesamtgröße, maximale Einzeldatei.
- Bild nur als PNG/JPEG/WebP; kein SVG, GIF, HTML, JavaScript.
- Nach dem Entpacken neu validieren und neu kodieren.
- Neue UUID vergeben; bestehende Szenen nicht überschreiben.
- Import-Vorschau: Bild, Titel, Stufe, Anzahl Objekte, Fakten.
- Warnung: „Nur Pakete von vertrauenswürdigen Personen importieren.“
- Keine Ausführung von Code aus dem Paket.

### 4.6 Integration in die bestehende App

#### LessonShell
- Neuer Branch `"wimmel"` im Task-Dispatch.
- `WimmelGame` als Control einhängen.
- Bei Abschluss: bestehenden Lesson-Fortschritt markieren, keine doppelte
  Reward-Logik.
- Bei Abbruch: sauber zurück, Fortschritt bleibt.
- Der Task zählt als eine Aufgabe in der Lektion.

#### TaskGenerator
- `wimmel` in `TYPE_ORDER` und `TASK_TYPES`.
- Beim Typ `wimmel`: Hinweis „Wird im Wimmel-Editor bearbeitet“ + Button.
- Default-Task mit einer Mission.
- Validierung für gespeicherte Wimmel-Tasks.
- Vorschau über `WimmelGame` im Testmodus.
- `data/task_types.json` neu exportieren.
- HTML-Creator: `wimmel` erscheint als Typ; für komfortables Bearbeiten auf den
  Elternbereich verweisen.

#### MinigameHub
- Vierte Karte „Fills Wimmelwelt“.
- Öffnet den Wimmel-Katalog.
- Katalog: Stufenfilter, kuratierte Szenen, „Eigene Bilder“, Sterne/Fortschritt,
  Zurück zum Spielplatz.

#### ContentPacks
- `wimmel` in `SUPPORTED_TASK_TYPES`.
- Built-in-Szenen dürfen `res://`-Bilder referenzieren.
- `user://`-Bilder in Content-Packs ablehnen; dafür `.fillwimmel` nutzen.
- `min_app_version` beachten.
- Validator um Wimmel-Regeln erweitern.

#### SaveManager
- `"wimmel"` in `CHILD_SCOPED_KEYS`.
- Kein neues Save-Schema für bestehende Daten; der neue Schlüssel wird einfach
  ergänzt.
- Migration: fehlender Schlüssel = leerer Fortschritt.

#### Elternbereich
- Neuer Button „Wimmel-Werkstatt“.
- Optional eigener Fortschrittsbereich: Szenen gespielt, Aufträge abgeschlossen,
  Sterne, Tipps, zuletzt gespielt.
- „Fortschritt löschen“ löscht Wimmel-Fortschritt, aber **nicht** die selbst
  erstellten Bilder; dafür gibt es eine separate Löschfunktion.

### 4.7 Plattformen

| Plattform | Empfehlung |
|---|---|
| Linux/Windows/macOS | Vollversion inklusive Eltern-Editor, Dateidialog, Export/Import |
| Android-Tablet/Phone | Vollversion anstreben; Dateidialog und Speicher früh testen |
| Web/itch.io | Erst Spielen der Built-in-Szenen; Eltern-Editor später oder nur mit JS-Dateibrücke |
| TV/Beamer | Spielen im Großformat über `MinigameCabinet`; Editor nicht nötig |

Wichtige offene technische Punkte:
- Funktioniert `FileDialog` mit `ACCESS_FILESYSTEM` auf Android zuverlässig?
- Kann der Web-Build Dateien über JavaScriptBridge einlesen?
- Wie verhält sich `Image.load_from_file()` bei EXIF-rotierten Handyfotos?
- Wie viel `user://`-Speicher steht auf Web/Android realistisch zur Verfügung?

Diese Punkte gehören in einen frühen Spike, bevor der Editor komplett gebaut
wird.

### 4.8 Tests und CI

Neue Tests:
- `tools/check_wimmel.gd`: Task laden, Fund simulieren, Wissenskarte,
  TTS-Aufruf, Fortschritt, Abschluss, Münzen nur einmal, Neustart, fehlendes
  Bild.
- `tools/check_wimmel_store.gd`: Bildimport, Größenlimits, Re-Encoding,
  Thumbnail, Löschen, Cleanup, ungültige Dateien.
- `tools/check_wimmel_pack.gd`: gültiges `.fillwimmel`, Pfad-Traversal,
  Zip-Bombe, falsches Format, zu große Dateien.
- `tools/check_wimmel_editor.gd`: Hotspots anlegen, validieren, speichern,
  laden, bearbeiten, löschen.
- `tools/validate_wimmel.py`: JSON-Schema, Hotspot-Grenzen, Ziel-IDs,
  Faktenlängen, Bildmaße, Dateipfade.
- `tools/run_checks.sh`: neue Schritte einhängen.
- `tools/validate_lessons.py`: `wimmel` als bekannten Typ ergänzen.
- `tools/export_task_types.gd` + `generate_creator_task_types.py --check`:
  Task-Typen synchron halten.

Testkommandos:

```bash
python3 tools/validate_wimmel.py
FILL_SAVE_DIR=/tmp/fill-wimmel-save \
  godot --headless --path . --script res://tools/check_wimmel.gd
FILL_WIMMEL_DIR=/tmp/fill-wimmel-assets \
  FILL_SAVE_DIR=/tmp/fill-wimmel-save \
  godot --headless --path . --script res://tools/check_wimmel_store.gd
tools/run_checks.sh
```

Manuelle Tests:
- Desktop 1280×720 und 1920×1080.
- Android-Tablet und -Phone, Touch, Pinch, Drehen.
- Web-Build: Laden, Spielen, TTS, Speichern.
- Kindertest mit 5–8 Kindern: Einstieg, Auftrag, Faktenkarten, Tipps.
- Elterntest mit 3 Eltern: Bild hochladen, 3 Objekte markieren, Fakt eingeben,
  testen, speichern – ohne Hilfe.
- TTS-Test auf allen Zielgeräten.
- Performance: Ladezeit, Speicher, Pan/Zoom auf schwachem Android-Gerät.
- Sicherheit: manipulierte JSONs, große Bilder, Zip-Traversal, HTML/JS-Strings
  in Fakten.

---

## 5. Risiken

| Risiko | Wirkung | Gegenmaßnahme |
|---|---|---|
| Dateidialog auf Android/Web unzuverlässig | Eltern-Editor blockiert | Früh testen; Desktop/Android-first; Web nur Spielmodus |
| Recraft trifft Objektliste nicht genau | Szenen unbrauchbar | 3–4 Kandidaten, `image_edit`, manuelle Hotspot-QA, klare Objektlisten |
| TTS überlappt oder hängt | Nervige Wissenskarten | Zentrale Sprachsteuerung, Stop/Start, Watchdog, Text-Fallback |
| Performance auf schwachen Geräten | Ruckeln, Speicherprobleme | Max. 2560 px, WebP, ein Bild gleichzeitig, Mipmaps, früh testen |
| Eltern laden ungeeignete Bilder hoch | Datenschutz/Rechte | Lokal-only, Rechte-Checkbox, Warnungen, EXIF-Strip, keine Cloud |
| Fakten sind falsch oder zu lang | Lernziel verfehlt | Redaktionsprozess, Quellen, TTS-Test, Lehrer-/Elternfeedback |
| Scope wird zu groß | Feature wird nicht fertig | Vertical Slice, Phasen, 5 Szenen statt 20 |
| Kompatibilität mit alten Content-Packs | Crash bei alten Apps | `wimmel_version`, `min_app_version`, Validatoren, Fallback |
| Speicherverlust auf Web/Geräten | Eltern verlieren Arbeit | Export/Backup, Warnung, Autosave-Entwürfe |
| Pan/Zoom-Hit-Tests ungenau | Frust beim Tippen | Normalisierte Koordinaten, Unit-Tests, echte Geräte |

---

## 6. Was ergänzt wurde

Diese Punkte waren in der ursprünglichen Idee noch nicht enthalten, sind aber
für den Betrieb wichtig:

1. **Fundbuch** als dauerhafte Wissenssammlung – sonst sind die Fakten nach dem
   Abschluss weg.
2. **Mini-Quiz** zur Wiederholung, optional und ohne Zeitdruck.
3. **Mehrere Aufträge pro Szene** – ein Bild wird mehrfach nutzbar.
4. **Klassen-/Lehrermodus** über exportierbare Pakete, ohne Konten oder Cloud.
5. **Bildrechte- und Datenschutz-Workflow** für Eltern-Uploads: lokal,
   Rechte-Checkbox, keine Kinderfotos, EXIF-Strip.
6. **Sicherheitsregeln für Bild- und Paketimporte**: Formate, Größen,
   Pfad-Traversal, Zip-Bomben, Re-Encoding.
7. **Barrierefreiheit**: Zoom, TTS, Tastatur/Controller, keine Zeitpflicht,
   farbenblind-sichere Marker.
8. **Plattform-Realität**: Android-/Web-Dateidialog früh testen, Web ggf. nur
   zum Spielen.
9. **Versionierung**: `wimmel_version`, `min_app_version`, Schema-Migration.
10. **Content-Qualitätssicherung**: Faktenprüfung, Quellen, TTS-Test,
    Recraft-QA.
11. **Speicherverwaltung**: Thumbnails, Aufräumen verwaister Bilder,
    Speicherplatzanzeige.
12. **Export/Backup**: `.fillwimmel`-Paket, damit Elternarbeit nicht verloren
    geht.
13. **Lokale Statistik** für Eltern: Szenen, Sterne, Tipps, Wiederholungen –
    ohne Netzwerk.
14. **Belohnungsbalance**: keine Münzen für Wiederholung, keine Bestrafung,
    kein Grind.
15. **Dokumentation**: Lehrerhandreichung, Elternanleitung,
    Redaktionsleitfaden.
16. **Teststrategie**: eigene Headless-Tests, Python-Validator, CI, Gerätetests,
    Kindertest.

---

## 7. Offene Entscheidungen

| Frage | Empfehlung |
|---|---|
| Primärplattform? | Desktop + Android-Tablet zuerst; Web zuerst nur Spielen |
| Eigene Bilder nur lokal oder teilbar? | Lokal speichern, Export nur explizit auf Wunsch |
| Wie viele Szenen zum Launch? | 5 Szenen, je 1 Mission im MVP, 2–3 Missionen in V1.0 |
| Eigener Spielplatz-Einstieg? | Ja, „Fills Wimmelwelt“ im MinigameHub + „Meine Lektionen“ |
| Lehrermodus? | Ja, über `.fillwimmel`-Export/Import, keine Konten |
| Englisch? | Datenmodell mehrsprachig vorbereiten, Inhalte zuerst Deutsch |
| Recraft-Budget? | Erst 1 Prototyp-Szene, dann restliche 4 |
| Eltern-Editor im Web? | Zurückstellen, bis Dateidialog/JS-Bridge getestet ist |

---

## 8. Prompt für den Umsetzungs-Agenten

Der folgende Prompt war die Bauanleitung für die Testfassung. Er bleibt als
Referenz erhalten, falls die Wimmelwelt später erweitert oder auf einem
anderen Stand neu aufgebaut werden muss. Die Testfassung ist umgesetzt; offen
sind die finalen Recraft-Szenen und die Gerätetests für den Datei-Upload.

```text
# Auftrag: „Fills Wimmelwelt“ in Fill implementieren

## Kontext
Repository: /home/anto/projekte/Fill Famaliy
Godot 4.7, GDScript, Offline-Lernplattform „Fill“ für Vorschule bis Klasse 4.
Die App hat: Elternbereich mit PIN, TTSManager (System/Piper/Web),
SaveManager (child-scoped), TaskLibrary (Eltern-Aufgaben), ContentPacks
(JSON-Pakete), LessonShell, TaskGenerator, MinigameHub, FillTheme.
Alles bleibt offline. Es gibt keine Konten, keine Cloud, kein Tracking.

Lies zuerst:
- README.md, ARCHITECTURE.md, FEATURES.md, CONTENT_UPDATES.md,
  docs/ASSET_PRODUCTION_PLAN.md, docs/WIMMEL_PLAN.md
- src/core_ui/LessonShell.gd (Task-Dispatch, Abschluss, Rewards)
- src/core_ui/MinigameHub.gd, MinigameCabinet.gd
- src/parent_zone/ParentDashboard.gd, TaskGenerator.gd, PackEditorView.gd,
  AssetPicker.gd
- src/autoload/TaskLibrary.gd, ContentPacks.gd, SaveManager.gd,
  TTSManager.gd, CoinManager.gd, SFXManager.gd
- src/core_ui/FillTheme.gd, SceneTransition.gd
- tools/run_checks.sh, tools/validate_lessons.py,
  tools/export_task_types.gd, tools/generate_creator_task_types.py

## Ziel
Baue den neuen Aufgabentyp `wimmel` und das Feature „Fills Wimmelwelt“:
Kinder suchen Objekte in einem Szenenbild, jeder richtige Fund öffnet
eine kurze Wissenskarte, der Fakt wird automatisch vorgelesen.
Zusätzlich eine Eltern-Werkstatt zum Erstellen eigener Wimmelbilder mit
hochgeladenen Bildern.

## Nicht-Ziele
- Keine Netzwerkaufrufe, keine Cloud, keine Konten, kein Tracking.
- Keine KI-Bildgenerierung zur Laufzeit.
- Keine externen Libraries, kein SVG, kein HTML/JS in Inhalten.
- Keine Änderungen an bestehenden Spielen, Layouts oder Assets ohne Not.
- Keine Münzen für Wiederholungen, kein Timer-Standard, keine Bestrafung.
- Keine ungefragten Commits.

## MVP (zuerst umsetzen)
Eine vollständige, spielbare Vertical Slice:
- eine eingebaute Testszene (Wasserfarben-Bild oder klar markierter Platzhalter),
- eine Mission mit 4–5 Zielobjekten,
- Szenenbild mit Pan/Zoom, Hotspot-Hit-Test,
- Wissenskarte mit Bildausschnitt, Label, Fakt, TTS, „Nochmal hören“, „Weiter“,
- Fortschritt, Sterne, einmalige Münzen,
- Speichern/Laden/Resume,
- Headless-Tests,
- Desktop-Test.
Die Hafen-Szene und der Eltern-Editor sind umgesetzt; die 4 weiteren Szenen
folgen in Phase 4.

## Datenmodell
Neuer Task-Typ `wimmel`. Normalisierte Koordinaten 0..1.
Beispiel:

{
  "id": "hafen",
  "type": "wimmel",
  "wimmel_version": 1,
  "title": "Am Hafen",
  "grade": 2,
  "subject": "fill_sachunterricht",
  "language": "de",
  "scene_image": "res://assets/wimmel/scenes/hafen.webp",
  "image_size": [2560, 1429],
  "items": [
    {
      "id": "lighthouse",
      "label": "der Leuchtturm",
      "hitbox": {"shape": "rect", "rect": [0.17, 0.02, 0.055, 0.24]},
      "tags": ["meer", "technik"],
      "fact": "Ein Leuchtturm steht an der Küste. Sein Licht zeigt Schiffen den sicheren Weg.",
      "fact_more": "Leuchttürme gibt es schon seit vielen hundert Jahren. Früher brannten darin Feuer.",
      "wrong_hint": ""
    }
  ],
  "missions": [
    {
      "id": "hafen",
      "label": "Am Hafen",
      "prompt": "Finde 4 Dinge, die zum Hafen gehören.",
      "spoken": "Finde vier Dinge, die zum Hafen gehören.",
      "targets": ["lighthouse", "fishing_boat", "sailing_boat", "crane"],
      "hint": "Schau links zum Leuchtturm, aufs Wasser und zum großen Kran."
    }
  ],
  "quiz": [],
  "rewards": {"coins": 2},
  "meta": {"source": "builtin", "license": "Fill Art License 1.0"}
}

Regeln:
- `hitbox.shape`: `rect` oder `polygon`; `rect` = [x,y,w,h] normalisiert.
- `fact` ist Pflicht für Zielobjekte, max. 160 Zeichen.
- Zielobjekte müssen in `missions[].targets` existieren.
- Koordinaten müssen innerhalb 0..1 liegen.
- Unbekannte Felder ignorieren, aber beim Speichern nicht zerstören.
- `scene_image` darf `res://` (built-in) oder `user://` (Eltern) sein.
- Für user://-Bilder `Image.load_from_file()` + `ImageTexture` nutzen,
  niemals `load()`.
- Schema-Version prüfen; bei zu neuer Version freundlich abbrechen.

## Spiel
- Vollbild-Control, FillTheme, deutsche UI, kindgerechte Sprache.
- Zustände: Intro → Suche → Wissenskarte → Abschluss → optional Quiz.
- Pan/Zoom: 1x–3x, Pinch, Mausrad, Doppeltipp, Drag; Klick vs. Drag
  unterscheiden; Hit-Test auf normalisierten Koordinaten.
- Gefundene Objekte mit Ring/Häkchen markieren.
- Falscher Tipp: sanftes Wackeln, freundlicher Text, kein Abzug.
- Ziel-Leiste unten mit Bildausschnitten (bei Kategorie: Zähler).
- Tipp-Knopf und automatischer Hinweis nach Inaktivität.
- Wissenskarte: Crop aus der Szene, Label, Fakt, TTS automatisch,
  „Nochmal hören“, „Weiter“; TTS beim Schließen stoppen.
- TTS: TTSManager.speak(fact, language); nur eine Ausgabe gleichzeitig;
  Musik während der Karte absenken; Fallback auf Text.
- Abschluss: Sterne (3 ohne Tipp, 2 mit 1–2 Tipps, 1 fürs Schaffen),
  Münzen einmalig, Zusammenfassung, optional Quiz, „Nochmal“/„Weiter“.
- Kein Timer, keine Bestrafung, keine lauten Sounds.
- Fortschritt in SaveManager unter `wimmel`, child-scoped; nach jedem
  Fund mit Debounce speichern; Resume anbieten; unbekannte IDs filtern.
- `wimmel` in `SaveManager.CHILD_SCOPED_KEYS` ergänzen.
- `CoinManager.add_coins` nur einmal pro Mission; `coins_awarded` merken.
- `SaveManager.is_minigames_enabled()` beim Spielplatz-Einstieg beachten.

## Integration
- `LessonShell`: Branch `"wimmel"`; WimmelGame einhängen; Abschluss an
  LessonShell melden; keine doppelte Reward-Logik.
- `TaskGenerator`: `wimmel` in TYPE_ORDER/TASK_TYPES; Default-Task;
  Validierung; Button „Im Wimmel-Editor bearbeiten“; Testvorschau.
- `ParentDashboard`: Button „Wimmel-Werkstatt“.
- `MinigameHub`: Karte „Fills Wimmelwelt“ → Wimmel-Katalog.
- `ContentPacks.SUPPORTED_TASK_TYPES`: `wimmel` ergänzen.
- `tools/validate_lessons.py`: `wimmel` in KNOWN_TASK_TYPES + Validierung.
- `tools/build_content_pack.py`: `wimmel` erlauben.
- `data/task_types.json` neu exportieren; Creator-Type-Check aktualisieren.
- `project.godot`: `WimmelStore` als Autoload ergänzen.
- Docs aktualisieren: README, FEATURES, ARCHITECTURE, CHANGELOG,
  CONTENT_UPDATES, PRIVACY, LICENSES/ART-ASSETS.md, ASSET_PROVENANCE.md.
- `tools/run_checks.sh` um Wimmel-Tests erweitern.

## Eltern-Werkstatt
- Einstieg nur über PIN-geschützten Elternbereich.
- Liste: Thumbnail, Titel, Stufe, Aufträge, Bearbeiten/Testen/Duplizieren/
  Exportieren/Löschen, „Neues Wimmelbild“.
- Wizard:
  1. Bild: FileDialog/Drag & Drop, PNG/JPG/WebP, max. 15 MB,
     min. 800 px, max. 4096 px / 12 MP, Vorschau, Drehen, optional
     zuschneiden. Rechte-Checkbox und Datenschutzhinweis.
  2. Objekte: Rechteck- und Polygon-Werkzeug, Zoom/Pan, Undo/Redo,
     Label, Fakt, Tags, Zielobjekt-Toggle, TTS-Test, Objektliste.
  3. Aufträge: 1–3 Missionen, Ziele auswählen, Prompt + spoken + Tipp.
  4. Testen: echte Kinderansicht, zurück zum Editor.
  5. Speichern: Stufe/Fach wählen, TaskLibrary.save_collection;
     erscheint in „Meine Lektionen“ und im Wimmel-Katalog.
- Validierung: Hotspot im Bild, Mindestgröße für Touch, keine
  vollständigen Überlappungen ohne Warnung, Faktenlänge, Pflichtfelder,
  Ziel-IDs existieren, keine URLs/Emojis in Fakten.
- Bildpipeline: Datei prüfen → Image.load_from_file → Maße prüfen →
  EXIF/Metadaten durch Re-Encoding entfernen → auf max. 2560 px
  skalieren → WebP/PNG unter user://wimmel/assets/<uuid>/ speichern →
  Thumbnail 512 px → atomar schreiben → Cleanup verwaister Assets.
- Keine Nutzernamen als Dateinamen; UUIDs verwenden.
- Speicherplatz anzeigen; Löschen mit Bestätigung und Asset-Cleanup.
- Export/Import `.fillwimmel` (ZIP mit manifest.json + scene.webp +
  thumb.webp). Pfad-Traversal, Zip-Bomben, falsche Formate und zu große
  Dateien ablehnen. Bilder nach dem Import neu kodieren.
- Kein SVG, GIF, HTML, JavaScript; keine Ausführung von Paketinhalten.
- Eltern-Fakten sind lokal; keine Moderation, aber Warnung und
  Import-Vorschau.
- Keine Fotos von Kindern empfehlen; Rechte an Bildern bestätigen lassen.
- Web/Android-Dateidialog früh testen. Wenn nicht verfügbar:
  Desktop/Android-lokal freigeben und Web nur zum Spielen.

## Tests
Lege an:
- tools/check_wimmel.gd: Task laden, Fund simulieren, Wissenskarte,
  TTS-Aufruf, Fortschritt, Abschluss, Münzen genau einmal, Neustart,
  fehlendes Bild.
- tools/check_wimmel_store.gd: Bildimport, Limits, Re-Encoding,
  Thumbnail, Löschen, Cleanup, ungültige Dateien.
- tools/check_wimmel_pack.gd: gültiges Paket, Pfad-Traversal,
  Zip-Bombe, falsches Format.
- tools/check_wimmel_editor.gd: Hotspots anlegen, validieren, speichern,
  laden, bearbeiten, löschen.
- tools/validate_wimmel.py: Schema, Hotspots, Ziele, Faktenlängen,
  Bildmaße, Pfade.
- tools/run_checks.sh: neue Schritte einhängen.

Führe mindestens aus:
python3 tools/validate_wimmel.py
godot --headless --path . --script res://tools/check_wimmel.gd
godot --headless --path . --script res://tools/check_wimmel_store.gd
godot --headless --path . --script res://tools/check_wimmel_editor.gd
tools/run_checks.sh

## Akzeptanz
- Kind spielt eine Szene von Intro bis Abschluss.
- Jeder Fund zeigt Wissenskarte + TTS; „Nochmal hören“ funktioniert.
- Falsche Tipps sind freundlich; Tipp-System und Sterne funktionieren.
- Fortschritt bleibt; Münzen nur einmal; Resume funktioniert.
- `wimmel` läuft in LessonShell und „Meine Lektionen“.
- Eltern können Bild hochladen, Objekte markieren, Fakten eingeben,
  testen, speichern, bearbeiten, löschen und exportieren.
- `.fillwimmel`-Import ist sicher; unsichere Pakete werden abgelehnt.
- Keine Netzwerkaufrufe, keine externen Libraries, keine Runtime-KI.
- Desktop und Android getestet; Web-Einschränkungen dokumentiert.
- `tools/run_checks.sh` grün.
- Doku und Lizenzen aktualisiert.
- Tastatur/Controller und Zoom funktionieren.
- Fehlende/kaputte Assets führen zu einer freundlichen Meldung, nicht
  zu einem Crash.

## Arbeitsweise
- Arbeite in Phasen: (0) Spike, (1) Core-Game, (2) Integration,
  (3) Eltern-Werkstatt, (4) Content, (5) Polish.
- Nach jeder Phase: Tests ausführen, kurz berichten, keine offenen
  Baustellen hinterlassen.
- Kleine, testbare Schritte; keine ungefragten Refactorings.
- Bestehende Muster (FillTheme, Signale, typisiertes GDScript, Tabs)
  übernehmen.
- Wenn eine Anforderung mit der Architektur kollidiert: konservativste
  Lösung wählen und die Abweichung dokumentieren.
- Am Ende liefern: geänderte Dateien, Testausgaben, Screenshots,
  offene Punkte, empfohlene nächste Schritte.
```

---

## 9. Recraft-Content-Prompt

Falls die Bilder separat von einem Content-Agenten oder direkt mit Recraft
erzeugt werden:

```text
Erzeuge weitere Wimmelbild-Szenen im bestehenden
Fill-Wasserfarben-Stil für Kinder von Klasse 2 bis Klasse 4.
Verbindlich ist docs/WIMMEL_QUALITY_RECIPE.md. Die vier unten
beschriebenen Szenen 2–5 wurden am 16.12.2026 so umgesetzt.

Nutze die Hafen-Szene (docs/candidates/wimmel_hafen_4k.webp) als
Referenz für Dichte, Bildaufbau und Storybook-Stil. Verwende
recraft.image_edit mit nano_banana_pro_4k (16:9, n=1, 4K, 40 Credits
pro Szene). Kein Custom-Style aus ruhigen Landschaftsbildern.

Für jede Szene:
- Komplett neues Motiv, 16:9, 4K-Quelle; Laufzeitfassung 2560 px,
  Thumbnail 512 px, EXIF entfernen.
- Randvoll, viele parallele Mikro-Geschichten, erhöhter Blickwinkel,
  kein einzelnes Hauptmotiv, keine leeren Flächen.
- Wasserfarben-Storybook: warmes Papier, weiche Tuschekonturen,
  Teal/Gold/Terrakotta/Salbei.
- 15–25 konkrete Requisiten und 8–14 klare, große Zielobjekte.
- Anatomie-Regeln: ein Kopf, zwei Arme, zwei Beine, fünf Finger/Zehen;
  Vierbeiner vier Beine; Vögel zwei Beine und zwei Flügel; keine
  zusätzlichen, fehlenden oder verschmolzenen Gliedmaßen, keine
  schwebenden Figuren.
- Keine Schrift, keine Buchstaben, keine Zahlen, keine Logos, keine
  Flaggen, keine Wasserzeichen, keine UI.
- Keine erschreckenden Inhalte, keine Waffen, keine kulturellen
  Klischees; inklusive, freundliche Details.
- Jedes Zielobjekt als Crop gegen Label und Fakt prüfen; nicht
  vorhandene Objekte entfernen oder ersetzen.
- Für jede Szene 8–12 kurze Fakten (max. 160 Zeichen), altersgerecht,
  fachlich geprüft, TTS-freundlich, ohne Emojis/URLs.
- Hotspots nicht automatisch raten: manuell im Wimmel-Editor setzen.

Szenen:
1. Am Hafen (Klasse 2, umgesetzt): Leuchtturm, Fischerboote, Segelboote,
   Hafenkran, Fähre, Seehund, Möwen, Hafenhund, Ente, Dampflokomotive,
   Rutsche, Schaukel, Eiswagen, Museum, Ball, Buch, Schubkarre, Eimer,
   Handwagen, Wippe.
2. Wald und Wiese (Klasse 2/3): Fuchs, Specht, Eichhörnchen, Ameise,
   Farn, Pilz, Moos, Eiche, Bach, Totholz, Wiese, Baumkrone.
3. Unsere Stadt (Klasse 3): Ampel, Zebrastreifen, Helm, Fahrradweg,
   Feuerwehr, Polizei, Arztpraxis, Bäckerei, Bücherei, Rathaus,
   Schule, Markt.
4. Wasser, Energie und Klima (Klasse 4): Solarpanel, Windrad,
   Wasserrad, Fahrrad, Regentonne, Brunnen, Gießkanne, Wasserhahn,
   Bus, Mülltrennung, Baum.
5. Medienwerkstatt (Klasse 3/4; Alternative: Europa-Marktplatz):
   Tablet, Kamera, Mikrofon, Bücher, Zeitung, Radio, Plakat,
   Fernseher, Passwort, Schloss, Fragezeichen, Stopp-Schild.

Liefere pro Szene: Bilddatei, Thumbnail, Prompt, Objektliste,
Faktenliste, QA-Notizen und Lizenz-/Provenance-Eintrag.
```

---

## 10. Verweise

- `HANDOFF.md` – Einstieg für neue Sitzungen; enthält den Verweis auf dieses
  Dokument.
- `ARCHITECTURE.md` – bestehende App-Architektur, Save-Schema, Task-System.
- `FEATURES.md` – bestehender Funktionsumfang.
- `CONTENT_UPDATES.md` – Content-Packs und Importformat.
- `docs/ASSET_PRODUCTION_PLAN.md` – Wasserfarben-Stil und Recraft-Pipeline.
- `ASSET_PROVENANCE.md` – Asset-Herkunft.
- `LICENSES/ART-ASSETS.md` – Lizenzliste der Kunst-Assets.
- `tools/run_checks.sh` – zentrale Test-Suite.
- `data/task_types.json` – gemeinsame Aufgaben-Typdefinition.
- `creator/` – HTML-Content-Creator (spätere Wimmel-Erweiterung optional).
