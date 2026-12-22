#!/usr/bin/env python3
"""Erzeugt die Platzhalter-Kunst für den Limonaden-Garten und die Führerscheine.

Alle Motive sind bewusst einfache, deterministisch gezeichnete Platzhalter in
der Fill-Palette. Sie können später 1:1 durch gelieferte Profi-Assets ersetzt
werden, ohne dass sich Szenen oder Skripte ändern:

- Hintergrund-Fallback (alt): assets/alt/ui/home/garden_bg.png (1280x720)
- Vordergrund-Fallback (alt): assets/alt/ui/home/garden_foreground.png (1280x720)
- Orts-Icons (alt): assets/alt/ui/home/location_*.png (96x96)
- Weltbutton-Flächen (alt): assets/alt/ui/home/world/plate_*.png
- Weltbutton-Glow (aktiv): assets/ui/home/world/glow_soft.png
- Blattornament (aktiv): assets/ui/home/ornament_leaf.png (128x128)
- Führerschein-Stempel (alt) / Siegel (aktiv): assets/alt/ui/fuehrerschein/, assets/ui/fuehrerschein/
- Zertifikat-Papier (alt): assets/alt/ui/fuehrerschein/certificate_bg.png

Die aktive Home-Bühne liegt unter `assets/ui/home/`; die alten Platzhalter
werden nur noch im Alt-Archiv `assets/alt/ui/home/` reproduziert. Der weiche
Fokus-Glow, das Blattornament und das Zertifikatssiegel bleiben aktive
Ausgaben dieses Skripts.

Aufruf:
    python3 tools/generate_home_assets.py
"""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
HOME_DIR = ROOT / "assets" / "ui" / "home"
WORLD_DIR = HOME_DIR / "world"
FS_DIR = ROOT / "assets" / "ui" / "fuehrerschein"
ALT_HOME_DIR = ROOT / "assets" / "alt" / "ui" / "home"
ALT_WORLD_DIR = ALT_HOME_DIR / "world"
ALT_FS_DIR = ROOT / "assets" / "alt" / "ui" / "fuehrerschein"

# Fill-Palette (Art Bible)
TEAL = "#0F4A54"
TEAL_LIGHT = "#0E8C99"
INK = "#24323A"
CREAM = "#FFF8E7"
PAPER = "#FFFDF6"
LEMON = "#FFD93D"
LEMON_DARK = "#D99A00"
LEMON_LIGHT = "#FFECA0"
LEAF = "#3E8E5A"
LEAF_DARK = "#26703F"
LEAF_LIGHT = "#7CC47B"
SKY = "#8ED8E8"
SKY_LIGHT = "#D9F3F5"
CORAL = "#FF8A65"
BERRY = "#C94F6D"
MEDIA = "#6C5CE7"
CODE = "#5B5BD6"
MATH = "#0E8C99"
DEUTSCH = "#B85C00"
ENGLISH = "#2457C5"
SACH = "#26703F"
BROWN = "#8C5A3A"
BROWN_DARK = "#5E3B24"


def hex_rgb(value: str) -> tuple[int, int, int, int]:
    value = value.lstrip("#")
    return (int(value[0:2], 16), int(value[2:4], 16), int(value[4:6], 16), 255)


def canvas(width: int, height: int, color: str | None = None) -> Image.Image:
    image = Image.new("RGBA", (width, height), hex_rgb(color) if color else (0, 0, 0, 0))
    return image


