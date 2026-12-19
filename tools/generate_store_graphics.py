#!/usr/bin/env python3
"""Erzeugt die beiden Store-Grafiken im Wasserfarben-Stil.

Quellen:
  assets/wimmel/scenes/hafen.webp   (Fills Wimmelwelt, Szene „Am Hafen“)
  assets/mascot/hd/fill_wave.png    (optional für Varianten)
  store/source/feature_bg_watercolor.webp (ältere Garten-Bühne, Reserve)
  store/source/itch_cover_bg_watercolor.webp (ältere Bühne, Reserve)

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
Wimmel_BG = ROOT / "assets/wimmel/scenes/hafen.webp"

INK = (14, 74, 85)
TEAL = (30, 107, 117)
MUTED = (60, 107, 114)
ACCENT = (201, 138, 18)
CREAM = (255, 250, 236)


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONT_BOLD if bold else FONT_REGULAR), size)


def cover_resize(
    image: Image.Image,
    size: tuple[int, int],
    focus_x: float = 0.5,
    focus_y: float = 0.5,
) -> Image.Image:
    """Füllt die Zielgröße, ohne das Seitenverhältnis zu verzerren."""
    target_w, target_h = size
    scale = max(target_w / image.width, target_h / image.height)
    resized = image.resize(
        (round(image.width * scale), round(image.height * scale)),
        Image.LANCZOS,
    )
    left = round((resized.width - target_w) * focus_x)
    top = round((resized.height - target_h) * focus_y)
    left = max(0, min(left, resized.width - target_w))
    top = max(0, min(top, resized.height - target_h))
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
        Image.open(Wimmel_BG).convert("RGB"),
        (1024, 500),
        focus_x=0.5,
        focus_y=0.5,
    ).convert("RGBA")

    # Cremefarbene Textkarte rechts; links bleibt die Wimmel-Szene sichtbar.
    rounded_panel(canvas, (548, 40, 996, 460), 26, (*CREAM, 240))

    draw = ImageDraw.Draw(canvas)
    draw_tracked(draw, (582, 64), "Fill", font(92, True), INK, tracking=-3)
    draw.rounded_rectangle((584, 170, 730, 177), radius=3, fill=ACCENT)
    draw.text((582, 192), "Fills Wimmelwelt", font=font(34, True), fill=ACCENT)
    draw.text((582, 240), "Suchen · Finden · Lernen", font=font(26, True), fill=TEAL)
    draw.text((582, 282), "Vorschule bis Klasse 4", font=font(23), fill=INK)
    draw.text((582, 328), "Mathe · Deutsch · Englisch", font=font(19), fill=TEAL)
    draw.text((582, 354), "Code · Sach · Medien", font=font(19), fill=TEAL)
    draw.text((582, 404), "werbefrei · offline · ohne Tracking",
              font=font(17), fill=MUTED)

    canvas.convert("RGB").save(
        ROOT / "store/feature-graphic-1024x500.png", optimize=True
    )


def itch_cover() -> None:
    canvas = cover_resize(
        Image.open(Wimmel_BG).convert("RGB"),
        (630, 500),
        focus_x=0.52,
        focus_y=0.55,
    ).convert("RGBA")

    # Textkarte links; rechts bleibt die Hafenszene mit Tieren und Stand sichtbar.
    rounded_panel(canvas, (22, 28, 336, 472), 24, (*CREAM, 240))

    draw = ImageDraw.Draw(canvas)
    draw_tracked(draw, (50, 48), "Fill", font(72, True), INK, tracking=-2)
    draw.rounded_rectangle((52, 132, 180, 139), radius=3, fill=ACCENT)
    draw.text((50, 152), "Wimmelwelt", font=font(30, True), fill=ACCENT)
    draw.text((50, 194), "Suchen · Finden · Lernen", font=font(17, True), fill=TEAL)
    draw.text((50, 228), "Vorschule bis Klasse 4", font=font(17), fill=INK)
    draw.text((50, 266), "Mathe · Deutsch · Englisch", font=font(14), fill=TEAL)
    draw.text((50, 288), "Code · Sach · Medien", font=font(14), fill=TEAL)
    draw.text((50, 326), "Hörsuche & Sterne", font=font(14, True), fill=TEAL)
    draw.text((50, 348), "Wimmel-Werkstatt", font=font(14, True), fill=TEAL)
    draw.text((50, 370), "Minigames & Lernmusik", font=font(14, True), fill=TEAL)
    draw.text((50, 424), "MIT-Code · werbefrei · offline",
              font=font(12), fill=MUTED)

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
