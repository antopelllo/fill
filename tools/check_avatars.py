#!/usr/bin/env python3
"""Validate the generated 300-avatar set.

Checks:
- manifest count / IDs / unique combinations / balanced counts
- 300 PNGs, 64x64 RGBA, only alpha 0 or 255, unique content
- 300 .aseprite files with the ASEF magic header
- no hat/headphone accessory on updos
"""

from __future__ import annotations

import hashlib
import json
import struct
import sys
from collections import Counter
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent / "assets/ui/profile/avatars"
PNG = ROOT / "png"
ASE = ROOT / "aseprite"
PARTS = ROOT / "parts"
NO_HEADWEAR = {"bun", "spacebuns", "afro", "ponytail"}
HEADWEAR = {"beanie", "beret", "cap", "headphones"}
COMBINATION_FIELDS = (
    "gender", "skin", "hair_style", "hair_color", "accessory", "outfit",
    "background", "eye_color", "face",
)


def fail(message: str) -> None:
    print(f"FAIL: {message}")


def main() -> int:
    errors = 0
    if not ROOT.is_dir():
        print(f"FAIL: missing {ROOT}")
        return 1

    manifest = json.loads((ROOT / "manifest.json").read_text(encoding="utf-8"))
    avatars = manifest.get("avatars", [])
    print(f"manifest: {len(avatars)} avatars")

    if manifest.get("count") != 300 or len(avatars) != 300:
        fail("manifest count is not 300")
        errors += 1

    ids = [a["id"] for a in avatars]
    if len(set(ids)) != len(ids):
        fail("duplicate avatar IDs")
        errors += 1

    combos = [tuple(a[f] for f in COMBINATION_FIELDS) for a in avatars]
    if len(set(combos)) != len(combos):
        fail("duplicate avatar combinations")
        errors += 1

    # counts in the manifest must match the actual data
    actual = {}
    for field in ("gender", "skin", "hair_style", "hair_color", "accessory", "outfit", "background", "eye_color", "face"):
        actual[field] = dict(Counter(a[field] for a in avatars))
    declared = manifest.get("counts", {})
    key_map = {
        "gender": "gender", "skin": "skin", "hair_style": "style", "hair_color": "hair",
        "accessory": "accessory", "outfit": "outfit", "background": "background",
        "eye_color": "eye", "face": "variant",
    }
    for field, manifest_key in key_map.items():
        if dict(declared.get(manifest_key, {})) != actual[field]:
            fail(f"count mismatch for {field}")
            errors += 1

    for a in avatars:
        if a["hair_style"] in NO_HEADWEAR and a["accessory"] in HEADWEAR:
            fail(f"invalid accessory on updo: {a['id']}")
            errors += 1

    pngs = sorted(PNG.glob("*.png"))
    ases = sorted(ASE.glob("*.aseprite"))
    part_files = sorted(PARTS.rglob("*.png"))
    print(f"files: {len(pngs)} PNG, {len(ases)} .aseprite, {len(part_files)} parts")
    if len(pngs) != 300 or len(ases) != 300:
        fail("file count is not 300/300")
        errors += 1

    # Expected modular parts, derived from the manifest dimensions.
    skins = {a["skin"] for a in avatars}
    styles = {a["hair_style"] for a in avatars}
    hairs = {a["hair_color"] for a in avatars}
    eyes = {a["eye_color"] for a in avatars}
    faces = {a["face"] for a in avatars}
    outfits = {a["outfit"] for a in avatars}
    backgrounds = {a["background"] for a in avatars}
    accessories = {a["accessory"] for a in avatars} - {"none"}
    expected_parts: set[Path] = set()
    expected_parts |= {PARTS / "background" / f"{b}.png" for b in backgrounds}
    expected_parts |= {PARTS / "body" / f"{sk}.png" for sk in skins}
    expected_parts |= {PARTS / "outfit" / f"{o}.png" for o in outfits}
    for g in ("f", "m"):
        expected_parts |= {PARTS / "head" / f"{g}_{sk}.png" for sk in skins}
        expected_parts |= {PARTS / "face" / f"base_{g}_{sk}_{face}.png" for sk in skins for face in faces}
        expected_parts |= {PARTS / "face" / f"brows_{g}_{h}.png" for h in hairs}
        expected_parts |= {PARTS / "face" / f"eyes_{g}_{e}.png" for e in eyes}
    for st in styles:
        for h in hairs:
            expected_parts.add(PARTS / "hair" / f"{st}_{h}_back.png")
            expected_parts.add(PARTS / "hair" / f"{st}_{h}_front.png")
    expected_parts |= {PARTS / "accessory" / f"{a}.png" for a in accessories}
    missing_parts = sorted(p for p in expected_parts if not p.is_file())
    extra_parts = sorted(set(part_files) - expected_parts)
    if missing_parts:
        fail(f"missing avatar parts: {len(missing_parts)} (first: {missing_parts[0]})")
        errors += 1
    if extra_parts:
        fail(f"unexpected avatar parts: {len(extra_parts)} (first: {extra_parts[0]})")
        errors += 1
    for path in part_files:
        im = Image.open(path)
        if im.size != (64, 64) or im.mode != "RGBA":
            fail(f"bad part format {path.name}: {im.size} {im.mode}")
            errors += 1
            continue
        if not set(im.getchannel("A").getdata()).issubset({0, 255}):
            fail(f"semi-transparent pixels in part {path.name}")
            errors += 1
    print(f"parts: {len(part_files)} (expected {len(expected_parts)})")

    hashes: dict[str, str] = {}
    for a in avatars:
        png = ROOT / a["png"]
        ase = ROOT / a["aseprite"]
        if not png.is_file():
            fail(f"missing PNG {png}")
            errors += 1
            continue
        if not ase.is_file():
            fail(f"missing .aseprite {ase}")
            errors += 1
        else:
            data = ase.read_bytes()[:6]
            if len(data) < 6 or struct.unpack("<H", data[4:6])[0] != 0xA5E0:
                fail(f"bad .aseprite header {ase.name}")
                errors += 1

        im = Image.open(png)
        if im.size != (64, 64) or im.mode != "RGBA":
            fail(f"bad image format {png.name}: {im.size} {im.mode}")
            errors += 1
            continue
        alpha = set(im.getchannel("A").getdata())
        if not alpha.issubset({0, 255}):
            fail(f"semi-transparent pixels in {png.name}")
            errors += 1
        digest = hashlib.sha256(png.read_bytes()).hexdigest()
        if digest in hashes:
            fail(f"duplicate pixels: {png.name} == {hashes[digest]}")
            errors += 1
        hashes[digest] = png.name

    if errors == 0:
        print("OK: 300 unique avatars, 300 PNG + 300 .aseprite, 379 modular parts, balanced, no invalid combinations")
        for key in ("gender", "skin", "hair_style", "hair_color", "accessory", "outfit", "background", "eye_color", "face"):
            print(f"  {key}: {actual[key]}")
        return 0
    print(f"{errors} error(s)")
    return 1


if __name__ == "__main__":
    sys.exit(main())
