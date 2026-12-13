# CONTENT PLAN – Fill-Familie (Stand 15.11.2026)

Ziel: Die Inhalte aller vier Fächer (FillMath, FillDeutsch, FillEnglish, FillCode)
didaktisch verbessern, deutlich erweitern und an den Lehrplänen der Grundschule
(KMK-Bildungsstandards Primarbereich, Englisch-Lehrpläne GS) ausrichten.
Die abzuarbeitende Aufgabenliste für die nächste KI steht in
**`CONTENT_TASKS.txt`** (Ende dieses Plans, §11).

---

## 1. Ist-Analyse

### 1.1 Bestand

| Fach | Klassen | Abschnitte | Aufgaben | Aufgabentypen |
|---|---|---|---|---|
| FillMath | 0–4 | 55 (generativ) | generativ | numpad, choice, visual_numpad, visual_choice, drag_count |
| FillDeutsch | 0–4 | 48 | 588 | choice (Text/Bild), drag (Text/Bild), dictation, order |
| FillEnglish | 1–4 | 28 | 336 | audio, choice (Text/Bild/Farbe), drag, dictation, order |
| FillCode | 1–4 | 20 | 240 | code: move, collect, debug, loop (Stufe 1–5) |
| Bilder | – | – | 104 (Stufe A 48 + Stufe B 56; 20 Tiere) | – |

### 1.2 Befunde (Problem → Wirkung)

| # | Befund | Wirkung |
|---|---|---|
| B1 | In **120 von 215** Choice-/Drag-Aufgaben steht die richtige Antwort an erster Stelle; nirgends wird gemischt (`LessonShell`, `LessonLoader`). | Kinder lernen „erste Taste drücken“. |
| B2 | Abschnittswahl = `sections_completed % Anzahl` **pro Fach**, nicht pro Klasse (`DeutschRunner`, `EnglishRunner`, `CodeRunner`). | Klassenwechsel springt mitten in den Pfad; Reihenfolge nicht steuerbar. |
| B3 | Genau 10 Aufgaben je Abschnitt, feste Reihenfolge. | Nach einer Runde identische Wiederholung → Auswendiglernen. |
| B4 | TTS-Sprache überall hart `"de"` (`LessonShell.gd`), Linux-Piper nur deutsch, Web ignoriert `language`. | Englische Wörter werden mit deutscher Stimme gesprochen. Englisch Kl. 1/2 ist laut Lehrplan **Hören/Sprechen** – heute nur Lesen. |
| B5 | ~~Englisch: „Colours“ doppelt (k1 + k2), „Sunday“ fehlt, keine Bilder, kein Hören, kein Schreiben, keine Satzbausteine.~~ **Erledigt/weitgehend:** Colours-Dublette beseitigt, K1 „Days of the week“ inkl. Sunday ergänzt, Hören/Bilder in K1–K2 und Satzbaustein-Section in K2 vorhanden. | Frühere Lücke; verbleibend ist vor allem mehr Schreibpraxis in K1. |
| B6 | Deutsch: Dubletten k3/k4 („Abenteuer“, „Freundschaft“-Nomenfrage identisch), Kl. 4 zu leicht (keine Satzglieder, das/dass, s/ss/ß, Fälle, wörtliche Rede), Leseverstehen nur Ein-Satz-Aufgaben, `de_k0_s03` mischt Laute/Silben/Reime, Kl.-1-Diktate teils nicht lautgetreu (Arzt, Abend, Markt, Mutter, Mütze, Meer), fragwürdige Distraktoren („basteln/Bastel/bastelnd“). | Didaktische Lücken, unsaubere Progression. |
| B7 | ~~Groß-/Kleinschreibung wird nie geprüft (Vergleich lowercased, Tastatur ohne Umschalttaste).~~ **Erledigt:** ⇧-Taste und `case_sensitive` sind umgesetzt; K1-Diktate sowie K2 „Wortarten und Rechtschreibung“/„Doppelte Mitlaute“/„ck und tz“ prüfen die Schreibung jetzt exakt. | Zentrales Lernziel Kl. 1–2 („Nomen groß“) wird jetzt geprüft. |
| B8 | Mathe: kein Lernpfad (Zufallsmix), Geometrie in allen Klassen gleich, „Kanten“ bei ebenen Figuren (richtig: Seiten), „Kreis hat 0 Kanten“, Uhr Kl. 1 mit Viertelstunden ohne Zifferblatt, Einmaleins bis 12 (DE: bis 10). Fehlende Themen: Vergleichen, Nachbarzahlen, Zerlegen, Stellenwert, Größen, Sachaufgaben, Runden, schriftliche Verfahren, Körper, Wahrscheinlichkeit. | Lehrplan nur teilweise abgedeckt. |
| B9 | Code: nur 3 Abschnitte je Klasse; Lösbarkeit wird nicht automatisch geprüft. | Risiko unlösbarer Level; wenig Umfang. |
| B10 | Nur 8 Bilder; Englisch-Tiere (horse, cow, pig, rabbit, bird) ohne Bild. | Bildaufgaben nur mit 8 Motiven möglich. |
| B11 | Keine dauerhafte Inhaltsprüfung (HANDOFF Punkt 7). | Fehler in JSON fallen erst beim Spielen auf. |

