# Mini-Game-Sprites

Alle Dateien hier sind von Antonino Filippello handgezeichnete, digitalisierte
Assets (eigene Zeichnungen, CC BY-NC-SA 4.0; keine Fremdmaterialien). Die unbearbeiteten
Digitalisate liegen unter `source/` und sind per `.gdignore` nicht im Build.
Die Laufzeitfassungen haben einen kleinen transparenten Rand, sind mit Lanczos
verkleinert und mit Mipmaps importiert.

## Handgezeichnete Münze

| Datei | Zweck |
|---|---|
| `item_coin.png` | Mini-Game-Fassung, 128 × 128 px, RGBA (gleich wie `assets/ui/icon_coin.png`) |
| `../../icon_coin.png` | Münz-Icon app-weit (HUD, Lektionen, Belohnung, Code-Runner) |
| `source/coin_drawn_original.png` | Original-Digitalisat (222 × 209 px, transparent) |

- **Motiv:** goldene Münze mit dunklem Rand, Buchstabe „G“ in der Mitte,
  Aquarell-/Buntstift-Optik mit sichtbaren Hilfslinien.
- **Aufbereitung:** Zuschnitt auf den Alphakanal-Inhalt (204 × 204 px), 6 px
  transparenter Rand, Lanczos auf 128 × 128 px.
- **Verwendung:** HUD-Münzanzeige in Fill Flight, Lemon Jump, Fill Catcher
  und Mini-Spiele-Hub, fallende Münze in Fill Catcher (`FallingItem.gd`,
  `draw_texture_rect`) sowie als `assets/ui/icon_coin.png` überall in der
  App. Münz-Icons werden linear mit Mipmaps
  gefiltert (`FillTheme.apply_icon_filter()` bzw. `texture_filter = 4`).

## Haus-Icon für die Zurück-Buttons

| Datei | Zweck |
|---|---|
| `../../icon_home.png` | Handgezeichnetes Haus-Icon (40 × 40 px, RGBA, Mipmaps) für die Zurück-Buttons |

- **Verwendung:** Mini-Spiele-Hub (`MinigameHub.tscn`), Fill Flight,
  Lemon Jump und Fill Catcher (`BackButton` in der jeweiligen Szene) sowie
  Fills Wimmelwelt und Wimmel-Spiel (`WimmelWorld.gd`, `WimmelGame.gd`).
  Die Buttons zeigen das Haus-Icon;
  `GameKit.add_home_icon()` zentriert es als `HomeIcon` (linear mit Mipmaps
  gefiltert) und leert den Button-Text. Die Links-/Rechts-Steuerpfeile der
  Spiele bleiben unverändert.

## Fill Flight – handgezeichnete Sprites

| Datei | Motiv / Zweck | Laufzeitgröße | Anzeige im Spiel | Original unter `source/` |
|---|---|---|---|---|
| `pipe_body.png` | Grüner Röhren-Schaft mit hellblauem Streifen; wird hinter der Kappe versteckt und vertikal bis unter den Bildschirmrand gezogen | 192 × 613 px | 88 px breit, beliebig hoch | `pipe_body_original.png` (469 × 1466) |
| `pipe_cap.png` | Waagerechte Röhren-Kappe mit blauem Streifen; sitzt oben/unten an der Lücke | 256 × 141 px | 104 × 56 px | `pipe_cap_original.png` (650 × 362) |
| `bee.png` | Biene als Gegner (fliegt nach links); Berührung beendet das Spiel sofort | 192 × 142 px | 60 × 44 px, Trefferfläche 40 × 28 px | `bee_original.png` (602 × 447) |
| `balloon.png` | Pinker Heißluftballon für die Himmel-Deko (`FlightDecor`) | 192 × 367 px | 84 × 160 px | `balloon_original.png` (331 × 620) |
| `cloud_1.png` | Weiße Wolke (einfarbig) als langsam driftende Deko | 512 × 280 px | ca. 150 × 82 px | `cloud_1_original.png` (990 × 548) |
| `cloud_2.png` | Weiße Wolke mit blauen Wirbel-Akzenten | 512 × 288 px | ca. 200 × 112 px | `cloud_2_original.png` (1421 × 802) |

