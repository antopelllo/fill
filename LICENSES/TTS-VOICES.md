# TTS-Stimmen (Piper)

Fill nutzt im Web-Release zwei Piper-Stimmen in der Qualitätsstufe **medium**.
Die optionalen Linux-High-Stimmen sind nicht Teil des Web-Builds.

## Web-Build (itch.io)

| Sprache | Stimme | Datensatz / Lizenz | Model Card |
|---|---|---|---|
| Deutsch | `de_DE-thorsten-medium` | Thorsten-Voice, **CC0** | `assets/tts/piper/MODEL_CARD-thorsten-medium.txt` |
| Englisch | `en_GB-cori-medium` | Hi-Fi Multi-Speaker English TTS Dataset (NVIDIA), **CC BY 4.0**; Sprecherin: Cori Samuel | `assets/tts/piper/MODEL_CARD-en_GB-cori-medium.txt` |

Beide Modell-Dateien stammen aus dem MIT-lizenzierten Repository
[`rhasspy/piper-voices`](https://huggingface.co/rhasspy/piper-voices).

### Namensnennung Cori medium (CC BY 4.0)

> Cori Samuel, gelesen für LibriVox (Reader 92). Das Medium-Modell wurde auf dem
> Hi-Fi Multi-Speaker English TTS Dataset der NVIDIA Corporation trainiert
> (Bakhturina, Lavrukhin, Ginsburg und Zhang, „Hi-Fi Multi-Speaker English TTS
> Dataset“, Interspeech 2021). Lizenz: CC BY 4.0,
> https://creativecommons.org/licenses/by/4.0/. Änderungen: Das Dataset wurde
> von den Dataset-Autoren neu abgetastet und segmentiert; das Piper-Modell wurde
> darauf feinabgestimmt. Das Piper-Modell wird unverändert weitergegeben.

## Linux/Desktop (optional, high)

| Sprache | Stimme | Datensatz / Lizenz |
|---|---|---|
| Deutsch | `de_DE-thorsten-high` | Thorsten-Voice, **CC0** |
| Englisch | `en_GB-cori-high` | LibriVox, **public domain** |

Die High-Stimmen liegen nur im optionalen Linux-Paket
(`assets/tts/piper/voices/`) und werden nicht in den Web-Build kopiert.

## Lizenzhinweise

- Piper-Engine: MIT (`LICENSES/MIT-Piper.txt`).
- Piper-WASM / espeak-ng: GPLv3+ (`LICENSES/GPL-3.0.txt`), Quellenangebot:
  `LICENSES/SOURCE-OFFER.md`.
- ONNX Runtime: MIT.
- Die Stimmen-Modelle selbst stehen im `rhasspy/piper-voices`-Repository unter
  MIT; die Trainingsdaten haben die oben genannten Lizenzen.
