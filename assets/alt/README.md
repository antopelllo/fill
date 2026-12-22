# Altbestand / nicht mehr genutzte Assets

Dieser Ordner ist ein Archiv. Alle Dateien hier sind **nicht im Spiel**
referenziert und werden weder von Godot importiert (`.gdignore`) noch
exportiert (`assets/alt/*` in `export_presets.cfg`). Die ursprüngliche
Ordnerstruktur unterhalb von `assets/` bleibt erhalten, damit eine Datei
leicht zurückgeholt werden kann.

**Stand:** 22.12.2026

## Verschobene Gruppen

| Ursprünglicher Pfad | Inhalt |
|---|---|
| `ui/home/` | Frühere Home-Bühnen und Platzhalter (`garden_bg.png`, `garden_foreground.png`, `garden_bg_watercolor.webp`, `home_bg_garden2.png`, `home_bg_garden.webp`, `home_bg_garden_baked.webp`), alte Orts-Icons (`location_*.png`), alte flache Fächer-Icons (`icons/*.png`), nicht verwendete animierte Alternativen (`icons/animated/code.png`, `code_gear.png`), alte Welt-Requisiten und -Layer (`world/button_*.png`, `world/plate_*.png`, `world/shadow_*.png`, `world/foreground_*.png`, `world/nail_iron.png`) sowie der komplette frühere Kandidatenordner `candidates/` |
| `ui/fuehrerschein/` | Frühere Hintergründe (`background_code.webp`, `background_medien.webp`), nicht aktiver CTA (`cta_button.png`), altes `play.png`, `node_done.png` sowie die alten Platzhalter `stamp_done.png` und `certificate_bg.png` |
| `ui/lessons/source/` | Verworfener Entwurf `lesson_room_recraft_b.webp` |
| `ui/icon_gamepad.*` | Früheres Pixelart-Spielpad-Icon samt `.aseprite`- und `.pxo`-Quelle; ersetzt durch `ui/icon_gamepad_gezeichnet.png` |
| `ui/logo_fill.*` | Nicht mehr verwendetes altes Fill-Logo samt `.aseprite`-Quelle |
| `ui/subjects/` | Die früheren Pixelart-Fächer-Kacheln (`subject_*.png`) samt `.aseprite`-Quellen und `subject_base.aseprite`; app-weit ersetzt durch die Wasserfarben-Fächer-Icons aus dem Hauptmenü (`ui/home/icons/animated/*.png`) |
| `ui/icon_math.*`, `ui/icon_deutsch.*`, `ui/icon_english.*`, `ui/icon_code.*`, `ui/icon_sachunterricht.*`, `ui/icon_medienkompetenz.*` | Frühere Pixelart-Fächer-Icons der Klassenauswahl/Lektionsansichten samt `.aseprite`-Quellen; ersetzt durch dieselben Wasserfarben-Fächer-Icons aus dem Hauptmenü |
| `ui/icon_coin.aseprite` | Quelle der früheren Pixelart-Münze; ersetzt durch die handgezeichnete Münze (`ui/icon_coin.png`) mit Original unter `ui/minigames/sprites/source/coin_drawn_original.png` |
| `ui/home/icons/animated/source/code-*`, `code_gear-*` | Rohquellen und Freisteller der bereits archivierten, nicht verwendeten Icon-Alternativen `icons/animated/code.png` und `code_gear.png` |
| `ui/source/ball_pixel_original.png` | Original des früheren Pixelart-Balls; ersetzt durch den handgezeichneten Tennisball (`ui/pictures/dinge/ball.png`) |
| `ui/icon_check.png`, `ui/icon_cross.png`, `ui/icon_play.png`, `ui/icon_play_white.png`, `ui/icon_lock.png`, `ui/icon_herz_gezeichnet.png`, `ui/icon_wiederholen_gezeichnet.png` | Frühere Pixelart- bzw. Recraft-Icons; ersetzt durch die Handzeichnungen vom 21.12.2026 (`Richtig_icon`, `Falsch_icon`, `Play_schwarz`, `Play_umriss`, `Schloss`, `Herz_umgedreht`, `Wiederholen_blau`) |
| `ui/home/icons/animated/{deutsch,englisch,mathe,sach,medien,code_small}.png` und `ui/home/icons/animated/source/{deutsch,englisch,mathe,sach,medien,code_laptop}-{raw,cut}.*` | Frühere Recraft-Wasserfarben-Fächer-Icons und ihre Rohquellen; ersetzt durch die handgezeichneten Fächer-Icons (Deutsch: Buch, Englisch: Erde+Sprechblase, Mathe: Abakus, Sachunterricht: Lupe+Blatt, Medien: Kamera, Code: Laptop) |
| `ui/home/ornament_leaf.png` | Früheres Pixelart-Blattornament; ersetzt durch die handgezeichnete Blattzeichnung (128×128) |
| `ui/pictures/schule/buch.png`, `ui/pictures/dinge/uhr.png`, `ui/pictures/dinge/schluessel.png`, `ui/pictures/medien/handy.png`, `ui/pictures/medien/radio.png` | Frühere Pixelart-Motive der Bildbibliothek; ersetzt durch die Handzeichnungen (96×96); die `.aseprite`-Quellen bleiben als Pixelart-Dokumentation im aktiven Baum |
| `ui/fuehrerschein/icons/{bug,chat,clock,copyright,flag,heart,key,loop,magnifier}.png`, `ui/fuehrerschein/badges/{check,lock}.png`, `ui/fuehrerschein/decor/{flag_finish,leaf_sprig}.png` | Frühere Pillow-/Recraft-Assets des Führerscheins; ersetzt durch Handzeichnungen bzw. die Kombination `Fahne_schraeg`+`Wiese` (Prüfungsflagge) und drei `Blatt`-Kopien (Blattzweig) |
| `ui/stickers/` (39 geänderte PNGs) | Frühere Fassungen der Mathe-, Deutsch-, Englisch-, Sachunterrichts-, Medien- und Code-Sticker (Fach-, Meister- und Code-Sterne-Sticker); neu komponiert mit den handgezeichneten Motiven bzw. `Mathe_Trophaee`, `Kamera_Trophaee`, `radio_Trophaee` und dem handgezeichneten Laptop |
| `ui/source/icon_wiederholen_gezeichnet_recraft.jpg` | Rohquelle des früheren Recraft-Wiederholen-Icons; ersetzt durch die Handzeichnung `Wiederholen_blau` |
| `mascot/fill_cheer.png`, `mascot/fill_idle.png`, `mascot/fill_back.png` sowie `mascot/hd/*` und die zugehörigen `.aseprite`-/`.json`-Quellen | Frühere Recraft-Wasserfarben-Posen (256/512 px); ersetzt durch die handgezeichneten Fill-Posen vom 22.12.2026 (MIT) unter denselben Pfaden |
| `ui/home/fill_cheer_watercolor.png`, `ui/home/home_bg_garden_mainmenu_baked.webp`, `ui/home/home_bg_garden_mainmenu_bleed.webp` | Frühere Home-Cheer-Pose (Recraft) und die alten Fassungen der Hauptmenü-Bühne mit Recraft-Fill; neu gebacken mit handgezeichneter Standard-Pose (MIT) |
| `ui/place/snowman/{arms,ball_bottom,ball_middle,head,hat,nose}.png` | Frühere deterministisch mit `tools/generate_place_assets.py` erzeugte Schneemann-Puzzle-Teile; ersetzt durch die handgezeichneten Teile vom 22.12.2026 (MIT, Originale unter `ui/source/schneemann_*_drawn_original.png`); das Board `board_snowman.png` bleibt aktiv |
| `ui/place/organs/{brain,heart,lungs,stomach}.png` | Frühere deterministisch mit `tools/generate_place_assets.py` erzeugte Organe-Puzzle-Teile (Gehirn, Herz, Lunge, Magen); ersetzt durch die handgezeichneten Teile vom 22.12.2026 (MIT, Originale unter `ui/source/organ_*_drawn_original.png`); Board `board_organs.png` und Darm `intestines.png` bleiben aktiv |

## Was bewusst im aktiven Baum bleibt

- Alle Assets, die von Szenen, Skripten, Autoloads, Datenkatalogen, Tests oder
  Build-Skripten geladen werden.
- Arbeits- und Quellstände, die zur Pflege oder Reproduktion aktiver Assets
  gebraucht werden: `.aseprite`-/`.json`-Quellen, `source/`-Ordner sowie die
  Eingaben der aktiven Home- und Führerschein-Generatoren (z. B.
  `ui/home/home_bg_garden_mainmenu.webp`, `ui/home/limonadenstand.png`,
  `ui/home/fill_standard_drawn.png`, `ui/home/world/cta_weiter.png`).
- Der lesbare Avatar-Katalog (`ui/profile/avatars/index.html` und `catalog/`).

## Wiederherstellen

Datei aus `assets/alt/<pfad>` zurück nach `assets/<pfad>` verschieben, bei
Bedarf die zugehörige `.import`-Datei mitnehmen und den Exportfilter in
`export_presets.cfg` anpassen. Vor dem Entfernen aus dem Archiv prüfen, ob
die Datei im Spiel oder von einem Werkzeug referenziert wird.