### 1.3 Technische Grenzen (beim Schreiben von Inhalten beachten)

- Numpad: nur Ziffern, **max. 6 Stellen** (≤ 999 999), keine Kommas/Reste.
- Voll-Tastatur: nur `a–z ä ö ü ß . , ? -` und Leerzeichen, **max. 24 Zeichen**.
- Bild-Choice: max. 4 Bilder nebeneinander; Text-Choice: 3 Optionen Standard.
- Antwortvergleich: getrimmt, case-insensitive, `ß = ss`, Zahlen numerisch,
  Alternativen über `answers: [...]`.

---

## 2. Leitlinien für alle Inhalte

1. **Lehrplanbezug:** Mathe nach den 5 KMK-Leitideen (Zahlen & Operationen,
   Raum & Form, Muster & Strukturen, Größen & Messen, Daten & Zufall); Deutsch
   nach Sprechen/Zuhören, Schreiben/Rechtschreiben, Lesen, Sprache untersuchen;
   Englisch Kl. 1/2 mündlich (Hören, Bild, Nachsprechen), ab Kl. 3 Lesen/Schreiben.
2. **Vorschule & Kl. 1 ohne Lesen spielbar:** kurze Prompts + `spoken`, Bilder,
   Antippen liest vor.
3. **Jede Wiederholung anders:** neue Abschnitte mit 12–15 Aufgaben (Pool),
   das Spiel zieht 10 zufällig; Antwortoptionen werden gemischt.
4. **Gute Distraktoren:** typische Kinderfehler (Fe-nster, die Baums, Hunt),
   gleich lang/gleich plausibel, nie absurd.
5. **Keine Dubletten** über Klassen hinweg (Ausnahme: bewusste Mix-Abschnitte).
6. **Vielfalt & Ton:** wechselnde Namen (Mia, Ben, Aylin, Jonas, Lea, Emre,
   Noah, Sofia, Finn, Mila), alltagsnahe Situationen, keine Marken, keine
   angstauslösenden Inhalte, deutsche Anführungszeichen „…“.
7. **Progression in jedem Abschnitt:** leicht → schwer; Klassen bauen aufeinander auf.

### 2.1 Zielumfang

| Fach | Ziel | erreicht |
|---|---|---|
| FillDeutsch | 48 Abschnitte / ≈ 600 Aufgaben (Pools) | 48 / 588 |
| FillEnglish | 28 / ≈ 350 | 28 / 336 |
| FillCode | 20 / ≈ 230 (+ optional Vorschule, Modus „predict“) | 20 / 240 |
| FillMath | 55 Themenabschnitte (generativ) | 55 |
| Bilder | ≈ 100 (Stufe A: 40, Stufe B: ≈ 60) | 104 (A 48 + B 56) |

### 2.2 Aufgabentyp-Vielfalt (Stand 11.12.2026)

Jeder Abschnitt soll 2–3 Typen mischen; kein Typ soll eine 10er-Runde
dominieren. Die aktuelle Verteilung wird mit
`python3 tools/validate_lessons.py --report` geprüft.

