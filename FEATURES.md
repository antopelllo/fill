# FEATURES – Fill

Funktions- und Inhaltsinventar der App. Diese Datei ist der schnelle Abgleich
vor neuen Ideen: erst hier prüfen, ob eine Funktion oder ein Inhalt bereits
vorhanden ist, statt sie doppelt zu bauen.

**Stand:** Mini-Games Fill Flight, Lemon Jump und Fill Catcher sind auf
Touch-/Android-Niveau ausgebaut (Tutorial, Vorlesen, Safe-Area, Medaillen,
neue Wasserfarben-Bühnen, animierter Fill, TV-Modus auf großen Screens,
Rückweg zum Mini-Spiele-Hub). FillCode, FillEnglish und die
erweiterten Mathe-Generatoren sind integriert. Neu: der Bildpuzzle-Typ
`place_parts` („An die richtige Stelle“) mit fünf Sach-Abschnitten sowie der
Aufgabentyp `puzzle` mit Zahlenhäusern, fehlenden Zahlen, Uhrzeit lesen,
Zahlen nachspuren und Geräusch-zu-Bild-Ziehen. Neu ist **Meine Lektionen**:
alle Eltern- und Creator-Lektionen als Wasserfarben-Karten mit Direktstart und
Shine für die neueste Eltern-Lektion.
**UI/UX-Stand:** Startbildschirm **Fills Limonaden-Garten**: eine gebackene
Aquarell-Bühne mit dem gelieferten Limonadenstand, der neuen Wasserfarben-Fill-
Pose und sechs leeren, in das Bild gemalten Schildern für Deutsch, Mathe,
Englisch, Programmieren, Sachunterricht und Medien plus leerem
Weiter-Schild. Text, Icons, Fokus-Glow und Klickflächen kommen aus Code. Eine
durchgängige HUD-Leiste enthält Profil, Tagesziel mit 10
handgezeichneten Zitronen mit Krone, Münzen, Führerschein, Sticker, Spielplatz, das
Wiederholen-Icon für fällige Aufgaben und Eltern. Der
große „Weiter“-Button ist die Hauptaktion; auf eine Sprechblase wird bewusst
verzichtet. Das klassische Fächer-Grid bleibt als `MainMenu` für Tests
erhalten. Onboarding-Profil beim ersten Start,
Profilbearbeitung im Garten und Elternbereich, neue Lektionskopfzeile mit
Zähler, Tipp-/Vorlese-Status, Exit-Bestätigung und farbenblind-sichere
Fortschrittsicons.
**Führerschein:** Medien- und Code-Führerschein mit je fünf Stufen. Jede Stufe
bündelt die vorhandenen Abschnitte zu einer ruhigen Wasserfarben-Reise mit
Modul-Knoten und Prüfungs-Flagge. Bestandene Prüfungen und alle Module
ergeben ein lokales Papier-Zertifikat mit Fill-Signatur; kein Cloud-Zwang,
keine harten Locks.
Mini-Games mit „So geht's“-Tutorial, animierter Touch-Geste, Vorlesen-Button,
Safe-Area, Android-Zurück, Auto-Pause, Medaillen, Herzen, Zeitbalken und
eigenen Vektor-Illustrationen.
**Engine:** Godot 4.7 (GDScript), Landscape 1280×720, `canvas_items`-Stretch.

### Startbildschirm „Fill's Limonaden-Garten“

- **Eine Szene, eine Hauptaktion:** Der große „Weiter“-Button startet die
  nächste Station des zuletzt genutzten Fachs.
- **Sechs Fächer-Schilder:** Deutsch, Mathe, Englisch, Programmieren,
  Sachunterricht und Medien sind leere, in die Bühne gemalte Schilder. Jedes
  Schild bekommt in Godot ein großes handgezeichnetes Fächer-Icon, Fokus-Glow, eine
  eigene Showcase-Animation und Klickfläche. Die Titel sind standardmäßig
  ausgeblendet und bleiben für Tooltip/Vorlesen/Barrierefreiheit erhalten
  (`show_label: true` blendet sie wieder ein). Die Fortschrittsbalken sind
  derzeit visuell deaktiviert, die Werte bleiben im Tooltip und in der
  Accessibility-Ausgabe. Medien und Programmieren öffnen direkt ihren
  Führerschein-Pfad.
- **Ruhige Icon-Choreografie:** Die sechs Animationen laufen nacheinander
  (Deutsch → Code → Englisch → Medien → Sachunterricht → Mathe), nie alle
  gleichzeitig. Reduced Motion schaltet den Reigen ab.
- **Aquarell-Bühne:** Ruhiger Garten mit Stand, neuer Wasserfarben-Fill-Pose
  links daneben und leerem Weiter-Schild in einem gebackenen Bild. Keine
  schwebenden Hotspot-Pillen und keine Sprechblase.
- **Tagesziel:** 10 handgezeichnete Zitronen mit Krone
  (`assets/ui/icon_zitrone_gezeichnet.png`, je 40 × 40 px in der bestehenden
  HUD-Leiste), gefüllt durch richtige Antworten; kein Streak- oder
  Verlustdruck.
- **Schnellzugriff:** Lektionen (mit handgezeichnetem blauem Buch-Icon
  `assets/ui/icon_lektionen_gezeichnet.png`), Sticker-Album, Mini-Spiele und
  Elternbereich (PIN) sind direkt erreichbar.

### Meine Lektionen

- **Kleines Schild unter Medien:** öffnet das Wasserfarben-Fenster
  „Meine Lektionen“ mit allen aktiven Eltern-Sammlungen und importierten
  Creator-Paketen als anklickbare Papierkarten.
- **Direktstart:** Ein Tipp startet die Lektion im passenden Fach-Runner, ohne
  den normalen Lehrpfad zu verschieben. Nach dem Ende geht es zurück ins
  Lektionsmenü.
- **Filter:** Alle / Eltern / Creator und Fachfilter; Karten zeigen Fach,
  Klasse, Aufgabenzahl, Quelle und Datum.
- **Neueste Eltern-Lektion:** bekommt ein goldenes „Neu“-Badge und den
  `certificate_shine.gdshader` als langsamen Gold-Loop; bei reduzierter
  Bewegung statisch.
- **Zugänge:** Hauptmenü-Schild, Button im Elternbereich und „Starten“ im
  Aufgaben-Generator.
- **Hintergrund:** eigener Recraft-Lernraum (`assets/ui/lessons/`), Kartenpapier
  als deterministische Pillow-Textur.

### Medien- und Code-Führerschein

- **5 Stufen pro Programm:** K0–K4, jeweils ein eigener Zertifikatstitel
  (Medien-Entdecker bis Medien-Profi, Code-Entdecker bis Code-Meister).
- **Module = bestehende Abschnitte:** `medien.json`/`code.json` referenzieren
  die vorhandenen 260 Medien- und 398 Code-Aufgaben; es werden keine Aufgaben
  dupliziert.
- **Wasserfarben-Reise:** breiter, warm gelber gemalter Weg mit weißen
  Strichen und Papier-Schatten, gelben erledigten Modulen (Haken), violettem
  aktuellem Modul (Nummer) und gesperrten Papierknoten (Schloss). Die Bühne
  zeigt nur Pflanzen in den Ecken, keine Requisiten. Kein Zahnrad, kein
  Scheme-Tab und kein Modul-starten-Button; das aktuelle Modul startet direkt
  über den Kreis, zukünftige sind gesperrt. Wiederholen erledigter Module ist
  jederzeit möglich. Oben rechts benennt eine kleine Papier-Pille das
  Programm („Medien“ bzw. „Code“) samt handgezeichnetem Fächer-Icon und dem Zusatz
  „Führerschein“.
- **Prüfungs-Flagge:** am Wegende, wird erst nach allen Modulen aktiv und
  startet die Prüfung. Nach Bestehen wird sie gold mit Haken.
- **Zertifikat-Emblem oben:** grau mit Schloss, bis das Zertifikat ausgestellt
  ist; danach bunt und klickbar. Die vollständige Modulliste steht im
  Zertifikat, nicht auf der Reise.
- **Prüfung:** 10 gemischte Aufgaben aus allen Modulen der Stufe, 60 % zum
  Bestehen. Die Prüfung ist wiederholbar; „Durchgefallen“ gibt es nicht.
- **Zertifikat:** lokal unter `user://zertifikate/` als Bild speicherbar,
  mit Name, Stufe, Datum, Modulliste, Siegel und Fill-Signatur. Klar
  gekennzeichnet als Fill-Spaß-Zertifikat, kein offizieller Abschluss.
- **Elternbereich:** kompakte Statuskarte pro Programm mit Modulzahl,
  Prüfungsstatus und direktem Pfad.

## 1. Aktive Fächer & Generatoren

Alle Fächer werden über `SubjectRegistry` registriert; Kacheln, Klassenauswahl
und Analytics-Tabs entstehen automatisch aus der Registry.

### FillMath (`fill_math`) – aktiv, Klassen 0–4

- **Grundrechenarten:** Plus, Minus, Mal, Geteilt – Zahlenräume und Operatoren
  wachsen mit der Klassenstufe (Vorschule bis Klasse 4).
