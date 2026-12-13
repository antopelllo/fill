#!/usr/bin/env python3
"""Erzeugt übergroße Bühnenhintergründe mit weichem Rand für alle Seitenverhältnisse.

Die sichtbare Szene bleibt exakt 2560×1440 (16:9) und entspricht dem
bisherigen 1280×720-Sicherheitsbereich. Drumherum wird eine 3456×1944 große
Fläche angelegt, deren Rand aus gespiegelten Bildkanten besteht und weich
gezeichnet wird. So füllt der Hintergrund auch 16:10-, 4:3- und 20:9-Bildschirme,
ohne dass die Szene doppelt erscheint oder UI-Elemente abgeschnitten werden.

Aufruf:
    python3 tools/generate_screen_bleed.py
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]

SAFE_SIZE = (2560, 1440)
CANVAS_SIZE = (3456, 1944)
MARGIN_X = (CANVAS_SIZE[0] - SAFE_SIZE[0]) // 2
MARGIN_Y = (CANVAS_SIZE[1] - SAFE_SIZE[1]) // 2
BLUR_RADIUS = 26
FEATHER_RADIUS = 56

TARGETS = (
    (
        ROOT / "assets" / "ui" / "home" / "home_bg_garden_mainmenu_baked.webp",
        ROOT / "assets" / "ui" / "home" / "home_bg_garden_mainmenu_bleed.webp",
    ),
    (
        ROOT / "assets" / "ui" / "fuehrerschein" / "bg_journey_medien.webp",
        ROOT / "assets" / "ui" / "fuehrerschein" / "bg_journey_medien_bleed.webp",
    ),
    (
        ROOT / "assets" / "ui" / "fuehrerschein" / "bg_journey_code.webp",
        ROOT / "assets" / "ui" / "fuehrerschein" / "bg_journey_code_bleed.webp",
    ),
    (
        ROOT / "assets" / "ui" / "lessons" / "lesson_room.webp",
        ROOT / "assets" / "ui" / "lessons" / "lesson_room_bleed.webp",
    ),
)


def _mirror_border(image: Image.Image) -> Image.Image:
    width, height = image.size
    canvas = Image.new("RGB", CANVAS_SIZE)
    canvas.paste(image, (MARGIN_X, MARGIN_Y))
    left = image.crop((0, 0, MARGIN_X, height)).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    right = image.crop((width - MARGIN_X, 0, width, height)).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    top = image.crop((0, 0, width, MARGIN_Y)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    bottom = image.crop((0, height - MARGIN_Y, width, height)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    canvas.paste(left, (0, MARGIN_Y))
    canvas.paste(right, (MARGIN_X + width, MARGIN_Y))
    canvas.paste(top, (MARGIN_X, 0))
    canvas.paste(bottom, (MARGIN_X, MARGIN_Y + height))
    top_left = (
        image.crop((0, 0, MARGIN_X, MARGIN_Y))
        .transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        .transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    )
    top_right = (
        image.crop((width - MARGIN_X, 0, width, MARGIN_Y))
        .transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        .transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    )
    bottom_left = (
        image.crop((0, height - MARGIN_Y, MARGIN_X, height))
        .transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        .transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    )
    bottom_right = (
        image.crop((width - MARGIN_X, height - MARGIN_Y, width, height))
        .transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        .transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    )
    canvas.paste(top_left, (0, 0))
    canvas.paste(top_right, (MARGIN_X + width, 0))
    canvas.paste(bottom_left, (0, MARGIN_Y + height))
    canvas.paste(bottom_right, (MARGIN_X + width, MARGIN_Y + height))
    return canvas


def build_bleed(source: Path, target: Path) -> None:
    image = Image.open(source).convert("RGB").resize(SAFE_SIZE, Image.Resampling.LANCZOS)
    canvas = _mirror_border(image)
    blurred = canvas.filter(ImageFilter.GaussianBlur(BLUR_RADIUS))
    mask = Image.new("L", CANVAS_SIZE, 255)
    draw = ImageDraw.Draw(mask)
    safe_rect = (
        MARGIN_X,
        MARGIN_Y,
        MARGIN_X + SAFE_SIZE[0] - 1,
        MARGIN_Y + SAFE_SIZE[1] - 1,
    )
    draw.rectangle(safe_rect, fill=0)
    mask = mask.filter(ImageFilter.GaussianBlur(FEATHER_RADIUS))
    # Der 16:9-Sicherheitsbereich bleibt vollständig scharf; nur der Rand
    # blendet nach außen in die gespiegelte, weiche Fläche über.
    draw = ImageDraw.Draw(mask)
    draw.rectangle(safe_rect, fill=0)
    out = Image.composite(blurred, canvas, mask)
    out.save(target, format="WEBP", quality=92, method=6)
    print(f"  {target.relative_to(ROOT)} ({out.width}×{out.height})")


def main() -> None:
    for source, target in TARGETS:
        if not source.exists():
            raise SystemExit(f"Quelle fehlt: {source.relative_to(ROOT)}")
        build_bleed(source, target)


if __name__ == "__main__":
    main()
