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
python3 tools/validate_wimmel.py
python3 tools/check_animal_sounds.py
python3 tools/check_docs_sync.py
python3 tools/check_repo_hygiene.py
python3 tools/check_internal_contract.py
python3 tools/generate_creator_task_types.py --check
python3 tools/check_code_conditions.py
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
FILL_SAVE_DIR="$CHECK_TMP/task-domain" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_task_domain.gd
FILL_SAVE_DIR="$CHECK_TMP/lesson-logic" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_lesson_logic.gd

echo "[4/10] SaveManager"
FILL_SAVE_DIR="$CHECK_TMP/save" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_save.gd
FILL_SAVE_DIR="$CHECK_TMP/save-roundtrip" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_save_roundtrip.gd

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

echo "[5c/10] Wimmelwelt"
FILL_SAVE_DIR="$CHECK_TMP/wimmel-save" FILL_WIMMEL_DIR="$CHECK_TMP/wimmel-assets" \
  FILL_LESSONS_DIR="$CHECK_TMP/wimmel-lessons" timeout 240 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_wimmel.gd
FILL_SAVE_DIR="$CHECK_TMP/wimmel-color-save" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_wimmel_color_reveal.gd
FILL_SAVE_DIR="$CHECK_TMP/home-next" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_home_next.gd
FILL_SAVE_DIR="$CHECK_TMP/home-hud" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_home_hud.gd
FILL_SAVE_DIR="$CHECK_TMP/home-icons" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_home_icons.gd
FILL_SAVE_DIR="$CHECK_TMP/home-world" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_home_world.gd
FILL_SAVE_DIR="$CHECK_TMP/multichild" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_multichild.gd
FILL_SAVE_DIR="$CHECK_TMP/report-save" FILL_REPORT_DIR="$CHECK_TMP/reports" \
  timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_learning_report.gd
FILL_SAVE_DIR="$CHECK_TMP/week-plan" FILL_LESSONS_DIR="$CHECK_TMP/week-lessons" \
  timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_weekly_plan.gd
FILL_SAVE_DIR="$CHECK_TMP/report-scroll" \
  timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_learning_report_scroll.gd

echo "[6/10] Szenen"
FILL_SAVE_DIR="$CHECK_TMP/scenes" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_scenes.gd
FILL_SAVE_DIR="$CHECK_TMP/android-back" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_android_back.gd
FILL_SAVE_DIR="$CHECK_TMP/avatar-picker" timeout 120 "$GODOT_BIN" --headless --path . \
  res://tools/test_avatar_builder.tscn
FILL_SAVE_DIR="$CHECK_TMP/minigame-cabinet" timeout 120 "$GODOT_BIN" --headless --path . \
  res://tools/test_minigame_cabinet.tscn
FILL_SAVE_DIR="$CHECK_TMP/minigame-pause" timeout 120 "$GODOT_BIN" --headless --path . \
  res://tools/test_minigame_pause.tscn
FILL_SAVE_DIR="$CHECK_TMP/minigame-animations" timeout 120 "$GODOT_BIN" --headless --path . \
  res://tools/test_minigame_animations.tscn
FILL_SAVE_DIR="$CHECK_TMP/lemon-jump" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_lemon_jump.gd
FILL_SAVE_DIR="$CHECK_TMP/fill-flight" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_fill_flight.gd
FILL_SAVE_DIR="$CHECK_TMP/spot-error" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_spot_error.gd
FILL_SAVE_DIR="$CHECK_TMP/learn-quiz" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_learn_quiz.gd

echo "[7/10] Credits + Mathe"
FILL_SAVE_DIR="$CHECK_TMP/credits" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_credits.gd
timeout 300 "$GODOT_BIN" --headless --path . --script res://tools/check_math.gd
FILL_SAVE_DIR="$CHECK_TMP/place-value" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_place_value.gd

