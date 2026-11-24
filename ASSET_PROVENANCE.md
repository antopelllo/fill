# Herkunftsnachweis für Medien und Inhalte

Dieses Dokument bestätigt, dass alle in Fill enthaltenen Grafiken, Texte und
Klänge eigenständig erstellt wurden oder aus Quellen mit eindeutig freier Lizenz
stammen. Es ergänzt `LICENSE` und `LICENSE_AUDIT.md`.

**Stand:** 24.11.2026

## 1. Übersicht

| Kategorie | Pfad | Herkunft | Nachweis |
|---|---|---|---|
| Maskottchen „Fill“ | `assets/mascot/` | eigene Pixelart | `.aseprite`-Quelldateien |
| UI-Symbole | `assets/ui/*.png` | eigene Pixelart | `.aseprite`-Quelldateien |
| Bildbibliothek | `assets/ui/pictures/`, `assets/ui/animals/` | eigene Pixelart | `.aseprite`-Quelldateien, `data/picture_index.json` |
| Fächer-Kacheln | `assets/ui/subjects/` | eigene Pixelart | `.aseprite`-Quelldateien |
| App-Icon | `assets/ui/icon_app.aseprite` | eigene Pixelart | `.aseprite`-Quelle, PNG-Export |
| Schriften | `assets/fonts/` | Noto-Projekt | SIL OFL 1.1, `LICENSES/OFL-1.1.txt` |
| Lehrplan-Aufgaben | `data/lessons/*.json` | eigene Formulierungen | Git-Historie, `CONTENT_PLAN.md` |
| Lernpfad-Generator | `src/subjects/fill_math/MathGenerator.gd` | eigener Code | Quellcode |
| Soundeffekte | `src/autoload/SFXManager.gd` | prozedural erzeugt | Quellcode, keine Samples |
| Musik | – | nicht enthalten | `assets/audio/` ist leer |
| Sprachausgabe | `assets/tts/web/`, `tools/fetch_piper.sh` | Fremdkomponenten | `LICENSES/`, `THIRD-PARTY-NOTICES.md` |
| Referenzbilder | `beispiel bilder/`, `bug screenshots/` | Moodboards/Screenshots | **nicht** Teil der App, per `.gitignore` und Exportfilter ausgeschlossen |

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

- [ ] `.aseprite`-Quellen für alle ausgelieferten PNGs vorhanden
      (`tools/validate_lessons.py` prüft die JSON-Inhalte, nicht die Bilder).
- [ ] `python3 tools/check_brands.py` meldet 0 Treffer.
- [ ] `LICENSES/` und `THIRD-PARTY-NOTICES.md` liegen in jeder Auslieferung.
- [ ] In der App unter **Elternbereich → Über Fill & Lizenzen** sind alle
      Lizenztexte lesbar.
- [ ] Erklärung in Abschnitt 2 ausgefüllt und im Repository abgelegt.
