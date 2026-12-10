#!/usr/bin/env python3
"""Erzeugt die beiden Store-Grafiken im Wasserfarben-Stil.

Quellen:
  store/source/feature_bg_watercolor.webp   (Recraft, 2:1)
  store/source/itch_cover_bg_watercolor.webp (Recraft, 5:4)
  assets/mascot/hd/fill_wave.png
  assets/mascot/hd/fill_cheer.png

Ergebnis:
  store/feature-graphic-1024x500.png
  store/itch-cover-630x500.png

Aufruf: python3 tools/generate_store_graphics.py
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
FONT_REGULAR = ROOT / "assets/fonts/NotoSans-Regular.ttf"
FONT_BOLD = ROOT / "assets/fonts/NotoSans-Bold.ttf"

INK = (14, 74, 85)
TEAL = (30, 107, 117)
MUTED = (60, 107, 114)
ACCENT = (201, 138, 18)
CREAM = (255, 250, 236)


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONT_BOLD if bold else FONT_REGULAR), size)


def cover_resize(image: Image.Image, size: tuple[int, int]) -> Image.Image:
    """Füllt die Zielgröße, ohne das Seitenverhältnis zu verzerren."""
    target_w, target_h = size
    scale = max(target_w / image.width, target_h / image.height)
    resized = image.resize(
        (round(image.width * scale), round(image.height * scale)),
        Image.LANCZOS,
    )
    left = (resized.width - target_w) // 2
    top = (resized.height - target_h) // 2
    return resized.crop((left, top, left + target_w, top + target_h))


def rounded_panel(
    canvas: Image.Image,
    box: tuple[int, int, int, int],
    radius: int,
    fill: tuple[int, int, int, int],
) -> None:
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(shadow)
    shadow_draw.rounded_rectangle(
        (box[0], box[1] + 8, box[2], box[3] + 8),
        radius=radius,
        fill=(20, 50, 55, 95),
    )
    canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(14)))
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).rounded_rectangle(box, radius=radius, fill=fill)
    canvas.alpha_composite(layer)


def paste_fill(
    canvas: Image.Image,
    path: Path,
    height: int,
    left: int,
    bottom: int,
) -> None:
    fill = Image.open(path).convert("RGBA")
    scale = height / fill.height
    fill = fill.resize((round(fill.width * scale), height), Image.LANCZOS)

    # Weicher Kontaktschatten, damit Fill nicht auf dem Hintergrund schwebt.
    alpha = fill.getchannel("A").point(lambda value: int(value * 0.42))
    shadow = Image.new("RGBA", fill.size, (28, 54, 48, 0))
    shadow.putalpha(alpha.filter(ImageFilter.GaussianBlur(12)))
    canvas.alpha_composite(
        shadow,
        (left + 12, bottom - height + 18),
    )
    canvas.alpha_composite(fill, (left, bottom - height))


def draw_tracked(draw: ImageDraw.ImageDraw, xy: tuple[int, int], text: str,
                 font_obj: ImageFont.FreeTypeFont, fill: tuple[int, int, int],
                 tracking: int = 0) -> None:
    x, y = xy
    for char in text:
        draw.text((x, y), char, font=font_obj, fill=fill)
        x += draw.textlength(char, font=font_obj) + tracking


def feature_graphic() -> None:
    canvas = cover_resize(
        Image.open(ROOT / "store/source/feature_bg_watercolor.webp").convert("RGB"),
        (1024, 500),
    ).convert("RGBA")

    paste_fill(canvas, ROOT / "assets/mascot/hd/fill_wave.png", 356, 86, 488)
    rounded_panel(canvas, (548, 54, 990, 446), 26, (*CREAM, 236))

    draw = ImageDraw.Draw(canvas)
    draw_tracked(draw, (582, 72), "Fill", font(102, True), INK, tracking=-3)
    draw.rounded_rectangle((584, 190, 744, 198), radius=4, fill=ACCENT)
    draw.text((582, 212), "Lernen mit Freude", font=font(35, True), fill=ACCENT)
    draw.text((582, 262), "Vorschule bis Klasse 4", font=font(26), fill=INK)
    draw.text((582, 318), "Mathe · Deutsch · Englisch", font=font(21), fill=TEAL)
    draw.text((582, 346), "Code · Sach · Medien", font=font(21), fill=TEAL)
    draw.text((582, 406), "werbefrei · offline · ohne Tracking",
              font=font(18), fill=MUTED)

    canvas.convert("RGB").save(
        ROOT / "store/feature-graphic-1024x500.png", optimize=True
    )


def itch_cover() -> None:
    canvas = cover_resize(
        Image.open(ROOT / "store/source/itch_cover_bg_watercolor.webp").convert("RGB"),
        (630, 500),
    ).convert("RGBA")

    paste_fill(canvas, ROOT / "assets/mascot/hd/fill_cheer.png", 286, 338, 486)
    rounded_panel(canvas, (24, 38, 326, 462), 24, (*CREAM, 238))

    draw = ImageDraw.Draw(canvas)
    draw_tracked(draw, (52, 58), "Fill", font(76, True), INK, tracking=-2)
    draw.rounded_rectangle((54, 148, 184, 155), radius=3, fill=ACCENT)
    draw.text((52, 168), "Lernabenteuer", font=font(26, True), fill=ACCENT)
    draw.text((52, 208), "Vorschule bis Klasse 4", font=font(19, True), fill=INK)
    draw.text((52, 254), "Mathe · Deutsch · Englisch", font=font(15), fill=TEAL)
    draw.text((52, 278), "Code · Sach · Medien", font=font(15), fill=TEAL)
    draw.text((52, 320), "Tierstimmen · Minigames", font=font(15), fill=TEAL)
    draw.text((52, 344), "Vorlesen · Elternbereich", font=font(15), fill=TEAL)
    draw.text((52, 412), "MIT-Code · werbefrei · offline",
              font=font(13), fill=MUTED)

    canvas.convert("RGB").save(
        ROOT / "store/itch-cover-630x500.png", optimize=True
    )


def main() -> None:
    feature_graphic()
    itch_cover()
    print("store/feature-graphic-1024x500.png")
    print("store/itch-cover-630x500.png")


if __name__ == "__main__":
    main()
