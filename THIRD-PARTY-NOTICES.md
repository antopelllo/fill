# Third-Party Notices – Fill

Der **Quellcode, die eigene Pixelart, die Handzeichnungen und die Texte**
stehen unter der **MIT-Lizenz** (siehe `LICENSE`). Die mit Recraft erstellten
Kunst-Assets (die verbliebenen Wasserfarben-Fill-Posen, Home-Bühnen,
Führerschein- und Zertifikatsbilder, Welt-Requisiten) stehen unter der
**Fill Art License 1.0**
(`LICENSES/FILL-ART-LICENSE-1.0.txt`). Diese Lizenz erlaubt Nutzung,
Bearbeitung, Weitergabe und kommerzielle Nutzung, untersagt aber das Training
von KI-Modellen mit den Assets. Die vollständige Dateiliste, Modelle und
Generierungsdaten stehen in `LICENSES/ART-ASSETS.md`; eine Kurzübersicht in
`NOTICE`.

Vom Projektauftraggeber gelieferte Aquarelle (`assets/ui/home/limonadenstand.png`
und die Wasserfarben-Referenz der Fill-Posen) sind **nicht automatisch** Teil
der FAL; dafür gilt die separate Freigabe in `ASSET_PROVENANCE.md`.

Die folgenden Bestandteile gehören Dritten und stehen unter eigenen Lizenzen.

## Im Repository enthalten

| Bestandteil | Ort | Lizenz | Hinweis |
|---|---|---|---|
| Godot Engine (Builds) | `project.godot`, `build/` | MIT | Copyright Godot Engine contributors; Lizenz: `LICENSES/MIT-Godot.txt` |
| Noto Sans, Noto Sans Math, Noto Sans Symbols 2 | `assets/fonts/` | SIL OFL 1.1 | Copyright The Noto Project Authors; Volltext: `LICENSES/OFL-1.1.txt` |
| fill_tts.js (gebündelte Browser-Brücke) | `assets/tts/web/` | MIT | ONNX Runtime Web, piper-tts-web, piper-wasm, Piper; Hinweise am Datei-Ende, `LICENSES/MIT-WebTTS.txt` |
| Tierstimmen | `assets/audio/animals/` | CC0 1.0, Public Domain, CC BY 3.0, CC BY 4.0 | Quellen, Urheber und Lizenzen: `LICENSES/ANIMAL-SOUNDS.md`, maschinenlesbar: `data/animal_sounds.json` |
| Geräusche | `assets/audio/sounds/` | CC0 1.0 | Quellen und Lizenzen: `LICENSES/SOUNDS.md`, maschinenlesbar: `data/animal_sounds.json` |
| Wimmel-Suchgeräusche | `assets/audio/wimmel/` (9 weitere Töne aus `animals/` und `sounds/` wiederverwendet) | CC0 1.0, CC BY-SA 3.0, CC BY-SA 4.0, Public Domain | Quellen, Urheber, Bearbeitung und Lizenz pro Datei: `LICENSES/WIMMEL_SOUNDS.md` |
| Recraft-basierte Kunst-Assets | `assets/mascot/` (nur die verbliebenen FAL-Posen), `assets/ui/home/`, `assets/ui/fuehrerschein/`, `assets/ui/minigames/`, `assets/wimmel/` | Fill Art License 1.0 | Dateiliste: `LICENSES/ART-ASSETS.md`; Nutzung/Weitergabe erlaubt, kein KI-Training |

Die eigene Lern-Musik „Fill's Lernzeit“ ist keine Fremdkomponente. Sie ist
eine vollständig synthetische Eigenproduktion und steht unter **MIT**
(`LICENSES/MUSIC.md`, `assets/audio/music/LICENSE`).

## Recraft-basierte Kunst-Assets