- **Vorschul-Visuals (Klasse 0):**
  - **Bilder-Rechnen:** Icon-Gruppen aus `assets/ui/` (Zitronen, Münzen, Tiere)
    zeigen z. B. „2 Zitronen und 3 Zitronen“; die Gesamtzahl wird über den
    Numpad eingegeben.
  - **Mengen-Drag:** Mehrere DragTiles werden in eine zählende DropZone
    gezogen („Füge 3 Zitronen in den Korb“, „Sortiere 4 Katzen in die Kiste“);
    die Anzahl im Behälter ist die Antwort. „Leeren“ setzt den Behälter zurück.
- **Sachaufgaben:** K1 einstufig im Zahlenraum 20; K2 zweistellige Add./Sub.
  mit Übertrag/Borgen, Zwei-Schritt-Aufgaben, Einkaufen/Wechselgeld und Teilen;
  K3 dreistellige Zwei-Schritt-Aufgaben, 2-stellig × 1-stellig, Division mit
  Rest, Längen/Gewicht/Zeit und Geld; K4 Rabatt/Wechselgeld, Bus-Rundung,
  Durchschnitt, Zaun/Umfang, km/m, 2-stellig × 2-stellig, Division, Zeit,
  Brüche, 4-stellige Zwei-Schritt-Aufgaben, Budget und Rezept-Skalierung.
- **Geometrie:** Dreieck, Kreis, Quadrat, Rechteck; Abfrage von Ecken- und
  Kantenzahl, Formeigenschaften und Kombinationen (Ecken + Kanten).
- **Uhrzeit:** Digital- und Analoguhr; Zeitsprünge vorwärts/rückwärts
  („30 Minuten nach 14:15 Uhr“), Minuten bis zur vollen Stunde, großer Zeiger,
  Tageszeiten (7–20 Uhr) ab Klasse 3. Neue Puzzle-Abschnitte „Uhrzeit lesen“
  zeigen ein Ziffernblatt und vier Zeitangaben zur Auswahl.
- **Zahlen-Puzzles:** Zahlenhäuser (Dach = Summe der beiden Fenster),
  fehlende Zahlen in Rechnungen („4 + ? = 10“) und Zahlen nachspuren (0–9).
  Die Mathe-Lehrpfade haben acht neue Abschnitte: Zahlen schreiben,
  Zahlenhäuser und „Welche Zahl fehlt?“ (K0/K1), Zahlenhäuser bis 100 (K2)
  sowie Uhrzeit lesen (K1/K2).
- **Geldwerte:** Euro-/Cent-Beträge addieren und subtrahieren, Wechselgeld
  berechnen, Cent-Umrechnung (z. B. „3 € und 50 Cent“).
- **Geld bezahlen (`money_pay`):** Münzen passend legen. Ab Klasse 2 blendet
  der Mathe-Lehrpfad die laufende „Bezahlt“-Summe aus, damit die Kinder die
  Münzen selbst zusammenzählen; in K0/K1 bleibt sie als Hilfe sichtbar. In
  selbst erstellten Aufgaben ist die Summe über „Bezahlt-Summe anzeigen“
  optional wählbar.
- **Einmaleins-Trainer:** 1er- bis 10er-Reihe, gezielte Reihenauswahl über
  `MathGenerator.generate_times_table(row, level)`; Niveau 1–3 steuert den
  Multiplikatorbereich, zusätzlich Divisions- und Lückenaufgaben.
- **Lesbare Zahlen:** In Aufgabentexten und Vorlesetexten werden Zahlen über
  20 als Ziffern dargestellt; nur Zahlen bis 20 bleiben ausgeschrieben.
- **Adaptiv:** `MathGenerator.difficulty` wird aus der bisherigen Mathe-
  Erfolgsquote abgeleitet (0,8–1,15); niedrige Quote verkleinert Zahlenräume,
  Faktoren, Preise und Streifen-Teile sanft, hohe Quote nutzt den vollen Bereich.
- **Ausgabe:** `generate_task(grade)` und `generate_section(grade, 10)` liefern
  validierte Task-Dictionaries mit `type` (u. a. `numpad`, `choice`,
  `number_line`, `balance`, `clock_set`, `money_pay`, `bar_model`, `puzzle`),
  `prompt`, `spoken`, `answer` und typspezifischen Feldern.
- **Zahlenstrahl:** Bei `number_line` stellt das Kind die gesuchte Zahl per
  Schieberegler ein. Über dem Strahl steht groß die **„Aktuelle Zahl“**, die
  beim Ziehen live mitläuft; darunter zeigt eine Skala Zwischenwerte
  (z. B. 0, 5, 10, 15, 20). Die Aufgabe ist sofort prüfbar
  (Startwert = Minimum). Zahlenstrahl-
  Aufgaben erscheinen in Mathe K1 „Am Zahlenstrahl“ (`k1_s12`), K2
  „Interaktiv: Strahl, Waage, Uhr, Geld“ (`k2_s13`), in den Mix-Abschnitten
  sowie in K4 „Schätzen bis 100“ (`k4_s12`).

### FillDeutsch (`fill_deutsch`) – aktiv, Klassen 0–4

- 5 Lehrpfade (`deutsch_k0.json` … `deutsch_k4.json`), insgesamt **58 Abschnitte
  mit 712 Aufgaben**; das Spiel zieht 10 Aufgaben pro Runde. Neu: Memory
  Bild↔Wort, Silben klopfen, Geschichten ordnen, Wörter sortieren, Fehler
  finden, „Erklär es Fill“ und der Puzzle-Abschnitt „Tierstimmen ziehen“
  (Geräusch hören, passendes Tierbild in den Rahmen ziehen).
- Phonologische Bewusstheit (Anlaute, Silben, Reime), Bild-Wort-Zuordnung,
  Hörverstehen, Diktate **mit Kontextsatz** (Vorlesen = Kontext + Wort,
  auch bei eigenen Generator-Diktaten ohne separaten Vorlesetext),
  Drag-and-Drop-Satzbausteine, Wortarten/Wortfamilien, Rechtschreibung,
  Leseverstehen.
- Abschnittsauswahl über die Anzahl abgeschlossener Abschnitte.

### FillEnglish (`fill_english`) – aktiv, Klassen 1–4

- `english_k1.json`: 11 Abschnitte (Hello, Animals, Colours, Numbers, Toys,
  Family, Phonics, Classroom, Memory, Clothes/Jobs, Days of the week),
  135 Aufgaben.
- `english_k2.json`: 9 Abschnitte (+ Listen & Do, Sight Words, Satzbau),
  108 Aufgaben.
- `english_k3.json`: 9 Abschnitte (+ Story Time, A/An & Plurals), 108 Aufgaben.
- `english_k4.json`: 11 Abschnitte (+ Reading: Why?, Write & Explain),
  132 Aufgaben.
- **483 Aufgaben in 40 Abschnitten**; Prototyp der neuen Interaktionen:
  Phonics-Paare, TPR-Bildhören (`scene_tap`), Memory, Sortieren, Geschichten
  mit PEER/CROWD-Fragen, Fehler finden, englische Tastatur und Erklär-Aufgaben.
- Choice-, Audio- und Bildaufgaben mit deutschem Prompt, englischer Antwort,
  Hinweis und englischer Vorleseausgabe; Diktate/Keyboard mit englischem
  Kontextsatz bzw. deutscher Übersetzungsvorgabe.

### FillSach (`fill_sachunterricht`) – aktiv, Klassen 0–4

- 34 Abschnitte/349 Aufgaben: Sinne, Wetter, Tiere/Pflanzen, Körper, Wasser/Luft,
  Lebensräume, Magnete/Strom, Schwimmen/Sinken, Verkehr, Wasserkreislauf,
  Kräfte, Karten, Berufe, Recycling, Ernährung, Ökosysteme und Technik.
- **An die richtige Stelle (`place_parts`):** Fünf eigene Bildpuzzle-Boards mit
  Schattenbildern und drag-/antippbaren Teilen – Schneemann (K0, seit
  22.12.2026 mit handgezeichneten Teilen: Kopf, Hut, Nase, Kugeln und Arme),
  Körperteile (K1), Organe (K2, seit 22.12.2026 mit handgezeichneten Teilen
  für Gehirn, Lunge, Herz und Magen), Auto-Teile (K3) und
  Computer/Programmieren (K4). Jede
  Aufgabe hat eine kindgerechte „Warum?“-Erklärung; die Lösung zeigt das
  vollständig zusammengesetzte Board. Bei den Körperteilen sind beide Arme
  bzw. Beine gleichwertig und dürfen beliebig in den beiden passenden Feldern
  platziert werden. Sobald ein Teil ausgewählt oder gezogen wird, leuchten nur
  die passenden freien Felder; alle anderen werden gedimmt und ignorieren
  Eingaben. Dadurch bleibt auch der Schneemann-Kopf erreichbar, obwohl Hut und
  Nase direkt daneben liegen.
- **Lernkarten-Quiz** (`learn_quiz`): Quizfrage direkt im Zentrum; seitlicher
  „Wissen“-Button öffnet die Merksätze als separate Vorlese-Buttons. Beim
  Öffnen werden alle Merksätze automatisch vorgelesen, zusätzlich gibt es
  „Alle Merksätze anhören“. Generator-Vorschau und Creator zeigen Titel und
  Merksätze direkt an. Der Vorlese-Button liest nur die aktuelle Frage. In K0/K1 zusätzlich
  bildgestützte Wortschatz-Choice; ab K2 nur Lernkarten-Quiz, keine
  Memory-/Tipp-/Zwei-Antwort-Aufgaben.