- **Röhren:** `ObstacleSpawner.gd` zeichnet Schaft und Kappe als Texturen
  (`texture_filter = LINEARE FILTERUNG MIT MIPMAPS`). Die obere Röhre ist um
  180° gedreht, ihre Kappe sitzt passend gedreht am unteren Schaftende; die
  untere Röhre steht aufrecht mit Kappe am oberen Schaftende. Schaft und
  Kappe überlappen um 20 px (transparente Texturränder ausgeglichen), sodass
  kein Spalt sichtbar bleibt. Kollision bleibt die 88 px breite Röhre bis zur
  Kappen-Öffnung; untere Röhren reichen immer bis unter den Bildschirmrand.
- **Biene:** eigene Gegnerklasse im `ObstacleSpawner`, spawnt zwischen zwei
  Röhren (nicht gleichzeitig mit ihnen), fliegt mit demselben Tempo nach links,
  schwingt sanft vertikal und löst bei Berührung sofort Game Over aus. Erste
  Biene nach 6,0 s Spielzeit, danach alle 6,5–9,5 s; Darstellung 60 × 44 px,
  Trefferfläche 40 × 28 px.
- **Ballon & Wolken:** `FlightDecor` zeichnet den Ballon;
  `FillFlight.gd` lässt die beiden Wolken langsam von rechts
  nach links driften (`Clouds`-Ebene, hinter Röhren/Fill).
- **Bonuszitrone:** Die gezeichnete Zitrone (`pickup_lemon.png`, dieselbe
  Zeichnung wie die Bonuszitrone in Lemon Jump) ist die Bonuszitrone in
  Fill Flight. Sie wird mit `scale = 0.28` ca.
  27 × 52 px groß dargestellt, linear mit Mipmaps
  gefiltert; die faire Einsammel-Box ist 38 × 56 px.

## Fill Flight – Jetpack-Abgase (Handzeichnungen)

Vier Abgas-Zeichnungen von Antonino Filippello
(`assets/scan/scan0028/Abgas1.png`, `Abgas2.png`, `AbgasMini.png`,
`AbgasMini2.png`) zeichnen in `PlayerFill.gd` die Abgase am
Jetpack-Austritt von Fill. Die
transparenten Originale liegen unverändert unter `source/` (per `.gdignore`
nicht im Build); die Laufzeitfassungen sind auf ihren Alphakanal-Inhalt
zugeschnitten, mit 2 px Rand versehen, per Lanczos (premultipliziert)
verkleinert und mit Mipmaps importiert.

| Datei | Motiv / Zweck | Laufzeitgröße | Anzeige / Verwendung | Original unter `source/` |
|---|---|---|---|---|
| `exhaust_small.png` | Mittelgroße Abgaswolke; flimmert direkt an der Düse (`JetpackFx/Flame`) | 160 × 152 px | ca. 35 lokale px (≈ 11 px im Spiel) | `exhaust_small_original.png` (281 × 270; `AbgasMini.png`) |
| `exhaust_tiny.png` | Kleine Abgaswolke, leicht versetzt vor der Düse (`JetpackFx/FlameInner`) | 96 × 108 px | ca. 25 lokale px (≈ 8 px im Spiel) | `exhaust_tiny_original.png` (146 × 163; `AbgasMini2.png`) |
| `exhaust_1.png` | Große Abgaswolke als fortlaufender Rauchschweif (`JetpackFx/Smoke`, `CPUParticles2D`) | 256 × 272 px | ca. 12–22 lokale px pro Partikel, verblasst | `exhaust_1_original.png` (462 × 486; `Abgas1.png`) |
| `exhaust_2.png` | Große diagonale Abgaswolke als Burst beim Flap (`JetpackFx/SmokeBurst`, `CPUParticles2D`) | 256 × 256 px | ca. 16–28 lokale px pro Partikel, verblasst | `exhaust_2_original.png` (607 × 608; `Abgas2.png`) |

- **Austrittspunkt:** `JetpackFx` sitzt am Düsenausgang links unten am
  Jetpack (`position = Vector2(-78, 68)` in Texturkoordinaten des
  256-px-Sprites). Die Partikel strömen nach links unten weg
  (`direction = Vector2(-1, 0.45)`), mit Farbverlauf nach transparent.
- **Hinter Fill:** Alle Effekt-Nodes liegen mit `show_behind_parent = true`
  und `z_index = 0` hinter dem Fill-Sprite, sodass die Abgase den
  gezeichneten Jetpack nicht verdecken und trotzdem über dem Hintergrund
  sichtbar bleiben.
- **Nur Handzeichnungen:** Die Abgase kommen vollständig aus den vier
  Handzeichnungen (`test_minigame_animations` prüft die Texturen).

