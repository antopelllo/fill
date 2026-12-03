#!/usr/bin/env python3
"""Prüft, ob Version, Zähler und Screenshots in der Doku zum Repo-Stand passen.

Geprüft wird:
- App-Version und versionCode in project.godot, export_presets.cfg,
  fdroid/org.fill.learning.yml, CHANGELOG, SECURITY, RELEASE_GUIDE,
  STORE_LISTING, README und docs/index.html
- Aufgaben-/Abschnittszahlen in HANDOFF, ARCHITECTURE und CHANGELOG
  (gegen die Ausgabe von tools/validate_lessons.py)
- Bildanzahl der Bildbibliothek in HANDOFF und ARCHITECTURE
- Store-Screenshots: store/screenshots und docs/screenshots sind identisch,
  alle im README/docs/index.html referenzierten Bilder existieren
- die wichtigsten Store-Grafiken liegen vor

Historische Einträge (z. B. ältere CHANGELOG-Abschnitte oder „Letzte
Änderungen“ in HANDOFF) werden absichtlich nicht geprüft.

Aufruf: python3 tools/check_docs_sync.py [--verbose]
"""
from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VERSION_RE = r"(\d+\.\d+\.\d+)"

errors: list[str] = []
notes: list[str] = []


def read(rel: str) -> str:
    path = ROOT / rel
    if not path.is_file():
        errors.append(f"{rel} fehlt")
        return ""
    return path.read_text(encoding="utf-8")


def error(message: str) -> None:
    errors.append(message)


def note(message: str) -> None:
    notes.append(message)


def parse_int(text: str) -> int:
    return int(text.replace(".", ""))


def first_match(text: str, pattern: str) -> re.Match[str] | None:
    return re.search(pattern, text, re.MULTILINE)


def check_version() -> tuple[str, int]:
    project = read("project.godot")
    match = first_match(project, r'^config/version="([^"]+)"$')
    if not match:
        error("project.godot: config/version fehlt")
        version = ""
    else:
        version = match.group(1)
    note(f"App-Version: {version or '?'}")

    presets = read("export_presets.cfg")
    names = re.findall(r'^version/name="([^"]*)"$', presets, re.MULTILINE)
    codes = [int(value) for value in re.findall(r'^version/code=(\d+)$', presets, re.MULTILINE)]
    if not names or not codes:
        error("export_presets.cfg: version/name oder version/code fehlt")
        code = 0
    else:
        code = codes[0]
        if len(set(codes)) != 1:
            error(f"export_presets.cfg: versionCode ist nicht einheitlich: {sorted(set(codes))}")
        if len(set(names)) != 1:
            error(f"export_presets.cfg: version/name ist nicht einheitlich: {sorted(set(names))}")
        elif names[0] != version:
            error(f"export_presets.cfg: version/name={names[0]}, project.godot={version}")
        if len(set(codes)) == 1 and code < 1:
            error("export_presets.cfg: versionCode muss positiv sein")
    note(f"versionCode: {code or '?'}")

    fdroid = read("fdroid/org.fill.learning.yml")
    for label, pattern, expected in (
        ("versionName", r'^\s*(?:-\s+)?versionName:\s*"([^"]+)"$', version),
        ("commit", r'^\s*(?:-\s+)?commit:\s*v(\S+)$', version),
        ("CurrentVersion", r'^CurrentVersion:\s*"([^"]+)"$', version),
    ):
        match = first_match(fdroid, pattern)
        if not match:
            error(f"fdroid/org.fill.learning.yml: {label} fehlt")
        elif match.group(1) != expected:
            error(f"fdroid/org.fill.learning.yml: {label}={match.group(1)}, erwartet {expected}")
    for label, pattern, expected in (
        ("versionCode", r'^\s*(?:-\s+)?versionCode:\s*(\d+)$', code),
        ("CurrentVersionCode", r'^CurrentVersionCode:\s*(\d+)$', code),
    ):
        match = first_match(fdroid, pattern)
        if not match:
            error(f"fdroid/org.fill.learning.yml: {label} fehlt")
        elif int(match.group(1)) != expected:
            error(f"fdroid/org.fill.learning.yml: {label}={match.group(1)}, erwartet {expected}")

    changelog = read("CHANGELOG.md")
    match = first_match(changelog, r"^## \[" + VERSION_RE + r"\]")
    if not match:
        error("CHANGELOG.md: kein Versionsabschnitt (## [x.y.z]) gefunden")
    elif match.group(1) != version:
        error(f"CHANGELOG.md: oberster Versionsabschnitt {match.group(1)}, project.godot={version}")

    checks = [
        ("SECURITY.md", r"Aktuell:\s*\*\*" + VERSION_RE + r"\*\*"),
        ("docs/RELEASE_GUIDE.md", r"Version " + VERSION_RE + r" \(versionCode " + str(code) + r"\)"),
        ("docs/STORE_LISTING.md", r"Version " + VERSION_RE),
        ("README.md", r"Echte Aufnahmen aus Fill " + VERSION_RE),
        ("docs/index.html", r"Echte Screenshots aus Fill " + VERSION_RE),
    ]
    for rel, pattern in checks:
        text = read(rel)
        match = first_match(text, pattern)
        if not match:
            error(f"{rel}: erwartete Versionsangabe nicht gefunden ({pattern})")
        elif match.group(1) != version:
            error(f"{rel}: Version {match.group(1)}, project.godot={version}")

    return version, code


