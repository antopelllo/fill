# Wimmelwelt – Qualitätsrezept und Learnings

**Stand:** 16.12.2026  
**Zweck:** Festhalten, warum die Hafen-Szene deutlich besser gelungen ist als
die verworfenen Entwürfe Garten und Bauernhof (inzwischen entfernt), und wie
die vier geplanten Szenen produziert wurden.

**Status:** Alle 5 geplanten Szenen sind eingebaut: „Am Hafen“ (14.12.2026)
sowie „Wald und Wiese“, „Unsere Stadt“, „Wasser, Energie und Klima“ und
„Medienwerkstatt“ (16.12.2026, zusammen 160 Credits, noch 69 Credits übrig).
Garten und Bauernhof wurden auf Wunsch entfernt.

## 1. Vergleich (historisch)

| Merkmal | Garten / Bauernhof (entfernt) | Hafen (im Katalog) |
|---|---|---|
| Modell | `recraftv4_1_pro_raster` | `image_edit` mit `nano_banana_pro_4k` |
| Referenz | kein Wimmelbild; nur Custom-Style aus 3 Fill-Assets | starkes Wimmelbild als Dichte-/Stil-Referenz |
| Auflösung | 2688 × 1536 | 5504 × 3072 |
| Credits | je 10 (2 Entwürfe verworfen: 4) | 40 |
| Dichte | viele Details, aber noch einzelne freie Flächen und weniger Figuren | extrem dicht, viele parallele Mikro-Geschichten |
| Figuren/Anatomie | einfache, kleinere Figuren | mehr Figuren, sauberere Hände/Körper, bessere Perspektive |
| Ergebnis | schöne Kinderbuch-Szenen, aber „Wimmelbild-light“ | echtes Wimmelbild-Panorama |

## 2. Warum der Hafen so viel besser ist

1. **Das Modell:** `nano_banana_pro_4k` arbeitet bei dichten Szenen deutlich
   stärker als `recraftv4_1_pro_raster` – mehr Figuren, mehr konsistente
   Details, bessere Anatomie und ein echtes 4K-Ergebnis.
2. **Die Referenz:** Das angehängte Wimmelbild hat dem Modell direkt gezeigt,
   was „dicht“ bedeutet: vollflächig, viele gleichzeitige Handlungen, keine
   leere Bildmitte. Der selbst gebaute Recraft-Style für Garten/Bauernhof war
   dagegen aus ruhigen Fill-Szenen gebaut und hat genau diese ruhige,
   aufgeräumte Komposition verstärkt.
3. **Der Prompt:** Der Hafen-Prompt beschrieb nicht nur Objekte, sondern
   explizit Dutzende gleichzeitige Mini-Geschichten, einen erhöhten
   Blickwinkel, „edge to edge“, „no single main subject“ und anatomische
   Regeln (zwei Arme, zwei Beine, fünf Finger/Zehen, vier Beine bei
   Vierbeinern, zwei Flügel/Beine bei Vögeln).
4. **Die Auflösung:** 5504 × 3072 liefert beim Heranzoomen und für die
   Ziel-Ausschnitte viel mehr Details als 2688 × 1536.
5. **Die Zielobjekte:** Große, klar erkennbare Dinge (Leuchtturm, Kran,
   Boote, Zug, Tiere) mit eindeutigen Silhouetten statt kleiner, ambiger
   Details.

## 3. Verbindliches Rezept für die nächsten 4 Szenen

**Nicht** wieder den alten Custom-Style aus Fill-Landschaftsbildern verwenden.
Stattdessen:

1. **Referenz mitgeben:** Die Hafen-Szene
   (`docs/candidates/wimmel_hafen_4k.webp`) als Dichte-, Stil- und
   Qualitätsreferenz hochladen. Optional zusätzlich das ursprüngliche
   Nutzer-Wimmelbild, falls noch vorhanden. Die Referenz nur für Stil/Dichte
   nutzen, nicht 1:1 kopieren.
2. **Modell:** `recraft.image_edit` mit `nano_banana_pro_4k`, `image_size:
   "16:9"`, `n=1`, 4K. Kein `recraftv4_1_pro_raster` für Wimmelbilder.
3. **Prompt-Aufbau:**
   - „Use the attached image ONLY as a reference for dense classic
     Wimmelbild composition, watercolor storybook style, line quality and
     abundance of parallel micro-stories.“
   - „Create a completely NEW scene: [Thema].“
   - „Filling the whole 16:9 frame edge to edge, no empty areas, no single
     main subject, slightly elevated wide viewpoint.“
   - 15–25 konkrete Mikro-Geschichten und Requisiten aufzählen.
   - 8–14 klare Zielobjekte mit Farbe/Position nennen.
   - Anatomie-Regeln wiederholen: „exactly one head, two arms, two legs,
     five fingers, five toes; quadrupeds four legs; birds two legs and two
     wings; no extra, missing or merged limbs; no floating characters“.
   - „No text, no letters, no numbers, no logos, no signs with writing, no
     flags, no watermark, no border.“
