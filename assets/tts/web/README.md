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

Nur im optionalen Paket (nicht im Repo, Download über `tools/fetch_piper.sh --web`):
- `piper_phonemize.wasm` / `piper_phonemize.data` – Piper-Phonemizer,
  enthält **espeak-ng (GPLv3+)**
- `ort/ort-wasm-simd-threaded.jsep.wasm` / `.mjs` – ONNX Runtime Web (MIT)
- `voices/de_DE-thorsten-high.onnx`, `voices/en_GB-cori-high.onnx` (+ `.json`)

Fehlt das Paket, versucht `fill_tts.js` zuerst die Browser-Stimme und meldet
sonst einen Fehler; Fill fällt dann auf die Browser-Sprachausgabe zurück
(`TTSManager._speak_web_browser`). Es wird nichts nachgeladen und nichts
übertragen.

## Bauen

`tools/build_web.sh` kopiert das Paket nur, wenn es vorhanden ist:

```bash
tools/fetch_piper.sh --web              # optionales Web-Paket nach assets/tts/web/
FILL_PIPER_WEB=1 tools/build_web.sh     # Build bewusst MIT Piper-Paket
```

Ohne `FILL_PIPER_WEB=1` lässt `build_web.sh` das Paket weg; der Build bleibt
permissiv (nur Browser-Stimme, `fill_tts.js` ist MIT).

Ein Web-Build **mit** Paket enthält GPLv3-Code (espeak-ng). Wer ihn
veröffentlicht, muss die GPLv3-Pflichten erfüllen (Lizenztext beilegen,
Quellen nennen). Der Fill-Quellcode bleibt MIT, weil das Paket getrennt und
optional ist.

## Lizenzen

- `fill_tts.js`: MIT (ONNX Runtime Web, piper-wasm, piper-tts-web), Hinweise
  stehen im Datei-Footer.
- `piper_phonemize.*`: GPLv3+ wegen espeak-ng (Volltext `LICENSES/GPL-3.0.txt`).
- Stimmen: Thorsten (Dataset CC0), Cori (LibriVox, public domain); siehe
  `assets/tts/piper/MODEL_CARD-*.txt`.
