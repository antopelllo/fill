#!/usr/bin/env python3
"""Draw the artwork for the "place_parts" task type.

All images are original Fill artwork (MIT, see LICENSE) and are generated
deterministically so the sources can be reproduced without binary editors.
The boards use a 640x400 logical canvas; pieces are drawn at 2x for crisp
scaling on high-density screens.

Run:
    python3 tools/generate_place_assets.py
"""

from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "ui" / "place"

# Draw everything supersampled, then downscale. EXPORT_SCALE=2 keeps the PNGs
# at twice the logical size used by the lesson JSON (640x400 boards).
SS = 4
EXPORT_SCALE = 2

OUTLINE = "#123E47"
INK = "#24323A"
WHITE = "#FFFFFF"
SNOW = "#F8FDFF"
SNOW_SHADOW = "#D7EDF5"
SKY_TOP = "#BFE8FF"
SKY_BOTTOM = "#EDFAFF"
GROUND = "#F5FCFE"
GROUND_SHADOW = "#DCEEF3"
CARROT = "#F28C00"
CARROT_DARK = "#C96A00"
HAT_RED = "#E33B3B"
HAT_DARK = "#B32626"
YELLOW = "#FFE14D"
BROWN = "#6D4C41"
BROWN_LIGHT = "#8D6E63"
SKIN = "#FFD6B0"
SKIN_SHADOW = "#F2B98E"
HAIR = "#6D4C41"
SHIRT = "#1769E0"
SHIRT_DARK = "#0F4FA8"
PANTS = "#2E8B57"
PANTS_DARK = "#1F6B41"
SHOE = "#37474F"
LUNG = "#F4A6B8"
LUNG_DARK = "#D97F95"
BRAIN = "#F3C6D8"
BRAIN_DARK = "#D89CB4"
HEART = "#E53935"
HEART_DARK = "#B71C1C"
STOMACH = "#F4A261"
STOMACH_DARK = "#D9823F"
INTESTINE = "#E76F51"
INTESTINE_DARK = "#C4553A"
CAR_RED = "#E33B3B"
CAR_DARK = "#B32626"
GLASS = "#BDE7F5"
TYRE = "#2B3A42"
HUB = "#B0BEC5"
ENGINE = "#78909C"
ENGINE_DARK = "#546E7A"
PCB = "#2E7D32"
PCB_DARK = "#1B5E20"
CHIP = "#F2C94C"
CHIP_DARK = "#C9A227"
RAM_BLUE = "#1565C0"
GPU = "#37474F"
GPU_DARK = "#263238"
METAL = "#90A4AE"
METAL_DARK = "#607D8B"
DESK = "#D7B98E"
DESK_DARK = "#B8956A"


def canvas(width: int, height: int) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    image = Image.new("RGBA", (width * SS, height * SS), (0, 0, 0, 0))
    return image, ImageDraw.Draw(image)


def sc(value: float) -> int:
    return int(round(value * SS))


def points(values: list[tuple[float, float]]) -> list[tuple[int, int]]:
    return [(sc(x), sc(y)) for x, y in values]


def _draw_outline_line(draw: ImageDraw.ImageDraw, xy: list[tuple[int, int]], color: str, width: float) -> None:
    if len(xy) >= 2:
        draw.line(xy, fill=color, width=sc(width), joint="curve")
        radius = max(1, sc(width * 0.5))
        for x, y in (xy[0], xy[-1]):
            draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=color)


def poly(
    draw: ImageDraw.ImageDraw,
    values: list[tuple[float, float]],
    fill: str,
    outline: str | None = OUTLINE,
    width: float = 3.0,
) -> None:
    xy = points(values)
    draw.polygon(xy, fill=fill)
    if outline:
        _draw_outline_line(draw, xy + [xy[0]], outline, width)


def ellipse(
    draw: ImageDraw.ImageDraw,
    box: tuple[float, float, float, float],
    fill: str,
    outline: str | None = OUTLINE,
    width: float = 3.0,
) -> None:
    scaled = (sc(box[0]), sc(box[1]), sc(box[2]), sc(box[3]))
    draw.ellipse(scaled, fill=fill, outline=outline, width=sc(width) if outline else 0)