| Fach | Typen | effektive Typen | Top-3-Anteil | monotypische Abschnitte |
|---|---:|---:|---:|---:|
| Deutsch | 16 | 5,3 | 65,0 % | 0 / 58 |
| Englisch | 13 | 5,5 | 65,0 % | 0 / 40 |
| Sachunterricht | 12 | 5,1 | 69,6 % | 1 / 34 (size_tap-Drill) |
| Medien | 9 | 5,9 | 60,4 % | 0 / 26 |
| Mathe | 11 (generiert) | – | – | – |
| Code | 1 | 1,0 | 100 % | 29 / 29 (gewollt) |

Leitlinien:

- `learn_quiz` max. 4 von 10 in Sachunterricht/Medien.
- `choice`/`audio` max. 5 von 10 in Deutsch/Englisch.
- `scenario`, `source_check` und `experiment` nur mit echten Entscheidungen,
  Quellen bzw. Vermutung–Beobachtung–Erklärung; keine Zwei-Antwort-Aufgaben.
- `keyboard` erst ab Klasse 2, `trace` nur für Buchstaben/Ziffern/Formen.
- Math-Typen werden zur Laufzeit erzeugt und im Report als Laufzeitabdeckung
  mitgedacht.

---

## 3. Phase 0 – Content-Infrastruktur (Voraussetzung für alles Weitere)

| ID | Maßnahme | Behebt |
|---|---|---|
| 0.1 | `tools/validate_lessons.py`: prüft alle Lesson-JSONs, Bildpfade, Code-Lösbarkeit (BFS) – dauerhafte Test-Suite | B9, B11 |
| 0.2 | Choices mischen (Opt-out `"shuffle": false`, z. B. für „1/2/3/4 Silben“); Abschnitte dürfen ≥ 10 Aufgaben haben → 10 zufällig (Opt-out `"ordered": true` auf Abschnittsebene) | B1, B3 |
| 0.3 | Fortschritt **pro Fach und Klasse**: `section_progress[subject_id][grade]` im Save; alle Runner nutzen ihn | B2 |
| 0.4 | Neue optionale Felder: `prompt_image`, `passage`, Choice-`color` (Farbfeld), `visual_choice`, `visual_numpad` mit Einzelgruppe | B5, B6, B8 |
| 0.5 | Sprachfähiges Vorlesen: `spoken_language`, `choice_language` (Default = Lesson-`language`); englische Piper-Stimme (Linux + Web), Android System-TTS „en“ | B4 |
| 0.6 | Umschalttaste (⇧) in der Voll-Tastatur + Feld `case_sensitive: true` | B7 |
| 0.7 | Neuer Typ `order`: Bausteine in Reihenfolge bringen (Silben, Wörter, Zahlen, Wochentage) | B5, B6 |

### 3.1 JSON-Erweiterungen (Spezifikation)

```json
{
  "id": "de_k3_s11_t01",
  "type": "choice",
  "prompt": "Warum rollt sich der Igel zusammen?",
  "passage": "Der Igel hat viele Stacheln. Wenn er Angst hat, rollt er sich zu einer Kugel zusammen. So schützt er sich.",
  "prompt_image": "res://assets/ui/animals/igel.png",
  "spoken": "…", "spoken_language": "de",
  "choice_language": "de",
  "shuffle": true,
  "case_sensitive": false,
  "answer": "Damit er sich schützt.",
  "choices": ["Damit er sich schützt.", "Weil er müde ist.", "Weil er spielen will."]
}
```

- Farbfeld-Choice: `{"value": "red", "label": "red", "color": "#E53935"}`
  (Label optional ausblendbar über `"hide_label": true` für Vorschule).
- `order`: `{"type": "order", "tiles": ["na", "Ba", "ne"], "joiner": "-", "answer": "Ba-na-ne"}`
  – Antwort = Kacheln in gewählter Reihenfolge mit `joiner` verbunden.
- `visual_choice`: Icon-Gruppen wie `visual_numpad`, darunter Choice-Buttons
  (`"left": 3, "right": 5, "operator": "?"`, Choices „links / rechts / gleich viele“).
- `visual_numpad` mit `"right": 0` und `"operator": ""` = eine einzelne Gruppe zum Zählen.
- Englisch-Hörauftrag: `"type": "audio", "prompt": "Hör zu und tippe auf das Bild.",
  "spoken": "the cat", "spoken_language": "en"` + Bild-Choices.