def draw_sky(image: Image.Image, width: int, height: int) -> None:
    draw = ImageDraw.Draw(image)
    bands = [
        (0, 52, "#69C4DA"),
        (52, 92, "#7FD3E4"),
        (92, 128, "#A6E2ED"),
        (128, 160, "#C9EFF3"),
        (160, 186, "#E9F8F5"),
        (186, 206, "#FFF8E7"),
    ]
    for top, bottom, color in bands:
        draw.rectangle((0, top, width, min(bottom, height)), fill=hex_rgb(color))
    # Sonne
    draw.ellipse((500, 28, 566, 94), fill=hex_rgb("#FFF0B0"))
    draw.ellipse((512, 40, 554, 82), fill=hex_rgb(LEMON_LIGHT))
    draw.ellipse((522, 50, 544, 72), fill=hex_rgb(LEMON))
    # Wolken (blockige Pixelwolken)
    clouds = [
        (58, 54, 16), (94, 46, 12), (130, 60, 9),
        (282, 38, 14), (312, 30, 10), (344, 44, 8),
        (420, 82, 11), (448, 74, 8), (472, 86, 7),
    ]
    for cx, cy, r in clouds:
        draw.rectangle((cx - r * 2, cy, cx + r * 2, cy + r), fill=hex_rgb("#FFFFFF"))
        draw.rectangle((cx - r, cy - r, cx + r, cy + r), fill=hex_rgb("#FFFFFF"))
        draw.rectangle((cx - r * 2, cy + r, cx + r * 2, cy + r + 3), fill=hex_rgb("#DDF3F6"))
    # Ferne Hügel
    draw.polygon([(0, 206), (70, 176), (146, 200), (232, 168), (318, 198), (404, 174), (492, 200), (574, 178), (640, 202), (640, 240), (0, 240)], fill=hex_rgb("#B8E0B2"))
    draw.polygon([(0, 222), (84, 196), (176, 218), (268, 190), (360, 216), (456, 194), (552, 220), (640, 198), (640, 260), (0, 260)], fill=hex_rgb("#8FCB8B"))
    # Rasen
    draw.rectangle((0, 232, width, height), fill=hex_rgb("#74BC72"))
    draw.rectangle((0, 232, width, 244), fill=hex_rgb("#63AC67"))
    for x in range(0, width, 17):
        y = 250 + ((x * 37) % 92)
        draw.line((x, y, x + 3, y - 7), fill=hex_rgb("#5FA663"), width=2)
    # Weg zum Stand
    path = [(282, height), (292, 330), (306, 292), (324, 268), (356, 268), (374, 292), (388, 330), (398, height)]
    draw.polygon(path, fill=hex_rgb("#E6D4A4"))
    draw.polygon([(292, height), (302, 330), (314, 296), (326, 276), (338, 276), (326, 296), (316, 330), (306, height)], fill=hex_rgb("#F3E5BE"))
    for x, y in [(310, 330), (324, 304), (350, 286), (372, 318), (338, 342), (318, 356), (360, 356)]:
        draw.rectangle((x, y, x + 4, y + 3), fill=hex_rgb("#CDB987"))
    # Baum links
    draw.rectangle((34, 184, 48, 246), fill=hex_rgb(BROWN))
    draw.rectangle((38, 184, 44, 246), fill=hex_rgb(BROWN_DARK))
    for cx, cy, r, color in [(26, 170, 30, "#4E9A5E"), (52, 160, 28, "#5FAF69"), (38, 144, 24, "#74BC72"), (22, 152, 18, "#8FCB8B")]:
        draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=hex_rgb(color))
    # Baum rechts
    draw.rectangle((596, 188, 610, 250), fill=hex_rgb(BROWN))
    for cx, cy, r, color in [(590, 172, 28, "#4E9A5E"), (616, 160, 24, "#63AC67"), (604, 144, 20, "#8FCB8B")]:
        draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=hex_rgb(color))
    # Zaun hinter dem Stand
    for x in range(70, 580, 44):
        if 300 < x < 460:
            continue
        draw.rectangle((x, 238, x + 5, 266), fill=hex_rgb("#A97C52"))
        draw.rectangle((x + 5, 238, x + 7, 266), fill=hex_rgb("#7C5535"))
    draw.rectangle((70, 246, 300, 251), fill=hex_rgb("#B98B5E"))
    draw.rectangle((460, 246, 580, 251), fill=hex_rgb("#B98B5E"))


