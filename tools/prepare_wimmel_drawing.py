#!/usr/bin/env python3
"""Bereitet handgezeichnete Wimmelbilder für Fills Wimmelwelt auf.

Schwarz-Weiß-Fassung (Linienzeichnung):
    python3 tools/prepare_wimmel_drawing.py medien

    Schneidet den Scan auf die Zeichnung zu, macht das Papier weiß und
    schreibt
      - assets/wimmel/source/<szene>_drawn_original.webp (volle Auflösung,
        per .gdignore nicht im Build),
      - assets/wimmel/scenes/<szene>.webp (Laufzeit, 2560 px breit),
      - assets/wimmel/thumbs/<szene>.webp (512×286, Karte in der Wimmelwelt)
    und trägt `image_size` in data/wimmel/scenes/<szene>.json ein.

Ausgemalte Fassung (zum Einfärben beim Finden):
    python3 tools/prepare_wimmel_drawing.py medien --color pfad/zum/scan.webp

    Gleicht die Tonwerte an und richtet den Farbscan an den schwarzen Linien
    der Schwarz-Weiß-Fassung aus (Maßstab, Drehung bis ±0,8°, Verschiebung;
    dauert etwa zwei Minuten), schreibt
      - assets/wimmel/source/<szene>_color_original.webp,
      - assets/wimmel/scenes/<szene>_color.webp (gleiche Größe wie die
        Laufzeitfassung),
      - das Vorschaubild in Farbe
    und setzt `scene_image_color` in der Szenen-JSON. Danach färbt sich das
    Bild im Spiel beim Finden Stück für Stück ein (WimmelCanvas).

Nur Pillow, kein numpy.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageFilter, ImageOps, ImageStat

ROOT = Path(__file__).resolve().parents[1]
RUNTIME_WIDTH = 2560
THUMB_SIZE = (512, 286)

# Szene -> Scan und Zuschnitt (x0, y0, x1, y1) im Scan. Der Zuschnitt lässt
# rechts die Scannerkante und unten eine lose Bleistiftspur weg.
SCENES = {
    "medien": {
        "scan": "assets/scan/scan0039/24_ganzes_bild.webp",
        "crop": (180, 504, 6975, 4575),
    },
    # Vorschule: derselbe Garten wie im Hauptmenü, hier als Linienzeichnung.
    # Ausgemalte Fassung: assets/scan/scan0031/01_motiv.png.
    "zitronengarten": {
        "scan": "assets/scan/scan0029/03_motiv.png",
        "crop": (300, 120, 6987, 4880),
    },
}


def _paper_white(gray: Image.Image, black: int = 55, white: int = 232) -> Image.Image:
    lut = []
    for value in range(256):
        t = min(1.0, max(0.0, (value - black) / float(white - black)))
        lut.append(int(round((t ** 1.15) * 255)))
    return gray.point(lut)


def _runtime(image: Image.Image) -> Image.Image:
    height = round(RUNTIME_WIDTH * image.height / image.width)
    return image.resize((RUNTIME_WIDTH, height), Image.Resampling.LANCZOS)


def _thumb(image: Image.Image) -> Image.Image:
    return ImageOps.fit(image.convert("RGB"), THUMB_SIZE, Image.Resampling.LANCZOS, centering=(0.5, 0.5))


def _scene_json(scene: str) -> Path:
    return ROOT / "data" / "wimmel" / "scenes" / f"{scene}.json"


def _update_json(scene: str, **values) -> None:
    path = _scene_json(scene)
    data = json.loads(path.read_text(encoding="utf-8"))
    data.update(values)
    path.write_text(json.dumps(data, ensure_ascii=False, indent="\t") + "\n", encoding="utf-8")


def _ink_mask(image: Image.Image, limit: int = 95) -> Image.Image:
    """Schwarze Filzstiftlinien: in allen Farbkanälen dunkel.

    Buntstiftfarben (auch dunkles Blau oder Braun) haben fast immer einen
    hellen Kanal; nur die schwarzen Linien bleiben übrig.
    """
    if image.mode == "L":
        return image.point(lambda v: 255 if v < limit else 0)
    red, green, blue = image.convert("RGB").split()
    brightest = ImageChops.lighter(ImageChops.lighter(red, green), blue)
    return brightest.point(lambda v: 255 if v < limit else 0)


def _robust_bbox(mask: Image.Image, factor: int = 4) -> tuple[int, int, int, int] | None:
    """Hüllbox der Linien; einzelne Staubkörner und Scannerkanten fallen weg."""
    small = mask.resize((max(1, mask.width // factor), max(1, mask.height // factor)), Image.Resampling.BOX)
    binary = small.point(lambda v: 255 if v > 20 else 0)
    cols = list(binary.resize((binary.width, 1), Image.Resampling.BOX).getdata())
    rows = list(binary.resize((1, binary.height), Image.Resampling.BOX).getdata())
    # mindestens zwei Linienpixel pro Spalte/Zeile
    xs = [index for index, value in enumerate(cols) if value * binary.height / 255.0 >= 2]
    ys = [index for index, value in enumerate(rows) if value * binary.width / 255.0 >= 2]
    if not xs or not ys:
        return None

    def trim(indices: list[int]) -> list[int]:
        # Abgesetzte, schmale Gruppen (Staub, Scannerkante) ignorieren.
        groups: list[list[int]] = [[indices[0]]]
        for value in indices[1:]:
            if value - groups[-1][-1] > 6:
                groups.append([value])
            else:
                groups[-1].append(value)
        main = max(len(group) for group in groups)
        keep = [value for group in groups if len(group) >= main * 0.02 for value in group]
        return keep

    xs, ys = trim(xs), trim(ys)
    return (xs[0] * factor, ys[0] * factor, (xs[-1] + 1) * factor, (ys[-1] + 1) * factor)


def _shift(image: Image.Image, dx: float, dy: float, fill) -> Image.Image:
    return image.transform(image.size, Image.Transform.AFFINE, (1, 0, -dx, 0, 1, -dy), Image.Resampling.BICUBIC, fillcolor=fill)


def _score(reference: Image.Image, moving: Image.Image, dx: int, dy: int) -> float:
    shifted = ImageChops.offset(moving, dx, dy)
    return ImageStat.Stat(ImageChops.difference(reference, shifted)).mean[0]


def _best_shift(reference: Image.Image, moving: Image.Image, radius: int) -> tuple[int, int, float]:
    best = (0, 0, _score(reference, moving, 0, 0))
    for dy in range(-radius, radius + 1):
        for dx in range(-radius, radius + 1):
            value = _score(reference, moving, dx, dy)
            if value < best[2]:
                best = (dx, dy, value)
    return best


def _lines(mask: Image.Image, factor: int, blur: float = 1.2) -> Image.Image:
    small = mask.resize((max(1, mask.width // factor), max(1, mask.height // factor)), Image.Resampling.BOX)
    return small.filter(ImageFilter.GaussianBlur(blur))


def prepare_color(scene: str, color_scan: Path) -> None:
    source_dir = ROOT / "assets" / "wimmel" / "source"
    bw_path = source_dir / f"{scene}_drawn_original.webp"
    if not bw_path.exists():
        sys.exit(f"Erst die Schwarz-Weiß-Fassung erzeugen: {bw_path} fehlt.")
    bw = Image.open(bw_path).convert("L")
    # Gleiche Tonwertkorrektur wie die Schwarz-Weiß-Fassung (je Kanal):
    # Papier wird weiß, Linien gleich dunkel – dann passen auch die Masken.
    color = Image.merge("RGB", [_paper_white(band) for band in Image.open(color_scan).convert("RGB").split()])
    white = (255, 255, 255)

    bw_ink = _ink_mask(bw)
    bw_box = _robust_bbox(bw_ink)
    if bw_box is None:
        sys.exit("Keine Linien in der Schwarz-Weiß-Fassung gefunden.")

    def place(source: Image.Image, scale_fix: float = 1.0) -> tuple[Image.Image, float]:
        """Maßstab aus der Breite der Linien (links Dach, rechts Baum),
        Lage aus der linken oberen Ecke."""
        color_box = _robust_bbox(_ink_mask(source))
        if color_box is None:
            sys.exit("Keine Linien im Farbscan gefunden.")
        scale = (bw_box[2] - bw_box[0]) / float(color_box[2] - color_box[0]) * scale_fix
        left = color_box[0] - bw_box[0] / scale
        top = color_box[1] - bw_box[1] / scale
        box = (left, top, left + bw.width / scale, top + bw.height / scale)
        return source.transform(bw.size, Image.Transform.EXTENT, box, Image.Resampling.BICUBIC, fillcolor=white), scale

    # 1) Drehung (±0,8°) auf 1/8 suchen und den Farbscan entdrehen.
    aligned, _ = place(color)
    ref8 = _lines(bw_ink, 8)
    mov_mask = _ink_mask(aligned)
    best = (0.0, float("inf"))
    for step in range(-4, 5):
        angle = step * 0.2
        rotated = _lines(mov_mask.rotate(angle, resample=Image.Resampling.BILINEAR, fillcolor=0), 8)
        value = _best_shift(ref8, rotated, 10)[2]
        if value < best[1]:
            best = (angle, value)
    angle = best[0]
    # Den Scan selbst entdrehen und danach Maßstab und Lage neu bestimmen
    # (eine Drehung verfälscht sonst die Breite der Linien-Hüllbox).
    upright = color.rotate(angle, resample=Image.Resampling.BICUBIC, fillcolor=white) if angle else color

    # 2) Maßstab fein (±0,5 %) und Verschiebung (±64 px) auf 1/4.
    ref4 = _lines(bw_ink, 4)
    best_fit = (1.0, 0, 0, float("inf"))
    for step in range(-5, 6):
        fix = 1.0 + step * 0.001
        candidate, _ = place(upright, fix)
        dx, dy, value = _best_shift(ref4, _lines(_ink_mask(candidate), 4), 16)
        if value < best_fit[3]:
            best_fit = (fix, dx, dy, value)
    fix, dx4, dy4, _ = best_fit
    aligned, scale = place(upright, fix)
    aligned = _shift(aligned, dx4 * 4, dy4 * 4, white)

    # 3) Feinschliff der Verschiebung auf 1/2 und voller Auflösung.
    ref2 = _lines(bw_ink, 2, 1.5)
    dx2, dy2, _ = _best_shift(ref2, _lines(_ink_mask(aligned), 2, 1.5), 3)
    aligned = _shift(aligned, dx2 * 2, dy2 * 2, white)
    ref1 = bw_ink.filter(ImageFilter.GaussianBlur(2))
    dx1, dy1, _ = _best_shift(ref1, _ink_mask(aligned).filter(ImageFilter.GaussianBlur(2)), 2)
    aligned = _shift(aligned, dx1, dy1, white)

    # Güte: Anteil der schwarzen Linien, die im Farbbild ebenfalls schwarz sind.
    ref_lines = bw_ink.filter(ImageFilter.MaxFilter(5))
    color_lines = _ink_mask(aligned)
    overlap = ImageStat.Stat(ImageChops.multiply(ref_lines, color_lines)).sum[0]
    total = max(1.0, ImageStat.Stat(color_lines).sum[0])
    match = overlap / total
    print(
        f"{scene}: Maßstab {scale:.4f}, Drehung {angle:+.1f}°, "
        f"Feinverschiebung ({dx4 * 4 + dx2 * 2 + dx1}, {dy4 * 4 + dy2 * 2 + dy1}) px, "
        f"Linien deckungsgleich: {match * 100:.0f} %"
    )
    if match < 0.8:
        print("WARNUNG: Die Linien passen nicht gut übereinander – Scan prüfen (stark gedreht oder verzerrt?).")

    # Qualität 72 hält das ausgemalte Original unter der 5-MB-Grenze des Repos.
    aligned.save(source_dir / f"{scene}_color_original.webp", quality=72, method=6)
    runtime_path = ROOT / "assets" / "wimmel" / "scenes" / f"{scene}.webp"
    runtime_size = Image.open(runtime_path).size
    runtime = aligned.resize(runtime_size, Image.Resampling.LANCZOS)
    runtime.save(ROOT / "assets" / "wimmel" / "scenes" / f"{scene}_color.webp", quality=88, method=6)
    _thumb(runtime).save(ROOT / "assets" / "wimmel" / "thumbs" / f"{scene}.webp", quality=88, method=6)
    _update_json(scene, scene_image_color=f"res://assets/wimmel/scenes/{scene}_color.webp")
    print(f"{scene}: Farbfassung {runtime.size} eingetragen (scene_image_color).")


def prepare_bw(scene: str) -> None:
    config = SCENES[scene]
    scan = Image.open(ROOT / config["scan"]).convert("L")
    drawing = _paper_white(scan.crop(config["crop"]))
    source_dir = ROOT / "assets" / "wimmel" / "source"
    source_dir.mkdir(parents=True, exist_ok=True)
    (source_dir / ".gdignore").touch()
    drawing.save(source_dir / f"{scene}_drawn_original.webp", quality=90, method=6)
    runtime = _runtime(drawing).convert("RGB")
    runtime.save(ROOT / "assets" / "wimmel" / "scenes" / f"{scene}.webp", quality=88, method=6)
    _thumb(runtime).save(ROOT / "assets" / "wimmel" / "thumbs" / f"{scene}.webp", quality=88, method=6)
    _update_json(scene, image_size=[runtime.width, runtime.height])
    print(f"{scene}: Schwarz-Weiß {drawing.size} -> Laufzeit {runtime.size}")



def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("scene", choices=sorted(SCENES))
    parser.add_argument("--color", type=Path, help="ausgemalter Scan derselben Zeichnung")
    args = parser.parse_args()
    if args.color:
        prepare_color(args.scene, args.color)
    else:
        prepare_bw(args.scene)


if __name__ == "__main__":
    main()
