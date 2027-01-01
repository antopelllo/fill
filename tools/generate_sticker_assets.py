#!/usr/bin/env python3
"""Erzeugt die Sammel-Sticker für das Sticker-Album.

Seit 27.12.2026 ist jeder Sticker nur noch eine Handzeichnung – ohne
Emblem, Rahmen oder Medaille dahinter. Den weißen Stanzrand und den Schatten
zeichnet das Stickerbuch (`assets/shaders/sticker_cut.gdshader`).

- Fach-Sticker (`set_*`): das Fach-Motiv (Home-Fächer-Icons, Mathe_Trophaee,
  Kamera_Trophaee bzw. die Einzelmotive in `GRADE_ICON_OVERRIDES`, u. a. von
  Dante Filippello) mit einem kleinen Papier-Schildchen „K0“…„K4“ unten
  rechts. Das Schildchen ist je Seltenheit eingefärbt: Papier (common),
  Himmelblau (rare), Gold (legendary).
- Klassen-Sticker (`grade_k*`): je eine handgezeichnete Fill-Pose
  (`GRADE_FILL_POSES`) mit Klassen-Schildchen.
- Meister-Sticker (`mastery_*`): das Fach-Motiv mit goldenem
  „Meister“-Schildchen.
- Code-Sterne (`code_stars_k*`): der Sticker-Laptop von Dante Filippello mit
  dem gezeichneten Stern und Klassen-Schildchen.
- Die Wochen-Trophäe gibt es in zwei handgezeichneten Varianten
  (`source/weekly_trophy_drawn.png` und `source/weekly_trophy_alt_drawn.png`);
  sie werden abwechselnd je Woche vergeben.

Gleichzeitig entsteht `data/stickers.json` als Katalog für das Album und die
Belohnungslogik. Fertig gezeichnete Einzel-Sticker gehören nach
`assets/ui/stickers/drawn/<sticker_id>.png`; die nimmt das Stickerbuch
direkt, ohne dieses Skript.

Aufruf:
    python3 tools/generate_sticker_assets.py
"""
from __future__ import annotations

import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "ui" / "stickers" / "source"
OUT = ROOT / "assets" / "ui" / "stickers"
CATALOG = ROOT / "data" / "stickers.json"
FONT = ROOT / "assets" / "fonts" / "NotoSans-Bold.ttf"

GRADE_LABELS = ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"]
GRADE_SHORT = ["K0", "K1", "K2", "K3", "K4"]
CODE_STICKER_ICON = "res://assets/ui/source/laptop_sticker_drawn_original.png"
SUBJECTS = [
    ("math", "fill_math", "Mathe", "res://assets/ui/source/mathe_trophaee_drawn_original.png", [0, 1, 2, 3, 4]),
    ("deutsch", "fill_deutsch", "Deutsch", "res://assets/ui/home/icons/animated/deutsch.png", [0, 1, 2, 3, 4]),
    ("english", "fill_english", "Englisch", "res://assets/ui/home/icons/animated/englisch.png", [1, 2, 3, 4]),
    ("sach", "fill_sachunterricht", "Sachunterricht", "res://assets/ui/home/icons/animated/sach.png", [0, 1, 2, 3, 4]),
    ("code", "fill_code", "Code", CODE_STICKER_ICON, [0, 1, 2, 3, 4]),
    ("medien", "fill_medienkompetenz", "Medien", "res://assets/ui/source/kamera_trophaee_drawn_original.png", [0, 1, 2, 3, 4]),
]
# Eigene Meister-Trophäe für Medien (Radio); Mathe nutzt Mathe_Trophaee bereits
# für Fach- und Meister-Sticker.
MASTERY_ICONS = {
    "medien": "res://assets/ui/source/radio_trophaee_drawn_original.png",
}
# Handzeichnungen von Dante Filippello (CC BY-NC-SA 4.0) für einzelne Fach-Sticker.
GRADE_ICON_OVERRIDES = {
    ("sach", 1): "res://assets/ui/source/sonne_sticker_drawn_original.png",
    ("sach", 4): "res://assets/ui/source/tippi_drawn_original.png",
    ("code", 1): "res://assets/ui/source/ps5_mann_sticker_drawn_original.png",
    ("medien", 0): "res://assets/ui/source/box_sticker_drawn_original.png",
    ("medien", 1): "res://assets/ui/source/sprechblase_medien_drawn_original.png",
    # Handzeichnungen des Projektauftraggebers (31.12.2026, MIT), passend zum
    # Klassenstoff: Fotos & Einverständnis (Medien K2), Tiere & Pflanzen
    # (Sach K0), Zähne & Gesundheit (Sach K2), Weather (Englisch K3).
    ("medien", 2): "res://assets/ui/source/fotograf_sticker_drawn_original.png",
    ("code", 2): "res://assets/ui/source/handy_sticker_drawn_original.png",
    ("sach", 0): "res://assets/ui/source/maus_sticker_drawn_original.png",
    ("sach", 2): "res://assets/ui/source/dusche_sticker_drawn_original.png",
    ("english", 3): "res://assets/ui/source/sonne_rot_sticker_drawn_original.png",
}
RARITY_BY_GRADE = ["common", "common", "rare", "rare", "legendary"]
GRADE_COINS = [2, 3, 4, 5, 6]
RARITY_GRADE = ["rare", "rare", "rare", "legendary", "legendary"]
GRADE_BADGE_COINS = 15
MASTERY_COINS = 30
CODE_STAR_COINS = 5
CODE_STAR_GRADES = [1, 2, 3, 4]
CODE_STAR_MIN = 25