def draw_foreground(image: Image.Image, width: int, height: int) -> None:
    draw = ImageDraw.Draw(image)
    # Linke Buschgruppe
    for cx, cy, rx, ry, color in [
        (24, 340, 70, 34, "#3E8E5A"), (88, 344, 54, 26, "#4E9A5E"),
        (142, 350, 36, 18, "#63AC67"), (8, 356, 46, 20, "#5FA663"),
    ]:
        draw.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=hex_rgb(color))
    # Rechte Buschgruppe
    for cx, cy, rx, ry, color in [
        (620, 344, 64, 28, "#3E8E5A"), (560, 350, 46, 20, "#4E9A5E"),
        (510, 356, 30, 14, "#63AC67"),
    ]:
        draw.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=hex_rgb(color))
    # Grashalme
    for x, y, h in [
        (54, 356, 20), (70, 352, 26), (112, 358, 16), (160, 354, 22),
        (500, 358, 18), (548, 352, 26), (584, 356, 20), (610, 350, 24),
        (240, 360, 14), (404, 360, 16),
    ]:
        draw.line((x, y, x - 3, y - h), fill=hex_rgb(LEAF_DARK), width=2)
        draw.line((x, y, x + 4, y - h + 4), fill=hex_rgb(LEAF), width=2)
    # Blumen
    flowers = [
        (58, 330, "#FF8A65"), (78, 342, "#FFD93D"), (124, 336, "#FFFFFF"),
        (148, 346, "#C94F6D"), (518, 340, "#FF8A65"), (552, 344, "#FFD93D"),
        (594, 336, "#FFFFFF"), (614, 348, "#C94F6D"),
        (206, 352, "#FFD93D"), (446, 354, "#FFFFFF"),
    ]
    for x, y, color in flowers:
        draw.line((x, y, x, y + 6), fill=hex_rgb(LEAF_DARK), width=2)
        draw.rectangle((x - 3, y - 3, x + 3, y + 3), fill=hex_rgb(color))
        draw.rectangle((x - 1, y - 1, x + 1, y + 1), fill=hex_rgb(LEMON_DARK))
    # Schmetterlinge als kleine Farbtupfer
    for cx, cy, color in [(238, 250, CORAL), (410, 238, LEMON)]:
        draw.ellipse((cx - 6, cy - 4, cx, cy + 4), fill=hex_rgb(color))
        draw.ellipse((cx + 2, cy - 4, cx + 8, cy + 4), fill=hex_rgb(color))
        draw.line((cx + 1, cy - 5, cx + 1, cy + 5), fill=hex_rgb(TEAL), width=1)


def icon_base() -> Image.Image:
    return canvas(96, 96)


def draw_icon_book() -> Image.Image:
    image = icon_base()
    d = ImageDraw.Draw(image)
    d.polygon([(12, 26), (46, 20), (46, 74), (12, 80)], fill=hex_rgb(PAPER), outline=hex_rgb(TEAL))
    d.polygon([(50, 20), (84, 26), (84, 80), (50, 74)], fill=hex_rgb(PAPER), outline=hex_rgb(TEAL))
    d.rectangle((44, 20, 50, 76), fill=hex_rgb(DEUTSCH))
    for y in (34, 44, 54, 64):
        d.line((18, y, 40, y - 3), fill=hex_rgb("#D7C9A7"), width=2)
        d.line((56, y - 3, 78, y), fill=hex_rgb("#D7C9A7"), width=2)
    d.rectangle((18, 26, 34, 34), fill=hex_rgb(LEMON))
    d.rectangle((22, 28, 30, 32), fill=hex_rgb(LEMON_DARK))
    return image


def draw_icon_market() -> Image.Image:
    image = icon_base()
    d = ImageDraw.Draw(image)
    d.rectangle((18, 46, 78, 82), fill=hex_rgb("#B98B5E"), outline=hex_rgb(TEAL))
    for x in range(20, 78, 12):
        d.rectangle((x, 48, x + 8, 80), fill=hex_rgb("#A97C52"))
    d.polygon([(12, 44), (24, 22), (72, 22), (84, 44)], fill=hex_rgb(LEMON), outline=hex_rgb(TEAL))
    for x in range(18, 78, 14):
        d.polygon([(x, 24), (x + 7, 24), (x + 5, 42), (x - 2, 42)], fill=hex_rgb(CREAM))
    d.ellipse((38, 50, 58, 70), fill=hex_rgb(LEMON), outline=hex_rgb(LEMON_DARK))
    d.ellipse((43, 55, 53, 65), fill=hex_rgb(LEMON_LIGHT))
    return image


