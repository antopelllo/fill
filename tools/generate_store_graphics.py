#!/usr/bin/env python3
"""Erzeugt die beiden Store-Grafiken im Heft-Look (nur Handzeichnungen).

Motiv: Fills Wimmelwelt „Im Zitronengarten“ als eingeklebtes Polaroid auf
Karopapier – das Bild ist schwarz-weiß, unter Fills Lupe und beim schon
gefundenen Zitronenbaum wird es bunt (genau wie im Spiel).

Quellen (alle handgezeichnet, MIT):
  assets/wimmel/source/zitronengarten_drawn_original.webp  (Linienzeichnung)
  assets/wimmel/source/zitronengarten_color_original.webp  (ausgemalt)
  assets/mascot/hd/fill_cheer.png                          (Fill jubelt)
  assets/fonts/NotoSans-*.ttf                              (OFL)

Ergebnis:
  store/feature-graphic-1024x500.png
  store/itch-cover-630x500.png

Aufruf: python3 tools/generate_store_graphics.py
"""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
FONT_REGULAR = ROOT / "assets/fonts/NotoSans-Regular.ttf"
FONT_BOLD = ROOT / "assets/fonts/NotoSans-Bold.ttf"
GARDEN_BW = ROOT / "assets/wimmel/source/zitronengarten_drawn_original.webp"
GARDEN_COLOR = ROOT / "assets/wimmel/source/zitronengarten_color_original.webp"
FILL_CHEER = ROOT / "assets/mascot/hd/fill_cheer.png"

# Farben wie in der App (GameCard / Heft-Look).
PAPER = (253, 248, 232)
GRID = (214, 222, 222)
MARGIN = (232, 150, 150)
INK = (52, 44, 36)
PRINT = (112, 96, 78)
STAMP_RED = (194, 78, 78)
YELLOW = (255, 217, 74)
TAPE_BLUE = (111, 168, 220, 170)
TAPE_GREEN = (124, 192, 138, 170)
LENS_RIM = (120, 86, 150)
HANDLE = (150, 96, 60)

# Alles wird doppelt so groß gezeichnet und am Ende verkleinert (glatte Kanten).
SS = 2

# Lage des Zitronenbaums im Bild (wie die Hitbox in zitronengarten.json).
TREE_BOX = (0.07, 0.015, 0.52, 0.49)


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONT_BOLD if bold else FONT_REGULAR), size * SS)


def grid_paper(size: tuple[int, int], margin_x: int | None) -> Image.Image:
    w, h = size[0] * SS, size[1] * SS
    paper = Image.new("RGBA", (w, h), (*PAPER, 255))
    draw = ImageDraw.Draw(paper)
    step = 22 * SS
    for x in range(0, w, step):
        draw.line([(x, 0), (x, h)], fill=GRID, width=SS)
    for y in range(0, h, step):
        draw.line([(0, y), (w, y)], fill=GRID, width=SS)
    if margin_x is not None:
        draw.line([(margin_x * SS, 0), (margin_x * SS, h)], fill=MARGIN, width=2 * SS)
    return paper


def feather_mask(size: tuple[int, int], box: tuple[int, int, int, int], blur: int) -> Image.Image:
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rectangle(box, fill=255)
    return mask.filter(ImageFilter.GaussianBlur(blur))


def garden_photo(inner: tuple[int, int], lens_center: tuple[float, float], lens_r: float) -> tuple[Image.Image, tuple[int, int], int]:
    """Schwarz-weißer Garten, bunt beim Baum (schon gefunden) und unter der Lupe."""
    bw = Image.open(GARDEN_BW).convert("RGB")
    col = Image.open(GARDEN_COLOR).convert("RGB")
    iw, ih = inner
    # Ausschnitt mit Seitenverhältnis des Fotos (leicht von oben beschnitten).
    target_ratio = iw / ih
    src_w = bw.width
    src_h = round(src_w / target_ratio)
    top = max(0, min(bw.height - src_h, round((bw.height - src_h) * 0.35)))
    crop = (0, top, src_w, top + src_h)
    bw = bw.crop(crop).resize(inner, Image.LANCZOS)
    col = col.crop(crop).resize(inner, Image.LANCZOS)
    tx, ty, tw, th = TREE_BOX
    # Baum-Box in Foto-Koordinaten umrechnen (Quelle → Ausschnitt → Foto).
    full_h = Image.open(GARDEN_BW).height
    scale = iw / src_w
    tree = (
        round(tx * src_w * scale),
        round((ty * full_h - top) * scale),
        round((tx + tw) * src_w * scale),
        round(((ty + th) * full_h - top) * scale),
    )
    mask = feather_mask(inner, tree, 14 * SS)
    lens_mask = Image.new("L", inner, 0)
    cx, cy = lens_center
    ImageDraw.Draw(lens_mask).ellipse((cx - lens_r, cy - lens_r, cx + lens_r, cy + lens_r), fill=255)
    mask = ImageChops.lighter(mask, lens_mask)
    photo = Image.composite(col, bw, mask)
    return photo.convert("RGBA"), (round(cx), round(cy)), round(lens_r)


