#!/usr/bin/env python3
"""Erzeugt die Bilder für die itch.io-Seite im Heft-Look.

Ergebnis unter store/itch/:
- background.png   Karopapier-Kachel für den Seitenhintergrund
- banner.png       Kopfbanner (960 px breit, transparent)
- embed-bg.png     Bild hinter „Run game“ (1280×720)
- faecher.png      Sechs Fächer-Karteikarten für die Beschreibung
- eltern.png       Stickerbuch und Lernbericht als Fotos
- wimmel.gif, code.gif, minigames.gif
                   kurze Ausschnitte aus store/video/fill-promo-1080p.mp4
                   (nur, wenn das Video und ffmpeg vorhanden sind)

Verwendet werden nur Handzeichnungen aus assets/, echte App-Aufnahmen aus
store/screenshots/ bzw. dem Vorstellungsvideo und Noto Sans.

Aufruf: python3 tools/generate_itch_page.py   (FFMPEG=/pfad/zu/ffmpeg optional)
"""
from __future__ import annotations

import importlib.util
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "store/itch"
VIDEO = ROOT / "store/video/fill-promo-1080p.mp4"

_spec = importlib.util.spec_from_file_location("store_graphics", ROOT / "tools/generate_store_graphics.py")
sg = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(sg)  # type: ignore[union-attr]
SS = sg.SS

FILL_WAVE = ROOT / "assets/mascot/hd/fill_wave.png"
FILL_POINT = ROOT / "assets/mascot/hd/fill_point.png"
GARDEN_COLOR = ROOT / "assets/wimmel/scenes/zitronengarten_color.webp"
MEDIEN = ROOT / "assets/wimmel/scenes/medien.webp"
ICONS = ROOT / "assets/ui/home/icons/animated"
SHOTS = ROOT / "store/screenshots"

# Klebeband-Farben der Fächer-Karteikarten wie im Hauptmenü.
SUBJECTS = [
    ("Deutsch", "deutsch.png", (240, 168, 80, 190)),
    ("Mathe", "mathe.png", (232, 122, 104, 190)),
    ("Englisch", "englisch.png", (111, 190, 226, 190)),
    ("Sachkunde", "sach.png", (124, 192, 118, 190)),
    ("Medien", "medien.png", (186, 140, 222, 190)),
    ("Code", "code_small.png", (96, 196, 190, 190)),
]


def trimmed(path: Path) -> Image.Image:
    img = Image.open(path).convert("RGBA")
    box = img.getchannel("A").getbbox()
    return img.crop(box) if box else img


def fit(img: Image.Image, w: int, h: int) -> Image.Image:
    scale = min(w / img.width, h / img.height)
    return img.resize((max(1, round(img.width * scale)), max(1, round(img.height * scale))), Image.LANCZOS)


def with_shadow(canvas: Image.Image, layer: Image.Image, xy: tuple[int, int], strength: float = 0.28) -> None:
    from PIL import ImageFilter

    sh = Image.new("RGBA", layer.size, (40, 28, 12, 0))
    sh.putalpha(layer.getchannel("A").point(lambda v: int(v * strength)).filter(ImageFilter.GaussianBlur(7 * SS)))
    canvas.alpha_composite(sh, (xy[0] + 5 * SS, xy[1] + 8 * SS))
    canvas.alpha_composite(layer, xy)


