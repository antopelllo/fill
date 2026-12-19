# Wimmelwelt – 4K-Quellen und QA

Alle fünf eingebauten Wimmel-Szenen wurden mit **Recraft `image_edit`** und
dem Modell **`nano_banana_pro_4k`** erzeugt (16:9, 4K-Quelle je 5504×3072,
40 Credits pro Szene). Die 4K-Dateien in diesem Ordner sind die Quellen und
liegen nur zur Dokumentation im Repo (`docs/` ist per `.gdignore` vom Build
ausgeschlossen). Im Spiel laufen die auf 2560×1429 verkleinerten WebP-Dateien
unter `assets/wimmel/scenes/`. Lizenz: Fill Art License 1.0
(`LICENSES/ART-ASSETS.md`, `ASSET_PROVENANCE.md`).

Die **Hafen-Szene** diente bei den vier neuen Szenen (16.12.2026) als
Referenz für Dichte, Bildaufbau und Wasserfarben-Stil. Die frühere
Nutzer-Vorlage (Gemini-Bild) war nur Referenz für die Hafen-Szene selbst und
liegt nicht im Repo.

## Übersicht

| Szene | ID | Klasse | 4K-Quelle | Laufzeit | Ziele / Aufträge | Credits |
|---|---|---|---|---|---|---|
| Am Hafen | `hafen` | 2 | `wimmel_hafen_4k.webp` | 2560×1429 | 20 / 6 (plus Bäckerei als Nicht-Ziel) | 40 |
| Wald und Wiese | `wald` | 2 | `wimmel_wald_4k.webp` | 2560×1429 | 15 / 4 | 40 |
| Unsere Stadt | `stadt` | 3 | `wimmel_stadt_4k.webp` | 2560×1429 | 13 / 4 | 40 |
| Wasser, Energie und Klima | `klima` | 4 | `wimmel_klima_4k.webp` | 2560×1429 | 13 / 5 | 40 |
| Medienwerkstatt | `medien` | 3 | `wimmel_medien_4k.webp` | 2560×1429 | 16 / 4 | 40 |

Die Auftragszahl enthält seit 17.12.2026 je Szene einen zusätzlichen Auftrag
**Hörsuche** (`mode: "listen"`) mit fünf Suchgeräuschen; die Suchziele sind
dieselben Bildobjekte wie oben. Herkunft und Lizenzen der Töne stehen in
`LICENSES/WIMMEL_SOUNDS.md`.

**Credits:** 5 × 40 = 200 für die fünf integrierten Szenen (davon 40 für den
Hafen am 14.12.2026, 4 × 40 = 160 am 16.12.2026). Stand 16.12.2026:
**69 Credits übrig**. Die vier neuen Szenen brauchten keine
Modell-Wiederholung.

## Am Hafen (Klasse 2, 14.12.2026)

- **Datei:** `wimmel_hafen_4k.webp` (5504×3072), Laufzeit
  `assets/wimmel/scenes/hafen.webp`, Schema `data/wimmel/scenes/hafen.json`.
- **Prompt (gekürzt):** Neues, dichtes Wimmelbild-Panorama: geschäftiger
  Hafen am Meer mit Leuchtturm, Fischerbooten, Fähre, Marktständen, Bäckerei,
  Buchladen, Hafenkran, kleinem Zug, Spielplatz, Museum, Tieren und Kindern.
  Anatomie-Vorgaben: ein Kopf, zwei Arme, zwei Beine, fünf Finger/Zehen bei
  Menschen und anthropomorphen Tieren; vier Beine bei Vierbeinern, zwei
  Beine/zwei Flügel bei Vögeln; keine zusätzlichen oder verschmolzenen
  Gliedmaßen, keine schwebenden Figuren. Keine Schrift, keine Logos, kein
  Wasserzeichen.
- **Ziele:** Leuchtturm, Fischerboote, Segelboote, Hafenkran, Fähre,
  Seehund, Möwen, Hafenhund, Ente, Dampflokomotive, Rutsche, Schaukel,
  Eiswagen, Museum sowie Ball, Buch, Schubkarre, Eimer, Handwagen, Wippe
  (Auftrag „Genau hinschauen“). Die Bäckerei ist markiertes Nicht-Ziel mit
  freundlichem Hinweis.
