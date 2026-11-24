# Plan: Sachunterricht & Medienkompetenz als neue Lernfelder

Stand: 22.11.2026 · Zielgruppe: Vorschule bis Klasse 4 (K0–K4) · offline, werbefrei, FOSS

## 1. Kurzfazit

Zwei neue Fächer ergänzen die bestehende Struktur sinnvoll:

1. **Sachunterricht** – das größte Curriculum-Loch der Grundschule: Natur, Technik, Körper, Umwelt, Raum, Zeit und Gesellschaft.
2. **Medienkompetenz** – Querschnittsthema mit hoher Elternrelevanz; klar getrennt von FillCode (Programmieren) und Mediennutzung.

Beide Fächer können die vorhandenen Task-Typen stark wiederverwenden. Neu gebraucht werden vor allem:
**geleitete Experimente** (Predict → Beobachten → Erklären), **Szenario-Dialoge** und **Quellen-/Werbungschecks**.

> **Umsetzungsstand 22.11.2026:** 54 Abschnitte / **540 Aufgaben**
> (Sachunterricht 280, Medienkompetenz 260). Die unten genannten 648 Aufgaben
> waren der ursprüngliche Planumfang; nach UX-Cleanup bleiben 10 Aufgaben pro
> Abschnitt mit Lernkarten-Quiz und seitlichem Wissen-Popup.

---

## 2. Evidenzbasis (2024–2026)

### Sachunterricht / frühkindliche Naturbildung

- **Sasse & Leuchter (Science Education, 2025; online 2024):** Guided Inquiry mit Scaffolding fördert Inquiry-Skills; reine Entdeckung ist schwächer. Empfehlung: Synthese aus Inquiry und direkter Instruktion, adaptive Impulse. DOI 10.1002/sce.21921.
- **Bächtold, Cross & Munier (IJSE 2024):** Bei 2.250 Grundschulkindern zeigte besonders **Modellieren** positive Zusammenhänge mit Wissen und Inquiry-Skills. DOI 10.1080/09500693.2024.2303623.
- **Meta-Analyse Inquiry Learning (2025):** durchschnittlich ca. **+19,7 %** Lernoutcomes/Science Literacy; hohe Heterogenität. DOI 10.65118/exam.v1i2.14.
- **Frühkindliche Studien 2024–2025:** bereits 3-Jährige beteiligen sich an wissenschaftlichen Praktiken, wenn Lehrkräfte scaffolden (IJSE 2025); Experimente mit 4–6-Jährigen steigern Engagement, Begriffs- und Wortschatzlernen (Scientific Reports 2025); Guided Play + Intentionalität ist zentral (Research in Science Education 2025).
- **Konsequenz:** K0/K1 spielerisch-konkret, kurze Experimente, viel Sprache und Wiederholung; K2–K4 zunehmend Variablen, Modelle und Erklärungen.

### Medienkompetenz / Digital Literacy

- **Theurer, Jocham & Pohlmann-Rother (MedienPädagogik 2024):** DigComp 2.2; Grundschulkinder haben Teilkompetenzen, aber Lücken bei **Datenschutz/Sicherheit** und **Bewertung von Inhalten** (bes. Klasse 3–4). DOI 10.21240/mpaed/57/2024.04.30.X.
- **Li, Zhang & Xie (Information, Communication & Society 2025):** Meta-Analyse schulischer Digital-Literacy-Interventionen; kleiner bis moderater Effekt (SMD ≈ 0,16; Grundschule ≈ 0,34), **theoriegeleitete** Interventionen wirken besser. DOI 10.1080/1369118X.2025.2584142.
- **Shtulman et al. (Cognition 2025):** Kinder von 4–12 Jahren können echte/falsche Nachrichten teilweise unterscheiden; kognitive Reflexion und gezielte Instruktion helfen. DOI 10.1016/j.cognition.2025.106279.
- **Fake-Science-News-Intervention (JDET 2025):** 2-stündige Medienkompetenz-Einheit; 68 % Trefferquote bei der Bewertung wissenschaftlicher Posts. DOI 10.30935/jdet/15963.
- **Ofcom Children’s Media Literacy Report 2025:** Online-Sicherheitsthemen sind verbreitet, aber Werbeerkennung und Quellenprüfung bleiben Schwachpunkte; Bedarf an systematischer Förderung.
- **Prebunking/Debunking (MDPI Societies 2025):** Vorab-Immunisierung gegen Manipulationstechniken ist ein sinnvoller Baustein; keine Angstpädagogik. DOI 10.3390/soc15060155.
- **Konsequenz:** Medienkompetenz als **Szenario- und Reflexionsfach**: Werbung, Datenschutz, Quellen, Fake News, Netiquette, Bildschirmzeit, KI. Keine echten Konten, keine personenbezogenen Daten, keine externen URLs im Kindermodus.

