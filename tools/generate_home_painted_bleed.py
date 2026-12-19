#!/usr/bin/env python3
"""Erzeugt den Hauptmenü-Hintergrund mit *gemaltem* Rand statt Spiegel-Unschärfe.

Der 16:9-Sicherheitsbereich (2560×1440) bleibt das unveränderte, gebackene
Hauptmenü (`home_bg_garden_mainmenu_baked.webp`). Für den Rand (bis 3456×1944,
also 16:10, 4:3 und 20:9) wird die mit Recraft weitergemalte Fassung
`assets/ui/home/source/mainmenu_outpaint_recraft.webp` verwendet:

1. Recraft `image_edit` (`nano_banana_2p1`) hat die Bühne auf weißem Rand
   (1728×972, Bühne 1280×720 mittig) nach außen weitergemalt (1376×768).
2. Recraft `crisp_upscale` → 4096×2286.
3. Dieses Skript richtet die weitergemalte Fassung exakt auf die Bühne aus
   (`OUTPAINT_STAGE_BOX`, per Bildvergleich ermittelt) und legt die
   Original-Bühne in die Mitte. Die Farben des Randes werden an das Original
   angeglichen; nur die äußersten `BAND_X`/`BAND_Y` Pixel der Bühne blenden weich in
   den gemalten Rand über (keine Spiegelung, keine Doppelungen).

Aufruf:
    python3 tools/generate_home_painted_bleed.py
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps, ImageStat

ROOT = Path(__file__).resolve().parents[1]
HOME = ROOT / "assets" / "ui" / "home"
STAGE = HOME / "home_bg_garden_mainmenu_baked.webp"
OUTPAINT = HOME / "source" / "mainmenu_outpaint_recraft.webp"
TARGET = HOME / "home_bg_garden_mainmenu_bleed.webp"

SAFE_SIZE = (2560, 1440)
CANVAS_SIZE = (3456, 1944)
MARGIN_X = (CANVAS_SIZE[0] - SAFE_SIZE[0]) // 2
MARGIN_Y = (CANVAS_SIZE[1] - SAFE_SIZE[1]) // 2
# Lage der Bühne im Recraft-Rohbild (1376×768): x, y, Breite, Höhe.
OUTPAINT_RAW_SIZE = (1376, 768)
OUTPAINT_STAGE_BOX = (178.0, 98.0, 1020.0, 572.0)
BAND_X = 120
BAND_Y = 48
# Stellen, an denen Bühne und gemalter Rand inhaltlich nicht zusammenpassen
# (z. B. der Laubzweig oben rechts): dort blendet die Bühne großzügiger aus.
# Rechtecke in Bühnenkoordinaten (2560×1440) + Weichzeichner-Radius.
SOFT_ZONES = (
    ((2230, -60, 2640, 250), 85),
    ((-80, -60, 150, 330), 70),
)
EDGE_PAD = 24


def _aligned_extension() -> Image.Image:
    painted = Image.open(OUTPAINT).convert("RGB")
    scale_x = painted.width / OUTPAINT_RAW_SIZE[0]
    scale_y = painted.height / OUTPAINT_RAW_SIZE[1]
    box_x, box_y, box_w, box_h = OUTPAINT_STAGE_BOX
    # Pixel pro Bühnenpixel im hochskalierten Rohbild.
    px_per_safe_x = (box_w * scale_x) / SAFE_SIZE[0]
    px_per_safe_y = (box_h * scale_y) / SAFE_SIZE[1]
    # Ein paar Pixel Randwiederholung, falls der Ausschnitt minimal übersteht.
    padded = ImageOps.expand(painted, border=EDGE_PAD)
    padded.paste(painted.resize((painted.width + 2 * EDGE_PAD, painted.height + 2 * EDGE_PAD)), (0, 0))
    padded.paste(painted, (EDGE_PAD, EDGE_PAD))
    left = box_x * scale_x - MARGIN_X * px_per_safe_x + EDGE_PAD
    top = box_y * scale_y - MARGIN_Y * px_per_safe_y + EDGE_PAD
    right = left + CANVAS_SIZE[0] * px_per_safe_x
    bottom = top + CANVAS_SIZE[1] * px_per_safe_y
    crop = padded.crop((round(left), round(top), round(right), round(bottom)))
    extension = crop.resize(CANVAS_SIZE, Image.Resampling.LANCZOS)
    # Minimal weich, damit Upscale-Kanten nicht flimmern.
    extension = extension.filter(ImageFilter.GaussianBlur(0.6))
    return extension


def _smooth(t: float) -> float:
    t = max(0.0, min(1.0, t))
    return t * t * (3.0 - 2.0 * t)


def _axis_ramp(length: int, margin: int, inner: int, band: int) -> list[int]:
    values = []
    for pos in range(length):
        inset = min(pos - margin, margin + inner - 1 - pos)
        values.append(0 if inset < 0 else int(round(255.0 * _smooth(inset / float(band)))))
    return values


def _inner_ramp() -> Image.Image:
    """0 an der Bühnenkante, nach innen auf 255 (links/rechts breiter)."""
    horizontal = Image.new("L", (CANVAS_SIZE[0], 1))
    horizontal.putdata(_axis_ramp(CANVAS_SIZE[0], MARGIN_X, SAFE_SIZE[0], BAND_X))
    vertical = Image.new("L", (1, CANVAS_SIZE[1]))
    vertical.putdata(_axis_ramp(CANVAS_SIZE[1], MARGIN_Y, SAFE_SIZE[1], BAND_Y))
    return ImageChops.darker(horizontal.resize(CANVAS_SIZE), vertical.resize(CANVAS_SIZE))


def _match_colors(extension: Image.Image, stage: Image.Image) -> Image.Image:
    """Gleicht Mittelwert/Streuung je Kanal an die Original-Bühne an."""
    region = extension.crop((MARGIN_X, MARGIN_Y, MARGIN_X + SAFE_SIZE[0], MARGIN_Y + SAFE_SIZE[1]))
    src_stats = ImageStat.Stat(region)
    ref_stats = ImageStat.Stat(stage)
    channels = []
    for index, band in enumerate(extension.split()):
        gain = ref_stats.stddev[index] / max(1.0, src_stats.stddev[index])
        offset = ref_stats.mean[index] - src_stats.mean[index] * gain
        channels.append(band.point(lambda value, g=gain, o=offset: max(0, min(255, int(value * g + o)))))
    return Image.merge("RGB", channels)


def main() -> None:
    for path in (STAGE, OUTPAINT):
        if not path.exists():
            raise SystemExit(f"Quelle fehlt: {path.relative_to(ROOT)}")
    stage = Image.open(STAGE).convert("RGB").resize(SAFE_SIZE, Image.Resampling.LANCZOS)
    extension = _match_colors(_aligned_extension(), stage)
    stage_canvas = extension.copy()
    stage_canvas.paste(stage, (MARGIN_X, MARGIN_Y))
    mask = _inner_ramp()
    for (x0, y0, x1, y1), radius in SOFT_ZONES:
        zone = Image.new("L", CANVAS_SIZE, 0)
        ImageDraw.Draw(zone).rectangle((MARGIN_X + x0, MARGIN_Y + y0, MARGIN_X + x1, MARGIN_Y + y1), fill=255)
        zone = zone.filter(ImageFilter.GaussianBlur(radius))
        mask = ImageChops.multiply(mask, ImageChops.invert(zone))
    out = Image.composite(stage_canvas, extension, mask)
    out.save(TARGET, format="WEBP", quality=92, method=6)
    print(f"  {TARGET.relative_to(ROOT)} ({out.width}×{out.height})")


if __name__ == "__main__":
    main()