- Abschnitt: `"ordered": true` = Aufgaben nicht mischen, nicht ziehen.

### 3.2 Englische Stimme

- Gewählt: Piper `en_GB-cori-high` (britisches Englisch, LibriVox-Datensatz
  public domain, Stimmen-Repo MIT). Ersetzt die frühere
  `en_GB-southern_english_female-low` (CC-BY-SA 4.0). Lizenz/Model Card unter
  `assets/tts/piper/`.
- Web: zweite Stimme **lazy** laden (erst beim ersten englischen Satz), Größe in
  HANDOFF dokumentieren; ggf. `low`-Variante wegen Web-Größe (siehe HANDOFF Punkt 3).
- Android: `DisplayServer.tts_get_voices_for_language("en")` existiert bereits;
  fehlt die Stimme, Fallback laut Code beibehalten.

---

## 4. Phase 1 – Bildbibliothek

**Stil:** 96×96 px, RGB, transparenter Hintergrund, wie `assets/ui/animals/*.aseprite`
(Palette der vorhandenen Tiere per `aseprite_get_palette` übernehmen, gleiche
Outline-Farbe, Licht von oben links, Motiv zentriert mit 4–6 px Rand).
`.aseprite`-Quelle neben der PNG. Tiere weiter in `assets/ui/animals/`, alles
Neue in `assets/ui/pictures/<kategorie>/`.

**Index:** `data/picture_index.json` – Autoren- und Validator-Hilfe (nicht zur Laufzeit nötig):

```json
{"id": "apfel", "path": "res://assets/ui/pictures/essen/apfel.png", "category": "essen",
 "de": "Apfel", "article": "der", "plural": "Äpfel", "syllables": "Ap-fel",
 "anlaut": "A", "en": "apple"}
```

**Stufe A (40 Bilder, benötigt von Deutsch K0/K1, Englisch K1, Mathe K0):**

| Kategorie | Dateien |
|---|---|
| animals | pferd, kuh, schwein, hase, vogel, frosch, schaf, igel |
| essen | apfel, banane, birne, erdbeere, tomate, karotte |
| dinge | ball, haus, auto, baum, sonne, mond, stern, tisch, rose, hose, schuh, tonne, spiegel, sofa, rakete, uhr, teddy |
| schule | buch, stift |
| koerper | nase, mund, hand |
| formen | dreieck, quadrat, rechteck, kreis |

Damit möglich: Reimpaare Maus–Haus, Hund–Mund, Fisch–Tisch, Hase–Nase,
Rose–Hose, Sonne–Tonne, Igel–Spiegel, Kuh–Schuh; Silben- und Anlautwörter.

**Stufe B (≈ 60 Bilder):** animals: schnecke, biene, eule, affe ·
essen: orange, kartoffel, trauben, brot, kaese, ei, milch, saft, wasser, suppe,
kuchen, eis, melone · dinge: blume, stuhl, bett, lampe, tasse, kanne, schluessel,
puppe, drachen, schiff, fahrrad, hut, socke, jacke, kleid, muetze · schule:
schere, lineal, heft, tasche, tafel, kleber · koerper: kopf, fuss, auge, ohr,
arm, bein, haare · wetter: regen, schnee, wind, wolke, gewitter, regenbogen ·
formen: wuerfel, quader, kugel, zylinder.

---

## 5. FillMath – Lernpfad (generativ, Abschnitte nach Themen)

`MathGenerator` erhält eine Lehrplan-Tabelle `CURRICULUM[grade] = [{id, title, topics}]`.
Ein Abschnitt erzeugt 10 Aufgaben nur aus seinen Themen; der letzte Abschnitt
jeder Klasse ist „Mix“ (Wiederholung aller Themen). Fortschritt über 0.3.

**Sofort-Korrekturen:** „Kanten“ → „Seiten“ bei ebenen Figuren (Kanten erst bei
Körpern), Kreis-Seitenfrage entfernen, Kl. 1 Uhr nur volle/halbe Stunden,
Einmaleins max. 10 × 10, Aufgaben „Ecken + Kanten zusammen“ streichen.