def rect(
    draw: ImageDraw.ImageDraw,
    box: tuple[float, float, float, float],
    fill: str,
    radius: float = 0,
    outline: str | None = OUTLINE,
    width: float = 3.0,
) -> None:
    scaled = (sc(box[0]), sc(box[1]), sc(box[2]), sc(box[3]))
    if radius > 0:
        draw.rounded_rectangle(
            scaled,
            radius=sc(radius),
            fill=fill,
            outline=outline,
            width=sc(width) if outline else 0,
        )
    else:
        draw.rectangle(scaled, fill=fill, outline=outline, width=sc(width) if outline else 0)


def line(
    draw: ImageDraw.ImageDraw,
    values: list[tuple[float, float]],
    color: str,
    width: float = 3.0,
) -> None:
    _draw_outline_line(draw, points(values), color, width)


def gradient(image: Image.Image, top: str, bottom: str, height: int) -> None:
    draw = ImageDraw.Draw(image)
    top_rgb = Image.new("RGB", (1, 1), top).getpixel((0, 0))
    bottom_rgb = Image.new("RGB", (1, 1), bottom).getpixel((0, 0))
    total = height * SS
    for y in range(total):
        t = y / max(1, total - 1)
        color = tuple(int(top_rgb[i] * (1 - t) + bottom_rgb[i] * t) for i in range(3))
        draw.line((0, y, image.width, y), fill=color + (255,))


def snowflakes(draw: ImageDraw.ImageDraw, width: int, height: int, count: int, seed: int) -> None:
    rng = random.Random(seed)
    for _ in range(count):
        x = rng.uniform(8, width - 8)
        y = rng.uniform(8, height * 0.78)
        radius = rng.choice([1.2, 1.6, 2.0, 2.4])
        ellipse(draw, (x - radius, y - radius, x + radius, y + radius), "#FFFFFF", None, 0)


def cloud(draw: ImageDraw.ImageDraw, x: float, y: float, scale: float = 1.0) -> None:
    ellipse(draw, (x, y, x + 44 * scale, y + 24 * scale), "#FFFFFF", "#D8EEF6", 1.5)
    ellipse(draw, (x + 24 * scale, y - 8 * scale, x + 72 * scale, y + 22 * scale), "#FFFFFF", "#D8EEF6", 1.5)
    ellipse(draw, (x + 52 * scale, y + 2 * scale, x + 90 * scale, y + 24 * scale), "#FFFFFF", "#D8EEF6", 1.5)


def rounded_alpha(image: Image.Image, width: int, height: int, radius: float) -> Image.Image:
    mask = Image.new("L", (width * SS, height * SS), 0)
    mdraw = ImageDraw.Draw(mask)
    mdraw.rounded_rectangle(
        (0, 0, width * SS - 1, height * SS - 1),
        radius=sc(radius),
        fill=255,
    )
    alpha = ImageChops.multiply(image.getchannel("A"), mask)
    image.putalpha(alpha)
    return image


def save(image: Image.Image, width: int, height: int, relative: str, rounded: float = 0.0) -> None:
    if rounded > 0:
        image = rounded_alpha(image, width, height, rounded)
    final = image.resize((width * EXPORT_SCALE, height * EXPORT_SCALE), Image.LANCZOS)
    path = OUT / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    final.save(path)
    print(f"  {path.relative_to(ROOT)} ({final.width}x{final.height})")


# ---------------------------------------------------------------------------
# Snowman
# ---------------------------------------------------------------------------


def snowman_board() -> None:
    width, height = 640, 400
    image, draw = canvas(width, height)
    gradient(image, SKY_TOP, SKY_BOTTOM, height)
    draw = ImageDraw.Draw(image)
    cloud(draw, 70, 58, 1.0)
    cloud(draw, 470, 42, 0.8)
    # Sun
    ellipse(draw, (536, 42, 596, 102), "#FFF2A8", "#F2C94C", 2)
    # Rolling snow hill (one shape, so there is no seam in the middle).
    ellipse(draw, (-110, 286, 750, 470), GROUND, "#D3EAF1", 2)
    rect(draw, (0, 352, 640, 400), GROUND, 0, None, 0)
    # Tiny trees left and right keep the centre clear.
    for x, scale in ((34, 0.9), (586, 0.8)):
        rect(draw, (x - 5 * scale, 300, x + 5 * scale, 352), BROWN, 3, OUTLINE, 1.4)
        poly(draw, [(x, 248), (x - 30 * scale, 316), (x + 30 * scale, 316)], "#4E9B6E", OUTLINE, 1.6)
        poly(draw, [(x, 268), (x - 22 * scale, 326), (x + 22 * scale, 326)], "#3F845B", OUTLINE, 1.6)
    snowflakes(draw, width, height, 34, 71)
    save(image, width, height, "snowman/board_snowman.png", rounded=24)