- **QA:** Anatomie in vier hochauflösenden Ausschnitten geprüft (Markt,
  Spielplatz, Hafenarbeiter, Leuchtturm) ohne sichtbare zusätzliche oder
  fehlende Gliedmaßen. Das Modell ergänzte trotz Negativ-Prompt einzelne
  englische Schilder (`BAKERY`, `BOOKSHOP`, `MARITIME MUSEUM`, `ICE-CREAM`)
  und kleine Unions-Jack-Flaggen; sie sind keine Suchziele und blieben im
  Bild.

## Wald und Wiese (Klasse 2, 16.12.2026)

- **Datei:** `wimmel_wald_4k.webp` (5504×3072), Laufzeit
  `assets/wimmel/scenes/wald.webp`, Schema `data/wimmel/scenes/wald.json`.
- **Prompt (gekürzt):** Dichter sonniger Wald mit großer alter Eiche,
  Bachlauf mit Holzbrücke, moosigem Baumstamm, Farnen, Blumenwiese und
  Pilzen; viele parallele Mini-Geschichten (Fuchs mit Trauben, Specht am
  Stamm, Rehe mit Kitz am Bach, Igel, Biber am Damm, Ameisenhaufen, Förster
  mit Lupe, Picknickfamilie, Brücke mit fischenden Mäusen). Anatomie- und
  Keine-Schrift-Regeln wie oben.
- **Ziele:** Buntspecht, Eule, Rehe, Igel, Biber, Schmetterling, Libelle,
  Ameisenhaufen, morscher Baumstamm, Farn, Baumkrone, Brücke, Bach, Förster,
  Picknickkorb.
- **Zielauswahl:** Mehrfach vorkommende Motive (Füchse, Eichhörnchen, Frösche,
  Mäuse, Pilze) wurden bewusst nicht als Einzelziel genommen, um
  Verwechslungen zu vermeiden. Die Rehe sind als Paar (erwachsenes Tier mit
  Kitz) ein gemeinsames Ziel.
- **QA:** 4K in vier Quadranten und Detailausschnitten geprüft; keine
  sichtbaren zusätzlichen oder fehlenden Gliedmaßen, keine schwebenden
  Figuren; keine Schrift, Logos oder Flaggen gefunden. Keine Retusche nötig.

## Unsere Stadt (Klasse 3, 16.12.2026)

- **Datei:** `wimmel_stadt_4k.webp` (5504×3072), Laufzeit
  `assets/wimmel/scenes/stadt.webp`, Schema `data/wimmel/scenes/stadt.json`.
- **Prompt (gekürzt):** Lebendige kleine Stadt mit Rathaus und Uhrturm,
  Bücherei mit offenem Buch, Schule, Bäckerei mit Brezel, Arztpraxis mit
  Herz-Stethoskop, Feuerwehr mit rotem Löschfahrzeug, Polizei am
  Zebrastreifen, Marktständen, Bus, Fahrradwegen, Baustelle mit Kran sowie
  vielen freundlichen Bewohnern und Alltagsgeschichten. Ausdrücklich keine
  Schrift, Zahlen, Logos, Flaggen oder Transparente; Schilder nur mit
  einfachen Bildern.
- **Ziele:** Rathaus, Bücherei, Bäckerei, Feuerwehr, Schule, Bus,
  Arztpraxis, Markt, Ampel, Zebrastreifen, Polizist am Zebrastreifen,
  blauer Fahrradhelm, Baustelle.
- **QA:** Anatomie in Übersicht und Detailausschnitten geprüft (Rollstuhl,
  Radfahrende, Feuerwehrleute, Kinder am Zebrastreifen, Markt, Baustelle);
  keine sichtbaren zusätzlichen oder fehlenden Gliedmaßen. Trotz
  Negativ-Prompt hatte das Modell Schrift ergänzt; lokal retuschiert wurden:
  Bäckerei-Schild (`BAKERY`), zwei Schaufenster-Beschriftungen, Busanzeige,
  Nummernschild vorn und Schriftzüge an der Feuerwehrfront. Uhr und Schilder
  zeigen nur Symbole/Striche. Der rote Helm am Zebrastreifen ist nicht das
  Ziel; gesucht wird der eindeutige blaue Fahrradhelm.