| Klasse | Abschnitte (Themen → Aufgabenform) |
|---|---|
| **K0** | s01 Zählen bis 10 (Einzelgruppe, Numpad) · s02 Mengen legen (drag_count) · s03 Mehr oder weniger? (visual_choice) · s04 Bilder-Plus · s05 Bilder-Minus · s06 Formen erkennen (Bild-Choice, Stufe-A-Formen) · s07 Reihen fortsetzen (1, 2, 3, ? / 2, 4, ?) · s08 Mix |
| **K1** | s01 Zahlen bis 20: Vorgänger/Nachfolger · s02 Vergleichen `<` `>` `=` (Choice) · s03 Zerlegen/Zahlenhaus („10 = 6 + ?“) · s04 Plus/Minus bis 10 · s05 Verdoppeln & Halbieren · s06 Plus/Minus bis 20 mit Zehnerübergang · s07 Uhr: volle & halbe Stunden · s08 Geld: Euro-Münzen bis 20 € · s09 Formen (Ecken/Seiten, Bild) · s10 Sachaufgaben (Textvorlagen mit Namen) · s11 Mix |
| **K2** | s01 Zahlen bis 100: Zehner/Einer, Nachbarzehner · s02 Vergleichen & Ordnen · s03 Plus/Minus bis 100 ohne Übergang · s04 mit Übergang · s05 Einmaleins Kernaufgaben (1, 2, 5, 10) · s06 Einmaleins alle Reihen · s07 Teilen (Umkehraufgaben) · s08 Uhr: Viertelstunden & Zeitspannen · s09 Geld € & ct · s10 Längen cm/m · s11 Sachaufgaben · s12 Mix |
| **K3** | s01 Zahlen bis 1000: H/Z/E · s02 Runden (Zehner/Hunderter) · s03 Plus/Minus bis 1000 · s04 Schriftliche Addition · s05 Schriftliche Subtraktion · s06 Einmaleins-Profi & Platzhalter · s07 Teilen mit Rest (Choice „3 R 2“) · s08 Längen mm/cm/m/km · s09 Gewichte g/kg · s10 Zeit 24 h & Zeitspannen · s11 Körper: Würfel/Quader (Ecken, Kanten, Flächen) · s12 Sachaufgaben · s13 Mix |
| **K4** | s01 Zahlen bis 1 Million (Stellenwerte, ≤ 999 999) · s02 Runden & Überschlagen · s03 Schriftlich addieren/subtrahieren · s04 Schriftlich multiplizieren (mehrstellig × einstellig/zweistellig) · s05 Schriftlich dividieren (durch einstellig, ohne Rest) · s06 Größen umrechnen (l/ml, kg/t, km/m) · s07 Umfang & Fläche (Rechteck, Kästchen) · s08 Zeit & Kalender · s09 Wahrscheinlichkeit (sicher/möglich/unmöglich) · s10 Sachaufgaben mehrschrittig · s11 Mix |

Antwortformen: ganze Zahlen → Numpad; Euro-Beträge, Uhrzeiten, Reste,
Zeichen `< > =`, Einheiten-Kombis → Choice mit 3 plausiblen Optionen.

---

## 6. FillDeutsch – Abschnitte je Klasse

Legende: ✔ bleibt · ✎ überarbeiten · ✚ neu (12–15 Aufgaben). Reihenfolge = Lernreihenfolge.

### K0 – Vorschule (alles mit Bild/Vorlesen)
| ID | Titel | Form | Inhalt |
|---|---|---|---|
| s01 ✔ | Tiere erkennen | Bild-Choice | Pool auf 12 mit neuen Tieren |
| s02 ✔ | Tiere ziehen | Bild-Drag | Pool auf 12 |
| s03 ✎ | Anlaute hören | Bild-Choice/Audio | nur Anlaute: „Welches Bild beginnt mit M?“ (Maus, Mond, Hund, Ente) |
| s04 ✚ | Silben klatschen | `prompt_image` + Choice 1–4 (`shuffle:false`) | Ball, Hund, Haus, Ka-tze, En-te, Son-ne, So-fa, Ap-fel, Ba-na-ne, To-ma-te, Ra-ke-te, E-le-fant |
| s05 ✚ | Reime finden | Bild-Choice | Maus–Haus, Hund–Mund, Fisch–Tisch, Hase–Nase, Rose–Hose, Sonne–Tonne, Igel–Spiegel, Kuh–Schuh |
| s06 ✚ | Farben | Farbfeld-Choice | „Drücke auf Rot“, „Welche Farbe hat die Zitrone?“ |
| s07 ✚ | Buchstaben entdecken | Choice (große Buchstaben) | „Drücke auf das M“ – A, M, E, O, I, U, L, S, T, R, N, H |