### Übergreifende Lernprinzipien

- Guided Inquiry + direkte Instruktion + Scaffolding
- Spiralcurriculum, konkrete Beispiele, Dual Coding
- Spaced Retrieval/Interleaving (bestehende Review-Engine nutzen)
- Szenario-/Story-basiertes Lernen, Prebunking, Reflexion
- Sprache begleitet Handlung (TTS, kurze Sätze, Wiederholung)
- Keine Angst-, Defizit- oder Verbotspädagogik

---

## 3. Didaktische Leitlinien K0–K4

| Stufe | Leitidee | Aufgabencharakter |
|---|---|---|
| K0 | Entdecken, Staunen, Benennen | 1 Schritt, Bild/Story, guided play, kurze Experimente |
| K1 | Beobachten und ordnen | Sortieren, Vergleichen, einfache Vorhersagen |
| K2 | Fragen und prüfen | Predict-Observe-Explain, erste Quellen/Werbung |
| K3 | Zusammenhänge und Regeln | Mehrschritt-Szenarien, Quellencheck, Modelle |
| K4 | Bewerten und begründen | Fake News, Datenschutz, KI, ethische Reflexion |

---

## 4. Sachunterricht – K0 bis K4

Ursprünglich geplant: **28 Abschnitte × 12 Aufgaben = 336 Aufgaben**; umgesetzt: **28 × 10 = 280**.

| Klasse | Abschnitte | Themen | Typische Interaktionen |
|---|---|---|---|
| K0 | 4 | Sinne & Beobachten; Wetter & Jahreszeiten; Tiere & Pflanzen; Körper & Gesundheit | scene_tap, memory, sort_bins, story, choice |
| K1 | 6 | Wetter; Tiere & Lebensräume; Pflanzen; Körper & Sinne; Wasser & Luft; Müll & Umwelt | sort_bins, predict, experiment, story, spot_error |
| K2 | 6 | Lebensräume; Wetter messen; Magnete & Strom; Schwimmen & Sinken; Zähne & Gesundheit; Verkehr & Sicherheit | experiment, number_line (Thermometer), sort_bins, scene_tap, spot_error |
| K3 | 6 | Wasserkreislauf; Stromkreis; Kräfte & Bewegung; Karten & Orientierung; Berufe & Wirtschaft; Recycling & Klima | experiment, story, source_check, sort_bins, teach_fill |
| K4 | 6 | Körper & Ernährung; Ökosysteme; Experimente & Modelle; Deutschland & Europa; Zeit & Geschichte; Technik & Erfindungen | experiment, source_check, story, spot_error, teach_fill |

### Neue Spielformate für Sachunterricht

1. **Forscherelabor** (`experiment`): Vermuten → durchführen/beobachten → erklären; 3 Schritte, Scaffolds.
2. **Sortiermaschine** (`sort_bins`): Tiere/Pflanzen/Müll/Wetterphänomene; auch als Recycling-Spiel.
3. **Lebensraum-Szene** (`scene_tap`): „Finde den Igel“, „Wo lebt der Frosch?“.
4. **Wetterstation** (`number_line`): Temperatur schätzen, Thermometer ablesen.
5. **Experiment-Fehler** (`spot_error`): falscher Aufbau/Sicherheitsfehler.
6. **Wissensgeschichte** (`story`):dialogisches Lesen mit Warum-Fragen.

---

## 5. Medienkompetenz – K0 bis K4

Ursprünglich geplant: **26 Abschnitte × 12 Aufgaben = 312 Aufgaben**; umgesetzt: **26 × 10 = 260**.

