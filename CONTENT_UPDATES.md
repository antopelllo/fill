# Content-Updates ohne App-Update

Fill hat keine Internet-Berechtigung. Neue oder korrigierte Aufgaben kommen
deshalb als **Content-Pakete**: reine JSON-Dateien, die im Elternbereich
importiert werden. Es wird kein Code ausgeführt und nichts hochgeladen.

## 1. Welcher Weg?

| Änderung | Weg | App-Update? |
|---|---|---|
| neue oder korrigierte Aufgaben | Content-Paket (GitHub-Release) | nein |
| einzelne Eltern/Lehrkräfte | Aufgaben-Generator oder HTML-Creator | nein |
| Code, UI, neue Bilder/Töne, Engine | App-Release (`docs/RELEASE_GUIDE.md`) | ja |
| beides | erst App-Release, dann Paket mit `min_app_version` | ja |

Der Grundbestand bleibt in `data/lessons/`, damit die App nach der
Installation vollständig ist. Pakete können keine Bilder mitbringen; neue
Bilddateien brauchen ein App-Release.

## 2. Paketformat (`fill.contentpack`, Version 1)

```json
{
  "format": "fill.contentpack",
  "format_version": 1,
  "pack_id": "deutsch-k2-2026-11",
  "title": "Deutsch Klasse 2 – November 2026",
  "version": "2026.11.1",
  "author": "Fill-Team",
  "language": "de",
  "created_at": "2026-11-24T12:00:00",
  "min_app_version": "1.0.0",
  "sections": [
    {
      "subject": "fill_deutsch",
      "grade": 2,
      "section": {
        "id": "de_k2_s03",
        "title": "Herbstwörter",
        "type": "mixed",
        "tasks": [
          {"id": "de_k2_s03_t01", "type": "choice", "prompt": "Welches Wort ist richtig?",
           "choices": ["Blatt", "Blat"], "answer": "Blatt"}
        ]
      }
    }
  ]
}
```

Regeln:

- `pack_id`: eindeutig, höchstens 64 Zeichen, nur `A-Z a-z 0-9 . _ -`.
- `version`: frei, z. B. `2026.11.1`; gleiche `pack_id` mit neuer Version
  ersetzt das installierte Paket.
- `min_app_version`: ältere Apps lehnen das Paket mit Hinweis ab.
- `sections[]`: je `subject`, `grade` (0–4) und ein vollständiger Abschnitt im
  Lesson-Schema (`ARCHITECTURE.md` §6).
- Fächer: `fill_deutsch`, `fill_english`, `fill_sachunterricht`,
  `fill_medienkompetenz`, `fill_math`, `fill_code`. Englisch beginnt in
  Klasse 1. `tools/build_content_pack.py` lehnt derzeit auch Code in
  Klasse 0 ab, die App selbst akzeptiert es.
- Aufgabentypen: alle aus `ContentPacks.SUPPORTED_TASK_TYPES`, auch
  `place_parts`, `puzzle`, `code` und `wimmel`. Referenzierte Bilder müssen
  im App-Paket liegen (`res://…`).
- Grenzen: 2 MB, 100 Abschnitte, 50 Aufgaben pro Abschnitt, 5000 Aufgaben
  insgesamt. Nur JSON, keine Pfade außerhalb des Pakets.
- Abschnitts- und Aufgaben-IDs müssen im Paket eindeutig sein.

**Neue ID** → Abschnitt wird angehängt. **Bestehende ID** → Abschnitt wird
ersetzt (Content-Patch); Reihenfolge und Fortschrittsindizes bleiben gleich.

### Wimmel-Aufgaben

Ein Paket darf `type: "wimmel"` enthalten, wenn das Szenenbild aus dem
App-Paket kommt (`res://assets/wimmel/…`). Eigene Bilder aus der
Wimmel-Werkstatt werden stattdessen als **`.fillwimmel`** (ZIP mit
`manifest.json` + `scene.png`) weitergegeben; der Import validiert Aufgabe und
Bild und kodiert das Bild neu (`src/minigames/wimmel/WimmelPack.gd`).

## 3. Paket erstellen

### A. Aus dem Repo (Spec + Builder)

1. Inhalt in `data/lessons/<fach>_k<stufe>.json` bearbeiten und prüfen:
   `python3 tools/validate_lessons.py` (0 Fehler).
2. Spec anlegen unter `data/content_packs/<pack_id>.json` (Vorlage:
   `data/content_packs/example_spec.json`):
   ```json
   {
     "pack_id": "deutsch-k2-2026-11",
     "title": "Deutsch Klasse 2 – November 2026",
     "version": "2026.11.1",
     "author": "Fill-Team",
     "language": "de",
     "min_app_version": "1.0.0",
     "sections": [
       {"file": "data/lessons/deutsch_k2.json", "id": "de_k2_s03"},
       {"file": "data/lessons/deutsch_k2.json", "id": "de_k2_s04", "title": "Neuer Titel"}
     ]
   }
   ```
   Alternativ kann dort ein fertiges Paket (`"format": "fill.contentpack"`)
   liegen; es wird dann unverändert übernommen.