### FillMedien (`fill_medienkompetenz`) – aktiv, Klassen 0–4

- 26 Abschnitte/260 Aufgaben: Medienarten, Werbung, Bildschirmzeit, Privatsphäre,
  Passwörter, Fotos/Einverständnis, Quellen, Fake News, Netiquette,
  Urheberrecht, Algorithmen, KI/Deepfakes und Medienzeit.
- **Lernkarten-Quiz** (`learn_quiz`) mit seitlichem „Wissen“-Button und
  separaten Merksatz-Buttons, Sortieren und Erklärfragen; keine Memory-,
  Tipp-, Szenario- oder Quellen-Check-Aufgaben mit zwei Antworten am Stück. Keine echten Konten/URLs
  oder personenbezogenen Daten.

### FillCode (`fill_code`) – aktiv, Klassen 0–4

- Fünf Lehrpfade `code_k0.json` … `code_k4.json`: **34 Abschnitte mit 398
  Programmieraufgaben** (K0: 4, K1: 8, K2–K3: je 7, K4: 8) mit aufsteigender
  **Stufe 1–5**.
- **Bedienung wie bei Lightbot/Code.org:** Fill läuft als Figur durch einen
  Garten (Büsche/Felsen, Teiche, Zitronen, Limonadenglas) und gleitet,
  dreht sich, stößt an, rutscht, springt und jubelt. Das Programm besteht aus
  festen Feldern mit Einfügemarke; Befehle lassen sich antippen (Weg, Tauschen,
  Davor), ziehen und per „Zurück“/„Alles weg“ ändern. Beim Ablauf leuchtet der
  laufende Befehl, der fehlerhafte wird rot. „Los!“/„Stopp“, drei Tempi und ein
  **Einzelschritt** (ab Klasse 3).
- **Mehrere Versuche:** bis zu drei, Prüfungen einer; danach „Lösung zeigen“.
  Der Lernreport zählt nur den ersten Versuch. **Bis zu 3 Sterne** für kurze
  Programme, pro Kind gespeichert.
- **Wiederhole-Block** mit mehreren Befehlen (nur die Befehle darin zählen
  gegen das Limit), **Richtungspfeile** in Klasse 1 und **Zaubersprüche**
  (Unterprogramm mit eigener Leiste) in Klasse 4. Jeder Abschnitt beginnt mit
  einer kleinen Geschichte von Fill.
- **Hilfe, Vorführung, Level-Karte:** Die Glühbirne hilft in drei Stufen (mehr Hilfe =
  weniger Sterne). Neue Konzepte zeigt eine Hand einmal vor (mit „?“ wiederholbar). Langsame Leser klicken
  selbst mit „Weiter“ durch, „Vorlesen“ liest jeden Satz vor, „Automatisch“ lässt die
  Vorführung von selbst laufen.
  Jeder Abschnitt ist eine Karte mit **10 festen Leveln** und Sternen; 10 perfekte Level
  bringen **3 Münzen** mit eigenem Feier-Bildschirm, volle Klassen gibt es als
  Code-Sterne-Sticker.
- **Bedingungen (Klasse 4):** „Wiederhole bis Ziel“ und „Wenn … dann … sonst …“ mit
  mehreren Gärten, die Fill nacheinander ausprobiert. Abschnitte „Bis zum Ziel“ und
  „Wenn-Dann“.
- **Winter im Garten:** Schlüssel und Tür, Schalter und Brücke, der Eisfuchs und der
  Warten-Block (Abschnitte in Klasse 2, 3 und 4).
- **Bau dein Level:** Kinder bauen eigene Level (nur lösbare werden gespeichert) und
  spielen sie; Eltern bekommen sie als Paket.
- **Elternbericht „Programmieren genauer“:** Ampel je Konzept, ein Satz in Alltagssprache,
  Übungstipp und Export (CSV/Markdown).
- **Spezialsteine:** Wasser, Eis und Sprungstein als neue Felder. Der Eisstein
  friert Wasser ein, Fill rutscht über Eis; der Sprungstein trägt über ein Feld.
  Die Leiste zeigt Anzahl und Beschreibung; im Programmaufbau lassen sich
  Eisstein/Sprungstein als eigene Befehle einbauen.
- **Klasse 0 (Vorschule):** „Tippe den Weg“ (`tap_path`). Das Kind tippt ein
  Feld direkt neben Fill an; Fill springt genau einen Stein weiter und dreht
  sich automatisch in die Laufrichtung. Mauern blockieren den Weg, die
  nächsten gültigen Felder sind hervorgehoben. Keine Befehlseingabe, keine
  Wiederholungen – nur tippen bis zum Ziel.
- **Klasse 1:** Schritt für Schritt (Richtungspfeile), Dreh dich (Links/Rechts),
  Um die Ecke, Wiederholen (erster Wiederhole-Block), Erster Fehler (Debug),
  Der Fluss, Pfeil-Wege.
- **Klasse 2:** Wege mit Hindernissen, Zitronen sammeln, Schleifen, Fehlersuche,
  Sparprogramm (enge Limits), Programm-Puzzle (Parsons, Vorhersage, Weg
  nachtippen), Treppen-Muster.
- **Klasse 3:** Längere Wege, Sammeln & Drehen, Schleifen & Sammeln, Zwei Fehler,
  Muster, Vorhersagen & Wege, Schleifen-Muster.
- **Klasse 4:** Labyrinth, Sammelpfad, Debug-Profi, Kurz und knapp (Schleifen),
  Meisterpfad (Sammeln + Schleifen), Meister-Puzzle, Muster-Meister,
  Zaubersprüche (Unterprogramm), Bis zum Ziel, Wenn-Dann, Winter: Meisterweg.
- Didaktische Orientierung: **Code.org CS Fundamentals** (Happy Maps, Maze
  Sequence/Debugging, Bee Loops) und **Bee-Bot**-Progression (DTH), angepasst an
  die 5×5-Engine.
- Aufgabenmodi: `move` (Ziel erreichen), `collect` (alle Sterne einsammeln und
  Ziel erreichen), `debug` (fehlerhaftes Programm reparieren), `loop`
  (Befehlslimit erzwingt Schleifen).
- 5×5-Grid mit Startposition, Blickrichtung, grünem Ziel-Haken, goldenen Sternen
  und Wänden.
- Befehlsleiste: Vorwärts, Links drehen, Rechts drehen, Schleife (×2/×3/×4) für
  den nächsten Befehl, Löschen, Alles löschen, Start. Ausführung wird Schritt
  für Schritt animiert.
- **Vorlesen:** „Vorlesen“ liest Stufe, Aufgabe und Hinweis; „Tipp hören“ liest
  die Aufgaben-Hilfe. Kein automatisches Vorlesen.
- Debug-Aufgaben starten mit einem vorbelegten, unvollständigen Programm; das
  Kind repariert es mit den vorhandenen Befehlen.
- Klassen 3/4 nutzen die eigenen k3/k4-Lehrpfade; der Loader fällt nur dann auf
  eine niedrigere Stufe zurück, wenn eine Datei fehlt.

**Didaktische Orientierung (Recherche):** Kodable (Sequencing, Loops,
Debugging, pre-reader-freundliche Maze-Aufgaben), Lightbot (Maze, Sterne/Items,
knappe Befehlslimits, Prozeduren), Bee-Bot (Positionssprache, aufsteigende
Maze-Stufen) und ScratchJr (Blocksequenzen). Daraus sind Sequenzen,
Richtungswechsel, Wände, Schleifen, Stern-Sammeln, Fehlersuche und die Stufen
1–5 übernommen. Bedingungen und Funktionen sind als spätere Ausbaustufe
vorgesehen, weil sie für die 5×5-Befehlsleiste eigene UI-Konzepte brauchen.

## 2. Verfügbare Lektions-Typen

