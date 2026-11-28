# Third-Party Notices – Fill

Fill steht unter der **MIT-Lizenz** (siehe `LICENSE`). Das gilt für den
Quellcode und die eigenen Grafiken (`.aseprite`/PNG aus dem Projekt), sofern
nicht anders angegeben. Die folgenden Bestandteile gehören Dritten und stehen
unter eigenen Lizenzen.

## Im Repository enthalten

| Bestandteil | Ort | Lizenz | Hinweis |
|---|---|---|---|
| Godot Engine (Builds) | `project.godot`, `build/` | MIT | Copyright Godot Engine contributors; Lizenz: `LICENSES/MIT-Godot.txt` |
| Noto Sans, Noto Sans Math, Noto Sans Symbols 2 | `assets/fonts/` | SIL OFL 1.1 | Copyright The Noto Project Authors; Volltext: `LICENSES/OFL-1.1.txt` |
| fill_tts.js (gebündelte Browser-Brücke) | `assets/tts/web/` | MIT | ONNX Runtime Web, piper-tts-web, piper-wasm, Piper; Hinweise am Datei-Ende, `LICENSES/MIT-WebTTS.txt` |
| Tierstimmen | `assets/audio/animals/` | CC0 1.0, Public Domain, CC BY 3.0, CC BY 4.0 | Quellen, Urheber und Lizenzen: `LICENSES/ANIMAL-SOUNDS.md`, maschinenlesbar: `data/animal_sounds.json` |

## Tierstimmen

17 Aufnahmen liegen in `assets/audio/animals/`: 14 unter **CC0 1.0**, eine
unter **Public Domain**, eine unter **CC BY 3.0** (Schwein, Urheber „erdie“)
und eine unter **CC BY 4.0** (Affe, British Library). Die CC-BY-Aufnahmen
werden mit Urheber und Lizenz-URL genannt; die Bearbeitung (Ausschnitt, mono,
normiert, OGG Vorbis) ist dokumentiert. Die MIT-Lizenz des Projekts bleibt
unberührt. Vollständige Tabelle: `LICENSES/ANIMAL-SOUNDS.md`; maschinenlesbar:
`data/animal_sounds.json`.

## Piper-Paket (Web-Release: enthalten; Android: nicht; Linux: optional)

Der **Web-Release** enthält die neuronalen Stimmen, Piper-WASM und ONNX Runtime
fest. Die Android-APK (inkl. F-Droid) enthält das Paket **nicht** und nutzt die
System-TTS. Für Linux liegt es optional unter `assets/tts/piper/` bzw. wird mit
`tools/fetch_piper.sh` installiert. Wegen **espeak-ng (GPLv3+)** gilt für den
Web-Release:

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

- **Stimmen:** `de_DE-thorsten-high` (Thorsten-Voice, Datensatz CC0) und
  `en_GB-cori-high` (LibriVox, public domain); Stimmen-Repository MIT.
  Model Cards unter `assets/tts/piper/`.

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

- `assets/ui/`, `assets/mascot/`, `assets/ui/animals/`: Pixelart, im Projekt mit
  Aseprite erstellt; die `.aseprite`-Quelldateien liegen jeweils daneben.
  `assets/ui/icon_app_192.png` ist die 192-px-Exportversion von
  `icon_app.aseprite` (Launcher-Icon).
- `assets/ui/animals/pinguin.png`: in Aseprite neu gezeichnet (10-Farben-
  Palette, `.aseprite`-Quelle daneben). Ein PixelLab-Entwurf diente nur als
  Vorlage und ist nicht enthalten.
- `assets/ui/subjects/*.png`: Fächer-Kacheln (Buch, Chip, Abakus, Sprechblasen,
  Globus, Kopfhörer), in Aseprite neu gezeichnet (140×140 px, 70×70-Quellen).
- `assets/audio/`: Tierstimmen (17 Dateien, Herkunft und Lizenzen siehe
  `LICENSES/ANIMAL-SOUNDS.md`); alle übrigen Soundeffekte werden prozedural in
  `SFXManager.gd` erzeugt (keine weiteren Fremd-Samples).
- Schriften: Noto Sans/Math/Symbols, OFL 1.1 (siehe oben).
- `beispiel bilder/`, `bug screenshots/`: keine App-Assets; per `.gitignore`
  und Exportfilter ausgeschlossen.
- Lehrtexte und Aufgaben: eigene Formulierungen. Marken-Check:
  `python3 tools/check_brands.py` (0 Treffer); „apple“ in FillEnglish ist die
  Frucht, keine Marke.
- Die Bestätigung der Eigenproduktion durch die Autorin/den Autor bleibt
  erforderlich; die `.aseprite`-Quellen dienen als Nachweis.