Die Wasserfarben-Fill-Posen (außer den drei seit 22.12.2026 handgezeichneten
Posen `fill_cheer`, `fill_idle`, `fill_back`), Home-Bühnen,
Führerschein- und Zertifikatsbilder, die Welt-Requisiten, die drei
Mini-Game-Hintergründe sowie die fünf Wimmel-Szenen
(„Am Hafen“, „Wald und Wiese“, „Unsere Stadt“, „Wasser, Energie und Klima“,
„Medienwerkstatt“; Recraft `image_edit` mit `nano_banana_pro_4k`) wurden im
Dezember 2026 mit **Recraft** auf einem **Basic-/Paid-Plan** erstellt. Die zusätzlichen
Fill-Posen für Fill Flight und Lemon Jump sind Recraft-`image_edit`-Ableitungen
der bestehenden Fill-Serie. Nach den Recraft-Bedingungen besitzt das
Projekt die damit erzeugten Assets und darf sie kommerziell nutzen; die
Assets dürfen aber **nicht zum Training von KI-Modellen** verwendet werden.
Diese Bedingung wird mit der Fill Art License 1.0 weitergegeben.

- Vollständiger Lizenztext: `LICENSES/FILL-ART-LICENSE-1.0.txt`
- Dateiliste, Modelle, Generierungsdaten und KI-Transparenz:
  `LICENSES/ART-ASSETS.md`
- Herkunft und Credit-Nachweis: `ASSET_PROVENANCE.md`
- Recraft ist eine Marke von Recraft, Inc.; die Nennung dient nur der
  Attribution und impliziert keine Partnerschaft.

## Tierstimmen

17 Aufnahmen liegen in `assets/audio/animals/`: 14 unter **CC0 1.0**, eine
unter **Public Domain**, eine unter **CC BY 3.0** (Schwein, Urheber „erdie“)
und eine unter **CC BY 4.0** (Affe, British Library). Die CC-BY-Aufnahmen
werden mit Urheber und Lizenz-URL genannt; die Bearbeitung (Ausschnitt, mono,
normiert, OGG Vorbis) ist dokumentiert. Die MIT-Lizenz des Quellcodes bleibt
unberührt; die Kunst-Assets stehen unter der Fill Art License 1.0. Vollständige Tabelle: `LICENSES/ANIMAL-SOUNDS.md`; maschinenlesbar:
`data/animal_sounds.json`.

## Geräusche

18 weitere Aufnahmen liegen in `assets/audio/sounds/` (Fahrzeuge, Berufe,
Natur und Alltag: u. a. Auto, Fahrrad, Schiff, Feuerwehr-Sirene, Traktor,
Flugzeug, Gewitter, Regen, Wind, Handy, Uhr, Schlüssel, Kanne, Ball, Radio,
Haus-Klingel, Computer-Tastatur und Herzschlag). Alle stehen unter
**CC0 1.0**; Urheber müssen nicht genannt werden. Quellen, Titel und
Bearbeitung: `LICENSES/SOUNDS.md`; maschinenlesbar:
`data/animal_sounds.json`.

## Wimmel-Suchgeräusche (Hörsuche)

Für die Hörsuche in Fills Wimmelwelt liegen 16 neue Aufnahmen unter
`assets/audio/wimmel/`; neun weitere Töne werden aus `assets/audio/animals/`
und `assets/audio/sounds/` wiederverwendet. 13 neue Dateien stammen von
**BigSoundBank.com** und stehen unter **CC0 1.0**. Drei neue Dateien stammen
von **Wikimedia Commons**:

- `wimmel_buntspecht.ogg`: „Great Spotted Woodpecker drum.ogg“ von
  **T.Voekler**, **CC BY-SA 3.0** (bearbeitet; Datei unter CC BY-SA 3.0).
- `wimmel_rehe.ogg`: „Male roe deer growl.ogg“ von **1bumer**,
  **CC BY-SA 4.0** (bearbeitet; Datei unter CC BY-SA 4.0).
- `wimmel_schulglocke.ogg`: „Old school bell 4.ogg“ von **ezwa**
  (PDSounds Nr. 691), **Public Domain**.

