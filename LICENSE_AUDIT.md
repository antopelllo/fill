# Lizenz-, Marken- und TTS-Audit (Stand 13.12.2026)

Ziel: FOSS-Veröffentlichung des Codes (F-Droid, itch.io, Play Store) ohne
GPL-Infektion, mit transparenten Medienlizenzen und einer hochwertigen, frei
verwendbaren Sprachausgabe. Der Quellcode und die eigene Lern-Musik bleiben
MIT; die mit Recraft erstellten Kunst-Assets stehen unter der separaten
Fill Art License 1.0.
Dies ist eine technische Prüfung, keine Rechtsberatung.

## 1. Ergebnis in Kurzform

| Bereich | Status |
|---|---|
| Quellcode + eigene Pixelart + eigene Handzeichnungen + eigene Lern-Musik | MIT (`LICENSE`, `LICENSES/ART-ASSETS.md`; Musik: `LICENSES/MUSIC.md`) |
| Recraft-Kunst-Assets | Fill Art License 1.0 (`LICENSES/FILL-ART-LICENSE-1.0.txt`); Dateiliste `LICENSES/ART-ASSETS.md` |
| Gelieferte Aquarelle | separate Freigabe des Projektauftraggebers erforderlich (`ASSET_PROVENANCE.md`) |
| Standard-Builds (Web/Android) | keine GPL-Binaries; dokumentierte Recraft-/Client-Assets (keine undokumentierten Fremdbilder) |
| Schriften | Noto, SIL OFL 1.1, Lizenz + Copyright in `LICENSES/` und APK/Web |
| Bilder | eigene Pixelart und Handzeichnungen (MIT), Recraft-Assets (FAL 1.0), gelieferte Aquarelle (Client-Freigabe erforderlich); Quellen in `ASSET_PROVENANCE.md` und `LICENSES/ART-ASSETS.md` |
| Audio | Lern-Musik und Mini-Game-Musik/-Sounds: eigene Produktionen unter MIT (`LICENSES/MUSIC.md`; Mini-Game-Audio mit Ardour gemischt/exportiert); Tierstimmen: 17 freie Aufnahmen (14× CC0, 1× PD, 2× CC BY); Geräusche: 18× CC0; Wimmel-Suchgeräusche: 16 neue (13× CC0, 2× CC BY-SA, 1× PD) + 9 CC0-Wiederverwendungen (`LICENSES/WIMMEL_SOUNDS.md`); übrige SFX prozedural (`SFXManager.gd`) |
| Mini-Game-Name | „Flappy Fill“ → **„Fill Flight“** (Code, UI, Pfade, Save-Key) |
| Marken-Check | `tools/check_brands.py`: 0 Treffer |
| TTS | Web: Piper fest eingebaut (GPLv3 mit Quellenangebot); Android: System-TTS ohne GPL; Linux: Piper optional |
| Credits in der App | Elternbereich → „Über Fill & Lizenzen“ (Version + alle Lizenztexte) |

## 2. GPL-vs.-MIT-Trennung

GPLv3+-Komponenten (espeak-ng) sind **im Web-Release fest eingebaut**; die
Android-APK enthält sie **nicht** (System-TTS). Die Linux-Nutzung ist optional.
Der Web-Release erfüllt die GPLv3-Pflichten mit `LICENSES/GPL-3.0.txt` und
`LICENSES/SOURCE-OFFER.md` (im Build als `SOURCE-OFFER.md`).