def _trim(image: Image.Image, threshold: int = 24) -> Image.Image:
    pixels = image.load()
    for y in range(image.height):
        for x in range(image.width):
            red, green, blue, alpha = pixels[x, y]
            if alpha < threshold:
                pixels[x, y] = (0, 0, 0, 0)
    bbox = image.getchannel("A").getbbox()
    return image.crop(bbox) if bbox else image


def _fit(image: Image.Image, size: int) -> Image.Image:
    return ImageOps.contain(image, (size, size), Image.Resampling.LANCZOS)


def _paste_center(canvas: Image.Image, image: Image.Image) -> None:
    canvas.alpha_composite(
        image,
        ((canvas.width - image.width) // 2, (canvas.height - image.height) // 2),
    )


def _source(name: str) -> Path:
    """Basisbild aus `source/`; eine gezeichnete `<name>_drawn.png` hat Vorrang."""
    base = SOURCE / name
    drawn = base.with_name(base.stem + "_drawn" + base.suffix)
    return drawn if drawn.exists() else base


INK = "#3B3226"
# Schildchen-Farbe je Seltenheit (Papier, Himmelblau, Gold).
TAG_COLORS = {"common": "#FFF6DC", "rare": "#CDE8F6", "legendary": "#FFD94A"}
STAR_ICON = "res://assets/ui/source/stern_drawn_original.png"
# Handgezeichnete Fill-Posen für die Klassen-Sticker K0–K4.
GRADE_FILL_POSES = [
    "res://assets/mascot/source/fill_wave_drawn_original.png",
    "res://assets/mascot/source/fill_point_drawn_original.png",
    "res://assets/mascot/source/fill_jump_side_drawn_original.png",
    "res://assets/mascot/source/fill_flight_drawn_original.png",
    "res://assets/mascot/source/fill_cheer_drawn_original.png",
]
CANVAS = 512


def _motif(path: str, box: tuple[int, int]) -> Image.Image:
    image = Image.open(ROOT / path.removeprefix("res://")).convert("RGBA")
    return ImageOps.contain(_trim(image), box, Image.Resampling.LANCZOS)


def _tag(text: str, color: str, font_size: int, angle: float) -> Image.Image:
    """Kleines Papier-Schildchen mit Filzstift-Rand, leicht schräg."""
    font = ImageFont.truetype(str(FONT), font_size)
    left, top, right, bottom = font.getbbox(text)
    pad_x, pad_y = int(font_size * 0.42), int(font_size * 0.26)
    width = right - left + pad_x * 2
    height = bottom - top + pad_y * 2
    tag = Image.new("RGBA", (width + 12, height + 12), (0, 0, 0, 0))
    draw = ImageDraw.Draw(tag)
    radius = int(height * 0.32)
    draw.rounded_rectangle((6, 6, width + 5, height + 5), radius, fill=color, outline=INK, width=5)
    draw.text((6 + pad_x - left, 6 + pad_y - top), text, font=font, fill=INK)
    return tag.rotate(angle, resample=Image.Resampling.BICUBIC, expand=True)


def _paste_at(canvas: Image.Image, image: Image.Image, center: tuple[float, float]) -> None:
    canvas.alpha_composite(image, (int(center[0] - image.width / 2), int(center[1] - image.height / 2)))


def _finish(canvas: Image.Image) -> Image.Image:
    """Auf 256 px verkleinern; das Motiv füllt die Fläche mit wenigen Pixeln Rand."""
    bbox = canvas.getchannel("A").getbbox()
    if bbox:
        canvas = canvas.crop(bbox)
    framed = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    _paste_center(framed, ImageOps.contain(canvas, (CANVAS - 20, CANVAS - 20), Image.Resampling.LANCZOS))
    return framed.resize((256, 256), Image.Resampling.LANCZOS)


def _compose_subject_grade(rarity: str, icon_path: str, grade: int) -> Image.Image:
    """Nur die Zeichnung, unten rechts ein kleines Klassen-Schildchen."""
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    motif = _motif(icon_path, (440, 430))
    _paste_at(canvas, motif, (CANVAS / 2, 226))
    tag = _tag(GRADE_SHORT[grade], TAG_COLORS[rarity], 58, 7)
    _paste_at(canvas, tag, (CANVAS - tag.width / 2 - 26, CANVAS - tag.height / 2 - 18))
    return _finish(canvas)


def _compose_grade(grade: int) -> Image.Image:
    """Klassen-Sticker: handgezeichnete Fill-Pose mit Klassen-Schildchen."""
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    motif = _motif(GRADE_FILL_POSES[grade], (420, 440))
    _paste_at(canvas, motif, (CANVAS / 2, 222))
    tag = _tag(GRADE_SHORT[grade], TAG_COLORS[RARITY_GRADE[grade]], 66, -5)
    _paste_at(canvas, tag, (CANVAS / 2 + 120, CANVAS - tag.height / 2 - 18))
    return _finish(canvas)


def _compose_mastery(icon_path: str) -> Image.Image:
    """Meister-Sticker: Zeichnung mit goldenem „Meister“-Schildchen."""
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    motif = _motif(icon_path, (450, 400))
    _paste_at(canvas, motif, (CANVAS / 2, 212))
    tag = _tag("Meister", TAG_COLORS["legendary"], 52, -4)
    _paste_at(canvas, tag, (CANVAS / 2, CANVAS - tag.height / 2 - 18))
    return _finish(canvas)


def _compose_code_stars(icon_path: str, grade: int) -> Image.Image:
    """Code-Sterne: Laptop, daneben der gezeichnete Stern, dazu das Klassen-Schildchen."""
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    motif = _motif(icon_path, (390, 380))
    _paste_at(canvas, motif, (CANVAS / 2 - 30, 250))
    star = _motif(STAR_ICON, (190, 170)).rotate(-12, resample=Image.Resampling.BICUBIC, expand=True)
    _paste_at(canvas, star, (CANVAS - star.width / 2 - 14, star.height / 2 + 10))
    tag = _tag(GRADE_SHORT[grade], TAG_COLORS[RARITY_GRADE[grade]], 58, 7)
    _paste_at(canvas, tag, (CANVAS - tag.width / 2 - 26, CANVAS - tag.height / 2 - 18))
    return _finish(canvas)


def _compose_trophy(name: str) -> Image.Image:
    canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    trophy = Image.open(_source(name)).convert("RGBA")
    _paste_center(canvas, _fit(_trim(trophy), 460))
    return canvas.resize((256, 256), Image.Resampling.LANCZOS)


def _unlock_rays() -> Image.Image:
    # Prozeduraler Wasserfarben-Sonnenkranz für den Freischalt-Screen.
    size = 512
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    center = size * 0.5
    for index in range(28):
        start = index * (360.0 / 28.0)
        end = start + 6.4
        alpha = 42 if index % 2 == 0 else 16
        points = [(center, center)]
        for angle in (start, end):
            radians = math.radians(angle)
            points.append((center + math.cos(radians) * 500.0, center + math.sin(radians) * 500.0))
        draw.polygon(points, fill=(255, 229, 150, alpha))
    canvas = canvas.filter(ImageFilter.GaussianBlur(4))
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    glow_pixels = glow.load()
    for y in range(size):
        for x in range(size):
            distance = math.hypot((x - center) / center, (y - center) / center)
            alpha = int(max(0.0, 1.0 - distance) ** 2 * 82)
            if alpha > 0:
                glow_pixels[x, y] = (255, 238, 176, alpha)
    glow = glow.filter(ImageFilter.GaussianBlur(12))
    glow.alpha_composite(canvas)
    return glow


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    stickers: list[dict] = []

    for key, subject_id, name, icon_path, grades in SUBJECTS:
        for grade in grades:
            sticker_id = f"set_{key}_k{grade}"
            rarity = RARITY_BY_GRADE[grade]
            override = GRADE_ICON_OVERRIDES.get((key, grade))
            image = _compose_subject_grade(rarity, override or icon_path, grade)
            image.save(OUT / f"{sticker_id}.png", optimize=True)
            stickers.append(
                {
                    "id": sticker_id,
                    "kind": "subject_grade",
                    "subject_key": key,
                    "subject_id": subject_id,
                    "grade": grade,
                    "title": f"{name} · {GRADE_LABELS[grade]}",
                    "short_title": f"{name} {GRADE_SHORT[grade]}",
                    "rarity": rarity,
                    "coins": GRADE_COINS[grade],
                    "art": f"res://assets/ui/stickers/{sticker_id}.png",
                }
            )

    for grade in range(5):
        sticker_id = f"grade_k{grade}"
        image = _compose_grade(grade)
        image.save(OUT / f"{sticker_id}.png", optimize=True)
        stickers.append(
            {
                "id": sticker_id,
                "kind": "grade",
                "grade": grade,
                "title": f"{GRADE_LABELS[grade]} geschafft",
                "short_title": GRADE_LABELS[grade],
                "rarity": RARITY_GRADE[grade],
                "coins": GRADE_BADGE_COINS,
                "art": f"res://assets/ui/stickers/{sticker_id}.png",
            }
        )

    for key, subject_id, name, icon_path, _grades in SUBJECTS:
        sticker_id = f"mastery_{key}"
        mastery_icon_path = MASTERY_ICONS.get(key, icon_path)
        image = _compose_mastery(mastery_icon_path)
        image.save(OUT / f"{sticker_id}.png", optimize=True)
        stickers.append(
            {
                "id": sticker_id,
                "kind": "mastery",
                "subject_key": key,
                "subject_id": subject_id,
                "title": f"{name}-Meister",
                "short_title": f"{name}-Meister",
                "rarity": "legendary",
                "coins": MASTERY_COINS,
                "art": f"res://assets/ui/stickers/{sticker_id}.png",
            }
        )

    for grade in CODE_STAR_GRADES:
        sticker_id = f"code_stars_k{grade}"
        image = _compose_code_stars(CODE_STICKER_ICON, grade)
        image.save(OUT / f"{sticker_id}.png", optimize=True)
        stickers.append(
            {
                "id": sticker_id,
                "kind": "code_stars",
                "subject_key": "code",
                "subject_id": "fill_code",
                "grade": grade,
                "min_stars": CODE_STAR_MIN,
                "title": f"Code-Sterne · {GRADE_LABELS[grade]}",
                "short_title": f"Sterne {GRADE_SHORT[grade]}",
                "rarity": RARITY_GRADE[grade],
                "coins": CODE_STAR_COINS,
                "art": f"res://assets/ui/stickers/{sticker_id}.png",
            }
        )

    trophy = _compose_trophy("weekly_trophy.png")
    trophy.save(OUT / "weekly_trophy.png", optimize=True)
    trophy_alt = _compose_trophy("weekly_trophy_alt.png")
    trophy_alt.save(OUT / "weekly_trophy_alt.png", optimize=True)
    rays = _unlock_rays()
    rays.save(OUT / "unlock_rays.png", optimize=True)

    catalog = {
        "version": 1,
        "total": len(stickers),
        "grade_labels": GRADE_LABELS,
        "subjects": [
            {"key": key, "id": subject_id, "name": name, "grades": grades}
            for key, subject_id, name, _icon, grades in SUBJECTS
        ],
        "stickers": stickers,
    }
    CATALOG.parent.mkdir(parents=True, exist_ok=True)
    CATALOG.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"generate_sticker_assets: {len(stickers)} Sticker + 2 Wochen-Trophäen → {CATALOG.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
