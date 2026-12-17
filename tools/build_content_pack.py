#!/usr/bin/env python3
"""Baut aus bestehenden Lehrplan-Abschnitten ein Fill-Content-Paket.

Beispiel-Spec (pack.json):

{
  "pack_id": "deutsch-k2-2026-11",
  "title": "Deutsch Klasse 2 – November 2026",
  "version": "2026.11.1",
  "author": "Fill-Team",
  "language": "de",
  "min_app_version": "1.0.0",
  "sections": [
    {"file": "data/lessons/deutsch_k2.json", "id": "de_k2_s03"},
    {"file": "data/lessons/deutsch_k2.json", "id": "de_k2_s04"}
  ]
}

Aufruf:
  python3 tools/build_content_pack.py --spec pack.json --out build/packs/de-k2-2026-11.fillpack.json
  python3 tools/build_content_pack.py --check build/packs/de-k2-2026-11.fillpack.json

Das Ergebnis ist reines JSON (kein Code) und enthält eine SHA-256-Prüfsumme
in der danebenliegenden .sha256-Datei.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

FORMAT = "fill.contentpack"
FORMAT_VERSION = 1
MAX_BYTES = 2 * 1024 * 1024
MAX_SECTIONS = 100
MAX_TASKS_PER_SECTION = 50
MAX_TASKS_TOTAL = 5000

PREFIX_SUBJECTS = {
    "deutsch": "fill_deutsch",
    "english": "fill_english",
    "sachunterricht": "fill_sachunterricht",
    "medien": "fill_medienkompetenz",
    "code": "fill_code",
}

SUPPORTED_SUBJECTS = set(PREFIX_SUBJECTS.values()) | {"fill_math"}

TASK_TYPES = {
    "mixed", "numpad", "visual_numpad", "drag_count", "choice", "color_choice", "drag", "audio",
    "dictation", "keyboard", "order", "match_pairs", "memory", "sort_bins",
    "scene_tap", "story", "spot_error", "number_line", "balance",
    "bar_model", "clock_set", "money_pay", "trace", "tap_rhythm",
    "teach_fill", "experiment", "scenario", "source_check", "learn_quiz",
    "place_parts", "puzzle", "code", "parsons", "predict", "trace_path",
    "wimmel",
}

SAFE_ID = re.compile(r"^[A-Za-z0-9._-]{1,64}$")


def is_safe_id(value: str) -> bool:
    return bool(SAFE_ID.match(value)) and ".." not in value and value not in {".", ".."}


def fail(message: str) -> None:
    print(f"FEHLER: {message}", file=sys.stderr)
    raise SystemExit(1)


def parse_lesson_file(path: Path) -> tuple[str, int]:
    name = path.name
    match = re.match(r"^(deutsch|english|sachunterricht|medien|code)_k(\d)\.json$", name)
    if not match:
        fail(f"Dateiname nicht zuordenbar: {name}")
    prefix, grade = match.group(1), int(match.group(2))
    return PREFIX_SUBJECTS[prefix], grade


def load_section(spec: dict) -> tuple[str, int, dict]:
    if "section" in spec:
        subject = str(spec.get("subject", "")).strip()
        grade = int(spec.get("grade", -1))
        section = spec["section"]
    else:
        file_name = str(spec.get("file", "")).strip()
        if not file_name:
            fail("Abschnitt ohne 'file' oder 'section'.")
        path = (ROOT / file_name).resolve()
        if ROOT not in path.parents:
            fail(f"Pfad außerhalb des Projekts: {file_name}")
        if not path.exists():
            fail(f"Lehrplan-Datei fehlt: {file_name}")
        subject, grade = parse_lesson_file(path)
        wanted = str(spec.get("id", "")).strip()
        data = json.loads(path.read_text(encoding="utf-8"))
        section = next(
            (s for s in data.get("sections", []) if str(s.get("id", "")) == wanted),
            None,
        )
        if section is None:
            fail(f"Abschnitt '{wanted}' fehlt in {file_name}.")
        section = json.loads(json.dumps(section))
        override = str(spec.get("title", "")).strip()
        if override:
            section["title"] = override
    if not isinstance(section, dict):
        fail("Abschnitt ist kein Objekt.")
    section = json.loads(json.dumps(section))
    section.pop("_generated_path", None)
    return subject, grade, section


def validate(payload: dict) -> None:
    if payload.get("format") != FORMAT:
        fail(f"Format muss '{FORMAT}' sein.")
    if payload.get("format_version") != FORMAT_VERSION:
        fail(f"format_version muss {FORMAT_VERSION} sein.")
    if not is_safe_id(str(payload.get("pack_id", ""))):
        fail("pack_id fehlt oder enthält ungültige Zeichen.")
    for key in ("title", "version"):
        if not str(payload.get(key, "")).strip():
            fail(f"'{key}' fehlt.")
    sections = payload.get("sections")
    if not isinstance(sections, list) or not sections:
        fail("keine Abschnitte im Paket.")
    if len(sections) > MAX_SECTIONS:
        fail(f"zu viele Abschnitte (max. {MAX_SECTIONS}).")
    seen_sections: set[str] = set()
    total_tasks = 0
    for entry in sections:
        subject = str(entry.get("subject", ""))
        if subject not in SUPPORTED_SUBJECTS:
            fail(f"unbekanntes Fach: {subject}")
        grade = int(entry.get("grade", -1))
        if not 0 <= grade <= 4:
            fail("ungültige Klassenstufe.")
        if subject in {"fill_english", "fill_code"} and grade < 1:
            fail(f"{subject} beginnt in Klasse 1.")
        section = entry.get("section")
        if not isinstance(section, dict):
            fail("Abschnitt fehlt.")
        section_id = str(section.get("id", ""))
        if not is_safe_id(section_id):
            fail("ungültige Abschnitts-ID.")
        if section_id in seen_sections:
            fail(f"doppelte Abschnitts-ID: {section_id}")
        seen_sections.add(section_id)
        if not str(section.get("title", "")).strip():
            fail(f"Abschnitt {section_id} hat keinen Titel.")
        section_type = str(section.get("type", "choice")).lower()
        if section_type not in TASK_TYPES:
            fail(f"unbekannter Aufgabentyp: {section_type}")
        tasks = section.get("tasks")
        if not isinstance(tasks, list) or not tasks:
            fail(f"Abschnitt {section_id} hat keine Aufgaben.")
        if len(tasks) > MAX_TASKS_PER_SECTION:
            fail(f"Abschnitt {section_id} hat zu viele Aufgaben.")
        seen_tasks: set[str] = set()
        for task in tasks:
            if not isinstance(task, dict):
                fail(f"ungültige Aufgabe in {section_id}.")
            task_id = str(task.get("id", ""))
            if not task_id or task_id in seen_tasks:
                fail(f"fehlende oder doppelte Aufgaben-ID in {section_id}.")
            seen_tasks.add(task_id)
            task_type = str(task.get("type", section_type)).lower()
            if task_type not in TASK_TYPES:
                fail(f"unbekannter Aufgabentyp: {task_type}")
            if not any(
                str(task.get(key, "")).strip()
                for key in ("prompt", "spoken", "command")
            ):
                fail(f"Aufgabe {task_id} hat keinen Text.")
        total_tasks += len(tasks)
    if total_tasks > MAX_TASKS_TOTAL:
        fail(f"zu viele Aufgaben im Paket (max. {MAX_TASKS_TOTAL}).")
    encoded = json.dumps(payload, ensure_ascii=False, indent="\t").encode("utf-8")
    if len(encoded) > MAX_BYTES:
        fail(f"Paket zu groß ({len(encoded)} Bytes, max. {MAX_BYTES}).")


def build(spec_path: Path, out_path: Path) -> None:
    spec = json.loads(spec_path.read_text(encoding="utf-8"))
    entries = []
    for item in spec.get("sections", []):
        subject, grade, section = load_section(item)
        entries.append({"subject": subject, "grade": grade, "section": section})
    payload = {
        "format": FORMAT,
        "format_version": FORMAT_VERSION,
        "pack_id": str(spec.get("pack_id", "")).strip(),
        "title": str(spec.get("title", "")).strip(),
        "version": str(spec.get("version", "")).strip(),
        "author": str(spec.get("author", "")).strip(),
        "language": str(spec.get("language", "de")).strip() or "de",
        "created_at": str(spec.get("created_at", "")).strip(),
        "min_app_version": str(spec.get("min_app_version", "1.0.0")).strip(),
        "sections": entries,
    }
    validate(payload)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    text = json.dumps(payload, ensure_ascii=False, indent="\t") + "\n"
    out_path.write_text(text, encoding="utf-8")
    digest = hashlib.sha256(text.encode("utf-8")).hexdigest()
    out_path.with_suffix(out_path.suffix + ".sha256").write_text(
        f"{digest}  {out_path.name}\n", encoding="utf-8"
    )
    task_count = sum(len(e["section"].get("tasks", [])) for e in entries)
    print(f"OK: {out_path} ({len(entries)} Abschnitte, {task_count} Aufgaben)")
    print(f"SHA-256: {digest}")


def check(path: Path) -> None:
    if not path.exists():
        fail(f"Paket fehlt: {path}")
    raw = path.read_bytes()
    if len(raw) > MAX_BYTES:
        fail(f"Paket zu groß ({len(raw)} Bytes).")
    try:
        payload = json.loads(raw.decode("utf-8"))
    except UnicodeDecodeError:
        fail("Paket ist kein UTF-8.")
    validate(payload)
    digest = hashlib.sha256(raw).hexdigest()
    sidecar = path.with_suffix(path.suffix + ".sha256")
    if sidecar.exists():
        expected = sidecar.read_text(encoding="utf-8").split()[0]
        if expected != digest:
            fail("SHA-256 stimmt nicht mit der .sha256-Datei überein.")
    print(f"OK: {path} (SHA-256 {digest})")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--spec", type=Path, help="Spec-JSON mit Abschnitten")
    parser.add_argument("--out", type=Path, help="Zielpfad des Pakets")
    parser.add_argument("--check", type=Path, help="Bestehendes Paket prüfen")
    args = parser.parse_args()
    if args.check:
        check(args.check)
        return
    if not args.spec or not args.out:
        parser.error("--spec und --out sind nötig (oder --check).")
    build(args.spec, args.out)


if __name__ == "__main__":
    main()
