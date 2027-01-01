#!/usr/bin/env python3
"""Prüft das Repository auf versehentliche Secrets und Build-Artefakte.

Geprüft wird:
- export_presets.cfg: keine ausgefüllten Keystore-Pfade/Passwörter
- keine Schlüsseldateien (.keystore, .jks, .p12, .pepk) im Tracked-Set
- keine Build-Ordner (build/, dist/, android/, .godot/) im Tracked-Set
- keine großen Binärdateien (> 5 MiB) im Tracked-Set oder in der Git-Historie
- keine offensichtlichen Token/Private-Key-Muster in getrackten Textdateien
- die wichtigsten .gitignore-Regeln sind vorhanden
- docs/screenshots ist eine aktuelle Kopie von store/screenshots

Aufruf: python3 tools/check_repo_hygiene.py
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAX_TRACKED_BYTES = 5 * 1024 * 1024
MAX_HISTORY_BYTES = 5 * 1024 * 1024

BLOCKED_PREFIXES = ("build/", "dist/", "android/", ".godot/")
BLOCKED_SUFFIXES = (".apk", ".aab", ".pck", ".zip", ".wasm", ".onnx",
                    ".keystore", ".jks", ".p12", ".pepk")
REQUIRED_IGNORES = [
    "build/",
    "dist/",
    "android/",
    "*.keystore",
    "*.jks",
    "assets/tts/piper/voices/*.onnx",
    "assets/tts/web/piper_phonemize.*",
]
SECRET_PATTERNS = [
    ("private key", re.compile(r"BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY")),
    ("github token", re.compile(r"\bgh[pousr]_[A-Za-z0-9]{20,}")),
    ("fine-grained github token", re.compile(r"\bgithub_pat_[A-Za-z0-9_]{20,}")),
    ("gitlab token", re.compile(r"\bglpat-[A-Za-z0-9_-]{20,}")),
    ("aws key", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("keystore password", re.compile(r'keystore/(?:release|debug)_password="[^"]+"')),
]


def git(*args: str, input_text: str | None = None) -> str:
    result = subprocess.run(
        ["git", *args], cwd=ROOT, input=input_text,
        capture_output=True, text=True, check=True,
    )
    return result.stdout


def fail(errors: list[str]) -> int:
    for error in errors:
        print("check_repo_hygiene: " + error, file=sys.stderr)
    return 1


def check_screenshot_copies(errors: list[str]) -> None:
    """docs/screenshots wird von GitHub Pages ausgeliefert und muss die
    Store-Aufnahmen unverändert spiegeln (Git speichert gleiche Blobs nur einmal)."""
    store = ROOT / "store" / "screenshots"
    docs = ROOT / "docs" / "screenshots"
    if not store.is_dir() or not docs.is_dir():
        return
    for path in sorted(docs.glob("*.png")):
        mirror = store / path.name
        if not mirror.is_file():
            errors.append(f"docs/screenshots/{path.name} fehlt in store/screenshots/")
        elif mirror.read_bytes() != path.read_bytes():
            errors.append(f"docs/screenshots/{path.name} weicht von store/screenshots/ ab")


def main() -> int:
    errors: list[str] = []

    presets = ROOT / "export_presets.cfg"
    if not presets.exists():
        errors.append("export_presets.cfg fehlt (Presets für Builds werden gebraucht).")
    else:
        for number, line in enumerate(presets.read_text(encoding="utf-8").splitlines(), 1):
            match = re.match(r'^(keystore/[^=]+)="(.*)"$', line.strip())
            if match and match.group(2):
                errors.append(
                    f"export_presets.cfg:{number}: {match.group(1)} ist gesetzt. "
                    "Keystore-Zugangsdaten nur über Umgebungsvariablen, nie im Repo."
                )

    tracked = [name for name in git("ls-files", "-z").split("\0") if name]
    for name in tracked:
        if name.startswith(BLOCKED_PREFIXES):
            errors.append(f"Build-/Tool-Ordner ist getrackt: {name}")
        if name.endswith(BLOCKED_SUFFIXES):
            errors.append(f"Build-/Schlüsseldatei ist getrackt: {name}")
        if name.startswith("assets/tts/web/piper_phonemize.") or name.startswith("assets/tts/piper/linux-x86_64/"):
            errors.append(f"Piper-Binärdatei ist getrackt: {name}")
        path = ROOT / name
        if path.is_file() and path.stat().st_size > MAX_TRACKED_BYTES:
            errors.append(f"Datei größer als 5 MiB im Tracked-Set: {name}")

        if path.is_file() and not name.endswith((".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico", ".ttf", ".otf")):
            sample = path.read_bytes()[: 1024 * 1024]
            if b"\0" not in sample:
                text = sample.decode("utf-8", "ignore")
                for label, pattern in SECRET_PATTERNS:
                    if pattern.search(text):
                        errors.append(f"Mögliches Secret ({label}) in getrackter Datei: {name}")
                        break

    # Auch gelöschte, aber noch in der Historie befindliche große Blobs finden.
    try:
        objects = git("rev-list", "--objects", "--all").splitlines()
        request = "\n".join(line.split(" ", 1)[0] for line in objects if line)
        info = git("cat-file", "--batch-check=%(objecttype) %(objectsize) %(rest)",
                   input_text=request + "\n")
        for line in info.splitlines():
            parts = line.split(" ", 2)
            if len(parts) == 3 and parts[0] == "blob" and int(parts[1]) > MAX_HISTORY_BYTES:
                errors.append(f"Großer Blob in der Git-Historie: {parts[2]} ({int(parts[1]) // 1024} KiB)")
    except (subprocess.CalledProcessError, ValueError) as exc:
        errors.append(f"Git-Historie nicht prüfbar: {exc}")

    ignore_text = (ROOT / ".gitignore").read_text(encoding="utf-8") if (ROOT / ".gitignore").exists() else ""
    for pattern in REQUIRED_IGNORES:
        if pattern not in ignore_text:
            errors.append(f".gitignore-Regel fehlt: {pattern}")

    check_screenshot_copies(errors)

    if errors:
        return fail(errors)

    largest = 0
    for name in tracked:
        path = ROOT / name
        if path.is_file():
            largest = max(largest, path.stat().st_size)
    print(f"check_repo_hygiene: OK ({len(tracked)} getrackte Dateien, "
          f"größte {largest // 1024} KiB, keine Secrets/Build-Artefakte)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
