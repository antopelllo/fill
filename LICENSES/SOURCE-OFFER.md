# Quellenangebot / Source Offer (GPLv3)

Der **Web-Release** von Fill enthält das optionale Piper-Sprachpaket. Darin sind
GPLv3+-Komponenten enthalten (insbesondere **espeak-ng**). Der Quellcode dieser
Komponenten und der zum Bauen nötige Code werden hier angeboten.

## Enthaltene GPL-Komponenten (Web-Release)

| Komponente | Version | Quelle |
|---|---|---|
| PiPER (MIT, aber mit espeak-ng gebündelt) | 2023.11.14-2 | https://github.com/rhasspy/piper/releases/tag/2023.11.14-2 |
| espeak-ng | 1.52.0.1 | https://github.com/espeak-ng/espeak-ng |
| piper-phonemize | 1.2.0 | https://github.com/rhasspy/piper-phonemize |
| piper-wasm (WASM-Bundle, enthält espeak-ng) | 1.0.0 | https://github.com/diffusion-studio/piper-wasm |
| ONNX Runtime Web | 1.31.1 | https://github.com/microsoft/onnxruntime |

Die GPLv3-Lizenz liegt in `LICENSES/GPL-3.0.txt`.

## Fill-Quellcode

Der vollständige Quellcode von Fill (MIT) inklusive der Build-Skripte
(`tools/build_web.sh`, `tools/fetch_piper.sh`) ist im Fill-Repository
verfügbar. Für den Web-Build werden zusätzlich die oben genannten Quellen
benötigt; die genauen Versionen sind oben genannt.

## Quellenangebot

Der Quellcode der GPL-Komponenten ist über die oben genannten URLs
(Release-Tags/Repositories) verfügbar. Auf Anfrage stellt der Fill-Maintainer
eine Kopie der entsprechenden Quellen bereit (gültig mindestens drei Jahre ab
Auslieferung des jeweiligen Releases). Kontakt: siehe Repository/Impressum.

## Nicht-GPL-Komponenten

- Web-Stimmen `de_DE-thorsten-medium` (Thorsten-Voice, Datensatz CC0) und
  `en_GB-cori-medium` (Cori Samuel, Hi-Fi TTS, CC BY 4.0, NVIDIA Corporation;
  Namensnennung siehe `LICENSES/TTS-VOICES.md`). Die optionalen
  Linux-High-Stimmen `de_DE-thorsten-high` (CC0) und `en_GB-cori-high`
  (LibriVox, public domain) sind nicht Teil des Web-Builds. Modell-Dateien aus
  dem MIT-lizenzierten `rhasspy/piper-voices`-Repository. Model Cards liegen
  unter `assets/tts/piper/`.
- ONNX Runtime, Piper, piper-phonemize, piper-wasm: MIT (siehe
  `LICENSES/MIT-*.txt`).
- Noto-Schriften: SIL OFL 1.1 (`LICENSES/OFL-1.1.txt`).

## Android / F-Droid

Die Android-APK enthält dieses Paket **nicht** und nutzt die System-TTS. Damit
enthält sie keine GPL-Komponenten. Piper auf Android wäre ein separater
Android-Port (z. B. sherpa-onnx, Apache-2.0) und ist nicht Teil dieses
Quellenangebots.
