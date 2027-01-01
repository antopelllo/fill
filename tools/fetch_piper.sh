#!/usr/bin/env bash
# Lädt das optionale Piper-Stimmenpaket (GPLv3-Binaries + große Modelle).
# Das Paket liegt absichtlich nicht im Repository. Fill läuft ohne dieses Paket
# mit System-/Browser-TTS; aktiviert wird Piper im Elternbereich.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="$ROOT/assets/tts/piper"
WEB_TARGET="$ROOT/assets/tts/web"
USE_USER=0
DO_WEB=0
FORCE=0
QUALITY="high"

for arg in "$@"; do
	case "$arg" in
		--user-dir) USE_USER=1 ;;
		--web) DO_WEB=1 ;;
		--web-medium) DO_WEB=1; QUALITY="medium" ;;
		--force) FORCE=1 ;;
		-h|--help)
			echo "Nutzung: tools/fetch_piper.sh [--user-dir] [--web|--web-medium] [--force]"
			echo "  --user-dir    nach ~/.local/share/godot/app_userdata/Fill/piper (für exportierte Builds)"
			echo "  --web         Web-Paket mit High-Stimmen nach assets/tts/web/"
			echo "  --web-medium  Web-Paket mit Medium-Stimmen (kleiner, für itch.io)"
			echo "  --force       vorhandene Dateien neu laden"
			exit 0
			;;
		*) echo "Unbekannte Option: $arg" >&2; exit 2 ;;
	esac
done

if [ "$USE_USER" = 1 ]; then
	TARGET="${XDG_DATA_HOME:-$HOME/.local/share}/godot/app_userdata/Fill/piper"
fi

PIPER_TAR_URL="https://github.com/rhasspy/piper/releases/download/2023.11.14-2/piper_linux_x86_64.tar.gz"
PIPER_TAR_SHA="a50cb45f355b7af1f6d758c1b360717877ba0a398cc8cbe6d2a7a3a26e225992"

DE_ONNX_URL="https://huggingface.co/rhasspy/piper-voices/resolve/main/de/de_DE/thorsten/$QUALITY/de_DE-thorsten-$QUALITY.onnx"
DE_JSON_URL="https://huggingface.co/rhasspy/piper-voices/resolve/main/de/de_DE/thorsten/$QUALITY/de_DE-thorsten-$QUALITY.onnx.json"
EN_ONNX_URL="https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_GB/cori/$QUALITY/en_GB-cori-$QUALITY.onnx"
EN_JSON_URL="https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_GB/cori/$QUALITY/en_GB-cori-$QUALITY.onnx.json"
DE_CARD_URL="https://huggingface.co/rhasspy/piper-voices/raw/main/de/de_DE/thorsten/$QUALITY/MODEL_CARD"
EN_CARD_URL="https://huggingface.co/rhasspy/piper-voices/raw/main/en/en_GB/cori/$QUALITY/MODEL_CARD"

case "$QUALITY" in
	high)
		DE_ONNX_SHA="9df1c43c61149ef9b39e618e2b861fbe41e1fcea9390b2dac62e8761573ea4f1"
		DE_JSON_SHA="6de734444e4c3f9e33b7ebe2746dbc19b71e85f613e79c65acf623200b99a76a"
		EN_ONNX_SHA="470b4dd634c98f8a4850d7626ffc3dfc90774628eeef6605a6dd8f88f30a5903"
		EN_JSON_SHA="9e7fb5b5671612c22f3c81cbe46c1ae87b031a4632bcb509e499dad6f1e2adec"
		;;
	medium)
		DE_ONNX_SHA="fd270eb3d1ebf91d763f8a0f949b1b1bebdfefaea18c3aaf8577dd34536e064f"
		DE_JSON_SHA="e5bb7410dcbbcc0be6f4544f6bc66612b315ab5cb3099ec44bb46d860bc7cca9"
		EN_ONNX_SHA="2e0a55e140de672aa19b182602b407607bd2e6c35fc6020c0b1516053c02e995"
		EN_JSON_SHA="7204f5ead17759278419129290e51ebb414f09f7ac6cd0e567532592956bbbac"
		;;
	*)
		echo "Unbekannte Qualitätsstufe: $QUALITY" >&2
		exit 2
		;;
