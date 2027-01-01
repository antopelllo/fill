#!/usr/bin/env python3
"""Erzeugt creator/task_types.js aus data/task_types.json.

Der HTML-Creator lädt die Typdefinitionen als normales Script, damit er auch
per Doppelklick (file://) ohne Server funktioniert. Die JSON-Datei wird aus
den Konstanten in src/parent_zone/TaskGenerator.gd erzeugt.

Aufruf:
    python3 tools/generate_creator_task_types.py
    python3 tools/generate_creator_task_types.py --check
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "data" / "task_types.json"
TARGET = ROOT / "creator" / "task_types.js"


def render() -> str:
    payload = json.loads(SOURCE.read_text(encoding="utf-8"))
    text = json.dumps(payload, ensure_ascii=False, indent=2)
    return (
        "// Automatisch erzeugt aus data/task_types.json.\n"
        "// Nicht von Hand bearbeiten: python3 tools/generate_creator_task_types.py\n"
        "window.FILL_TASK_TYPES = " + text + ";\n"
    )


def main() -> int:
    check_only = "--check" in sys.argv[1:]
    content = render()
    if check_only:
        existing = TARGET.read_text(encoding="utf-8") if TARGET.is_file() else ""
        if existing != content:
            print("creator/task_types.js ist nicht aktuell.", file=sys.stderr)
            return 1
        print("creator/task_types.js ist aktuell.")
        return 0
    TARGET.write_text(content, encoding="utf-8")
    print(f"creator/task_types.js geschrieben ({TARGET.stat().st_size} Bytes).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
