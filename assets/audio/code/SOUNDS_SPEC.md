# FillCode-Töne – Steckbrief

Eigene, vollständig synthetische Töne für den Programmier-Abschnitt (FillCode).
Keine fremden Samples. Lizenz: **MIT** (`LICENSES/MUSIC.md`).

**Erzeugung:** `tools/generate_code_audio.py` rendert jeden Ton mit NumPy/SciPy,
importiert ihn als Stem in ein Ardour-9-Projekt (Flatpak `org.ardour.Ardour`,
Projekte unter `~/FillAudioArdour/CodeSFX`), exportiert mit `ardour9-export`
und kodiert mit ffmpeg zu OGG Vorbis (mono, 44,1 kHz, q5).

```bash
PYTHONPATH=<ordner mit numpy scipy soundfile imageio-ffmpeg> python3 tools/generate_code_audio.py
python3 tools/generate_code_audio.py --check        # Dateien gegen diesen Steckbrief prüfen
```

**Vorgaben:** mono, 44,1 kHz, ≤ 1,6 s, Spitze ≤ −1 dBFS, ähnliche Grundlautheit
(RMS ≈ −19 dBFS, leise Töne wie Schritt/Klick bewusst darunter), Stille am
Anfang ≤ 10 ms.

`SFXManager` lädt Namen mit `code_`-Präfix aus `assets/audio/code/`.
`SFXManager.play_code(name, fallback, fallback_db)` spielt bei fehlender Datei
einen eingebauten Ersatzton.

| Datei | Länge | Einsatz |
|---|---|---|
| `code_step.ogg` | 0,10 s | weicher Schritt auf Gras (leise) |
| `code_turn.ogg` | 0,15 s | kurzes „Wusch“ beim Drehen |
| `code_bump.ogg` | 0,20 s | gedämpftes „Plopp“ an Busch, Fels, Rand |
| `code_splash.ogg` | 0,30 s | kleiner Spritzer im Teich |
| `code_ice.ogg` | 0,25 s | Eisstein wird gelegt, Eis klirrt |
| `code_slide.ogg` | 0,30 s | Rutschen über Eis |
| `code_jump.ogg` | 0,25 s | „Boing“ beim Sprung |
| `code_lemon_1…5.ogg` | 0,15 s | „Pling“ je Zitrone, Tonleiter C-D-E-G-A aufwärts |
| `code_goal.ogg` | 1,05 s | fröhlicher Jingle bei gelöstem Level |
| `code_block_place.ogg` | 0,06 s | Klick beim Ablegen eines Blocks |
| `code_block_remove.ogg` | 0,08 s | weiches „Pff“ beim Löschen/Zurück |
| `code_hint.ogg` | 0,30 s | heller Glöckchen-Ton für die Hilfe |
| `code_bonus.ogg` | 1,50 s | Fanfare für den Münz-Bonus |
| `code_fox.ogg` | 0,20 s | kurzes Fuchs-Kläffen (Winterwelt, Block 5) |