esac

WASM_URL="https://cdn.jsdelivr.net/npm/@diffusionstudio/piper-wasm@1.0.0/build/piper_phonemize.wasm"
WASM_SHA="b777cd107a91d2bcc6a1ea46f2c26a662a7407394fe84589198aeaa83dd7a9d6"
DATA_URL="https://cdn.jsdelivr.net/npm/@diffusionstudio/piper-wasm@1.0.0/build/piper_phonemize.data"
DATA_SHA="29f1025eb23a5b5c192cd14a6efbce4509402ff265405072ee6f7d1a09b78f8c"
ORT_WASM_URL="https://cdn.jsdelivr.net/npm/onnxruntime-web@1.31.1/dist/ort-wasm-simd-threaded.jsep.wasm"
ORT_WASM_SHA="5ab8361783822d02a57d1e97cf2514bceb451a628f2b29ae0d7b6e618201ff8f"
ORT_MJS_URL="https://cdn.jsdelivr.net/npm/onnxruntime-web@1.31.1/dist/ort-wasm-simd-threaded.jsep.mjs"
ORT_MJS_SHA="7838b4b2e77d6f1a739cd0de800e7f18a089328b365e6af4d416a88a94fd7fd3"

fetch_text() {
	local url="$1" dest="$2" label="$3"
	if [ "$FORCE" = 0 ] && [ -s "$dest" ]; then
		echo "  ok       $label"
		return 0
	fi
	mkdir -p "$(dirname "$dest")"
	echo "  laden    $label"
	curl -sL --fail --retry 2 --max-time 60 -o "$dest.part" "$url"
	mv "$dest.part" "$dest"
}

fetch() {
	local url="$1" dest="$2" sum="$3" label="$4"
	if [ "$FORCE" = 0 ] && [ -f "$dest" ] && [ "$(sha256sum "$dest" | cut -d' ' -f1)" = "$sum" ]; then
		echo "  ok       $label"
		return 0
	fi
	mkdir -p "$(dirname "$dest")"
	echo "  laden    $label"
	curl -sL --fail --retry 2 --max-time 900 -o "$dest.part" "$url"
	if [ "$(sha256sum "$dest.part" | cut -d' ' -f1)" != "$sum" ]; then
		rm -f "$dest.part"
		echo "FEHLER: Prüfsumme falsch: $label" >&2
		exit 1
	fi
	mv "$dest.part" "$dest"
}

if [ "$(uname -s)" != "Linux" ] || [ "$(uname -m)" != "x86_64" ]; then
	echo "Hinweis: Piper-Paket ist nur für Linux x86_64 vorbereitet." >&2
	exit 1
fi

echo "Ziel: $TARGET"
mkdir -p "$TARGET/voices" "$TARGET/linux-x86_64"

if [ "$FORCE" = 1 ] || [ ! -x "$TARGET/linux-x86_64/piper" ]; then
	echo "Piper-Engine:"
	tmp="$(mktemp -d)"
	trap 'rm -rf "$tmp"' EXIT
	curl -sL --fail --retry 2 --max-time 600 -o "$tmp/piper.tar.gz" "$PIPER_TAR_URL"
	if [ "$(sha256sum "$tmp/piper.tar.gz" | cut -d' ' -f1)" != "$PIPER_TAR_SHA" ]; then
		echo "FEHLER: Prüfsumme der Piper-Engine falsch." >&2
		exit 1
	fi
	tar xzf "$tmp/piper.tar.gz" -C "$tmp"
	cp -a "$tmp/piper/." "$TARGET/linux-x86_64/"
	rm -f "$TARGET/linux-x86_64/libtashkeel_model.ort"
	chmod +x "$TARGET/linux-x86_64/piper" "$TARGET/linux-x86_64/piper_phonemize" "$TARGET/linux-x86_64/espeak-ng"
	echo "  ok       linux-x86_64/ (MIT + espeak-ng GPLv3+)"