def draw_icon_harbor() -> Image.Image:
    image = icon_base()
    d = ImageDraw.Draw(image)
    d.rectangle((40, 18, 46, 62), fill=hex_rgb(BROWN_DARK))
    d.polygon([(46, 20), (74, 32), (46, 46)], fill=hex_rgb(CREAM), outline=hex_rgb(TEAL))
    d.polygon([(40, 28), (20, 34), (40, 48)], fill=hex_rgb(SKY), outline=hex_rgb(TEAL))
    d.polygon([(18, 62), (78, 62), (68, 82), (28, 82)], fill=hex_rgb(ENGLISH), outline=hex_rgb(TEAL))
    d.line((18, 74, 78, 74), fill=hex_rgb(CREAM), width=3)
    for x, y in [(10, 84), (28, 88), (48, 84), (68, 88), (86, 84)]:
        d.arc((x - 6, y - 4, x + 6, y + 4), 0, 180, fill=hex_rgb(SKY), width=3)
    return image


def draw_icon_workshop() -> Image.Image:
    image = icon_base()
    d = ImageDraw.Draw(image)
    d.rectangle((24, 30, 72, 74), fill=hex_rgb("#E4E9F8"), outline=hex_rgb(TEAL))
    d.rectangle((24, 30, 72, 42), fill=hex_rgb(CODE))
    d.rectangle((34, 48, 46, 58), fill=hex_rgb(TEAL))
    d.rectangle((50, 48, 62, 58), fill=hex_rgb(TEAL))
    d.line((48, 30, 48, 18), fill=hex_rgb(TEAL), width=4)
    d.ellipse((40, 8, 56, 24), fill=hex_rgb(LEMON), outline=hex_rgb(TEAL))
    for x in (16, 80):
        d.ellipse((x - 8, 40, x + 8, 56), fill=hex_rgb(LEMON), outline=hex_rgb(TEAL))
        d.rectangle((x - 3, 44, x + 3, 52), fill=hex_rgb(LEMON_DARK))
    d.rectangle((36, 66, 60, 74), fill=hex_rgb(CODE))
    return image


def draw_icon_garden() -> Image.Image:
    image = icon_base()
    d = ImageDraw.Draw(image)
    d.polygon([(26, 48), (70, 48), (64, 82), (32, 82)], fill=hex_rgb("#C97A4A"), outline=hex_rgb(TEAL))
    d.rectangle((24, 44, 72, 52), fill=hex_rgb("#A85E33"), outline=hex_rgb(TEAL))
    d.line((48, 44, 48, 26), fill=hex_rgb(LEAF_DARK), width=4)
    d.ellipse((26, 18, 48, 34), fill=hex_rgb(LEAF), outline=hex_rgb(TEAL))
    d.ellipse((48, 24, 70, 40), fill=hex_rgb(LEAF_LIGHT), outline=hex_rgb(TEAL))
    d.ellipse((38, 34, 58, 44), fill=hex_rgb(LEAF), outline=hex_rgb(TEAL))
    d.ellipse((40, 14, 56, 30), fill=hex_rgb(LEMON), outline=hex_rgb(TEAL))
    return image


def draw_icon_studio() -> Image.Image:
    image = icon_base()
    d = ImageDraw.Draw(image)
    d.rectangle((16, 32, 80, 72), fill=hex_rgb(MEDIA), outline=hex_rgb(TEAL))
    d.rectangle((26, 22, 50, 36), fill=hex_rgb(MEDIA))
    d.rectangle((60, 24, 80, 34), fill=hex_rgb(MEDIA))
    d.ellipse((34, 40, 62, 68), fill=hex_rgb(CREAM), outline=hex_rgb(TEAL))
    d.ellipse((40, 46, 56, 62), fill=hex_rgb(SKY), outline=hex_rgb(TEAL))
    d.ellipse((44, 50, 52, 58), fill=hex_rgb(TEAL))
    d.rectangle((68, 40, 78, 50), fill=hex_rgb(LEMON), outline=hex_rgb(TEAL))
    d.arc((20, 16, 76, 50), 180, 360, fill=hex_rgb(TEAL), width=4)
    return image


