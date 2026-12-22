#!/usr/bin/env python3
"""Erzeugt die sechs separaten Fächer-Icons für die Home-Weltbuttons.

Die Icons sind bewusst eigenständige Assets (512×512, transparent) und können
auch im Führerschein, im Elternbereich oder auf anderen Screens verwendet
werden. Stil: cremefarbene Flächen, dunkle Petrol-Kontur, kleine Farbakzente –
passend zu den Aquarell-Schildern, aber ohne eingebrannten Text außer dem
englischen „Hi“-Symbol.

Aufruf:
    python3 tools/generate_home_icons.py
"""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "alt" / "ui" / "home" / "icons"
FONT = ROOT / "assets" / "fonts" / "NotoSans-Bold.ttf"

SIZE = 512
CREAM = "#F6E7C1"
CREAM_LIGHT = "#FFF4D6"
TEAL = "#0F4A54"
TEAL_LIGHT = "#2F7D86"
LEAF = "#3E8E5A"
LEAF_LIGHT = "#7CC47B"
BLUE = "#2457C5"
BLUE_LIGHT = "#8ED8E8"
AMBER = "#D99A00"
CORAL = "#FF8A65"
OUTLINE = 14


def image() -> Image.Image:
    return Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))


def draw_text(draw: ImageDraw.ImageDraw, xy: tuple[int, int], text: str, size: int,
              fill: str = TEAL, stroke: str | None = None, stroke_width: int = 0,
              anchor: str = "mm") -> None:
    font = ImageFont.truetype(str(FONT), size)
    draw.text(xy, text, font=font, fill=fill, anchor=anchor,
              stroke_width=stroke_width, stroke_fill=stroke)


def icon_deutsch() -> Image.Image:
    im = image()
    d = ImageDraw.Draw(im)
    # Buchdeckel
    d.polygon([(52, 140), (250, 112), (250, 380), (52, 408)], fill=CREAM, outline=TEAL)
    d.polygon([(262, 112), (460, 140), (460, 408), (262, 380)], fill=CREAM, outline=TEAL)
    d.polygon([(52, 140), (250, 112), (250, 380), (52, 408)], outline=TEAL, width=OUTLINE)
    d.polygon([(262, 112), (460, 140), (460, 408), (262, 380)], outline=TEAL, width=OUTLINE)
    # Buchrücken
    d.rounded_rectangle((238, 104, 274, 390), radius=12, fill=AMBER, outline=TEAL, width=OUTLINE)
    # Seitenlinien
    for y in (190, 238, 286, 334):
        d.line((86, y, 220, y - 12), fill="#D7C18E", width=7)
        d.line((292, y - 12, 426, y), fill="#D7C18E", width=7)
    # Lesezeichen / Blatt
    d.polygon([(120, 126), (176, 118), (185, 200), (148, 178), (128, 196)], fill=CORAL, outline=TEAL)
    d.line((148, 178, 148, 150), fill=CREAM_LIGHT, width=5)
    return im


