#!/usr/bin/env python3
"""Erzeugt die Modul-Icons und Badges für die Führerschein-Pfade.

Die Icons sind eigenständige, transparente PNGs im Stil der Home-Fächer-Icons:
cremefarbene Flächen, dunkle Petrol-Kontur, kleine Farbakzente. Sie werden
bewusst mit Pillow gezeichnet, damit sie reproduzierbar bleiben und nicht als
Text oder UI in einen Hintergrund gebacken werden.

Hinweis: Die inzwischen handgezeichneten Modul-Icons (bug, chat, clock,
copyright, flag, heart, key, loop, magnifier, media, megaphone, photo,
shield), die beiden Badges (check, lock) und der Blattzweig
(`decor/leaf_sprig.png`) werden hier bewusst nicht mehr erzeugt, damit ein
erneuter Lauf die Handzeichnungen nicht überschreibt.

Aufruf:
    python3 tools/generate_fuehrerschein_icons.py
"""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "ui" / "fuehrerschein" / "icons"
BADGE_OUT = ROOT / "assets" / "ui" / "fuehrerschein" / "badges"
FONT = ROOT / "assets" / "fonts" / "NotoSans-Bold.ttf"

S = 512
FINAL = 256
OUTLINE = 20
CREAM = "#F6E7C1"
CREAM_LIGHT = "#FFF4D6"
TEAL = "#0F4A54"
TEAL_LIGHT = "#2F7D86"
LEAF = "#3E8E5A"
LEAF_LIGHT = "#7CC47B"
BLUE = "#2457C5"
BLUE_LIGHT = "#8ED8E8"
AMBER = "#D99A00"
GOLD = "#F3C64E"
CORAL = "#FF8A65"
PURPLE = "#6C5CE7"
LAVENDER = "#C7B7F2"
WHITE = "#FFFFFF"
BROWN = "#8A5A2B"


def canvas() -> Image.Image:
    return Image.new("RGBA", (S, S), (0, 0, 0, 0))


def text(draw: ImageDraw.ImageDraw, xy: tuple[int, int], value: str, size: int,
         fill: str = TEAL, anchor: str = "mm") -> None:
    font = ImageFont.truetype(str(FONT), size)
    draw.text(xy, value, font=font, fill=fill, anchor=anchor)


def outline(draw: ImageDraw.ImageDraw, shape, fill: str, width: int = OUTLINE) -> None:
    draw.polygon(shape, fill=fill)
    draw.line(shape + [shape[0]], fill=TEAL, width=width, joint="curve")