## Lemon Jump – handgezeichnete Sprites

| Datei | Motiv / Zweck | Laufzeitgröße | Anzeige im Spiel | Original unter `source/` |
|---|---|---|---|---|
| `platform_static.png` | Wiesen-/Grasplattform mit Blumen (statisch) | 512 × 103 px | ca. 182 × 37 px | `platform_static_original.png` (1337 × 276) |
| `platform_moving.png` | Weiße Wolkenplattform (bewegt sich horizontal, begehbar) | 512 × 92 px | ca. 184 × 33 px | `platform_moving_original.png` (1327 × 244) |
| `platform_breakable.png` | Angerissene Grasplattform (zerbricht nach einem Sprung) | 512 × 100 px | ca. 182 × 36 px | `platform_breakable_original.png` (1269 × 222) |
| `platform_breakable_broken.png` | Auseinandergebrochene Grasplattform, komplette Zeichnung mit beiden Hälften (Bruchmoment vor dem Verschwinden) | 512 × 122 px | ca. 182 × 43 px (gleiche Breite wie `platform_breakable.png`) | `platform_breakable_broken_original.png` (1190 × 270; `assets/scan/scan0006/Zerbrochene_platform.png`) |
| `platform_extra_pink.png` | Gerade rosa Trampolinplattform (Ruhezustand, stärkerer Sprung) | 512 × 62 px | ca. 182 × 22 px | `platform_extra_pink_original.png` (1335 × 169) |
| `platform_spring.png` | Gebogene rosa Trampolinplattform (Aufprall- und Rückschwungphase) | 512 × 149 px | ca. 178 × 35 px (vertikal gestaucht) | `platform_spring_original.png` (1336 × 393) |
| `star_pickup.png` | Gelber Sammelstern (+2 Punkte) | 192 × 230 px | 38 × 46 px | `star_pickup_original.png` (331 × 393) |
| `pickup_lemon.png` | Bonuszitrone (+4 Punkte, seltener als der Stern); wird auch in Fill Flight als Bonuszitrone verwendet | 96 × 185 px | 28 × 54 px (Lemon Jump) bzw. ca. 27 × 52 px (Fill Flight) | `pickup_lemon_original.png` (185 × 343) |
| `butterfly.png` | Pinker Schmetterling, flattert als Garten-Deko im Hintergrund (`ButterflyDecor.gd`) | 192 × 171 px | 42 × 37 px bzw. 34 × 30 px | `butterfly_original.png` (583 × 516) |

- **Plattformen:** `JumpPlatform.gd` zeichnet die Plattformtypen als
  Texturen (`texture_filter = LINEARE FILTERUNG MIT MIPMAPS`). Kollision ist
  die 168 × 24 px große, einseitige Plattform; die obere Kante ist die
  begehbare Fläche.
- **Zerbrechliche Plattform:** Die angerissene Grasplattform ist
  `platform_breakable.png`. Die komplette Zeichnung
  `assets/scan/scan0006/Zerbrochene_platform.png` (beide Hälften samt Lücke)
  ist die Bruchfassung `platform_breakable_broken.png` (Original
  `source/platform_breakable_broken_original.png`, 1190 × 270). Sie wurde
  unverändert (nicht gedreht, nicht geteilt) auf 504 px Inhaltsbreite
  (512 px mit 4 px Rand) per Lanczos skaliert und wird in derselben Breite
  wie die ganze Plattform gezeichnet, auf deren Mittelhöhe. Landet Fill auf
  der zerbrechlichen Plattform, wird die Kollision deaktiviert, `mg_break`
  gespielt und die Bruchfassung erscheint mit einem kleinen Blitz. Sie bleibt
  kurz sichtbar (0,24 s) und löst sich dann über 0,42 s mit dem Shader
  `assets/shaders/break_dissolve.gdshader` auf (goldene leuchtende Kante,
  Funken, leichtes Kippen und Absinken), bevor sie entfernt wird
  (`JumpPlatform._play_break_apart()`). `check_lemon_jump.gd` prüft
  Bruch-Asset, Shader und Ablauf.
- **Trampolin (Federplattform):** Im Ruhezustand zeigt sie die gerade rosa
  Plattform (`platform_extra_pink.png`). Landet Fill darauf, läuft die
  Bounce-Animation ab: `platform_spring.png` (nach unten gewölbt) →
  `platform_extra_pink.png` (flach) → `platform_spring.png` um 180° gedreht
  (nach oben gewölbt, Rückschwung) → `platform_extra_pink.png` (Ruhezustand).
  Der Sprung bleibt der stärkere Feder-Sprung.