### K1
| ID | Titel | Form | Inhalt |
|---|---|---|---|
| s01 ✎ | Wörter mit A | Diktat | Arzt, Abend ersetzen durch lautgetreue Wörter (Ast, Alarm) |
| s02 ✎ | Wörter mit M | Diktat | Mutter, Mütze, Markt, Meer, Malen ersetzen (Mama, Melone, Mofa, Mut, Magnet) |
| s03 ✔ | Bild und Wort | Bild-Choice | Pool auf 12 mit Stufe-A-Bildern |
| s04 ✔ | Wörter mit E | Diktat | – |
| s05 ✚ | Wörter mit O, I, U | Diktat | Oma, Opa, Ofen, Ost, Igel, Insel, Iglu, Uhu, Ufo, Ulme |
| s06 ✚ | Silben bauen | `order` | Ba-na-ne, To-ma-te, Me-lo-ne, Ra-ke-te, So-fa, Ro-se, Ho-se, Na-se, Ha-se, Li-mo, Ma-ma, Ki-wi (nur offene, eindeutig getrennte Silben) |
| s07 ✚ | Nomen schreibt man groß | Choice (+ Diktat `case_sensitive` ab 0.6) | „Welches Wort ist richtig geschrieben? Hund / hund“ in Satzkontext |
| s08 ✚ | Erste Sätze lesen | Bild-Choice | „Oma hat einen Ball.“ → Bild Ball |
| s09 ✚ | Schreibe, was du siehst | Diktat + `prompt_image` | Sofa, Rose, Hose, Nase, Hase, Igel, Rakete, Tomate, Banane, Auto |

### K2
| ID | Titel | Form | Inhalt |
|---|---|---|---|
| s01 ✔ | Wortarten und Rechtschreibung | gemischt | – |
| s02 ✔ | Wörter mit ie und äu | Diktat | – |
| s03 ✔ | Satzbausteine | Drag | – |
| s04 ✚ | Doppelte Mitlaute | Diktat + Choice | Sonne, Kanne, Teller, Butter, Puppe, Tasse, Himmel, Ball, Schiff, Suppe, Brille, Wolle |
| s05 ✚ | ck und tz | Diktat + Choice | Jacke, Decke, Zucker, Glocke, Schnecke, Rucksack, Katze, Mütze, Platz, Spatz, Pfütze, Hitze |
| s06 ✚ | der, die, das | Drag | Artikel zu Nomen, teils mit Bild |
| s07 ✚ | Einzahl und Mehrzahl | Choice/Drag | Baum–Bäume, Haus–Häuser, Maus–Mäuse, Kind–Kinder, Buch–Bücher, Ball–Bälle, Hand–Hände, Apfel–Äpfel, Blume–Blumen, Stuhl–Stühle |
| s08 ✚ | Satzzeichen . ? ! | Choice | „Wie heißt du_“ → ? |
| s09 ✚ | Das ABC | Choice + `order` | Nachbarbuchstaben, Wörter alphabetisch ordnen |
| s10 ✚ | Kurze Texte lesen | Choice + `passage` (2–3 Sätze) | Alltagsgeschichten mit Fragen wer/wo/was |