def check_lesson_counts() -> None:
    try:
        result = subprocess.run(
            [sys.executable, "tools/validate_lessons.py"],
            cwd=ROOT, capture_output=True, text=True, check=True,
        )
    except (subprocess.CalledProcessError, FileNotFoundError) as exc:
        error(f"validate_lessons.py nicht ausführbar: {exc}")
        return

    match = re.search(r"(\d+) sections, (\d+) tasks", result.stdout)
    if not match:
        error("validate_lessons.py: Abschnitts-/Aufgabenzahl nicht erkennbar")
        return
    sections, tasks = int(match.group(1)), int(match.group(2))
    tasks_text = f"{tasks:,}".replace(",", ".")
    note(f"Aufgaben: {tasks_text} in {sections} Abschnitten")

    expected = [
        ("HANDOFF.md", r"Gesamt: \*\*([\d.]+) JSON-Aufgaben in (\d+) Abschnitten\*\*"),
        ("ARCHITECTURE.md", r"Gesamt: \*\*([\d.]+) Aufgaben in (\d+) Abschnitten\*\*"),
        ("CHANGELOG.md", r"Gesamtstand: ([\d.]+) JSON-Aufgaben in (\d+) Abschnitten"),
    ]
    for rel, pattern in expected:
        text = read(rel)
        match = first_match(text, pattern)
        if not match:
            error(f"{rel}: Gesamtzahl der Aufgaben nicht gefunden")
            continue
        found_tasks, found_sections = parse_int(match.group(1)), int(match.group(2))
        if (found_tasks, found_sections) != (tasks, sections):
            error(
                f"{rel}: {found_tasks} Aufgaben in {found_sections} Abschnitten, "
                f"tatsächlich {tasks} in {sections}"
            )


def check_picture_count() -> None:
    index_path = ROOT / "data" / "picture_index.json"
    try:
        pictures = json.loads(index_path.read_text(encoding="utf-8"))
        count = len(pictures)
    except (OSError, ValueError) as exc:
        error(f"data/picture_index.json nicht lesbar: {exc}")
        return
    note(f"Bildbibliothek: {count} Bilder")

    checks = [
        ("HANDOFF.md", r"Bildbibliothek: \*\*(\d+) Bilder\*\*"),
        ("ARCHITECTURE.md", r"alle (\d+) Bilder"),
    ]
    for rel, pattern in checks:
        match = first_match(read(rel), pattern)
        if not match:
            error(f"{rel}: Bildanzahl nicht gefunden")
        elif int(match.group(1)) != count:
            error(f"{rel}: {match.group(1)} Bilder, tatsächlich {count}")

    changelog = read("CHANGELOG.md")
    unreleased = re.search(r"^## \[Unreleased\](.*?)(?=^## \[)", changelog, re.MULTILINE | re.DOTALL)
    if unreleased:
        match = re.search(r"(\d+) Bilder insgesamt", unreleased.group(1))
        if match and int(match.group(1)) != count:
            error(f"CHANGELOG.md [Unreleased]: {match.group(1)} Bilder, tatsächlich {count}")


def check_screenshots() -> None:
    store = ROOT / "store" / "screenshots"
    docs = ROOT / "docs" / "screenshots"
    if not store.is_dir() or not docs.is_dir():
        error("store/screenshots oder docs/screenshots fehlt")
        return
    for folder, mirror, label in ((store, docs, "docs"), (docs, store, "store")):
        for path in sorted(folder.glob("*.png")):
            other = mirror / path.name
            if not other.is_file():
                error(f"{path.relative_to(ROOT)} fehlt als Kopie in {label}/")
            elif other.read_bytes() != path.read_bytes():
                error(f"{path.relative_to(ROOT)} weicht von {label}/{path.name} ab")

    for rel, folder in (("README.md", store), ("docs/index.html", docs)):
        text = read(rel)
        for name in sorted(set(re.findall(r'screenshots/([A-Za-z0-9_.-]+\.png)', text))):
            if not (folder / name).is_file():
                error(f"{rel}: verweist auf fehlendes Bild {folder.relative_to(ROOT)}/{name}")


def check_store_assets() -> None:
    for rel in (
        "store/icon-512.png",
        "store/feature-graphic-1024x500.png",
        "store/itch-cover-630x500.png",
    ):
        if not (ROOT / rel).is_file():
            error(f"{rel} fehlt")


def check_math_count() -> None:
    """Die aktuelle Zahl der generierten Mathe-Aufgaben muss überall gleich sein."""
    values: dict[str, set[str]] = {}
    for rel in ("README.md", "ARCHITECTURE.md", "RELEASE.md", "docs/index.html", "FEATURES.md"):
        text = read(rel)
        for match in re.finditer(
            r"(\d{1,3}\.\d{3})\s+(?:generierte\s+)?(?:Mathe-)?Aufgaben"
            r"(?!\s+in\s+\d+\s+Abschnitten)",
            text,
        ):
            values.setdefault(match.group(1), set()).add(rel)
    numbers = {value for value in values if value not in {"2.000", "2.080"}}
    if len(numbers) > 1:
        detail = ", ".join(f"{value} in {', '.join(sorted(values[value]))}" for value in sorted(numbers))
        error(f"Mathe-Aufgabenzahl ist nicht einheitlich: {detail}")


def main() -> int:
    verbose = "--verbose" in sys.argv[1:]
    check_version()
    check_lesson_counts()
    check_picture_count()
    check_screenshots()
    check_store_assets()
    check_math_count()

    if verbose:
        print("Gefundene Werte:")
        for entry in notes:
            print(f"  {entry}")

    if errors:
        for entry in errors:
            print("check_docs_sync: " + entry, file=sys.stderr)
        return 1

    print(f"check_docs_sync: OK ({'; '.join(notes)})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