| Komponente | Lizenz | Im Repo? | Web-Build | Android-Build |
|---|---|---|---|---|
| Fill-Code, eigene Pixelart, eigene Handzeichnungen | MIT | ja | ja | ja |
| Eigene Musik („Fill's Lernzeit“, drei Mini-Game-Loops, `mg_*`- und `code_*`-Sounds) | MIT | ja | ja | ja |
| Recraft-Kunst-Assets | Fill Art License 1.0 (kein KI-Training) | ja | ja | ja |
| Gelieferte Aquarelle | separate Client-Freigabe erforderlich | ja | ja | ja |
| Godot Engine | MIT | Build-Tool | ja (Lizenz) | ja (Lizenz) |
| Noto-Schriften | OFL 1.1 | ja | ja (Lizenz) | ja (Lizenz) |
| `fill_tts.js` (ONNX Web, piper-wasm, piper-tts-web) | MIT | ja | ja (MIT) | nein |
| Piper-Engine | MIT | nein (Paket) | ja | nein |
| espeak-ng (`libespeak-ng`, `espeak-ng-data`, `piper_phonemize.wasm`) | GPLv3+ | nein (Paket) | **ja** | nein |
| ONNX Runtime | MIT | nein (Paket) | ja | nein |
| Stimme Deutsch Web (`de_DE-thorsten-medium`) | Datensatz CC0, Stimmen-Repo MIT | nein (Paket) | ja | nein |
| Stimme Englisch Web (`en_GB-cori-medium`) | Hi-Fi TTS **CC BY 4.0** (NVIDIA), Cori Samuel; Stimmen-Repo MIT | nein (Paket) | ja | nein |
| Stimmen Linux High (`de_DE-thorsten-high`, `en_GB-cori-high`) | CC0 / LibriVox public domain, Stimmen-Repo MIT | nein (Paket) | nein | nein |

Prüfungen an den Artefakten:

- Web: `tts-assets/` enthält `fill_tts.js`, Piper-WASM, ONNX Runtime und die
  beiden Medium-Stimmen; `SOURCE-OFFER.md`, `LICENSES/` und die
  Cori-medium-Namensnennung (`LICENSES/TTS-VOICES.md`) liegen im Build. PCK
  ohne `res://assets/tts` (die Linux-Binaries bleiben draußen).
- Android/F-Droid: keine Piper-/ONNX-Dateien; `assets/LICENSES/*` + Notices
  enthalten; keine Referenzbilder; System-TTS.
- Der Web-Release ist „MIT + GPLv3 (espeak-ng)“; `FILL_NO_PIPER=1` erzeugt
  einen rein permissiven Web-Build.

## 3. Medien- und Font-Audit

- `assets/fonts/`: Noto Sans, Noto Sans Math, Noto Sans Symbols 2 – OFL 1.1.
  Volltext `LICENSES/OFL-1.1.txt` (mit Noto-Copyright); zusätzlich
  `assets/fonts/LICENSE-NotoSans.txt`.
- `assets/ui/`, `assets/ui/animals/`: 96/128/192/512-px-Pixelart mit
  `.aseprite`-Quellen, soweit vorhanden (offene Quellen siehe Abschnitt 7),
  MIT. `assets/mascot/` enthält die verbliebene Wasserfarben-Fill-Serie
  (256/512 px) inklusive `.aseprite`-Arbeitsquellen; diese sind aus den
  Recraft-Posen abgeleitet und stehen unter der Fill Art License 1.0. Die
  drei Posen `fill_cheer`, `fill_idle` und `fill_back` (samt `hd/`), ihre
  Originale unter `assets/mascot/source/*_drawn_original.png` und die
  Home-Standard-Pose `assets/ui/home/fill_standard_drawn.png` sind seit
  22.12.2026 eigene Handzeichnungen des Projektauftraggebers unter MIT; die
  früheren Recraft-Fassungen liegen unter `assets/alt/mascot/` bzw.
  `assets/alt/ui/home/`. Die früheren Pixelart-Posen sind nur noch in der
  Git-Historie.
  `icon_app_192.png` ist die 192-px-Exportversion von `icon_app.aseprite`.
- Die vier von **Dante Filippello** handgezeichneten Sticker-Motive
  (`assets/ui/source/laptop_sticker_drawn_original.png`,
  `box_sticker_drawn_original.png`, `sonne_sticker_drawn_original.png`,
  `tippi_drawn_original.png`; Originale aus `assets/scan/scan0005`) stehen
  unter **MIT**, Copyright (c) 2026 Dante Filippello. Sie sind in den
  Sticker-PNGs `set_code_k0`, `set_code_k2`–`k4`, `mastery_code`,
  `code_stars_k1`–`k4`, `set_medien_k0`, `set_sach_k1` und `set_sach_k4`
  verarbeitet; die Sticker-Kompositionen selbst bleiben wegen der
  Recraft-Rahmen FAL-1.0-Mischkompositionen (`ASSET_PROVENANCE.md`,
  Hinweis 22.12.2026; `LICENSES/ART-ASSETS.md`, Abschnitte 2.5 und 4).
- `assets/audio/`: Lern-Musik „Fill's Lernzeit“ sowie die drei
  Mini-Game-Loops, 21 `mg_*`- und 18 `code_*`-Soundeffekte als eigene synthetische
  Produktionen unter MIT (`assets/audio/music/`, `assets/audio/minigames/`,
  `assets/audio/code/`,
  `LICENSES/MUSIC.md`, `assets/audio/music/LICENSE`; Mini-Game-Audio mit
  Ardour 9 gemischt/exportiert); Tierstimmen mit freien
  Lizenzen (`assets/audio/animals/`, 17 Dateien; Quellen und Urheber in
  `LICENSES/ANIMAL-SOUNDS.md`) und Geräusche (`assets/audio/sounds/`, 18
  Dateien, alle CC0; Quellen in `LICENSES/SOUNDS.md`). Für die Wimmel-Hörsuche
  kommen 16 neue Dateien unter `assets/audio/wimmel/` hinzu (13× BigSoundBank
  CC0, 2× Wikimedia Commons CC BY-SA 3.0/4.0 mit Namensnennung und
  Bearbeitungshinweis, 1× Public Domain) sowie 9 wiederverwendete
  CC0-Tierstimmen/-Geräusche; vollständige Tabelle in
  `LICENSES/WIMMEL_SOUNDS.md`. Alle übrigen Sounds werden prozedural erzeugt.
  Keine NC-/ND-Aufnahmen; die zwei CC-BY-SA-Dateien stehen unter derselben
  SA-Lizenz wie ihre Originale.
- `beispiel bilder/` (Gemini-Mockups) und `bug screenshots/`: keine App-Assets;
  per `.gitignore` und Exportfilter ausgeschlossen.
- **Aquarell- und Fill-Assets (10.12.2026, aktualisiert 22.12.2026):** Der
  Limonadenstand wurde vom Projektauftraggeber geliefert; die sieben
  Fill-Posen wurden mit Recraft aus der gelieferten Wasserfarben-Referenz
  erzeugt und per `remove_background` freigestellt. Seit 22.12.2026 sind
  `fill_cheer`, `fill_idle` und `fill_back` (inkl. HD und Home-Cheer-Pose)
  durch eigene Handzeichnungen unter MIT ersetzt; die übrigen Posen bleiben
  bis zum Ersatz unter FAL. Home-Bühne, Holzschild-Rahmen, Pflanzen-Bühnen der
  Führerschein-Reise, Zertifikat-Embleme, Knotenbasen und Zertifikatspapiere
  sind Recraft-Assets; der Reise-Weg wurde mit Recraft `image_edit` direkt in
  die Bühnen gemalt. Die Knotenkurve wird mit Pillow aus den weißen Strichen
  extrahiert.
  Herkunft, Modelle und Credits stehen in `ASSET_PROVENANCE.md`; die
  Dateiliste und Lizenz in `LICENSES/ART-ASSETS.md`.
  Die Recraft-Assets stehen unter der **Fill Art License 1.0** (Nutzung,
  Bearbeitung, Weitergabe und kommerzielle Nutzung erlaubt; kein
  KI-Training). Die vom Auftraggeber gelieferten Aquarelle (Limonadenstand,
  Wasserfarben-Referenz) sind davon ausgenommen, bis die separate
  schriftliche Freigabe vorliegt.
- Lehrtexte/Aufgaben: eigene Formulierungen. Marken-Scan siehe unten.

Die Bestätigung der Eigenproduktion für die als MIT gekennzeichneten Inhalte
bleibt erforderlich; die `.aseprite`-Quellen der Pixelart, die
Aquarell-Referenzen und die dokumentierte Recraft-Herkunft dienen als
Nachweis. Für die FAL-Assets sind die Basic-Rechnung und die
Generierungsdaten in `ASSET_PROVENANCE.md` der Nachweis. Die Vorlage für die
Erklärung steht in `ASSET_PROVENANCE.md`.

## 4. Marken und Namen

- Mini-Game umbenannt: **Fill Flight** (vorher Flappy Fill). Geändert:
  `src/minigames/fill_flight/` (Ordner, Szene, Skript), `MinigameHub.gd`
  (ID/Title/Scene), `MainMenu.tscn` (Tooltip), `ParentDashboard.tscn` (Hinweis),
  Save-Key `highscores.fill_flight` inkl. Migration von `flappy_fill`.
- Der alte Name steht nur noch als Migrationsschlüssel in
  `SaveManager._migrate_data()` und als historischer Hinweis in den Notices.
- `python3 tools/check_brands.py` prüft `data/` und UI-Skripte/Szenen gegen eine
  Markenliste (Lego, Minecraft, Nutella, Pokémon, …): 0 Treffer. „apple“ in
  FillEnglish ist die Frucht.
- Nicht geprüft: eine Markenrecherche für „Fill“ selbst. Vor einer
  kommerziellen Veröffentlichung empfohlen.

## 5. TTS-Routing

| Plattform | Standard | Optional |
|---|---|---|
| Linux | `spd-say` | Piper (Thorsten de, Cori en) aus `user://piper` / `res://assets/tts/piper` |
| Web | Web Speech API (`speechSynthesis`) | Piper-WASM (im itch-Build; bei aktivierter neuronaler Stimme zuerst Piper Medium, Browser-Stimme als Fallback) |
| Android | System-TTS (`DisplayServer.tts_*`) | – |
| Ohne Stimme | Hinweis „Vorlesen nicht verfügbar – lies den Text“, Texthervorhebung + SFX | – |

Piper wird beim ersten Start automatisch aktiviert, wenn das Paket vorhanden
ist (`settings.neural_voice_initialized`); danach gilt der Schalter im
Elternbereich (`settings.neural_voice_enabled`). Der itch.io-Web-Build enthält
das Paket mit den Medium-Stimmen (ca. 247 MB); `FILL_NO_PIPER=1` erzeugt die
permissive Variante (ca. 42 MB).

## 6. Verifikation

```bash
python3 tools/validate_lessons.py     # 0 Fehler
python3 tools/check_brands.py         # 0 Treffer
godot --headless --path . --script res://tools/check_credits.gd
godot --headless --path . --script res://tools/check_math.gd
godot --headless --path . --editor --quit
FILL_WEB_VOICE=medium tools/build_web.sh  # itch-Web mit Piper Medium (GPLv3)
FILL_NO_PIPER=1 tools/build_web.sh        # permissiver Web-Build
```

Geprüft: Save-Migration (`flappy_fill` → `fill_flight`), TTS-Erststart,
TTS-Fallback (Hinweis sichtbar), Web-Build mit Piper + Quellenangebot,
Android-/F-Droid-APK ohne GPL und ohne Referenzbilder. Der Credits-Screen
listet MIT, Fill Art License 1.0 und die Kunst-Asset-Herkunft.

## 7. Offene Punkte

1. „Fill“-Markenrecherche (EU/DE) vor kommerzieller Veröffentlichung;
   Suchlinks und Nizza-Klassen in `RELEASE.md` §5.
2. Test der Android-System-TTS auf einem echten Gerät (Web-Piper im
   Desktop-Chromium geprüft: DE 63.532 B, EN 83.500 B, 0 Fehler).
   Piper auf Android bräuchte sherpa-onnx (Apache-2.0) oder einen Port.
3. ~~Lizenz-/Credits-Bildschirm in der App~~ – umgesetzt: Elternbereich →
   „Über Fill & Lizenzen“, geprüft mit `tools/check_credits.gd`.
4. `ASSET_PROVENANCE.md` ausfüllen und unterschreiben; die schriftliche
   Freigabe des Auftraggebers für Limonadenstand und Wasserfarben-Referenz
   einholen. Ohne Freigabe bleiben diese Assets von der FAL ausgenommen.
5. F-Droid: Im RFP/MR die Trennung „Code MIT, Kunst-Assets FAL 1.0“ nennen.
   Die FAL ist keine OSI-Lizenz; F-Droid erlaubt für Artwork less restrictive
   Lizenzen, solange die Weitergabe möglich ist. Bei Ablehnung bleibt nur
   Ersetzen oder ein Build ohne die KI-Assets.
