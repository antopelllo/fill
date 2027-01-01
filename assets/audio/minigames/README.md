# Mini-Game-Sounds

Eigene, vollständig synthetische Soundeffekte für **Fill Flight**,
**Lemon Jump** und **Fill Catcher**. Keine fremden Samples. Erzeugt mit
`tools/generate_minigame_audio.py`, in Ardour 9 gemischt/exportiert und als
OGG Vorbis (44,1 kHz, Stereo, q5) kodiert.

Die Dateien liegen bewusst unter `res://assets/audio/minigames/`, damit sie
die allgemeinen Built-in-Töne (`click`, `pop`, `success` …) für Lektionen und
UI nicht überschreiben. `SFXManager` sucht zuerst in diesem Ordner.

| Datei | Einsatz | Länge |
|---|---|---|
| `mg_countdown.ogg` | Countdown 3 · 2 · 1 (alle Mini-Games) | 0,15 s |
| `mg_go.ogg` | Countdown „Los!“ | 0,72 s |
| `mg_flap.ogg` | Fill Flight: Flügelschlag/Tipp | 0,20 s |
| `mg_pipe.ogg` | Fill Flight: Röhre durchflogen | 0,24 s |
| `mg_lemon.ogg` | Fill Flight: Bonuszitrone | 0,24 s |
| `mg_jump.ogg` | Lemon Jump: Abpraller | 0,27 s |
| `mg_spring.ogg` | Lemon Jump: Federplattform | 0,56 s |
| `mg_break.ogg` | Lemon Jump: zerbrechende Plattform | 0,38 s |
| `mg_fall.ogg` | Lemon Jump: Sturz | 0,60 s |
| `mg_star.ogg` | Lemon Jump: Sammelstern | 0,38 s |
| `mg_perfect.ogg` | Lemon Jump: Perfekt-Landung | 0,45 s |
| `mg_milestone.ogg` | Lemon Jump: Meilenstein | 0,95 s |
| `mg_catch_lemon.ogg` | Fill Catcher: Zitrone gefangen | 0,18 s |
| `mg_catch_star.ogg` | Fill Catcher: Stern gefangen | 0,22 s |
| `mg_coin.ogg` | Fill Catcher: Münze gefangen | 0,34 s |
| `mg_golden.ogg` | Fill Catcher: goldene Zitrone | 0,85 s |
| `mg_hit.ogg` | Fill Catcher/Fill Flight: Treffer | 0,32 s |
| `mg_error.ogg` | Fill Catcher: letztes Leben verloren | 0,58 s |
| `mg_fever.ogg` | Fill Catcher: Fieber-Modus | 0,82 s |
| `mg_fanfare.ogg` | Fill Catcher: Zeit-um-Fanfare | 1,55 s |
| `mg_time.ogg` | Fill Catcher: Zeituhr (+2 s) / seltene Uhr (+10 s) | 0,55 s |

- **Lautstärke:** über `SFXManager.set_volume()` (`settings.sfx_volume`),
  wie alle Systemtöne. Spitzenpegel ca. −3 bis −5 dBFS.
- **Lizenz:** CC BY-NC-SA 4.0, © 2026-2027 Antonino Filippello; Lizenztext
  in `LICENSES/MUSIC.md` und `assets/audio/music/LICENSE`. Der Generator ist
  MIT.
- **Neu erzeugen:** siehe `assets/audio/music/README.md` (Abschnitt
  Mini-Game-Musik & -Sounds) bzw. `tools/generate_minigame_audio.py`.
