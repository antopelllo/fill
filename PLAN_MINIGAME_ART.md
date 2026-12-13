# Plan: Mini-Game-Art, Fill-Animationen und TV-Modus

Stand: 11.12.2026

**Status:** umgesetzt. Drei Hintergründe, drei Fill-Posen, Laufzeit-Effekte,
TV-Kasten und Tests sind eingebaut. Verbrauch: 96 Recraft-Credits
(3 Bühnen inkl. eines leeren Catcher-Neuentwurfs, 3 Fill-Posen,
3 Freisteller, 3 textlose Hub-Cover sowie 29 Credits Korrekturversuche
für das Lemon-Jump-Cover mit doppeltem Mund).

## Ziel

Fill bleibt der Hauptcharakter. Die drei Mini-Games bekommen neue
Wasserfarben-Hintergründe und Fill wird animiert statt als statisches Bild
bewegt. Auf großen Bildschirmen erscheint das Spiel in einem TV-Gehäuse;
auf Tablets/Handys bleibt die volle Spielfläche.

## Entscheidungen vor der Produktion

- **Auflösung:** Spiellogik bleibt **1280 × 720 (16:9)**. Darstellung wird
  darauf skaliert; auf großen Screens mit TV-Rahmen, auf kleinen Screens
  vollflächig. Keine zweite Logikauflösung, keine geräteabhängigen
  Spritegrößen.
- **TV-Modus:** Ja, aber als **echter SubViewport-Kasten**: Das Spiel läuft
  unverändert in 1280 × 720, der Kasten skaliert es verlustfrei und
  leitet Eingaben weiter. Der Rahmen und der Raum werden **prozedural**
  gezeichnet (kein weiteres Recraft-Bild, unabhängig von der Auflösung).
  Unter 1000 px Breite oder im Hochformat wird der TV-Rahmen ausgeblendet
  und das Spiel füllt den Bildschirm.
- **Recraft nur für echte Kunst-Assets**, nicht für Dinge, die zur Laufzeit
  besser aussehen:
  - 3 Hintergründe (je 16:9, ohne Figuren/Text)
  - 1 Fill-Flugpose mit Jetpack (transparent)
  - 1 Fill-Seitenlaufpose (transparent, wird für links/rechts gespiegelt)
- **Keine unnötigen Frames:** Jetpack-Flamme, Rauch, Sprungstaub, Neigen,
  Squash/Stretch, Links/Rechts-Spiegelung und Parallax laufen zur Laufzeit.
  Es werden keine 8er-Sprite-Sheets für jede Bewegung erzeugt.

## Asset-Liste (Recraft)

| Asset | Zweck | Format | Aufwand |
|---|---|---|---|
| `bg_flight.webp` | Fill Flight: Himmel, Wolken, ferne Hügel/Zitronengarten | 16:9, kein Text, keine Figur | 1 Bild |
| `bg_jump.webp` | Lemon Jump: Garten/Wolken, offene Mitte | 16:9, kein Text, keine Figur | 1 Bild |
| `bg_catcher.webp` | Fill Catcher: Limonadenstand/Theke, freier Fallraum | 16:9, kein Text, keine Figur | 1 Bild |
| `fill_flight.png` | Fill mit Jetpack, Flugpose, transparent | ca. 512×512, Wasserfarben | 1 Edit + Freisteller |
| `fill_run_side.png` | Fill von der Seite, Laufpose, transparent | ca. 512×512, Wasserfarben | 1 Edit + Freisteller |

Verwendeter Stil: vorhandener Recraft-Stil
`Fill Watercolor Storybook` (`4306be03-756e-4c9c-a3e8-0a51bc37f676`).
Für Fill-Posen wird `fill_wave.png` als Referenz hochgeladen und per
`image_edit` bearbeitet.

## Laufzeit-Animationen

### Fill Flight

- Flugpose als Player-Textur.
- Leichtes Auf und Ab im Leerlauf.
- Neigung nach Steig-/Fallgeschwindigkeit (vorhanden, verfeinert).
- **Jetpack:** Flamme am Rücken, die bei jedem Tipp kurz aufleuchtet;
  Rauchwolken mit `CPUParticles2D` hinter Fill, die nach links/unten
  ziehen und ausblenden. Keine zusätzlichen Einzelbilder.
- Treffer/Start/Ende behalten die vorhandenen Effekte.

### Lemon Jump

- Seitenlaufpose als Player-Textur.
- `flip_h` nach Bewegungsrichtung: ein Sprite für links und rechts.
- Lauf-Bob, Neigung nach Geschwindigkeit, Squash/Stretch beim Landen
  (vorhanden) und Sprungstaub.
- Beim Steigen/Fallen wird die Pose über Rotation und Scale animiert;
  kein separates Sprung-Sprite nötig.
- Neue Hintergrundebene, vorhandene Wolken/Garten-Deko bleibt als
  Parallax-Ebene erhalten.

### Fill Catcher

- Bestehende Fill-Posen bleiben.
- Leichtes Atmen/Schaukeln und ein weicher Bodenschatten zur Laufzeit.
- Neuer Limonadenstand-Hintergrund; Gegenstände bleiben die vorhandenen
  gezeichneten Lemons/Sterne/Münzen.

## TV-Kasten

- Neue Szene `src/core_ui/MinigameCabinet.tscn` mit
  `SubViewportContainer` + `SubViewport` (1280 × 720).
- Der Hub übergibt den Spielpfad an den Kasten; der Kasten instanziiert
  das Spiel im SubViewport.
- Große Screens: warme Zimmerwand, Holzsockel, TV-Gehäuse mit
  abgerundetem Bildschirm, Lautsprechergittern, Knöpfen und Standfuß.
- Kleine Screens: kein Gehäuse, Spiel bildschirmfüllend.
- Eingaben werden über den `SubViewportContainer` weitergereicht;
  Szenenwechsel (Zurück/Hub/Hauptmenü) funktionieren unverändert über
  `SceneTransition`.

## Reihenfolge

1. Plan + Bestandsaufnahme (dieses Dokument).
2. Recraft-Hintergründe erzeugen, prüfen, herunterladen.
3. Fill-Flugpose und Fill-Seitenlaufpose erzeugen, freistellen, prüfen.
4. Assets importieren und in die drei Spiele einbinden.
5. Laufzeit-Effekte (Jetpack, Rauch, Flip, Staub, Schatten) einbauen.
6. TV-Kasten + Hub-Verkabelung.
7. Godot-Import, Szenen-/Logiktests, Screenshots bei 1280×720 und
   großem Bildschirm.
8. Doku/Provenance/Changelog aktualisieren.

## Prüfkriterien

- Keine Recraft-Bilder mit Text, Wasserzeichen oder fremden Figuren.
- Fill bleibt in allen Posen erkennbar (gelbe Zitrone, Gesicht, Blatt).
- Hintergründe haben ruhige Zonen für HUD und Spielelemente.
- Keine zusätzlichen Bilder für Bewegungen, die per Transformation
  glaubwürdig sind.
- TV-Modus nur auf großen Screens; mobile Spielfläche unverändert.
- `check_scenes`, neue Cabinet-/Animation-Tests und die bestehenden
  Mini-Game-Checks laufen grün.
