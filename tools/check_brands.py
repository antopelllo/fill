#!/usr/bin/env python3
"""Prüft Inhalte und UI-Texte auf geschützte Markennamen."""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TERMS = [
    "lego", "duplo", "playmobil", "minecraft", "roblox", "fortnite",
    "pokemon", "pokémon", "super mario", "mario kart", "mario", "sonic",
    "zelda", "peppa", "paw patrol", "disney", "frozen", "star wars",
    "harry potter", "barbie", "hot wheels", "hello kitty", "nutella",
    "milka", "haribo", "coca-cola", "coca cola", "fanta", "pringles",
    "mcdonald", "burger king", "nintendo", "playstation", "xbox",
    "iphone", "ipad", "samsung", "youtube", "tiktok", "whatsapp",
    "instagram", "netflix", "spotify", "nike", "adidas", "tesla",
    "flappy",
]
ALLOW = {"apple", "apples"}  # Obst, keine Marke
PATTERN = re.compile(r"\b(" + "|".join(re.escape(t) for t in TERMS) + r")\b", re.IGNORECASE)

FILES: list[Path] = []
FILES += sorted((ROOT / "data").rglob("*.json"))
for pattern in ("src/**/*.gd", "src/**/*.tscn"):
    FILES += sorted(ROOT.glob(pattern))

hits = 0
for path in FILES:
    try:
        text = path.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        continue
    for line_no, line in enumerate(text.splitlines(), 1):
        for match in PATTERN.finditer(line):
            word = match.group(1).lower()
            if word in ALLOW:
                continue
            print(f"{path.relative_to(ROOT)}:{line_no}: {match.group(0)}")
            hits += 1

if hits:
    print(f"{hits} Marken-Treffer gefunden.")
    sys.exit(1)
print(f"Marken-Check ok ({len(FILES)} Dateien).")