echo "[8/10] Lesson-UI + Shader"
FILL_SAVE_DIR="$CHECK_TMP/ui" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_lesson_ui.gd
FILL_SAVE_DIR="$CHECK_TMP/scratchpad" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_scratchpad.gd
FILL_SAVE_DIR="$CHECK_TMP/dictation-context" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_dictation_context.gd
FILL_SAVE_DIR="$CHECK_TMP/visual-choice" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_visual_choice.gd
FILL_SAVE_DIR="$CHECK_TMP/color-choice" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_color_choice.gd
FILL_SAVE_DIR="$CHECK_TMP/number-line" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_number_line.gd
FILL_SAVE_DIR="$CHECK_TMP/audit-types" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/audit_task_types.gd
FILL_SAVE_DIR="$CHECK_TMP/audit-generator" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/audit_task_generator.gd
FILL_SAVE_DIR="$CHECK_TMP/clock-set" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_clock_set.gd
FILL_SAVE_DIR="$CHECK_TMP/sort-layout" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_sort_bins_layout.gd
FILL_SAVE_DIR="$CHECK_TMP/task-layout" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_task_layout.gd
FILL_SAVE_DIR="$CHECK_TMP/keyboard-layout" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_keyboard_layout.gd
FILL_SAVE_DIR="$CHECK_TMP/numpad-layout" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_numpad_layout.gd
FILL_SAVE_DIR="$CHECK_TMP/grammar-hints" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_grammar_hints.gd
FILL_SAVE_DIR="$CHECK_TMP/shaders" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_shaders.gd
FILL_SAVE_DIR="$CHECK_TMP/parent-scroll" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_parent_scroll.gd
FILL_SAVE_DIR="$CHECK_TMP/editor-scroll" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_task_generator_scroll.gd

echo "[9/10] Audio + Platzierung"
FILL_SAVE_DIR="$CHECK_TMP/audio" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_audio.gd
FILL_SAVE_DIR="$CHECK_TMP/placement" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_placement.gd
FILL_SAVE_DIR="$CHECK_TMP/puzzle" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_puzzle.gd
FILL_SAVE_DIR="$CHECK_TMP/size-tap" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_size_tap.gd
FILL_SAVE_DIR="$CHECK_TMP/balance" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_balance.gd
FILL_SAVE_DIR="$CHECK_TMP/money-pay" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_money_pay.gd
FILL_SAVE_DIR="$CHECK_TMP/task-image" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_task_image.gd
FILL_SAVE_DIR="$CHECK_TMP/code-tap" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_tap.gd
FILL_SAVE_DIR="$CHECK_TMP/code-grades" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_grades.gd
FILL_SAVE_DIR="$CHECK_TMP/code-specials" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_specials.gd
FILL_SAVE_DIR="$CHECK_TMP/code-simulator" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_simulator.gd
FILL_SAVE_DIR="$CHECK_TMP/code-program-bar" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_program_bar.gd
FILL_SAVE_DIR="$CHECK_TMP/code-retry" timeout 240 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_retry.gd
FILL_SAVE_DIR="$CHECK_TMP/code-blocks" timeout 240 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_blocks.gd
FILL_SAVE_DIR="$CHECK_TMP/code-board" timeout 240 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_board.gd
FILL_SAVE_DIR="$CHECK_TMP/code-hints" timeout 240 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_hints.gd
FILL_SAVE_DIR="$CHECK_TMP/code-tutorial" timeout 240 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_tutorial.gd
FILL_SAVE_DIR="$CHECK_TMP/code-levelmap" timeout 300 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_levelmap.gd
FILL_SAVE_DIR="$CHECK_TMP/code-conditions" timeout 300 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_conditions.gd
FILL_SAVE_DIR="$CHECK_TMP/code-level-editor" timeout 300 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_level_editor.gd
FILL_SAVE_DIR="$CHECK_TMP/code-concepts" timeout 300 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_concepts.gd
FILL_SAVE_DIR="$CHECK_TMP/code-bonus" timeout 300 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_code_bonus.gd

echo "[10/10] Führerschein, Sticker + Garten"
FILL_SAVE_DIR="$CHECK_TMP/fuehrerschein" timeout 180 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_fuehrerschein.gd
FILL_SAVE_DIR="$CHECK_TMP/stickers" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_stickers.gd
FILL_SAVE_DIR="$CHECK_TMP/sticker-book" timeout 120 "$GODOT_BIN" --headless --path . \
  --script res://tools/check_sticker_book.gd

echo "Alle Prüfungen bestanden."
