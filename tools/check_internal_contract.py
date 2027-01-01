#!/usr/bin/env python3
"""Prüft den Refactoring-Vertrag zwischen Tools/Tests und den großen Fassaden.

Die Godot-Prüfskripte greifen über call()/get()/set() auf private Methoden und
Variablen von TaskGenerator und LessonShell zu. Diese Namen sind ein
inoffizieller Vertrag: Beim Auslagern von Code dürfen sie nicht verschwinden,
sondern müssen als delegierende Fassade erhalten bleiben.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Diese Namen gehören in den Tools zu MathGenerator, nicht zu TaskGenerator.
MATH_GENERATOR_NAMES = {"get_sections", "generate_section"}

PUBLIC_LESSON_SHELL = {
    "setup",
    "set_task",
    "show_feedback",
    "show_result",
    "show_unavailable",
    "set_result_copy",
    "set_result_menu_label",
    "set_result_restart_label",
    "play_reward_animation",
    "back_button",
}

REQUIRED_SIGNALS = {
    "TaskGenerator": ["back_requested"],
    "LessonShell": [
        "answer_submitted",
        "feedback_finished",
        "feedback_choice",
        "wimmel_completed",
        "back_requested",
        "restart_requested",
        "menu_requested",
        "exit_confirmed",
    ],
}

REQUIRED_CONSTANTS = {
    "TaskGenerator": ["TASK_TYPES", "TYPE_ORDER", "COMMON_KEYS", "COLOR_PALETTE"],
}

errors: list[str] = []


def collect_tool_names(var_names: tuple[str, ...]) -> set[str]:
    pattern = re.compile(
        r"\b(?:" + "|".join(re.escape(name) for name in var_names) + r")\.(?:call|get|set)\(\"([^\"]+)\""
    )
    names: set[str] = set()
    for tool in sorted((ROOT / "tools").glob("*.gd")):
        text = tool.read_text(encoding="utf-8", errors="replace")
        for match in pattern.finditer(text):
            names.add(match.group(1))
    return names


def has_member(source: str, name: str) -> bool:
    patterns = [
        rf"^func\s+{re.escape(name)}\s*\(",
        rf"^static\s+func\s+{re.escape(name)}\s*\(",
        rf"^(?:@onready\s+)?var\s+{re.escape(name)}\b",
        rf"^const\s+{re.escape(name)}\b",
        rf"^signal\s+{re.escape(name)}\b",
    ]
    return any(re.search(pattern, source, re.MULTILINE) for pattern in patterns)


def check_members(label: str, path: Path, names: set[str]) -> None:
    if not path.is_file():
        errors.append(f"{label}: Datei fehlt: {path.relative_to(ROOT)}")
        return
    source = path.read_text(encoding="utf-8", errors="replace")
    for name in sorted(names):
        if not has_member(source, name):
            errors.append(f"{label}: Vertragsname fehlt in {path.name}: {name}")


def check_required(label: str, source: str, names: set[str]) -> None:
    for name in sorted(names):
        if not has_member(source, name):
            errors.append(f"{label}: Pflicht-Eintrag fehlt: {name}")


def main() -> int:
    generator_path = ROOT / "src/parent_zone/TaskGenerator.gd"
    shell_path = ROOT / "src/core_ui/LessonShell.gd"
    generator_src = generator_path.read_text(encoding="utf-8") if generator_path.is_file() else ""
    shell_src = shell_path.read_text(encoding="utf-8") if shell_path.is_file() else ""

    generator_names = collect_tool_names(("generator",)) - MATH_GENERATOR_NAMES
    shell_names = collect_tool_names(("shell", "_shell")) | PUBLIC_LESSON_SHELL
    check_members("TaskGenerator", generator_path, generator_names)
    check_members("LessonShell", shell_path, shell_names)
    check_required("TaskGenerator", generator_src, REQUIRED_CONSTANTS.get("TaskGenerator", set()))
    check_required("LessonShell", shell_src, REQUIRED_SIGNALS.get("LessonShell", set()))
    check_required("TaskGenerator", generator_src, REQUIRED_SIGNALS.get("TaskGenerator", set()))

    # Szenen und Runner dürfen nicht versehentlich umbenannt/verschoben werden.
    for required in (
        "src/parent_zone/TaskGenerator.tscn",
        "src/core_ui/LessonShell.tscn",
        "src/core_ui/TaskPreviewOverlay.tscn",
        "data/task_types.json",
    ):
        if not (ROOT / required).is_file():
            errors.append(f"Pfad fehlt: {required}")

    if errors:
        for error in errors:
            print("check_internal_contract: " + error, file=sys.stderr)
        return 1
    print(
        "check_internal_contract: OK "
        f"(TaskGenerator {len(generator_names)} Namen, LessonShell {len(shell_names)} Namen)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
