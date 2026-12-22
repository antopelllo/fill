# Asset-Produktionsplan – Wasserfarben-Storybook

**Stand:** 06.12.2026
**Ziel:** Aus den Orientierungs-Screenshots ein konsistentes, spielbares
Wasserfarben-Storybook machen – ohne die vorhandenen 2.142 Aufgaben oder die
Limonadenstand-Illustration neu zu bauen.

## 0. Ist-Stand (06.12.2026)

**Vorhanden / integriert**
- Aquarell-Limonadenstand (`assets/ui/home/limonadenstand.png`)
- **Aktive Hauptmenü-Bühne:** `assets/ui/home/home_bg_garden_mainmenu_baked.webp`
  (2752×1536) – das vom Nutzer ausgewählte Wasserfarben-Bild mit sechs leeren
  Schildern, darauf komponiert Stand, Fill links daneben und das leere
  Weiter-Schild; Vorschau: `docs/home_watercolor_preview.jpg`
- Ausgewähltes Quellbild `home_bg_garden_mainmenu.webp` (2752×1536, sechs
  leere Schilder, ohne Stand/Fill/CTA); die vorherige Baked Stage ist
  Altbestand
- **Text, Icons und Fortschritt in Code:** `HomeSignOverlay` legt über die
  gebackenen leeren Schildflächen die dunkle Tinte, das Fächer-Icon auf einem
  Wasserfarben-Kreis (`world/brush_dab.png`) und die unsichtbare Klickfläche.
  Die Fortschrittsbalken sind vorerst visuell deaktiviert
  (`SHOW_SIGN_PROGRESS=false`); die Daten bleiben im Tooltip und in der
  Accessibility-Ausgabe.
- **Sieben Schilder exakt:** Mathe am runden Kranz links, Deutsch hängend über
  der Baumtür, Sachunterricht am Stumpf-Schild unten links, Code am kleineren
  oberen Wandbrett, Englisch am größeren unteren Wandbrett, Medien am
  Blumenschild unten rechts, plus das leere Weiter-Schild unten mittig
- Stand und Fill sind in der Baked Stage statisch; Fill hat eine unsichtbare
  Klickfläche für die Vorlese-Funktion. Die HUD-Leiste bleibt dynamisch.
- **Fill-Posen** unter `assets/mascot/` (256 px) und `assets/mascot/hd/`
  (512 px): `fill_cheer`, `fill_idle` und `fill_back` sind seit 22.12.2026
  handgezeichnet (MIT); die übrigen Wasserfarben-Posen (wave, thinking, sad,
  sign, point) bleiben vorerst Recraft/FAL. Für das Hauptmenü ist die
  Standard-Pose separat als `assets/ui/home/fill_standard_drawn.png` eng
  zugeschnitten. Ersetzt die früheren Pixelart-Posen in allen Screens und
  Mini-Spielen.
- **Führerschein-Reise:** ruhige Wasserfarben-Reise mit breitem, warm gelbem
  gemaltem Weg (weiße Striche, Papier-Schatten, Code mit Teal-Kontur),
  Modul-Knoten, Prüfungs-Flagge und grau/buntem Zertifikat-Emblem. Neue
  Pflanzen-Bühnen `bg_journey_*.webp` (nur Pflanzen in den Ecken, Weg per
  Recraft `image_edit` gemalt; Knotenkurve mit
  `extract_fuehrerschein_paths.py`), Embleme, Knotenbasen, Blattwerk, Flagge
  und Zertifikatspapiere. Kein Zahnrad, keine Titelzeile, kein Scheme-Tab und
  kein Modul-starten-Button; Klassenwechsel K0–K4 bleibt.
- Klick-Affordance: Die sechs Schriften pulsieren im Uhrzeigersinn
  (Deutsch → Code → Englisch → Medien → Sachunterricht → Mathe) nacheinander
  um 20 %, pausieren bei Interaktion und respektieren `reduced_motion`
