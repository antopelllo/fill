#!/usr/bin/env python3
"""Erzeugt abgeleitete Welt-Layer für den Home-Screen.

Die alten Welt-Layer der früheren Baked Stage sind archiviert und werden aus
den archivierten Quellen unter `assets/alt/ui/home/` reproduziert:

- verlängert den Mathe-Pfosten aus `button_mathe.png` zu `button_mathe_long.png`
- erzeugt weiche Wandschatten für Deutsch, Englisch und Programmieren
- schneidet Vordergrund-Zitronen und -Blumen aus der Home-Bühne, damit die
  Schilder dahinter eingebettet wirken
- zeichnet den Niet/Nagel für das Deutsch-Seil und einen weichen Bodenschein
- zeichnet den aktiven Wasserfarben-Icon-Kreis `brush_dab.png` weiterhin unter
  `assets/ui/home/world/`

Aufruf:
    python3 tools/generate_home_world_layers.py
"""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
HOME = ROOT / "assets" / "ui" / "home"
WORLD = HOME / "world"
ARCHIVE = ROOT / "assets" / "alt" / "ui" / "home"
ARCHIVE_WORLD = ARCHIVE / "world"
BACKGROUND = ARCHIVE / "home_bg_garden.webp"


def _hash01(x: int, y: int, seed: int) -> float:
    value = (x * 73856093) ^ (y * 19349663) ^ (seed * 83492791)
    value &= 0xFFFFFFFF
    value ^= value >> 13
    value = (value * 1274126177) & 0xFFFFFFFF
    value ^= value >> 16
    return (value & 0xFFFFFF) / float(0xFFFFFF)


