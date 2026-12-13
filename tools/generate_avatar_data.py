#!/usr/bin/env python3
"""Generate src/data/AvatarCatalog.gd from the avatar manifest.

Run after tools/generate_avatars.lua when the 300-avatar set changes.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "assets/ui/profile/avatars/manifest.json"
OUT = ROOT / "src/data/AvatarCatalog.gd"

STYLE_LABELS = {
    "crop": "Kurzer Schnitt", "sidepart": "Seitenscheitel", "bob": "Bob",
    "long": "Lang", "wavy": "Wellig", "ponytail": "Pferdeschwanz",
    "lowpony": "Tiefer Pferdeschwanz", "braids": "Zöpfe", "bun": "Dutt",
    "spacebuns": "Space Buns", "afro": "Afro", "pixie": "Pixie",
}
ACCESSORY_LABELS = {
    "none": "Ohne", "glasses_round": "Runde Brille", "glasses_square": "Eckige Brille",
    "beanie": "Beanie", "beret": "Béret", "bow": "Schleife", "headphones": "Kopfhörer",
    "cap": "Cap", "flower": "Blumen-Clip", "stars": "Stern-Clips",
}
SKIN_LABELS = {
    "porcelain": "Porzellan", "fair": "Hell", "light": "Licht", "tan": "Tan",
    "olive": "Oliv", "brown": "Braun", "deep": "Dunkel", "rich": "Tief",
}
HAIR_LABELS = {
    "black": "Schwarz", "darkbrown": "Dunkelbraun", "brown": "Braun", "auburn": "Kastanie",
    "blonde": "Blond", "platinum": "Platin", "ginger": "Ingwer", "teal": "Petrol",
    "lavender": "Lavendel", "pink": "Pink",
}
OUTFIT_LABELS = {
    "coral": "T-Shirt · Koralle", "teal": "Hoodie · Petrol", "mustard": "Pullover · Senf",
    "denim": "Latzhose · Denim", "leaf": "Poloshirt · Grün", "grape": "Cardigan · Traube",
    "rose": "Jacke · Rosé", "navy": "Tunika · Marine",
}
BG_LABELS = {"cream": "Creme", "mint": "Minze", "sky": "Himmel", "peach": "Pfirsich"}
EYE_LABELS = {"brown": "Braun", "hazel": "Hasel", "green": "Grün", "blue": "Blau", "gray": "Grau"}
FACE_LABELS = {"smile": "Lächeln", "open": "Offen", "neutral": "Neutral", "freckles": "Sommersprossen"}
GENDER_LABELS = {"m": "Junge", "f": "Mädchen"}
SKIN_COLORS = {
    "porcelain": "#f8d9c0", "fair": "#f2c9a8", "light": "#e8b48c", "tan": "#d69a6e",
    "olive": "#b97b52", "brown": "#945c3b", "deep": "#6e3f2a", "rich": "#4a2a1e",
}
HAIR_COLORS = {
    "black": "#3a2f46", "darkbrown": "#4a3024", "brown": "#7a4a2e", "auburn": "#a34a2a",
    "blonde": "#e8c16a", "platinum": "#e9e2d0", "ginger": "#c85a2e", "teal": "#2f8f8a",
    "lavender": "#8a6bb5", "pink": "#d56a8c",
}
EYE_COLORS = {
    "brown": "#8a5a38", "hazel": "#a38a4a", "green": "#4f8f65", "blue": "#4f7fa8", "gray": "#7a8490",
}
BG_COLORS = {"cream": "#f6ead8", "mint": "#d8efe4", "sky": "#d8e8f6", "peach": "#f6ddd0"}


LEGACY = [
    ("girl", "f", "brown", "fair", "coral", "sky", "brown", "smile", "Mädchen"),
    ("boy", "m", "black", "fair", "teal", "sky", "brown", "smile", "Junge"),
    ("neutral", "n", "brown", "light", "leaf", "sky", "brown", "smile", "Neutral"),
]


def gdstr(value: str) -> str:
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'


def gddict(name: str, values: dict[str, str]) -> str:
    body = ", ".join(f"{gdstr(k)}: {gdstr(v)}" for k, v in values.items())
    return f"const {name} := {{{body}}}\n"


def entry(a: dict) -> str:
    fields = [
        f'"id": {gdstr(a["id"])}',
        f'"gender": {gdstr(a["gender"])}',
        f'"style": {gdstr(a["hair_style"])}',
        f'"hair": {gdstr(a["hair_color"])}',
        f'"skin": {gdstr(a["skin"])}',
        f'"accessory": {gdstr(a["accessory"])}',
        f'"outfit": {gdstr(a["outfit"])}',
        f'"bg": {gdstr(a["background"])}',
        f'"eye": {gdstr(a["eye_color"])}',
        f'"face": {gdstr(a["face"])}',
    ]
    return "  {" + ", ".join(fields) + "}"


def main() -> None:
    avatars = json.loads(MANIFEST.read_text(encoding="utf-8"))["avatars"]
    parts = [
        "class_name AvatarCatalog\n",
        "extends RefCounted\n\n",
        "## Generated from assets/ui/profile/avatars/manifest.json.\n",
        "## Do not hand-edit the entries; run tools/generate_avatar_data.py.\n\n",
        gddict("STYLE_LABELS", STYLE_LABELS) + "\n",
        gddict("ACCESSORY_LABELS", ACCESSORY_LABELS) + "\n",
        gddict("SKIN_LABELS", SKIN_LABELS) + "\n",
        gddict("HAIR_LABELS", HAIR_LABELS) + "\n",
        gddict("OUTFIT_LABELS", OUTFIT_LABELS) + "\n",
        gddict("BACKGROUND_LABELS", BG_LABELS) + "\n",
        gddict("EYE_LABELS", EYE_LABELS) + "\n",
        gddict("FACE_LABELS", FACE_LABELS) + "\n",
        gddict("GENDER_LABELS", GENDER_LABELS) + "\n",
        gddict("SKIN_COLORS", SKIN_COLORS) + "\n",
        gddict("HAIR_COLORS", HAIR_COLORS) + "\n",
        gddict("EYE_COLORS", EYE_COLORS) + "\n",
        gddict("BG_COLORS", BG_COLORS) + "\n",
        'const AVATAR_DIR := "res://assets/ui/profile/avatars/png/"\n\n',
        "const ENTRIES := [\n" + ",\n".join(entry(a) for a in avatars) + "\n]\n\n",
    ]
    legacy = []
    for avatar_id, gender, hair, skin, outfit, bg, eye, face, label in LEGACY:
        legacy.append(
            "  {" + ", ".join([
                f'"id": {gdstr(avatar_id)}', f'"gender": {gdstr(gender)}',
                f'"style": "klassisch"', f'"hair": {gdstr(hair)}', f'"skin": {gdstr(skin)}',
                f'"accessory": "none"', f'"outfit": {gdstr(outfit)}', f'"bg": {gdstr(bg)}',
                f'"eye": {gdstr(eye)}', f'"face": {gdstr(face)}',
                f'"legacy_label": {gdstr(label)}',
            ]) + "}"
        )
    parts.append("const LEGACY := [\n" + ",\n".join(legacy) + "\n]\n\n")
    parts.append('''static func is_valid_id(avatar_id: String) -> bool:
\tif not avatar_id.begins_with("avatar_"):
\t\treturn false
\tvar number := avatar_id.substr(7)
\treturn number.length() == 3 and number.is_valid_int() and int(number) >= 1 and int(number) <= 300


static func find(avatar_id: String) -> Dictionary:
\tfor entry in ENTRIES:
\t\tif str(entry["id"]) == avatar_id:
\t\t\treturn entry
\tfor entry in LEGACY:
\t\tif str(entry["id"]) == avatar_id:
\t\t\treturn entry
\treturn {}


static func path_for(avatar_id: String) -> String:
\tif is_valid_id(avatar_id):
\t\treturn AVATAR_DIR + avatar_id + ".png"
\tfor entry in LEGACY:
\t\tif str(entry["id"]) == avatar_id:
\t\t\treturn "res://assets/ui/profile/avatar_%s.png" % avatar_id
\treturn "res://assets/ui/profile/avatar_girl.png"


static func label(entry: Dictionary, field: String) -> String:
\tif field == "style":
\t\treturn str(STYLE_LABELS.get(entry.get("style", ""), entry.get("style", "")))
\tif field == "accessory":
\t\treturn str(ACCESSORY_LABELS.get(entry.get("accessory", ""), entry.get("accessory", "")))
\tif field == "skin":
\t\treturn str(SKIN_LABELS.get(entry.get("skin", ""), entry.get("skin", "")))
\tif field == "hair":
\t\treturn str(HAIR_LABELS.get(entry.get("hair", ""), entry.get("hair", "")))
\tif field == "outfit":
\t\treturn str(OUTFIT_LABELS.get(entry.get("outfit", ""), entry.get("outfit", "")))
\tif field == "bg":
\t\treturn str(BACKGROUND_LABELS.get(entry.get("bg", ""), entry.get("bg", "")))
\tif field == "eye":
\t\treturn str(EYE_LABELS.get(entry.get("eye", ""), entry.get("eye", "")))
\tif field == "face":
\t\treturn str(FACE_LABELS.get(entry.get("face", ""), entry.get("face", "")))
\tif field == "gender":
\t\treturn str(GENDER_LABELS.get(entry.get("gender", ""), entry.get("gender", "")))
\treturn ""


static func title(entry: Dictionary) -> String:
\tif entry.has("legacy_label"):
\t\treturn "Klassisch · " + str(entry["legacy_label"])
\treturn "#%s · %s · %s" % [str(entry.get("id", "")).trim_prefix("avatar_"), label(entry, "style"), label(entry, "accessory")]


static func search_text(entry: Dictionary) -> String:
\tvar parts := PackedStringArray([
\t\tstr(entry.get("id", "")),
\t\tlabel(entry, "gender"), label(entry, "style"), label(entry, "accessory"),
\t\tlabel(entry, "skin"), label(entry, "hair"), label(entry, "outfit"),
\t\tlabel(entry, "eye"), label(entry, "face"), label(entry, "bg"),
\t])
\tif entry.has("legacy_label"):
\t\tparts.append(str(entry["legacy_label"]))
\t\tparts.append("klassisch")
\treturn " ".join(parts).to_lower()
''')
    content = "".join(parts)
    if "--check" in sys.argv[1:]:
        current = OUT.read_text(encoding="utf-8") if OUT.exists() else ""
        if current != content:
            print(f"FAIL: {OUT} is stale; run tools/generate_avatar_data.py", file=sys.stderr)
            raise SystemExit(1)
        print(f"OK: {OUT} is up to date")
        return
    OUT.write_text(content, encoding="utf-8")
    print(f"wrote {OUT} ({OUT.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
