#!/usr/bin/env python3
"""Render contact sheets and a browsable HTML catalog for the avatar set."""

from __future__ import annotations

import json
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent / "assets/ui/profile/avatars"
OUT = ROOT / "catalog"
MANIFEST = ROOT / "manifest.json"


def font(size: int = 11):
    for path in (
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
    ):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default()


def make_sheet(items: list[dict], cols: int, scale: int, out: Path, labels: bool = True) -> None:
    pad = 6
    label_h = 15 if labels else 0
    cell = 64 * scale
    rows = (len(items) + cols - 1) // cols
    width = cols * (cell + pad) + pad
    height = rows * (cell + pad + label_h) + pad
    sheet = Image.new("RGBA", (width, height), (244, 240, 234, 255))
    draw = ImageDraw.Draw(sheet)
    text_font = font(11)
    for i, avatar in enumerate(items):
        image = Image.open(ROOT / avatar["png"]).convert("RGBA").resize((cell, cell), Image.NEAREST)
        x = pad + (i % cols) * (cell + pad)
        y = pad + (i // cols) * (cell + pad + label_h)
        step = 8 * scale
        for yy in range(0, cell, step):
            for xx in range(0, cell, step):
                if ((xx // step) + (yy // step)) % 2 == 0:
                    draw.rectangle([x + xx, y + yy, x + xx + step - 1, y + yy + step - 1], fill=(232, 228, 222, 255))
        sheet.alpha_composite(image, (x, y))
        if labels:
            draw.text((x + 1, y + cell + 1), avatar["id"].replace("avatar_", "#"), fill=(35, 30, 28, 255), font=text_font)
    sheet.save(out)
    print(f"wrote {out} ({width}x{height})")


def main() -> None:
    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    avatars = data["avatars"]
    OUT.mkdir(parents=True, exist_ok=True)

    for index in range(3):
        make_sheet(avatars[index * 100:(index + 1) * 100], 10, 3, OUT / f"contact_{index + 1:02d}.png")
    make_sheet(avatars, 20, 2, OUT / "overview.png", labels=False)
    random.seed(300)
    make_sheet(random.sample(avatars, 24), 6, 5, OUT / "sample_24.png")

    payload = json.dumps(avatars, ensure_ascii=False)
    html = f"""<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Fill Family · Avatar-Katalog</title>
<style>
:root {{
  --ink: #2b2430;
  --muted: #756b67;
  --paper: #f6f1e8;
  --card: #fffdf8;
  --line: #e7ded2;
  --teal: #2f8f8a;
  --coral: #e8694f;
  --gold: #d9ad4a;
}}
* {{ box-sizing: border-box; }}
html {{ background: var(--paper); }}
body {{
  margin: 0;
  color: var(--ink);
  font: 15px/1.45 system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
  background:
    radial-gradient(circle at 10% 0%, #fff8ec 0, transparent 38rem),
    radial-gradient(circle at 90% 5%, #e8f4ee 0, transparent 34rem),
    var(--paper);
}}
header {{ max-width: 1240px; margin: 0 auto; padding: 42px 22px 18px; }}
.eyebrow {{ color: var(--teal); font-weight: 800; letter-spacing: .14em; text-transform: uppercase; font-size: 12px; }}
h1 {{ font-size: clamp(28px, 4vw, 46px); line-height: 1.05; margin: 8px 0 10px; letter-spacing: -.03em; }}
.lede {{ max-width: 760px; color: var(--muted); margin: 0; }}
.lede strong {{ color: var(--ink); }}
.toolbar {{
  position: sticky; top: 0; z-index: 20;
  background: color-mix(in srgb, var(--paper) 86%, transparent);
  backdrop-filter: blur(12px);
  border-bottom: 1px solid var(--line);
}}
.toolbar-inner {{ max-width: 1240px; margin: 0 auto; padding: 12px 22px; display: flex; flex-wrap: wrap; gap: 8px; align-items: center; }}
input, select, button {{
  font: inherit; color: var(--ink); background: var(--card);
  border: 1px solid var(--line); border-radius: 10px; padding: 8px 10px;
}}
input:focus, select:focus, button:focus {{ outline: 2px solid #9fd8cf; outline-offset: 1px; }}
input {{ min-width: 138px; }}
button {{ cursor: pointer; }}
button:hover {{ border-color: #c9b9a8; }}
.count {{ margin-left: auto; color: var(--muted); font-size: 13px; white-space: nowrap; }}
main {{ max-width: 1240px; margin: 0 auto; padding: 18px 22px 70px; }}
.grid {{ display: grid; grid-template-columns: repeat(auto-fill, minmax(118px, 1fr)); gap: 12px; }}
.card {{
  appearance: none; border: 1px solid var(--line); border-radius: 14px; background: var(--card);
  padding: 8px; text-align: center; cursor: pointer; transition: transform .12s ease, box-shadow .12s ease;
  display: flex; flex-direction: column; align-items: center; gap: 5px; color: inherit;
}}
.card:hover {{ transform: translateY(-2px); box-shadow: 0 8px 18px #3d2b1f14; border-color: #d4c4b1; }}
.thumb {{
  width: 100%; aspect-ratio: 1; display: grid; place-items: center; border-radius: 10px;
  background-color: #ece6dc;
  background-image: linear-gradient(45deg, #e4ddd2 25%, transparent 25%), linear-gradient(-45deg, #e4ddd2 25%, transparent 25%), linear-gradient(45deg, transparent 75%, #e4ddd2 75%), linear-gradient(-45deg, transparent 75%, #e4ddd2 75%);
  background-size: 12px 12px; background-position: 0 0, 0 6px, 6px -6px, -6px 0;
}}
.thumb img {{ width: 86%; height: 86%; object-fit: contain; image-rendering: pixelated; }}
.id {{ font-size: 11px; font-weight: 800; letter-spacing: .04em; color: var(--muted); }}
.meta {{ font-size: 10px; color: var(--muted); line-height: 1.2; }}
.hidden {{ display: none !important; }}
.empty {{ padding: 60px 10px; text-align: center; color: var(--muted); }}
.note {{ max-width: 1240px; margin: 12px auto 0; padding: 0 22px; color: var(--muted); font-size: 12px; }}
.note a {{ color: var(--teal); }}
.lightbox {{
  position: fixed; inset: 0; z-index: 50; display: none; place-items: center; padding: 22px;
  background: #241b1acc; backdrop-filter: blur(6px);
}}
.lightbox.open {{ display: grid; }}
.lightbox-card {{
  width: min(760px, 100%); background: var(--card); border-radius: 22px; padding: 18px;
  box-shadow: 0 30px 80px #0005; display: grid; grid-template-columns: 280px 1fr; gap: 18px; align-items: center;
}}
.lightbox-image {{ width: 100%; aspect-ratio: 1; display: grid; place-items: center; border-radius: 16px; background-color: #ece6dc; background-image: linear-gradient(45deg, #e4ddd2 25%, transparent 25%), linear-gradient(-45deg, #e4ddd2 25%, transparent 25%), linear-gradient(45deg, transparent 75%, #e4ddd2 75%), linear-gradient(-45deg, transparent 75%, #e4ddd2 75%); background-size: 18px 18px; background-position: 0 0, 0 9px, 9px -9px, -9px 0; }}
.lightbox-image img {{ width: 88%; height: 88%; image-rendering: pixelated; }}
.lightbox h2 {{ margin: 0 0 8px; font-size: 26px; }}
.badges {{ display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 12px; }}
.badge {{ border: 1px solid var(--line); background: #faf5ec; color: var(--muted); border-radius: 999px; padding: 3px 9px; font-size: 12px; }}
.badge.gender {{ color: #fff; background: var(--teal); border-color: transparent; }}
dl {{ display: grid; grid-template-columns: 120px 1fr; gap: 5px 12px; margin: 0; font-size: 13px; }}
dt {{ color: var(--muted); }}
dd {{ margin: 0; font-weight: 600; }}
.lightbox-actions {{ display: flex; gap: 8px; flex-wrap: wrap; margin-top: 14px; }}
.lightbox-actions button {{ background: #f4ede2; }}
.close {{ position: absolute; top: 16px; right: 20px; width: 42px; height: 42px; border-radius: 50%; background: #fffdf8; font-size: 22px; line-height: 1; }}
@media (max-width: 640px) {{
  .lightbox-card {{ grid-template-columns: 1fr; max-height: 92vh; overflow: auto; }}
  .lightbox-image {{ max-width: 260px; margin: 0 auto; }}
  .count {{ width: 100%; margin-left: 0; }}
}}
</style>
</head>
<body>
<header>
  <div class="eyebrow">Fill Family · Asset-Katalog</div>
  <h1>300 Avatare</h1>
  <p class="lede"><strong>64 × 64 px, 7 Ebenen, 300 Unikate.</strong> 150 männlich, 150 weiblich · 12 Frisuren · 10 Haarfarben · 8 Hauttöne · 10 Accessoires · 8 Outfits · 4 Hintergründe. Jeder Avatar ist eine eigene, geschichtete <code>.aseprite</code>-Datei.</p>
</header>
<div class="toolbar">
  <div class="toolbar-inner">
    <input id="search" type="search" placeholder="ID suchen …" aria-label="ID suchen">
    <select id="gender" aria-label="Geschlecht"><option value="">Alle</option><option value="m">männlich</option><option value="f">weiblich</option></select>
    <select id="style" aria-label="Frisur"><option value="">Alle Frisuren</option></select>
    <select id="accessory" aria-label="Accessoire"><option value="">Alle Accessoires</option></select>
    <select id="skin" aria-label="Hautton"><option value="">Alle Hauttöne</option></select>
    <select id="hair" aria-label="Haarfarbe"><option value="">Alle Haarfarben</option></select>
    <button id="reset" type="button">Zurücksetzen</button>
    <span class="count" id="count"></span>
  </div>
</div>
<main>
  <div class="grid" id="grid"></div>
  <div class="empty hidden" id="empty">Kein Avatar passt zu den Filtern.</div>
</main>
<p class="note">Katalogansicht, noch nicht in die Spiel-UI eingebunden. Metadaten: <a href="manifest.json">manifest.json</a> · Kontaktbögen: <a href="catalog/contact_01.png">01</a>, <a href="catalog/contact_02.png">02</a>, <a href="catalog/contact_03.png">03</a>.</p>
<div class="lightbox" id="lightbox" role="dialog" aria-modal="true" aria-label="Avatar-Details">
  <button class="close" id="close" aria-label="Schließen">×</button>
  <div class="lightbox-card">
    <div class="lightbox-image"><img id="lb-img" alt=""></div>
    <div>
      <h2 id="lb-title"></h2>
      <div class="badges" id="lb-badges"></div>
      <dl id="lb-meta"></dl>
      <div class="lightbox-actions">
        <button id="prev" type="button">← Vorheriger</button>
        <button id="next" type="button">Nächster →</button>
      </div>
    </div>
  </div>
</div>
<script>
const AVATARS = {payload};
const STYLE_LABELS = {{crop:"Crop",sidepart:"Side Part",bob:"Bob",long:"Long",wavy:"Wavy",ponytail:"High Ponytail",lowpony:"Low Ponytail",braids:"Braids",bun:"Bun",spacebuns:"Space Buns",afro:"Afro",pixie:"Pixie"}};
const DESC = {{
  gender: {{m:"männlich", f:"weiblich"}},
  style: STYLE_LABELS,
  accessory: {{none:"ohne",glasses_round:"Runde Brille",glasses_square:"Eckige Brille",beanie:"Beanie",beret:"Béret",bow:"Schleife",headphones:"Kopfhörer",cap:"Cap",flower:"Blumen-Clip",stars:"Stern-Clips"}},
  skin: {{porcelain:"Porzellan",fair:"Hell",light:"Licht",tan:"Tan",olive:"Oliv",brown:"Braun",deep:"Dunkel",rich:"Tief"}},
  hair: {{black:"Schwarz",darkbrown:"Dunkelbraun",brown:"Braun",auburn:"Kastanie",blonde:"Blond",platinum:"Platin",ginger:"Ingwer",teal:"Petrol",lavender:"Lavendel",pink:"Pink"}},
  outfit: {{coral:"T-Shirt · Koralle",teal:"Hoodie · Petrol",mustard:"Pullover · Senf",denim:"Latzhose · Denim",leaf:"Poloshirt · Grün",grape:"Cardigan · Traube",rose:"Jacke · Rosé",navy:"Tunika · Marine"}},
  bg: {{cream:"Creme",mint:"Minze",sky:"Himmel",peach:"Pfirsich"}},
  eye: {{brown:"Braun",hazel:"Hasel",green:"Grün",blue:"Blau",gray:"Grau"}},
  face: {{smile:"Lächeln",open:"Offen",neutral:"Neutral",freckles:"Sommersprossen"}}
}};
const $ = (s) => document.querySelector(s);
const grid = $("#grid"), empty = $("#empty"), count = $("#count");
const state = {{q:"", gender:"", style:"", accessory:"", skin:"", hair:""}};
let filtered = AVATARS.slice(), lightboxIndex = 0;

function fillSelect(id, values, labels) {{
  const el = document.getElementById(id);
  for (const value of values) {{
    const option = document.createElement("option");
    option.value = value;
    option.textContent = labels[value] || value;
    el.appendChild(option);
  }}
}}
fillSelect("style", [...new Set(AVATARS.map(a => a.hair_style))], DESC.style);
fillSelect("accessory", [...new Set(AVATARS.map(a => a.accessory))], DESC.accessory);
fillSelect("skin", [...new Set(AVATARS.map(a => a.skin))], DESC.skin);
fillSelect("hair", [...new Set(AVATARS.map(a => a.hair_color))], DESC.hair);

function apply() {{
  filtered = AVATARS.filter(a => {{
    return (!state.q || a.id.includes(state.q)) &&
      (!state.gender || a.gender === state.gender) &&
      (!state.style || a.hair_style === state.style) &&
      (!state.accessory || a.accessory === state.accessory) &&
      (!state.skin || a.skin === state.skin) &&
      (!state.hair || a.hair_color === state.hair);
  }});
  grid.innerHTML = filtered.map((a, i) => `
    <button class="card" data-i="${{i}}" type="button" aria-label="Avatar ${{a.id}}">
      <span class="thumb"><img loading="lazy" src="${{a.png}}" alt="${{a.id}}"></span>
      <span class="id">${{a.id.replace("avatar_", "#")}}</span>
      <span class="meta">${{DESC.style[a.hair_style]}} · ${{DESC.accessory[a.accessory]}}</span>
    </button>`).join("");
  count.textContent = `${{filtered.length}} / ${{AVATARS.length}} Avatare`;
  empty.classList.toggle("hidden", filtered.length > 0);
}}
grid.addEventListener("click", (event) => {{
  const card = event.target.closest(".card");
  if (!card) return;
  openLightbox(Number(card.dataset.i));
}});

function openLightbox(index) {{
  if (!filtered.length) return;
  lightboxIndex = (index + filtered.length) % filtered.length;
  const a = filtered[lightboxIndex];
  $("#lb-img").src = `${{a.png}}`;
  $("#lb-img").alt = `Avatar ${{a.id}}`;
  $("#lb-title").textContent = `Avatar ${{a.id.replace("avatar_", "#")}}`;
  $("#lb-badges").innerHTML = `<span class="badge gender">${{DESC.gender[a.gender]}}</span><span class="badge">${{DESC.style[a.hair_style]}}</span><span class="badge">${{DESC.accessory[a.accessory]}}</span>`;
  const rows = [
    ["Hautton", DESC.skin[a.skin]],
    ["Haarfarbe", DESC.hair[a.hair_color]],
    ["Outfit", DESC.outfit[a.outfit]],
    ["Augen", DESC.eye[a.eye_color]],
    ["Gesicht", DESC.face[a.face]],
    ["Hintergrund", DESC.bg[a.background]],
    ["Datei", a.png + " · " + a.aseprite],
  ];
  $("#lb-meta").innerHTML = rows.map(([k, v]) => `<dt>${{k}}</dt><dd>${{v}}</dd>`).join("");
  $("#lightbox").classList.add("open");
  document.body.style.overflow = "hidden";
}}
function closeLightbox() {{
  $("#lightbox").classList.remove("open");
  document.body.style.overflow = "";
}}
$("#close").addEventListener("click", closeLightbox);
$("#lightbox").addEventListener("click", (event) => {{ if (event.target === $("#lightbox")) closeLightbox(); }});
$("#prev").addEventListener("click", () => openLightbox(lightboxIndex - 1));
$("#next").addEventListener("click", () => openLightbox(lightboxIndex + 1));
document.addEventListener("keydown", (event) => {{
  if (event.key === "Escape") closeLightbox();
  if (!$("#lightbox").classList.contains("open")) return;
  if (event.key === "ArrowLeft") openLightbox(lightboxIndex - 1);
  if (event.key === "ArrowRight") openLightbox(lightboxIndex + 1);
}});

const search = $("#search");
search.addEventListener("input", () => {{ state.q = search.value.trim().replace("#", ""); apply(); }});
for (const id of ["gender", "style", "accessory", "skin", "hair"]) {{
  document.getElementById(id).addEventListener("change", (event) => {{ state[id] = event.target.value; apply(); }});
}}
$("#reset").addEventListener("click", () => {{
  Object.assign(state, {{q:"", gender:"", style:"", accessory:"", skin:"", hair:""}});
  search.value = "";
  for (const id of ["gender", "style", "accessory", "skin", "hair"]) document.getElementById(id).value = "";
  apply();
}});
apply();
</script>
</body>
</html>
"""
    (ROOT / "index.html").write_text(html, encoding="utf-8")
    (OUT / "index.html").unlink(missing_ok=True)
    print(f"wrote {ROOT / 'index.html'}")


if __name__ == "__main__":
    main()
