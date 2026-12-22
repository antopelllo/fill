#!/usr/bin/env python3
"""Erstellt eine druckbare und am Tablet ausfüllbare PDF-Checkliste aller
aktiven Spielgrafiken ohne handgezeichnete Fassung.

Die Checkliste liest nur Assets und Daten (keine Änderungen an Spielinhalten)
und schreibt eine A4-PDF mit antippbaren AcroForm-Häkchen nach
docs/Handzeichnungen_Checkliste.pdf.

Für die interaktiven Formularfelder wird reportlab benötigt:
    python3 -m pip install --user reportlab

Aufruf:
    python3 tools/generate_handdraw_checklist.py
    python3 tools/generate_handdraw_checklist.py --out /tmp/checkliste.pdf
"""
from __future__ import annotations

import argparse
import json
import re
import tempfile
from collections import OrderedDict
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
DEFAULT_OUT = ROOT / "docs" / "Handzeichnungen_Checkliste.pdf"
FONT_REG = ROOT / "assets" / "fonts" / "NotoSans-Regular.ttf"
FONT_BOLD = ROOT / "assets" / "fonts" / "NotoSans-Bold.ttf"
STAND = "23.12.2026"

# A4 bei 200 dpi
PAGE_W, PAGE_H = 1654, 2339
MARGIN = 70
CONTENT_X = MARGIN
CONTENT_W = PAGE_W - 2 * MARGIN
CONTENT_TOP = 190
CONTENT_BOTTOM = 2250
CONTENT_H = CONTENT_BOTTOM - CONTENT_TOP
FOOTER_Y = 2282

INK = "#1E2D31"
MUTED = "#5F6E72"
ACCENT = "#236B69"
WARN = "#9A5A16"
PAPER = "#FFFFFF"
CARD_BORDER = "#D5DDDD"
PREVIEW_BG = "#F5F4EE"
PREVIEW_BORDER = "#DDE3E1"
CHECK_BORDER = "#26373B"

# Interaktive Formularfelder (Pixelkoordinaten, linke obere Ecke)
CURRENT_PAGE = 0
FIELDS_BY_PAGE: dict[int, list[dict]] = {}


def set_current_page(page_no: int) -> None:
    global CURRENT_PAGE
    CURRENT_PAGE = page_no
    FIELDS_BY_PAGE.setdefault(page_no, [])


def record_field(x: float, y: float, size: float, name: str, tooltip: str) -> None:
    FIELDS_BY_PAGE.setdefault(CURRENT_PAGE, []).append({
        "x": float(x),
        "y": float(y),
        "size": float(size),
        "name": name,
        "tooltip": tooltip,
    })


# --------------------------------------------------------------------------
# Hilfsfunktionen
# --------------------------------------------------------------------------

def rel_to_assets(path: Path | str) -> str:
    p = Path(path)
    try:
        return p.relative_to(ASSETS).as_posix()
    except ValueError:
        return p.as_posix()


def image_size(path: Path) -> tuple[int, int]:
    try:
        with Image.open(path) as im:
            return im.size
    except Exception:
        return (0, 0)


def font(path: Path, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(path), size)


def text_len(draw: ImageDraw.ImageDraw, text: str, fnt: ImageFont.FreeTypeFont) -> float:
    return draw.textlength(text, font=fnt)