def photo_card(img: Image.Image, inner_w: int, caption: str | None = None) -> Image.Image:
    """Foto mit weißem Rand (Polaroid) und optionaler Beschriftung."""
    frame = 10 * SS
    bottom = (34 if caption else 12) * SS
    iw = inner_w * SS
    ih = round(img.height * iw / img.width)
    photo = img.convert("RGBA").resize((iw, ih), Image.LANCZOS)
    card = Image.new("RGBA", (iw + 2 * frame, ih + frame + bottom), (255, 255, 255, 255))
    card.alpha_composite(photo, (frame, frame))
    d = ImageDraw.Draw(card)
    d.rectangle((frame, frame, frame + iw - 1, frame + ih - 1), outline=(150, 140, 125), width=SS)
    d.rectangle((0, 0, card.width - 1, card.height - 1), outline=(170, 160, 140), width=2 * SS)
    if caption:
        d.text((card.width // 2, ih + frame + bottom // 2), caption, font=sg.font(15, True), fill=sg.PRINT, anchor="mm")
    return card


def taped(card: Image.Image, color, angle: float) -> Image.Image:
    pad = 30 * SS
    layer = Image.new("RGBA", (card.width + 2 * pad, card.height + 2 * pad), (0, 0, 0, 0))
    layer.alpha_composite(card, (pad, pad))
    t = sg.tape((96, 24), color).rotate(-3, expand=True, resample=Image.BICUBIC)
    layer.alpha_composite(t, (pad + card.width // 2 - t.width // 2, pad - t.height // 2))
    return layer.rotate(angle, resample=Image.BICUBIC, expand=True)


def paste_center(canvas: Image.Image, layer: Image.Image, center: tuple[float, float], shadow: bool = True) -> None:
    x = round(center[0] * SS - layer.width / 2)
    y = round(center[1] * SS - layer.height / 2)
    if shadow:
        with_shadow(canvas, layer, (x, y))
    else:
        canvas.alpha_composite(layer, (x, y))


def mascot(path: Path, height: int, angle: float = 0.0) -> Image.Image:
    img = trimmed(path)
    h = height * SS
    img = img.resize((round(img.width * h / img.height), h), Image.LANCZOS)
    return img.rotate(angle, resample=Image.BICUBIC, expand=True) if angle else img


def save(canvas: Image.Image, size: tuple[int, int], name: str, rgb: bool = True) -> None:
    img = canvas.resize(size, Image.LANCZOS)
    (img.convert("RGB") if rgb else img).save(OUT / name, optimize=True)
    print(f"store/itch/{name}")


def background() -> None:
    # Vier Karos à 22 px: nahtlos kachelbar.
    tile = Image.new("RGB", (88, 88), sg.PAPER)
    d = ImageDraw.Draw(tile)
    for i in range(0, 88, 22):
        d.line([(i, 0), (i, 87)], fill=sg.GRID)
        d.line([(0, i), (87, i)], fill=sg.GRID)
    tile.save(OUT / "background.png", optimize=True)
    print("store/itch/background.png")


def banner() -> None:
    size = (960, 300)
    canvas = Image.new("RGBA", (size[0] * SS, size[1] * SS), (0, 0, 0, 0))
    # Zettel aus dem Heft als Untergrund für den Titel.
    note = sg.grid_paper((624, 236), margin_x=28)
    nd = ImageDraw.Draw(note)
    nd.rectangle((0, 0, note.width - 1, note.height - 1), outline=(200, 190, 170), width=2 * SS)
    sg.highlight(nd, (52, 34, 208, 122), (255, 217, 74, 215))
    sg.text(nd, (60, 14), "Fill", sg.font(98, True), sg.INK)
    sg.text(nd, (228, 44), "Lernabenteuer", sg.font(40, True), sg.INK)
    sg.text(nd, (230, 94), "für Vorschule bis Klasse 4", sg.font(22), sg.PRINT)
    sg.text(nd, (54, 148), "Suchen, finden –", sg.font(28, True), sg.INK)
    sg.text(nd, (290, 148), "und alles wird bunt!", sg.font(28, True), sg.STAMP_RED)
    sg.text(nd, (56, 196), "Mathe · Deutsch · Englisch · Sach · Medien · Code", sg.font(19), sg.PRINT)
    note_l = taped(note, sg.TAPE_BLUE, 1.2)
    paste_center(canvas, note_l, (352, 150))

    # Foto vom bunten Zitronengarten, schräg angeklebt.
    garden = Image.open(GARDEN_COLOR).convert("RGB")
    garden = garden.crop((0, round(garden.height * 0.06), garden.width, round(garden.height * 0.86)))
    photo = taped(photo_card(garden, 178, "Fills Garten"), sg.TAPE_GREEN, -5.0)
    paste_center(canvas, photo, (748, 128))

    fill = mascot(FILL_WAVE, 176, angle=-4.0)
    with_shadow(canvas, fill, (round(886 * SS - fill.width / 2), round(298 * SS - fill.height)))
    sg.stamp(canvas, (580, 266), "werbefrei · offline", 17, -3.0)
    save(canvas, size, "banner.png", rgb=False)


def embed_bg() -> None:
    size = (1280, 720)
    canvas = sg.grid_paper(size, margin_x=64)
    garden = Image.open(GARDEN_COLOR).convert("RGB")
    left = taped(photo_card(garden, 330, "Im Zitronengarten"), sg.TAPE_GREEN, 5.0)
    paste_center(canvas, left, (250, 470))
    medien = Image.open(MEDIEN).convert("RGB")
    right = taped(photo_card(medien, 250, "Medienwerkstatt"), sg.TAPE_BLUE, -4.0)
    paste_center(canvas, right, (1080, 300))

    d = ImageDraw.Draw(canvas)
    title_font = sg.font(40, True)
    l, t, r, b = d.textbbox((640 * SS, 150 * SS), "Direkt im Browser spielen", font=title_font, anchor="mm")
    sg.highlight(d, (l // SS - 14, t // SS - 8, r // SS + 14, b // SS + 10), (255, 217, 74, 200))
    sg.text(d, (640, 150), "Direkt im Browser spielen", title_font, sg.INK, anchor="mm")
    sg.text(d, (640, 212), "Ton an – Fill liest vor!", sg.font(24), sg.PRINT, anchor="mm")
    sg.text(d, (640, 470), "Tipp: Vollbild-Knopf unten rechts", sg.font(20), sg.PRINT, anchor="mm")
    fill = mascot(FILL_POINT, 250, angle=3.0)
    with_shadow(canvas, fill, (round(1090 * SS - fill.width / 2), round(712 * SS - fill.height)))
    sg.stamp(canvas, (640, 560), "werbefrei · offline · ohne Tracking", 20, -2.0)
    save(canvas, size, "embed-bg.png")


def faecher() -> None:
    size = (640, 330)
    canvas = Image.new("RGBA", (size[0] * SS, size[1] * SS), (0, 0, 0, 0))
    cw, ch = 176, 132
    for i, (label, icon, color) in enumerate(SUBJECTS):
        card = Image.new("RGBA", (cw * SS, ch * SS), (255, 253, 246, 255))
        d = ImageDraw.Draw(card)
        for y in range(34, ch, 14):
            d.line([(8 * SS, y * SS), ((cw - 8) * SS, y * SS)], fill=(205, 222, 232), width=SS)
        d.line([(8 * SS, 24 * SS), ((cw - 8) * SS, 24 * SS)], fill=(236, 160, 160), width=SS)
        d.rectangle((0, 0, card.width - 1, card.height - 1), outline=(190, 180, 160), width=2 * SS)
        art = fit(trimmed(ICONS / icon), 86 * SS, 68 * SS)
        card.alpha_composite(art, ((card.width - art.width) // 2, 14 * SS + (68 * SS - art.height) // 2))
        d.text((card.width // 2, 108 * SS), label, font=sg.font(21, True), fill=sg.INK, anchor="mm")
        layer = taped(card, color, (-2.5, 1.5, -1.0, 2.0, -1.5, 2.5)[i])
        col, row = i % 3, i // 3
        paste_center(canvas, layer, (110 + col * 210, 86 + row * 160))
    save(canvas, size, "faecher.png", rgb=False)


def eltern() -> None:
    size = (640, 300)
    canvas = Image.new("RGBA", (size[0] * SS, size[1] * SS), (0, 0, 0, 0))
    sticker = taped(photo_card(Image.open(SHOTS / "12-sticker-album.png"), 250, "Stickerbuch"), sg.TAPE_GREEN, -3.0)
    report = taped(photo_card(Image.open(SHOTS / "14-lernreport-heatmap.png"), 250, "Lernbericht für Eltern"), sg.TAPE_BLUE, 2.5)
    paste_center(canvas, sticker, (170, 150))
    paste_center(canvas, report, (470, 150))
    save(canvas, size, "eltern.png", rgb=False)


def gifs() -> None:
    ffmpeg = os.environ.get("FFMPEG") or shutil.which("ffmpeg")
    if not ffmpeg or not VIDEO.exists():
        print("GIFs übersprungen (ffmpeg oder store/video/fill-promo-1080p.mp4 fehlt)")
        return
    clips = {"wimmel.gif": (8.2, 8.0), "code.gif": (21.0, 3.1), "minigames.gif": (24.9, 4.6)}
    for name, (start, dur) in clips.items():
        with tempfile.TemporaryDirectory() as tmp:
            pal = Path(tmp) / "pal.png"
            flt = "fps=10,scale=560:-1:flags=lanczos"
            common = [ffmpeg, "-hide_banner", "-loglevel", "error", "-y", "-ss", str(start), "-t", str(dur), "-i", str(VIDEO)]
            subprocess.run(common + ["-vf", f"{flt},palettegen=max_colors=96:stats_mode=diff", str(pal)], check=True)
            subprocess.run(common[:-2] + ["-i", str(VIDEO), "-i", str(pal), "-lavfi",
                                          f"{flt}[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle",
                                          str(OUT / name)], check=True)
        print(f"store/itch/{name} ({(OUT / name).stat().st_size // 1024} KiB)")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    background()
    banner()
    embed_bg()
    faecher()
    eltern()
    gifs()


if __name__ == "__main__":
    main()