| Klasse | Abschnitte | Themen | Typische Interaktionen |
|---|---|---|---|
| K0 | 4 | Medien erkennen (Buch, Radio, TV, Tablet); echt oder gezeichnet?; Gefühle & Medien; gemeinsame Regeln | scene_tap, sort_bins, story, choice |
| K1 | 5 | Medienarten; Werbung erkennen; Bildschirmzeit & Regeln; private Informationen; höflich online | sort_bins, spot_error, scenario, story |
| K2 | 5 | Werbung & In-App-Käufe; Passwörter & Geheimnisse; persönliche Daten; Fotos & Einverständnis; echt oder falsch? | scenario, source_check, sort_bins, spot_error |
| K3 | 6 | Quellen prüfen; Fake News; Netiquette/Cybermobbing; Urheberrecht & Bilder; Algorithmen/Empfehlungen; Sicherheit & Hilfe | source_check, scenario, story, spot_error, teach_fill |
| K4 | 6 | Datenschutz & Spuren; starke Passwörter/2FA; KI & Deepfakes; Werbung & Manipulation; Urheberrecht; Medienzeit & Wohlbefinden | scenario, source_check, password_builder, teach_fill, story |

### Neue Spielformate für Medienkompetenz

1. **Werbungs-Detektiv** (`spot_error`/`scene_tap`): Werbung, Sponsoring, In-App-Kauf in einem Mock-Feed finden.
2. **Quellen-Check** (`source_check`): Wer sagt das? Gibt es Beweise? Ist es Werbung? 3 Kriterien antippen.
3. **Szenario-Dialog** (`scenario`): kurze Alltagssituation, 2–3 Entscheidungen, Konsequenz + Reflexion.
4. **Passwort-Werkstatt** (`keyboard`/`password_builder`): lang, einzigartig, keine persönlichen Daten; keine echten Passwörter.
5. **Fake-News-Check** (`source_check`/`story`): Prebunking, Plausibilität, Quelle, Bildkontext.
6. **Medienzeit-Balance** (`choice`/`number_line`): Regeln, Pausen, Schlaf, gemeinsame Nutzung.

---

## 6. Technische Umsetzung

### Daten & Fächer

- Neue Fächer in `SubjectRegistry`: `fill_sachunterricht`, `fill_medienkompetenz`.
- Neue JSONs: `data/lessons/sachunterricht_k0..k4.json`, `medien_k0..k4.json`.
- Neue Runner-Szenen, die `LessonControllerBase` erben; Section-Fortschritt, Münzen, Review, Sticker, Elternanalyse automatisch.
- Icons/Farben: Natur (grün), Medien (blau/violett); neue Subject-Icons im bestehenden Stil.

### Task-Typen

Wiederverwenden: `choice`, `drag`, `order`, `match_pairs`, `memory`, `sort_bins`, `scene_tap`, `story`, `spot_error`, `teach_fill`, `number_line`, `balance`, `keyboard`, `trace`.

Neu (P0-Erweiterung):
- `experiment`: `predict_choices`, `observation` (Bild/Animation), `explain_choices`, `answer`.
- `scenario`: `steps[]` mit `prompt`, `choices`, `feedback`, `next`; Ampel/Reflexion am Ende.
- `source_check`: `claim`, `source`, `criteria[]` (Wer? Beweis? Werbung?), `answer`.
- `password_builder`: `rules[]`, `answer` (niemals echte Passwörter speichern).

Validator ergänzen: neue Typen, Szenario-Konsistenz, Quelle/Kriterium, keine URLs/Personendaten, Lesbarkeit.

### Assets

- Sachunterricht: viele vorhandene Bilder (Tiere, Wetter, Körper, Essen, Berufe, Räume); zusätzlich ~20–30 Illustrationen (Experimente, Lebensräume, Karten, Stromkreis).
- Medien: ~30–40 Icons/Mockups (Geräte, Werbe-Karten, Quelle/Glaubwürdigkeit, Passwort, KI, Bildschirmzeit).
- Stil: bestehende 96×96-Pixelart, Aseprite-Quellen; keine fremden Marken/Logos.
- TTS: Deutsch, kurze Sätze; Medien-Szenarien ohne externe Links.

### Eltern & Fortschritt

- Beide Fächer erscheinen automatisch in Analytics, Wochenreport, Sticker/Quest und Review.
- Zusätzliche Elternhinweise: „Medienkompetenz ersetzt keine Medienerziehung“; Co-Nutzung empfehlen.
- Keine Datenerhebung, keine Konten, keine echten Namen.

---

## 7. Punkteplan

### P0 – Didaktik & Prototyp (1–2 Wochen)
- [ ] Curriculummatrix finalisieren, externe Lehrkraft/Grundschuldidaktik einbinden.
- [ ] 2 Prototyp-Abschnitte: Sachunterricht (K1 Wetter) + Medien (K2 Werbung).
- [ ] Task-Typen `experiment`, `scenario`, `source_check` als Prototyp + Validator.
- [ ] Akzeptanz: Kinder verstehen Ablauf ohne Erklärung; Lesezeit passt.