def snowman_pieces() -> None:
    # Bottom ball 160x150
    image, draw = canvas(160, 150)
    ellipse(draw, (4, 2, 156, 148), SNOW, OUTLINE, 3.5)
    ellipse(draw, (32, 100, 128, 142), SNOW_SHADOW, None, 0)
    for x, y in ((52, 46), (104, 40), (78, 70)):
        ellipse(draw, (x - 2, y - 2, x + 2, y + 2), "#E5F4F9", None, 0)
    save(image, 160, 150, "snowman/ball_bottom.png")

    # Middle ball 116x115
    image, draw = canvas(116, 115)
    ellipse(draw, (3, 2, 113, 113), SNOW, OUTLINE, 3.2)
    ellipse(draw, (24, 74, 96, 108), SNOW_SHADOW, None, 0)
    for y in (34, 58, 82):
        ellipse(draw, (55, y, 61, y + 6), INK, None, 0)
    save(image, 116, 115, "snowman/ball_middle.png")

    # Head 84x84
    image, draw = canvas(84, 84)
    ellipse(draw, (2, 2, 82, 82), SNOW, OUTLINE, 3.0)
    ellipse(draw, (26, 34, 34, 42), INK, None, 0)
    ellipse(draw, (50, 34, 58, 42), INK, None, 0)
    line(draw, [(30, 57), (38, 63), (46, 64), (54, 57)], INK, 2.6)
    ellipse(draw, (17, 48, 29, 56), "#FFD1D1", None, 0)
    ellipse(draw, (55, 48, 67, 56), "#FFD1D1", None, 0)
    save(image, 84, 84, "snowman/head.png")

    # Carrot nose 44x18 (base at the face on the left, tip pointing right)
    image, draw = canvas(44, 18)
    poly(draw, [(2, 2), (2, 16), (42, 9)], CARROT, OUTLINE, 2.2)
    line(draw, [(10, 5), (32, 8)], CARROT_DARK, 2.0)
    save(image, 44, 18, "snowman/nose.png")

    # Hat 96x52
    image, draw = canvas(96, 52)
    rect(draw, (20, 4, 76, 36), HAT_RED, 5, OUTLINE, 2.6)
    rect(draw, (20, 24, 76, 34), YELLOW, 2, OUTLINE, 1.8)
    rect(draw, (6, 34, 90, 47), HAT_DARK, 6, OUTLINE, 2.6)
    save(image, 96, 52, "snowman/hat.png")

    # Arms 280x80
    image, draw = canvas(280, 80)
    for pts in (
        [(20, 60), (74, 42), (136, 30)],
        [(144, 30), (208, 42), (260, 60)],
    ):
        line(draw, pts, OUTLINE, 8.0)
        line(draw, pts, BROWN, 4.2)
    # Twig fingers at the outer ends.
    for x, y, direction in ((20, 60, -1), (260, 60, 1)):
        line(draw, [(x, y), (x + direction * 8, y - 18)], OUTLINE, 5.0)
        line(draw, [(x, y), (x + direction * 8, y - 18)], BROWN, 2.4)
        line(draw, [(x, y), (x + direction * 13, y + 2)], OUTLINE, 5.0)
        line(draw, [(x, y), (x + direction * 13, y + 2)], BROWN, 2.4)
    save(image, 280, 80, "snowman/arms.png")


# ---------------------------------------------------------------------------
# Body
# ---------------------------------------------------------------------------


def body_board() -> None:
    width, height = 640, 400
    image, draw = canvas(width, height)
    gradient(image, "#E4F7F2", "#F7FDFB", height)
    draw = ImageDraw.Draw(image)
    cloud(draw, 56, 54, 0.8)
    cloud(draw, 490, 66, 0.9)
    ellipse(draw, (-80, 292, 300, 460), "#CFEBDD", None, 0)
    ellipse(draw, (340, 302, 760, 470), "#CFEBDD", None, 0)
    rect(draw, (0, 352, 640, 400), "#C3E5D3", 0, None, 0)
    # Soft body silhouette for the empty slots.
    ellipse(draw, (278, 48, 362, 132), "#E4EEF0", "#AFCBD1", 2.2)
    rect(draw, (276, 132, 364, 242), "#E4EEF0", 22, "#AFCBD1", 2.2)
    rect(draw, (232, 140, 280, 240), "#E4EEF0", 16, "#AFCBD1", 2.2)
    rect(draw, (360, 140, 408, 240), "#E4EEF0", 16, "#AFCBD1", 2.2)
    rect(draw, (284, 240, 320, 360), "#E4EEF0", 12, "#AFCBD1", 2.2)
    rect(draw, (320, 240, 356, 360), "#E4EEF0", 12, "#AFCBD1", 2.2)
    save(image, width, height, "body/board_body.png", rounded=24)