- Die Hauptmenü-Bühne ist über `tools/generate_home_mainmenu_stage.py`
  reproduzierbar; die Schildpositionen müssen mit
  `HomeView._world_button_configs()` und der CTA-Konfiguration übereinstimmen
- Wasserfarben-Platten (`world/plate_*.png`) bleiben als Alternative für
  andere Screens erhalten, sind aber nicht mehr der aktive Home-Stil
- **Ausgewähltes Quellbild:** `home_bg_garden_mainmenu.webp` (2752×1536,
  Recraft `image_edit`/`nano_banana_pro`, 20 Credits) ist die Kopie des
  ausgewählten Kandidaten mit sechs leeren Schildern. Es ist die Grundlage der
  aktiven Hauptmenü-Bühne.
- **Nicht aktiv/archiviert:** Der frühere Kandidat mit Halbkreis/Weiter-Schild
  (`assets/alt/ui/home/candidates/home_bg_garden_signs_blank_with_cta.webp`)
  und das Fallen-Log-Sach-Schild
  (`assets/alt/ui/home/candidates/sach_fallen_log_sign_blank.png`) bleiben
  als Alternativen im Alt-Archiv erhalten; im ausgewählten Bild ist das
  Sach-Schild der Stumpf-Schild.
- Durchgängige HUD-Leiste mit Profil, Tagesziel, Münzen, Führerschein,
  Sticker, Spielplatz und Eltern
- Aktive Zertifikatspapiere pro Programm
  (`assets/ui/fuehrerschein/certificate_bg_medien.webp`,
  `certificate_bg_code.webp`); der ältere Recraft-Testrahmen
  (`certificate_bg_recraft.png`) bleibt nur Fallback
- Alter modularer Holzschild-Rahmen (`assets/ui/home/sign_frame_wood.png`)
  bleibt als Baustein für andere Screens erhalten

**Noch Platzhalter**
- Optionale handgemalte Überarbeitung der Wasserfarben-Fill-Serie (sieben
  Posen) und der übrigen KI-Assets; bis dahin stehen sie unter der Fill Art
  License 1.0
- Optionale handgemalte Fassungen der sechs Welt-Requisiten und des CTA; die
  aktuellen Recraft-Assets sind dokumentiert und müssen nicht vor einer
  Veröffentlichung ersetzt werden
- Finale handgemalte Fächer-Icons; die aktuellen 512×512-Icons sind eigene,
  deterministische Pillow-Zeichnungen und bereits separat austauschbar
- Aquarell-9-Patch für Papier-Panels/Buttons (die HUD-Leiste ist noch ein
  StyleBoxFlat)
- Pfadknoten/Stempel im Führerschein
- Lektionsbühnen
- Finales Zertifikatspapier/Siegel

## 1. Formatentscheidung: Raster, nicht SVG

Für dieses Projekt ist **Raster (PNG/WebP) die richtige Wahl** für alles, was
wasserfarben gemalt ist:

- Wasserfarben leben von Papierkorn, weichen Kanten, Lasur und zufälligen
  Pigmenträndern. Eine SVG-Vektorisierung verliert genau diese Textur oder
  erzeugt riesige Pfadmengen.
- Der Limonadenstand und Fill liegen bereits als Raster vor. Ein Wechsel auf
  SVG würde den Stil brechen.
- Godot skaliert 2×-Raster auf Tablets und Desktop sehr gut. Für 4K reicht bei
  Hintergründen 3×; mehr bringt keinen sichtbaren Gewinn, kostet aber Speicher.

**Empfehlung:**

| Asset-Typ | Format | Auflösung |
|---|---|---|
| Home-Karte, Fach-Bühnen | PNG/WebP, sRGB | 2560×1440 (2×) oder 3840×2160 (3× für 4K) |
| Fill, Requisiten, Stand | PNG mit Alpha | Laufzeit 256–512 px; Quelle 1024–2048 px |
| Zertifikat, Papier, Karten | PNG/WebP | 2× der UI-Größe |
| 9-Patch-UI (Buttons, Panels) | PNG mit Alpha | 2×, 24–48 px sichere Ränder |
| Einfache Icons/Logo | SVG optional | nur flächig, nicht wasserfarben |
| Sticker/Stempel | PNG mit Alpha | 256×256 oder 512×512 |