3. Bauen und prüfen:
   ```bash
   tools/release_content_pack.sh data/content_packs/<pack_id>.json
   ```
   Das Skript ruft `validate_lessons.py` auf, baut
   `build/packs/<pack_id>-<version>.fillpack.json`, prüft es mit
   `build_content_pack.py --check` und schreibt die `.sha256`-Datei.
   Einzeln:
   ```bash
   python3 tools/build_content_pack.py --spec <spec> --out build/packs/<name>.fillpack.json
   python3 tools/build_content_pack.py --check build/packs/<name>.fillpack.json
   ```

### B. In der App

- **Aufgaben-Generator** (Elternbereich): Fach und Klasse wählen, Sammlung
  anlegen, Aufgaben bearbeiten (Bilder über die Bildauswahl), **„Als Paket
  exportieren“**. Desktop: Zielordner wählen; Android: „Downloads“; Web:
  Browser-Download.
- **HTML-Creator** (`creator/index.html`, Anleitung `creator/README.md`):
  läuft offline im Browser, kennt alle Aufgabentypen
  (`creator/task_types.js`), exportiert `.fillpack.json`.
- Für das Repo das Ergebnis als `data/content_packs/<pack_id>.json` ablegen.

## 4. Veröffentlichen (GitHub-Release)

1. `version` in der Spec erhöhen.
2. `tools/release_content_pack.sh data/content_packs/<pack_id>.json`
3. `GODOT_BIN=… tools/run_checks.sh` (enthält `check_content_packs.gd`) und
   Import auf einem Android-Gerät aus „Downloads“ testen.
4. Committen und taggen:
   ```bash
   git add data/content_packs/<pack_id>.json
   git commit -m "Content: <pack_id> <version>"
   git tag content-<pack_id>@<version>
   git push origin HEAD "content-<pack_id>@<version>"
   ```
5. `.github/workflows/content-release.yml` baut das Paket erneut, prüft die
   Tag-Version gegen die Spec und hängt Paket + `.sha256` an das
   GitHub-Release.
6. Release-Link an Eltern/Schulen weitergeben.

Ohne GitHub Actions die Dateien aus `build/packs/` manuell an ein Release,
eine Website oder einen Schulserver hängen. Gebaute Pakete werden nicht
committet.

## 5. Import und Verteilung

| Plattform | Weg |
|---|---|
| Android/F-Droid | Elternbereich → Zusatzinhalte → „Paket importieren …“ → Datei aus „Downloads“ |
| Desktop | Datei auswählen oder ins Fenster ziehen |
| Web | Datei im Elternbereich auswählen |
| Schule/offline | per USB-Stick, E-Mail oder Schulserver verteilen |

Importierte Abschnitte erscheinen in den Lehrpfaden und unter **„Meine
Lektionen“**. Unter Zusatzinhalte → „Bearbeiten“ (`PackEditorView`) lassen
sich Aufgaben lokal ändern; ein späterer Import einer neueren Version ersetzt
diese Änderungen.

Die App prüft nur Struktur und Grenzen. Wer Pakete bereitstellt, ist die
Vertrauensinstanz (Eltern, Lehrkraft, Schule).

## 6. Speicherort, Rollback, Fortschritt

- Installiert unter `user://content_packs/<pack_id>/pack.json`; beim Ersetzen
  bleibt `pack.json.bak`. App-Updates überschreiben `user://` nicht.
- Rollback: Paket im Elternbereich entfernen; der Basisstand bleibt.
- Der Abschnittsfortschritt ist indexbasiert: Pakete mit neuen Abschnitten
  nicht mitten im Schuljahr entfernen, sonst verschieben sich spätere Indizes.
- Ein Paket mit gleicher Abschnitts-ID überdeckt den Basisabschnitt. Deshalb
  Korrekturen beim nächsten App-Release in `data/lessons/` übernehmen und das
  Paket danach zurückziehen oder nur noch mit neuen Abschnitten ausliefern.

## 7. Checkliste vor dem Veröffentlichen

- [ ] `validate_lessons.py` ohne Fehler, Inhalte didaktisch geprüft.
- [ ] IDs eindeutig; Patches nutzen bewusst die bestehende ID.
- [ ] `pack_id`, `version`, `min_app_version` gesetzt.
- [ ] `build_content_pack.py --check` und `run_checks.sh` grün.
- [ ] Import auf Desktop und Android getestet.
- [ ] Paket + `.sha256` veröffentlicht, `pack_id`/`version` im
      `CHANGELOG.md` erwähnt.