def body_pieces() -> None:
    # Head
    image, draw = canvas(84, 84)
    ellipse(draw, (5, 8, 79, 82), SKIN, OUTLINE, 3.0)
    # Hair cap
    draw.chord((sc(7), sc(7), sc(77), sc(52)), 180, 360, fill=HAIR, outline=OUTLINE, width=sc(3))
    ellipse(draw, (28, 42, 36, 50), INK, None, 0)
    ellipse(draw, (50, 42, 58, 50), INK, None, 0)
    line(draw, [(32, 64), (42, 69), (52, 64)], INK, 2.4)
    save(image, 84, 84, "body/head.png")

    # Torso / shirt
    image, draw = canvas(88, 110)
    rect(draw, (10, 4, 78, 106), SHIRT, 18, OUTLINE, 3.0)
    poly(draw, [(30, 4), (44, 22), (58, 4)], SHIRT_DARK, OUTLINE, 2.0)
    line(draw, [(44, 26), (44, 92)], SHIRT_DARK, 2.0)
    ellipse(draw, (39, 48, 49, 58), YELLOW, OUTLINE, 1.2)
    save(image, 88, 110, "body/torso.png")

    # Arms
    for side in ("left", "right"):
        image, draw = canvas(48, 100)
        rect(draw, (14, 2, 40, 82), SKIN, 13, OUTLINE, 2.6)
        ellipse(draw, (13, 70, 41, 98), SKIN, OUTLINE, 2.6)
        line(draw, [(24, 78), (24, 90)], SKIN_SHADOW, 2.0)
        if side == "right":
            image = image.transpose(Image.FLIP_LEFT_RIGHT)
        save(image, 48, 100, f"body/arm_{side}.png")

    # Legs
    for side in ("left", "right"):
        image, draw = canvas(36, 120)
        rect(draw, (7, 2, 29, 94), PANTS, 10, OUTLINE, 2.6)
        rect(draw, (3, 88, 33, 116), SHOE, 10, OUTLINE, 2.6)
        line(draw, [(10, 98), (26, 98)], "#546E7A", 1.6)
        if side == "right":
            image = image.transpose(Image.FLIP_LEFT_RIGHT)
        save(image, 36, 120, f"body/leg_{side}.png")


# ---------------------------------------------------------------------------
# Organs
# ---------------------------------------------------------------------------


def organs_board() -> None:
    width, height = 640, 400
    image, draw = canvas(width, height)
    gradient(image, "#FFF3F3", "#FFF9F1", height)
    draw = ImageDraw.Draw(image)
    cloud(draw, 58, 64, 0.7)
    cloud(draw, 492, 52, 0.8)
    # Torso silhouette (head + neck + chest + belly).
    ellipse(draw, (282, 30, 358, 114), "#DCD3DE", "#B4A4BA", 2.6)
    rect(draw, (304, 98, 336, 120), "#DCD3DE", 6, "#B4A4BA", 2.0)
    rect(draw, (238, 108, 402, 356), "#E4DEE6", 50, "#B4A4BA", 2.4)
    # Soft rib hints
    for y in (158, 190, 222):
        line(draw, [(262, y), (286, y - 8)], "#CFC2D2", 2.0)
        line(draw, [(354, y - 8), (378, y)], "#CFC2D2", 2.0)
    save(image, width, height, "organs/board_organs.png", rounded=24)


