#!/usr/bin/env python3
"""Erzeugt die Essen-Pixelart für Fill (96×96, transparenter Hintergrund).

Alle Motive werden deterministisch aus geometrischen Formen und der
gemeinsamen Fill-Palette gezeichnet. Pro Motiv entstehen eine PNG-Datei und
auf Wunsch eine .aseprite-Quelldatei mit passender 12–20-Farben-Palette.

Aufruf:
    python3 tools/generate_essen_assets.py
    python3 tools/generate_essen_assets.py --aseprite
    python3 tools/generate_essen_assets.py --preview /tmp/essen-vorschau.png

Die PNGs landen in assets/ui/pictures/essen/. Mit --aseprite werden die
.aseprite-Quellen daneben neu erzeugt (Aseprite wird automatisch gesucht).
"""
from pathlib import Path
import argparse
import math
import os
import shutil
import subprocess
import tempfile

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "assets" / "ui" / "pictures" / "essen"

from PIL import Image, ImageDraw
import math, os

W = H = 96
C = {
    "outline": "#453836",
    "red": "#D63C3C", "red_dk": "#A42828", "red_dp": "#802020", "red_lt": "#F5786E",
    "green": "#5CB85C", "green_dk": "#3E8C42", "green_dp": "#2C6E32", "green_lt": "#96DC78",
    "orange": "#F0A04B", "orange_dk": "#D97E35", "orange_dp": "#B46024", "orange_lt": "#FFC482",
    "yellow": "#F8D567", "yellow_dk": "#DEAE3A", "yellow_lt": "#FFECA0",
    "purple": "#9670B0", "purple_dk": "#765291", "purple_dp": "#583A70", "purple_lt": "#C4A0DC",
    "brown": "#8C5A3A", "brown_dk": "#6A422A",
    "cream": "#FFF8E6", "pink": "#FFA596", "slate": "#E2E8DC", "ink": "#302C30",
    "blue": "#5C86C8", "blue_dk": "#3E5E96", "blue_dp": "#2C446E", "blue_lt": "#96B4E6",
    "pine": "#E2A83E", "pine_dk": "#B57A28", "pine_dp": "#7E5218", "pine_lt": "#FFD36A",
    "pale": "#A9D08E", "pale_dk": "#7FAF66", "pale_lt": "#C8E8AE",
    "beet": "#C03060", "beet_dk": "#92204A", "beet_dp": "#6E1436", "beet_lt": "#E86A90",
}

def rgb(h):
    return (int(h[1:3], 16), int(h[3:5], 16), int(h[5:7], 16))

def ellipse(cx, cy, rx, ry):
    out = set()
    for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
        for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
            if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1.0:
                out.add((x, y))
    return out

def rrect(cx, cy, rx, ry, r):
    out = set()
    for y in range(int(cy - ry), int(cy + ry) + 1):
        for x in range(int(cx - rx), int(cx + rx) + 1):
            dx = max(abs(x + 0.5 - cx) - (rx - r), 0)
            dy = max(abs(y + 0.5 - cy) - (ry - r), 0)
            if dx * dx + dy * dy <= r * r:
                out.add((x, y))
    return out