Die übrigen 13 neuen Dateien sind CC0 1.0. Quellen, Urheber, Bearbeitung,
Lizenz-URLs und die Zuordnung zu den fünf Szenen stehen in
`LICENSES/WIMMEL_SOUNDS.md`; die bearbeiteten CC-BY-SA-Dateien stehen unter
derselben Lizenzversion wie ihre Originale.

## Piper-Paket (Web-Release: enthalten; Android: nicht; Linux: optional)

Der **Web-Release** enthält die neuronalen Medium-Stimmen, Piper-WASM und ONNX
Runtime fest. Die Android-APK (inkl. F-Droid) enthält das Paket **nicht** und
nutzt die System-TTS. Für Linux liegt es optional unter `assets/tts/piper/` bzw.
wird mit `tools/fetch_piper.sh` installiert. Wegen **espeak-ng (GPLv3+)** gilt
für den Web-Release:

- GPLv3-Text: `LICENSES/GPL-3.0.txt`
- Quellenangebot: `LICENSES/SOURCE-OFFER.md` (wird als `SOURCE-OFFER.md` in den
  Web-Build kopiert)
- keine Zusatzbeschränkungen; Quellen der exakten Versionen sind dort genannt.

Im Paket enthalten:

- **Piper-Engine** (MIT, Copyright 2022 Michael Hansen; `LICENSES/MIT-Piper.txt`)
  und **ONNX Runtime** (MIT, Microsoft) liegen ebenfalls im Paket.
- **espeak-ng** (in Piper-Binaries und `piper_phonemize.wasm`): **GPLv3+**.
  Wer ein Paket mit diesen Dateien weitergibt, muss die GPLv3-Pflichten erfüllen
  (Lizenztext beilegen, Quelle nennen, keine Zusatzbeschränkungen).
  Volltext: `LICENSES/GPL-3.0.txt`; Quelle: https://github.com/espeak-ng/espeak-ng
- **libtashkeel_model.ort** (nur Arabisch) wird von Fill nicht genutzt; beim
  Installieren entfernen oder Lizenz separat prüfen.

- **Stimmen im Web-Build:** `de_DE-thorsten-medium` (Thorsten-Voice, Datensatz
  CC0) und `en_GB-cori-medium` (Cori Samuel, Hi-Fi TTS, **CC BY 4.0**, NVIDIA
  Corporation; Namensnennung siehe `LICENSES/TTS-VOICES.md`).
  Stimmen-Repository MIT; Model Cards unter `assets/tts/piper/`.
  Die optionalen Linux-High-Stimmen `de_DE-thorsten-high` (CC0) und
  `en_GB-cori-high` (LibriVox, public domain) sind **nicht** Teil des
  Web-Builds.

Der Fill-Quellcode bleibt MIT; der Web-Release ist als Kombination
„MIT + GPLv3 (espeak-ng)“ gekennzeichnet. `FILL_NO_PIPER=1 tools/build_web.sh`
erzeugt einen rein permissiven Web-Build ohne GPL (nur Browser-Stimme). Die
Android-APK bleibt ohne GPL und nutzt die System-TTS; siehe `fdroid/README.md`.

## Nicht mehr enthalten

- `en_GB-southern_english_female-low` (CC-BY-SA 4.0) wurde durch
  `en_GB-cori-high` (public domain) ersetzt.
- Referenz-/Mockup-Bilder (`beispiel bilder/`) und Screenshots
  (`bug screenshots/`) sind keine App-Assets und werden nicht exportiert.

## Marken

