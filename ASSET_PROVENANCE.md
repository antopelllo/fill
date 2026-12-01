# Herkunftsnachweis für Medien und Inhalte

Dieses Dokument bestätigt, dass alle in Fill enthaltenen Grafiken, Texte und
Klänge eigenständig erstellt wurden oder aus Quellen mit eindeutig freier Lizenz
stammen. Es ergänzt `LICENSE` und `LICENSE_AUDIT.md`.

**Stand:** 01.12.2026

## 1. Übersicht

| Kategorie | Pfad | Herkunft | Nachweis |
|---|---|---|---|
| Maskottchen „Fill“ | `assets/mascot/` | eigene Pixelart | `.aseprite`-Quelldateien |
| UI-Symbole | `assets/ui/*.png` | eigene Pixelart | `.aseprite`-Quelldateien |
| Bildbibliothek | `assets/ui/pictures/`, `assets/ui/animals/` | eigene Pixelart | `.aseprite`-Quelldateien, `data/picture_index.json` |
| An-die-richtige-Stelle-Boards | `assets/ui/place/` | eigene Illustrationen | `tools/generate_place_assets.py` (deterministisch, ohne Fremdmaterial) |
| Fächer-Kacheln | `assets/ui/subjects/` | eigene Pixelart | `.aseprite`-Quelldateien |
| App-Icon | `assets/ui/icon_app.aseprite` | eigene Pixelart | `.aseprite`-Quelle, PNG-Export |
| Schriften | `assets/fonts/` | Noto-Projekt | SIL OFL 1.1, `LICENSES/OFL-1.1.txt` |
| Lehrplan-Aufgaben | `data/lessons/*.json` | eigene Formulierungen | Git-Historie, `CONTENT_PLAN.md` |
| Lernpfad-Generator | `src/subjects/fill_math/MathGenerator.gd` | eigener Code | Quellcode |
| Soundeffekte | `src/autoload/SFXManager.gd` | prozedural erzeugt | Quellcode, keine Samples |
| Tierstimmen | `assets/audio/animals/` | BigSoundBank (12× CC0), Wikimedia Commons (2× CC0, 1× Public Domain, 1× CC BY 3.0, 1× CC BY 4.0) | Quell-URL, Urheber und Lizenz pro Datei in `LICENSES/ANIMAL-SOUNDS.md` und `data/animal_sounds.json` |
| Musik | – | nicht enthalten | – |
| Sprachausgabe | `assets/tts/web/`, `tools/fetch_piper.sh` | Fremdkomponenten | `LICENSES/`, `THIRD-PARTY-NOTICES.md` |
| Referenzbilder | `beispiel bilder/`, `bug screenshots/` | Moodboards/Screenshots | **nicht** Teil der App, per `.gitignore` und Exportfilter ausgeschlossen |

> **Hinweis Pinguin (29.11.2026):** `assets/ui/animals/pinguin.png` wurde in
> Aseprite neu gezeichnet (10-Farben-Palette, `.aseprite`-Quelle daneben). Als
> Vorlage diente ein PixelLab-Entwurf; dieser ist nicht Bestandteil der
> Auslieferung.
>
> **Hinweis Fächer-Icons (29.11.2026):** Die sechs Kachelbilder unter
> `assets/ui/subjects/` wurden in Aseprite neu gezeichnet (140×140 px,
> 70×70-Quellen, einheitliche Palette). `subject_base.aseprite` ist die leere
> Vorlage und wird nicht ausgeliefert.
>
> **Hinweis place_parts (29.11.2026):** Alle Boards und Puzzle-Teile unter
> `assets/ui/place/` sind eigene, mit `tools/generate_place_assets.py` aus
> geometrischen Formen erzeugte Illustrationen. Es wurden keine externen
> Bilder, Vorlagen oder KI-Bildgeneratoren verwendet. Das Skript ist die
> reproduzierbare Quelle; die PNGs werden bei Bedarf neu erzeugt.
>
> **Hinweis Essen-Bibliothek (01.12.2026):** 16 neue Obst- und Gemüsemotive
> unter `assets/ui/pictures/essen/` – Kirsche, Pfirsich, Zitrone, Paprika,
> Aubergine, Ananas, Kiwi, Mais, Gurke, Brokkoli, Zwiebel, Kürbis,
> Radieschen, Himbeere, Heidelbeere und Pflaume. Alle Motive sind eigene,
> mit `tools/generate_essen_assets.py` deterministisch aus geometrischen
> Formen und der gemeinsamen Fill-Palette gezeichnete Pixelart (96×96 px,
> transparenter Hintergrund). Zu jedem PNG liegt eine `.aseprite`-Quelle mit
> eigener Palette. Es wurden keine externen Bilder, Vorlagen oder
> KI-Bildgeneratoren verwendet.

## 2. Erklärung

> Ich bestätige, dass die oben als „eigene Pixelart“, „eigene Formulierungen“
> oder „eigener Code“ gekennzeichneten Inhalte von mir bzw. im Auftrag des
> Projekts erstellt wurden und keine Rechte Dritter verletzen. Die
> Referenzbilder unter `beispiel bilder/` und `bug screenshots/` sind nicht
> Bestandteil der App-Auslieferung. Fremdkomponenten sind in
> `THIRD-PARTY-NOTICES.md` und `LICENSES/` vollständig aufgeführt.

| Feld | Eintrag |
|---|---|
| Name | ______________________________ |
| Rolle | ______________________________ |
| Ort, Datum | ______________________________ |
| Unterschrift | ______________________________ |

## 3. Prüfungen vor Veröffentlichung

- [ ] Quellen für alle ausgelieferten PNGs vorhanden
      (`tools/validate_lessons.py` prüft die JSON-Inhalte, nicht die Bilder).
      Die `place_parts`-Boards/Teile sind über
      `tools/generate_place_assets.py` reproduzierbar; alle übrigen Bilder
      benötigen eine `.aseprite`-Quelle.
      **Stand 25.11.2026:** 23 PNGs ohne `.aseprite`-Quelle, u. a.
      `icon_target`, `icon_bulb`, `icon_app_192`, die drei Minigame-Karten
      sowie je ein Teil der Medien-/Forschen-Bilder. Vor einer
      Veröffentlichung Quelle nachziehen oder die Herkunft anders belegen.
- [ ] `python3 tools/check_brands.py` meldet 0 Treffer.
- [ ] `LICENSES/` und `THIRD-PARTY-NOTICES.md` liegen in jeder Auslieferung.
- [ ] Tierstimmen: `LICENSES/ANIMAL-SOUNDS.md` ist in jeder Auslieferung
      enthalten und im Elternbereich unter **Über Fill & Lizenzen** lesbar
      (CC-BY-Namensnennung für Affe und Schwein).
- [ ] In der App unter **Elternbereich → Über Fill & Lizenzen** sind alle
      Lizenztexte lesbar.
- [ ] Erklärung in Abschnitt 2 ausgefüllt und im Repository abgelegt.
