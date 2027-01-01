# Web-Sprachausgabe (Piper WASM) – optional

Standard im Browser ist die **Web-Speech-Stimme** des Browsers (kostenlos,
lokal). Zusätzlich kann Piper als WebAssembly genutzt werden, wenn der Browser
keine passende Stimme hat. Die Web-TTS-Dateien sind ein **optionales Paket** und
liegen nicht im Repository (siehe `.gitignore`).

## Was ist im Repo, was optional?

Im Repository (MIT):
- `fill_tts.js` – gebündelte Browser-Brücke (unser Build aus MIT-Paketen:
  `@realtimex/piper-tts-web`, ONNX Runtime Web, `@diffusionstudio/piper-wasm`).
  Lizenzhinweise stehen am Ende der Datei.

Nur im optionalen Paket (nicht im Repo, Download über `tools/fetch_piper.sh`):
- `piper_phonemize.wasm` / `piper_phonemize.data` – Piper-Phonemizer,
  enthält **espeak-ng (GPLv3+)**
- `ort/ort-wasm-simd-threaded.jsep.wasm` / `.mjs` – ONNX Runtime Web (MIT)
- `voices/de_DE-thorsten-medium.onnx`, `voices/en_GB-cori-medium.onnx` (+ `.json`)
  für den Web-Build
- `voices/de_DE-thorsten-high.onnx`, `voices/en_GB-cori-high.onnx` (+ `.json`)
  für Linux/Desktop

Fehlt das Paket, versucht `fill_tts.js` zuerst die Browser-Stimme und meldet
sonst einen Fehler; Fill zeigt dann „Vorlesen nicht verfügbar“. Es wird nichts
nachgeladen und nichts übertragen.

## Bauen

`tools/build_web.sh` kopiert das Paket nur, wenn es vorhanden ist:

```bash
tools/fetch_piper.sh --web-medium          # Medium-Stimmen für den itch-Web-Build
FILL_WEB_VOICE=medium tools/build_web.sh   # Web-Build MIT Piper-Medium-Stimmen
```

Ohne `FILL_WEB_VOICE` wird die High-Stimme verwendet (Linux/Desktop). Für einen
Web-Build ohne Piper (ohne GPL-Bestandteile):

```bash
FILL_NO_PIPER=1 tools/build_web.sh
```

Der Build mit Piper enthält GPLv3-Code (espeak-ng). Wer ihn veröffentlicht, muss
die GPLv3-Pflichten erfüllen (Lizenztext beilegen, Quellen nennen). Der
Fill-Quellcode bleibt MIT, weil das Paket getrennt und optional ist.

## Stimmen

- **Web:** `de_DE-thorsten-medium` (Thorsten-Voice, CC0) und
  `en_GB-cori-medium` (Cori Samuel, Hi-Fi TTS, **CC BY 4.0**, NVIDIA
  Corporation). Namensnennung: `LICENSES/TTS-VOICES.md`.
- **Linux/Desktop:** `de_DE-thorsten-high` (CC0) und `en_GB-cori-high`
  (LibriVox, public domain).

## Lizenzen

- `fill_tts.js`: MIT (ONNX Runtime Web, piper-wasm, piper-tts-web), Hinweise
  stehen im Datei-Footer.
- `piper_phonemize.*`: GPLv3+ wegen espeak-ng (Volltext `LICENSES/GPL-3.0.txt`).
- Stimmen: siehe `LICENSES/TTS-VOICES.md` und
  `assets/tts/piper/MODEL_CARD-*.txt`.
