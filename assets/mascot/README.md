# Fill-Maskottchen

Elf handgezeichnete Posen von Antonino Filippello, gescannt und
digitalisiert. Lizenz: **CC BY-NC-SA 4.0** (© 2026-2027 Antonino Filippello).

## Posen

| Datei | Verwendung |
|---|---|
| `fill_wave.png` | Begrüßung, Lektionsleiste, Klassenwahl, Profil, Credits, Elternbereich |
| `fill_cheer.png` | Erfolg, Belohnung, Ergebnis-Overlay, FillCode, Mini-Games |
| `fill_idle.png` | neutrale Pose in FillCode, Lernreport, Generator-Kachel im Elternbereich |
| `fill_back.png` | Rückansicht in FillCode (Fill schaut nach Norden) |
| `fill_sad.png` | Fehler, Ergebnis-Overlay, Mini-Game-Ende |
| `fill_point.png` | Zeige-/Erklär-Pose |
| `fill_thinking.png` | FillCode, PIN-/Eltern-Dialoge, Lernreport, Wimmelwelt, „Bald verfügbar“ |
| `fill_catch.png` | Fill Catcher: Fänger-Pose mit Korb |
| `fill_flight.png` | Fill Flight: Flugpose mit Jetpack |
| `fill_run_side.png` | Lemon Jump: Seitenlauf (für links/rechts gespiegelt) |
| `fill_jump_side.png` | Lemon Jump: Sprungpose |

Alle Posen: 256×256 px, transparent. `hd/` enthält 512×512-px-Fassungen von
`fill_cheer`, `fill_idle`, `fill_back`, `fill_wave`, `fill_sad`,
`fill_point` und `fill_thinking`. Die Standard-Pose für das Hauptmenü liegt
als `assets/ui/home/fill_standard_drawn.png`.

## Registrierung

- Füße auf einer gemeinsamen Grundlinie, horizontal zentriert, transparenter
  Rand; Alpha-Werte unter 8 auf 0.
- Charakterposen: 240 px Inhaltshöhe, 8 px unterer Rand (512 px: 19 px).
- Mini-Game-Posen (`fill_flight`, `fill_run_side`, `fill_jump_side`): 232 px
  Inhaltshöhe, 12 px unterer Rand.
- Import mit Mipmaps; die Fill-Nodes nutzen
  `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.

## Quellen

- `source/*_drawn_original.png`: freigestellte Vollauflösungen (per
  `.gdignore` nicht im Build).
- Aufbereitung: auf Alphakanal-Inhalt zuschneiden, per Lanczos
  (premultipliziert) verkleinern, wie oben registrieren.
- Die Scans liegen lokal unter `assets/scan/` (gitignoriert).