### P1 – Task-Typen & Assets (2–3 Wochen)
- [ ] Neue Task-Typen in LessonShell/Validator/Review.
- [ ] Asset-Pipeline und erste 20 Bilder.
- [ ] SubjectRegistry/Runner/Elternanalyse für beide Fächer.
- [ ] Akzeptanz: Validator 0/0, Headless-Playthrough, keine personenbezogenen Daten.

### P2 – Sachunterricht K0–K2 (3–4 Wochen)
- [ ] 16 Abschnitte/192 Aufgaben, inkl. Forscherlabor und Wetterstation.
- [ ] Didaktik-Review, Sprachprüfung, Gerätetest.
- [ ] Akzeptanz: 0 Fehler, alle Aufgaben lösbar, Elternansicht korrekt.

### P3 – Sachunterricht K3–K4 (3–4 Wochen)
- [ ] 12 Abschnitte/144 Aufgaben: Strom, Kräfte, Karten, Geschichte, Technik.
- [ ] Modelle/Erklärungen, Source-Check für Sachquellen.
- [ ] Akzeptanz: Review/Sticker greifen, Lesbarkeit K3/K4 geprüft.

### P4 – Medienkompetenz K0–K2 (3–4 Wochen)
- [ ] 14 Abschnitte/168 Aufgaben: Medienarten, Werbung, Privatsphäre, Regeln.
- [ ] Szenario-Dialoge und Werbungs-Detektiv.
- [ ] Akzeptanz: keine echten Konten/URLs, kindgerechte Konsequenzen.

### P5 – Medienkompetenz K3–K4 (3–4 Wochen)
- [ ] 12 Abschnitte/144 Aufgaben: Fake News, Quellen, Netiquette, KI, Datenschutz.
- [ ] Quellen-Check/Prebunking, Hilfe-und-Melde-Szenarien.
- [ ] Akzeptanz: ethisch geprüft, keine Angstpädagogik, Datenschutz-Audit.

### P6 – Meta & Spiele (1–2 Wochen)
- [ ] Forscherlabor-Animation, Quellen-Check-UI, Passwort-Werkstatt.
- [ ] Sticker/Quests/Review für beide Fächer.
- [ ] Eltern-Wochenreport um Fächer erweitern.

### P7 – QA & Didaktik-Review (2 Wochen)
- [ ] Muttersprachliche/sprachliche Prüfung, Grundschul-Review.
- [ ] Kindertest (5–8 Kinder), Lesbarkeit, Bedienung, Abbruchquoten.
- [ ] Gerätematrix, Performance, Speicherstände, Offline-Test.

### P8 – Release (1 Woche)
- [ ] Content-Freeze, Validator/check_math/Headless, Lizenzen/Marken.
- [ ] Builds Web/Android/F-Droid erst auf Zuruf.
- [ ] Store-Texte/Screenshots, Datenschutzerklärung aktualisieren.

---

## 8. Qualitäts- und Datenschutz-Gates

- **Inhalt:** 100 % Aufgaben mit Lösung, 0 Validatorfehler, didaktische Freigabe.
- **Sprache:** kurze Sätze, K0/K1 max. ~8 Wörter, K4 max. ~16 Wörter; Fachbegriffe einführen.
- **Naturwissenschaft:** keine riskanten Experimente; Sicherheitshinweise; keine echten Chemikalien.
- **Medien:** keine echten Plattformen/Logos, keine Anmeldung, keine Links, keine personenbezogenen Daten; Hilfe-Szenarien statt Verboten.
- **Barrierefreiheit:** TTS, Kontrast, große Tap-Ziele, keine reinen Farbinformationen.
- **Review:** falsche Aufgaben landen in der bestehenden Spacing-Queue.

## 9. Offene Entscheidungen

1. K0 = Vorschule oder Klasse 1? (Vorschlag: Vorschule, wie bisher.)
2. Medienkompetenz als eigenes Fach oder Querschnitt in Deutsch/Sachunterricht? (Vorschlag: eigenes Fach mit Querverweisen.)
3. Zwei neue Task-Typen reichen (`experiment`, `scenario` + `source_check`), oder mehr? (Vorschlag: drei.)
4. Asset-Produktion extern oder im Projektstil? (Vorschlag: bestehender Pixelart-Stil, Aseprite.)
5. Externe didaktische Begleitung ja/nein? (Empfehlung: ja, vor P2.)