- **Sammelstern & Bonuszitrone:** `PickupStar.gd` nutzt `star_pickup.png`,
  `PickupLemon.gd` nutzt `pickup_lemon.png` (auf nicht zerbrechlichen
  Plattformen: 58 % Stern, 14 % Zitrone; Zitrone = +4 Punkte, Sound
  `mg_lemon`).
- **Keine Deko-Wolken:** Die Wolke ist ausschließlich die begehbare
  bewegliche Plattform; im Hintergrund driften keine wolkenförmigen
  Nicht-Plattformen (alle sichtbaren Plattformen sind benutzbar). Die
  gerade rosa Plattform ist als `platform_extra_pink.png` eingebaut; ihr
  Original liegt weiterhin unter `source/platform_extra_pink_original.png`.
- **Schmetterling:** `ButterflyDecor.gd` zeichnet zwei flatternde
  `butterfly.png` im `Background/Butterflies`-Layer (deutlich als
  Schmetterling erkennbar, keine Plattform); Flügel klappen per
  X-Skalierung, dazu sanftes Schweben.

## Fill Catcher – handgezeichnete Assets

| Datei | Motiv / Zweck | Laufzeitgröße | Anzeige im Spiel | Original unter `source/` |
|---|---|---|---|---|
| `item_lemon.png` | Handgezeichnete Zitrone (+1 Punkt, Sound `mg_catch_lemon`) | 96 × 185 px | ca. 34 × 65 px (bei Radius 24) | `item_lemon_original.png` (185 × 343; identisch mit `pickup_lemon_original.png`) |
| `item_star.png` | Handgezeichneter Stern (+2 Punkte, Sound `mg_catch_star`) | 128 × 128 px | ca. 61 × 61 px (Stern ca. 55 × 45 px, bei Radius 26) | `item_star_original.png` (624 × 518; identisch mit `assets/ui/source/stern_drawn_original.png`) |
| `item_obstacle.png` | Bombe als Stachel-Hindernis (Abzug von einem Leben, Sound `mg_hit`) | 128 × 176 px | ca. 53 × 73 px (bei Radius 28) | `item_obstacle_original.png` (437 × 600) |
| `item_golden.png` | Goldene Spezialzitrone mit Krone (+5 Punkte und +1 Leben, Sound `mg_golden`) | 128 × 161 px | ca. 58 × 73 px (bei Radius 27) | `item_golden_original.png` (350 × 446) |
| `item_clock.png` | Zeituhr (+2 Sekunden Extrazeit und +1 Punkt, Sound `mg_time`; 12 % der Spawns nach 1,5 s) | 128 × 128 px | ca. 65 × 65 px (bei Radius 26) | `item_clock_original.png` (299 × 289; identisch mit `assets/ui/source/uhr_drawn_original.png`) |
| `item_clock_rare.png` | Seltene Zeituhr (+10 Sekunden Extrazeit und +1 Punkt, Sound `mg_time`; 3 % der Spawns nach 5 s) | 128 × 166 px | ca. 56 × 73 px (bei Radius 27) | `item_clock_rare_original.png` (591 × 779; `uhrDante.png` aus `assets/scan/scan0008`) |
| `heart_full.png` | Volles Leben (HUD-Herz, gezeichnet von `HeartArt.gd`) | 96 × 88 px | 22 × 20 px | `heart_full_original.png` (341 × 312) |
| `heart_empty.png` | Verlorenes Leben (HUD-Herz, leerer Umriss) | 96 × 88 px | 22 × 20 px | `heart_empty_original.png` (345 × 319) |

- **Zitrone & Stern:** `item_lemon.png` (dieselbe Zeichnung wie
  `pickup_lemon.png` in Lemon Jump/Fill Flight) und `item_star.png`
  (dieselbe Zeichnung wie `assets/ui/icon_stern_gezeichnet.png`) zeichnet
  `FallingItem.gd` für `Kind.LEMON`/`Kind.STAR`.
- **Hindernis (Bombe):** Die gezeichnete Bombe ist in **Fill Catcher** das
  Hindernis (`Kind.OBSTACLE` in `FallingItem.gd`); beim Fangen gibt es
  −1 Leben, roten Treffer-Blitz und Screenshake.