**Wichtig für Godot:** Wasserfarben-Assets brauchen **linearen Filter +
Mipmaps**, nicht Nearest. Pixelart bleibt Nearest. Das wird pro Asset/Node
gesetzt, nicht global. Im Projekt ist der globale Filter aktuell Nearest; der
neue Aquarellstand setzt bereits `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.

## 2. Die wichtigste Datei: finale ruhige Home-Bühne

Die neue Richtung ist bewusst **keine belebte Karte mit sechs Gebäuden** mehr.
Die sechs Fächer sind in die Bühne gemalte Schilder; Text, Icons und
Klickflächen bleiben Code. Die Bühne bleibt ruhig.

Eine erste spielbare Fassung ist bereits per Recraft entstanden:
`assets/alt/ui/home/home_bg_garden.webp` (2560×1440). Sie ist für die
Veröffentlichung freigegeben (Fill Art License 1.0). Langfristig wäre eine
handgemalte, idealerweise mehrschichtige Fassung wünschenswert:

1. **`home_bg_garden`** (2560×1440):
   - zentrale Wiese mit Weg und klarer Fläche für den Stand,
   - großer Baum links, Wasser/Leuchtturm hinten, kleines Haus rechts,
   - **ohne Limonadenstand, ohne Fill, ohne Schilder, ohne UI**,
   - keine sechs fest eingebauten Fächer-Gebäude.
2. **`home_bg_foreground`** (2560×1440, transparent): Büsche, Blumen, Gräser
   und Baumkronen, die über den Stand und den unteren Rand ragen. Das erzeugt
   Tiefe und erlaubt eine kleine Parallaxe.
3. Optional: **`home_bg_sky`** getrennt für Wolkenparallaxe.

Die ältere, belebte Karte `assets/alt/ui/home/garden_bg_watercolor.webp` bleibt als Alternativ-
Kandidat, ist aber nicht mehr die Zielrichtung.

## 3. Prioritätenliste

### P0 – für den spielbaren Vertical Slice

**Welt / Startbildschirm**
- [x] `home_bg_garden` (ohne Stand, Fill, Schilder, UI) – ruhige
      Aquarell-Bühne 2560×1440; eine handgemalte, mehrschichtige Fassung
      bleibt optional
- [ ] `home_bg_foreground` – transparent, 2560×1440 (optional)
- [x] Limonadenstand (Aquarell, geliefert)
- [x] Fill-Posen-Serie: idle, wave, cheer, thinking, sad, sign, point –
      transparent, gleiche Leinwand und Registrierung, 256/512 px
- [x] Home-Cheer-Pose eng zugeschnitten und mit Kontaktschatten in die Bühne
      komponiert
- [x] **Hauptmenü-Bühne** `home_bg_garden_mainmenu_baked.webp`: das
      ausgewählte Bild mit sechs leeren Schildern, darauf Stand, Fill und das
      leere Weiter-Schild unten mittig
- [x] **Code-Overlays** `HomeSignOverlay`: dunkle Tinte, Fächer-Icons auf
      Wasserfarben-Kreisen, Fortschrittsbalken und unsichtbare Klickflächen
- [x] Adaptive Belegung: Code auf dem kleineren oberen Wandbrett, Englisch auf
      dem größeren unteren Wandbrett; Sachunterricht zweizeilig am Stumpf-Schild
- [x] Sechs separate 512×512-Fächer-Icons (`assets/ui/home/icons/`) für
      Home und andere Screens
- [x] Aufmerksamkeits-Puls: Schriften nacheinander im Uhrzeigersinn, 20 %,
      Pause bei Hover/Fokus/Klick, `reduced_motion`-safe
- [ ] Optionale einzelne Gebäude/Ebenen für Parallaxe

**UI-Kit**
- [ ] Papier-Panel (9-Patch, 2×) – HUD-Leiste ist vorerst StyleBoxFlat
- [x] Tinte-auf-Holz-Typografie + separate Icons als Code-Overlays auf der
      gebackenen Bühne
- [x] Primär-Button „Weiter“ als leeres Welt-Schild in der Baked Stage mit
      Code-Text
- [x] Alter Holzschild-Rahmen (`sign_frame_wood.png`) bleibt für andere
      Screens; auf dem Home-Screen nicht mehr verwendet
- [ ] Sekundär-/Ghost-Button-Set
- [~] Sprechblase – bewusst entfernt, der CTA trägt die Hauptaktion
- [x] Tagesziel mit 10 handgezeichneten Zitronen mit Krone in der durchgängigen HUD-Leiste
- [ ] Fortschritts-/Pfadknoten: leer, aktiv, erledigt, Prüfung
- [ ] Kleine Aquarell-Icons (128×128): Buch, Münze, Anker, Roboter, Blatt,
      Kamera, Kopfhörer, Mikrofon, Play, Stern, Haken, Kreuz, Schloss,
      Zahnrad, Eltern, Sticker, Pokal, Kalender, Lautsprecher, Haus, Pfeile
- [ ] Feedback-Badges: richtig, nochmal, Lösung

**Führerschein**
- [x] Test-Zertifikatsrahmen (Recraft-Kandidat, bleibt nur Fallback)
- [x] Finales Zertifikatspapier pro Programm (`certificate_bg_medien.webp`,
      `certificate_bg_code.webp`) + Siegel + Stempel
- [x] Zwei ruhige Pflanzen-Bühnen (`bg_journey_medien.webp`,
      `bg_journey_code.webp`) mit gemaltem Weg, Embleme, Knotenbasen,
      Blattwerk, Flagge
- [x] Modul-Icons, Badges und Deko über
      `tools/generate_fuehrerschein_icons.py`
- [x] Weg-Extraktor `tools/extract_fuehrerschein_paths.py`
- [x] Kein Zahnrad, keine Titelzeile, kein separater Start-Button, keine
      Scheme-Tabs; Klassenwechsel bleibt, Notiz bleibt klein

**Lektionsbühne für den Vertical Slice (2560×1440)**
- [ ] Markt/Mathe (Limonadenstand, Münzen, Waage, Kreidetafel) – zeigt den
      Lektions-Look aus dem Orientierungs-Screenshot

Diese Bühne braucht eine **ruhige freie Fläche** für die Aufgabenkarte und
Fill; keine wichtigen Details hinter Text oder Buttons.

### P1 – Polish
- [ ] Weitere fünf Lektionsbühnen (je 2560×1440):
      Bibliothek/Deutsch, Hafen/Englisch, Werkstatt/Code, Garten/Sach,
      Medienstudio/Medien
- [ ] 30 Sticker (Pflanzen, Tiere, Deko, Charaktere) – 256×256
- [ ] 6 Stempel + 1 Zertifikatssiegel
- [ ] Jahreszeiten-/Event-Variante der Home-Karte (z. B. Winter)
- [ ] Weitere Fill-Outfits: Markthut, Lesebrille, Matrosenmütze,
      Schutzbrille, Forscherhut, Kopfhörer
- [ ] Deko-Set für sichtbares Wachstum (Blumen, Bänke, Lichter, Vögel)
- [ ] App-Icon, Feature-Grafik, Store-Screenshots

### P2 – Audio & Extras
- [ ] Main-Theme 60–90 s + 6 ruhige Fach-Varianten
- [ ] 20 SFX (Papier, Pop, Münze, Stempel, Blatt, Wasser)
- [ ] 10–20 kurze Fill-Sätze als Voice-Lines (TTS-Fallback bleibt)
- [ ] Ambient-Loops: Gartenvögel, Markt, Werkstatt (optional)

## 4. Technische Lieferregeln

- Keine Texte in Bildern backen. Alle Beschriftungen kommen aus Godot
  (`Label`/`RichTextLabel`), damit Übersetzung, Skalierung und Vorlesen
  funktionieren.
- Wasserfarben-Assets: sRGB, weiche Kanten, transparentes Alpha, keine
  schwarzen Ränder. Licht von oben links, warme Nachmittagssonne.
- Figuren: gleiche Leinwand (z. B. 1024×1024), Füße auf derselben Grundlinie,
  damit Posen ohne Springen wechseln.
- 9-Patch: 2×-Export, 24–48 px sichere Ecken, dehnbare Mitte ohne kritische
  Details.
- Quellen mitliefern: PSD/Krita/Aseprite, damit wir Farben, Ebenen und
  Ausschnitte später anpassen können.
- Keine harten Schatten oder Neonfarben. Palette an der Art Bible orientieren:
  Creme, Zitronengelb, Petrol, Blattgrün, Koralle.

## 5. Recraft-Produktion

- Eigener Stil `Fill Watercolor Storybook` aus vier Referenzbildern erstellt
  (Style-ID `4306be03-756e-4c9c-a3e8-0a51bc37f676`).
- Zertifikatspapiere: `certificate_bg_medien.webp` und
  `certificate_bg_code.webp` (je 1280×832, leeres Aquarellpapier mit
  Zitronen-/Blütenrahmen). Der ältere Testrahmen
  `certificate_bg_recraft.png` bleibt nur Fallback.
- Führerschein-Reise: `bg_journey_medien.webp`, `bg_journey_code.webp`,
  Zertifikat-Embleme, gelbe Knotenbasis und CTA-Button (nicht aktiv) mit
  `recraftv4_1_raster` erzeugt. Modul-Icons, Badges, Blattwerk und Flagge
  sind Pillow-Assets aus `tools/generate_fuehrerschein_icons.py`.
- Ruhige Quell-Bühne: `assets/alt/ui/home/home_bg_garden.webp` (2560×1440).
  Mit dem Stil `Fill Watercolor Storybook` neu generiert (4 Credits),
  anschließend per `crisp_upscale` auf 4096×2341 hochskaliert (1 Credit) und
  auf 2560×1440 heruntergerechnet. Kein Stand/Fill/Schild/UI im Bild.
- Home-Weltbuttons (Altbestand/Quell-Requisiten): sieben Requisiten mit dem
  Stilgenerator erzeugt (`world/button_deutsch.png`, `button_englisch.png`,
  `button_mathe_long.png`, `button_code_wall.png`, `button_sach.png`,
  `button_medien.png`, `cta_weiter.png`), per Flood-Fill bzw.
  `remove_background` freigestellt. Die aktive Hauptmenü-Bühne verwendet sie
  nicht mehr als Schilder; nur `cta_weiter.png` steuert das leere
  Weiter-Schild bei. Ca. 31 Credits inkl. Freisteller; damaliger Kontostand
  927. Die Icons sind eigene `tools/generate_home_icons.py`-Zeichnungen; der
  lange Mathe-Pfosten, Schatten, Nagel und Vordergrund-Layer der alten Bühne
  kommen aus `tools/generate_home_world_layers.py`, die alternativen Platten
  aus `tools/generate_home_assets.py`.
- Ausgewähltes Hauptmenü-Bild: `assets/ui/home/home_bg_garden_mainmenu.webp`
  (2752×1536) – der vom Nutzer ausgewählte Recraft-Kandidat mit sechs leeren
  Schildern (20 Credits, bereits in der Provenance erfasst). Kein Stand, Fill
  oder CTA im Bild.
- Aktive Hauptmenü-Bühne: `assets/ui/home/home_bg_garden_mainmenu_baked.webp`
  (2752×1536) – eigene Komposition aus dem ausgewählten Bild, Stand, Fill und
  leerem Weiter-Schild (`tools/generate_home_mainmenu_stage.py`). Keine neue
  KI-Generierung. Text/Icons/Fortschritt/Klickflächen sind
  `HomeSignOverlay`. Die frühere Baked Stage ist Altbestand.
- Fallen-Log-Sach-Schild: mit Recraft im Fill-Stil generiert (2 Entwürfe,
  4 Credits), per `remove_background` freigestellt (1 Credit); als Kandidat
  erhalten, im ausgewählten Hauptmenü aber nicht aktiv.
- Holzschild-Rahmen (Altbestand): `assets/ui/home/sign_frame_wood.png`
  (512×573), mit dem Stil generiert (4 Credits) und per `remove_background`
  freigestellt (1 Credit). Auf dem Home-Screen durch die Welt-Requisiten
  ersetzt, bleibt aber für andere Screens nutzbar.
- Ältere, belebte Home-Karte: `assets/alt/ui/home/garden_bg_watercolor.webp`
  (2752×1536, aus der gelieferten Orientierung per `image_edit` mit
  `nano_banana_pro`, 40 Credits). Bleibt als Alternativ-Kandidat.
- Fill-Posen: Sieben Wasserfarben-Posen (idle, wave, cheer, thinking, sad,
  sign, point) mit `image_edit` (`nano_banana_pro`, je 20 Credits) aus der
  gelieferten Referenz erzeugt und per `remove_background` (je 1 Credit)
  freigestellt; insgesamt 147 Credits. Laufzeit-Assets unter
  `assets/mascot/` (256 px) und `assets/mascot/hd/` (512 px), Home-Cheer und
  Zeige-Pose zusätzlich eng zugeschnitten unter `assets/ui/home/` bzw.
  `assets/alt/ui/home/candidates/`. Details: `assets/mascot/README.md`.
- Führerschein-Reise: Pflanzen-Bühnen `bg_journey_*.webp` (nur Pflanzen in
  den Ecken), farbige und graue Zertifikat-Embleme, gelbe Knotenbasis mit
  abgeleiteten Papier-/Violett-Varianten, CTA-Button (nicht aktiv) und
  Zertifikatspapiere `certificate_bg_medien/code.webp` mit Recraft erzeugt.
  Modul-Icons, Haken/Schloss und Blattwerk sind Pillow-Assets aus
  `tools/generate_fuehrerschein_icons.py`; die Flagge ist ein Recraft-Asset.
  Der Weg wurde mit Recraft `image_edit` in die Bühnen gemalt;
  `tools/extract_fuehrerschein_paths.py` liest die Wegmitte aus den weißen
  Strichen, damit die Knoten exakt darauf sitzen.
- Alle genannten KI-Ergebnisse sind in `ASSET_PROVENANCE.md` markiert und
  stehen unter der Fill Art License 1.0 (`LICENSES/ART-ASSETS.md`). Eine
  spätere handgemalte Fassung ist möglich, aber nicht Voraussetzung für die
  Veröffentlichung.

## 6. Nächster sinnvoller Produktionsschritt

1. Optional: handgemalte Überarbeitung der übrigen Fill-Posen (`fill_wave`,
   `fill_sad`, `fill_thinking`, `fill_sign`, `fill_point` sowie der
   Mini-Game-Posen); `fill_cheer`, `fill_idle` und `fill_back` sind bereits
   handgezeichnet (MIT), die übrigen stehen bis dahin unter FAL 1.0.
2. Optional: handgemalte Fassungen der Baked Stage und der Quell-Requisiten;
   die aktuellen Recraft-Fassungen sind dokumentiert und dürfen bleiben.
   Icons, Tinte und Klickflächen sind als Code-Overlays separat austauschbar.
3. 9-Patch-Set für HUD-Papier, Sekundär-Buttons und Pfadknoten.
4. Lektionsbühne Markt/Mathe, danach die weiteren fünf Fächer.
5. Optional: finales Zertifikat/Siegel und handgemalte Home-Bühne.

Damit ist der Look der Orientierungs-Screenshots erreichbar, ohne die
bestehende Aufgaben-Engine anzufassen.