def draw_glow() -> Image.Image:
    image = canvas(512, 512)
    pixels = image.load()
    for y in range(512):
        for x in range(512):
            dx = x - 256
            dy = y - 256
            distance = math.sqrt(dx * dx + dy * dy)
            if distance >= 256:
                continue
            alpha = int(90 * (1.0 - distance / 256.0) ** 2)
            if alpha > 0:
                pixels[x, y] = (255, 236, 170, alpha)
    return image


def _hash01(x: int, y: int, seed: int) -> float:
    value = (x * 73856093) ^ (y * 19349663) ^ (seed * 83492791)
    value &= 0xFFFFFFFF
    value ^= value >> 13
    value = (value * 1274126177) & 0xFFFFFFFF
    value ^= value >> 16
    return (value & 0xFFFFFF) / float(0xFFFFFF)


def _mix_rgb(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return (
        round(a[0] * (1.0 - t) + b[0] * t),
        round(a[1] * (1.0 - t) + b[1] * t),
        round(a[2] * (1.0 - t) + b[2] * t),
    )


def _smooth_noise(value: float, seed: int) -> float:
    lower = int(math.floor(value))
    fraction = value - lower
    fraction = fraction * fraction * (3.0 - 2.0 * fraction)
    a = _hash01(lower, 0, seed)
    b = _hash01(lower + 1, 0, seed)
    return a * (1.0 - fraction) + b * fraction


def draw_watercolor_plate(width: int, height: int, color_hex: str, seed: int = 0) -> Image.Image:
    """Malt eine unregelmäßige Wasserfarben-Fläche für die Weltbuttons.

    Die Fläche hat ausgefranste Ränder, Papierkorn, Farbverläufe und kleine
    Spritzer. Sie liegt als eigenes Asset über der leeren Schildfläche der
    Requisite, damit Text und Fortschritt weiterhin in Godot bleiben.
    """
    image = canvas(width, height)
    pixels = image.load()
    base = hex_rgb(color_hex)[:3]
    paper = hex_rgb(CREAM)[:3]
    tint = _mix_rgb(base, paper, 0.08)
    margin = max(4, min(9, int(min(width, height) * 0.075)))
    inner_w = width - margin * 2
    inner_h = height - margin * 2
    radius = max(3.0, min(22.0, inner_h * 0.42))
    center_x = width * 0.5
    center_y = height * 0.5
    rect_x = inner_w * 0.5 - radius
    rect_y = inner_h * 0.5 - radius
    wobble_scale = max(0.6, min(3.0, min(width, height) * 0.035))
    blooms = []
    for index in range(4):
        blooms.append((
            margin + _hash01(index, 1, seed + 11) * inner_w,
            margin + _hash01(index, 2, seed + 13) * inner_h,
            max(8.0, min(width, height) * (0.18 + 0.22 * _hash01(index, 3, seed + 17))),
            (_hash01(index, 4, seed + 19) - 0.5) * 0.10,
        ))

    for y in range(height):
        for x in range(width):
            qx = abs(x - center_x) - rect_x
            qy = abs(y - center_y) - rect_y
            ax = max(qx, 0.0)
            ay = max(qy, 0.0)
            distance = math.hypot(ax, ay) + min(max(qx, qy), 0.0) - radius
            signed = -distance
            wobble = (
                (_smooth_noise(y / 17.0, seed) - 0.5) * 2.2
                + (_smooth_noise(y / 7.0, seed + 1) - 0.5) * 0.8
                + (_smooth_noise((x + y) / 13.0, seed + 2) - 0.5) * 1.4
                + (_smooth_noise(x / 19.0, seed + 3) - 0.5) * 0.7
            ) * wobble_scale * 1.15
            edge = signed + wobble
            if edge >= 0.0:
                alpha = 255
            elif edge > -3.2:
                t = 1.0 + edge / 3.2
                alpha = int(255 * (t * t * (3.0 - 2.0 * t)))
            else:
                alpha = 0
                # Kleine Farbspritzer knapp außerhalb der Fläche.
                if edge > -8.0 and _hash01(x // 2, y // 2, seed + 3) > 0.986:
                    alpha = 38 + int(42 * _hash01(x, y, seed + 5))
            if alpha <= 0:
                continue
            grain = (_hash01(x // 2, y // 2, seed + 7) - 0.5) * 10.0
            streak = 3.4 * math.sin(y * 0.55 + seed * 1.4) + 1.9 * math.sin(y * 1.3 + x * 0.06 + seed)
            edge_dark = 0.0
            if edge > 0.0:
                edge_dark = 0.11 * max(0.0, min(1.0, (6.0 - edge) / 6.0))
            center_light = 0.035 * max(
                0.0,
                1.0 - math.hypot((x - center_x) / (width * 0.58), (y - center_y) / (height * 0.58)),
            )
            bloom_tint = 0.0
            for bloom_x, bloom_y, bloom_radius, bloom_strength in blooms:
                bloom_distance = math.hypot(x - bloom_x, y - bloom_y) / bloom_radius
                if bloom_distance < 1.0:
                    bloom_tint += bloom_strength * (1.0 - bloom_distance) ** 2
            factor = 1.0 + (grain + streak) / 100.0 - edge_dark + center_light + bloom_tint
            red = min(255, max(0, round(tint[0] * factor)))
            green = min(255, max(0, round(tint[1] * factor)))
            blue = min(255, max(0, round(tint[2] * factor)))
            pixels[x, y] = (red, green, blue, alpha)
    smoothed_alpha = image.getchannel("A").filter(ImageFilter.GaussianBlur(0.7))
    image.putalpha(smoothed_alpha)
    return image


def draw_leaf_ornament() -> Image.Image:
    image = canvas(128, 128)
    d = ImageDraw.Draw(image)
    points = []
    for index in range(41):
        t = index / 40
        x = 26 + 76 * t
        y = 86 - 54 * t - 16 * math.sin(math.pi * t)
        points.append((x, y))
    for index in range(41):
        t = 1 - index / 40
        x = 26 + 76 * t
        y = 86 - 54 * t + 16 * math.sin(math.pi * t)
        points.append((x, y))
    d.polygon(points, fill=hex_rgb(LEAF), outline=hex_rgb(LEAF_DARK))
    d.line([(34, 86), (96, 34)], fill=hex_rgb(CREAM), width=3)
    d.line([(26, 86), (14, 96)], fill=hex_rgb(BROWN), width=5)
    return image


def draw_stamp() -> Image.Image:
    image = canvas(64, 64)
    d = ImageDraw.Draw(image)
    d.ellipse((3, 3, 61, 61), fill=hex_rgb(LEAF), outline=hex_rgb(TEAL), width=3)
    d.ellipse((9, 9, 55, 55), outline=hex_rgb(CREAM), width=2)
    d.line([(19, 33), (28, 43), (46, 20)], fill=hex_rgb(CREAM), width=6, joint="curve")
    d.ellipse((12, 12, 20, 20), fill=hex_rgb(LEMON))
    return image


def draw_seal() -> Image.Image:
    size = 160
    image = canvas(size, size)
    d = ImageDraw.Draw(image)
    center = size / 2
    for step in range(24):
        angle = step * (math.tau / 24)
        x = center + math.cos(angle) * 66
        y = center + math.sin(angle) * 66
        d.ellipse((x - 13, y - 13, x + 13, y + 13), fill=hex_rgb(LEMON), outline=hex_rgb(TEAL), width=3)
    d.ellipse((22, 22, 138, 138), fill=hex_rgb(LEMON_DARK), outline=hex_rgb(TEAL), width=4)
    d.ellipse((32, 32, 128, 128), fill=hex_rgb(LEMON), outline=hex_rgb(CREAM), width=3)
    # Zitrone
    d.ellipse((54, 56, 106, 108), fill=hex_rgb(LEMON_LIGHT), outline=hex_rgb(TEAL), width=3)
    d.ellipse((64, 66, 82, 84), fill=hex_rgb(LEMON))
    d.ellipse((88, 74, 98, 84), fill=hex_rgb(LEMON))
    d.polygon([(88, 46), (102, 34), (112, 40), (104, 56)], fill=hex_rgb(LEAF), outline=hex_rgb(TEAL))
    d.arc((50, 24, 110, 84), 200, 340, fill=hex_rgb(TEAL), width=3)
    return image


def draw_certificate_bg() -> Image.Image:
    width, height = 960, 600
    image = canvas(width, height, CREAM)
    d = ImageDraw.Draw(image)
    # Papierkorn
    for x in range(0, width, 7):
        for y in range(0, height, 7):
            if (x * 13 + y * 29) % 41 == 0:
                d.point((x, y), fill=hex_rgb("#F1E7CE"))
    # Rahmen
    d.rectangle((18, 18, width - 18, height - 18), outline=hex_rgb(TEAL), width=5)
    d.rectangle((30, 30, width - 30, height - 30), outline=hex_rgb(LEMON), width=2)
    # Wasserzeichen
    watermark = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    wd = ImageDraw.Draw(watermark)
    wd.ellipse((730, 320, 930, 520), outline=hex_rgb("#F3E5BE"), width=10)
    wd.ellipse((760, 350, 900, 490), outline=hex_rgb("#F7EDD2"), width=8)
    image.alpha_composite(watermark)
    # Zarte Linien für die Modulliste
    for y in range(404, 520, 28):
        d.line((90, y, 870, y), fill=hex_rgb("#EFE2C2"), width=1)
    return image


def main() -> None:
    for folder in (HOME_DIR, WORLD_DIR, FS_DIR, ALT_HOME_DIR, ALT_WORLD_DIR, ALT_FS_DIR):
        folder.mkdir(parents=True, exist_ok=True)

    # Hintergrund in 640x360 zeichnen und 2x nearest skalieren.
    small = canvas(640, 360)
    draw_sky(small, 640, 360)
    small.resize((1280, 720), Image.Resampling.NEAREST).save(ALT_HOME_DIR / "garden_bg.png")

    foreground = canvas(640, 360)
    draw_foreground(foreground, 640, 360)
    foreground.resize((1280, 720), Image.Resampling.NEAREST).save(ALT_HOME_DIR / "garden_foreground.png")

    icons = {
        "location_bibliothek.png": draw_icon_book,
        "location_markt.png": draw_icon_market,
        "location_hafen.png": draw_icon_harbor,
        "location_werkstatt.png": draw_icon_workshop,
        "location_garten.png": draw_icon_garden,
        "location_medienstudio.png": draw_icon_studio,
    }
    for name, builder in icons.items():
        builder().save(ALT_HOME_DIR / name)

    plates = {
        "plate_deutsch.png": (204, 80, "#A9563F", 11),
        "plate_englisch.png": (228, 114, "#3D6F9E", 23),
        "plate_mathe.png": (124, 100, "#2F7D86", 37),
        "plate_code.png": (174, 92, "#5B4B7A", 41),
        "plate_sach.png": (146, 100, "#4F6B3A", 53),
        "plate_medien.png": (140, 36, "#6B4B7A", 67),
        "plate_cta.png": (340, 105, "#46603A", 79),
    }
    for name, (width, height, color, seed) in plates.items():
        draw_watercolor_plate(width, height, color, seed).save(ALT_WORLD_DIR / name)

    draw_leaf_ornament().save(HOME_DIR / "ornament_leaf.png")
    draw_glow().save(WORLD_DIR / "glow_soft.png")
    draw_stamp().save(ALT_FS_DIR / "stamp_done.png")
    draw_seal().save(FS_DIR / "certificate_seal.png")
    draw_certificate_bg().save(ALT_FS_DIR / "certificate_bg.png")

    print("generate_home_assets: Platzhalter geschrieben")
    active_paths = [WORLD_DIR / "glow_soft.png", HOME_DIR / "ornament_leaf.png", FS_DIR / "certificate_seal.png"]
    archived_paths = list(ALT_HOME_DIR.glob("*.png")) + list(ALT_WORLD_DIR.glob("*.png")) + list(ALT_FS_DIR.glob("*.png"))
    for path in sorted(active_paths + archived_paths):
        print("  " + str(path.relative_to(ROOT)))


if __name__ == "__main__":
    main()