| Typ | Eingabe | Verwendung |
|---|---|---|
| Fehlerdialog | Weiter / Neuer Versuch / Richtige Lösung anzeigen; Lösung bleibt bis „Weiter“ | alle LessonShell-Fächer |
| `numpad` | Ziffernblock + ✓ | FillMath, Zahlenantworten |
| `dictation` / `keyboard` | QWERTZ-Kinder-Tastatur | FillDeutsch-Diktate |
| `choice` | Text- oder Bild-Buttons | FillDeutsch, FillEnglish, FillMath |
| `color_choice` | Große Farbfelder, Direktantwort per Tap (Namen optional sichtbar) | Farben erkennen, eigene Aufgaben |
| `drag` | Drag-and-Drop oder Tap-to-place | FillDeutsch-Satzbau, Bildzuordnung |
| `audio` | Soundbutton + Choice | Hörverstehen |
| `visual_numpad` | Icon-Gruppen + Ziffernblock | Vorschul-Bilder-Rechnen |
| `visual_choice` | Icon-Gruppen + Zahlenauswahl (Text-Buttons, keine Bild-Antworten; bei `?` auch links/rechts/gleich viele) | Vorschul-Bilder-Rechnen, Mengenvergleich |
| `drag_count` | Mehrere DragTiles → zählende DropZone | Vorschul-Mengenaufgaben |
| `code` | Programmleiste + Garten-Spielfeld, Stufe 1–5 | FillCode (Sequenz, Sammeln, Debug, Wiederhole-Block, Zauberspruch) |
| `code: parsons` | Befehlsteile antippen | Programm aus Teilen bauen |
| `code: predict` | Vorhersage wählen, Programm starten | Folgen von Code einschätzen |
| `code: trace_path` | Grid-Felder antippen | Weg lesen/nachvollziehen |
| `match_pairs` / `memory` | Karten antippen, Paare finden | Wort↔Bild, EN↔DE, Rechnung↔Ergebnis |
| `sort_bins` | Wort/Karte antippen, dann Korb | Wortarten, a/an, one/many, Kategorien |
| `scene_tap` | Hörbefehl → Bild/Hotspot antippen | TPR, Hörverstehen (EN/DE) |
| `story` | Bild-/Textkarten ordnen + Fragen | Dialogisches Lesen, Erzählen |
| `spot_error` | Fehler-Token + Korrektur wählen | Rechtschreibung, Grammatik, Code |
| `number_line` / `balance` / `bar_model` | Zahl am Strahl einstellen (aktueller Wert sichtbar), Waage, Streifen | Mathe-CPA |
| `clock_set` / `money_pay` | Zeiger (12h/24h) oder Münzen einstellen | Uhr und Geld |
| `trace` / `tap_rhythm` | Nachspuren, Silben klopfen | Motorik, Phonologie |
| `teach_fill` | Begründung wählen | Elaboration/„Erklär es Fill“ |
| `experiment` | Vermutung → Beobachtung → Erklärung | Sachunterricht |
| `scenario` | mehrstufige Alltagssituationen | Medienkompetenz |
| `source_check` | Quelle/Behauptung mit Kriterien prüfen | Medienkompetenz |
| `learn_quiz` | Seitliches „Wissen“-Popup, dann Quizfrage beantworten | Sachunterricht, Medienkompetenz |
| `place_parts` | Bildteile per Drag-and-Drop oder Antippen an die richtige Stelle setzen; Schattenbilder, Vorbelegung, „Warum?“-Erklärung | Sachunterricht, eigene Bildpuzzles |
| `puzzle` | Fünf Puzzle-Arten: Zahlenhaus, fehlende Zahl, Uhrzeit lesen, Zahl nachspuren, Geräusch zu Bild ziehen | Mathe, Deutsch, eigene Puzzles |

`DropZone` unterstützt neben der Einzelantwort den Zählmodus: Sie sammelt
mehrere per Drag-and-Drop abgelegte Icons, zeigt den Zähler und meldet die
Anzahl als Antwort. Ein Tap auf ein DragTile fügt ebenfalls ein Element hinzu.

Gemeinsamer Ablauf: Sprachen/Mathe 10, FillCode 12 Aufgaben pro Abschnitt, sofortiges Feedback
(1 Sekunde), Fortschritts-Zitronen, Ergebnis-Overlay mit Neustart/Menü.
Antwortvergleich: getrimmt, Groß-/Kleinschreibung ignoriert, `ß` = `ss`,
Zahlen numerisch (führende Nullen erlaubt).

## 2a. Lektions-UI (Kinder)

- Kopfzeile: großer **Start**-Button mit Haus-Icon, Fach-Pille mit Symbol und
  Klassenstufe, Fortschritt **x/y** mit Balken sowie Münzstand.
- Zentrale Aufgabenkarte: große Frage, Antwortfeld, darunter die Eingabe.
  Numpad-Aufgaben nutzen ein 5-spaltiges Ziffernfeld (zwei Reihen); der große
  **Prüfen**-Button sitzt rechts daneben, damit er beim Tippen einer Ziffer
  nicht versehentlich ausgelöst wird; Diktate eine kompakte Kinder-Tastatur
  mit **Prüfen**;
  Choice/Drag/Story usw. bleiben im selben Kartenbereich und scrollen bei
  kleinen Auflösungen innerhalb der Karte.
- Rechts: Fill mit Sprechblase („Du schaffst das!“, „Hör gut zu!“ usw.),
  **Vorlesen** (mit Stopp-Status), **Tipp** und bei Lernkarten zusätzlich
  **Wissen** (mit handgezeichnetem aufgeschlagenem Buch-Icon
  `assets/ui/icon_wissen_gezeichnet.png`, ebenso am „Warum?“-Button bei
  Erklärungen). Der Tipp zeigt und liest einen praktischen Denkanstoß, ohne die
  Lösung zu nennen (z. B. Stellenwerte, Rechenweg, Silben, Ausschlussverfahren).
  Fehlt in einer Aufgabe ein hinterlegter Hinweis, wird automatisch ein
  passender Tipp aus Aufgabentyp und Fach erzeugt.
- **Notizblatt:** Aufgaben mit `scratchpad: true` zeigen rechts den Button
  **Notizblatt**. Er öffnet ein fast bildschirmfüllendes Kästchenpapier
  (7-mm-Kästchen, ca. 38 px auf 1280×720) mit Stift, Radierer, Löschen und
  Fertig. Gezeichnet wird per Finger, Stylus oder Maus; der Radierer entfernt
  Teilstücke, das Raster bleibt sichtbar. Die Zeichnung bleibt beim Schließen
  und erneuten Öffnen innerhalb derselben Aufgabe erhalten (normalisiert, also
  auch nach Drehen/Skalieren) und wird bei der nächsten Aufgabe geleert.
  Schriftliche Mathe-Aufgaben (`Rechne schriftlich: …` in K3/K4) erhalten die
  Option automatisch; im Eltern-Generator und HTML-Creator lässt sie sich per
  **„Notizblatt anbieten“** für jede Aufgabe aktivieren.
- **Zählhilfe:** In Bild-Zählaufgaben lassen sich die Dinge antippen und
  abstreichen; der Mathe-Tipp verweist nur dann darauf, wenn diese Bilder
  tatsächlich sichtbar sind.
- **Wasserfarben-Effekte:** dezentes Papierkorn auf Home- und
  Führerschein-Hintergründen, ein goldener Lichtstreifen über dem Zertifikat
  und ein weicher Wasserfarben-Reveal bei Szenenwechseln, beim Öffnen der
  Klassenauswahl und beim Öffnen von „Meine Lektionen“. Die Effekte nutzen
  keine Screen-Textur; bei reduzierter Bewegung bleibt der Glanz statisch und
  Szenenwechsel erfolgen direkt.
- **Tagesziel nur im Hauptmenü:** Die Lektionsansicht hat keine untere
  „Dein Übungsziel“-Leiste mehr; die Aufgabenkarte nutzt die volle Höhe.
- Feedback: Fortschrittssegment wird grün/rot, Fill jubelt bzw. schaut traurig,
  Fehlerdialog mit „Nochmal versuchen“, „Lösung zeigen“ und „Weiter“.
- Zurück/Start fragt vor dem Verlassen der Runde nach; die Ergebnis-Karte zeigt
  richtige Antworten, Münze und die Optionen „Neue Aufgaben“/„Zum Hauptmenü“.

## 3. Mini-Games

Start nur mit mindestens eine Münze; jeder Versuch (auch „Nochmal“) kostet
`CoinManager.spend_coins(1)`. **Ausnahme:** Fills Wimmelwelt ist kostenlos und
braucht keine Münze. Der Eltern-Toggle blockiert Start und Retry.

- **Gemeinsame Mini-Game-Schicht:** Start-Overlay mit „So geht's“-Karte,
  animierter Touch-Geste (Tippen, Halten, Ziehen) und Vorlesen-Button
  (`TTSManager`); Start- und Game-Over-Overlay mit Medaille, Bestwert,
  Münzstand und „Nochmal (eine Münze)“.
- **TV-Modus:** Desktop/large screens starten über `MinigameCabinet` einen
  echten 1280×720-SubViewport im prozeduralen Retro-TV-Gehäuse (Zimmer,
  Standfuß, Knöpfe, Glasreflexion). Mobil/kleine Fenster spielen
  bildschirmfüllend; die Spiellogik bleibt überall 1280×720.
- **Touch & Android:** Safe-Area für Zurück/Pause/Münze/Lenkung, großer
  Haus-Icon-Button (`icon_home.png`) als Zurück zum Mini-Spiele-Hub, Android-
  System-Zurück (Spiel pausiert bzw. kehrt zum Hub zurück) und Auto-Pause bei
  App-/Fokuswechsel.
- **Ergebnis:** Medaillen-Icon (Bronze/Silber/Gold), „Neuer Bestwert!“,
  Ergebnis-Vorlesen und einheitlicher Weg „Nochmal“ oder „Zum Hauptmenü“.
- **Sicherheitsnetz:** kurzer In-Game-Hinweis beim ersten Start („Tippe immer
  wieder!“, „Halte links oder rechts!“, „Ziehe Fill mit dem Finger!“) und
  automatisches Ausblenden; der Hinweis wird beim Game-Over entfernt.

### Fills Wimmelwelt

- **Eigenständiges Suchspiel** im Mini-Spiele-Hub (`WimmelWorld.tscn`) und als
  Aufgabentyp `wimmel` in Lektionen. Kein Münz-Gate im Wimmel-Katalog.