Die Lizenz gewährt keine Markenrechte. „Fill“, „FillMath“, „FillDeutsch“,
„FillEnglish“, „FillCode“ sowie die Namen der Mini-Games sind nicht Teil der
Lizenz. Das Mini-Game heißt seit dem 18.11.2026 **„Fill Flight“** (vorher
„Flappy Fill“); der frühere Name ist aus Spielnamen, UI, Szenen und Pfaden
entfernt. Nur der einmalige Migrationsschlüssel in `SaveManager._migrate_data()`
nennt ihn noch, um alte Highscores von `flappy_fill` nach `fill_flight` zu
übernehmen. Eine Markenrecherche für „Fill“ selbst wurde nicht
durchgeführt und wird vor einer kommerziellen Veröffentlichung empfohlen.

## Herkunft der Medien

- `assets/ui/animals/`, `assets/ui/pictures/`, `assets/ui/place/`,
  `assets/alt/ui/subjects/`, `assets/ui/profile/`: eigene Pixelart, mit Aseprite
  bzw. deterministischen Pillow-Skripten erstellt; die `.aseprite`-Quellen
  liegen, soweit vorhanden, daneben. Die Schneemann-Puzzle-Teile unter
  `assets/ui/place/snowman/` und die Organe-Teile
  `assets/ui/place/organs/{brain,heart,lungs,stomach}.png` sind seit 22.12.2026
  handgezeichnete Zeichnungen des Projektauftraggebers (MIT; Originale unter
  `assets/ui/source/`).
- `assets/mascot/**`: Die verbliebenen Wasserfarben-Posen (`fill_wave`,
  `fill_sad`, `fill_thinking`, `fill_sign`, `fill_point`), die Mini-Game-Posen
  (`fill_flight`, `fill_run_side`, `fill_jump_side`), ihre
  `.aseprite`/`.json`-Quellen und die archivierten Altfassungen unter
  `assets/alt/mascot/**` stehen unter **Fill Art License 1.0**. Die drei
  handgezeichneten Posen `fill_cheer`, `fill_idle` und `fill_back` (samt
  `hd/`), ihre Originale unter `assets/mascot/source/*_drawn_original.png`
  und `assets/ui/home/fill_standard_drawn.png` sind eigene Zeichnungen des
  Projektauftraggebers unter **MIT**. Die Recraft-basierten
  Home-/Führerschein-Assets stehen unter **Fill Art License 1.0**; Dateiliste
  und Herkunft in `LICENSES/ART-ASSETS.md` und `ASSET_PROVENANCE.md`.
- `assets/ui/icon_app_192.png` ist die 192-px-Exportversion von
  `icon_app.aseprite` (Launcher-Icon).
- `assets/ui/animals/pinguin.png`: in Aseprite neu gezeichnet (10-Farben-
  Palette, `.aseprite`-Quelle daneben). Ein PixelLab-Entwurf diente nur als
  Vorlage und ist nicht enthalten.
- `assets/alt/ui/subjects/*.png`: frühere Fächer-Kacheln (Buch, Chip, Abakus,
  Sprechblasen, Globus, Kopfhörer), in Aseprite neu gezeichnet (140×140 px,
  70×70-Quellen); app-weit durch die Wasserfarben-Icons aus dem Hauptmenü
  ersetzt.
- `assets/audio/`: Tierstimmen (17 Dateien, Herkunft und Lizenzen siehe
  `LICENSES/ANIMAL-SOUNDS.md`) und Geräusche (18 Dateien, siehe
  `LICENSES/SOUNDS.md`); alle übrigen Soundeffekte werden prozedural in
  `SFXManager.gd` erzeugt (keine weiteren Fremd-Samples).
- Schriften: Noto Sans/Math/Symbols, OFL 1.1 (siehe oben).
- `beispiel bilder/`, `bug screenshots/`: keine App-Assets; per `.gitignore`
  und Exportfilter ausgeschlossen.
- Lehrtexte und Aufgaben: eigene Formulierungen. Marken-Check:
  `python3 tools/check_brands.py` (0 Treffer); „apple“ in FillEnglish ist die
  Frucht, keine Marke.
- Die Bestätigung der Eigenproduktion durch die Autorin/den Autor bleibt
  erforderlich; die `.aseprite`-Quellen dienen als Nachweis.
