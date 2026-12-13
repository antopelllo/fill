#!/usr/bin/env python3
"""Erzeugt das Wasserfarben-Papier für die Lektionskarten.

Die Karte ist bewusst ohne Text und ohne Motiv: Sie dient als Hintergrund
für die dynamischen Karten in MyLessonsView. Der goldene Shine-Shader liegt
später als Material auf dieser Textur.

Aufruf:
    python3 tools/generate_lesson_card.py
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "ui" / "lessons" / "lesson_card.png"

SIZE = (1024, 600)
PAPER = (255, 251, 239, 255)
PAPER_EDGE = (231, 217, 182, 255)
TEAL = (47, 125, 134, 80)
GOLD = (217, 154, 0, 90)


def _rounded_mask(radius: int, inset: int = 0) -> Image.Image:
    mask = Image.new("L", SIZE, 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle(
        (inset, inset, SIZE[0] - 1 - inset, SIZE[1] - 1 - inset),
        radius=radius,
        fill=255,
    )
    return mask


def main() -> None:
    image = Image.new("RGBA", SIZE, (0, 0, 0, 0))

    # weicher Kontaktschatten
    shadow = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(shadow)
    shadow_draw.rounded_rectangle((18, 24, SIZE[0] - 18, SIZE[1] - 12), radius=44, fill=(38, 28, 12, 70))
    shadow = shadow.filter(ImageFilter.GaussianBlur(18))
    image.alpha_composite(shadow)

    # Papierfläche
    paper_mask = _rounded_mask(40, 10)
    paper = Image.new("RGBA", SIZE, PAPER)
    noise = Image.effect_noise(SIZE, 18).convert("L")
    noise = noise.filter(ImageFilter.GaussianBlur(1.2))
    grain = Image.new("RGBA", SIZE, (255, 255, 255, 0))
    grain.putalpha(noise.point(lambda value: int(abs(value - 128) * 0.08)))
    paper = Image.alpha_composite(paper, grain)
    image.paste(paper, (0, 0), paper_mask)

    draw = ImageDraw.Draw(image)
    # leicht unregelmäßige Wasserfarben-Kante
    for inset, color, width in ((10, PAPER_EDGE, 3), (16, TEAL, 1), (22, GOLD, 1)):
        draw.rounded_rectangle(
            (inset, inset, SIZE[0] - 1 - inset, SIZE[1] - 1 - inset),
            radius=40 - inset // 3,
            outline=color,
            width=width,
        )

    # kleine gemalte Ecken
    for x, y in ((28, 28), (SIZE[0] - 28, 28), (28, SIZE[1] - 28), (SIZE[0] - 28, SIZE[1] - 28)):
        draw.arc((x - 20, y - 20, x + 20, y + 20), 0, 360, fill=(217, 154, 0, 60), width=2)

    image.save(OUT, optimize=True)
    print(f"  {OUT.relative_to(ROOT)} ({SIZE[0]}×{SIZE[1]})")


if __name__ == "__main__":
    main()