- **Szenenbild mit Pan/Zoom**, normalisierten Hotspots, Ziel-Leiste,
  freundlichem Fehl-Tipp, Tipp-System und Tastatur-Fadenkreuz.
- **Großansicht der Ziele:** Jedes Vorschaubild ist antippbar; es öffnet
  Bildausschnitt, Namen, optional den Fakt und einen Vorlese-Knopf.
- **Vollbild statt TV:** Die Wimmelwelt umgeht bewusst das Retro-TV-Gehäuse
  der Mini-Spiele und nutzt die gesamte Bildschirmfläche.
- **Wissenskarten:** Jeder Fund öffnet einen Bildausschnitt und einen kurzen,
  automatisch vorgelesenen Fakt. „Nochmal hören“ und optional „Mehr erfahren“.
- **Hörsuche:** Jede der fünf Szenen hat einen eigenen Auftrag „Hörsuche“ mit
  fünf natürlichen Suchgeräuschen (z. B. Dampflokomotive, Buntspecht,
  Baustelle, Wasserrad, Filmklappe). Das Spiel spielt den Ton ab; das Kind
  sucht das passende Ding im Bild. Die Zielkarten zeigen in diesem Modus
  keine Bilder/Namen, sondern Ton-Symbole; „Ton abspielen“ wiederholt den
  aktuellen Ton. Ein falscher Ton öffnet keine Wissenskarte, sondern gibt
  einen freundlichen Hinweis. 16 neue Aufnahmen unter `assets/audio/wimmel/`
  (CC0, CC BY-SA 3.0/4.0, Public Domain), 9 bestehende CC0-Töne
  wiederverwendet; Quellen in `LICENSES/WIMMEL_SOUNDS.md`.
- **Fortschritt:** Sterne (3/2/1 nach Tipps), einmalige Münzen, Resume,
  child-scoped Save-Bereich `wimmel`, Fundbuch.
- **Eltern-Wimmel-Werkstatt:** Bildimport (PNG/JPG/WebP, lokal, EXIF-Strip),
  Hotspots zeichnen, Fakten und Ziele hinterlegen, testen, speichern,
  bearbeiten, löschen, als `.fillwimmel` exportieren/importieren. Eigene
  Wimmelbilder landen ausschließlich in `TaskLibrary` und damit unter
  „Meine Lektionen“. Der Upload ist für Desktop/Android vorgesehen; im
  Web-Build wird er bewusst mit einem Hinweis blockiert, bis eine
  Browser-Dateibrücke getestet ist.
- **Fünf Launch-Szenen:** alle mit `nano_banana_pro_4k` aus der Hafen-Referenz
  erzeugt (Quelle je 5504×3072, 40 Credits; Laufzeitfassung 2560×1429):
  „Am Hafen“ (Klasse 2, 20 Ziele / 6 Aufträge, inkl. „Genau hinschauen“ und
  „Hörsuche“), „Wald und Wiese“ (Klasse 2, 15 Ziele / 4 Aufträge), „Unsere
  Stadt“ (Klasse 3, 13 Ziele / 4 Aufträge), „Wasser, Energie und Klima“
  (Klasse 4, 13 Ziele / 5 Aufträge) und „Medienwerkstatt“ (Klasse 3,
  16 Ziele / 4 Aufträge). Alle 23 Aufträge (davon 5 Hörsuchen mit je
  5 Geräuschen) und 77 Ziele sind mit Fakten, Hotspots und Zielvorschauen im
  Katalog. Zwei zuvor getestete Szenen („Fills bunter Garten“, „Auf dem
  Bauernhof“) wurden verworfen und entfernt.

### Fill Flight (`highscores.fill_flight`)

- Tap/Maus/Space = Hüpfen, Permadeath bei Röhre, Biene oder Boden.
- 3-2-1-Countdown, Pause (Button, Esc/P), Medaillen (Bronze 5, Silber 15,
  Gold 30) und „Neuer Bestwert!“.
- Handgezeichnete Röhren (`pipe_body.png` + `pipe_cap.png`): Lücken werden
  mit steigendem Score schmaler und das Tempo steigt moderat
  (160–260 px/s). Die untere Röhre reicht immer bis unter den Bildschirmrand
  und schwebt auch beim Schwingen nicht. Nur jede 5. Röhre schwingt vertikal,
  mit eigener Phase und fester Frequenz; beim Passieren/Score-Wechsel springt
  keine Röhre in der Position.
- **Bienen-Gegner** (`bee.png`, 60 × 44 px, Trefferfläche 40 × 28 px):
  startet zwischen zwei Röhren (nicht gleichzeitig mit ihnen; erste nach 6 s,
  danach alle 6,5–9,5 s), fliegt mit dem Röhrentempo nach links und schwingt
  sanft auf und ab. Berührung beendet das Spiel sofort (Game Over).
- Himmel-Deko aus Handzeichnungen: `balloon.png` in `FlightDecor` (statt
  Code-Ballon) und zwei langsam driftende Wolken (`cloud_1.png`,
  `cloud_2.png`) in der `Clouds`-Ebene hinter Röhren und Fill.
- Sammel-Zitronen in den Lücken geben +1 Punkt und nutzen die große
  handgezeichnete Zitrone (`pickup_lemon.png`, ca. 27 × 52 px statt des
  früheren Mini-Icons; Trefferbox 38 × 56 px); Partikel, Trail, Screenshake
  und roter Treffer-Blitz beim Tod.
- Neue Recraft-Bühne (Zitronengarten/Hügel) plus animierter Fill:
  Flugpose mit Jetpack, Flamme und Rauch bei jedem Tipp, Neigung und
  Squash. Start mit traurigem Fill im Game-Over.
- Audio: eigener Loop `minigame_flight_loop.ogg` (120 BPM, D-Dur) und
  Mini-Game-Sounds `mg_flap`, `mg_pipe`, `mg_lemon`, `mg_hit` sowie
  Countdown/„Los!“ (`mg_countdown`, `mg_go`).

### Lemon Jump (`highscores.lemon_jump`)

- Vertikaler Endless Jumper: Fill prallt automatisch ab und springt weiter.
- Steuerung: Pfeiltasten/A/D oder große Touch-Buttons links/rechts;
  auf Android zusätzlich per Neigungssensor (Gerät nach links/rechts kippen).
  Bildschirmrand-Wrapping.
- Handgezeichnete Plattformen (`assets/ui/minigames/sprites/`): statisch
  (Grasplattform `platform_static.png`), beweglich (Wolkenplattform
  `platform_moving.png`, schwingt horizontal und ist begehbar),
  zerbrechlich (angerissene Grasplattform `platform_breakable.png`, bricht
  nach einem Sprung und zeigt kurz die Bruchfassung
  `platform_breakable_broken.png`, die sich mit dem Shader
  `break_dissolve.gdshader` auflöst), Trampolin/Federplattform (gerade rosa Plattform
  `platform_extra_pink.png` im Ruhezustand, stärkerer Sprung, ab Score 140;
  beim Landen Animation `platform_spring.png` nach unten → flach →
  `platform_spring.png` um 180° gedreht → flach). Alle sichtbaren
  Plattformen sind benutzbar; es gibt keine wolkenförmige Deko im
  Hintergrund. Dazu flattert ein handgezeichneter Schmetterling
  (`butterfly.png`, `ButterflyDecor.gd`) im Garten-Hintergrund.
- Alle Plattformen werden so erzeugt, dass der nächste Höhenabstand
  (96–132 px) und der waagerechte Versatz inklusive Schwingbereich
  beweglicher Plattformen sicher mit einem normalen Sprung erreichbar sind;
  `check_lemon_jump.gd` prüft die Kette über 200 Plattformen.
- Handgezeichneter Sammelstern (`star_pickup.png`, +2) und seltene
  Bonuszitrone (`pickup_lemon.png`, +4, Sound `mg_lemon`). Perfekte
  Landungen in der Plattformmitte geben +2 und einen höheren Sprung; alle
  250 Höhenpunkte ein Meilenstein.
- 3-2-1-Countdown, Pause (Button/Esc/P), Medaillen (80/200/400), „Neuer
  Bestwert!“, Kamerashake und Wolken-Parallaxe.
- Android-Neigung: `Input.get_gravity()` liefert die screen-relative
  Links-rechts-Achse; zusätzlich ist `input_devices/sensors/enable_accelerometer`
  aktiv und dient als tiefpassgefilterter Fallback auf Geräten ohne
  Gravitationssensor. 0,35 s Kalibrierung beim Start, Deadzone, weiche
  Rückstellung; ohne Sensordaten erscheinen automatisch die Touch-Buttons.
- Kamera folgt nur nach oben; Sturz unter den Bildschirm beendet das Spiel.
- Score = Höhe + Bonus; Bestwert unter `highscores.lemon_jump`.
- Audio: eigener Loop `minigame_jump_loop.ogg` (126 BPM, G-Dur) und
  Mini-Game-Sounds `mg_jump` beim Abprallen, `mg_spring` auf der Feder,
  `mg_break` beim Zerbrechen, `mg_fall` beim Sturz, `mg_star` für Sterne,
  `mg_perfect` für Perfekt-Landungen und `mg_milestone` für Meilensteine.