4. **Ziele auswählen:** Nur Objekte nehmen, die im fertigen Bild eindeutig
   und vollständig sichtbar sind. Keine winzigen Tiere, keine mehrdeutigen
   Gruppen ohne gemeinsamen Hotspot. Bei mehreren gleichen Tieren entweder
   Plural-Ziel mit Gruppen-Hotspot oder ein anderes Objekt wählen.
5. **QA nach jeder Generierung:**
   - Gesamtbild in 4–6 hochauflösenden Ausschnitten prüfen.
   - Jedes Zielobjekt als eigenen Crop prüfen: Ist es wirklich das, was der
     Name sagt? Ist es vollständig im Hotspot?
   - Anatomie prüfen: Hände, Füße, Flügel, Beine, Gesichter, schwebende
     Figuren.
   - Auf Text, Schilder, Flaggen, Logos prüfen.
   - Wenn ein Objekt nicht existiert: Ziel entfernen oder ersetzen, nicht
     den Hotspot auf ein falsches Objekt legen.
6. **Aufbereitung:**
   - 4K-Quelle unter `docs/candidates/<name>_4k.webp` archivieren.
   - Laufzeitfassung auf 2560 px lange Kante verkleinern
     (`assets/wimmel/scenes/<name>.webp`), Thumbnail 512 px.
   - JSON mit `answer: "wimmel"`, Missionen, Fakten und normalisierten
     Hotspots anlegen.
   - In `data/wimmel/catalog.json` eintragen.
   - `python3 tools/validate_wimmel.py` und `tools/run_checks.sh` laufen
     lassen.

## 4. Budget und Ergebnis (Stand 16.12.2026)

- Pro 4K-Szene: **40 Credits**.
- 4 neue Szenen: **160 Credits** (4 × 40, keine Modell-Wiederholung nötig).
- Kontostand vorher 229, danach **69 Credits übrig**.
- Die früheren 24 Credits für verworfene Entwürfe (Garten/Bauernhof) sind
  separat in der Historie dokumentiert.

### Learnings aus den vier neuen Szenen

- Das Rezept funktioniert erneut: alle vier Prompts lieferten dichte,
  randvolle Szenen mit stimmiger Anatomie in den Stichproben.
- Trotz „no text/signs“ ergänzte das Modell in der Stadt Schriftzüge an
  Bäckerei, Bus und Feuerwehr, in der Klima-Szene eine Busanzeige und in
  Medien eine Buchzeile. Diese Stellen wurden lokal sauber retuschiert
  (Details: `docs/candidates/README.md`). Für künftige Prompts noch stärker
  betonen: Schilder nur als reine Bildsymbole, Anzeigen leer, Fahrzeuge
  ohne Beschriftung.
- Bei mehrfach vorkommenden Tieren/Dingen (Füchse, Eichhörnchen, Frösche,
  mehrere Mäuse; mehrere Tablets/Kameras/Kopfhörer) keine mehrdeutigen
  Einzelziele wählen, sondern eindeutige Rollen/Objekte (z. B. „Buntspecht“,
  „Maltablet“, „Filmkamera“, „Kopfhörer am Haken“) oder ein nahes Paar als
  Pluralziel („die Rehe“).
- Hotspots vor dem Einbau auf Überschneidungen prüfen. In der Klima-Szene
  wurde die Wetterstation deshalb nicht als Ziel aufgenommen, weil sie
  räumlich vor dem Elektrobus liegt.

## 5. Umgesetzte Themen (alle 5 Szenen)

1. **Am Hafen** (Klasse 2, 14.12.2026): Schiffe, Tiere, Hafenarbeit,
   Freizeit, kleine Dinge.
2. **Wald und Wiese** (Klasse 2, 16.12.2026): Tiere, Pflanzen, Bach,
   Förster, Picknick, Insekten.
3. **Unsere Stadt** (Klasse 3, 16.12.2026): Verkehr, Berufe, Rathaus,
   Bücherei, Markt, Baustelle, Feuerwehr, Arztpraxis.
4. **Wasser, Energie und Klima** (Klasse 4, 16.12.2026): Windräder,
   Solaranlage, Wasserrad, Wasser sparen, Mülltrennung, Lastenfahrrad,
   Elektrobus, Naturschutz.
5. **Medienwerkstatt** (Klasse 3, 16.12.2026): Film, Radio, Bücher, Presse,
   Plakat, Fernseher, Laptop, Router, Schloss, Kopfhörer. Die Alternative
   Europa-Marktplatz bleibt eine Idee für eine spätere Szene.

## 6. Merksatz

> **Wimmelbilder entstehen mit `nano_banana_pro_4k` + echter
> Wimmelbild-Referenz + explizitem Dichte- und Anatomie-Prompt. Nicht mit
> einem Custom-Style aus ruhigen Landschaftsbildern.**