def make_math_post() -> None:
    """Verlängert den kurzen Pfosten unter dem Mathe-Kranz zu einem Bodenpfosten."""
    source_path = ARCHIVE_WORLD / "button_mathe.png"
    source = Image.open(source_path).convert("RGBA")
    width, height = source.size
    target_height = 1400
    result = Image.new("RGBA", (width, target_height), (0, 0, 0, 0))
    result.alpha_composite(source, (0, 0))

    left, right = 261, 403
    base_row = [source.getpixel((x, 700)) for x in range(left, right + 1)]
    pixels = result.load()

    for y in range(690, height):
        for x in range(left - 2, right + 3):
            pixels[x, y] = (0, 0, 0, 0)
    for y in range(690, target_height):
        progress = (y - 690) / float(target_height - 690)
        for index, x in enumerate(range(left, right + 1)):
            red, green, blue, _alpha = base_row[index]
            edge = min(index, (right - left) - index) / float((right - left) * 0.5)
            edge_shade = 0.72 + 0.28 * min(1.0, edge)
            grain = 0.92 + 0.16 * _hash01(x // 2, y // 3, 11)
            streaks = (
                0.97
                + 0.06 * math.sin(y * 0.025 + x * 0.11)
                + 0.03 * math.sin(y * 0.09 + x * 0.31)
            )
            center_light = 0.06 * max(0.0, 1.0 - abs((x - (left + right) / 2) / ((right - left) / 2)))
            factor = edge_shade * grain * streaks * (0.94 + 0.06 * (1.0 - progress)) + center_light
            pixels[x, y] = (
                min(255, max(0, round(red * factor))),
                min(255, max(0, round(green * factor))),
                min(255, max(0, round(blue * factor))),
                255,
            )

    draw = ImageDraw.Draw(result)
    for knot_x, knot_y, knot_radius in ((322, 900, 7), (350, 1130, 5)):
        draw.ellipse(
            (knot_x - knot_radius, knot_y - knot_radius, knot_x + knot_radius, knot_y + knot_radius),
            fill=(91, 58, 32, 255),
        )
        draw.ellipse(
            (knot_x - knot_radius + 2, knot_y - knot_radius + 2,
             knot_x + knot_radius - 2, knot_y + knot_radius - 2),
            fill=(122, 78, 43, 255),
        )
        draw.ellipse(
            (knot_x - knot_radius + 4, knot_y - knot_radius + 3,
             knot_x + knot_radius - 3, knot_y + knot_radius - 4),
            fill=(150, 99, 55, 255),
            outline=(83, 51, 28, 255),
        )
    for grain_x in (285, 306, 342, 378, 391):
        for y in range(700, target_height - 18, 3):
            if _hash01(grain_x, y // 3, 23) > 0.72:
                red, green, blue, _alpha = pixels[grain_x, y]
                pixels[grain_x, y] = (max(0, red - 18), max(0, green - 12), max(0, blue - 8), 255)

    for y in range(target_height - 22, target_height):
        progress = (y - (target_height - 22)) / 21.0
        inset = int(6 * progress)
        for x in list(range(left, left + inset)) + list(range(right - inset + 1, right + 1)):
            pixels[x, y] = (0, 0, 0, 0)
        for x in range(left + inset, right - inset + 1):
            red, green, blue, _alpha = pixels[x, y]
            shade = 0.82 + 0.18 * (1.0 - progress)
            pixels[x, y] = (round(red * shade), round(green * shade), round(blue * shade), 255)

    result.save(ARCHIVE_WORLD / "button_mathe_long.png")
    print("  assets/alt/ui/home/world/button_mathe_long.png")


def make_shadow(source_name: str, target_name: str, blur: float, strength: float) -> None:
    source = Image.open(ARCHIVE_WORLD / source_name).convert("RGBA")
    alpha = source.getchannel("A").filter(ImageFilter.GaussianBlur(blur))
    alpha = alpha.point(lambda value: int(value * strength))
    shadow = Image.new("RGBA", source.size, (34, 22, 14, 0))
    shadow.putalpha(alpha)
    shadow.save(ARCHIVE_WORLD / target_name)
    print("  assets/alt/ui/home/world/" + target_name)


def make_foreground(name: str, box: tuple[int, int, int, int]) -> None:
    """Schneidet eine 2x-Region aus der Bühne und weicht die Ränder auf."""
    background = Image.open(BACKGROUND).convert("RGBA")
    x, y, width, height = box
    crop = background.crop((x * 2, y * 2, (x + width) * 2, (y + height) * 2))
    mask = Image.new("L", crop.size, 255)
    mask_pixels = mask.load()
    feather = 6
    for py in range(crop.height):
        for px in range(crop.width):
            edge = min(px, py, crop.width - 1 - px, crop.height - 1 - py)
            if edge < feather:
                mask_pixels[px, py] = int(255 * edge / feather)
    crop.putalpha(mask)
    crop.save(ARCHIVE_WORLD / name)
    print("  assets/alt/ui/home/world/" + name)


def make_brush_dab() -> None:
    size = 128
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    pixels = image.load()
    center = size * 0.5
    for y in range(size):
        for x in range(size):
            dx = (x - center) / (size * 0.5)
            dy = (y - center) / (size * 0.5)
            distance = math.hypot(dx, dy)
            angle = math.atan2(dy, dx)
            wobble = (
                0.040 * math.sin(angle * 5.0 + 0.7)
                + 0.025 * math.sin(angle * 9.0 + 2.1)
                + 0.018 * math.sin(angle * 14.0 + 4.3)
            )
            edge = 0.86 + wobble
            if distance >= edge:
                if distance < edge + 0.08 and _hash01(x // 2, y // 2, 31) > 0.94:
                    alpha = 55
                else:
                    continue
            elif distance > edge - 0.10:
                alpha = int(255 * (edge - distance) / 0.10)
            else:
                alpha = 255
            grain = 0.94 + 0.06 * _hash01(x // 2, y // 2, 37)
            shade = 0.94 + 0.06 * (1.0 - distance)
            value = min(255, max(215, round(255 * grain * shade)))
            pixels[x, y] = (value, value, value, alpha)
    image = image.filter(ImageFilter.GaussianBlur(0.5))
    image.save(WORLD / "brush_dab.png")
    print("  assets/ui/home/world/brush_dab.png (aktiv)")


def make_nail() -> None:
    size = 32
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw.ellipse((5, 7, 29, 31), fill=(24, 18, 12, 70))
    draw.ellipse((4, 4, 28, 28), fill=(39, 42, 40, 255))
    draw.ellipse((6, 6, 26, 26), fill=(84, 86, 78, 255))
    draw.ellipse((9, 8, 23, 22), fill=(116, 115, 102, 255))
    draw.ellipse((11, 10, 20, 18), fill=(142, 139, 122, 255))
    draw.line((16, 9, 16, 22), fill=(43, 43, 38, 255), width=2)
    draw.line((10, 15, 22, 17), fill=(43, 43, 38, 255), width=2)
    draw.line((8, 8, 13, 11), fill=(198, 194, 172, 180), width=2)
    image.save(ARCHIVE_WORLD / "nail_iron.png")
    print("  assets/alt/ui/home/world/nail_iron.png")


def make_soft_shadow() -> None:
    width, height = 128, 64
    image = Image.new("RGBA", (width, height), (34, 22, 14, 0))
    pixels = image.load()
    for y in range(height):
        for x in range(width):
            dx = (x - width * 0.5) / (width * 0.5)
            dy = (y - height * 0.5) / (height * 0.5)
            distance = math.hypot(dx, dy)
            if distance < 1.0:
                alpha = int(120 * (1.0 - distance) ** 2)
                pixels[x, y] = (34, 22, 14, alpha)
    image.save(ARCHIVE_WORLD / "shadow_soft.png")
    print("  assets/alt/ui/home/world/shadow_soft.png")


def main() -> None:
    WORLD.mkdir(parents=True, exist_ok=True)
    ARCHIVE_WORLD.mkdir(parents=True, exist_ok=True)
    make_math_post()
    make_shadow("button_deutsch.png", "shadow_deutsch.png", blur=10, strength=0.55)
    make_shadow("button_englisch.png", "shadow_englisch.png", blur=14, strength=0.60)
    make_shadow("button_code_wall.png", "shadow_code_wall.png", blur=12, strength=0.55)
    make_shadow("button_medien.png", "shadow_medien.png", blur=12, strength=0.55)
    make_foreground("foreground_lemons_left.png", (40, 540, 105, 110))
    make_foreground("foreground_flowers_right.png", (1000, 620, 260, 100))
    make_foreground("foreground_flowers_left.png", (980, 545, 70, 100))
    make_foreground("foreground_flowers_right_side.png", (1200, 540, 80, 110))
    make_brush_dab()
    make_nail()
    make_soft_shadow()
    print("generate_home_world_layers: Welt-Layer geschrieben")


if __name__ == "__main__":
    main()