- Neue Recraft-Gartenbühne und animierter Fill: Seitenlaufpose, die für
  links/rechts gespiegelt wird, eigene Sprungpose in der Luft, Lauf-Bob,
  Neigung, Sprungstaub und Lande-Squash. Die Spielbreite folgt dem
  tatsächlichen Viewport (`_view_width`) statt fest 1280 px.

### Fill Catcher (`highscores.fill_catcher`)

- Fill bewegt sich am unteren Rand: Pfeiltasten/A/D, Touch-Buttons, Finger-
  Ziehen oder Tippen. Auf Android zusätzlich per **Neigungs-/Gravitationssensor**
  mit Beschleunigungssensor-Fallback (Kalibrierung, Deadzone, weiche
  Rückstellung); Touch und Pfeile bleiben parallel nutzbar. Neue
  Limonadenstand-Bühne, Atem-Bob und weicher Bodenschatten.
- Fallende Objekte: Zitrone +1 (`item_lemon.png`), Stern +2 (`item_star.png`),
  Münze +3 (als handgezeichnete Münze `assets/ui/minigames/sprites/item_coin.png`),
  goldene Zitrone +5 und +1 Leben (handgezeichnet mit Krone `item_golden.png`),
  Zeituhr +1 Punkt und +2 Sekunden Extrazeit (handgezeichnete Uhr
  `item_clock.png`, 12 % der Spawns nach 1,5 s), seltene Zeituhr +1 Punkt und
  +10 Sekunden Extrazeit (zweite handgezeichnete Uhr `item_clock_rare.png`,
  3 % der Spawns nach 5 s), handgezeichnete Bombe als Hindernis
  (`item_obstacle.png`) −1 Leben. Die Lebensanzeige
  nutzt drei handgezeichnete Herzen (`heart_full.png`/`heart_empty.png` in
  `HeartArt.gd`). Dieselbe Münze ersetzt als
  `assets/ui/icon_coin.png` die frühere Pixelart-Münze app-weit (HUD in Fill
  Flight, Lemon Jump, Fill Catcher und Mini-Spiele-Hub, Hauptmenü/Home,
  Lektionen, Code-Runner, Münzbelohnung) und wird linear mit Mipmaps
  gefiltert.
- Combo: aufeinanderfolgende Fänge erhöhen den Multiplikator bis ×5; ab 12
  Fängen startet der 6-Sekunden-**Fieber-Modus** (doppelte Punkte, Gold-Tint).
  Die beste Serie steht im Ergebnis.
- 3-2-1-Countdown, Pause (Button/Esc/P), Medaillen (30/70/120), „Neuer
  Bestwert!“, Glow/Wobble der Objekte, Fangkurz-Partikel, Screenshake und
  roter Blitz bei Treffern, Hintergrund mit Sonne, Wolken und Theke.
- 30-Sekunden-Timer oder 3 Leben; die Zeituhr verlängert die Restzeit um je
  2 Sekunden, die seltene Uhr um je 10 Sekunden, und der Zeitbalken wächst
  mit. Bei 0 Leben oder Zeitablauf ist das Spiel vorbei.
- Audio: eigener Loop `minigame_catcher_loop.ogg` (112 BPM, F-Dur) und
  Mini-Game-Sounds `mg_catch_lemon`/`mg_catch_star` beim Fangen von
  Zitrone/Stern, `mg_coin` bei Münzen, `mg_golden` bei der goldenen Zitrone,
  `mg_time` bei den Zeituhren, `mg_hit` bei Hindernissen, `mg_error` beim
  letzten Leben, `mg_fever` beim Fieber-Start und `mg_fanfare` bei
  Zeitablauf.
- Eigene Marktstand-Bühne: Zeltdach mit Streifen, Lichterkette, Gläser, Korb
  und Sonne; Zeitbalken oben, Leben als drei Herzen, Drag-/Tipp-Hinweis und
  Fieber-/Serien-Anzeige.

## 4. Belohnungssystem

- **50-%-Regel:** Ein Abschnitt gilt als bestanden, wenn mindestens 6 von 10
  Aufgaben richtig sind (höchstens 4 Fehler). Bei Erfolg: eine Münze,
  Belohnungsanimation und Abschnitts-Fortschritt; bei Misserfolg: 0 Münzen und
  „Nochmal versuchen“.
- Abbruch vor Aufgabe 10 setzt den Durchgang zurück (keine Belohnung, kein
  Abschnitts-Fortschritt).
- **Münzstand:** zentral über `CoinManager` (`get_coins`, `add_coins`,
  `spend_coins`, `can_afford`); Anzeige im Hauptmenü, in Lektionen und
  Mini-Games.
- **Highscores:** `SaveManager.get_highscore(game_id)` und
  `submit_highscore(game_id, score)`; Schlüssel: `fill_flight`, `lemon_jump`,
  `fill_catcher`.
- **Lernstatistik:** Erfolgsquote, Abschnitte, Aufgaben, richtige Antworten,
  Lernzeit und letzter Spieltag pro Fach über `AnalyticsManager`.

## 5. Elternbereich

- **PIN-Schutz:** 4-stellige PIN beim ersten Zugang (`PinSetup`), Prüfung über
  `PinDialog`; PIN ist eine Kindersicherung, keine Kryptografie.
- **PIN vergessen:** Rechen-Hürde 17 × 4 = 68 (`AdultMathReset`), danach neue
  PIN setzen.
- **Fill unterstützen (Spendenhinweis):** Karte in den Einstellungen unter
  „Info & Daten“: „Fill ist ein Hobbyprojekt. Wenn du etwas Gutes tun möchtest,
  spende doch an den Förderverein der Theodor-Heuss-Schule Hanau-Steinheim e. V.“
  mit Knopf „Spendenlink öffnen“. Der Link ist noch nicht eingetragen
  (`DONATION_URL` in `ParentDashboard.gd`); bis dahin zeigt der Knopf nur
  „Der Spendenlink wird noch ergänzt.“ Ist ein Link eingetragen, öffnet erst
  der Klick den Browser – Fill selbst bleibt offline. Provisorischer
  Wortlaut und Ansprechpartner, vor Veröffentlichung mit dem Verein abstimmen.
- **Dashboard:** Münzstand, abgeschlossene Abschnitte, Lernzeit,
  Gesamt-Erfolgsquote, PIN-Status und aktives Kind.
- **Wochenreport:** Der erste Analytics-Tab „Übersicht“ zeigt die letzten
  7 Tage mit Aufgaben, Trefferquote, Lernzeit, aktiven Tagen und einem
  Zeitverlauf pro Tag. Darunter stehen „Was sitzt schon?“ (sichere Fächer)
  und „Wo hakt es?“ (niedrige Trefferquote oder offene Wiederholungen).
- **Adaptiver Wochenplan:** `WeeklyPlanManager` verteilt offene
  Wiederholungen zuerst und danach die nächsten Lernziele je Fach auf die
  kommenden 7 Tage. Die verfügbare Zeit pro Tag ist im Plan wählbar (5, 10,
  15, 20 oder 30 Minuten, kindbezogen in `daily_learning_minutes`); der Plan
  hält das Budget ein, plant höchstens zwei neue Abschnitte pro Tag und
  markiert freie Tage. Wiederholungen werden nach Fehlversuchen und
  Fälligkeit priorisiert.
- **Aufgaben, die noch haken:** eigene Karte mit konkreten Aufgaben aus der
  Wiederholungs-Queue: Fach, Thema/Abschnitt, Aufgabentext, Fehlversuche und
  Fälligkeit. Die schwächsten sechs werden gezeigt, der Rest ist per
  „Alle … anzeigen“ aufklappbar. Die Liste steckt auch im CSV-/Markdown-Export.
  Der Report scrollt per `TouchScrollContainer` auch mit dem Finger, wenn die
  Geste auf einer Karte beginnt.
- **Kompetenz-Heatmap:** sechs Fächer × Vorschule/Klasse 1–4 mit
  abgeschlossenen Abschnitten, Trefferquote und Lernzeit; die aktuelle Klasse
  ist hervorgehoben, nicht unterstützte Klassen bleiben neutral.
- **Mehrere Kinder:** bis zu vier getrennte Spielstände pro Gerät. Jedes Kind
  hat Profil, Münzen, Klasse, Fortschritt, Analysen, Sticker, Zertifikate,
  Wiederholungen und ein eigenes Zeitbudget für den Wochenplan; PIN, Ton und
  App-Einstellungen bleiben gemeinsam. Wechsel, Anlegen und **Löschen mit
  Bestätigung** direkt im Elternbereich; das neue Kind öffnet den
  Profil-Editor. Das letzte verbleibende Kind ist vor dem Löschen geschützt.
- **Bericht-Export:** CSV und Markdown mit Wochenwerten, Wochenplan,
  Tagesverlauf, Stärken/Lücken, offenen Aufgaben und Heatmap unter
  `user://reports/`; auf Desktop öffnet sich der Ordner, auf Web startet ein
  Download, zusätzlich „Text kopieren“.
- **Tageshistorie:** `daily_history` speichert bis zu 90 Tage
  Aufgaben/Abschnitte/Lernzeit; `grade_analytics` hält die Werte pro Fach und
  Klasse getrennt.