def organs_pieces() -> None:
    # Brain
    image, draw = canvas(52, 44)
    ellipse(draw, (3, 5, 49, 41), BRAIN, OUTLINE, 2.4)
    for pts in (
        [(12, 22), (22, 14), (32, 22), (40, 15)],
        [(10, 30), (20, 25), (30, 32), (42, 26)],
        [(26, 8), (26, 36)],
    ):
        line(draw, pts, BRAIN_DARK, 1.8)
    save(image, 52, 44, "organs/brain.png")

    # Lungs
    image, draw = canvas(88, 80)
    rect(draw, (40, 4, 48, 34), "#F7B8C6", 6, OUTLINE, 2.0)
    ellipse(draw, (6, 20, 42, 76), LUNG, OUTLINE, 2.4)
    ellipse(draw, (46, 20, 82, 76), LUNG, OUTLINE, 2.4)
    line(draw, [(18, 36), (18, 64)], LUNG_DARK, 1.6)
    line(draw, [(70, 36), (70, 64)], LUNG_DARK, 1.6)
    save(image, 88, 80, "organs/lungs.png")

    # Heart
    image, draw = canvas(44, 44)
    ellipse(draw, (3, 5, 25, 27), HEART, OUTLINE, 2.2)
    ellipse(draw, (19, 5, 41, 27), HEART, OUTLINE, 2.2)
    poly(draw, [(5, 20), (39, 20), (22, 41)], HEART, OUTLINE, 2.2)
    line(draw, [(13, 12), (18, 18)], HEART_DARK, 1.4)
    save(image, 44, 44, "organs/heart.png")

    # Stomach
    image, draw = canvas(38, 34)
    ellipse(draw, (3, 4, 35, 30), STOMACH, OUTLINE, 2.2)
    line(draw, [(8, 16), (16, 22), (27, 18)], STOMACH_DARK, 1.6)
    save(image, 38, 34, "organs/stomach.png")

    # Intestines
    image, draw = canvas(72, 62)
    line(
        draw,
        [(8, 18), (22, 10), (36, 20), (48, 10), (62, 20), (54, 32), (38, 24), (24, 34), (12, 28), (18, 46), (34, 38), (50, 48), (62, 40)],
        INTESTINE_DARK,
        7.0,
    )
    line(
        draw,
        [(8, 18), (22, 10), (36, 20), (48, 10), (62, 20), (54, 32), (38, 24), (24, 34), (12, 28), (18, 46), (34, 38), (50, 48), (62, 40)],
        INTESTINE,
        4.0,
    )
    save(image, 72, 62, "organs/intestines.png")


# ---------------------------------------------------------------------------
# Car
# ---------------------------------------------------------------------------


def car_board() -> None:
    width, height = 640, 400
    image, draw = canvas(width, height)
    gradient(image, "#DDF2FF", "#F6FCFF", height)
    draw = ImageDraw.Draw(image)
    cloud(draw, 54, 52, 0.8)
    cloud(draw, 470, 40, 0.9)
    # Road
    rect(draw, (0, 318, 640, 400), "#4A5A63", 0, None, 0)
    rect(draw, (0, 326, 640, 338), "#5E707A", 0, None, 0)
    for x in range(0, 640, 80):
        rect(draw, (x + 10, 364, x + 50, 372), "#F4E7B0", 3, None, 0)
    # Car silhouette / chassis (same outline as the removable body piece).
    body_points = [(148, 248), (144, 202), (164, 204), (180, 154), (238, 126), (378, 126), (432, 150), (488, 196), (496, 236), (482, 260), (160, 260)]
    poly(draw, body_points, "#DDE7EA", "#AFC8CE", 2.4)
    ellipse(draw, (180, 245, 270, 335), "#E8F1F3", "#AFC8CE", 2.4)
    ellipse(draw, (400, 245, 490, 335), "#E8F1F3", "#AFC8CE", 2.4)
    line(draw, [(224, 290), (416, 290)], "#AFC8CE", 2.0)
    save(image, width, height, "car/board_car.png", rounded=24)