else
	echo "Piper-Engine: ok (vorhanden)"
fi

echo "Stimmen ($QUALITY):"
fetch "$DE_ONNX_URL" "$TARGET/voices/de_DE-thorsten-$QUALITY.onnx" "$DE_ONNX_SHA" "de_DE-thorsten-$QUALITY.onnx"
fetch "$DE_JSON_URL" "$TARGET/voices/de_DE-thorsten-$QUALITY.onnx.json" "$DE_JSON_SHA" "de_DE-thorsten-$QUALITY.onnx.json"
fetch "$EN_ONNX_URL" "$TARGET/voices/en_GB-cori-$QUALITY.onnx" "$EN_ONNX_SHA" "en_GB-cori-$QUALITY.onnx"
fetch "$EN_JSON_URL" "$TARGET/voices/en_GB-cori-$QUALITY.onnx.json" "$EN_JSON_SHA" "en_GB-cori-$QUALITY.onnx.json"
fetch_text "$DE_CARD_URL" "$ROOT/assets/tts/piper/MODEL_CARD-thorsten-$QUALITY.txt" "MODEL_CARD-thorsten-$QUALITY.txt"
fetch_text "$EN_CARD_URL" "$ROOT/assets/tts/piper/MODEL_CARD-en_GB-cori-$QUALITY.txt" "MODEL_CARD-en_GB-cori-$QUALITY.txt"

for name in "MODEL_CARD-thorsten-$QUALITY.txt" "MODEL_CARD-en_GB-cori-$QUALITY.txt" LICENSE-Piper.txt; do
	if [ -f "$ROOT/assets/tts/piper/$name" ] && [ "$TARGET" != "$ROOT/assets/tts/piper" ]; then
		cp "$ROOT/assets/tts/piper/$name" "$TARGET/$name"
	fi
done

if [ "$DO_WEB" = 1 ]; then
	echo "Web-Paket (optional, enthält GPLv3):"
	fetch "$WASM_URL" "$WEB_TARGET/piper_phonemize.wasm" "$WASM_SHA" "piper_phonemize.wasm"
	fetch "$DATA_URL" "$WEB_TARGET/piper_phonemize.data" "$DATA_SHA" "piper_phonemize.data"
	fetch "$ORT_WASM_URL" "$WEB_TARGET/ort/ort-wasm-simd-threaded.jsep.wasm" "$ORT_WASM_SHA" "ort/…jsep.wasm"
	fetch "$ORT_MJS_URL" "$WEB_TARGET/ort/ort-wasm-simd-threaded.jsep.mjs" "$ORT_MJS_SHA" "ort/…jsep.mjs"
	for voice in "de_DE-thorsten-$QUALITY" "en_GB-cori-$QUALITY"; do
		mkdir -p "$WEB_TARGET/voices"
		cp "$TARGET/voices/$voice.onnx" "$TARGET/voices/$voice.onnx.json" "$WEB_TARGET/voices/"
	done
fi

cat <<EOF

Fertig. Lizenzhinweise:
- Piper: MIT · espeak-ng: GPLv3+ (LICENSES/GPL-3.0.txt)
- Thorsten-Stimme ($QUALITY): Datensatz CC0 · Cori-Stimme ($QUALITY): $([ "$QUALITY" = "medium" ] && echo "Hi-Fi TTS, CC BY 4.0" || echo "LibriVox, public domain")
- Stimmen-Repository: MIT
Veröffentlichst du ein Paket MIT diesen Dateien, gelten die GPLv3-Pflichten
für espeak-ng. Für eine rein permissive Auslieferung das Paket weglassen.
EOF
