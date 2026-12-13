#!/usr/bin/env python3
"""Erzeugt die Sammel-Sticker für das Sticker-Album.

Die Rahmen, Medaillen und Trophäen stammen als freigestellte Recraft-Assets
aus `assets/ui/stickers/source/`. Hier werden sie zugeschnitten und mit den
Fach-Icons, Klassen-Kürzeln und Seltenheits-Rahmen zu 40 eigenständigen
Stickern komponiert. Gleichzeitig entsteht `data/stickers.json` als Katalog
für das Album und die Belohnungslogik.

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
SUBJECTS = [
    ("math", "fill_math", "Mathe", "res://assets/ui/subjects/subject_math.png", [0, 1, 2, 3, 4]),
    ("deutsch", "fill_deutsch", "Deutsch", "res://assets/ui/subjects/subject_deutsch.png", [0, 1, 2, 3, 4]),
    ("english", "fill_english", "Englisch", "res://assets/ui/subjects/subject_english.png", [1, 2, 3, 4]),
    ("sach", "fill_sachunterricht", "Sachunterricht", "res://assets/ui/subjects/subject_sach.png", [0, 1, 2, 3, 4]),
    ("code", "fill_code", "Code", "res://assets/ui/subjects/subject_code.png", [0, 1, 2, 3, 4]),
    ("medien", "fill_medienkompetenz", "Medien", "res://assets/ui/subjects/subject_medien.png", [0, 1, 2, 3, 4]),
]
RARITY_BY_GRADE = ["common", "common", "rare", "rare", "legendary"]
GRADE_COINS = [2, 3, 4, 5, 6]
RARITY_FRAMES = {
    "common": "frame_common.png",
    "rare": "frame_rare.png",
    "legendary": "frame_legendary.png",
}
RARITY_GRADE = ["rare", "rare", "rare", "legendary", "legendary"]
GRADE_BADGE_COINS = 15
MASTERY_COINS = 30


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


def _draw_text(canvas: Image.Image, text: str, size: int, y: int, fill: str) -> None:
    font = ImageFont.truetype(str(FONT), size)
    draw = ImageDraw.Draw(canvas)
    draw.text(
        (canvas.width // 2, y),
        text,
        font=font,
        fill=fill,
        anchor="mm",
        stroke_width=2,
        stroke_fill="#FFF4D6",
    )


def _subject_icon(path: str, size: int = 190) -> Image.Image:
    icon = Image.open(ROOT / path.removeprefix("res://")).convert("RGBA")
    return icon.resize((size, size), Image.Resampling.LANCZOS)


def _frame(rarity: str) -> Image.Image:
    frame = Image.open(SOURCE / RARITY_FRAMES[rarity]).convert("RGBA")
    return _fit(_trim(frame), 480)


def _compose_subject_grade(rarity: str, icon: Image.Image, grade: int) -> Image.Image:
    canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    _paste_center(canvas, _frame(rarity))
    canvas.alpha_composite(icon, ((512 - icon.width) // 2, 140))
    _draw_text(canvas, GRADE_SHORT[grade], 44, 402, "#5A3A18")
    return canvas.resize((256, 256), Image.Resampling.LANCZOS)


def _compose_grade(grade: int) -> Image.Image:
    canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    medal = Image.open(SOURCE / "grade_medal.png").convert("RGBA")
    _paste_center(canvas, _fit(_trim(medal), 480))
    _draw_text(canvas, GRADE_SHORT[grade], 72, 238, "#5A3A18")
    return canvas.resize((256, 256), Image.Resampling.LANCZOS)


def _compose_mastery(icon: Image.Image) -> Image.Image:
    canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    laurel = Image.open(SOURCE / "mastery_laurel.png").convert("RGBA")
    _paste_center(canvas, _fit(_trim(laurel), 480))
    icon = icon.resize((210, 210), Image.Resampling.LANCZOS)
    canvas.alpha_composite(icon, ((512 - icon.width) // 2, 145))
    return canvas.resize((256, 256), Image.Resampling.LANCZOS)


def _compose_trophy() -> Image.Image:
    canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    trophy = Image.open(SOURCE / "weekly_trophy.png").convert("RGBA")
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
        icon = _subject_icon(icon_path)
        for grade in grades:
            sticker_id = f"set_{key}_k{grade}"
            rarity = RARITY_BY_GRADE[grade]
            image = _compose_subject_grade(rarity, icon, grade)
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
        image = _compose_mastery(_subject_icon(icon_path))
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

    trophy = _compose_trophy()
    trophy.save(OUT / "weekly_trophy.png", optimize=True)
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
    print(f"generate_sticker_assets: {len(stickers)} Sticker + Wochen-Trophäe → {CATALOG.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