def break_long_word(draw: ImageDraw.ImageDraw, word: str,
                    fnt: ImageFont.FreeTypeFont, max_width: float) -> list[str]:
    """Zerlegt ein einzelnes zu langes Wort, möglichst an Trennzeichen."""
    chunks: list[str] = []
    rest = word
    while rest and text_len(draw, rest, fnt) > max_width:
        cut = len(rest)
        while cut > 1 and text_len(draw, rest[:cut], fnt) > max_width:
            cut -= 1
        for i in range(cut - 1, max(0, cut // 3), -1):
            if rest[i] in "/_-.,":
                cut = i + 1
                break
        if cut < 1:
            cut = 1
        chunks.append(rest[:cut])
        rest = rest[cut:]
    if rest:
        chunks.append(rest)
    return chunks


def wrap_words(draw: ImageDraw.ImageDraw, text: str, fnt: ImageFont.FreeTypeFont,
               max_width: float, max_lines: int | None = None) -> list[str]:
    words = text.split()
    lines: list[str] = []
    current = ""
    for word in words:
        candidate = word if not current else current + " " + word
        if text_len(draw, candidate, fnt) <= max_width:
            current = candidate
            continue
        if current:
            lines.append(current)
            current = ""
        if text_len(draw, word, fnt) <= max_width:
            current = word
        else:
            chunks = break_long_word(draw, word, fnt, max_width)
            lines.extend(chunks[:-1])
            current = chunks[-1] if chunks else ""
    if current:
        lines.append(current)
    if max_lines is not None and len(lines) > max_lines:
        lines = lines[:max_lines]
        last = lines[-1]
        while last and text_len(draw, last + "…", fnt) > max_width:
            last = last[:-1]
        lines[-1] = last + "…"
    return lines


def wrap_path(draw: ImageDraw.ImageDraw, path: str, fnt: ImageFont.FreeTypeFont,
              max_width: float, max_lines: int = 3) -> list[str]:
    """Bricht Dateipfade bevorzugt an / und _ um."""
    parts = re.findall(r"[^/_]+[_-]?|[/_]", path)
    tokens: list[str] = []
    buf = ""
    for part in parts:
        if part in ("/", "_"):
            buf += part
            tokens.append(buf)
            buf = ""
        else:
            buf += part
    if buf:
        tokens.append(buf)
    if not tokens:
        return wrap_words(draw, path, fnt, max_width, max_lines)
    lines: list[str] = []
    current = ""
    for token in tokens:
        candidate = current + token
        if text_len(draw, candidate, fnt) <= max_width:
            current = candidate
            continue
        if current:
            lines.append(current)
            current = token
        else:
            current = token
        # Sehr langes Segment zeichenweise aufbrechen.
        while current and text_len(draw, current, fnt) > max_width:
            cut = len(current)
            while cut > 1 and text_len(draw, current[:cut], fnt) > max_width:
                cut -= 1
            lines.append(current[:cut])
            current = current[cut:]
    if current:
        lines.append(current)
    if len(lines) > max_lines:
        lines = lines[:max_lines]
        last = lines[-1]
        while last and text_len(draw, last + "…", fnt) > max_width:
            last = last[:-1]
        lines[-1] = last + "…"
    return lines


def draw_text_lines(draw: ImageDraw.ImageDraw, x: float, y: float, lines: list[str],
                    fnt: ImageFont.FreeTypeFont, fill: str, line_gap: float = 1.28) -> float:
    step = fnt.size * line_gap
    cy = y
    for line in lines:
        draw.text((x, cy), line, font=fnt, fill=fill)
        cy += step
    return cy


def rounded_rect(draw: ImageDraw.ImageDraw, box: tuple[float, float, float, float],
                 radius: int, fill: str | None = None, outline: str | None = None,
                 width: int = 1) -> None:
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)


# --------------------------------------------------------------------------
# Asset-Inventar
# --------------------------------------------------------------------------

HANKDRAWN = {
    "assets/ui/icon_bulb.png",
    "assets/ui/icon_check.png",
    "assets/ui/icon_coin.png",
    "assets/ui/icon_cross.png",
    "assets/ui/icon_gamepad_gezeichnet.png",
    "assets/ui/icon_herz_gezeichnet.png",
    "assets/ui/icon_home.png",
    "assets/ui/icon_lektionen_gezeichnet.png",
    "assets/ui/icon_lock.png",
    "assets/ui/icon_lock_gezeichnet.png",
    "assets/ui/icon_play.png",
    "assets/ui/icon_play_white.png",
    "assets/ui/icon_speaker.png",
    "assets/ui/icon_stern_gezeichnet.png",
    "assets/ui/icon_wiederholen_gezeichnet.png",
    "assets/ui/icon_wissen_gezeichnet.png",
    "assets/ui/icon_zitrone_gezeichnet.png",
    "assets/ui/pictures/dinge/ball.png",
    "assets/ui/pictures/dinge/schluessel.png",
    "assets/ui/pictures/dinge/uhr.png",
    "assets/ui/pictures/medien/handy.png",
    "assets/ui/pictures/medien/radio.png",
    "assets/ui/pictures/schule/buch.png",
    "assets/mascot/fill_cheer.png",
    "assets/mascot/fill_idle.png",
    "assets/mascot/fill_back.png",
    "assets/mascot/hd/fill_cheer.png",
    "assets/mascot/hd/fill_idle.png",
    "assets/mascot/hd/fill_back.png",
    "assets/ui/home/fill_standard_drawn.png",
    "assets/ui/place/snowman/arms.png",
    "assets/ui/place/snowman/ball_bottom.png",
    "assets/ui/place/snowman/ball_middle.png",
    "assets/ui/place/snowman/head.png",
    "assets/ui/place/snowman/hat.png",
    "assets/ui/place/snowman/nose.png",
    "assets/ui/place/organs/brain.png",
    "assets/ui/place/organs/heart.png",
    "assets/ui/place/organs/lungs.png",
    "assets/ui/place/organs/stomach.png",
    "assets/ui/home/limonadenstand.png",
    "assets/ui/home/ornament_leaf.png",
    "assets/ui/home/icons/animated/code_small.png",
    "assets/ui/home/icons/animated/deutsch.png",
    "assets/ui/home/icons/animated/englisch.png",
    "assets/ui/home/icons/animated/mathe.png",
    "assets/ui/home/icons/animated/medien.png",
    "assets/ui/home/icons/animated/sach.png",
    "assets/ui/fuehrerschein/badges/check.png",
    "assets/ui/fuehrerschein/badges/lock.png",
    "assets/ui/fuehrerschein/decor/flag_finish.png",
    "assets/ui/fuehrerschein/decor/leaf_sprig.png",
    "assets/ui/fuehrerschein/decor/nummernschild.png",
    "assets/ui/fuehrerschein/icons/bug.png",
    "assets/ui/fuehrerschein/icons/chat.png",
    "assets/ui/fuehrerschein/icons/clock.png",
    "assets/ui/fuehrerschein/icons/copyright.png",
    "assets/ui/fuehrerschein/icons/flag.png",
    "assets/ui/fuehrerschein/icons/heart.png",
    "assets/ui/fuehrerschein/icons/key.png",
    "assets/ui/fuehrerschein/icons/loop.png",
    "assets/ui/fuehrerschein/icons/magnifier.png",
    "assets/ui/fuehrerschein/icons/media.png",
    "assets/ui/fuehrerschein/icons/megaphone.png",
    "assets/ui/fuehrerschein/icons/photo.png",
    "assets/ui/fuehrerschein/icons/shield.png",
    "assets/ui/fuehrerschein/node_current.png",
    "assets/ui/fuehrerschein/node_exam.png",
    "assets/ui/fuehrerschein/node_paper.png",
}
for _sprite in (ASSETS / "ui" / "minigames" / "sprites").glob("*.png"):
    HANKDRAWN.add(_sprite.relative_to(ROOT).as_posix())

EXCLUDED_PREFIXES = (
    "assets/alt/",
    "assets/tts/",
    "assets/fonts/",
    "assets/shaders/",
    "assets/audio/",
    "assets/ui/profile/avatars/",
)

SECTION_ORDER = [
    "szenen",
    "fill",
    "home",
    "ui",
    "sticker",
    "place",
    "fuehrer",
    "code",
    "bild",
    "avatar_parts",
    "avatar_presets",
    "wishlist",
]

SECTION_META = {
    "szenen": {
        "title": "Szenen, Hintergründe & Cover",
        "style": "large",
        "desc": "Große Wasserfarben-Bühnen und Cover (Recraft/KI, FAL 1.0). "
                "Bleed-, Thumbnail- und Quellvarianten sind jeweils zusammengefasst.",
    },
    "fill": {
        "title": "Fill-Posen",
        "style": "medium4",
        "desc": "Wasserfarben-Posen des Maskottchens (KI aus gelieferter Referenz, FAL 1.0). "
                "256-px- und 512-px-Fassungen sind je Pose zusammengefasst.",
    },
    "home": {
        "title": "Hauptmenü: Requisiten & Fächer-Icons",
        "style": "medium4",
        "desc": "Aktive Home-Requisiten und die sechs Wasserfarben-Fächer-Icons "
                "(FAL 1.0) sowie eigene Pillow-Grafiken (MIT).",
    },
    "ui": {
        "title": "UI-Icons, Lektionskarte & Profilbilder",
        "style": "small",
        "desc": "Kleine UI- und Profilgrafiken. icon_lemon.png und icon_lock.png sind "
                "der Vollständigkeit halber dabei, obwohl es bereits gezeichnete Motive gibt.",
    },
    "sticker": {
        "title": "Sammel-Sticker & Trophäen",
        "style": "medium4",
        "desc": "44 Katalog-Sticker (aus KI-Rahmen/Medaillen und Fächer-Icons komponiert) "
                "sowie Freischalt-Sonnenkranz und Wochen-Trophäe.",
    },
    "place": {
        "title": "An die richtige Stelle: Boards & Teile",
        "style": "medium4",
        "desc": "Eigene, deterministisch mit Pillow gezeichnete Illustrations-Boards und "
                "Einzelteile (MIT).",
    },
    "fuehrer": {
        "title": "Führerschein: Embleme, Knoten, Icons & Deko",
        "style": "medium5",
        "desc": "Reise-Requisiten (KI/Recraft, FAL) sowie eigene Pillow-Icons, Badges und "
                "Deko (MIT). Bühnen und Zertifikatspapiere stehen bei den Szenen.",
    },
    "code": {
        "title": "FillCode-Spielfeld",
        "style": "medium5",
        "desc": "Garten- und Winter-Objekte, Wiesen sowie die Zeigefinger-Hand "
                "(KI/Recraft, FAL 1.0).",
    },
    "bild": {
        "title": "Bildbibliothek: Tiere, Dinge, Essen, …",
        "style": "small",
        "desc": "Eigene Pixelart der Bildbibliothek (Aseprite/Pillow, MIT). "
                "Der handgezeichnete Tennisball (dinge/ball.png) ist bereits ersetzt und fehlt hier.",
    },
    "avatar_parts": {
        "title": "Avatar-Bausteine",
        "style": "compact",
        "desc": "379 modulare Pixelart-Bausteine (64×64 px, Aseprite/Lua; Pfade relativ zu "
                "assets/ui/profile/avatars/). Optional – kann separat gedruckt werden.",
    },
    "avatar_presets": {
        "title": "Avatar-Presets",
        "style": "compact",
        "desc": "300 fertige Preset-Avatare (Kompositionen der Bausteine, 64×64 px; Pfade relativ zu "
                "assets/ui/profile/avatars/). Optional – separat druckbar.",
    },
    "wishlist": {
        "title": "Wunschliste: noch im Code gezeichnet",
        "style": "wishlist",
        "desc": "Motive aus SPRITE_WUNSCHLISTE.md, für die noch keine Bilddatei existiert "
                "(aktuell direkt im Code gezeichnet).",
    },
}

PICTURE_CATEGORY_NAMES = OrderedDict([
    ("berufe", "Berufe"),
    ("dinge", "Dinge"),
    ("essen", "Essen"),
    ("formen", "Formen"),
    ("forschen", "Forschen"),
    ("koerper", "Körper"),
    ("medien", "Medien"),
    ("schule", "Schule"),
    ("wetter", "Wetter"),
])

SCENE_ORDER = [
    "assets/ui/home/home_bg_garden_mainmenu_baked.webp",
    "assets/ui/minigames/backgrounds/flight.webp",
    "assets/ui/minigames/backgrounds/jump.webp",
    "assets/ui/minigames/backgrounds/catcher.webp",
    "assets/ui/minigames/fill_flight.png",
    "assets/ui/minigames/lemon_jump.png",
    "assets/ui/minigames/fill_catcher.png",
    "assets/wimmel/scenes/hafen.webp",
    "assets/wimmel/scenes/wald.webp",
    "assets/wimmel/scenes/stadt.webp",
    "assets/wimmel/scenes/klima.webp",
    "assets/wimmel/scenes/medien.webp",
    "assets/ui/lessons/lesson_room.webp",
    "assets/ui/fuehrerschein/bg_journey_code.webp",
    "assets/ui/fuehrerschein/bg_journey_medien.webp",
    "assets/ui/fuehrerschein/certificate_bg_code.webp",
    "assets/ui/fuehrerschein/certificate_bg_medien.webp",
    "assets/ui/fuehrerschein/certificate_bg_recraft.png",
]
SCENE_TITLES = {
    "assets/ui/home/home_bg_garden_mainmenu_baked.webp": "Hauptmenü-Bühne (Limonaden-Garten)",
    "assets/ui/minigames/backgrounds/flight.webp": "Fill Flight: Hintergrund",
    "assets/ui/minigames/backgrounds/jump.webp": "Lemon Jump: Hintergrund",
    "assets/ui/minigames/backgrounds/catcher.webp": "Fill Catcher: Hintergrund",
    "assets/ui/minigames/fill_flight.png": "Mini-Game-Cover: Fill Flight",
    "assets/ui/minigames/lemon_jump.png": "Mini-Game-Cover: Lemon Jump",
    "assets/ui/minigames/fill_catcher.png": "Mini-Game-Cover: Fill Catcher",
    "assets/wimmel/scenes/hafen.webp": "Wimmelwelt: Am Hafen",
    "assets/wimmel/scenes/wald.webp": "Wimmelwelt: Wald und Wiese",
    "assets/wimmel/scenes/stadt.webp": "Wimmelwelt: Unsere Stadt",
    "assets/wimmel/scenes/klima.webp": "Wimmelwelt: Wasser, Energie und Klima",
    "assets/wimmel/scenes/medien.webp": "Wimmelwelt: Medienwerkstatt",
    "assets/ui/lessons/lesson_room.webp": "Lernraum „Meine Lektionen“",
    "assets/ui/fuehrerschein/bg_journey_code.webp": "Führerschein-Bühne: Code",
    "assets/ui/fuehrerschein/bg_journey_medien.webp": "Führerschein-Bühne: Medien",
    "assets/ui/fuehrerschein/certificate_bg_code.webp": "Zertifikatspapier: Code",
    "assets/ui/fuehrerschein/certificate_bg_medien.webp": "Zertifikatspapier: Medien",
    "assets/ui/fuehrerschein/certificate_bg_recraft.png": "Zertifikatspapier: Recraft-Testrahmen (Fallback)",
}

FILL_ORDER = [
    "assets/mascot/fill_idle.png",
    "assets/mascot/fill_wave.png",
    "assets/mascot/fill_cheer.png",
    "assets/mascot/fill_thinking.png",
    "assets/mascot/fill_sad.png",
    "assets/mascot/fill_sign.png",
    "assets/mascot/fill_point.png",
    "assets/mascot/fill_back.png",
    "assets/mascot/fill_flight.png",
    "assets/mascot/fill_run_side.png",
    "assets/mascot/fill_jump_side.png",
]
FILL_TITLES = {
    "assets/mascot/fill_idle.png": "Fill: neutral / Idle",
    "assets/mascot/fill_wave.png": "Fill: Winken",
    "assets/mascot/fill_cheer.png": "Fill: Jubeln",
    "assets/mascot/fill_thinking.png": "Fill: Nachdenken",
    "assets/mascot/fill_sad.png": "Fill: Traurig",
    "assets/mascot/fill_sign.png": "Fill: Schild zeigen",
    "assets/mascot/fill_point.png": "Fill: Zeigen",
    "assets/mascot/fill_back.png": "Fill: Rückenansicht (FillCode)",
    "assets/mascot/fill_flight.png": "Fill: Flugpose (Fill Flight)",
    "assets/mascot/fill_run_side.png": "Fill: Seitenlauf (Lemon Jump)",
    "assets/mascot/fill_jump_side.png": "Fill: Seitensprung (Lemon Jump)",
}

HOME_TITLES = {
    "assets/ui/home/sign_frame_wood.png": "Holzschild-Rahmen",
    "assets/ui/home/ornament_leaf.png": "Blatt-Ornament",
    "assets/ui/home/world/brush_dab.png": "Wasserfarben-Pinselklecks",
    "assets/ui/home/world/cta_weiter.png": "Weiter-Schild (leer)",
    "assets/ui/home/world/glow_soft.png": "Weicher Fokus-Glow",
    "assets/ui/home/icons/animated/deutsch.png": "Fächer-Icon Deutsch (Buch)",
    "assets/ui/home/icons/animated/englisch.png": "Fächer-Icon Englisch (Globus)",
    "assets/ui/home/icons/animated/mathe.png": "Fächer-Icon Mathe (Abakus)",
    "assets/ui/home/icons/animated/code_small.png": "Fächer-Icon Code (Laptop)",
    "assets/ui/home/icons/animated/sach.png": "Fächer-Icon Sachunterricht (Lupe)",
    "assets/ui/home/icons/animated/medien.png": "Fächer-Icon Medien (Kamera)",
}
HOME_ORDER = [
    "assets/ui/home/icons/animated/code_small.png",
    "assets/ui/home/icons/animated/deutsch.png",
    "assets/ui/home/icons/animated/englisch.png",
    "assets/ui/home/icons/animated/mathe.png",
    "assets/ui/home/icons/animated/code_small.png",
    "assets/ui/home/icons/animated/sach.png",
    "assets/ui/home/icons/animated/medien.png",
    "assets/ui/home/world/cta_weiter.png",
    "assets/ui/home/world/brush_dab.png",
    "assets/ui/home/world/glow_soft.png",
    "assets/ui/home/sign_frame_wood.png",
    "assets/ui/home/ornament_leaf.png",
]

UI_TITLES = {
    "assets/ui/icon_app_192.png": "App-Icon",
    "assets/ui/icon_calendar.png": "Kalender-Icon",
    "assets/ui/icon_check.png": "Haken-Icon",
    "assets/ui/icon_cross.png": "Kreuz-Icon",
    "assets/ui/icon_lektionen_gezeichnet.png": "Lektionen-Icon",
    "assets/ui/icon_lemon.png": "Zitrone (Pixelart)",
    "assets/ui/icon_lock.png": "Schloss (Pixelart)",
    "assets/ui/icon_parent.png": "Eltern-Icon",
    "assets/ui/icon_play.png": "Play-Icon",
    "assets/ui/icon_play_white.png": "Play-Icon weiß",
    "assets/ui/icon_target.png": "Zielscheiben-Icon",
    "assets/ui/icon_trophy.png": "Pokal-Icon",
    "assets/ui/icon_wiederholen_gezeichnet.png": "Wiederholen-Icon",
    "assets/ui/lessons/lesson_card.png": "Lektionskarte (Papier)",
    "assets/ui/profile/avatar_boy.png": "Profilbild Junge",
    "assets/ui/profile/avatar_girl.png": "Profilbild Mädchen",
    "assets/ui/profile/avatar_neutral.png": "Profilbild Neutral",
}
UI_ORDER = [
    "assets/ui/icon_app_192.png",
    "assets/ui/icon_calendar.png",
    "assets/ui/icon_check.png",
    "assets/ui/icon_cross.png",
    "assets/ui/icon_parent.png",
    "assets/ui/icon_play.png",
    "assets/ui/icon_play_white.png",
    "assets/ui/icon_target.png",
    "assets/ui/icon_trophy.png",
    "assets/ui/icon_lektionen_gezeichnet.png",
    "assets/ui/icon_wiederholen_gezeichnet.png",
    "assets/ui/icon_lemon.png",
    "assets/ui/icon_lock.png",
    "assets/ui/lessons/lesson_card.png",
    "assets/ui/profile/avatar_boy.png",
    "assets/ui/profile/avatar_girl.png",
    "assets/ui/profile/avatar_neutral.png",
]

FUHRER_TITLES = {
    "assets/ui/fuehrerschein/emblem_code.png": "Zertifikat-Emblem Code",
    "assets/ui/fuehrerschein/emblem_medien.png": "Zertifikat-Emblem Medien",
    "assets/ui/fuehrerschein/certificate_seal.png": "Zertifikatssiegel",
    "assets/ui/fuehrerschein/node_paper.png": "Knoten: inaktiv (gesperrt)",
    "assets/ui/fuehrerschein/node_current.png": "Knoten: inaktiv (erledigt)",
    "assets/ui/fuehrerschein/node_exam.png": "Knoten: aktiv (aktuelles Modul)",
    "assets/ui/fuehrerschein/decor/flag_finish.png": "Prüfungsflagge",
    "assets/ui/fuehrerschein/decor/leaf_sprig.png": "Blattzweig-Deko",
    "assets/ui/fuehrerschein/decor/nummernschild.png": "Nummernschild (Modulnummer)",
    "assets/ui/fuehrerschein/decor/node_glow.png": "Knoten-Glow",
    "assets/ui/fuehrerschein/badges/check.png": "Badge: Haken",
    "assets/ui/fuehrerschein/badges/lock.png": "Badge: Schloss",
}
FUHRER_ICON_NAMES = {
    "bug": "Käfer", "chat": "Sprechblase", "clock": "Uhr", "copyright": "Urheberrecht",
    "flag": "Flagge", "gear": "Zahnrad", "heart": "Herz", "key": "Schlüssel",
    "loop": "Schleife", "magnifier": "Lupe", "media": "Medien", "megaphone": "Megafon",
    "path": "Weg", "photo": "Foto", "puzzle": "Puzzle", "river": "Fluss",
    "robot": "Roboter", "shield": "Schild", "spring": "Feder", "star": "Stern",
    "target": "Ziel", "wall": "Mauer",
}
FUHRER_ORDER = [
    "assets/ui/fuehrerschein/emblem_code.png",
    "assets/ui/fuehrerschein/emblem_medien.png",
    "assets/ui/fuehrerschein/certificate_seal.png",
    "assets/ui/fuehrerschein/node_paper.png",
    "assets/ui/fuehrerschein/node_current.png",
    "assets/ui/fuehrerschein/node_exam.png",
    "assets/ui/fuehrerschein/decor/flag_finish.png",
    "assets/ui/fuehrerschein/decor/leaf_sprig.png",
    "assets/ui/fuehrerschein/decor/nummernschild.png",
    "assets/ui/fuehrerschein/decor/node_glow.png",
    "assets/ui/fuehrerschein/badges/check.png",
    "assets/ui/fuehrerschein/badges/lock.png",
]
FUHRER_ORDER += [f"assets/ui/fuehrerschein/icons/{name}.png" for name in sorted(FUHRER_ICON_NAMES)]

CODE_TITLES = {
    "assets/ui/code/board/board_meadow.webp": "Wiese (Garten)",
    "assets/ui/code/board/obj_bush.webp": "Busch",
    "assets/ui/code/board/obj_rock.webp": "Fels",
    "assets/ui/code/board/obj_pond.webp": "Teich",
    "assets/ui/code/board/obj_ice.webp": "Eisteich",
    "assets/ui/code/board/obj_jump.webp": "Sprungstein",
    "assets/ui/code/board/obj_glass.webp": "Limonadenglas (Ziel)",
    "assets/ui/code/board/obj_lemon.webp": "Zitrone",
    "assets/ui/code/board/obj_sign.webp": "Wegweiser",
    "assets/ui/code/board/winter_meadow.webp": "Winterwiese",
    "assets/ui/code/board/winter_bush.webp": "Winterbusch",
    "assets/ui/code/board/winter_rock.webp": "Winterfels",
    "assets/ui/code/board/winter_key.webp": "Schlüssel",
    "assets/ui/code/board/winter_door_closed.webp": "Tür (geschlossen)",
    "assets/ui/code/board/winter_door_open.webp": "Tür (offen)",
    "assets/ui/code/board/winter_bridge.webp": "Brücke",
    "assets/ui/code/board/winter_switch_up.webp": "Schalter oben",
    "assets/ui/code/board/winter_switch_down.webp": "Schalter unten",
    "assets/ui/code/board/winter_fox.webp": "Eisfuchs",
    "assets/ui/code/hand_point.png": "Zeigefinger-Hand (Vorführung)",
}
CODE_ORDER = [
    "assets/ui/code/board/board_meadow.webp",
    "assets/ui/code/board/obj_bush.webp",
    "assets/ui/code/board/obj_rock.webp",
    "assets/ui/code/board/obj_pond.webp",
    "assets/ui/code/board/obj_ice.webp",
    "assets/ui/code/board/obj_jump.webp",
    "assets/ui/code/board/obj_glass.webp",
    "assets/ui/code/board/obj_lemon.webp",
    "assets/ui/code/board/obj_sign.webp",
    "assets/ui/code/board/winter_meadow.webp",
    "assets/ui/code/board/winter_bush.webp",
    "assets/ui/code/board/winter_rock.webp",
    "assets/ui/code/board/winter_key.webp",
    "assets/ui/code/board/winter_door_closed.webp",
    "assets/ui/code/board/winter_door_open.webp",
    "assets/ui/code/board/winter_bridge.webp",
    "assets/ui/code/board/winter_switch_up.webp",
    "assets/ui/code/board/winter_switch_down.webp",
    "assets/ui/code/board/winter_fox.webp",
    "assets/ui/code/hand_point.png",
]

PLACE_FOLDER_NAMES = {
    "body": "Körper", "car": "Auto", "computer": "Computer",
    "organs": "Organe", "snowman": "Schneemann",
}
PLACE_PART_NAMES = {
    "arm_left": "Arm links", "arm_right": "Arm rechts", "head": "Kopf",
    "leg_left": "Bein links", "leg_right": "Bein rechts", "torso": "Rumpf",
    "body": "Karosserie", "headlight": "Scheinwerfer", "motor": "Motor", "wheel": "Rad",
    "cpu": "CPU", "gpu": "Grafikkarte", "mainboard": "Mainboard",
    "power_supply": "Netzteil", "ram": "Arbeitsspeicher", "storage": "Festplatte",
    "brain": "Gehirn", "heart": "Herz", "intestines": "Darm", "lungs": "Lunge", "stomach": "Magen",
    "arms": "Arme", "ball_bottom": "Schneeball unten", "ball_middle": "Schneeball Mitte",
    "hat": "Hut", "nose": "Nase",
}

AVATAR_PART_CATEGORIES = OrderedDict([
    ("accessory", "Zubehör"),
    ("background", "Hintergrund"),
    ("body", "Körper"),
    ("face", "Gesicht"),
    ("hair", "Haar"),
    ("head", "Kopf"),
    ("outfit", "Outfit"),
])


def load_picture_names() -> dict[str, dict]:
    result: dict[str, dict] = {}
    path = ROOT / "data" / "picture_index.json"
    if not path.is_file():
        return result
    try:
        entries = json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return result
    for entry in entries:
        p = str(entry.get("path", "")).replace("res://", "")
        if p:
            result[p] = entry
    return result


def load_sticker_catalog() -> tuple[dict[str, dict], list[str]]:
    path = ROOT / "data" / "stickers.json"
    by_art: dict[str, dict] = {}
    order: list[str] = []
    if not path.is_file():
        return by_art, order
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return by_art, order
    for entry in data.get("stickers", []):
        art = str(entry.get("art", "")).replace("res://", "")
        if art:
            by_art[art] = entry
            order.append(art)
    return by_art, order


def load_avatar_manifest() -> list[dict]:
    path = ASSETS / "ui" / "profile" / "avatars" / "manifest.json"
    if not path.is_file():
        return []
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
        return list(data.get("avatars", []))
    except Exception:
        return []


def provenance_tag(path: str) -> str:
    if path.startswith("assets/ui/home/icons/animated/") or "home_bg_garden" in path:
        return "KI / Recraft (FAL)"
    if path.startswith("assets/mascot/"):
        return "KI / Recraft (FAL)"
    if path.startswith("assets/ui/lessons/lesson_room") or path.startswith("assets/ui/lessons/source"):
        return "KI / Recraft (FAL)"
    if path.startswith("assets/ui/lessons/lesson_card"):
        return "Eigene Grafik (Pillow, MIT)"
    if path.startswith("assets/ui/minigames/"):
        return "KI / Recraft (FAL)"
    if path.startswith("assets/wimmel/"):
        return "KI / Recraft (FAL)"
    if path.startswith("assets/ui/fuehrerschein/"):
        if path.startswith("assets/ui/fuehrerschein/icons/") or \
                path.startswith("assets/ui/fuehrerschein/badges/") or \
                path.endswith("/leaf_sprig.png") or path.endswith("/node_glow.png"):
            return "Eigene Grafik (Pillow, MIT)"
        return "KI / Recraft (FAL)"
    if path.startswith("assets/ui/code/"):
        return "KI / Recraft (FAL)"
    if path.startswith("assets/ui/stickers/"):
        if path.endswith("/unlock_rays.png"):
            return "Eigene Grafik (Pillow, MIT)"
        return "KI-Komposition (FAL)"
    if path.startswith("assets/ui/home/"):
        if path in (
            "assets/ui/home/world/brush_dab.png",
            "assets/ui/home/world/glow_soft.png",
            "assets/ui/home/ornament_leaf.png",
        ):
            return "Eigene Grafik (Pillow, MIT)"
        return "KI / Recraft (FAL)"
    if path.startswith("assets/ui/icon_lektionen_gezeichnet.png"):
        return "Eigene Zeichnung (MIT)"
    if path.startswith("assets/ui/icon_wiederholen_gezeichnet.png"):
        return "KI / Recraft (FAL)"
    if path.startswith("assets/ui/place/"):
        return "Eigene Grafik (Pillow, MIT)"
    if path.startswith("assets/ui/pictures/") or path.startswith("assets/ui/animals/") or \
            path.startswith("assets/ui/profile/"):
        return "Eigene Pixelart (Aseprite)"
    return "Eigene Pixelart"


def build_entries() -> tuple[OrderedDict[str, list[dict]], int]:
    # 1) Alle aktiven Bilddateien sammeln.
    raw_files: list[Path] = []
    for path in sorted(ASSETS.rglob("*")):
        if not path.is_file() or path.suffix.lower() not in {".png", ".webp", ".jpg", ".jpeg"}:
            continue
        rel = path.relative_to(ROOT).as_posix()
        if any(rel.startswith(prefix) for prefix in EXCLUDED_PREFIXES):
            continue
        if "source" in path.parts:
            continue
        if rel in HANKDRAWN:
            continue
        raw_files.append(path)

    groups: dict[str, list[str]] = {}
    for path in raw_files:
        rel = path.relative_to(ROOT).as_posix()
        group_key = rel
        if rel in (
            "assets/ui/home/home_bg_garden_mainmenu_baked.webp",
            "assets/ui/home/home_bg_garden_mainmenu_bleed.webp",
            "assets/ui/home/home_bg_garden_mainmenu.webp",
        ):
            group_key = "assets/ui/home/home_bg_garden_mainmenu_baked.webp"
        elif rel.startswith("assets/mascot/hd/"):
            group_key = "assets/mascot/" + path.name
        elif rel.startswith("assets/ui/fuehrerschein/") and path.name.endswith("_bleed.webp"):
            group_key = rel.replace("_bleed.webp", ".webp")
        elif rel == "assets/ui/lessons/lesson_room_bleed.webp":
            group_key = "assets/ui/lessons/lesson_room.webp"
        elif rel.startswith("assets/wimmel/thumbs/"):
            group_key = "assets/wimmel/scenes/" + path.name
        elif path.name in ("emblem_code_gray.png", "emblem_medien_gray.png"):
            group_key = rel.replace("_gray.png", ".png")
        elif path.name in ("icon_app.png", "icon_app_192.png"):
            group_key = "assets/ui/icon_app_192.png"
        groups.setdefault(group_key, []).append(rel)

    picture_names = load_picture_names()
    sticker_by_art, sticker_order = load_sticker_catalog()

    entries: list[dict] = []

    def add_entry(primary: str, title: str, extra: str = "", note: str = "",
                  section: str | None = None) -> dict:
        files = sorted(groups.get(primary, [primary]))
        if primary not in files:
            files.insert(0, primary)
        primary_parent = Path(primary).parent
        variants: list[str] = []
        for f in files:
            if f == primary:
                continue
            variant_path = Path(f)
            if variant_path.parent == primary_parent:
                variants.append(variant_path.name)
            else:
                variants.append(rel_to_assets(f))
        size = image_size(ROOT / primary)
        tag = provenance_tag(primary)
        if primary in ("assets/ui/icon_lemon.png",):
            note = note or "Schon gezeichnet: icon_zitrone_gezeichnet.png"
        if primary in ("assets/ui/icon_lock.png",):
            note = note or "Schon gezeichnet: icon_lock_gezeichnet.png"
        entry = {
            "primary": primary,
            "files": files,
            "title": title,
            "path": primary,
            "variants": variants,
            "note": note,
            "extra": extra,
            "size": size,
            "tag": tag,
            "section": section,
        }
        entries.append(entry)
        return entry

    # 2) Szenen / Hintergründe / Cover
    for key in SCENE_ORDER:
        if key in groups:
            add_entry(key, SCENE_TITLES.get(key, Path(key).stem), section="szenen")

    # 3) Fill-Posen
    for key in FILL_ORDER:
        if key in groups:
            add_entry(key, FILL_TITLES.get(key, Path(key).stem), section="fill")

    # 4) Home-Requisiten & Fächer-Icons
    for key in HOME_ORDER:
        if key in groups:
            add_entry(key, HOME_TITLES.get(key, Path(key).stem), section="home")

    # 5) UI / Lektionskarte / Profilbilder
    for key in UI_ORDER:
        if key in groups:
            add_entry(key, UI_TITLES.get(key, Path(key).stem), section="ui")

    # 6) Sticker (Katalogreihenfolge + Sonnenkranz + Wochen-Trophäe)
    for art in sticker_order:
        if art in groups:
            info = sticker_by_art[art]
            title = str(info.get("title", Path(art).stem))
            add_entry(art, title, section="sticker")
    extra_stickers = [
        ("assets/ui/stickers/unlock_rays.png", "Freischalt-Sonnenkranz"),
        ("assets/ui/stickers/weekly_trophy.png", "Wochen-Trophäe"),
    ]
    for key, title in extra_stickers:
        if key in groups:
            add_entry(key, title, section="sticker")

    # 7) An die richtige Stelle
    place_keys = sorted(k for k in groups if k.startswith("assets/ui/place/"))
    board_keys = [k for k in place_keys if Path(k).name.startswith("board_")]
    part_keys = [k for k in place_keys if k not in board_keys]
    # Boards zuerst, dann Teile nach Ordner/Name.
    board_keys.sort(key=lambda k: PLACE_FOLDER_NAMES.get(Path(k).parent.name, Path(k).parent.name))
    part_keys.sort(key=lambda k: (list(PLACE_FOLDER_NAMES).index(Path(k).parent.name)
                                  if Path(k).parent.name in PLACE_FOLDER_NAMES else 99, k))

    def place_title(key: str) -> str:
        p = Path(key)
        folder = PLACE_FOLDER_NAMES.get(p.parent.name, p.parent.name)
        stem = p.stem
        if stem.startswith("board_"):
            return f"Board: {folder}"
        return f"{folder}: {PLACE_PART_NAMES.get(stem, stem.replace('_', ' ').title())}"

    for key in board_keys + part_keys:
        add_entry(key, place_title(key), section="place")

    # 8) Führerschein (ohne Bühnen/Zertifikatspapiere)
    for key in FUHRER_ORDER:
        if key not in groups:
            continue
        if key.startswith("assets/ui/fuehrerschein/icons/"):
            stem = Path(key).stem
            title = f"Modul-Icon: {FUHRER_ICON_NAMES.get(stem, stem)}"
        else:
            title = FUHRER_TITLES.get(key, Path(key).stem)
        add_entry(key, title, section="fuehrer")
    # Sicherstellen, dass keine weiteren Führerschein-Dateien fehlen.
    handled_fuehrer = {e["primary"] for e in entries if e["section"] == "fuehrer"}
    for key in sorted(groups):
        if key.startswith("assets/ui/fuehrerschein/") and key not in handled_fuehrer \
                and key not in SCENE_ORDER:
            add_entry(key, Path(key).stem, section="fuehrer")

    # 9) FillCode
    for key in CODE_ORDER:
        if key in groups:
            add_entry(key, CODE_TITLES.get(key, Path(key).stem), section="code")
    handled_code = {e["primary"] for e in entries if e["section"] == "code"}
    for key in sorted(groups):
        if key.startswith("assets/ui/code/") and key not in handled_code:
            add_entry(key, Path(key).stem, section="code")

    # 10) Bildbibliothek
    picture_files = [
        k for k in groups
        if k.startswith("assets/ui/pictures/") or k.startswith("assets/ui/animals/")
    ]
    category_order = list(PICTURE_CATEGORY_NAMES.keys()) + ["animals"]

    def picture_sort_key(key: str) -> tuple[int, str, str]:
        p = Path(key)
        if key.startswith("assets/ui/animals/"):
            cat = "animals"
        else:
            cat = p.parent.name
        info = picture_names.get(key, {})
        title = str(info.get("de", p.stem))
        return (category_order.index(cat) if cat in category_order else 99, title.lower(), key)

    for key in sorted(picture_files, key=picture_sort_key):
        p = Path(key)
        if key.startswith("assets/ui/animals/"):
            category = "Tiere"
        else:
            category = PICTURE_CATEGORY_NAMES.get(p.parent.name, p.parent.name)
        info = picture_names.get(key, {})
        title = str(info.get("de", p.stem))
        add_entry(key, title, extra=f"Rubrik: {category}", section="bild")

    # 11) Avatar-Bausteine
    avatars_root = ASSETS / "ui" / "profile" / "avatars"
    parts_root = avatars_root / "parts"
    if parts_root.is_dir():
        for category, german_cat in AVATAR_PART_CATEGORIES.items():
            folder = parts_root / category
            if not folder.is_dir():
                continue
            for path in sorted(folder.glob("*.png")):
                rel = path.relative_to(ROOT).as_posix()
                if rel in HANKDRAWN:
                    continue
                entry = {
                    "primary": rel,
                    "files": [rel],
                    "title": path.stem,
                    "path": path.relative_to(avatars_root).as_posix(),
                    "variants": [],
                    "note": "",
                    "extra": german_cat,
                    "size": image_size(path),
                    "tag": "Eigene Pixelart (Aseprite)",
                    "section": "avatar_parts",
                }
                entries.append(entry)

    # 12) Avatar-Presets
    avatars_dir = avatars_root / "png"
    if avatars_dir.is_dir():
        manifest = {str(a.get("id", "")): a for a in load_avatar_manifest()}
        for path in sorted(avatars_dir.glob("avatar_*.png")):
            rel = path.relative_to(ROOT).as_posix()
            info = manifest.get(path.stem, {})
            meta_bits = []
            if info:
                gender = "m" if str(info.get("gender", "")) == "m" else "f"
                meta_bits = [
                    gender,
                    str(info.get("hair_style", "")),
                    str(info.get("hair_color", "")),
                    str(info.get("accessory", "")),
                    str(info.get("outfit", "")),
                    str(info.get("background", "")),
                    str(info.get("eye_color", "")),
                    str(info.get("face", "")),
                ]
                meta_bits = [b for b in meta_bits if b and b != "none"]
            entry = {
                "primary": rel,
                "files": [rel],
                "title": path.stem,
                "path": path.relative_to(avatars_root).as_posix(),
                "variants": [],
                "note": "",
                "extra": " · ".join(meta_bits[:5]) if meta_bits else "",
                "size": image_size(path),
                "tag": "Eigene Pixelart (Aseprite)",
                "section": "avatar_presets",
            }
            entries.append(entry)

    # 13) Wunschliste (noch im Code gezeichnet, keine Datei vorhanden)
    wishlist = [
        {
            "title": "fill_catch.png",
            "extra": "Fill in Fänger-Pose für Fill Catcher (Arme/Korb vor dem Bauch). "
                     "Ziel: 256×256 px (gern zusätzlich 512×512), gleiche Leinwand wie fill_wave.png.",
        },
        {
            "title": "bird_1.png",
            "extra": "Optional (P2): kleiner Vogel im Flug für Fill Flight. "
                     "Ziel: 96×64 px, Anzeige ca. 32 px breit.",
        },
        {
            "title": "star_pickup_gold.png",
            "extra": "Optional (P2): Gold-/Regenbogenstern für Lemon Jump. "
                     "Ziel: 96×96 px, Anzeige ca. 36×36 px.",
        },
    ]
    for item in wishlist:
        entries.append({
            "primary": "",
            "files": [],
            "title": item["title"],
            "path": "Zielpfad: assets/ui/minigames/sprites/" + item["title"],
            "variants": [],
            "note": "",
            "extra": item["extra"],
            "size": (0, 0),
            "tag": "Wunschliste · im Code gezeichnet",
            "section": "wishlist",
            "wishlist": True,
        })

    by_section: OrderedDict[str, list[dict]] = OrderedDict((s, []) for s in SECTION_ORDER)
    for entry in entries:
        section = entry.get("section")
        if section in by_section:
            by_section[section].append(entry)
        else:
            raise RuntimeError(f"Asset ohne Sektion: {entry['primary']}")

    # Sortierung innerhalb der Sektionen sicherstellen.
    def reorder(section: str, order_list: list[str]) -> None:
        rank = {k: i for i, k in enumerate(order_list)}
        by_section[section].sort(key=lambda e: rank.get(e["primary"], 9999))

    reorder("szenen", SCENE_ORDER)
    reorder("fill", FILL_ORDER)
    reorder("home", HOME_ORDER)
    reorder("ui", UI_ORDER)
    reorder("fuehrer", FUHRER_ORDER)
    reorder("code", CODE_ORDER)

    present_assets = sum(1 for e in entries if not e.get("wishlist"))
    return by_section, present_assets


# --------------------------------------------------------------------------
# Layout & Rendering
# --------------------------------------------------------------------------

STYLES = {
    "large": {
        "cols": 2, "rows": 3, "gap": 14, "pad": 18, "checkbox": 46,
        "label": 27, "path": 18, "tag": 16, "extra": 16, "preview_h": 390,
        "path_lines": 3, "extra_lines": 2,
    },
    "medium4": {
        "cols": 4, "rows": 3, "gap": 14, "pad": 14, "checkbox": 42,
        "label": 23, "path": 16, "tag": 15, "extra": 15, "preview_h": 370,
        "path_lines": 2, "extra_lines": 2,
    },
    "medium5": {
        "cols": 5, "rows": 4, "gap": 12, "pad": 12, "checkbox": 40,
        "label": 21, "path": 15, "tag": 14, "extra": 14, "preview_h": 255,
        "path_lines": 2, "extra_lines": 2,
    },
    "small": {
        "cols": 6, "rows": 5, "gap": 12, "pad": 12, "checkbox": 40,
        "label": 21, "path": 15, "tag": 14, "extra": 14, "preview_h": 170,
        "path_lines": 3, "extra_lines": 2,
    },
    "compact": {
        "cols": 6, "rows": 6, "gap": 10, "pad": 10, "checkbox": 40,
        "label": 18, "path": 14, "tag": 13, "extra": 13, "preview_h": 160,
        "path_lines": 2, "extra_lines": 2,
    },
    "wishlist": {
        "cols": 2, "rows": 3, "gap": 14, "pad": 18, "checkbox": 44,
        "label": 27, "path": 17, "tag": 15, "extra": 19, "preview_h": 240,
        "path_lines": 2, "extra_lines": 4,
    },
}


def page_metrics(style_name: str) -> dict:
    st = dict(STYLES[style_name])
    cols, rows, gap = st["cols"], st["rows"], st["gap"]
    col_w = (CONTENT_W - (cols - 1) * gap) / cols
    row_h = (CONTENT_H - (rows - 1) * gap) / rows
    st["col_w"] = col_w
    st["row_h"] = row_h
    st["per_page"] = cols * rows
    return st


def draw_preview(canvas: Image.Image, box: tuple[float, float, float, float], path: str) -> None:
    draw = ImageDraw.Draw(canvas)
    x0, y0, x1, y1 = box
    rounded_rect(draw, (x0, y0, x1, y1), 12, fill=PREVIEW_BG, outline=PREVIEW_BORDER, width=2)
    try:
        src = Image.open(ROOT / path).convert("RGBA")
    except Exception:
        draw.text(((x0 + x1) / 2, (y0 + y1) / 2), "?", font=font(FONT_BOLD, 40),
                  fill=MUTED, anchor="mm")
        return
    pad = 12
    avail_w = max(1.0, (x1 - x0) - 2 * pad)
    avail_h = max(1.0, (y1 - y0) - 2 * pad)
    scale = min(avail_w / src.width, avail_h / src.height)
    new_w = max(1, int(round(src.width * scale)))
    new_h = max(1, int(round(src.height * scale)))
    resample = Image.Resampling.NEAREST if (src.width <= 128 and scale >= 1.15) else Image.Resampling.LANCZOS
    resized = src.resize((new_w, new_h), resample)
    px = int(round(x0 + ((x1 - x0) - new_w) / 2))
    py = int(round(y0 + ((y1 - y0) - new_h) / 2))
    canvas.paste(resized, (px, py), resized)


def draw_card(canvas: Image.Image, rect: tuple[float, float, float, float],
              entry: dict, style: dict) -> None:
    draw = ImageDraw.Draw(canvas)
    x, y, w, h = rect
    pad = style["pad"]
    rounded_rect(draw, (x, y, x + w, y + h), 16, fill=PAPER, outline=CARD_BORDER, width=2)

    # Checkbox
    cb = style["checkbox"]
    cb_x, cb_y = x + pad, y + pad
    rounded_rect(draw, (cb_x, cb_y, cb_x + cb, cb_y + cb), 5, fill=PAPER,
                 outline=CHECK_BORDER, width=3)
    record_field(cb_x, cb_y, cb, entry.get("field_name", ""), entry.get("field_tooltip", entry["title"]))

    # Titel
    label_x = cb_x + cb + 10
    label_max_w = x + w - pad - label_x
    label_size = style["label"]
    label_font = font(FONT_BOLD, label_size)
    title = str(entry["title"])
    # Ein einzelnes sehr langes Wort ohne Trennzeichen (z. B. Feuerwehrmann)
    # lieber leicht verkleinern als mitten im Wort umbrechen.
    if not any(sep in title for sep in " -_/"):
        while label_size > max(12, style["label"] - 6) and text_len(draw, title, label_font) > label_max_w:
            label_size -= 1
            label_font = font(FONT_BOLD, label_size)
    label_lines = wrap_words(draw, title, label_font, label_max_w, 2)
    draw_text_lines(draw, label_x, y + pad - 4, label_lines, label_font, INK, 1.2)

    # Vorschau
    preview_top = y + pad + style["label"] * 1.2 * 2 + 4
    preview_box = (x + pad, preview_top, x + w - pad, preview_top + style["preview_h"])
    if entry.get("wishlist"):
        rounded_rect(draw, preview_box, 12, fill=PREVIEW_BG, outline=PREVIEW_BORDER, width=2)
        ph_font = font(FONT_BOLD, max(14, style["label"] - 2))
        ph_small = font(FONT_REG, max(12, style["path"]))
        cx = (preview_box[0] + preview_box[2]) / 2
        cy = (preview_box[1] + preview_box[3]) / 2
        draw.text((cx, cy - 16), "Noch kein Bild-Asset", font=ph_font, fill=MUTED, anchor="mm")
        draw.text((cx, cy + 20), "im Code gezeichnet", font=ph_small, fill=MUTED, anchor="mm")
    else:
        draw_preview(canvas, preview_box, entry["primary"])

    text_y = preview_box[3] + 10
    text_max_w = w - 2 * pad

    # Pfad
    path_font = font(FONT_REG, style["path"])
    path_lines = wrap_path(draw, entry["path"], path_font, text_max_w, style["path_lines"])
    bottom_tag_y = y + h - pad - style["tag"]
    max_extra_bottom = bottom_tag_y - 3 * style["extra"] - 4
    cy = draw_text_lines(draw, x + pad, text_y, path_lines, path_font, "#445358", 1.25)

    # Zusatz/Varianten/Notiz
    extra_parts: list[str] = []
    if entry.get("variants"):
        variant_names = ", ".join(entry["variants"])
        extra_parts.append(f"Varianten: {variant_names}")
    if entry.get("note"):
        extra_parts.append(str(entry["note"]))
    if entry.get("extra"):
        extra_parts.append(str(entry["extra"]))
    if extra_parts:
        extra_font = font(FONT_REG, style["extra"])
        extra_text = " · ".join(extra_parts)
        extra_color = WARN if entry.get("note") or entry.get("wishlist") else MUTED
        max_extra_lines = style["extra_lines"]
        if style["cols"] == 2 and style["rows"] == 3 and not entry.get("wishlist"):
            # In großen Karten ist Platz für mehr Variantentext.
            max_extra_lines = max(max_extra_lines, 3)
        lines = wrap_words(draw, extra_text, extra_font, text_max_w, max_extra_lines)
        # Nur zeichnen, wenn nicht mit Tag überlappend.
        available_h = bottom_tag_y - cy - 2
        max_by_height = max(0, int(available_h // (style["extra"] * 1.25)))
        if max_by_height < len(lines):
            lines = lines[:max_by_height]
            if lines and not lines[-1].endswith("…"):
                lines[-1] = lines[-1][:-1] + "…"
        draw_text_lines(draw, x + pad, cy + 2, lines, extra_font, extra_color, 1.25)

    # Tag + Größe
    tag_font = font(FONT_REG, style["tag"])
    size = entry.get("size", (0, 0))
    dimensions = f" · {size[0]}×{size[1]} px" if size and size[0] else ""
    tag_text = str(entry["tag"]) + dimensions
    if text_len(draw, tag_text, tag_font) > text_max_w:
        tag_text = str(entry["tag"])
    tag_color = WARN if entry.get("wishlist") else ACCENT
    draw.text((x + pad, bottom_tag_y), tag_text, font=tag_font, fill=tag_color)


def section_page_count(section: str, entries: list[dict]) -> int:
    if not entries:
        return 0
    style = page_metrics(SECTION_META[section]["style"])
    per_page = style["per_page"]
    return (len(entries) + per_page - 1) // per_page


def draw_footer(canvas: Image.Image, page_no: int, total_pages: int) -> None:
    draw = ImageDraw.Draw(canvas)
    draw.line((CONTENT_X, FOOTER_Y - 10, CONTENT_X + CONTENT_W, FOOTER_Y - 10),
              fill="#DCE2E1", width=2)
    f = font(FONT_REG, 14)
    draw.text((CONTENT_X, FOOTER_Y), f"Fill · Handzeichnungen – offene Assets · Stand {STAND}",
              font=f, fill=MUTED)
    draw.text((CONTENT_X + CONTENT_W, FOOTER_Y), f"Seite {page_no} von {total_pages}",
              font=f, fill=MUTED, anchor="ra")


def draw_section_page(canvas: Image.Image, section: str, entries: list[dict],
                      page_index: int, page_no: int, total_pages: int) -> None:
    meta = SECTION_META[section]
    style = page_metrics(meta["style"])
    set_current_page(page_no)
    draw = ImageDraw.Draw(canvas)

    # Kopfzeile
    title_font = font(FONT_BOLD, 40 if page_index == 0 else 24)
    title_y = 52 if page_index == 0 else 66
    draw.text((CONTENT_X, title_y), meta["title"], font=title_font, fill=INK)
    if page_index == 0:
        draw.text((CONTENT_X + CONTENT_W, title_y + 8), "FILL · HANDZEICHNUNGEN",
                  font=font(FONT_BOLD, 17), fill=ACCENT, anchor="ra")
        desc_font = font(FONT_REG, 18)
        desc_lines = wrap_words(draw, meta["desc"], desc_font, CONTENT_W - 20, 2)
        draw_text_lines(draw, CONTENT_X, 106, desc_lines, desc_font, MUTED, 1.25)
        count_text = f"{len(entries)} Einträge · Fortschritt:  ____ / {len(entries)}"
        draw.text((CONTENT_X + CONTENT_W, 150), count_text,
                  font=font(FONT_REG, 15), fill=MUTED, anchor="ra")
    else:
        draw.text((CONTENT_X + CONTENT_W, title_y + 2), f"Fortsetzung · {len(entries)} Einträge",
                  font=font(FONT_REG, 16), fill=MUTED, anchor="ra")

    per_page = style["per_page"]
    start = page_index * per_page
    page_entries = entries[start:start + per_page]
    cols, rows, gap = style["cols"], style["rows"], style["gap"]
    col_w, row_h = style["col_w"], style["row_h"]
    for idx, entry in enumerate(page_entries):
        c = idx % cols
        r = idx // cols
        x = CONTENT_X + c * (col_w + gap)
        y = CONTENT_TOP + r * (row_h + gap)
        draw_card(canvas, (x, y, col_w, row_h), entry, style)

    draw_footer(canvas, page_no, total_pages)


def draw_front_pages(by_section: OrderedDict[str, list[dict]], present_assets: int,
                     total_items: int, section_pages: dict[str, int],
                     section_starts: dict[str, int], total_pages: int) -> list[Image.Image]:
    pages: list[Image.Image] = []

    # ---- Seite 1: Titel & Hinweise ----
    set_current_page(1)
    page = Image.new("RGB", (PAGE_W, PAGE_H), PAPER)
    draw = ImageDraw.Draw(page)
    draw.text((CONTENT_X, 130), "FILL · SAMMEL-CHECKLISTE", font=font(FONT_BOLD, 24), fill=ACCENT)
    draw.text((CONTENT_X, 190), "Handzeichnungen", font=font(FONT_BOLD, 84), fill=INK)
    draw.text((CONTENT_X, 292), "offene Assets", font=font(FONT_BOLD, 84), fill=ACCENT)
    draw.text((CONTENT_X, 430),
              "Alle aktiven Spielgrafiken ohne handgezeichnete Fassung – zum Ausdrucken,",
              font=font(FONT_REG, 27), fill=INK)
    draw.text((CONTENT_X, 470),
              "Nachzeichnen und Abhaken.",
              font=font(FONT_REG, 27), fill=INK)
    draw.text((CONTENT_X, 540), f"Stand: {STAND}   ·   {total_items} Einträge auf {total_pages} Seiten",
              font=font(FONT_BOLD, 21), fill=MUTED)

    # Kennzahlen-Kasten
    box_y = 630
    rounded_rect(draw, (CONTENT_X, box_y, CONTENT_X + CONTENT_W, box_y + 260), 22,
                 fill="#F4F8F7", outline="#CADAD7", width=2)
    draw.text((CONTENT_X + 34, box_y + 28), "Gesamtfortschritt",
              font=font(FONT_BOLD, 28), fill=INK)
    summary_box = 40
    draw_box_y = box_y + 78
    rounded_rect(draw, (CONTENT_X + 34, draw_box_y, CONTENT_X + 34 + summary_box, draw_box_y + summary_box),
                 5, fill=PAPER, outline=CHECK_BORDER, width=3)
    record_field(CONTENT_X + 34, draw_box_y, summary_box, "summary_assets",
                 "Gesamtfortschritt: alle vorhandenen Assets handgezeichnet")
    draw.text((CONTENT_X + 88, box_y + 82),
              f"_______ / {present_assets}   vorhandene Assets handgezeichnet",
              font=font(FONT_REG, 26), fill=INK)
    draw_box_y2 = box_y + 132
    rounded_rect(draw, (CONTENT_X + 34, draw_box_y2, CONTENT_X + 34 + summary_box, draw_box_y2 + summary_box),
                 5, fill=PAPER, outline=CHECK_BORDER, width=3)
    record_field(CONTENT_X + 34, draw_box_y2, summary_box, "summary_wunschliste",
                 "Gesamtfortschritt: Wunschlisten-Motive ergänzt")
    draw.text((CONTENT_X + 88, box_y + 136),
              "_______ / 3   Wunschlisten-Motive ergänzt",
              font=font(FONT_REG, 26), fill=INK)
    draw.text((CONTENT_X + 34, box_y + 200),
              f"Enthalten: {present_assets} aktive Grafiken + 3 Wunschlisten-Einträge = {total_items} Checklisten-Punkte",
              font=font(FONT_REG, 20), fill=MUTED)

    # Was ist enthalten / nicht enthalten
    y = 960
    draw.text((CONTENT_X, y), "So funktioniert die Liste",
              font=font(FONT_BOLD, 30), fill=INK)
    intro = [
        "Jede Karte zeigt eine Vorschau, den Namen, den aktuellen Dateipfad, Varianten",
        "und die Herkunft (KI/Recraft, eigene Pixelart, eigene Pillow-Grafik).",
        "Das Kästchen oben links antippen/ankreuzen, sobald die handgezeichnete Fassung",
        "vorliegt bzw. eingebaut ist. Auf dem Tablet in einer PDF-App mit Formularfeldern",
        "(z. B. Acrobat, Xodo) ausfüllen und speichern; Fortschrittsfelder stehen auch im Inhalt.",
    ]
    draw_text_lines(draw, CONTENT_X, y + 52, intro, font(FONT_REG, 22), INK, 1.45)

    y = 1210
    draw.text((CONTENT_X, y), "Bereits handgezeichnet – daher nicht in der Liste",
              font=font(FONT_BOLD, 26), fill=INK)
    done_lines = [
        "Herz (Antonino Filippello), Stern, Haus, Zitrone mit Krone, Glühbirne, Lautsprecher,",
        "Wissen-Buch, Lektionen-Buch, Gamepad, Schloss (Hauptmenü), Münze, Tennisball sowie alle 24 Mini-Game-Sprites",
        "(Fill Flight, Lemon Jump, Fill Catcher). Ebenfalls nicht enthalten: der gelieferte",
        "Limonadenstand (Aquarell-Illustration).",
    ]
    draw_text_lines(draw, CONTENT_X, y + 46, done_lines, font(FONT_REG, 21), MUTED, 1.4)

    y = 1450
    draw.text((CONTENT_X, y), "Hinweise zum Umfang", font=font(FONT_BOLD, 26), fill=INK)
    notes = [
        "• Gezählt werden aktive Spielgrafiken unter assets/ – Varianten wie 256/512 px,",
        "  Bleed-Ränder oder Thumbnails sind zu einem Eintrag zusammengefasst.",
        "• Nicht enthalten: Altbestand (assets/alt/), Roh-/Quellbilder (source/), Audio,",
        "  Schriften, Store-Screenshots und 4K-Dokumentationsbilder.",
        "• icon_lemon.png und icon_lock.png sind der Vollständigkeit halber gelistet; als Motiv",
        "  existieren bereits gezeichnete Fassungen (Zitrone mit Krone / großes Schloss).",
        "• Die Avatar-Abschnitte (Bausteine + Presets, 679 Einträge) sind optional und können",
        "  bei Bedarf separat gedruckt werden.",
        "• Die Wunschliste am Ende nennt Motive, die noch gar keine Bilddatei haben.",
    ]
    draw_text_lines(draw, CONTENT_X, y + 48, notes, font(FONT_REG, 21), INK, 1.42)

    draw_footer(page, 1, total_pages)
    pages.append(page)

    # ---- Seite 2: Inhaltsverzeichnis ----
    set_current_page(2)
    toc = Image.new("RGB", (PAGE_W, PAGE_H), PAPER)
    d = ImageDraw.Draw(toc)
    d.text((CONTENT_X, 78), "Inhalt & Fortschritt", font=font(FONT_BOLD, 46), fill=INK)
    d.text((CONTENT_X, 144),
           "Abschnitte, Seitenzahlen und Felder zum Abhaken. Jeder Abschnitt beginnt auf einer neuen Seite.",
           font=font(FONT_REG, 20), fill=MUTED)
    y = 230
    header_font = font(FONT_BOLD, 20)
    d.text((CONTENT_X + 46, y), "Abschnitt", font=header_font, fill=MUTED)
    d.text((CONTENT_X + 980, y), "Einträge", font=header_font, fill=MUTED)
    d.text((CONTENT_X + 1130, y), "Seite", font=header_font, fill=MUTED)
    d.text((CONTENT_X + 1310, y), "Fortschritt", font=header_font, fill=MUTED)
    y += 38
    d.line((CONTENT_X, y, CONTENT_X + CONTENT_W, y), fill="#C9D5D3", width=2)
    y += 14
    row_font = font(FONT_REG, 21)
    row_bold = font(FONT_BOLD, 21)
    toc_box = 38
    row_step = 50
    for section in SECTION_ORDER:
        entries = by_section[section]
        count = len(entries)
        pages_count = section_pages[section]
        start_page = section_starts[section]
        if pages_count > 0:
            page_text = f"S. {start_page}" if pages_count == 1 else f"S. {start_page}–{start_page + pages_count - 1}"
        else:
            page_text = "–"
        # Checkbox (interaktiv)
        rounded_rect(d, (CONTENT_X, y + 4, CONTENT_X + toc_box, y + 4 + toc_box), 5, fill=PAPER,
                     outline=CHECK_BORDER, width=3)
        record_field(CONTENT_X, y + 4, toc_box, f"toc_{section}",
                     f"Abschnitt abhaken: {SECTION_META[section]['title']}")
        ty = y + 8
        d.text((CONTENT_X + 52, ty), SECTION_META[section]["title"], font=row_bold, fill=INK)
        d.text((CONTENT_X + 980, ty), str(count), font=row_font, fill=INK)
        d.text((CONTENT_X + 1130, ty), page_text, font=row_font, fill=INK)
        d.text((CONTENT_X + 1310, ty), f"_____ / {count}", font=row_font, fill=INK)
        y += row_step
        if section in ("bild", "avatar_parts", "avatar_presets", "wishlist"):
            d.line((CONTENT_X, y - 6, CONTENT_X + CONTENT_W, y - 6), fill="#E7ECEB", width=1)
            y += 4
    d.line((CONTENT_X, y, CONTENT_X + CONTENT_W, y), fill="#9FB8B4", width=2)
    y += 14
    d.text((CONTENT_X + 46, y), "Gesamt (vorhandene Spielgrafiken ohne Wunschliste)",
           font=font(FONT_BOLD, 22), fill=INK)
    d.text((CONTENT_X + 980, y), str(present_assets), font=row_bold, fill=INK)
    d.text((CONTENT_X + 1310, y), f"_____ / {present_assets}", font=row_bold, fill=ACCENT)
    y += 40
    d.text((CONTENT_X + 46, y), "Wunschliste (noch im Code gezeichnet)",
           font=font(FONT_REG, 21), fill=MUTED)
    d.text((CONTENT_X + 980, y), "6", font=row_font, fill=MUTED)
    d.text((CONTENT_X + 1310, y), "_____ / 6", font=row_font, fill=MUTED)

    # Kurze Lesehilfe
    y += 100
    d.text((CONTENT_X, y), "Kürzel & Farben", font=font(FONT_BOLD, 25), fill=INK)
    y += 44
    legend = [
        (ACCENT, "KI / Recraft (FAL): mit Recraft erzeugte Kunst-Assets (Fill Art License 1.0)."),
        (ACCENT, "Eigene Pixelart (Aseprite): Pixelart aus dem Projekt, z. B. Bildbibliothek/Avatare."),
        (ACCENT, "Eigene Grafik (Pillow, MIT): deterministisch per Skript gezeichnet."),
        (ACCENT, "KI-Komposition (FAL): aus KI-Basen und eigenen Icons zusammengesetzt (Sticker)."),
        (WARN, "Wunschliste: existiert noch nicht als Datei, wird aktuell im Code gezeichnet."),
    ]
    for color, text in legend:
        d.rectangle((CONTENT_X, y + 9, CONTENT_X + 14, y + 23), fill=color)
        d.text((CONTENT_X + 26, y), text, font=font(FONT_REG, 19), fill=INK)
        y += 34
    d.text((CONTENT_X, 2155),
           "Tipp: Am besten in Farbe drucken und einzelne Abschnitte gezielt über die Seitenzahlen auswählen.",
           font=font(FONT_REG, 19), fill=MUTED)
    draw_footer(toc, 2, total_pages)
    pages.append(toc)
    return pages


def save_interactive_pdf(pages: list[Image.Image], fields_by_page: dict[int, list[dict]],
                         out_path: Path, title: str) -> None:
    """Schreibt die Seiten als A4-PDF mit ausfüllbaren AcroForm-Häkchen.

    Die Häkchen sind normale PDF-Formularfelder (Checkboxen) und bleiben in
    Tablet-PDF-Apps (Acrobat, Xodo, PDF Expert, …) antippbar und speicherbar.
    """
    try:
        from reportlab.pdfgen import canvas as rl_canvas
        from reportlab.lib.colors import HexColor, white
    except ImportError as exc:
        raise SystemExit(
            "reportlab fehlt. Installation: python3 -m pip install --user reportlab"
        ) from exc

    px_to_pt = 72.0 / 200.0
    page_w_pt = PAGE_W * px_to_pt
    page_h_pt = PAGE_H * px_to_pt

    with tempfile.TemporaryDirectory(prefix="fill_checklist_") as tmpdir:
        tmp = Path(tmpdir)
        c = rl_canvas.Canvas(
            str(out_path),
            pagesize=(page_w_pt, page_h_pt),
            pageCompression=1,
        )
        c.setTitle(title)
        c.setAuthor("Fill")
        c.setSubject("Checkliste aller aktiven Spielgrafiken ohne handgezeichnete Fassung")
        for index, page in enumerate(pages):
            page_no = index + 1
            img_path = tmp / f"page_{page_no:02d}.jpg"
            page.save(img_path, "JPEG", quality=80, optimize=False)
            c.drawImage(
                str(img_path), 0, 0,
                width=page_w_pt, height=page_h_pt,
                preserveAspectRatio=False,
                mask=None,
            )
            for field in fields_by_page.get(page_no, []):
                x = field["x"] * px_to_pt
                size = field["size"] * px_to_pt
                y = page_h_pt - (field["y"] + field["size"]) * px_to_pt
                c.acroForm.checkbox(
                    name=field["name"],
                    tooltip=field["tooltip"],
                    x=x, y=y, size=size,
                    checked=False,
                    buttonStyle="check",
                    shape="square",
                    fillColor=white,
                    borderColor=HexColor(CHECK_BORDER),
                    textColor=HexColor("#147A52"),
                    borderWidth=1.1,
                    fieldFlags="",
                    annotationFlags="print",
                    forceBorder=False,
                )
            c.showPage()
        c.save()


def build_pdf(out_path: Path) -> None:
    by_section, present_assets = build_entries()
    section_pages: dict[str, int] = {}
    section_starts: dict[str, int] = {}
    page_cursor = 3  # Seiten 1–2 sind Titel + Inhalt
    for section in SECTION_ORDER:
        count_pages = section_page_count(section, by_section[section])
        section_pages[section] = count_pages
        section_starts[section] = page_cursor if count_pages > 0 else 0
        page_cursor += count_pages
    total_pages = page_cursor - 1
    total_items = sum(len(entries) for entries in by_section.values())

    FIELDS_BY_PAGE.clear()
    field_counter = 0
    for section in SECTION_ORDER:
        for entry in by_section[section]:
            field_counter += 1
            entry["field_name"] = f"asset_{field_counter:04d}"
            entry["field_tooltip"] = f"{SECTION_META[section]['title']}: {entry['title']}"[:240]

    pages = draw_front_pages(by_section, present_assets, total_items, section_pages,
                             section_starts, total_pages)

    page_no = 3
    for section in SECTION_ORDER:
        entries = by_section[section]
        pages_count = section_pages[section]
        for page_index in range(pages_count):
            canvas = Image.new("RGB", (PAGE_W, PAGE_H), PAPER)
            draw_section_page(canvas, section, entries, page_index, page_no, total_pages)
            pages.append(canvas)
            page_no += 1

    # Interaktive PDF speichern (A4 bei 200 dpi, ausfüllbare Formularfelder).
    out_path.parent.mkdir(parents=True, exist_ok=True)
    save_interactive_pdf(pages, FIELDS_BY_PAGE, out_path,
                         title="Fill – Handzeichnungen: offene Assets")
    field_total = sum(len(items) for items in FIELDS_BY_PAGE.values())
    print(f"PDF geschrieben: {out_path} ({total_pages} Seiten, {total_items} Einträge, {field_total} Formularfelder)")
    for section in SECTION_ORDER:
        entries = by_section[section]
        if entries:
            print(f"  {SECTION_META[section]['title']}: {len(entries)} Einträge, "
                  f"{section_pages[section]} Seite(n), ab S. {section_starts[section]}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT,
                        help="Ziel-PDF (Standard: docs/Handzeichnungen_Checkliste.pdf)")
    args = parser.parse_args()
    build_pdf(args.out.resolve())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