### K3
| ID | Titel | Form | Inhalt |
|---|---|---|---|
| s01 ✎ | Wörter und Wortfamilien | gemischt | Dubletten mit k4 entfernen |
| s02 ✔ | Wortarten und Wortfamilien | Drag | – |
| s03 ✔ | Lesen und Verstehen | Choice | – |
| s04 ✚ | Verlängern: d/t, b/p, g/k | Choice + Diktat | Hund, Rad, Wald, Bild, Geld, Kind, Kalb, Korb, Dieb, Zug, Berg, Weg |
| s05 ✚ | Ableiten: ä/e, äu/eu | Choice + Diktat | Bäcker, Wälder, Zähne, Gläser, Länder, kälter, Häuser, Träume, Läufer vs. Leute, Feuer, heute |
| s06 ✚ | Dehnungs-h | Diktat | Uhr, Zahl, Stuhl, Kuh, Ohr, Sohn, fahren, wohnen, Lehrer, mehr, Bühne, Zahn |
| s07 ✚ | Gegenwart und Vergangenheit | Drag | gehen–ging, laufen–lief, essen–aß, schreiben–schrieb, sehen–sah, kommen–kam, singen–sang, trinken–trank, finden–fand, sein–war |
| s08 ✚ | Zusammengesetzte Nomen | `order`/Choice | Haus + Tür, Apfel + Baum; Artikel richtet sich nach dem letzten Wort |
| s09 ✚ | Adjektive steigern | Drag | groß–größer–am größten, gut–besser, viel–mehr, hoch–höher |
| s10 ✚ | Wörtliche Rede | Choice | korrekte Satzzeichen mit „…“, Begleitsatz |
| s11 ✚ | Sachtexte lesen | `passage` (3–5 Sätze) | Igel, Bienen, Wasser, Jahreszeiten |

### K4
| ID | Titel | Form | Inhalt |
|---|---|---|---|
| s01 ✎ | Grammatik und Rechtschreibung | gemischt | Dubletten zu k3 ersetzen, „basteln/Bastel/bastelnd“ ersetzen |
| s02 ✔ | Grammatik im Satz | Drag | – |
| s03 ✔ | Lesen und Verstehen | Choice | – |
| s04 ✚ | das oder dass | Drag | Ersatzprobe dieses/welches |
| s05 ✚ | s, ss oder ß | Diktat + Choice | Straße, Fuß, Gruß, groß, heiß · Fluss, Kuss, müssen, essen, Wasser · Haus, Gras, Glas |
| s06 ✚ | Subjekt und Prädikat | Choice | Frageprobe „Wer oder was?“, „Was tut …?“ |
| s07 ✚ | Die vier Fälle | Choice | Frageprobe Wer/Wessen/Wem/Wen |
| s08 ✚ | Zeitformen: Perfekt und Futur | Drag/Choice | „Ich habe gespielt“, „Ich werde spielen“ |
| s09 ✚ | Kommas und Bindewörter | Choice | Aufzählung, weil, dass, aber |
| s10 ✚ | Treffende Wörter (Wortfelder) | Choice/Drag | sagen: flüstern, rufen, fragen · gehen: rennen, schleichen, bummeln |
| s11 ✚ | Längere Texte lesen | `passage` (4–6 Sätze) | Inhalt, Absicht, Wortbedeutung im Kontext |

---

## 7. FillEnglish – Abschnitte je Klasse

Kl. 1/2: **kein Lesen nötig** – Hörauftrag in Englisch (`spoken_language: en`),
Antwort über Bilder/Farbfelder; Antippen spricht Englisch. Kl. 3/4: Lesen,
einfache Schreibaufgaben (Tastatur, nur Kleinbuchstaben), Satzbausteine.

| Klasse | Abschnitte |
|---|---|
| **K1** | s01 ✚ Hello! (hello, goodbye, good morning, good night, thank you, please – Choice mit englischer Vorlesefunktion) · s02 ✎ Animals (Hören → Bild: cat, dog, fish, duck, mouse, lion, elephant, bird, horse, cow, pig, rabbit, frog, sheep) · s03 ✎ Colours (Farbfelder) · s04 ✚ Numbers 1–10 (aus k2 verschoben, Hören → Zahl) · s05 ✚ Toys & Things (ball, teddy, car, book, house, tree, sun, moon, star) · s06 ✚ My family (mum, dad, sister, brother, grandma, grandpa, baby) |
| **K2** | s01 ✎ Numbers 11–20 · s02 ✎ Clothes (ersetzt doppelte Colours: shoes, hat, trousers, T-shirt, socks, jacket, dress) · s03 ✔ At school (+ Bilder) · s04 ✚ Fruit & vegetables (apple, banana, pear, strawberry, orange, tomato, carrot, potato, lemon, grapes) · s05 ✚ Classroom English (stand up, sit down, listen, open your book, be quiet, clap your hands) · s06 ✚ Feelings (happy, sad, tired, hungry, angry, scared) |
| **K3** | s01 ✔ Food & Drinks · s02 ✔ My Body (+ Bilder) · s03 ✎ Weather (sun, rain, snow, wind, cloud – Wochentage ausgelagert) · s04 ✚ Days of the week (alle 7, inkl. `order`) · s05 ✚ Months & seasons · s06 ✚ My house (kitchen, bathroom, bedroom, living room, garden, bed, table, chair) · s07 ✚ Spelling (Diktat Englisch: cat, dog, red, sun, ten, pen, bag, fish, milk, book) |
| **K4** | s01 ✔ Jobs · s02 ✔ Hobbies & Verbs · s03 ✔ Sentences · s04 ✚ Questions & answers (What's your name? → My name is …) · s05 ✚ Telling the time (o'clock, half past) & daily routine · s06 ✚ Shopping & numbers to 100 · s07 ✚ Where is it? (in, on, under, next to, behind) · s08 ✚ Reading (englische `passage`, 3–4 Sätze) · s09 ✚ Spelling II (colours, days, food) |