def paste_rotated(canvas: Image.Image, layer: Image.Image, center: tuple[float, float], angle: float, shadow: bool = True) -> None:
    rotated = layer.rotate(angle, resample=Image.BICUBIC, expand=True)
    x = round(center[0] - rotated.width / 2)
    y = round(center[1] - rotated.height / 2)
    if shadow:
        alpha = rotated.getchannel("A").point(lambda v: int(v * 0.30))
        sh = Image.new("RGBA", rotated.size, (40, 28, 12, 0))
        sh.putalpha(alpha.filter(ImageFilter.GaussianBlur(9 * SS)))
        canvas.alpha_composite(sh, (x + 5 * SS, y + 9 * SS))
    canvas.alpha_composite(rotated, (x, y))


def tape(size: tuple[int, int], color: tuple[int, int, int, int]) -> Image.Image:
    w, h = size[0] * SS, size[1] * SS
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    # Leicht ausgefranste Enden wie abgerissenes Klebeband.
    pts = [(0, 2 * SS), (w, 0), (w - 3 * SS, h // 2), (w, h), (0, h - 2 * SS), (4 * SS, h // 2)]
    draw.polygon(pts, fill=color)
    for i in range(6, w, 12 * SS):
        draw.line([(i, 0), (i + 8 * SS, h)], fill=(255, 255, 255, 50), width=3 * SS)
    return layer


def polaroid(inner_px: tuple[int, int], lens_rel: tuple[float, float], lens_r_rel: float) -> tuple[Image.Image, tuple[int, int], int, int]:
    frame = 12 * SS
    bottom = 34 * SS
    iw, ih = inner_px[0] * SS, inner_px[1] * SS
    lens_c = (lens_rel[0] * iw, lens_rel[1] * ih)
    photo, lc, lr = garden_photo((iw, ih), lens_c, lens_r_rel * iw)
    card = Image.new("RGBA", (iw + 2 * frame, ih + frame + bottom), (255, 255, 255, 255))
    card.alpha_composite(photo, (frame, frame))
    draw = ImageDraw.Draw(card)
    draw.rectangle((frame, frame, frame + iw - 1, frame + ih - 1), outline=(150, 140, 125), width=SS)
    draw.rectangle((0, 0, card.width - 1, card.height - 1), outline=(170, 160, 140), width=2 * SS)
    return card, (lc[0] + frame, lc[1] + frame), lr, frame


def lens(radius: int) -> tuple[Image.Image, tuple[int, int]]:
    """Handgezeichnet wirkende Lupe: Rand und Griff, Mitte durchsichtig."""
    r = radius
    rim = 9 * SS
    handle_len = int(r * 1.15)
    size = int(r * 2 + rim * 2 + handle_len * 1.0)
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    c = rim + r
    # Griff nach rechts unten (45°).
    a = math.radians(45)
    start = (c + math.cos(a) * (r + rim * 0.6), c + math.sin(a) * (r + rim * 0.6))
    end = (start[0] + math.cos(a) * handle_len, start[1] + math.sin(a) * handle_len)
    draw.line([start, end], fill=INK, width=int(rim * 2.6))
    draw.line([start, end], fill=HANDLE, width=int(rim * 1.9))
    draw.ellipse((c - r - rim, c - r - rim, c + r + rim, c + r + rim), outline=INK, width=int(rim * 1.35) + 2 * SS)
    draw.ellipse((c - r - rim * 0.75, c - r - rim * 0.75, c + r + rim * 0.75, c + r + rim * 0.75), outline=LENS_RIM, width=rim)
    # Glanzlicht.
    draw.arc((c - r * 0.78, c - r * 0.78, c + r * 0.78, c + r * 0.78), 200, 250, fill=(255, 255, 255, 190), width=5 * SS)
    return layer, (c, c)


def build_photo_with_lens(inner_px: tuple[int, int], lens_rel: tuple[float, float], lens_r_rel: float, tape_color) -> Image.Image:
    card, lc, lr, _ = polaroid(inner_px, lens_rel, lens_r_rel)
    # Platz rundherum, damit Lupe und Klebestreifen über den Rand ragen dürfen.
    pad = int(lr * 2.2)
    layer = Image.new("RGBA", (card.width + 2 * pad, card.height + 2 * pad), (0, 0, 0, 0))
    layer.alpha_composite(card, (pad, pad))
    t = tape((120, 28), tape_color)
    layer.alpha_composite(t.rotate(-4, expand=True, resample=Image.BICUBIC), (pad + card.width // 2 - t.width // 2, pad - t.height // 2))
    lens_img, lens_center = lens(lr)
    # Schatten der Lupe.
    sh = Image.new("RGBA", lens_img.size, (40, 28, 12, 0))
    sh.putalpha(lens_img.getchannel("A").point(lambda v: int(v * 0.35)).filter(ImageFilter.GaussianBlur(5 * SS)))
    ox, oy = pad + lc[0] - lens_center[0], pad + lc[1] - lens_center[1]
    layer.alpha_composite(sh, (ox + 4 * SS, oy + 7 * SS))
    layer.alpha_composite(lens_img, (ox, oy))
    return layer


def paste_fill(canvas: Image.Image, height: int, center_x: int, bottom: int, angle: float = 0.0) -> None:
    fill = Image.open(FILL_CHEER).convert("RGBA")
    bbox = fill.getchannel("A").getbbox()
    if bbox:
        fill = fill.crop(bbox)
    h = height * SS
    fill = fill.resize((round(fill.width * h / fill.height), h), Image.LANCZOS)
    if angle:
        fill = fill.rotate(angle, resample=Image.BICUBIC, expand=True)
    x = center_x * SS - fill.width // 2
    y = bottom * SS - fill.height
    sh = Image.new("RGBA", fill.size, (40, 28, 12, 0))
    sh.putalpha(fill.getchannel("A").point(lambda v: int(v * 0.28)).filter(ImageFilter.GaussianBlur(8 * SS)))
    canvas.alpha_composite(sh, (x + 6 * SS, y + 10 * SS))
    canvas.alpha_composite(fill, (x, y))


def highlight(draw: ImageDraw.ImageDraw, box: tuple[int, int, int, int], color: tuple[int, int, int, int]) -> None:
    """Textmarker-Streifen hinter einer Überschrift (wie in der App)."""
    x0, y0, x1, y1 = (v * SS for v in box)
    draw.polygon([(x0, y0 + 4 * SS), (x1, y0), (x1 - 3 * SS, y1), (x0 + 2 * SS, y1 - 2 * SS)], fill=color)


def text(draw: ImageDraw.ImageDraw, xy: tuple[int, int], s: str, f: ImageFont.FreeTypeFont, fill, anchor: str = "la") -> None:
    draw.text((xy[0] * SS, xy[1] * SS), s, font=f, fill=fill, anchor=anchor)


def stamp(canvas: Image.Image, center: tuple[int, int], s: str, size: int, angle: float) -> None:
    f = font(size, True)
    probe = ImageDraw.Draw(canvas)
    l, t, r, b = probe.textbbox((0, 0), s, font=f)
    pad = 10 * SS
    layer = Image.new("RGBA", (r - l + 2 * pad, b - t + 2 * pad), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.rounded_rectangle((SS, SS, layer.width - SS, layer.height - SS), radius=8 * SS, outline=(*STAMP_RED, 230), width=3 * SS)
    d.text((pad - l, pad - t), s, font=f, fill=(*STAMP_RED, 235))
    paste_rotated(canvas, layer, (center[0] * SS, center[1] * SS), angle, shadow=False)


def finish(canvas: Image.Image, size: tuple[int, int], path: Path) -> None:
    canvas.convert("RGB").resize(size, Image.LANCZOS).save(path, optimize=True)


def feature_graphic() -> None:
    size = (1024, 500)
    canvas = grid_paper(size, margin_x=30)
    photo = build_photo_with_lens((452, 322), lens_rel=(0.74, 0.40), lens_r_rel=0.155, tape_color=TAPE_BLUE)
    paste_rotated(canvas, photo, (300 * SS, 250 * SS), 3.0)

    draw = ImageDraw.Draw(canvas)
    highlight(draw, (590, 46, 760, 132), (255, 217, 74, 200))
    text(draw, (600, 30), "Fill", font(96, True), INK)
    text(draw, (594, 152), "Suchen, finden –", font(34, True), INK)
    text(draw, (594, 194), "und alles wird bunt!", font(34, True), STAMP_RED)
    text(draw, (596, 246), "Lern-App für Vorschule bis Klasse 4", font(21), PRINT)
    text(draw, (596, 276), "Mathe · Deutsch · Englisch · Sach · Medien · Code", font(17), PRINT)
    stamp(canvas, (680, 384), "werbefrei · offline", 22, 4.0)
    paste_fill(canvas, 172, 922, 490, angle=-4.0)
    finish(canvas, size, ROOT / "store/feature-graphic-1024x500.png")


def itch_cover() -> None:
    size = (630, 500)
    canvas = grid_paper(size, margin_x=None)
    photo = build_photo_with_lens((392, 279), lens_rel=(0.74, 0.40), lens_r_rel=0.16, tape_color=TAPE_GREEN)
    paste_rotated(canvas, photo, (300 * SS, 318 * SS), -2.5)

    draw = ImageDraw.Draw(canvas)
    highlight(draw, (34, 32, 176, 104), (255, 217, 74, 200))
    text(draw, (42, 18), "Fill", font(80, True), INK)
    text(draw, (200, 38), "Suchen, finden –", font(25, True), INK)
    text(draw, (200, 70), "und alles wird bunt!", font(25, True), STAMP_RED)
    text(draw, (44, 124), "Lern-App · Vorschule bis Klasse 4", font(17), PRINT)
    paste_fill(canvas, 150, 548, 492, angle=-5.0)
    stamp(canvas, (120, 470), "MIT · werbefrei · offline", 15, 3.0)
    finish(canvas, size, ROOT / "store/itch-cover-630x500.png")


def main() -> None:
    feature_graphic()
    itch_cover()
    print("store/feature-graphic-1024x500.png")
    print("store/itch-cover-630x500.png")


if __name__ == "__main__":
    main()
