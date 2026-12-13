# Profil-Avatare · Baukasten + Preset-Set

Der Avatar wird im Spiel **aus modularen Teilen selbst zusammengestellt**:
Geschlecht, Hautton, Frisur, Haarfarbe, Augenfarbe, Gesicht, Outfit,
Accessoire und Hintergrund. Alle Teile sind 64 × 64 px, pixelgenau
aufeinander ausgerichtet und werden zur Laufzeit zusammengesetzt.

Zusätzlich liegen **300 fertige Preset-Avatare** als Referenz, für alte
Spielstände und als browsbarer Katalog bei.

## Baukasten

| Merkmal | Optionen |
|---|---|
| Geschlecht | 2 (Mädchen, Junge) |
| Hauttöne | 8 |
| Frisuren | 12 |
| Haarfarben | 10 |
| Augenfarben | 5 |
| Gesichter | 4 (Lächeln, offen, neutral, Sommersprossen) |
| Outfits | 8 |
| Accessoires | 10 (inkl. „ohne“) |
| Hintergründe | 4 |

Das ergibt **über 10 Millionen Kombinationen**. Hüte und Kopfhörer
lassen sich nicht mit `bun`, `spacebuns`, `afro` oder `ponytail`
kombinieren; der Editor deaktiviert diese Optionen automatisch.

### Bausteine

- **Kopf:** `parts/head/<geschlecht>_<hautton>.png`
- **Körper:** `parts/body/<hautton>.png`
- **Gesicht:** `parts/face/base_<geschlecht>_<hautton>_<gesicht>.png`,
  `brows_<geschlecht>_<haarfarbe>.png`,
  `eyes_<geschlecht>_<augenfarbe>.png`
- **Haar:** `parts/hair/<frisur>_<haarfarbe>_back.png` und `_front.png`
- **Outfit:** `parts/outfit/<outfit>.png`
- **Accessoire:** `parts/accessory/<accessoire>.png`
- **Hintergrund:** `parts/background/<hintergrund>.png`

Die Reihenfolge beim Zusammensetzen ist:
`background → hair_back → body → outfit → head → face_base → brows →
eyes → hair_front → accessory`.

## Preset-Set (300 Avatare)

| Merkmal | Verteilung |
|---|---|
| Avatare gesamt | **300** |
| Männlich / weiblich | 150 / 150 |
| Frisuren | 12 × 25 |
| Haarfarben | 10 × 30 |
| Hauttöne | 8 (37–38 pro Ton) |
| Outfits | 8 (37–38 pro Outfit) |
| Accessoires | 10 × 30 (inkl. „ohne“) |
| Hintergründe | 4 × 75 |
| Augenfarben | 5 × 60 |
| Gesichter | 4 × 75 |

Jeder Preset-Avatar liegt als PNG und als geschichtete
`.aseprite`-Datei mit den Ebenen `background`, `hair_back`, `body`,
`head`, `face`, `hair_front`, `accessory` vor.

### Katalog

`index.html` direkt im Browser öffnen: 300 Kacheln, Filter nach
Geschlecht, Frisur, Accessoire, Hautton und Haarfarbe, Detailansicht mit
allen Metadaten. Die Kontaktbögen unter `catalog/` zeigen das Set als
PNG-Übersicht.

## Ordnerstruktur

```
assets/ui/profile/avatars/
├── index.html          browsbarer Preset-Katalog
├── parts/              379 modulare Bausteine
│   ├── background/     4
│   ├── body/           8
│   ├── outfit/         8
│   ├── head/           16
│   ├── face/           94 (64 Bases, 20 Brauen, 10 Augen)
│   ├── hair/           240 (12 × 10 × back/front)
│   └── accessory/      9
├── png/                300 × avatar_001.png … avatar_300.png
├── aseprite/           300 × avatar_001.aseprite … avatar_300.aseprite
├── catalog/            Kontaktbögen
└── manifest.json       Preset-IDs, Merkmale und Verteilungen
```

## Qualitätsregeln