---

## 8. FillCode – Lehrpfad (umgesetzt)

Vier Lehrpfade `code_k1`–`code_k4`, je **5 Abschnitte à 12 Aufgaben** (240 Level).
Didaktische Orientierung: **Code.org CS Fundamentals** (Happy Maps, Maze
Sequence, Maze Debugging, Bee Loops) und **Bee-Bot**-Progression (Digital
Technologies Hub, „Getting to Know Bee-Bot“), reduziert auf die 5×5-Engine
(Vorwärts/Links/Rechts/Wiederholen).

| Klasse | Abschnitte |
|---|---|
| K1 | Schritt für Schritt · Dreh dich · Um die Ecke · Wiederholen · Erster Fehler |
| K2 | Wege mit Hindernissen · Sterne sammeln · Schleifen · Fehlersuche · Sparprogramm |
| K3 | Längere Wege · Sammeln & Drehen · Schleifen & Sammeln · Zwei Fehler · Muster |
| K4 | Labyrinth · Sammelpfad · Debug-Profi · Kurz und knapp · Meisterpfad |

Der Validator prüft Lösbarkeit, Debug-Startprogramme (dürfen nicht lösen) und
Loop-Aufgaben (ohne Schleife nicht im Limit lösbar).

---

## 9. Optional – Motivation & Eltern

- **Lernpfad-Ansicht:** zwischen GradeSelector und Runner eine Abschnittsliste
  mit Titeln und Häkchen (freie Wahl bereits geschaffter Abschnitte).
- **Sticker-Album:** jeder erstmals geschaffte Abschnitt schaltet ein Bild aus
  der Bildbibliothek als Sticker frei (nutzt Phase-1-Assets, Save-Feld `stickers`).
- **Elternbereich:** Ergebnis pro Abschnitt (beste Punktzahl, Versuche), damit
  Eltern Schwächen sehen.

---

## 10. Reihenfolge & Abhängigkeiten

```text
WP01 Validator ─┬─> alle Inhalts-WPs (Abnahme)
WP02 Shuffle/Pools ─┐
WP03 Fortschritt ───┼─> WP10–WP26 (Inhalte)
WP04 Neue Felder ───┤
WP05 Englisch-TTS ──┴─> WP20–WP23 (Englisch)
WP06 Shift (optional) ─> K1 s07 / Diktate case_sensitive
WP07 order-Typ ─> Silben, ABC, Wochentage, Komposita
WP08/09 Bilder ─> Deutsch K0/K1, Englisch K1/K2, Mathe K0/K1 Formen
```

Empfohlene Reihenfolge: Phase 0 → Bilder Stufe A → Mathe → Deutsch K0→K4 →
Englisch K1→K4 → Code → Bilder Stufe B (Pools anreichern) → Optionales → Abschluss.

---

## 11. Übergabe an die nächste KI

Die vollständige, abhakbare Aufgabenliste mit Dateilisten, Schritten und
Abnahmekriterien liegt in **`CONTENT_TASKS.txt`**. Startsatz für die nächste Sitzung:

> „Lies `HANDOFF.md` und `CONTENT_TASKS.txt`. Bearbeite das nächste offene
> Arbeitspaket. Lies nur die dort genannten Dateien und den genannten Abschnitt
> aus `CONTENT_PLAN.md`.“
