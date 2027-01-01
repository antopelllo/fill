#!/usr/bin/env bash
# Nimmt das Play-Store-Vorstellungsvideo auf (tools/_promo_video.gd) und
# wandelt es in ein YouTube-taugliches MP4 (1920×1080, 30 fps, H.264 + AAC).
#
# Aufruf (braucht ein Fenster/Display, kein Headless):
#   GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64" \
#   FFMPEG=/pfad/zu/ffmpeg tools/make_promo_video.sh [ausgabe.mp4]
#
# Standard-Ausgabe: store/video/fill-promo-1080p.mp4 (nicht im Git, zu groß;
# für den Play Store auf YouTube hochladen und die URL eintragen).
set -euo pipefail
# Dezimalpunkt für awk/ffmpeg (deutsche Locale schreibt sonst Kommas).
export LC_ALL=C

cd "$(dirname "$0")/.."
GODOT_BIN="${GODOT_BIN:-godot}"
FFMPEG="${FFMPEG:-ffmpeg}"
OUT="${1:-store/video/fill-promo-1080p.mp4}"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/fill-promo.XXXXXX")"

if [ -e override.cfg ]; then
  echo "override.cfg existiert bereits – bitte erst prüfen/entfernen." >&2
  exit 1
fi

# Projekt-Fenster ist fest auf 1280×720 eingestellt; für die Aufnahme
# vorübergehend 1920×1080 (die App skaliert per canvas_items mit).
cleanup() {
  rm -f override.cfg
  rm -rf "$WORK"
}
trap cleanup EXIT
cat > override.cfg <<'CFG'
[display]

window/size/window_width_override=1920
window/size/window_height_override=1080
CFG

FILL_SAVE_DIR="$WORK/save" FILL_WIMMEL_DIR="$WORK/wimmel" FILL_LESSONS_DIR="$WORK/lessons" \
  "$GODOT_BIN" --path . --resolution 1920x1080 --fixed-fps 30 \
  --write-movie "$WORK/promo.avi" --script res://tools/_promo_video.gd

rm -f override.cfg

# ffmpeg ohne Ausgabedatei endet mit Code 1 – hier nur die Länge auslesen.
DURATION="$({ "$FFMPEG" -hide_banner -i "$WORK/promo.avi" 2>&1 || true; } \
  | sed -n 's/.*Duration: \([0-9:.]*\).*/\1/p' \
  | awk -F: '{ print $1 * 3600 + $2 * 60 + $3 }')"
FADE_START="$(awk -v d="$DURATION" 'BEGIN { printf "%.2f", d - 1.6 }')"

mkdir -p "$(dirname "$OUT")"
"$FFMPEG" -hide_banner -loglevel error -y -i "$WORK/promo.avi" \
  -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p -r 30 \
  -vf "fade=t=out:st=${FADE_START}:d=1.6,scale=out_range=tv,format=yuv420p" \
  -c:a aac -b:a 192k -ar 48000 \
  -af "afade=t=out:st=${FADE_START}:d=1.6,loudnorm=I=-16:TP=-1.5:LRA=11" \
  -movflags +faststart "$OUT"

echo "Video: $OUT (${DURATION} s)"