def car_pieces() -> None:
    # Body 360x160
    image, draw = canvas(360, 160)
    body_points = [(8, 138), (4, 92), (24, 94), (40, 44), (98, 16), (238, 16), (292, 40), (348, 86), (356, 126), (342, 150), (20, 150)]
    poly(draw, body_points, CAR_RED, OUTLINE, 3.2)
    # Windows
    poly(draw, [(72, 40), (112, 28), (168, 28), (168, 82), (58, 82)], GLASS, OUTLINE, 2.0)
    poly(draw, [(180, 28), (232, 28), (268, 46), (280, 82), (180, 82)], GLASS, OUTLINE, 2.0)
    # Wheel arches (transparent cut-outs).
    mask = Image.new("L", image.size, 0)
    mdraw = ImageDraw.Draw(mask)
    mdraw.ellipse((sc(35), sc(112), sc(130), sc(207)), fill=255)
    mdraw.ellipse((sc(230), sc(112), sc(325), sc(207)), fill=255)
    alpha = ImageChops.subtract(image.getchannel("A"), mask)
    image.putalpha(alpha)
    # Re-draw the body outline around the arches.
    draw = ImageDraw.Draw(image)
    draw.arc((sc(35), sc(112), sc(130), sc(207)), 180, 360, fill=OUTLINE, width=sc(3))
    draw.arc((sc(230), sc(112), sc(325), sc(207)), 180, 360, fill=OUTLINE, width=sc(3))
    # Bumper details (the separate headlight piece is placed by the child).
    line(draw, [(12, 136), (54, 136)], CAR_DARK, 2.0)
    save(image, 360, 160, "car/body.png")

    # Wheel 90x90 (used for both slots)
    image, draw = canvas(90, 90)
    ellipse(draw, (3, 3, 87, 87), TYRE, OUTLINE, 3.0)
    ellipse(draw, (25, 25, 65, 65), HUB, OUTLINE, 2.2)
    ellipse(draw, (36, 36, 54, 54), "#ECEFF1", OUTLINE, 1.6)
    for angle in range(0, 360, 45):
        x = 45 + math.cos(math.radians(angle)) * 14
        y = 45 + math.sin(math.radians(angle)) * 14
        ellipse(draw, (x - 2, y - 2, x + 2, y + 2), METAL_DARK, None, 0)
    save(image, 90, 90, "car/wheel.png")

    # Motor 76x58
    image, draw = canvas(76, 58)
    rect(draw, (4, 8, 72, 54), ENGINE, 8, OUTLINE, 2.6)
    rect(draw, (12, 16, 36, 38), ENGINE_DARK, 4, OUTLINE, 1.6)
    rect(draw, (42, 14, 64, 30), "#B0BEC5", 4, OUTLINE, 1.6)
    line(draw, [(16, 44), (60, 44)], ENGINE_DARK, 1.8)
    save(image, 76, 58, "car/motor.png")

    # Headlight 34x26
    image, draw = canvas(34, 26)
    ellipse(draw, (2, 2, 32, 24), YELLOW, OUTLINE, 2.0)
    ellipse(draw, (9, 7, 20, 16), "#FFF8C9", None, 0)
    save(image, 34, 26, "car/headlight.png")


# ---------------------------------------------------------------------------
# Computer
# ---------------------------------------------------------------------------


def computer_board() -> None:
    width, height = 640, 400
    image, draw = canvas(width, height)
    gradient(image, "#E8F6FA", "#F8FCFD", height)
    draw = ImageDraw.Draw(image)
    # Desk
    rect(draw, (0, 330, 640, 400), DESK, 0, DESK_DARK, 2.0)
    line(draw, [(0, 344), (640, 344)], DESK_DARK, 1.4)
    # Monitor with a tiny code line
    rect(draw, (34, 74, 148, 154), "#37474F", 10, OUTLINE, 2.4)
    rect(draw, (42, 82, 140, 138), "#DDF6FF", 6, OUTLINE, 1.6)
    for index, color in enumerate(("#1769E0", "#F28C00", "#2E8B57", "#8B3FE8")):
        rect(draw, (50, 92 + index * 10, 50 + (index + 2) * 14, 98 + index * 10), color, 2, None, 0)
    rect(draw, (82, 154, 100, 174), "#546E7A", 2, OUTLINE, 1.6)
    # Open PC case outline
    rect(draw, (158, 66, 486, 360), "#DCE9ED", 20, "#AFC8CE", 2.4)
    rect(draw, (174, 82, 470, 344), "#EEF6F8", 12, "#BFD4D9", 1.8)
    # Mainboard area and drive bays
    rect(draw, (180, 100, 380, 330), "#D7E8DC", 10, "#AFC8CE", 1.8)
    rect(draw, (396, 100, 458, 140), "#D7E8DC", 8, "#AFC8CE", 1.6)
    rect(draw, (396, 154, 458, 194), "#D7E8DC", 8, "#AFC8CE", 1.6)
    rect(draw, (396, 208, 458, 248), "#D7E8DC", 8, "#AFC8CE", 1.6)
    rect(draw, (396, 270, 458, 330), "#D7E8DC", 8, "#AFC8CE", 1.6)
    save(image, width, height, "computer/board_computer.png", rounded=24)


