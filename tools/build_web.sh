#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-godot}"
cd "$ROOT"
mkdir -p build/web
STATUS=0
timeout 300 "$GODOT_BIN" --headless --path . --export-release "Web" build/web/index.html || STATUS=$?
if [ "$STATUS" -ne 0 ] && [ "$STATUS" -ne 124 ]; then
  echo "Web-Export fehlgeschlagen (Status $STATUS)." >&2
  exit "$STATUS"
fi
rm -rf build/web/tts-assets
mkdir -p build/web/tts-assets/voices

# Browser-Brücke (MIT) und Piper-Paket (GPLv3+ wegen espeak-ng).
cp assets/tts/web/fill_tts.js build/web/tts-assets/

PIPER_INCLUDED=0
if [ "${FILL_NO_PIPER:-0}" != "1" ]; then
  if [ ! -f assets/tts/web/piper_phonemize.wasm ] || [ ! -f assets/tts/web/piper_phonemize.data ]; then
    echo "Piper-Paket fehlt – lade es über tools/fetch_piper.sh --web ..."
    tools/fetch_piper.sh --web
  fi
  if [ ! -f assets/tts/piper/voices/de_DE-thorsten-high.onnx ] || [ ! -f assets/tts/piper/voices/en_GB-cori-high.onnx ]; then
    echo "Stimmen fehlen – lade sie über tools/fetch_piper.sh ..."
    tools/fetch_piper.sh
  fi
  if [ -f assets/tts/web/piper_phonemize.wasm ] && [ -f assets/tts/web/piper_phonemize.data ]; then
    mkdir -p build/web/tts-assets/ort
    cp assets/tts/web/piper_phonemize.wasm assets/tts/web/piper_phonemize.data build/web/tts-assets/
    for file in ort-wasm-simd-threaded.jsep.wasm ort-wasm-simd-threaded.jsep.mjs; do
      if [ -f "assets/tts/web/ort/$file" ]; then
        cp "assets/tts/web/ort/$file" build/web/tts-assets/ort/
      fi
    done
    for voice in de_DE-thorsten-high en_GB-cori-high; do
      if [ -f "assets/tts/piper/voices/$voice.onnx" ] && [ -f "assets/tts/piper/voices/$voice.onnx.json" ]; then
        cp "assets/tts/piper/voices/$voice.onnx" "assets/tts/piper/voices/$voice.onnx.json" build/web/tts-assets/voices/
      fi
    done
    for card in MODEL_CARD-thorsten-high.txt MODEL_CARD-en_GB-cori-high.txt LICENSE-Piper.txt; do
      if [ -f "assets/tts/piper/$card" ]; then
        cp "assets/tts/piper/$card" build/web/tts-assets/voices/
      fi
    done
    PIPER_INCLUDED=1
  fi
fi

# Lizenztexte und Quellenangebot gehören in jede Auslieferung.
if [ -d LICENSES ]; then
  mkdir -p build/web/LICENSES
  cp LICENSES/*.txt build/web/LICENSES/
fi
if [ -f LICENSES/SOURCE-OFFER.md ]; then
  cp LICENSES/SOURCE-OFFER.md build/web/SOURCE-OFFER.md
  cp LICENSES/SOURCE-OFFER.md build/web/LICENSES/
fi
if [ -f THIRD-PARTY-NOTICES.md ]; then
  cp THIRD-PARTY-NOTICES.md build/web/
fi

if [ "$PIPER_INCLUDED" = 1 ]; then
  echo "Web-Build MIT Piper-Paket (espeak-ng, GPLv3+)."
  echo "Quellenangebot: build/web/SOURCE-OFFER.md; Lizenz: build/web/LICENSES/GPL-3.0.txt"
else
  echo "Web-Build OHNE Piper-Paket (permissiv)."
fi
du -sh build/web | awk '{print "Groesse: "$1}'
echo "Web-Build fertig: build/web/"
