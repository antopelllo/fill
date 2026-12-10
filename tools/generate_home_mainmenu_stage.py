#!/usr/bin/env python3
"""Baut die aktive Hauptmenü-Bühne aus dem ausgewählten Bild.

Basis: `home_bg_garden_mainmenu.webp` – die vom Nutzer ausgewählte
Wasserfarben-Bühne mit sechs leeren Fächer-Schildern (Deutsch, Englisch,
Mathe, Code, Sachunterricht, Medien).

Darauf werden nur die nicht im Bild enthaltenen Menü-Requisiten gelegt:
Limonadenstand, Fill und das leere Weiter-Schild unten mittig, inklusive
weicher Kontaktschatten. Text, Icons, Fortschritt und Klickflächen bleiben
Code (`HomeSignOverlay`/`HomeView`).

Die Positionen/Größen müssen mit `HomeView` übereinstimmen. Aufruf:
    python3 tools/generate_home_mainmenu_stage.py
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
HOME = ROOT / "assets" / "ui" / "home"


def main() -> None:
    base = Image.open(HOME / "home_bg_garden_mainmenu.webp").convert("RGBA")
    width, height = base.size
    scale_x = width / 1280.0
    scale_y = height / 720.0

    def fitted(image: Image.Image, w: float, h: float) -> Image.Image:
        # Seitenverhältnis erhalten: Fill ist quadratisch, die Home-Fläche
        # hochkant; die Requisiten behalten so ihre natürliche Form.
        target = (int(round(w * scale_x)), int(round(h * scale_y)))
        image = image.copy()
        image.thumbnail(target, Image.Resampling.LANCZOS)
        return image

    def paste(path: Path, x: float, y: float, w: float, h: float, shadow: float | None = None) -> None:
        image = fitted(Image.open(path).convert("RGBA"), w, h)
        box_w = int(round(w * scale_x))
        box_h = int(round(h * scale_y))
        pos_x = int(round(x * scale_x)) + (box_w - image.width) // 2
        pos_y = int(round(y * scale_y)) + (box_h - image.height) // 2
        if shadow is not None:
            mask = image.getchannel("A").filter(ImageFilter.GaussianBlur(12))
            shadow_layer = Image.new("RGBA", image.size, (34, 22, 14, 0))
            shadow_layer.putalpha(mask.point(lambda value: int(value * shadow)))
            base.alpha_composite(
                shadow_layer,
                (pos_x, pos_y + int(image.height * 0.92)),
            )
        base.alpha_composite(image, (pos_x, pos_y))

    # Stand-Kontaktschatten
    shadow = Image.new("RGBA", (int(360 * scale_x), int(50 * scale_y)), (0, 0, 0, 0))
    draw = ImageDraw.Draw(shadow)
    draw.ellipse((0, 10, shadow.width, shadow.height - 6), fill=(25, 18, 10, 55))
    shadow = shadow.filter(ImageFilter.GaussianBlur(9))
    base.alpha_composite(shadow, (int(490 * scale_x), int(595 * scale_y)))

    paste(HOME / "limonadenstand.png", 480, 250, 380, 380)
    paste(HOME / "fill_cheer_watercolor.png", 330, 360, 170, 190, shadow=0.22)
    paste(HOME / "world" / "cta_weiter.png", 430, 500, 420, 220, shadow=0.30)

    out = HOME / "home_bg_garden_mainmenu_baked.webp"
    base.convert("RGB").save(out, "WEBP", quality=92, method=6)
    print(f"generate_home_mainmenu_stage: {out.relative_to(ROOT)} ({width}×{height})")


if __name__ == "__main__":
    main()