- **Goldene Zitrone:** `item_golden.png` ist in `FallingItem.gd` die
  goldene Zitrone (`Kind.GOLDEN`) mit stärkerem goldenem Lichthof;
  +5 Punkte und +1 Leben.
- **Zeituhr:** `item_clock.png` ist eine handgezeichnete Uhr (dieselbe Zeichnung wie das Bildbibliotheks-Motiv
  „Uhr“; Original unter `source/item_clock_original.png` bzw.
  `assets/ui/source/uhr_drawn_original.png`, 299 × 289 px). Sie wird in
  `FallingItem.gd` als `Kind.CLOCK` gezeichnet und erscheint in Fill Catcher
  regelmäßig als fallendes Item (12 % der Spawns nach 1,5 s Spielzeit). Beim
  Fangen gibt sie +2 Sekunden Extrazeit, +1 Punkt, einen warmen Lichthof, die
  schwebende Meldung „Zeit +2“, einen pulsierenden Zeit-Zähler und den Sound
  `mg_time`; der Zeitbalken wächst mit der verlängerten Restzeit.
- **Seltene Zeituhr:** `item_clock_rare.png` ist die zweite handgezeichnete
  Uhr, gezeichnet von Dante Filippello (© 2026 Dante Filippello,
  CC BY-NC-SA 4.0; `uhrDante.png`, oval mit grünem Rand und violettem Zifferblatt;
  Original unter `source/item_clock_rare_original.png`). Sie fällt in
  `FallingItem.gd` als `Kind.RARE_CLOCK` selten (3 % der Spawns nach 5 s
  Spielzeit), gibt beim Fangen +10 Sekunden Extrazeit, +1 Punkt, einen
  violetten Lichthof, die Meldungen „Zeit +10“ und „Seltene Uhr!“, einen
  etwas stärkeren Partikel-Burst sowie denselben Sound `mg_time`; der
  Zeitbalken wächst mit.
- **Herzen:** `HeartArt.gd` zeichnet `heart_full.png` bzw. `heart_empty.png`;
  die Lebensanzeige zeigt drei
  Herzen (22 × 20 px, linear mit Mipmaps).
- **Spielerfigur:** Fill steht in der handgezeichneten Fängerpose
  `assets/mascot/fill_catch.png` (Korb über dem Kopf; 256 × 256 px, Inhalt
  240 px hoch, 8 px unterer Rand; Original
  `assets/mascot/source/fill_catch_drawn_original.png`). Sie steht in
  `FillCatcher.gd`/`.tscn`, in der Vorschau `GameHowTo.gd` und im
  Fill-Catcher-Hub-Cover `covers/fill_catcher.png`.
- Münze, Zitrone, Stern, goldene Zitrone, beide Zeituhren und Bombe werden
  in `FallingItem.gd` linear mit Mipmaps gezeichnet.

## Karo-Himmel und Boden (austauschbar)

Die Mini-Games haben keine Hintergrundbilder. Den Karopapier-Himmel mit
Tageszeiten zeichnet `src/minigames/shared/paper_sky.gd`
(Shader `assets/shaders/game_paper.gdshader`), den Boden
`src/minigames/shared/paper_ground.gd`. Liegt hier eine der folgenden Dateien,
nimmt das Spiel automatisch die Zeichnung (`MinigameArt.custom()`); sonst
bleibt die Code-Fassung.

| Datei | Was | Quellgröße (ideal) | Hinweise |
|---|---|---|---|
| `flight_ground.png` | Boden von Fill Flight (Wiese/Erde) | 2048 × 256 px | wird auf 96 px Höhe skaliert und waagerecht gekachelt; linker und rechter Rand müssen zusammenpassen; die oberen ca. 22 % sind für Grashalme über der Aufprall-Linie |
| `sky_sun.png` | Sonne | 400 × 400 px | transparent, wird ca. 130 px groß gezeigt |
| `sky_moon.png` | Mond | 300 × 300 px | transparent, ca. 100 px |
| `sky_star.png` | Funkel-Stern am Nachthimmel | 64 × 64 px | transparent, ca. 15–20 px; nicht wie die Sammel-Sterne |
| `catcher_counter.png` | Theke von Fill Catcher | 1024 × 96 px | auf 46 px Höhe skaliert und gekachelt |

Herkunft und Lizenz bitte wie bei den anderen Zeichnungen in
`ASSET_PROVENANCE.md` eintragen.
