#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-godot}"
WEB_VOICE="${FILL_WEB_VOICE:-high}"
case "$WEB_VOICE" in
	high|medium) ;;
	*) echo "FILL_WEB_VOICE muss 'high' oder 'medium' sein." >&2; exit 64 ;;
esac
DE_VOICE="de_DE-thorsten-$WEB_VOICE"
EN_VOICE="en_GB-cori-$WEB_VOICE"
cd "$ROOT"
mkdir -p build/web
STATUS=0
MARKER="$(mktemp)"
timeout "${EXPORT_TIMEOUT:-300}" "$GODOT_BIN" --headless --path . --export-release "Web" build/web/index.html || STATUS=$?

# Godot beendet sich gelegentlich nach "[DONE] savepack" nicht. Ein Timeout ist
# deshalb kein Fehler, solange alle Export-Artefakte frisch geschrieben wurden.
EXPORTED=1
for file in index.html index.js index.pck index.wasm; do
  if [ ! -f "build/web/$file" ] || [ ! "build/web/$file" -nt "$MARKER" ]; then
    EXPORTED=0
  fi
done
rm -f "$MARKER"

if [ "$STATUS" -eq 124 ] && [ "$EXPORTED" -eq 1 ]; then
  echo "Hinweis: Godot lief in den Timeout, die Export-Dateien sind aber vollständig."
  STATUS=0
fi
if [ "$STATUS" -ne 0 ] || [ "$EXPORTED" -ne 1 ]; then
  echo "Web-Export fehlgeschlagen (Status $STATUS, vollständig=$EXPORTED)." >&2
  exit 1
fi
rm -rf build/web/tts-assets
mkdir -p build/web/tts-assets/voices

# Browser-Brücke (MIT) und Piper-Paket (GPLv3+ wegen espeak-ng).
cp assets/tts/web/fill_tts.js build/web/tts-assets/

PIPER_INCLUDED=0
if [ "${FILL_NO_PIPER:-0}" != "1" ]; then
  if [ "$WEB_VOICE" = "medium" ]; then
    if [ ! -f assets/tts/web/piper_phonemize.wasm ] || [ ! -f assets/tts/web/piper_phonemize.data ] \
        || [ ! -f "assets/tts/piper/voices/$DE_VOICE.onnx" ] || [ ! -f "assets/tts/piper/voices/$EN_VOICE.onnx" ]; then
      echo "Medium-Piper-Paket fehlt – lade es über tools/fetch_piper.sh --web-medium ..."
      tools/fetch_piper.sh --web-medium
    fi
  else
    if [ ! -f assets/tts/web/piper_phonemize.wasm ] || [ ! -f assets/tts/web/piper_phonemize.data ]; then
      echo "Piper-Paket fehlt – lade es über tools/fetch_piper.sh --web ..."
      tools/fetch_piper.sh --web
    fi
    if [ ! -f "assets/tts/piper/voices/$DE_VOICE.onnx" ] || [ ! -f "assets/tts/piper/voices/$EN_VOICE.onnx" ]; then
      echo "Stimmen fehlen – lade sie über tools/fetch_piper.sh ..."
      tools/fetch_piper.sh
    fi
  fi
  if [ -f assets/tts/web/piper_phonemize.wasm ] && [ -f assets/tts/web/piper_phonemize.data ]; then
    mkdir -p build/web/tts-assets/ort
    cp assets/tts/web/piper_phonemize.wasm assets/tts/web/piper_phonemize.data build/web/tts-assets/
    for file in ort-wasm-simd-threaded.jsep.wasm ort-wasm-simd-threaded.jsep.mjs; do
      if [ -f "assets/tts/web/ort/$file" ]; then
        cp "assets/tts/web/ort/$file" "build/web/tts-assets/ort/"
      fi
    done
    for voice in "$DE_VOICE" "$EN_VOICE"; do
      if [ -f "assets/tts/piper/voices/$voice.onnx" ] && [ -f "assets/tts/piper/voices/$voice.onnx.json" ]; then
        cp "assets/tts/piper/voices/$voice.onnx" "assets/tts/piper/voices/$voice.onnx.json" build/web/tts-assets/voices/
      fi
    done
    for card in "MODEL_CARD-thorsten-$WEB_VOICE.txt" "MODEL_CARD-en_GB-cori-$WEB_VOICE.txt" LICENSE-Piper.txt; do
      if [ -f "assets/tts/piper/$card" ]; then
        cp "assets/tts/piper/$card" build/web/tts-assets/voices/
      fi
    done
    PIPER_INCLUDED=1
  fi
fi

if [ "$PIPER_INCLUDED" = 1 ]; then
  # FILL_PIPER_BUNDLED sagt der Godot-Brücke, dass Piper-Dateien vorhanden sind.
  # Bei Medium kommen die Voice-IDs dazu; die Bridge liest sie in fillPiperVoiceId().
  {
    printf 'window.FILL_PIPER_BUNDLED=true;window.FILL_PIPER_PREFER=true;\n'
    if [ "$WEB_VOICE" = "medium" ]; then
      printf 'window.FILL_PIPER_VOICE_DE="%s";window.FILL_PIPER_VOICE_EN="%s";\n' "$DE_VOICE" "$EN_VOICE"
    fi
    cat build/web/tts-assets/fill_tts.js
  } > build/web/tts-assets/fill_tts.js.tmp
  mv build/web/tts-assets/fill_tts.js.tmp build/web/tts-assets/fill_tts.js
else
  # Ohne Piper-Paket darf die Brücke keine Stimmen/Modelle anfragen.
  {
    printf 'window.FILL_PIPER_ENABLED=false;window.FILL_PIPER_BUNDLED=false;window.FILL_PIPER_PREFER=false;\n'
    cat build/web/tts-assets/fill_tts.js
  } > build/web/tts-assets/fill_tts.js.tmp
  mv build/web/tts-assets/fill_tts.js.tmp build/web/tts-assets/fill_tts.js
fi

# Lizenztexte und Quellenangebot gehören in jede Auslieferung.
if [ -d LICENSES ]; then
  mkdir -p build/web/LICENSES
  cp LICENSES/* build/web/LICENSES/
fi
if [ -f LICENSE ]; then
  cp LICENSE build/web/LICENSE
  cp LICENSE build/web/LICENSES/LICENSE
fi
if [ -f LICENSES/SOURCE-OFFER.md ]; then
  cp LICENSES/SOURCE-OFFER.md build/web/SOURCE-OFFER.md
  cp LICENSES/SOURCE-OFFER.md build/web/LICENSES/
fi
if [ -f THIRD-PARTY-NOTICES.md ]; then
  cp THIRD-PARTY-NOTICES.md build/web/
fi
if [ -f NOTICE ]; then
  cp NOTICE build/web/
fi

if [ "$PIPER_INCLUDED" = 1 ]; then
  echo "Web-Build MIT Piper-Paket ($WEB_VOICE, GPLv3+ wegen espeak-ng)."
  echo "Quellenangebot: build/web/SOURCE-OFFER.md; Lizenz: build/web/LICENSES/GPL-3.0.txt"
else
  echo "Web-Build OHNE Piper-Paket (permissiv)."
fi
du -sh build/web | awk '{print "Groesse: "$1}'
echo "Web-Build fertig: build/web/"
