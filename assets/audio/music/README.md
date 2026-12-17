# Lern-Musik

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