- **Touch-Scrollen:** `TouchScrollContainer` macht die Seitenleiste, die
  Info-Ansicht, das Sticker-Album, den Wochenreport und die Eltern-Editoren
  auch auf Touchscreens scrollbar, wenn der Finger auf einem Button, Panel
  oder Formularelement beginnt. Das gilt u. a. für Sammlungsliste,
  Aufgaben-Formular und Vorschau im Aufgaben-Generator, den Paket-Editor,
  die Asset-Auswahl, Content-Pakete und die Analytics-Seiten. Eine Deadzone
  trennt Tipp und Drag; Slider/Textfelder bleiben eigenständig bedienbar.
- **Toggles:** Mini-Games an/aus (`SaveManager.is_minigames_enabled()` /
  `set_minigames_enabled()`); bei „Aus“ zeigen Hauptmenü und Minigame-Hub
  „Von Eltern gesperrt“.
- **Lautstärke:** getrennte Regler für **Musik** (`settings.music_volume`,
  Standard 20 %), Systemtöne (`settings.sfx_volume`, Standard 20 %),
  **Medien** (`settings.media_volume`: Tierstimmen, Geräusche und
  Audio-Aufgaben) und Sprache (`settings.tts_volume`) mit Prozentanzeige. Beim Loslassen gibt es eine
  kurze Probe: ein SFX-Klick, eine Tierstimme bzw. „Hallo! Ich bin Fill.“
  über die jeweilige Lautstärke. Die Musik reagiert direkt beim Ziehen.
- **Getrennte Regelung:** SFX und Sprache werden getrennt geregelt; die Sprachlautstärke
  wirkt auf Piper/Web-Browser und den System-TTS-Volume-Parameter (`spd-say -i`
  bzw. Android-TTS).
- **Analytics-Tabs:** pro Fach automatisch aus der `SubjectRegistry`, mit
  Abschnitten (abgeschlossen/versucht), Aufgaben, richtigen Antworten,
  Erfolgsquote, Lernzeit und Datum; Fortschrittsbalken.
- **Sammel-Sticker & Wochenauftrag:** 44 feste Sammel-Sticker (29 Fach-Sticker,
  5 Klassen-Medaillen, 6 Meister-Sticker, 4 Code-Sterne-Sticker) plus wiederholbare Wochen-Trophäen.
  Fach-Sticker schalten sich frei, wenn alle Abschnitte eines Fachs in einer
  Klasse geschafft sind; Klassen- und Meister-Sticker bauen darauf auf. Jeder
  Sticker gibt einmalig Münzen; neue Sticker tragen im Album einen Gold-Shader,
  einen goldenen Rahmen und ein `NEU`-Badge, bis sie angesehen wurden. Nach
  dem Freischalten erscheint ein inszenierter Sticker-Screen mit Konfetti,
  Sonnenkranz, Rarität, Münzwert und den Optionen „Weiter üben“ oder „Zum
  Hauptmenü“. Alte Abschnitts-Sticker zählen bei der Migration als Fortschritt,
  ohne rückwirkend Münzen zu geben. Das Sticker-Album ist über den Stern im
  Hauptmenü erreichbar.
- **Wochenreport:** Der Elternbereich zeigt „Diese Woche: Aufgaben, Erfolgsquote,
  Abschnitte, Auftrag, Sticker“.
- **Wiederholen:** falsch beantwortete JSON-Aufgaben landen in einer
  Spacing-Queue (`review_queue`, 1/3/7/14/30 Tage). Hauptmenü zeigt
  „Wiederholen (n)“, der Elternbereich die fällige Anzahl; die Runde mischt
  Fächer/Aufgabentypen und belohnt mit einer Münze bei ≥60 %.
- **Aufgaben-Generator:** eigener Unterpunkt im Elternbereich mit An/Aus-Schalter.
  Sammlungen werden pro Fach und Klasse angelegt, als eigene JSON-Datei unter
  `user://generated_lessons/` gespeichert und dem Fach angehängt. Der Editor
  unterstützt die Lesson-Typen von `LessonShell` (Auswahl, Farben wählen,
  Diktat, Tastatur, Audio, Drag, Numpad, Reihenfolge, Bilder-Rechnen,
  Mengen-Drag, Paare/Memory,
  Sortieren, Größen tippen (groß/klein/dick/dünn), Bild antippen, Geschichte,
  Fehler finden, Erklärfragen, Zahlenstrahl, Waage, Streifenmodell, Uhr, Geld,
  Nachspuren, Rhythmus, Experiment, Szenario, Quellencheck, Lernkarten-Quiz,
  **Zahlenhaus** statt des früheren Puzzle-Menüs) sowie FillCode-Aufgaben.
  Beim Typ **Zahlenhaus** werden nur noch Dachzahl, linke/rechte Kugel und die
  fehlende Seite angeboten; bestehende Aufgaben anderer Puzzle-Arten bleiben
  editierbar. **„An die richtige Stelle“ (`place_parts`)**
  ist im Eltern-Generator ausgeblendet, weil Teile/Felder als JSON zu technisch
  sind; bestehende `place_parts`-Aufgaben bleiben bearbeitbar und spielbar,
  und der HTML-Creator bietet den Typ weiterhin an. Die gemeinsame
  Typdefinition liegt in `data/task_types.json`; der HTML-Creator rendert
  daraus alle Typen (häufige Felder als Formular, komplexe als JSON-Vorlage).
  Die Eingaben sind
  klick- und listenbasiert (Körbe, Karten, Paare, Bilder, Fragen, Münzen,
  Start/Ziel) – JSON ist nur ein optionaler Expertenmodus für Sonderfälle.
  Eine Live-Vorschau zeigt Prompt, Antworten und Puzzle-Grafiken direkt beim
  Bearbeiten; die Lösung wird laufend berechnet. Mit **„Testen“** öffnet sich
  die aktuelle Aufgabe einmal in der LessonShell; nach dem Test geht es zurück
  ins Bearbeiten-Fenster. Der HTML-Creator hat denselben Test-Knopf mit
  interaktiver Testansicht für die häufigen Typen und Lösungsansicht für
  komplexe Typen. Bilder in „Weitere Optionen“ lassen sich per „Entfernen“
  löschen; ist der Schalter aus, werden optionale Felder (Vorlesetext, Hinweis,
  Lesetext, Bild) nicht übernommen und nicht an neue Aufgaben vererbt.
  Die Checkbox **„Notizblatt anbieten (Kästchenpapier zum Rechnen)“** speichert
  `scratchpad: true` in der Aufgabe und zeigt sie im Kinderbereich als
  Notizblatt-Knopf; die Option wird auch in Vorschau, Testmodus, HTML-Creator
  und Content-Paketen unterstützt. Aufgaben lassen sich anlegen, bearbeiten,
  duplizieren und einzeln löschen;
  die letzte Aufgabe löscht auch die JSON-Datei. **„Als Paket exportieren“**
  schreibt die Sammlung als `.fillpack.json` (Content-Paket v1) inkl.
  Prüfsumme – für Repo, GitHub-Release oder direkten Import. Der Asset-Picker
  macht Bilder aus `assets/ui`, `assets/mascot` und `data/picture_index.json`
  auswählbar.
  Beim Ausschalten werden die gespeicherten Sammlungen nicht gelöscht, aber
  nicht mehr geladen.
- **Reset:** Fortschritt löschen mit Bestätigungsdialog
  (`SaveManager.reset_progress()`): Münzen, Klassenstufe, Abschnitte,
  Fach-Statistiken, Highscores, Wiederholungs-Queue, Sticker und Wochenauftrag.
  Eigene Aufgaben-Sammlungen und der Generator-Schalter bleiben erhalten.

## 6. Audio- & Sprachsysteme

### TTSManager

- Vorlesen ausschließlich auf Klick (Fill-Button, „Vorlesen“, Antwort-Elemente);
  kein automatisches Vorlesen.
- Standard: Android/Windows/macOS System-TTS, Linux `spd-say`, Web Browser-Stimme.
- **Web-Release:** Piper-WASM mit Thorsten (de) und Cori (en) **fest eingebaut**
  (GPLv3+ wegen espeak-ng; `LICENSES/GPL-3.0.txt`, `SOURCE-OFFER.md`).
- **Linux:** Piper optional aus `user://piper` / `assets/tts/piper`
  (`tools/fetch_piper.sh`); auto-aktiv, wenn vorhanden.
- **Android/F-Droid:** System-TTS; kein Piper/GPL in der APK.
- Fallback ohne Stimme: Hinweis + Texthervorhebung + SFX statt Absturz.
- API: `speak(text, language)`, `stop()`, `is_speaking()`; Signale
  `speak_started`, `speak_finished`, `speak_unavailable`.
- TTS kann in den Einstellungen deaktiviert werden (`settings.tts_enabled`);
  Lautstärke über `TTSManager.set_volume()` / `settings.tts_volume`.
- Neuronale Stimme aktiviert sich beim ersten Start automatisch (Web und Linux mit Paket, `settings.neural_voice_initialized`); der Schalter bleibt im Elternbereich. Android nutzt System-TTS.

### SFXManager

- Prozedurale Retro-Sounds ohne Binärdateien: `click`, `pop`, `success`,
  `error`, `coin`, `jump`, `point`, `hit`.
- Minigame-Erweiterungen (prozedural): `spring`, `break`, `fall`, `catch`,
  `gameover`; werden von den drei Mini-Games nicht mehr direkt verwendet.
