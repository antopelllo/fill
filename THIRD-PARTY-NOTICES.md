# Third-Party Notices – Fill

Der Quellcode von Fill steht unter der **MIT-Lizenz** (`LICENSE`). Bilder,
eigene Musik und Sounds sowie die Lerninhalte stehen unter
**CC BY-NC-SA 4.0**, © 2026-2027 Antonino Filippello
(`LICENSES/CC-BY-NC-SA-4.0.txt`; Herkunft: `LICENSES/ART-ASSETS.md`;
Kurzübersicht: `NOTICE`).

Die folgenden Bestandteile gehören Dritten und stehen unter eigenen Lizenzen.

## Im Repository enthalten

| Bestandteil | Ort | Lizenz | Hinweis |
|---|---|---|---|
| Godot Engine (Builds) | `project.godot`, `build/` | MIT | Copyright Godot Engine contributors; Lizenz: `LICENSES/MIT-Godot.txt` |
| Noto Sans, Noto Sans Math, Noto Sans Symbols 2 | `assets/fonts/` | SIL OFL 1.1 | Copyright The Noto Project Authors; Volltext: `LICENSES/OFL-1.1.txt` |
| fill_tts.js (gebündelte Browser-Brücke) | `assets/tts/web/` | MIT | ONNX Runtime Web, piper-tts-web, piper-wasm, Piper; Hinweise am Datei-Ende, `LICENSES/MIT-WebTTS.txt` |
| Tierstimmen | `assets/audio/animals/` | CC0 1.0, Public Domain, CC BY 3.0, CC BY 4.0 | Quellen, Urheber und Lizenzen: `LICENSES/ANIMAL-SOUNDS.md`, maschinenlesbar: `data/animal_sounds.json` |
| Geräusche | `assets/audio/sounds/` | CC0 1.0 | Quellen und Lizenzen: `LICENSES/SOUNDS.md`, maschinenlesbar: `data/animal_sounds.json` |
| Wimmel-Suchgeräusche | `assets/audio/wimmel/` (weitere Töne aus `animals/` und `sounds/` wiederverwendet) | CC0 1.0, CC BY-SA 3.0, CC BY-SA 4.0, Public Domain | Quellen, Urheber, Bearbeitung und Lizenz pro Datei: `LICENSES/WIMMEL_SOUNDS.md` |

Die eigene Lern-Musik „Fill's Lernzeit“ ist keine Fremdkomponente. Sie ist
eine vollständig synthetische Eigenproduktion und steht unter
**CC BY-NC-SA 4.0** (`LICENSES/MUSIC.md`, `assets/audio/music/LICENSE`).

## Tierstimmen

17 Aufnahmen liegen in `assets/audio/animals/`: 14 unter **CC0 1.0**, eine
unter **Public Domain**, eine unter **CC BY 3.0** (Schwein, Urheber „erdie“)
und eine unter **CC BY 4.0** (Affe, British Library). Die CC-BY-Aufnahmen
werden mit Urheber und Lizenz-URL genannt; die Bearbeitung (Ausschnitt, mono,
normiert, OGG Vorbis) ist dokumentiert. Die Lizenzen von Code und eigenen
Assets bleiben unberührt. Vollständige Tabelle: `LICENSES/ANIMAL-SOUNDS.md`; maschinenlesbar:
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

Für die Hörsuche in Fills Wimmelwelt liegen 16 Aufnahmen unter
`assets/audio/wimmel/`; weitere Töne werden aus `assets/audio/animals/`
und `assets/audio/sounds/` wiederverwendet. 13 Dateien stammen von
**BigSoundBank.com** und stehen unter **CC0 1.0**. Drei Dateien stammen
von **Wikimedia Commons**:

- `wimmel_buntspecht.ogg`: „Great Spotted Woodpecker drum.ogg“ von
  **T.Voekler**, **CC BY-SA 3.0** (bearbeitet; Datei unter CC BY-SA 3.0).
- `wimmel_rehe.ogg`: „Male roe deer growl.ogg“ von **1bumer**,
  **CC BY-SA 4.0** (bearbeitet; Datei unter CC BY-SA 4.0).
- `wimmel_schulglocke.ogg`: „Old school bell 4.ogg“ von **ezwa**
  (PDSounds Nr. 691), **Public Domain**.

Die übrigen 13 Dateien sind CC0 1.0. Quellen, Urheber, Bearbeitung,
Lizenz-URLs und die Zuordnung zu den Szenen stehen in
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

Der Fill-Quellcode bleibt MIT; der Code des Web-Release ist als Kombination
„MIT + GPLv3 (espeak-ng)“ gekennzeichnet. `FILL_NO_PIPER=1 tools/build_web.sh`
erzeugt einen Web-Build ohne GPL (nur Browser-Stimme). Die
Android-APK bleibt ohne GPL und nutzt die System-TTS; siehe `fdroid/README.md`.

## Nicht Teil der App

- `beispiel bilder/` (Referenz-/Mockup-Bilder) und `bug screenshots/` sind
  keine App-Assets; per `.gitignore` und Exportfilter ausgeschlossen.
- `en_GB-southern_english_female-low` (CC BY-SA 4.0) ist nicht enthalten.

## Marken

Die Lizenz gewährt keine Markenrechte. „Fill“, „FillMath“, „FillDeutsch“,
„FillEnglish“, „FillCode“ sowie die Namen der Mini-Games sind nicht Teil der
Lizenz. Eine Markenrecherche für „Fill“ wurde nicht durchgeführt und wird vor
einer kommerziellen Veröffentlichung empfohlen. Marken-Check der Lehrtexte:
`python3 tools/check_brands.py` („apple“ in FillEnglish ist die Frucht).

## Herkunft der Medien

- Alle Bilder sind eigene Arbeiten unter **CC BY-NC-SA 4.0**
  (© 2026-2027 Antonino Filippello): Handzeichnungen (Fill-Posen, Icons,
  Sticker, Minigame-Sprites, Wimmelwelt-Szenen, Garten), eigene Pixelart mit
  `.aseprite`-Quellen
  (Bildbibliothek, Tiere, Avatare) und im Code bzw. mit Pillow gezeichnete
  Grafiken. Dateiliste und Werkzeuge: `LICENSES/ART-ASSETS.md`,
  `ASSET_PROVENANCE.md`.
- Die fünf Sticker-Motive und die seltene Zeituhr von Dante Filippello: © 2026 Dante Filippello,
  CC BY-NC-SA 4.0.
- `assets/audio/`: Tierstimmen, Geräusche und Wimmel-Suchgeräusche siehe oben;
  eigene Musik und Sounds (CC BY-NC-SA 4.0, `LICENSES/MUSIC.md`); übrige
  Soundeffekte prozedural in `src/autoload/SFXManager.gd`.
- Lehrtexte und Aufgaben: eigene Formulierungen (CC BY-NC-SA 4.0).