def icon_media() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((54, 92, 458, 396), radius=38, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.rounded_rectangle((92, 130, 420, 358), radius=24, fill=BLUE_LIGHT, outline=TEAL, width=12)
    d.polygon([(214, 190), (214, 300), (316, 245)], fill=AMBER, outline=TEAL)
    d.line([(214, 190), (214, 300), (316, 245), (214, 190)], fill=TEAL, width=10)
    d.rounded_rectangle((78, 58, 180, 96), radius=14, fill=LEAF, outline=TEAL, width=10)
    return im


def icon_photo() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((74, 72, 438, 440), radius=30, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.rounded_rectangle((104, 102, 408, 352), radius=18, fill=BLUE_LIGHT, outline=TEAL, width=12)
    d.ellipse((318, 128, 374, 184), fill=GOLD, outline=TEAL, width=10)
    d.polygon([(104, 330), (196, 210), (270, 300), (330, 246), (408, 330), (408, 352), (104, 352)],
              fill=LEAF_LIGHT, outline=TEAL)
    d.line([(104, 330), (196, 210), (270, 300), (330, 246), (408, 330)], fill=TEAL, width=12)
    d.rounded_rectangle((160, 386, 352, 420), radius=10, fill=CREAM_LIGHT, outline=TEAL, width=8)
    return im


def icon_heart() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.ellipse((92, 120, 256, 284), fill=CORAL, outline=TEAL, width=OUTLINE)
    d.ellipse((256, 120, 420, 284), fill=CORAL, outline=TEAL, width=OUTLINE)
    d.polygon([(92, 208), (256, 300), (420, 208), (400, 344), (256, 430), (112, 344)],
              fill=CORAL, outline=TEAL)
    d.line([(92, 208), (256, 300), (420, 208)], fill=TEAL, width=OUTLINE)
    d.line([(400, 344), (256, 430), (112, 344)], fill=TEAL, width=OUTLINE)
    d.ellipse((154, 164, 194, 204), fill=CREAM_LIGHT)
    return im


def icon_shield() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    points = [(256, 54), (430, 118), (404, 320), (256, 462), (108, 320), (82, 118)]
    outline(d, points, CREAM, OUTLINE)
    d.polygon([(256, 96), (388, 146), (366, 306), (256, 410), (146, 306), (124, 146)],
              fill=LEAF_LIGHT)
    d.line([(256, 96), (388, 146), (366, 306), (256, 410), (146, 306), (124, 146), (256, 96)],
           fill=TEAL, width=10)
    d.line([(178, 254), (234, 310), (344, 190)], fill=WHITE, width=26)
    d.line([(178, 254), (234, 310), (344, 190)], fill=LEAF, width=14)
    return im


def icon_megaphone() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.polygon([(74, 222), (282, 126), (282, 386), (74, 290)], fill=GOLD, outline=TEAL)
    d.line([(74, 222), (282, 126), (282, 386), (74, 290), (74, 222)], fill=TEAL, width=OUTLINE)
    d.rounded_rectangle((282, 168, 352, 344), radius=20, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.rounded_rectangle((156, 350, 238, 438), radius=18, fill=CREAM, outline=TEAL, width=OUTLINE)
    for r in (54, 86, 118):
        d.arc((330, 256 - r, 330 + r * 2, 256 + r), -70, 70, fill=TEAL, width=12)
    return im


def icon_clock() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.ellipse((60, 60, 452, 452), fill=CREAM, outline=TEAL, width=OUTLINE)
    d.ellipse((92, 92, 420, 420), fill=CREAM_LIGHT, outline=TEAL, width=12)
    d.line((256, 256, 256, 146), fill=TEAL, width=20)
    d.line((256, 256, 340, 300), fill=TEAL, width=20)
    d.ellipse((236, 236, 276, 276), fill=CORAL, outline=TEAL, width=8)
    for i in range(12):
        a = math.tau * i / 12 - math.pi / 2
        x = 256 + math.cos(a) * 140
        y = 256 + math.sin(a) * 140
        d.ellipse((x - 6, y - 6, x + 6, y + 6), fill=TEAL)
    return im


def icon_key() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.ellipse((62, 82, 270, 290), fill=GOLD, outline=TEAL, width=OUTLINE)
    d.ellipse((112, 132, 220, 240), fill=CREAM_LIGHT, outline=TEAL, width=12)
    d.polygon([(238, 224), (448, 224), (448, 292), (382, 292), (382, 334), (334, 334),
               (334, 292), (238, 292)], fill=GOLD, outline=TEAL)
    d.line([(238, 224), (448, 224), (448, 292), (382, 292), (382, 334), (334, 334),
            (334, 292), (238, 292), (238, 224)], fill=TEAL, width=OUTLINE)
    d.rectangle((398, 292, 448, 334), fill=CREAM, outline=TEAL, width=10)
    return im


def icon_chat() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((54, 74, 458, 350), radius=58, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.polygon([(144, 348), (268, 348), (184, 454)], fill=CREAM)
    d.line([(144, 348), (184, 454), (268, 348)], fill=TEAL, width=OUTLINE)
    for x in (156, 236, 316):
        d.ellipse((x, 186, x + 40, 226), fill=TEAL_LIGHT)
    d.ellipse((372, 108, 416, 152), fill=CORAL)
    return im


def icon_magnifier() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.ellipse((58, 58, 342, 342), fill=CREAM, outline=TEAL, width=OUTLINE)
    d.ellipse((100, 100, 300, 300), fill=BLUE_LIGHT, outline=TEAL, width=12)
    d.arc((128, 128, 272, 272), 200, 320, fill=WHITE, width=18)
    d.line((306, 306, 444, 444), fill=BROWN, width=54)
    d.line((306, 306, 444, 444), fill=TEAL, width=OUTLINE)
    return im


def icon_copyright() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.ellipse((54, 54, 458, 458), fill=CREAM, outline=TEAL, width=OUTLINE)
    d.ellipse((92, 92, 420, 420), fill=CREAM_LIGHT, outline=TEAL, width=12)
    text(d, (256, 258), "C", 220, fill=TEAL)
    d.ellipse((336, 112, 388, 164), fill=CORAL)
    return im


def icon_robot() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.line((256, 82, 256, 124), fill=TEAL, width=16)
    d.ellipse((238, 44, 274, 80), fill=CORAL, outline=TEAL, width=8)
    d.rounded_rectangle((92, 124, 420, 388), radius=54, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.rounded_rectangle((132, 166, 380, 314), radius=36, fill=BLUE_LIGHT, outline=TEAL, width=12)
    d.ellipse((170, 202, 220, 252), fill=TEAL)
    d.ellipse((292, 202, 342, 252), fill=TEAL)
    d.arc((206, 250, 306, 322), 20, 160, fill=TEAL, width=12)
    d.rounded_rectangle((144, 388, 368, 438), radius=18, fill=LAVENDER, outline=TEAL, width=OUTLINE)
    return im


def icon_path() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    points = [(96, 416), (176, 340), (150, 250), (250, 196), (354, 244), (416, 132)]
    d.line(points, fill=TEAL, width=92, joint="curve")
    d.line(points, fill=CREAM, width=52, joint="curve")
    for i, (x, y) in enumerate(points[1:-1], start=1):
        d.ellipse((x - 18, y - 18, x + 18, y + 18), fill=GOLD, outline=TEAL, width=8)
    d.polygon([(416, 92), (416, 190), (474, 140)], fill=CORAL, outline=TEAL)
    d.line([(416, 92), (416, 190), (474, 140), (416, 92)], fill=TEAL, width=8)
    return im


def icon_river() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    for offset, color in [(-92, BLUE_LIGHT), (0, BLUE), (92, BLUE_LIGHT)]:
        d.line([(40, 300 + offset), (132, 250 + offset), (220, 300 + offset), (308, 250 + offset),
                (396, 300 + offset), (472, 250 + offset)], fill=TEAL, width=38, joint="curve")
        d.line([(40, 300 + offset), (132, 250 + offset), (220, 300 + offset), (308, 250 + offset),
                (396, 300 + offset), (472, 250 + offset)], fill=color, width=22, joint="curve")
    d.ellipse((354, 80, 430, 156), fill=GOLD, outline=TEAL, width=10)
    return im


def icon_spring() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((84, 382, 428, 442), radius=20, fill=BROWN, outline=TEAL, width=OUTLINE)
    for i in range(5):
        y = 350 - i * 44
        d.arc((140, y - 38, 372, y + 38), 180, 360, fill=TEAL, width=22)
    d.polygon([(256, 44), (256, 180), (342, 112)], fill=GOLD, outline=TEAL)
    d.line([(256, 44), (256, 180), (342, 112), (256, 44)], fill=TEAL, width=10)
    return im


def icon_loop() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.arc((74, 74, 438, 438), 30, 320, fill=TEAL, width=58)
    d.arc((104, 104, 408, 408), 30, 320, fill=GOLD, width=34)
    d.polygon([(392, 62), (470, 146), (352, 158)], fill=CORAL, outline=TEAL)
    d.line([(392, 62), (470, 146), (352, 158), (392, 62)], fill=TEAL, width=10)
    return im


def icon_bug() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.ellipse((130, 104, 382, 400), fill=LEAF_LIGHT, outline=TEAL, width=OUTLINE)
    d.line((256, 104, 256, 400), fill=TEAL, width=12)
    for y in (180, 250, 320):
        d.line((70, y, 136, y + 24), fill=TEAL, width=16)
        d.line((376, y + 24, 442, y), fill=TEAL, width=16)
    d.line((186, 118, 144, 62), fill=TEAL, width=14)
    d.line((326, 118, 368, 62), fill=TEAL, width=14)
    d.ellipse((178, 190, 222, 234), fill=TEAL)
    d.ellipse((290, 190, 334, 234), fill=TEAL)
    d.arc((214, 250, 298, 310), 20, 160, fill=TEAL, width=10)
    return im


def icon_puzzle() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((70, 70, 442, 442), radius=40, fill=CREAM, outline=TEAL, width=OUTLINE)
    d.ellipse((196, 196, 316, 316), fill=LAVENDER, outline=TEAL, width=OUTLINE)
    d.ellipse((216, 216, 296, 296), fill=PURPLE, outline=TEAL, width=10)
    d.line((70, 256, 196, 256), fill=TEAL, width=OUTLINE)
    d.line((316, 256, 442, 256), fill=TEAL, width=OUTLINE)
    d.line((256, 70, 256, 196), fill=TEAL, width=OUTLINE)
    d.line((256, 316, 256, 442), fill=TEAL, width=OUTLINE)
    return im


def icon_star() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    points = []
    for i in range(10):
        angle = -math.pi / 2 + math.tau * i / 10
        radius = 218 if i % 2 == 0 else 96
        points.append((256 + math.cos(angle) * radius, 256 + math.sin(angle) * radius))
    outline(d, points, GOLD, OUTLINE)
    d.ellipse((190, 186, 236, 232), fill=CREAM_LIGHT)
    return im


def icon_wall() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((58, 86, 454, 426), radius=28, fill=CREAM, outline=TEAL, width=OUTLINE)
    rows = [(110, 200), (200, 290), (290, 380)]
    for index, (top, bottom) in enumerate(rows):
        offset = 0 if index % 2 == 0 else 54
        x = 78 + offset
        while x < 430:
            d.rounded_rectangle((x, top, min(x + 92, 430), bottom), radius=10,
                                fill=AMBER if index % 2 == 0 else CORAL, outline=TEAL, width=8)
            x += 104
    return im


def icon_gear() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    cx = cy = 256
    points = []
    teeth = 10
    for index in range(teeth * 2):
        angle = math.tau * index / (teeth * 2)
        radius = 224 if index % 2 == 0 else 176
        points.append((cx + math.cos(angle) * radius, cy + math.sin(angle) * radius))
    outline(d, points, CREAM, OUTLINE)
    d.ellipse((150, 150, 362, 362), fill=CREAM_LIGHT, outline=TEAL, width=OUTLINE)
    d.ellipse((210, 210, 302, 302), fill=LAVENDER, outline=TEAL, width=14)
    return im


def icon_flag() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.line((138, 60, 138, 448), fill=BROWN, width=34)
    d.line((138, 60, 138, 448), fill=TEAL, width=14)
    d.polygon([(150, 84), (430, 144), (150, 268)], fill=CORAL, outline=TEAL)
    d.line([(150, 84), (430, 144), (150, 268), (150, 84)], fill=TEAL, width=OUTLINE)
    d.ellipse((96, 430, 180, 474), fill=LEAF_LIGHT, outline=TEAL, width=8)
    return im


def icon_target() -> Image.Image:
    im = canvas()
    d = ImageDraw.Draw(im)
    d.ellipse((50, 50, 462, 462), fill=CREAM, outline=TEAL, width=OUTLINE)
    d.ellipse((110, 110, 402, 402), fill=CORAL, outline=TEAL, width=14)
    d.ellipse((170, 170, 342, 342), fill=CREAM_LIGHT, outline=TEAL, width=14)
    d.ellipse((226, 226, 286, 286), fill=TEAL)
    d.line((256, 50, 256, 110), fill=TEAL, width=14)
    d.line((256, 402, 256, 462), fill=TEAL, width=14)
    d.line((50, 256, 110, 256), fill=TEAL, width=14)
    d.line((402, 256, 462, 256), fill=TEAL, width=14)
    return im


def icon_play() -> Image.Image:
    im = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.polygon([(72, 36), (72, 220), (224, 128)], fill=TEAL)
    return im


def decor_leaf_sprig() -> Image.Image:
    im = Image.new("RGBA", (128, 96), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.line((22, 76, 106, 20), fill=TEAL, width=6)
    d.ellipse((10, 30, 70, 66), fill=LEAF_LIGHT, outline=TEAL, width=6)
    d.ellipse((48, 12, 106, 52), fill=LEAF, outline=TEAL, width=6)
    d.ellipse((58, 52, 112, 84), fill=LEAF_LIGHT, outline=TEAL, width=6)
    d.line((22, 48, 52, 48), fill=LEAF, width=4)
    d.line((68, 30, 88, 24), fill=LEAF_LIGHT, width=4)
    d.line((76, 68, 98, 70), fill=LEAF, width=4)
    return im


def _smoothstep(edge0: float, edge1: float, value: float) -> float:
    t = max(0.0, min(1.0, (value - edge0) / (edge1 - edge0)))
    return t * t * (3.0 - 2.0 * t)


def decor_node_glow() -> Image.Image:
    # Lila Wasserfarben-Hof hinter der aktuellen Station. Der Ring liegt
    # knapp außerhalb des Knotenkreises, damit die aktive Station auch auf
    # dem hellen Weg sofort ins Auge fällt.
    size = 512
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    px = im.load()
    center = size * 0.5
    for y in range(size):
        for x in range(size):
            dx = (x + 0.5 - center) / center
            dy = (y + 0.5 - center) / center
            radius = math.hypot(dx, dy)
            if radius >= 1.08:
                continue
            angle = math.atan2(dy, dx)
            wobble = 1.0 + 0.020 * math.sin(angle * 5.0 + 0.7) + 0.012 * math.sin(angle * 9.0 - 1.3)
            r = radius / wobble
            if r >= 1.0:
                continue
            edge = 1.0 - _smoothstep(0.74, 1.0, r)
            body = 0.50 * (1.0 - r) ** 1.2
            ring = 0.70 * math.exp(-((r - 0.70) / 0.11) ** 2)
            alpha = (body + ring) * edge
            alpha *= 0.95 + 0.05 * math.sin(x * 0.23 + y * 0.17)
            alpha = max(0.0, min(0.95, alpha))
            if alpha <= 0.003:
                continue
            t = min(1.0, r)
            red = int(222 - 102 * t)
            green = int(208 - 122 * t)
            blue = int(255 - 41 * t)
            px[x, y] = (red, green, blue, int(round(alpha * 255)))
    return im.resize((256, 256), Image.Resampling.LANCZOS)


DECOR_OUT = ROOT / "assets" / "ui" / "fuehrerschein" / "decor"
# `leaf_sprig` ist eine Handzeichnung vom Projektauftraggeber; die Funktion
# bleibt als Nachweis erhalten, wird aber nicht mehr ausgegeben.
DECOR = {
    "node_glow": decor_node_glow,
}


def badge_check() -> Image.Image:
    im = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((8, 8, 120, 120), fill=LEAF, outline=TEAL, width=8)
    d.line((36, 66, 56, 88, 94, 42), fill=WHITE, width=14)
    return im


def badge_lock() -> Image.Image:
    im = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((8, 8, 120, 120), fill="#8C9AA3", outline=TEAL, width=8)
    d.arc((42, 26, 86, 74), 180, 360, fill=WHITE, width=12)
    d.rounded_rectangle((34, 58, 94, 102), radius=10, fill=WHITE)
    d.ellipse((58, 74, 70, 86), fill=TEAL)
    d.rectangle((62, 82, 66, 94), fill=TEAL)
    return im


# Handgezeichnete Ersetzungen (liegen unter assets/ui/fuehrerschein/):
# icons/{bug,chat,clock,copyright,flag,heart,key,loop,magnifier,media,megaphone,photo,shield}.png
# und badges/{check,lock}.png. Die alten Pillow-Funktionen bleiben als Nachweis
# erhalten, werden aber nicht mehr in die Ausgabemengen aufgenommen.
ICONS = {
    "robot": icon_robot,
    "path": icon_path,
    "river": icon_river,
    "spring": icon_spring,
    "puzzle": icon_puzzle,
    "star": icon_star,
    "wall": icon_wall,
    "gear": icon_gear,
    "target": icon_target,
}

BADGES = {}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    BADGE_OUT.mkdir(parents=True, exist_ok=True)
    for name, builder in ICONS.items():
        image = builder().resize((FINAL, FINAL), Image.Resampling.LANCZOS)
        image.save(OUT / f"{name}.png", optimize=True)
        print("  " + str((OUT / f"{name}.png").relative_to(ROOT)))
    for name, builder in BADGES.items():
        image = builder().resize((64, 64), Image.Resampling.LANCZOS)
        image.save(BADGE_OUT / f"{name}.png", optimize=True)
        print("  " + str((BADGE_OUT / f"{name}.png").relative_to(ROOT)))
    DECOR_OUT.mkdir(parents=True, exist_ok=True)
    for name, builder in DECOR.items():
        builder().save(DECOR_OUT / f"{name}.png", optimize=True)
        print("  " + str((DECOR_OUT / f"{name}.png").relative_to(ROOT)))
    play_out = ROOT / "assets" / "alt" / "ui" / "fuehrerschein" / "play.png"
    play_out.parent.mkdir(parents=True, exist_ok=True)
    icon_play().save(play_out, optimize=True)
    print("  assets/alt/ui/fuehrerschein/play.png")
    print(f"generate_fuehrerschein_icons: {len(ICONS)} Icons + {len(BADGES)} Badges + {len(DECOR)} Deko-Assets geschrieben")


if __name__ == "__main__":
    main()
