# Musik

## Lern-Musik: „Fill's Lernzeit“

`fill_study_loop.ogg` ist der ruhige Hintergrund-Loop für Fill.

- **Titel:** Fill's Lernzeit
- **Tempo:** 80 BPM, 4/4, C-Dur
- **Länge:** 72 s (24 Takte), nahtlos loopbar
- **Aufbau:** Intro (4 Takte) → ruhiger Groove (8) → volleler Groove (8) →
  Ausklang (4)
- **Instrumente:** Rhodes, E-Bass, Marimba, warme Fläche, leise Kick/Snare/
  Hi-Hats/Shaker, dezente Vinyl-Textur und synthetischer Raum
- **Lizenz:** MIT (eigene, vollständig synthetische Produktion; keine fremden
  Samples). Lizenztext: `LICENSES/MUSIC.md` und `assets/audio/music/LICENSE`;
  Copyright (c) 2026 Fill contributors. Die OGG-Datei trägt zusätzlich
  `title`, `artist`, `license=MIT` und `copyright` als Vorbis-Kommentare.
- **Lautstärke:** −16,7 LUFS integriert, −1,1 dBFS True Peak (OGG-Messung)

Der Loop wird über `src/autoload/MusicManager.gd` gestartet und über
`settings.music_volume` im Elternbereich unter **Ton → Musik** geregelt.
Die App mischt ihn zusätzlich etwa 9 dB leiser als die Effekt-Spur.

## Neu erzeugen

```bash
python3 -m pip install --user numpy scipy soundfile imageio-ffmpeg
PYTHONPATH="$HOME/.local/lib/python3.12/site-packages" \
  python3 tools/generate_study_music.py
```

Das Skript schreibt:

- `assets/audio/music/fill_study_loop.ogg` für die App
- `music_source/fill_study_loop.mid` als bearbeitbares Arrangement (z. B. für
  Ardour)

Die OGG-Datei wird über ffmpeg/libvorbis kodiert; libsndfile kann in manchen
Umgebungen kein OGG schreiben. Ohne `ffmpeg` im PATH hilft
`pip install imageio-ffmpeg`, das Skript findet den mitgelieferten Encoder
automatisch. Mit `FFMPEG=/pfad/zu/ffmpeg` lässt sich ein eigener Encoder
setzen.

## Bearbeiten in Ardour

1. `music_source/fill_study_loop.mid` in Ardour importieren.
2. Tempo 80 BPM und 4/4 einstellen; die Komposition ist 24 Takte lang.
3. Für einen Loop die Region auf 24 Takte kürzen. Die MIDI-Spur enthält keine
   Effekte, keinen Mix und keine Vinyl-Textur.
4. Alternativ die fertige OGG-Datei als Audiospur importieren und nur den Mix
   nachbearbeiten.

## Mini-Game-Musik

Drei eigene, nahtlos loopbare Stücke für die Mini-Games, alle −16,0 LUFS
integriert und True Peak ≤ −1 dBFS:

| Datei | Spiel | Tempo / Takt | Länge | Besetzung |
|---|---|---|---|---|
| `minigame_flight_loop.ogg` | Fill Flight | 120 BPM, 16 Takte, D-Dur | 32,0 s | Drums, Bass, Kalimba, Pad, Flöte, Glockenspiel |
| `minigame_jump_loop.ogg` | Lemon Jump | 126 BPM, 24 Takte, G-Dur | 45,7 s | Drums, Tuba, Ukulele, Marimba, Pad, Glockenspiel |
| `minigame_catcher_loop.ogg` | Fill Catcher | 112 BPM, 20 Takte, F-Dur | 42,9 s | Drums, Bass, Rhodes, Clavinet, Brass-Stabs, Flöte, Glockenspiel |

- **Wiedergabe:** `MusicManager.play_track("flight" | "jump" | "catcher")`
  beim Betreten eines Mini-Games; im `_exit_tree` schaltet das Spiel zurück
  auf `"study"` (Lern-Loop). Lautstärke und Eltern-Regler **Ton → Musik**
  gelten für alle Tracks gemeinsam.
- **Produktion mit Ardour:** Der Generator `tools/generate_minigame_audio.py`
  rendert die Einzelspuren (Stems) synthetisch und baut daraus echte
  Ardour-9-Projekte (Flatpak `org.ardour.Ardour`) mit Fadern, Master-Gain
  und Stem-Summe. Der Mix wird über `ardour9-export` exportiert und mit
  ffmpeg/libvorbis als OGG kodiert. Die bearbeitbaren Ardour-Projekte liegen
  unter `~/FillAudioArdour` (per `FILL_ARDOUR_DIR` änderbar, nicht im Repo).
- **Soundeffekte:** 20 kurze `mg_*.ogg`-Sounds liegen unter
  `assets/audio/minigames/`; Aufbau, Liste und Ardour-Pipeline stehen in
  `assets/audio/minigames/README.md`.
- **Reproduktion:** benötigt `numpy`, `scipy`, `soundfile` sowie `ffmpeg`
  (oder `imageio-ffmpeg`) und Ardour 9 als Flatpak:

  ```bash
  python3 -m pip install --user numpy scipy soundfile imageio-ffmpeg
  python3 tools/generate_minigame_audio.py            # Musik + SFX
  python3 tools/generate_minigame_audio.py --only sfx # nur Soundeffekte
  python3 tools/generate_minigame_audio.py --only music
  ```

- **Lizenz:** MIT, Copyright (c) 2026 Fill contributors; keine fremden
  Samples. Lizenztext: `LICENSES/MUSIC.md` und `assets/audio/music/LICENSE`.
