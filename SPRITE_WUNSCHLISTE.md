# Sprite-Wunschliste für Fill Flight, Lemon Jump und Fill Catcher

Stand: 17.12.2026

Damit die drei Mini-Games deutlich handgemachter und hochwertiger aussehen,
brauche ich von dir ein paar gezeichnete Sprites. Die Hintergründe und Fill
selbst sind schon im Wasserfarben-Stil da – was noch fehlt, sind fast alle
**Spielobjekte**, die aktuell nur aus einfachen Formen im Code zusammengesetzt
sind (Rechtecke, Sterne, Kreise).

**Stil:** wie die vorhandenen Wasserfarben-Bilder und Fill – warme Farben,
weiche dunkle Umrisse (dunkelbraun oder dunkelgrün statt hartem Schwarz),
Aquarell-/Buntstift-Charakter, schöne kleine Highlights. Keine Schrift, keine
Wasserzeichen, keine Hintergründe auf dem Sprite.

**So läuft es ab:**
1. Du zeichnest die Sprites auf Papier (gern mit Buntstiften oder Aquarell
   und dunkler Kontur) und digitalisierst sie.
2. Du gibst mir die PNGs mit den unten stehenden Dateinamen (einfach in einen
   Ordner legen oder schicken). Perfekt freigestellt müssen sie nicht sein –
   ich kann Hintergrund/ Papierrand auch noch sauber entfernen, auf die
   Zielgröße skalieren und einbauen.
3. Ich baue sie in die Spiele ein und mache parallel den Sound mit Ardour
   (siehe Abschnitt „Audio“).

---

## 1. Fill Flight

Geliefert und eingebaut: Röhren-Schaft, Röhren-Kappe, pinker Heißluftballon,
zwei Wolken sowie zusätzlich die **Biene als Gegner** (Berührung = Game Over).
Originale unter `assets/ui/minigames/sprites/source/`, Laufzeitfassungen
daneben; Details `assets/ui/minigames/sprites/README.md`.

| Priorität | Dateiname | Was ich brauche | Quellgröße (ideal) | Anzeige im Spiel |
|---|---|---|---|---|
| ✅ | `pipe_cap.png` | **Röhren-Kappe** (waagerecht, blauer Streifen) – eingebaut als Textur. | geliefert 650 × 362 → 256 × 141 px | 104 × 56 px |
| ✅ | `pipe_body.png` | **Röhren-Schaft** (vertikal, blauer Streifen) – eingebaut, wird hinter der Kappe versteckt und bis unter den Bildschirmrand gezogen. | geliefert 469 × 1466 → 192 × 613 px | 88 px breit, beliebig hoch |
| ✅ | `bee.png` | **Biene als Gegner** (fliegt nach links, Berührung = verloren) – eingebaut. | geliefert 602 × 447 → 192 × 142 px | 84 × 62 px, Trefferfläche 58 × 40 |
| ✅ | `pickup_lemon.png` | **Große Bonuszitrone** – geliefert und in Lemon Jump sowie Fill Flight eingebaut; in Fill Flight ca. 27 × 52 px statt des früheren Mini-Icons. | 185 × 343 → 96 × 185 px | ca. 27 × 52 px |
| ✅ | `cloud_1.png` | Weiße Wolke als driftende Deko – eingebaut. | geliefert 990 × 548 → 512 × 280 px | ca. 150 × 82 px |
| ✅ | `cloud_2.png` | Wolke mit blauen Akzenten als driftende Deko – eingebaut. | geliefert 1421 × 802 → 512 × 288 px | ca. 200 × 112 px |
| ✅ | `balloon.png` | Pinker Heißluftballon für `FlightDecor` – eingebaut. | geliefert 331 × 620 → 192 × 367 px | 84 × 160 px |
| P2 | `bird_1.png` | Ein kleiner Vogel im Flug (optional; Vögel sind noch Code-Zeichnung). | je 96 × 64 px | ca. 32 px breit |

## 2. Lemon Jump

Aktuell: Die Plattformen sind abgerundete Code-Rechtecke mit ein paar
Strichen, der Sammelstern ist ein gezeichnetes Fünfeck. Fill-Posen
(`fill_run_side.png`, `fill_jump_side.png`, `fill_sad.png`, `fill_cheer.png`)
sind vorhanden und bleiben.

Es gibt **4 Plattform-Typen**. Bitte alle im gleichen Stil und mit derselben
gedachten „begehbaren Oberkante“ (oberes Viertel/Drittel des Sprites), damit
Fill sauber darauf landet. Die Plattform ist ca. 168 × 24 px groß im Spiel –
das Sprite darf etwas höher/breiter überstehen (z. B. Grasbüschel, Füßchen).