## Wasser, Energie und Klima (Klasse 4, 16.12.2026)

- **Datei:** `wimmel_klima_4k.webp` (5504×3072), Laufzeit
  `assets/wimmel/scenes/klima.webp`, Schema `data/wimmel/scenes/klima.json`.
- **Prompt (gekürzt):** Grüne Stadttal-Landschaft mit Fluss und Mühle samt
  großem Wasserrad, drei Windrädern, Solaranlage auf Wiese und Dächern,
  Gemeinschaftsgarten mit Gewächshaus, Regentonne, Insektenhotel und
  Gießkanne, Wasserhahn, Brunnen, großem Baum mit Bank, vier farbigen
  Mülltonnen mit Bildsymbolen, Elektrobus, Lastenfahrrad, Wetterstation und
  kleinen Geschichten rund um Wasser, Energie und Klima. Keine Schrift,
  Zahlen, Logos oder Flaggen.
- **Ziele:** Windräder, Solaranlage, Wasserrad, Regentonne, Gewächshaus,
  Insektenhotel, bunte Gießkanne, Wasserhahn, Brunnen, großer Baum,
  Mülltrennung, Lastenfahrrad, Elektrobus.
- **QA:** Anatomie in Garten-, Straßen-, Bus- und Brunnenausschnitten geprüft;
  keine sichtbaren zusätzlichen oder fehlenden Gliedmaßen, keine schwebenden
  Figuren. Die Mülltonnen tragen nur Bildsymbole, keine Zahlen. Lokal
  retuschiert wurde die Anzeige der Busscheibe. Die Wetterstation ist als
  Szenedetail sichtbar, aber kein Suchziel (Hotspot-Überschneidung mit dem
  Bus vermieden).

## Medienwerkstatt (Klasse 3, 16.12.2026)

- **Datei:** `wimmel_medien_4k.webp` (5504×3072), Laufzeit
  `assets/wimmel/scenes/medien.webp`, Schema `data/wimmel/scenes/medien.json`.
- **Prompt (gekürzt):** Offene, sonnige Medienwerkstatt im grünen Schulhof
  mit Film- und Fotoecke (Kamera auf Stativ, Filmklappe, Scheinwerfer),
  Podcast-/Radio-Booth mit Fuchs und Bär, Puppentheater, Bücherecke,
  Maltablet und Laptop, Drucktisch mit bilderreichen Zeitungen und
  Handpresse, Plakat, Fernseher, Schrank mit Vorhängeschloss, Router und
  Kopfhörern. Alle Bücher, Zeitungen, Plakate, Klappen und Bildschirme
  sollten nur Bilder oder leere Flächen zeigen – keine Schrift.
- **Ziele:** Filmkamera, Filmklappe, Puppentheater, Studiomikrofon, Radio,
  Bücherregal, Bilderbuch, Maltablet, Laptop, aufgeschlagene Zeitung,
  Druckerpresse, Plakat, Fernseher, Vorhängeschloss, Router, Kopfhörer.
- **QA:** Anatomie in Übersicht und Detailausschnitten geprüft (Kamera-Kind,
  Radiobooth, Rollstuhl am Maltisch, Drucktisch, Schrank); keine sichtbaren
  zusätzlichen oder fehlenden Gliedmaßen, keine schwebenden Figuren. Lokal
  retuschiert wurden eine Buchstabenzeile im Bilderbuch und eine kleine
  Zeichenansammlung im Teal-Kasten der Zeitung. Die übrigen Bücher,
  Zeitungen, Bildschirme und Geräte zeigen nur Bilder, Formen oder leere
  Tasten. Mehrere Tablets/Kameras/Kopfhörer wurden durch eindeutige
  Zielnamen unterschieden (z. B. „Maltablet“ am Zeichentisch, „Filmkamera“
  auf dem Stativ, „Kopfhörer“ am Haken).
