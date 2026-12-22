#!/usr/bin/env python3
"""Backt die frühere Home-Bühne (Altbestand) mit den sieben leeren Schildern.

Die Szene besteht aus einem einzigen Bild:
- saubere Aquarell-Bühne `home_bg_garden.webp` (archiviert)
- Limonadenstand und Fill (aktive Quellen)
- sechs leere Fächer-Schilder (Deutsch, Englisch, Mathe, Code,
  Sachunterricht als umgefallener Baumstamm, Medien)
- ein leeres Weiter-Schild unten mittig
- Vordergrund-Zitronen/-Blumen und Schatten

Das Ergebnis wird nur noch im Alt-Archiv unter
`assets/alt/ui/home/home_bg_garden_baked.webp` abgelegt; die aktive
Home-Bühne wird mit `tools/generate_home_mainmenu_stage.py` und
`tools/generate_home_painted_bleed.py` erzeugt.

Text, Icons, Fortschritt und Klickflächen liegen NICHT im Bild; sie werden in
`HomeSignOverlay`/`HomeView` in Godot darübergelegt.

Aufruf:
    python3 tools/generate_home_baked_stage.py
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
HOME = ROOT / "assets" / "ui" / "home"
ALT = ROOT / "assets" / "alt" / "ui" / "home"
WORLD = ALT / "world"
CANDIDATES = ALT / "candidates"


def load(path: Path) -> Image.Image:
    return Image.open(path).convert("RGBA")


def scale_to(image: Image.Image, size: tuple[float, float]) -> Image.Image:
    return image.resize(
        (int(round(size[0])), int(round(size[1]))),
        Image.Resampling.LANCZOS,
    )


def alpha_mul(image: Image.Image, factor: float) -> Image.Image:
    if factor >= 1.0:
        return image
    alpha = image.getchannel("A").point(lambda value: int(value * factor))
    result = image.copy()
    result.putalpha(alpha)
    return result


def paste_scaled(
    canvas: Image.Image,
    path: Path,
    rect: tuple[float, float, float, float],
    *,
    flip: bool = False,
    tint: tuple[float, float, float] | None = None,
) -> None:
    x, y, width, height = rect
    image = load(path)
    if flip:
        image = image.transpose(Image.FLIP_LEFT_RIGHT)
    if tint is not None:
        tint_layer = Image.new(
            "RGBA",
            image.size,
            (int(255 * tint[0]), int(255 * tint[1]), int(255 * tint[2]), 255),
        )
        image = ImageChops.multiply(image, tint_layer)
    image = scale_to(image, (width * 2, height * 2))
    canvas.alpha_composite(image, (int(x * 2), int(y * 2)))


def paste_shadow(
    canvas: Image.Image,
    path: Path,
    rect: tuple[float, float, float, float],
    offset: tuple[float, float],
    alpha: float,
    *,
    flip: bool = False,
) -> None:
    x, y, width, height = rect
    image = load(path)
    if flip:
        image = image.transpose(Image.FLIP_LEFT_RIGHT)
    image = alpha_mul(scale_to(image, (width * 2, height * 2)), alpha)
    canvas.alpha_composite(image, (int((x + offset[0]) * 2), int((y + offset[1]) * 2)))


def paste_cutout_shadow(
    canvas: Image.Image,
    path: Path,
    rect: tuple[float, float, float, float],
    offset: tuple[float, float],
    alpha: float,
) -> None:
    x, y, width, height = rect
    image = load(path)
    mask = image.getchannel("A").filter(ImageFilter.GaussianBlur(10))
    shadow = Image.new("RGBA", image.size, (34, 22, 14, 0))
    shadow.putalpha(mask.point(lambda value: int(value * alpha)))
    shadow = scale_to(shadow, (width * 2, height * 2))
    canvas.alpha_composite(shadow, (int((x + offset[0]) * 2), int((y + offset[1]) * 2)))


def main() -> None:
    base = Image.open(ALT / "home_bg_garden.webp").convert("RGBA")
    base = base.resize((2560, 1440), Image.Resampling.LANCZOS)

    # Stand
    paste_scaled(base, HOME / "limonadenstand.png", (400, 160, 480, 480))

    # Fill shadow
    shadow = Image.new("RGBA", (352, 48), (0, 0, 0, 0))
    draw = ImageDraw.Draw(shadow)
    draw.ellipse((0, 8, 352, 40), fill=(25, 18, 10, 70))
    shadow = shadow.filter(ImageFilter.GaussianBlur(7))
    base.alpha_composite(shadow, (1504, 1096))

    # Fill
    paste_scaled(base, HOME / "fill_standard_drawn.png", (740, 350, 200, 220))

    # Schildschatten
    paste_shadow(base, WORLD / "shadow_deutsch.png", (220, 92, 220, 165), (3, 5), 0.42)
    paste_shadow(base, WORLD / "shadow_englisch.png", (1015, 150, 230, 150), (4, 6), 0.50, flip=True)
    paste_shadow(base, WORLD / "shadow_code_wall.png", (1040, 318, 210, 124), (4, 5), 0.45)
    paste_shadow(base, WORLD / "shadow_medien.png", (1028, 472, 209, 237), (3, 5), 0.38)

    # Mathe-Pfosten-Schatten
    math_shadow = scale_to(load(WORLD / "shadow_soft.png"), (86 * 2, 26 * 2))
    math_shadow = alpha_mul(math_shadow, 0.75)
    base.alpha_composite(math_shadow, (52 * 2, 676 * 2))

    # Schild-Props
    paste_scaled(base, WORLD / "button_deutsch.png", (220, 92, 220, 165))
    paste_scaled(base, WORLD / "button_englisch.png", (1015, 150, 230, 150), flip=True)
    paste_scaled(base, WORLD / "button_mathe_long.png", (0, 290, 190, 406))
    paste_scaled(base, WORLD / "button_code_wall.png", (1040, 318, 210, 124))

    paste_cutout_shadow(
        base,
        CANDIDATES / "sach_fallen_log_sign_blank.png",
        (130, 520, 340, 153),
        (4, 8),
        0.38,
    )
    paste_scaled(base, CANDIDATES / "sach_fallen_log_sign_blank.png", (130, 520, 340, 153))
    paste_scaled(
        base,
        WORLD / "button_medien.png",
        (1028, 472, 209, 237),
        tint=(0.93, 0.90, 0.85),
    )
    paste_scaled(base, HOME / "world" / "cta_weiter.png", (410, 480, 460, 240))

    # Nagel am Deutsch-Seil
    nail = scale_to(load(WORLD / "nail_iron.png"), (24 * 2, 24 * 2))
    base.alpha_composite(nail, ((220 + 98) * 2, (92 + 0) * 2))

    # Vordergrund
    paste_scaled(base, WORLD / "foreground_lemons_left.png", (40, 540, 105, 110))
    paste_scaled(base, WORLD / "foreground_flowers_right.png", (1000, 620, 260, 100))
    paste_scaled(base, WORLD / "foreground_flowers_left.png", (980, 545, 70, 100))
    paste_scaled(base, WORLD / "foreground_flowers_right_side.png", (1200, 540, 80, 110))

    ALT.mkdir(parents=True, exist_ok=True)
    out = ALT / "home_bg_garden_baked.webp"
    base.convert("RGB").save(out, "WEBP", quality=92, method=6)
    print(f"generate_home_baked_stage: {out.relative_to(ROOT)} ({base.width}×{base.height})")


if __name__ == "__main__":
    main()