def icon_englisch() -> Image.Image:
    im = image()
    d = ImageDraw.Draw(im)
    # Sprechblase
    d.rounded_rectangle((58, 104, 454, 372), radius=62, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.polygon([(156, 370), (268, 370), (188, 464)], fill=CREAM)
    d.line((156, 370, 188, 464), fill=TEAL, width=OUTLINE)
    d.line((188, 464, 268, 370), fill=TEAL, width=OUTLINE)
    draw_text(d, (256, 228), "Hi", 174, fill=TEAL)
    # kleiner blauer Akzent
    d.ellipse((384, 140, 426, 182), fill=BLUE_LIGHT, outline=TEAL, width=8)
    d.ellipse((396, 152, 414, 170), fill=BLUE)
    return im


def icon_mathe() -> Image.Image:
    im = image()
    d = ImageDraw.Draw(im)
    # Plus
    d.rounded_rectangle((64, 64, 236, 236), radius=28, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.rectangle((130, 96, 170, 204), fill=TEAL)
    d.rectangle((96, 130, 204, 170), fill=TEAL)
    # Minus
    d.rounded_rectangle((276, 64, 448, 236), radius=28, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.rectangle((308, 130, 416, 170), fill=TEAL)
    # Mal
    d.rounded_rectangle((64, 276, 236, 448), radius=28, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.line((108, 320, 192, 404), fill=TEAL, width=24)
    d.line((192, 320, 108, 404), fill=TEAL, width=24)
    # Geteilt
    d.rounded_rectangle((276, 276, 448, 448), radius=28, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.ellipse((342, 304, 382, 344), fill=TEAL)
    d.ellipse((342, 380, 382, 420), fill=TEAL)
    d.rectangle((310, 352, 414, 372), fill=TEAL)
    return im


def icon_code() -> Image.Image:
    im = image()
    d = ImageDraw.Draw(im)
    # Zahnrad
    cx, cy = 256, 256
    outer = []
    teeth = 10
    for index in range(teeth * 2):
        angle = math.tau * index / (teeth * 2)
        radius = 218 if index % 2 == 0 else 178
        outer.append((cx + math.cos(angle) * radius, cy + math.sin(angle) * radius))
    d.polygon(outer, fill=CREAM, outline=TEAL)
    d.polygon(outer, outline=TEAL, width=OUTLINE)
    d.ellipse((144, 144, 368, 368), fill=CREAM_LIGHT, outline=TEAL, width=OUTLINE)
    draw_text(d, (256, 250), "</>", 112, fill=TEAL)
    return im


def icon_sach() -> Image.Image:
    im = image()
    d = ImageDraw.Draw(im)
    # Griff
    d.line((300, 300, 438, 438), fill=CREAM, width=58)
    d.line((300, 300, 438, 438), fill=TEAL, width=OUTLINE)
    d.line((278, 278, 416, 416), fill=CREAM, width=36)
    # Linse
    d.ellipse((64, 64, 360, 360), fill=CREAM, outline=TEAL, width=OUTLINE)
    d.ellipse((98, 98, 326, 326), fill=BLUE_LIGHT, outline=TEAL, width=OUTLINE)
    d.arc((128, 128, 296, 296), 200, 320, fill=CREAM_LIGHT, width=18)
    d.ellipse((146, 150, 198, 202), fill=(255, 255, 255, 130))
    # kleines Blatt
    d.ellipse((344, 92, 412, 132), fill=LEAF_LIGHT, outline=TEAL, width=8)
    d.line((378, 112, 430, 78), fill=LEAF, width=8)
    return im


def icon_medien() -> Image.Image:
    im = image()
    d = ImageDraw.Draw(im)
    # Kamerakörper
    d.rounded_rectangle((58, 142, 454, 406), radius=48, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.rounded_rectangle((166, 100, 302, 168), radius=24, fill=CREAM, outline=TEAL, width=OUTLINE)
    # Sucher/Blitz
    d.rounded_rectangle((356, 170, 424, 208), radius=12, fill=AMBER, outline=TEAL, width=10)
    d.rounded_rectangle((94, 174, 152, 208), radius=10, fill=CREAM_LIGHT, outline=TEAL, width=8)
    # Linse
    d.ellipse((168, 194, 346, 372), fill=CREAM_LIGHT, outline=TEAL, width=OUTLINE)
    d.ellipse((200, 226, 314, 340), fill=AMBER, outline=TEAL, width=12)
    d.ellipse((228, 254, 288, 314), fill="#F7CB6A")
    d.arc((210, 236, 304, 330), 200, 300, fill=CREAM_LIGHT, width=12)
    # Auslöser
    d.rounded_rectangle((116, 116, 164, 148), radius=10, fill=LEAF, outline=TEAL, width=8)
    return im


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    icons = {
        "deutsch.png": icon_deutsch,
        "englisch.png": icon_englisch,
        "mathe.png": icon_mathe,
        "code.png": icon_code,
        "sach.png": icon_sach,
        "medien.png": icon_medien,
    }
    for name, builder in icons.items():
        builder().save(OUT / name)
        print("  " + str((OUT / name).relative_to(ROOT)))
    print("generate_home_icons: 6 Icons geschrieben")


if __name__ == "__main__":
    main()
