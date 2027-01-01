# Lizenz-Audit (Stand 01.01.2027, App 1.0.0)

Technische Prüfung, keine Rechtsberatung.

## Ergebnis

| Bereich | Lizenz | Nachweis |
|---|---|---|
| Quellcode (`src/`, `tools/`, `creator/`, `fdroid/`, Shader) | MIT | `LICENSE` |
| Alle Bilder (Handzeichnungen, Fill, Sticker, Pixelart, Avatare, Wimmel-Szenen, Store-Grafiken, Screenshots) | CC BY-NC-SA 4.0 | `LICENSES/CC-BY-NC-SA-4.0.txt`, `LICENSES/ART-ASSETS.md`, `ASSET_PROVENANCE.md` |
| Motive von Dante Filippello (5 Sticker, seltene Zeituhr) | CC BY-NC-SA 4.0, © 2026 Dante Filippello | `LICENSES/ART-ASSETS.md` |
| Eigene Musik und Sounds | CC BY-NC-SA 4.0 | `LICENSES/MUSIC.md`, `assets/audio/music/LICENSE` |
| Lerninhalte in `data/` | CC BY-NC-SA 4.0 | `LICENSES/CC-BY-NC-SA-4.0.txt` |
| Noto-Schriften | SIL OFL 1.1 | `LICENSES/OFL-1.1.txt` |
| Tierstimmen, Geräusche, Wimmel-Suchgeräusche | CC0 / Public Domain / CC BY / CC BY-SA | `LICENSES/ANIMAL-SOUNDS.md`, `SOUNDS.md`, `WIMMEL_SOUNDS.md` |
| Godot Engine | MIT | `LICENSES/MIT-Godot.txt` |
| Web-TTS: Piper, ONNX Runtime, `fill_tts.js` | MIT | `LICENSES/MIT-Piper.txt`, `MIT-WebTTS.txt` |
| espeak-ng (nur Web-Build) | GPLv3+ | `LICENSES/GPL-3.0.txt`, `LICENSES/SOURCE-OFFER.md` |
| Web-Stimmen | CC0 / CC BY 4.0 | `LICENSES/TTS-VOICES.md` |

- Android-APK (inkl. F-Droid): ohne Piper/espeak-ng, nutzt System-TTS, keine
  GPL-Bestandteile. Web-Build: Code „MIT + GPLv3 (espeak-ng)“;
  `FILL_NO_PIPER=1 tools/build_web.sh` erzeugt einen Build ohne GPL.
- Die Assets sind nicht kommerziell nutzbar (NC). Fill ist deshalb nicht
  vollständig freie Software; der Quellcode ist offen (MIT). F-Droid:
  Anti-Feature **NonFreeAssets** (`fdroid/org.fill.learning.yml`).
- Keine Fremdbilder; alle Bilder sind eigene Handzeichnungen, eigene
  Pixelart oder im Code bzw. mit Pillow gezeichnet. Die Generator-Skripte
  sind Code (MIT), die erzeugten Bilder CC BY-NC-SA 4.0.
- In der App: Elternbereich → „Über Fill & Lizenzen“ zeigt alle Lizenztexte
  (`src/core_ui/CreditsView.gd`).

## Wie geprüft wird

- `tools/run_checks.sh` bündelt die Prüfungen, u. a.
  `tools/check_repo_hygiene.py` (keine Secrets, Build-Artefakte oder großen
  Binärdateien im Repo, `.gitignore`-Regeln), `tools/check_docs_sync.py`,
  `tools/check_animal_sounds.py`, `tools/validate_wimmel.py`,
  `tools/check_brands.py` (Marken-Check) und `tools/check_credits.gd`
  (Lizenz-Bildschirm).
- `export_presets.cfg` schließt per Exportfilter u. a.
  `assets/scan/*`, `assets/mascot/source/*`, `assets/ui/stickers/source/*`,
  `assets/tts/*`, `tools/*`, `music_source/*`, `beispiel bilder/*` und
  `bug screenshots/*` aus; `assets/ui/source/`, `assets/wimmel/source/`,
  `store/` und `docs/` sind per `.gdignore` nicht im Build.

## Offen

- Markenrecherche für „Fill“ (EU/DE) vor kommerzieller Veröffentlichung.
- Android-System-TTS auf einem echten Gerät testen.