| Priorität | Dateiname | Was ich brauche | Quellgröße (ideal) | Anzeige im Spiel |
|---|---|---|---|---|
| ✅ | `platform_static.png` | **Wiese / Grasplattform** – geliefert (Gras mit Blumen) und eingebaut. | 1337 × 276 → 512 × 103 px | ca. 182 × 37 px |
| ✅ | `platform_moving.png` | **Bewegliche Plattform** – geliefert als Wolkenplattform (begehbar) und eingebaut. | 1327 × 244 → 512 × 92 px | ca. 184 × 33 px |
| ✅ | `platform_breakable.png` | **Zerbrechliche Plattform** – geliefert als angerissene Grasplattform und eingebaut. | 1269 × 222 → 512 × 100 px | ca. 182 × 36 px |
| ✅ | `platform_breakable_broken.png` | **Bruchfassung der zerbrechlichen Plattform** – geliefert als auseinandergebrochene Grasplattform mit zwei Hälften (`scan0006/Zerbrochene_platform.png`, ganzes Bild) und mit Shader-Auflösung beim Zerbrechen eingebaut. | 1190 × 270 → 512 × 122 px | ca. 182 × 43 px |
| ✅ | `platform_spring.png` | **Feder-/Sprungplattform** – geliefert als gebogene rosa Plattform und als Aufprall-/Rückschwungphase des Trampolins eingebaut. | 1336 × 393 → 512 × 149 px | ca. 178 × 35 px |
| ✅ | `platform_extra_pink.png` | **Trampolin im Ruhezustand** – die zusätzlich gelieferte gerade rosa Plattform wird als `platform_extra_pink.png` eingebaut. | 1335 × 169 → 512 × 62 px | ca. 182 × 22 px |
| ✅ | `star_pickup.png` | **Sammelstern** – geliefert (gelber Stern) und eingebaut (+2). | 331 × 393 → 192 × 230 px | 38 × 46 px |
| ✅ | `pickup_lemon.png` | **Bonuszitrone** – geliefert und eingebaut (+4, seltener als der Stern). | 185 × 343 → 96 × 185 px | 28 × 54 px |

> Die zusätzlich gelieferte gerade rosa Plattform ist als
> `platform_extra_pink.png` für den Trampolin-Ruhezustand eingebaut (Original
> unter `source/platform_extra_pink_original.png`); die Wolke ist die
> begehbare bewegliche Plattform, keine Hintergrund-Deko.
| P2 | `star_pickup_gold.png` | Optional: besonderer Gold-/Regenbogenstern (z. B. für Meilensteine oder größere Belohnung). | 96 × 96 px | ca. 36 × 36 px |
| ✅ | `butterfly.png` | **Schmetterling für die Gartendeko** – geliefert als pinker Schmetterling; flattert animiert (Flügel-Skalierung) im Hintergrund von Lemon Jump. | 583 × 516 → 192 × 171 px | 42 × 37 px bzw. 34 × 30 px |

## 3. Fill Catcher

Aktuell sind alle fallenden Objekte handgezeichnet eingebaut (Zitrone, Stern,
Münze, goldene Zitrone, regelmäßige und seltene Zeituhr, Bombe); offen ist
nur noch Fill in der Fänger-Pose (`fill_wave.png` winkt am unteren Rand).

| Priorität | Dateiname | Was ich brauche | Quellgröße (ideal) | Anzeige im Spiel |
|---|---|---|---|---|
| ✅ | `item_lemon.png` | **Fallende Zitrone** – geliefert und eingebaut als handgezeichnete Zitrone (1 Punkt, nutzt dieselbe Zeichnung wie `pickup_lemon.png`). | 185 × 343 → 96 × 185 px | ca. 34 × 65 px |
| ✅ | `item_star.png` | **Fallender Stern** – geliefert und eingebaut als handgezeichneter Stern (2 Punkte, dieselbe Zeichnung wie `icon_stern_gezeichnet.png`). | 624 × 518 → 128 × 128 px | ca. 61 × 61 px |
| ✅ | `item_coin.png` | **Fallende Münze** (3 Punkte): geliefert als handgezeichnete goldene Münze mit „G“; eingebaut in Fill Catcher sowie als HUD-Münze in allen Mini-Games/Hub. | 128 × 128 px | ca. 52 × 52 px |
| ✅ | `item_golden.png` | **Goldene Spezial-Zitrone** – geliefert als goldene Zitrone mit Krone und Gesicht; eingebaut in Fill Catcher (+5 Punkte, +1 Leben). | 350 × 446 → 128 × 161 px | ca. 58 × 73 px |
| ✅ | `item_clock.png` | **Zeituhr** – geliefert als handgezeichnete Uhr (gleiche Zeichnung wie das Bildbibliotheks-Motiv „Uhr“); eingebaut in Fill Catcher (+2 Sekunden Extrazeit, +1 Punkt). | 299 × 289 → 128 × 128 px | ca. 65 × 65 px |
| ✅ | `item_clock_rare.png` | **Seltene Zeituhr** – geliefert als ovale handgezeichnete Uhr mit grünem Rand und violettem Zifferblatt (`uhrDante.png`); eingebaut in Fill Catcher (+10 Sekunden Extrazeit, +1 Punkt, 3 % der Spawns nach 5 s). | 591 × 779 → 128 × 166 px | ca. 56 × 73 px |
| ✅ | `item_obstacle.png` | **Stachel-Hindernis** – geliefert als handgezeichnete Bombe (ursprünglich für Lemon Jump, dann Fill Catcher zugeordnet) und in `FallingItem.gd` eingebaut (−1 Leben bei Berührung). | 437 × 600 → 128 × 176 px | ca. 53 × 73 px |
| **P1** | `fill_catch.png` | **Fill in Fänger-Pose**: Fill von vorn, mit ausgebreiteten Armen und/oder einem Korb bzw. einer Schale vor dem Bauch, bereit etwas zu fangen. Gleiche Wasserfarben-Serie und **gleiche 256×256-Leinwand/Ausrichtung wie `fill_wave.png`** (transparent, ganze Figur, kein abgeschnittener Rand). | 256 × 256 px (gern zusätzlich 512 × 512) | ca. 100 × 100 px |
| ✅ | `heart_full.png` | **Volles Leben** – geliefert als pinkes Hand-Herz; ersetzt in `HeartArt.gd` die Code-Zeichnung. | 341 × 312 → 96 × 88 px | 22 × 20 px |
| ✅ | `heart_empty.png` | **Leeres Leben** – geliefert als dunkler Herzumriss mit weißem Inneren; eingebaut in `HeartArt.gd`. | 345 × 319 → 96 × 88 px | 22 × 20 px |