def computer_pieces() -> None:
    # Mainboard 200x230
    image, draw = canvas(200, 230)
    rect(draw, (4, 4, 196, 226), PCB, 12, OUTLINE, 3.0)
    # Traces
    for x in range(24, 180, 26):
        line(draw, [(x, 18), (x, 210)], PCB_DARK, 1.2)
    for y in range(30, 210, 30):
        line(draw, [(18, y), (182, y)], PCB_DARK, 1.2)
    # Socket and slots
    rect(draw, (46, 34, 104, 92), "#E8F1E8", 6, OUTLINE, 2.0)
    rect(draw, (126, 30, 150, 130), "#DDE8F6", 5, OUTLINE, 1.8)
    rect(draw, (30, 130, 168, 166), "#DDE8F6", 5, OUTLINE, 1.8)
    for x, y in ((16, 16), (184, 16), (16, 214), (184, 214)):
        ellipse(draw, (x - 5, y - 5, x + 5, y + 5), "#F2C94C", OUTLINE, 1.2)
    save(image, 200, 230, "computer/mainboard.png")

    # CPU 48x48
    image, draw = canvas(48, 48)
    rect(draw, (4, 4, 44, 44), CHIP, 6, OUTLINE, 2.2)
    rect(draw, (12, 12, 36, 36), CHIP_DARK, 3, OUTLINE, 1.4)
    for x in (10, 24, 38):
        line(draw, [(x, 2), (x, 7)], METAL_DARK, 1.4)
        line(draw, [(x, 41), (x, 46)], METAL_DARK, 1.4)
    save(image, 48, 48, "computer/cpu.png")

    # RAM 24x100
    image, draw = canvas(24, 100)
    rect(draw, (3, 3, 21, 86), RAM_BLUE, 3, OUTLINE, 2.0)
    rect(draw, (3, 86, 21, 97), CHIP, 2, OUTLINE, 1.2)
    for y in (18, 34, 50, 66):
        rect(draw, (6, y, 18, y + 6), "#64B5F6", 1, None, 0)
    save(image, 24, 100, "computer/ram.png")

    # Graphics card 140x40
    image, draw = canvas(140, 40)
    rect(draw, (3, 8, 137, 36), GPU, 5, OUTLINE, 2.2)
    for x in (28, 78):
        ellipse(draw, (x - 15, 22 - 15, x + 15, 22 + 15), GPU_DARK, OUTLINE, 1.6)
        ellipse(draw, (x - 4, 18, x + 4, 26), "#90A4AE", None, 0)
    rect(draw, (108, 2, 134, 16), "#B0BEC5", 2, OUTLINE, 1.2)
    rect(draw, (3, 36, 137, 40), CHIP, 0, None, 0)
    save(image, 140, 40, "computer/gpu.png")

    # Storage 100x60
    image, draw = canvas(100, 60)
    rect(draw, (3, 3, 97, 57), METAL, 6, OUTLINE, 2.2)
    rect(draw, (12, 12, 88, 30), "#CFD8DC", 3, OUTLINE, 1.2)
    rect(draw, (12, 36, 58, 46), "#ECEFF1", 2, None, 0)
    ellipse(draw, (78, 38, 88, 48), "#4CAF50", OUTLINE, 1.2)
    save(image, 100, 60, "computer/storage.png")

    # Power supply 100x70
    image, draw = canvas(100, 70)
    rect(draw, (3, 3, 97, 67), METAL_DARK, 8, OUTLINE, 2.4)
    ellipse(draw, (16, 16, 62, 62), "#455A64", OUTLINE, 2.0)
    for angle in range(0, 360, 45):
        x = 39 + math.cos(math.radians(angle)) * 17
        y = 39 + math.sin(math.radians(angle)) * 17
        line(draw, [(39, 39), (x, y)], "#90A4AE", 1.6)
    rect(draw, (70, 18, 90, 50), "#546E7A", 3, OUTLINE, 1.2)
    line(draw, [(70, 54), (92, 54)], YELLOW, 2.0)
    save(image, 100, 70, "computer/power_supply.png")


def main() -> int:
    print("Generating place_parts artwork ...")
    snowman_board()
    snowman_pieces()
    body_board()
    body_pieces()
    organs_board()
    organs_pieces()
    car_board()
    car_pieces()
    computer_board()
    computer_pieces()
    print("Done.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
