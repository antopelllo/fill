#!/usr/bin/env bash
# Führt alle automatisierten Prüfungen lokal oder in der CI aus.
#
# Aufruf:
#   GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64" tools/run_checks.sh
#
# Der Spielstand wird in ein temporäres Verzeichnis umgeleitet, damit echte
# Lernstände unangetastet bleiben.

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

GODOT_BIN="${GODOT_BIN:-godot}"
CHECK_TMP="$(mktemp -d)"
trap 'rm -rf "$CHECK_TMP"' EXIT

if ! command -v "$GODOT_BIN" >/dev/null 2>&1 && [ ! -x "$GODOT_BIN" ]; then
  echo "Godot-Binary nicht gefunden: $GODOT_BIN (GODOT_BIN setzen)" >&2
  exit 69
fi

echo "[1/10] Inhalte"
python3 tools/validate_lessons.py --report
python3 tools/check_animal_sounds.py
python3 tools/check_docs_sync.py
python3 tools/check_repo_hygiene.py
python3 tools/generate_creator_task_types.py --check
python3 tools/check_avatars.py
python3 tools/generate_avatar_data.py --check

echo "[2/10] Marken"
python3 tools/check_brands.py

echo "[3/10] Import/Parse"
python3 tools/generate_creator_images.py --check
python3 tools/generate_code_specials.py --check
timeout 180 "$GODOT_BIN" --headless --path . --editor --quit >/dev/null
FILL_SAVE_DIR="$CHECK_TMP/task-types" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/export_task_types.gd -- --check

echo "[4/10] SaveManager"
FILL_SAVE_DIR="$CHECK_TMP/save" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_save.gd

echo "[5/10] Zusatzinhalte"
FILL_PACK_DIR="$CHECK_TMP/packs" FILL_SAVE_DIR="$CHECK_TMP/packs-save" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_content_packs.gd

echo "[5b/10] Meine Lektionen"
FILL_LESSONS_DIR="$CHECK_TMP/lessons" FILL_PACK_DIR="$CHECK_TMP/lessons-packs" \
  FILL_SAVE_DIR="$CHECK_TMP/lessons-save" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_my_lessons.gd
FILL_LESSONS_DIR="$CHECK_TMP/launch-lessons" FILL_SAVE_DIR="$CHECK_TMP/launch-save" \
  timeout 120 "$GODOT_BIN" --headless --path . --script res://tools/check_lesson_launch.gd
FILL_PACK_DIR="$CHECK_TMP/launch-code-packs" FILL_SAVE_DIR="$CHECK_TMP/launch-code-save" \
  timeout 120 "$GODOT_BIN" --headless --path . --script res://tools/check_lesson_launch_code.gd
FILL_SAVE_DIR="$CHECK_TMP/task-preview" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_task_preview.gd
FILL_SAVE_DIR="$CHECK_TMP/home-next" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_home_next.gd
FILL_SAVE_DIR="$CHECK_TMP/home-hud" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_home_hud.gd
FILL_SAVE_DIR="$CHECK_TMP/home-icons" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_home_icons.gd

echo "[6/10] Szenen"
FILL_SAVE_DIR="$CHECK_TMP/scenes" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_scenes.gd
FILL_SAVE_DIR="$CHECK_TMP/avatar-picker" timeout 120 "$GODOT_BIN" --headless --path . \
  res://tools/test_avatar_builder.tscn
FILL_SAVE_DIR="$CHECK_TMP/minigame-cabinet" timeout 120 "$GODOT_BIN" --headless --path . \
  res://tools/test_minigame_cabinet.tscn
FILL_SAVE_DIR="$CHECK_TMP/minigame-animations" timeout 120 "$GODOT_BIN" --headless --path . \
  res://tools/test_minigame_animations.tscn
FILL_SAVE_DIR="$CHECK_TMP/lemon-jump" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_lemon_jump.gd

echo "[7/10] Credits + Mathe"
FILL_SAVE_DIR="$CHECK_TMP/credits" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_credits.gd
timeout 300 "$GODOT_BIN" --headless --path . --script res://tools/check_math.gd

echo "[8/10] Lesson-UI + Shader"
FILL_SAVE_DIR="$CHECK_TMP/ui" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_lesson_ui.gd
FILL_SAVE_DIR="$CHECK_TMP/sort-layout" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_sort_bins_layout.gd
FILL_SAVE_DIR="$CHECK_TMP/task-layout" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_task_layout.gd
FILL_SAVE_DIR="$CHECK_TMP/keyboard-layout" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_keyboard_layout.gd
FILL_SAVE_DIR="$CHECK_TMP/grammar-hints" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_grammar_hints.gd
FILL_SAVE_DIR="$CHECK_TMP/shaders" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_shaders.gd
FILL_SAVE_DIR="$CHECK_TMP/parent-scroll" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_parent_scroll.gd

echo "[9/10] Audio + Platzierung"
FILL_SAVE_DIR="$CHECK_TMP/audio" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_audio.gd
FILL_SAVE_DIR="$CHECK_TMP/placement" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_placement.gd
FILL_SAVE_DIR="$CHECK_TMP/puzzle" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_puzzle.gd
FILL_SAVE_DIR="$CHECK_TMP/size-tap" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_size_tap.gd
FILL_SAVE_DIR="$CHECK_TMP/code-tap" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_tap.gd
FILL_SAVE_DIR="$CHECK_TMP/code-grades" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_grades.gd
FILL_SAVE_DIR="$CHECK_TMP/code-specials" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_specials.gd

echo "[10/10] Führerschein, Sticker + Garten"
FILL_SAVE_DIR="$CHECK_TMP/fuehrerschein" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_fuehrerschein.gd
FILL_SAVE_DIR="$CHECK_TMP/stickers" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_stickers.gd

echo "Alle Prüfungen bestanden."