- **Mini-Game-Sounds:** 21 eigene, mit Ardour exportierte OGG-Effekte unter
  `assets/audio/minigames/mg_*.ogg` (`mg_countdown`, `mg_go`, `mg_flap`,
  `mg_pipe`, `mg_lemon`, `mg_jump`, `mg_spring`, `mg_break`, `mg_fall`,
  `mg_star`, `mg_perfect`, `mg_milestone`, `mg_catch_lemon`, `mg_catch_star`,
  `mg_coin`, `mg_golden`, `mg_time`, `mg_hit`, `mg_error`, `mg_fever`,
  `mg_fanfare`).
  `SFXManager` sucht zuerst in `res://assets/audio/minigames/` und erst
  danach unter `res://assets/audio/`; die allgemeinen Built-in-Töne für
  Lektionen/UI bleiben unverändert. Details:
  `assets/audio/minigames/README.md`.
- Eigene Dateien unter `res://assets/audio/<name>.ogg` bzw. `.wav` überschreiben
  den Built-in-Sound; Lautstärke über `SFXManager.set_volume()` in
  `settings.sfx_volume` oder den Eltern-Regler.
- **Tierstimmen und Geräusche:** `assets/audio/animals/<id>.ogg` (17
  Tierstimmen) und `assets/audio/sounds/<id>.ogg` (18 Geräusche, u. a. Auto,
  Feuerwehr, Traktor, Flugzeug, Gewitter, Regen, Handy, Uhr), Manifest
  `data/animal_sounds.json`, Aufruf `SFXManager.play_animal("hund")` bzw.
  `("auto")`; `has_animal(id)` prüft, ob eine Datei vorhanden ist. Herkunft
  und Lizenzen: `LICENSES/ANIMAL-SOUNDS.md` und `LICENSES/SOUNDS.md`. Fisch,
  Schnecke und Maus haben bewusst keinen Ton (keine für Menschen hörbare
  Lautäußerung bzw. nur Ultraschall).
- **Geräusche in Aufgaben:** `type: "audio"` plus `animal: "<id>"`; der
  Button heißt bei Tieren „Tierstimme anhören“, sonst „Geräusch anhören“,
  und spielt die Aufnahme statt TTS. Der Autoload `AnimalSounds` liefert
  Liste, Labels, Kategorien, Bildpfade und Choice-Objekte. In den Lektionen
  `de_k0_s01`, `en_k1_s01`, `su_k0_s03` und `su_k1_s02` sind Tierstimmen-
  Aufgaben enthalten; der Aufgaben-Generator (Elternbereich), der Paket-
  Editor und der Web-Creator bieten den Typ „Geräusch (Hören → Bild)“ mit
  nach Kategorien gruppierter Auswahl an.

### MusicManager

- **Lern-Loop „Fill's Lernzeit“:** `assets/audio/music/fill_study_loop.ogg`,
  72 s, 80 BPM, C-Dur, nahtlos loopbar. Eigene synthetische Produktion ohne
  Samples (Rhodes, Bass, Marimba, Fläche, leise Drums, Vinyl-Textur).
- **Mini-Game-Loops:** `minigame_flight_loop.ogg` (32,0 s, 120 BPM, D-Dur),
  `minigame_jump_loop.ogg` (45,7 s, 126 BPM, G-Dur) und
  `minigame_catcher_loop.ogg` (42,9 s, 112 BPM, F-Dur), jeweils nahtlos
  loopbar, −16,0 LUFS und True Peak ≤ −1 dBFS. Eigene synthetische Stems,
  in Ardour 9 gemischt und exportiert (`~/FillAudioArdour`); die Spiele
  wechseln über `MusicManager.play_track("flight"|"jump"|"catcher")` und
  kehren im `_exit_tree` zu `"study"` zurück.
- Startet als Autoload `MusicManager` mit 2,5 s Fade-in; läuft über
  Szenenwechsel hinweg weiter.
- Lautstärke über `MusicManager.set_volume()` / `settings.music_volume`,
  Eltern-Regler **Ton → Musik**. Die App mischt die Musik etwa 9 dB leiser
  als die Effekt-Spur; der Regler gilt für alle Loops.
- Reproduktion: `tools/generate_study_music.py` (Lern-Loop, MIDI unter
  `music_source/fill_study_loop.mid`) und `tools/generate_minigame_audio.py`
  (Mini-Game-Musik und `mg_*`-Sounds); Details:
  `assets/audio/music/README.md` und `assets/audio/minigames/README.md`.
  Lizenz: MIT, Copyright (c) 2026 Fill contributors; Lizenztext
  `LICENSES/MUSIC.md` und `assets/audio/music/LICENSE`.
- Test: `tools/check_audio.gd` prüft Dateien, Loop-Flags, Längen,
  Mini-Game-Sounds, Track-Wechsel und Regler.

## 7. Minigame-Hub

- `res://src/core_ui/MinigameHub.tscn` als Overlay aus dem Hauptmenü.
- Drei Karten: Fill Flight, Lemon Jump, Fill Catcher – je mit textlosem
  Recraft-Spiel-Cover (600×338, 16:9, abgerundet und mit Schatten),
  Beschreibung, Bestwert und „Öffnen“-Button.
- Vorlesen-Button im Header liest die Auswahl und die drei Spielbeschreibungen.
- Zeigt den aktuellen Münzstand; ohne Münze sind die Startbuttons deaktiviert
  und ein Hinweis erscheint.
- Bei deaktivierten Mini-Games: Banner „Von Eltern gesperrt“ und gesperrte
  Buttons.
- Die Spiele buchen die Münze erst beim eigenen Start ab; darum heißt der
  Hub-Button „Öffnen“.
- Start über `MinigameCabinet`: Auf Desktop/large screens läuft das Spiel in
  einem 1280×720-SubViewport im Retro-TV-Gehäuse; auf Mobil/kleinen Fenstern
  bildschirmfüllend. Ein Button-Klick-Test prüft die Eingabe-Weitergabe.
- Eigene, vollflächige Hub-Szene (`MinigameHubScreen`) und Rückweg aus den
  Spielen direkt in die Auswahl.

## 8. Speicherung & Navigation

- Speichern/Laden atomar über `SaveManager` (`save_data.json`, `.tmp`, `.bak`),
  inklusive Merge neuer Felder und Debounce-Autosave.
- Speicherfelder: Münzen, Klassenstufe, Abschnitte, Eltern-Einstellungen,
  Fach-Analytics, Highscores, Audio-/TTS-Einstellungen.
- Navigation: `MainMenu → Fach → GradeSelector → Runner → Ergebnis`, inaktive
  Fächer → ComingSoon, Spiel-Icon → MinigameHub → Mini-Game → Mini-Spiele-Hub
  → MainMenu, Eltern-Icon → PIN → Dashboard → Analytics. Der Android-System-
  Zurück-Button schließt Overlays, pausiert Spiele oder führt aus dem Spiel
  in den Mini-Spiele-Hub.

## 9. Neue Dateien (Überblick)

```text
src/subjects/fill_code/CodeRunner.gd/.tscn
src/subjects/fill_code/CodeLessonLoader.gd
src/subjects/fill_english/EnglishRunner.gd/.tscn
src/minigames/lemon_jump/LemonJump.gd/.tscn
src/minigames/lemon_jump/JumpPlatform.gd
src/minigames/fill_catcher/FillCatcher.gd/.tscn
src/minigames/fill_catcher/FallingItem.gd
src/core_ui/MinigameHub.gd/.tscn
src/core_ui/MinigameHubScreen.gd/.tscn
src/core_ui/HubDecor.gd
src/minigames/shared/game_kit.gd
src/minigames/shared/game_sun.gd
src/minigames/shared/game_touch_art.gd
src/minigames/shared/game_icon.gd
src/minigames/shared/medal_art.gd
src/minigames/shared/heart_art.gd
src/minigames/shared/flight_decor.gd
src/minigames/shared/garden_decor.gd
src/minigames/shared/catcher_decor.gd
assets/ui/minigames/fill_flight.png
assets/ui/minigames/lemon_jump.png
assets/ui/minigames/fill_catcher.png
src/parent_zone/TaskGenerator.gd/.tscn
src/parent_zone/AssetPicker.gd/.tscn
src/autoload/TaskLibrary.gd
data/lessons/code_k1.json … code_k4.json
data/lessons/english_k2.json, english_k3.json, english_k4.json
```

## 10. Abgleich vor neuen Ideen

1. Ist das Thema schon in FillMath (Grundrechenarten, Geometrie, Uhrzeit, Geld,
   Einmaleins, Vorschul-Bilder/Mengen) enthalten?
2. Gibt es bereits einen Lektions-Typ, der die Eingabe abdeckt (Numpad,
   Tastatur, Choice, Drag, Audio, Code)?
3. Existiert die Belohnung/Statistik schon über CoinManager, SaveManager oder
   AnalyticsManager?
4. Gibt es das Mini-Game oder einen ähnlichen Spielmechanismus bereits?
5. Würde die Idee einen neuen Autoload, ein neues Save-Feld oder einen neuen
   Lesson-Typ erfordern? Dann zuerst ARCHITECTURE.md und diese Datei ergänzen.