- **Eine gemeinsame Anatomie:** 64 × 64 px, Kopf y = 14–41, Augen
  y = 26–30, Nase y = 32, Mund y = 36–38, Hals x = 29–35,
  Schultern ab y = 46, Hintergrundkreis um (32, 32) mit Radius 30,4.
- **Pixelgenau:** ausschließlich ganzzahlige Koordinaten, 1-px-Outline,
  keine Kantenglättung, keine halbtransparenten Pixel (Alpha nur 0/255).
- **Konsistente Palette:** gemeinsame Ink-Farbe `#2a2230`, acht
  Hauttöne, zehn Haarfarben, acht Outfit-Farben, vier Hintergründe.
- **Keine Fremdassets:** alle Pixel sind im Generator
  `tools/generate_avatars.lua` definiert. Kein Recraft, keine
  KI-Bildgenerierung.

## Automatische Prüfung

- 300 PNGs, jeweils **64 × 64 RGBA**, Alpha nur `0` oder `255`
- **300 eindeutige SHA-256-Hashes** (keine Dubletten)
- 300 `.aseprite`-Dateien mit **7 Ebenen**, korrekten Namen und
  64 × 64-Cels; `tools/validate_avatars.lua`: **0 Fehler**
- **379 Bausteine** mit 64 × 64 RGBA und binärem Alpha
- vollständige Baustein-Abdeckung für alle gültigen Kombinationen
- 300 eindeutige Preset-Merkmalskombinationen
- keine unerlaubten Hut-/Kopfhörer-Kombinationen

Prüfbefehle:

```bash
python3 tools/check_avatars.py
aseprite -b --script tools/validate_avatars.lua
```

Der Builder-Test läuft headless:

```bash
FILL_SAVE_DIR=/tmp/fill-avatar-test \
  godot --headless --path . res://tools/test_avatar_builder.tscn
```

## Neu generieren

Voraussetzung: Aseprite 1.3.x (getestet mit 1.3.18.6).

```bash
# 300 Preset-Avatare + manifest.json
aseprite -b --script tools/generate_avatars.lua

# 379 modulare Bausteine
AVATAR_MODE=parts aseprite -b --script tools/generate_avatars.lua

# Godot-Katalogdaten aus manifest.json
python3 tools/generate_avatar_data.py

# Kontaktbögen + HTML-Katalog
python3 tools/generate_avatar_catalog.py
```

Der Generator ist deterministisch (Park-Miller-PRNG, fester Seed). Ein
erneuter Lauf erzeugt exakt dieselben Assets.

## Aseprite-MCP

Der in `~/.config/opencode/config.json` eingetragene Aseprite-MCP war in
dieser Arbeitssitzung nicht als Tool verbunden. Die Avatare und Bausteine
wurden deshalb direkt mit der installierten Aseprite-CLI und Lua-Skripten
erzeugt – mit derselben Aseprite-Engine, denselben Ebenen und echten
`.aseprite`-Dateien. Es wurde kein Recraft verwendet.

## Integration

- `src/data/AvatarComposer.gd` setzt die Bausteine zur Laufzeit zu einem
  `Texture2D` zusammen und cached die letzten 64 Kombinationen.
- `src/data/AvatarCatalog.gd` wird aus `manifest.json` erzeugt und liefert
  deutsche Labels, Farben und die Preset-Metadaten.
- `ProfileSetup` ist der Avatar-Editor: Kategorien „Körper“, „Haare“,
  „Gesicht“, „Kleidung“, Live-Vorschau, „Zufällig“ und „Zurücksetzen“.
- `SaveManager` speichert die freie Konfiguration als `avatar_config`;
  bestehende Preset-IDs (`avatar_###`) und die drei klassischen Avatare
  (`girl`, `boy`, `neutral`) bleiben kompatibel.
- `HomeView` und `MainMenu` rendern das Profilbild über
  `AvatarComposer.texture_for_profile()`.

Neue Profile starten mit `avatar_001`, das im Editor als frei editierbare
Konfiguration geöffnet wird. Beim Speichern wird daraus ein eigener
`custom`-Avatar.

Beim Godot-Import wurden für alle PNGs `.import`-Dateien angelegt.
