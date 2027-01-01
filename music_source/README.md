# Musik-Quellen

Hier liegen bearbeitbare Musik-Quellen. Die App nutzt nur die fertigen
Audiodateien aus `assets/audio/`.

## `fill_study_loop.mid`

- 80 BPM, 4/4, 24 Takte (72 s musikalische Länge)
- 7 Spuren: Rhodes, Bass, Marimba, Pad, Drums (GM, Kanal 10), Glocke und
  ein Conductor-Track
- gedacht für den Import in Ardour, Reaper, FL Studio oder andere DAWs
- keine Mix-Effekte, keine Samples, keine Vinyl-Textur

Erzeugt von `tools/generate_study_music.py`; Details:
`assets/audio/music/README.md`.

## Mini-Game-Musik & -Sounds

Die drei Mini-Game-Loops (`minigame_flight_loop.ogg`,
`minigame_jump_loop.ogg`, `minigame_catcher_loop.ogg`) und die 20
Soundeffekte unter `assets/audio/minigames/` werden von
`tools/generate_minigame_audio.py` vollständig synthetisch erzeugt und in
echten Ardour-9-Projekten gemischt und exportiert. Die bearbeitbaren
Ardour-Projekte mit Stems, Fadern und Master-Gain liegen standardmäßig unter
`~/FillAudioArdour` (per `FILL_ARDOUR_DIR` änderbar) und werden nicht ins
Repository gelegt. Details: `assets/audio/music/README.md` und
`assets/audio/minigames/README.md`.

**Lizenz:** CC BY-NC-SA 4.0, © 2026-2027 Antonino Filippello. Volltext:
`LICENSES/MUSIC.md` und `assets/audio/music/LICENSE`.