def poly(points):
    im = Image.new("L", (W, H), 0)
    ImageDraw.Draw(im).polygon(points, fill=255)
    return {(i % W, i // W) for i, v in enumerate(im.getdata()) if v > 0}

def rect(x0, y0, x1, y1):
    return {(x, y) for y in range(y0, y1 + 1) for x in range(x0, x1 + 1)}

def line(p0, p1, width=1):
    im = Image.new("L", (W, H), 0)
    ImageDraw.Draw(im).line([p0, p1], fill=255, width=width)
    return {(i % W, i // W) for i, v in enumerate(im.getdata()) if v > 0}

def curve(points, width=1):
    im = Image.new("L", (W, H), 0)
    ImageDraw.Draw(im).line(points, fill=255, width=width, joint="curve")
    return {(i % W, i // W) for i, v in enumerate(im.getdata()) if v > 0}

def bezier(p0, p1, p2, n=18):
    pts = []
    for i in range(n + 1):
        t = i / n
        x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0]
        y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]
        pts.append((x, y))
    return pts

def ellipse_rot(cx, cy, rx, ry, deg):
    a = math.radians(deg)
    pts = []
    for i in range(96):
        t = 2 * math.pi * i / 96
        x = rx * math.cos(t)
        y = ry * math.sin(t)
        pts.append((cx + x * math.cos(a) - y * math.sin(a), cy + x * math.sin(a) + y * math.cos(a)))
    return poly(pts)

def leaf(cx, cy, length, width, deg):
    """Pointy leaf centered on cx,cy, rotated deg degrees."""
    a = math.radians(deg)
    pts = []
    n = 40
    for i in range(n + 1):  # upper side
        t = i / n
        x = (t - 0.5) * length
        y = -width * (math.sin(math.pi * t) ** 0.65)
        pts.append((cx + x * math.cos(a) - y * math.sin(a), cy + x * math.sin(a) + y * math.cos(a)))
    for i in range(n, -1, -1):  # lower side
        t = i / n
        x = (t - 0.5) * length
        y = width * (math.sin(math.pi * t) ** 0.65)
        pts.append((cx + x * math.cos(a) - y * math.sin(a), cy + x * math.sin(a) + y * math.cos(a)))
    return poly(pts)

def erode(mask, k=1):
    res = set(mask)
    for _ in range(k):
        res = {p for p in res if all((p[0] + dx, p[1] + dy) in res for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    return res

def dilate(mask, k=1):
    res = set(mask)
    for _ in range(k):
        grow = set()
        for x, y in res:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)):
                grow.add((x + dx, y + dy))
        res |= grow
    return res

def dirv(x, y, cx, cy, rx, ry):
    return ((x + 0.5 - cx) * 0.55 / rx + (y + 0.5 - cy) * 0.85 / ry) / 1.4

class Art:
    def __init__(self):
        self.rgb = {}
        self.mask = set()

    def part(self, mask, base, shade=None, deep=None, light=None, cx=None, cy=None, rx=None, ry=None,
             rim=6, deeprim=3, shade_thr=0.0, deep_thr=0.55, hi=None, hi2=None, outline=True):
        if not mask:
            return
        if outline:
            for p in dilate(mask, 1) - mask:
                self.rgb[p] = rgb(C["outline"])
        b = rgb(C[base])
        for p in mask:
            self.rgb[p] = b
        if cx is None:
            xs = [p[0] for p in mask]; ys = [p[1] for p in mask]
            cx = (min(xs) + max(xs)) / 2 + 0.5
            cy = (min(ys) + max(ys)) / 2 + 0.5
            rx = max(1, (max(xs) - min(xs)) / 2)
            ry = max(1, (max(ys) - min(ys)) / 2)
        if shade:
            band = mask - erode(mask, rim)
            sc = rgb(C[shade])
            for p in band:
                if dirv(p[0], p[1], cx, cy, rx, ry) > shade_thr:
                    self.rgb[p] = sc
        if deep:
            band = mask - erode(mask, deeprim)
            dc = rgb(C[deep])
            for p in band:
                if dirv(p[0], p[1], cx, cy, rx, ry) > deep_thr:
                    self.rgb[p] = dc
        if light:
            lc = rgb(C[light])
            if hi is None:
                hi = (cx - rx * 0.34, cy - ry * 0.40, rx * 0.30, ry * 0.22)
            hm = ellipse(hi[0], hi[1], hi[2], hi[3]) & mask
            for p in hm:
                self.rgb[p] = lc
            if hi2:
                for p in ellipse(*hi2) & mask:
                    self.rgb[p] = lc
        self.mask |= mask

    def dots(self, pts, color, size=1):
        c = rgb(C[color])
        for x, y in pts:
            if size == 1:
                self.rgb[(int(x), int(y))] = c
            else:
                for dy in range(-size + 1, size):
                    for dx in range(-size + 1, size):
                        if dx * dx + dy * dy < size * size:
                            self.rgb[(int(x) + dx, int(y) + dy)] = c

    def save(self, path):
        im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        px = im.load()
        for (x, y), col in self.rgb.items():
            if 0 <= x < W and 0 <= y < H:
                px[x, y] = (col[0], col[1], col[2], 255)
        im.save(path)


# ---------------------------------------------------------------- Kirsche
def radial_leaf(root, angle, length, width, curve=0.0):
    a = math.radians(angle)
    mx = root[0] + math.cos(a) * length / 2
    my = root[1] + math.sin(a) * length / 2
    return leaf(mx, my, length, width, angle)

def kirsche():
    a = Art()
    # stems (curved)
    for pts in (bezier((35, 56), (34, 34), (50, 24)), bezier((61, 52), (63, 34), (52, 24))):
        a.part(curve(pts, 2), "green_dk", shade="green_dp", rim=1, shade_thr=-1, outline=True)
    # leaf
    lf = leaf(63, 17, 27, 9, -22)
    a.part(lf, "green", shade="green_dk", deep="green_dp", light="green_lt",
           cx=63, cy=17, rx=13, ry=5, rim=2, deeprim=1, hi=(56, 15, 4, 2))
    a.dots([(64, 16), (68, 15), (71, 15)], "green_dp")
    # cherries
    for cx, cy in ((33, 67), (61, 62)):
        m = ellipse(cx, cy, 13.5, 13.5)
        a.part(m, "red", shade="red_dk", deep="red_dp", light="red_lt",
               cx=cx, cy=cy, rx=13.5, ry=13.5, rim=5, deeprim=2,
               hi=(cx - 5, cy - 6, 4.4, 3.4), hi2=(cx - 7, cy - 2, 1.5, 1.5))
        a.dots([(cx - 6, cy - 6)], "cream")
        # stem socket
        a.dots([(cx + 1, cy - 12), (cx + 2, cy - 13)], "red_dp")
    return a

# ---------------------------------------------------------------- Pfirsich
def pfirsich():
    a = Art()
    body = ellipse(48, 58, 28, 26) | ellipse(37, 42, 17, 17) | ellipse(59, 42, 17, 17)
    body -= ellipse(48, 30, 4, 3)
    a.part(body, "orange_lt", shade="orange", deep="orange_dp", light="cream",
           cx=48, cy=58, rx=28, ry=27, rim=7, deeprim=3, hi=(35, 46, 9, 7), hi2=(31, 53, 3, 3))
    # blush: soft dithered patch on the left
    blush_core = ellipse(33, 51, 14, 15) & body
    blush_edge = (ellipse(33, 51, 18, 19) & body) - blush_core
    for p in blush_core:
        if p[0] < 46:
            a.rgb[p] = rgb(C["pink"])
    for p in blush_edge:
        if (p[0] * 3 + p[1]) % 5 < 2 and p[0] < 46:
            a.rgb[p] = rgb(C["pink"])

    # crease
    for (x, y) in curve([(49, 33), (51, 50), (52, 62), (50, 82)], 1):
        a.rgb[(x, y)] = rgb(C["orange_dp"])
        if y > 40 and y < 78:
            a.rgb[(x + 1, y)] = rgb(C["orange_dk"])
    # stem + leaf
    a.part(line((48, 32), (46, 22), 2), "brown", shade="brown_dk", rim=1)
    lf = leaf(60, 22, 25, 8, -20)
    a.part(lf, "green", shade="green_dk", deep="green_dp", light="green_lt",
           cx=60, cy=22, rx=12, ry=4, rim=2, deeprim=1, hi=(53, 20, 4, 2))
    for (x, y) in line((52, 24), (68, 19), 1):
        if (x, y) in lf:
            a.rgb[(x, y)] = rgb(C["green_dp"])
    return a

# ---------------------------------------------------------------- Zitrone
def zitrone():
    a = Art()
    body = ellipse_rot(48, 54, 31, 22, -10)
    body |= ellipse_rot(19, 59, 5, 4, -10) | ellipse_rot(77, 49, 5, 4, -10)
    a.part(body, "yellow", shade="yellow_dk", deep="orange_dk", light="yellow_lt",
           cx=48, cy=54, rx=31, ry=22, rim=6, deeprim=2, hi=(36, 43, 10, 5), hi2=(31, 48, 3, 2))
    import random
    random.seed(7)
    for _ in range(28):
        x = random.randint(24, 72); y = random.randint(38, 70)
        if (x, y) in body:
            a.rgb[(x, y)] = rgb(C["yellow_dk"])
    # stem + leaf
    a.part(line((49, 33), (53, 25), 2), "brown", shade="brown_dk", rim=1)
    lf = leaf(62, 25, 24, 8, -20)
    a.part(lf, "green", shade="green_dk", deep="green_dp", light="green_lt",
           cx=62, cy=25, rx=12, ry=4, rim=2, deeprim=1, hi=(55, 23, 4, 2))
    for (x, y) in line((55, 27), (70, 23), 1):
        if (x, y) in lf:
            a.rgb[(x, y)] = rgb(C["green_dp"])
    return a

# ---------------------------------------------------------------- Paprika
def paprika():
    a = Art()
    body = rrect(48, 55, 25, 25, 9) | ellipse(30, 66, 11, 15) | ellipse(66, 66, 11, 15) | ellipse(48, 73, 15, 11)
    body -= ellipse(48, 29, 9, 5)
    a.part(body, "red", shade="red_dk", deep="red_dp", light="red_lt",
           cx=48, cy=58, rx=28, ry=27, rim=7, deeprim=2,
           hi=(35, 46, 8, 6), hi2=(30, 52, 3, 3))
    # lobe grooves
    for x0, bend in ((32, -3), (64, 3)):
        for y in range(40, 83):
            t = (y - 40) / 43
            x = int(x0 + bend * math.sin(t * math.pi))
            a.rgb[(x, y)] = rgb(C["red_dp"])
            if 0.12 < t < 0.9:
                a.rgb[(x + 1, y)] = rgb(C["red_dk"])
    # calyx leaves over the shoulders
    a.part(rrect(48, 25, 3, 7, 2), "green_dk", shade="green_dp", rim=1, hi=None)
    a.dots([(47, 18), (48, 18), (49, 18)], "green_lt")
    for ang in (150, 30, 112, 68, 90):
        lf = radial_leaf((48, 32), ang, 14, 4)
        a.part(lf, "green", shade="green_dk", deep="green_dp", light="green_lt",
               cx=48, cy=34, rx=12, ry=8, rim=2, deeprim=1)
    return a

# ---------------------------------------------------------------- Aubergine
def aubergine():
    a = Art()
    body = ellipse(51, 71, 21, 18) | ellipse(49, 58, 18, 17) | ellipse(46, 46, 12, 14)
    body -= ellipse(46, 33, 3, 2)
    a.part(body, "purple", shade="purple_dk", deep="purple_dp", light="purple_lt",
           cx=49, cy=62, rx=21, ry=28, rim=7, deeprim=3, hi=(36, 58, 7, 9), hi2=(33, 68, 3, 4))
    # soft vertical sheen
    for (x, y) in curve([(35, 74), (34, 62), (38, 48)], 1):
        if (x, y) in body:
            a.rgb[(x, y)] = rgb(C["purple_lt"])
    # calyx: broad pointed leaves
    for ang in (-150, -30, -90, -122, -58):
        lf = radial_leaf((46, 37), ang, 21, 4.2)
        a.part(lf, "green", shade="green_dk", deep="green_dp", light="green_lt",
               cx=46, cy=33, rx=18, ry=13, rim=2, deeprim=1)
    a.part(ellipse(46, 38, 7, 4), "green", shade="green_dk", deep="green_dp", light="green_lt",
           cx=46, cy=38, rx=7, ry=4, rim=1, deeprim=1, outline=True)
    # stem above the calyx
    a.part(rrect(46, 21, 2, 8, 1), "green_dp", shade="green_dp", light="green", rim=1)
    return a

# ---------------------------------------------------------------- Ananas
def ananas():
    a = Art()
    # crown leaves behind the body
    for ang, ln, wd in ((-104, 30, 4), (-90, 35, 4.5), (-76, 30, 4), (-120, 26, 3.5), (-60, 26, 3.5), (-136, 21, 3), (-44, 21, 3)):
        lf = radial_leaf((48, 43), ang, ln, wd)
        a.part(lf, "green", shade="green_dk", deep="green_dp", light="green_lt",
               cx=48, cy=44, rx=22, ry=30, rim=2, deeprim=1)
        for (x, y) in line((48, 43), (48 + math.cos(math.radians(ang)) * ln, 43 + math.sin(math.radians(ang)) * ln), 1):
            if (x, y) in lf:
                a.rgb[(x, y)] = rgb(C["green_dp"])
    body = ellipse(48, 65, 23, 25) | rrect(48, 63, 21, 23, 10)
    a.part(body, "pine", shade="pine_dk", deep="pine_dp", light="pine_lt",
           cx=48, cy=63, rx=23, ry=27, rim=8, deeprim=3, hi=(36, 51, 8, 8), hi2=(32, 59, 3, 3))
    # diamond lattice: lighter, with little eyes
    for k in range(-9, 10):
        for y in range(40, 92):
            x = 48 + k * 12 + (y - 63)
            p = (x, y)
            if p in body:
                a.rgb[p] = rgb(C["pine_dk"])
            x = 48 + k * 12 - (y - 63)
            p = (x, y)
            if p in body:
                a.rgb[p] = rgb(C["pine_dk"])
    for y in range(45, 89, 12):
        for x in range(30, 68, 12):
            if (x, y) in body:
                a.dots([(x, y)], "pine_dp")
                a.dots([(x - 1, y - 1)], "pine_lt")
    return a

# ---------------------------------------------------------------- Kiwi
def kiwi():
    a = Art()
    import random
    random.seed(11)
    outer = ellipse(48, 50, 33, 33)
    a.part(outer, "brown", shade="brown_dk", deep="brown_dk", light="brown",
           cx=48, cy=50, rx=33, ry=33, rim=6, deeprim=2, outline=True)
    for _ in range(40):
        x = random.randint(16, 80); y = random.randint(18, 82)
        if (x, y) in outer:
            a.rgb[(x, y)] = rgb(C["brown_dk"])
    flesh = ellipse(48, 50, 27, 27)
    a.part(flesh, "green", shade="green_dk", deep="green_dp", light="green_lt",
           cx=48, cy=50, rx=27, ry=27, rim=7, deeprim=3, hi=(33, 35, 9, 7), outline=False)
    core = ellipse(48, 50, 7, 8)
    a.part(core, "cream", shade="pale", rim=3, deeprim=1, outline=False)
    for i in range(14):
        t = 2 * math.pi * i / 14 + 0.12
        for r in range(10, 25, 2):
            x = int(48 + math.cos(t) * r); y = int(50 + math.sin(t) * r)
            if (x, y) in flesh and (x, y) not in core:
                a.rgb[(x, y)] = rgb(C["green_lt"])
    for i in range(17):
        t = 2 * math.pi * i / 17 + 0.18
        x = 48 + math.cos(t) * 18.5; y = 50 + math.sin(t) * 18.5
        a.dots([(x, y)], "ink", 1)
        a.dots([(x + 1, y)], "ink", 1)
    return a

# ---------------------------------------------------------------- Mais
def mais():
    a = Art()
    # back husks frame the cob
    left = poly([(46, 90), (34, 86), (22, 66), (19, 40), (25, 26), (31, 50), (38, 76)])
    right = poly([(50, 90), (62, 86), (74, 66), (77, 40), (71, 26), (65, 50), (58, 76)])
    for m in (left, right):
        a.part(m, "green_dk", shade="green_dp", deep="green_dp", light="green",
               cx=48, cy=62, rx=32, ry=32, rim=4, deeprim=2)
    # inner husk layer
    for m in (poly([(42, 88), (30, 70), (28, 46), (34, 58), (41, 82)]),
              poly([(54, 88), (66, 70), (68, 46), (62, 58), (55, 82)])):
        a.part(m, "pale", shade="pale_dk", deep="green_dk", light="pale_lt",
               cx=48, cy=70, rx=14, ry=24, rim=3, deeprim=1)
    cob = rrect(48, 58, 21, 30, 13)
    a.part(cob, "yellow", shade="yellow_dk", deep="orange_dk", light="yellow_lt",
           cx=48, cy=58, rx=21, ry=30, rim=6, deeprim=2, hi=(38, 41, 5, 8))
    # plump kernels in offset rows
    for row, y in enumerate(range(33, 86, 6)):
        offset = 3 if row % 2 else 0
        for x in range(30 + offset, 67, 6):
            if (x, y) not in cob:
                continue
            km = rrect(x + 1, y + 1, 2.4, 2.4, 1.6) & cob
            for p in km:
                a.rgb[p] = rgb(C["yellow_dk"])
            inner = rrect(x + 0.4, y + 0.2, 1.7, 1.7, 1.2) & cob
            for p in inner:
                a.rgb[p] = rgb(C["yellow"])
            a.dots([(x - 1, y - 1), (x, y - 1), (x - 1, y)], "yellow_lt")
            a.dots([(x + 2, y + 2), (x + 1, y + 2)], "orange_dk")
    # front husk tips at the bottom corners
    lf = poly([(42, 90), (34, 82), (32, 68), (39, 76), (45, 88)])
    rf = poly([(54, 90), (62, 82), (64, 68), (57, 76), (51, 88)])
    for m in (lf, rf):
        a.part(m, "green", shade="green_dk", deep="green_dp", light="green_lt",
               cx=48, cy=78, rx=8, ry=14, rim=3, deeprim=1)
    # silk tuft
    for dx in (-2, 1, 4):
        a.part(curve([(48 + dx, 29), (47 + dx, 25), (46 + dx * 2, 21)], 1), "brown", rim=1)
    return a

# ---------------------------------------------------------------- Gurke
def gurke():
    a = Art()
    # curved capsule body along a bezier spine
    spine = bezier((30, 80), (36, 46), (67, 18), 30)
    body = set()
    for i, (cx, cy) in enumerate(spine):
        t = i / (len(spine) - 1)
        r = 11.0 - 1.4 * abs(t - 0.45)
        body |= ellipse(cx, cy, r, r)
    a.part(body, "green_dk", shade="green_dp", deep="green_dp", light="green",
           cx=48, cy=52, rx=32, ry=34, rim=7, deeprim=2, hi=(38, 64, 5, 8), hi2=None)
    # light belly stripe along the spine
    pts = []
    for i, (cx, cy) in enumerate(spine):
        t = i / (len(spine) - 1)
        pts.append((cx - 2.5, cy - 1.0))
    for (x, y) in curve([(int(x), int(y)) for x, y in pts], 4):
        if (x, y) in body and (x + y) % 4 != 0:
            a.rgb[(x, y)] = rgb(C["green"])
    # warts
    import random
    random.seed(3)
    for _ in range(42):
        i = random.randint(4, len(spine) - 5)
        cx, cy = spine[i]
        ang = random.random() * 2 * math.pi
        d = 6.0 + random.random() * 3.5
        x = int(cx + math.cos(ang) * d); y = int(cy + math.sin(ang) * d)
        if (x, y) in body:
            a.rgb[(x, y)] = rgb(C["green_lt"])
            a.rgb[(x + 1, y + 1)] = rgb(C["green_dp"])
    # stem
    a.part(rrect(68, 14, 2, 4, 1), "green_dp", light="green", rim=1)
    # blossom end
    a.part(ellipse(28, 83, 2.5, 2.0), "green_dp", light="green", rim=1)
    return a

# ---------------------------------------------------------------- Brokkoli
def brokkoli():
    a = Art()
    # thick pale stalk (no tree-trunk flare)
    stalk = rrect(48, 72, 11, 17, 4)
    a.part(stalk, "pale", shade="pale_dk", deep="green_dk", light="pale_lt",
           cx=48, cy=72, rx=11, ry=17, rim=4, deeprim=1, hi=(43, 60, 3, 6))
    for (x, y) in line((46, 58), (46, 86), 1):
        if (x, y) in stalk:
            a.rgb[(x, y)] = rgb(C["pale_lt"])
    for (x, y) in line((53, 60), (53, 86), 1):
        if (x, y) in stalk:
            a.rgb[(x, y)] = rgb(C["pale_dk"])
    # compact dome of florets
    florets = [
        (30, 34, 10), (44, 28, 11), (56, 28, 11), (68, 34, 10),
        (24, 44, 9), (38, 40, 10), (52, 39, 11), (64, 41, 9), (74, 46, 8),
        (30, 50, 9), (44, 48, 10), (58, 49, 9), (66, 53, 7),
        (37, 24, 6), (52, 23, 6),
    ]
    dome = set()
    for cx, cy, r in florets:
        dome |= ellipse(cx, cy, r, r)
    a.part(dome, "green_dk", shade="green_dp", deep="green_dp", light="green",
           cx=48, cy=40, rx=30, ry=18, rim=6, deeprim=2, hi=(33, 30, 7, 5), hi2=None)
    # flower-bud bumps: soft light top-left, dark underside, small crease
    for cx, cy, r in florets:
        cap = ellipse(cx - r * 0.28, cy - r * 0.34, r * 0.5, r * 0.42) & dome
        for p in cap:
            a.rgb[p] = rgb(C["green"])
        cap2 = ellipse(cx - r * 0.4, cy - r * 0.45, r * 0.26, r * 0.22) & dome
        for p in cap2:
            a.rgb[p] = rgb(C["green_lt"])
        under = ellipse(cx + r * 0.42, cy + r * 0.42, r * 0.42, r * 0.34) & dome
        for p in under:
            a.rgb[p] = rgb(C["green_dp"])
        for (x, y) in curve([(cx - r * 0.7, cy + r * 0.2), (cx, cy + r * 0.55), (cx + r * 0.65, cy + r * 0.35)], 1):
            if (x, y) in dome:
                a.rgb[(x, y)] = rgb(C["green_dp"])
    return a

# ---------------------------------------------------------------- Zwiebel
def zwiebel():
    a = Art()
    body = ellipse(48, 70, 27, 18) | ellipse(48, 58, 23, 15) | ellipse(48, 47, 16, 12) | ellipse(48, 38, 8, 8)
    body -= ellipse(48, 30, 2, 2)
    a.part(body, "yellow_dk", shade="orange_dk", deep="orange_dp", light="yellow",
           cx=48, cy=64, rx=27, ry=24, rim=7, deeprim=3, hi=(35, 56, 6, 8), hi2=(33, 66, 3, 4))
    # papery vertical layers
    for x0, bend in ((35, 5), (41, -2), (48, 0), (55, 2), (61, -5)):
        for y in range(40, 86):
            t = (y - 40) / 46
            x = int(x0 + bend * math.sin(t * math.pi))
            if (x, y) in body:
                a.rgb[(x, y)] = rgb(C["orange_dk"])
    # papery sheen near the neck
    for (x, y) in curve([(39, 46), (44, 41), (50, 39)], 1):
        if (x, y) in body:
            a.rgb[(x, y)] = rgb(C["yellow"])
    for (x, y) in curve([(46, 38), (52, 38), (57, 41)], 1):
        if (x, y) in body:
            a.rgb[(x, y)] = rgb(C["yellow_lt"])
    # short dry sprout
    for dx, bend in ((-2, -2), (1, 1), (3, 3)):
        a.part(curve([(48 + dx, 31), (47 + dx, 26), (46 + bend, 23)], 2), "pale_dk", rim=1)
        a.part(curve([(48 + dx, 31), (47 + dx, 26), (46 + bend, 23)], 1), "pale", rim=0, outline=False)
    # root tuft
    for dx in (-2, 0, 2):
        a.part(line((48 + dx, 85), (47 + dx * 2, 89), 1), "brown_dk", rim=1)
    return a

# ---------------------------------------------------------------- Kuerbis
def kuerbis():
    a = Art()
    body = set()
    for cx, r in ((24, 13), (36, 15), (48, 16), (60, 15), (72, 13)):
        body |= ellipse(cx, 62, r, 25)
    body |= ellipse(48, 62, 31, 22)
    a.part(body, "orange", shade="orange_dk", deep="orange_dp", light="orange_lt",
           cx=48, cy=62, rx=31, ry=26, rim=7, deeprim=3, hi=(32, 46, 8, 7), hi2=(27, 54, 3, 4))
    # ribs
    for cx in (24, 36, 60, 72):
        for y in range(38, 88):
            t = (y - 38) / 50
            x = int(cx + math.sin(t * math.pi) * (2 if cx < 48 else -2))
            if (x, y) in body:
                a.rgb[(x, y)] = rgb(C["orange_dp"])
                a.rgb[(x + (1 if cx < 48 else -1), y)] = rgb(C["orange_dk"])
    for cx in (30, 48, 66):
        for y in range(42, 82, 2):
            if (cx, y) in body:
                a.rgb[(cx, y)] = rgb(C["orange_lt"])
    # stem
    a.part(rrect(48, 34, 4, 8, 2), "green_dk", shade="green_dp", deep="green_dp", light="green", rim=1)
    a.part(rrect(48, 27, 3, 4, 1), "green_dp", light="green", rim=1)
    return a

# ---------------------------------------------------------------- Radieschen
def radieschen():
    a = Art()
    # bulb: round top, tapering bottom
    body = ellipse(48, 62, 19, 17)
    body |= poly([(30, 64), (66, 64), (55, 82), (48, 88), (41, 82)])
    a.part(body, "red", shade="red_dk", deep="red_dp", light="red_lt",
           cx=48, cy=62, rx=19, ry=19, rim=6, deeprim=2, hi=(38, 54, 6, 6), hi2=(34, 60, 2, 3))
    # white tip with dithered transition
    for p in body:
        if p[1] > 76:
            a.rgb[p] = rgb(C["cream"])
        elif p[1] > 72 and (p[0] + p[1]) % 2 == 0:
            a.rgb[p] = rgb(C["cream"])
    # leaves
    for dx, ang, ln in ((-10, -130, 24), (0, -95, 28), (10, -55, 24)):
        lf = radial_leaf((48 + dx * 0.4, 48), ang, ln, 7)
        a.part(lf, "green", shade="green_dk", deep="green_dp", light="green_lt",
               cx=48, cy=38, rx=18, ry=13, rim=2, deeprim=1)
        for (x, y) in curve([(48 + dx * 0.4, 48), (48 + dx * 0.8, 38), (48 + dx, 28)], 1):
            if (x, y) in lf:
                a.rgb[(x, y)] = rgb(C["green_dp"])
    # root tail
    a.part(curve([(48, 85), (49, 88), (48, 90)], 1), "cream", rim=1)
    return a

# ---------------------------------------------------------------- Himbeere
def himbeere():
    a = Art()
    rows = [(40, 4, 28), (48, 5, 36), (56, 5, 36), (64, 5, 31), (72, 4, 25), (79, 3, 17)]
    drupes = []
    for row, (y, n, width) in enumerate(rows):
        offset = (width / n) / 2 if row % 2 else 0
        for i in range(n):
            x = 48 - width / 2 + width * (i + 0.5) / n + offset
            if x > 48 + width / 2:
                x -= width
            drupes.append((x, y))
    body = set()
    for x, y in drupes:
        body |= ellipse(x, y, 5.6, 5.6)
    a.part(body, "red_dk", shade="red_dp", deep="red_dp", rim=3, outline=True)
    # individual drupelets with a highlight and a soft gap
    for x, y in drupes:
        m = ellipse(x, y, 4.6, 4.6) & body
        for p in m:
            a.rgb[p] = rgb(C["red"])
        for p in (ellipse(x, y, 3.2, 3.2) & body):
            a.rgb[p] = rgb(C["red"])
        a.dots([(x - 1.5, y - 1.7), (x - 0.5, y - 1.7), (x - 1.5, y - 0.7)], "red_lt")
        a.dots([(x + 1.6, y + 1.6), (x + 2.2, y + 1.2)], "red_dp")
    # calyx: narrow leaves
    for ang in (-150, -30, -90, -122, -58):
        lf = radial_leaf((48, 38), ang, 16, 3.2)
        a.part(lf, "green", shade="green_dk", deep="green_dp", light="green_lt",
               cx=48, cy=32, rx=15, ry=11, rim=2, deeprim=1)
    return a

# ---------------------------------------------------------------- Heidelbeere
def heidelbeere():
    a = Art()
    berry = ((37, 64, 13.5), (60, 60, 13.0), (48, 77, 12.0))
    for cx, cy, r in berry:
        a.part(ellipse(cx, cy, r, r), "blue", shade="blue_dk", deep="blue_dp", light="blue_lt",
               cx=cx, cy=cy, rx=r, ry=r, rim=5, deeprim=2,
               hi=(cx - 5, cy - 6, 4, 3), hi2=(cx - 6, cy - 2, 1.4, 1.4))
    # crowns: five short spokes on each berry
    for cx, cy, r in berry:
        top = cy - r + 2.5
        outline = ellipse(cx, top + 1, 6, 3.5) & ellipse(cx, cy, r, r)
        for p in outline:
            a.rgb[p] = rgb(C["blue_dk"])
        for i in range(5):
            ang = -math.pi / 2 + (i - 2) * 0.6
            x0 = cx; y0 = top + 1
            x1 = cx + math.cos(ang) * 6.2; y1 = top + 1 + math.sin(ang + math.pi / 2) * 5.2
            for (x, y) in line((x0, y0), (x1, y1), 1):
                if (x, y) in ellipse(cx, cy, r, r):
                    a.rgb[(x, y)] = rgb(C["blue_dp"])
        a.dots([(cx, top + 1), (cx - 1, top + 1), (cx + 1, top + 1)], "blue_dp")
    # leaf
    lf = leaf(64, 43, 20, 7, -24)
    a.part(lf, "green", shade="green_dk", deep="green_dp", light="green_lt",
           cx=64, cy=43, rx=10, ry=4, rim=2, deeprim=1)
    return a

# ---------------------------------------------------------------- Pflaume
def pflaume():
    a = Art()
    body = ellipse(48, 59, 22, 27)
    body -= ellipse(48, 29, 3, 2)
    a.part(body, "purple", shade="purple_dk", deep="purple_dp", light="purple_lt",
           cx=48, cy=59, rx=22, ry=27, rim=7, deeprim=3, hi=(36, 44, 8, 8), hi2=(32, 53, 3, 4))
    # dusty bloom on the upper left, dithered
    bloom = ellipse(38, 47, 14, 15) & body
    for p in bloom:
        if (p[0] + p[1]) % 2 == 0 and p[0] < 48:
            a.rgb[p] = rgb(C["purple_lt"])
    # crease
    for (x, y) in curve([(49, 33), (51, 50), (52, 62), (50, 84)], 1):
        a.rgb[(x, y)] = rgb(C["purple_dp"])
        a.rgb[(x + 1, y)] = rgb(C["purple_dk"])
    # stem + leaf
    a.part(line((48, 33), (46, 24), 2), "brown", shade="brown_dk", rim=1)
    lf = leaf(60, 24, 22, 7, -20)
    a.part(lf, "green", shade="green_dk", deep="green_dp", light="green_lt",
           cx=60, cy=24, rx=11, ry=4, rim=2, deeprim=1)
    return a

ITEMS = {
    "kirsche": kirsche,
    "pfirsich": pfirsich,
    "zitrone": zitrone,
    "paprika": paprika,
    "aubergine": aubergine,
    "ananas": ananas,
    "kiwi": kiwi,
    "mais": mais,
    "gurke": gurke,
    "brokkoli": brokkoli,
    "zwiebel": zwiebel,
    "kuerbis": kuerbis,
    "radieschen": radieschen,
    "himbeere": himbeere,
    "heidelbeere": heidelbeere,
    "pflaume": pflaume,
}


def _find_aseprite(explicit):
    if explicit and explicit != "auto":
        return explicit
    env = os.environ.get("ASEPRITE", "").strip()
    if env:
        return env
    candidates = [
        "aseprite",
        str(Path.home() / ".steam/debian-installation/steamapps/common/Aseprite/aseprite"),
        str(Path.home() / ".steam/steam/steamapps/common/Aseprite/aseprite"),
    ]
    for candidate in candidates:
        if os.path.sep in candidate:
            if os.access(candidate, os.X_OK):
                return candidate
        else:
            found = shutil.which(candidate)
            if found:
                return found
    return None


def _used_colors(png):
    image = Image.open(png).convert("RGBA")
    colors = {(r, g, b) for r, g, b, a in image.getdata() if a > 0}
    return sorted(colors)


def export_aseprite(png, exe):
    """Importiert das PNG in Aseprite und speichert eine .aseprite-Quelle."""
    out = png.with_suffix(".aseprite")
    colors = _used_colors(png)
    lua = [
        "local spr = app.open([=[%s]=])" % png,
        'spr.layers[1].name = "art"',
        "local pal = Palette(%d)" % len(colors),
    ]
    for index, (r, g, b) in enumerate(colors):
        lua.append("pal:setColor(%d, Color{r=%d,g=%d,b=%d,a=255})" % (index, r, g, b))
    lua += [
        "spr:setPalette(pal)",
        "spr:saveAs([=[%s]=])" % out,
    ]
    with tempfile.NamedTemporaryFile("w", suffix=".lua", delete=False, encoding="utf-8") as handle:
        handle.write("\n".join(lua) + "\n")
        script = handle.name
    try:
        subprocess.run([exe, "-b", "--script", script], check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    finally:
        os.unlink(script)
    return out


def make_preview(path, names, scale=3, columns=8):
    cell = W * scale
    rows = (len(names) + columns - 1) // columns
    sheet = Image.new("RGB", (columns * cell, rows * cell), (238, 242, 244))
    for index, name in enumerate(names):
        image = Image.open(OUT_DIR / (name + ".png")).convert("RGBA")
        image = image.resize((cell, cell), Image.NEAREST)
        sheet.paste(image, ((index % columns) * cell, (index // columns) * cell), image)
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(path)
    return path


def main():
    parser = argparse.ArgumentParser(description="Erzeugt die Essen-Pixelart für Fill.")
    parser.add_argument("--aseprite", nargs="?", const="auto", default=None,
                        help="Aseprite-Binary; ohne Wert automatisch suchen")
    parser.add_argument("--preview", default=None, help="Kontaktbogen als PNG speichern")
    parser.add_argument("--only", nargs="*", default=None, help="Nur diese Motive erzeugen")
    args = parser.parse_args()

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    names = [name for name in ITEMS if not args.only or name in args.only]
    if not names:
        parser.error("Keine passenden Motive gefunden.")

    for name in names:
        path = OUT_DIR / (name + ".png")
        ITEMS[name]().save(path)
        print("PNG      %s" % path.relative_to(ROOT))

    if args.aseprite:
        exe = _find_aseprite(args.aseprite)
        if not exe:
            parser.error("Aseprite nicht gefunden – Pfad mit --aseprite angeben.")
        print("Aseprite %s" % exe)
        for name in names:
            out = export_aseprite(OUT_DIR / (name + ".png"), exe)
            print("ASEPRITE %s" % out.relative_to(ROOT))

    if args.preview:
        print("Vorschau %s" % make_preview(args.preview, names))

    print("OK: %d Motive" % len(names))


if __name__ == "__main__":
    main()