---

## Was du **nicht** zu zeichnen brauchst

- **Fill-Posen** (Fliegen, Laufen, Springen, Jubeln, Traurig, Winken) – sind
  alle schon vorhanden.
- **Animationen** für Flamme, Rauch, Sprungstaub, Neigen, Squash/Stretch,
  Federn, Rotation – das macht das Spiel zur Laufzeit.
- **Hintergründe** der drei Spiele – schon vorhanden (`flight.webp`,
  `jump.webp`, `catcher.webp`).
- **UI** (Buttons, Karten, Münz-Anzeige, Medaillen, Hub-Cover) – vorhanden.

## Zeichen- und Digitalisier-Tipps

- **Papier:** pro Sprite lieber etwas größer zeichnen (Zitrone/Stern/Münze
  ca. 5–7 cm, Plattform ca. 12–15 cm breit, Fill-Pose ca. 12 cm hoch), dann
  gerade von oben fotografieren (Tageslicht, kein Schatten) oder mit
  300–600 dpi scannen.
- **Freistellen:** Hintergrund transparent, als **PNG** speichern (kein JPG).
  Wenn das Freistellen mit Handy-Apps oder GIMP/Krita nicht perfekt klappt:
  einfach auf weißem Papier lassen und mir die Scans geben – ich stelle frei.
- **Ränder:** ringsum etwas Luft lassen (ca. 8–10 % Rand), nichts
  abschneiden.
- **Konsistenz:** Licht immer von links oben, gleiche Konturstärke und
  ähnliche Farbpalette (Gelb, warmes Grün, Himmelblau, Korallrot, Holzbraun).
- **Dateinamen:** bitte genau wie in den Tabellen, dann kann ich sie direkt
  zuordnen. Wenn du nur einen Teil schaffst: einfach mit den **P1**-Sprites
  anfangen – die bringen den größten Effekt.

## Audio (mit Ardour umgesetzt)

Die Audio-Seite ist bereits fertig und eingebaut:

- **Musik-Loops:** `minigame_flight_loop.ogg` (32,0 s, 120 BPM, D-Dur),
  `minigame_jump_loop.ogg` (45,7 s, 126 BPM, G-Dur) und
  `minigame_catcher_loop.ogg` (42,9 s, 112 BPM, F-Dur), jeweils nahtlos
  loopbar, −16,0 LUFS, True Peak ≤ −1 dBFS. Mit Ardour 9 gemischt und
  exportiert (`tools/generate_minigame_audio.py`, Projekte unter
  `~/FillAudioArdour`).
- **Soundeffekte:** 21 eigene `mg_*.ogg`-Sounds unter
  `assets/audio/minigames/` (Countdown, „Los!“, Flug, Röhre, Zitrone, Sprung,
  Feder, Zerbrechen, Sturz, Stern, Perfekt, Meilenstein, Fangen, Münze,
  Goldzitrone, Zeituhr, Treffer, Fehler, Fieber, Fanfare).
- `MusicManager` wechselt pro Mini-Game den Loop und danach zurück zum
  Lern-Loop; `SFXManager` lädt die `mg_*`-Sounds aus dem eigenen Ordner.
- Details: `assets/audio/music/README.md`, `assets/audio/minigames/README.md`,
  `LICENSES/MUSIC.md`.
