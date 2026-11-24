# Content-Updates ohne App-Update

Fill ist offline-first: Die App hat keine Internet-Berechtigung und kein
Tracking. Neue Aufgaben kommen deshalb über **Content-Pakete**: reine
JSON-Dateien, die im Elternbereich importiert werden. Es wird kein Code
ausgeführt und nichts hochgeladen.

## 1. Drei Wege für neue Inhalte

| Weg | Zielgruppe | Aufwand | App-Update nötig? |
|---|---|---|---|
| **Content-Paket** (`.json`) | bestehende Installationen | klein | **nein** |
| **App-Release** mit gebündelten `data/lessons/*.json` | neue Installationen, Grundbestand | mittel | ja |
| **Aufgaben-Generator** im Elternbereich | einzelne Eltern/Lehrkräfte | klein | nein |

Content-Pakete sind der Standard für echte Updates. Der Grundbestand bleibt im
App-Paket, damit die App nach der Installation sofort vollständig funktioniert.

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
          {
            "id": "de_k2_s03_t01",
            "type": "choice",
            "prompt": "Welches Wort ist richtig?",
            "choices": ["Blatt", "Blat"],
            "answer": "Blatt"
          }
        ]
      }
    }
  ]
}
```

Regeln:

- `pack_id`: eindeutig, max. 64 Zeichen, nur `A-Z a-z 0-9 . _ -`.
- `version`: frei wählbar, z. B. `2026.11.1`; wird im Elternbereich angezeigt.
- `min_app_version`: ältere Apps lehnen das Paket mit Hinweis ab.
- `sections[]`: jeweils `subject`, `grade` (0–4) und ein vollständiger Abschnitt.
- Erlaubte Fächer: `fill_deutsch`, `fill_english`, `fill_sachunterricht`,
  `fill_medienkompetenz`, `fill_math`, `fill_code`.
- Englisch und Code beginnen in Klasse 1.
- Maximal 2 MB, 100 Abschnitte, 50 Aufgaben pro Abschnitt, 5.000 Aufgaben.
- Nur JSON, keine Skripte, keine Pfade außerhalb des Pakets.

### Neue Abschnitte vs. Patches

- **Neue ID** (z. B. `de_k2_pack_2026_11_01`): Abschnitt wird hinten angehängt.
- **Bestehende ID** (z. B. `de_k2_s03`): Abschnitt wird ersetzt (Content-Patch).
  Anzahl und Reihenfolge bleiben gleich, Fortschrittsindizes verschieben sich
  nicht. So lassen sich Fehler in vorhandenen Aufgaben korrigieren.

Innerhalb eines Pakets müssen Abschnitts- und Aufgaben-IDs eindeutig sein.

## 3. Autoren-Workflow

1. **Inhalt bearbeiten** in `data/lessons/<fach>_k<stufe>.json`.
2. **Basis prüfen**: `python3 tools/validate_lessons.py` → 0 Fehler.
3. **Spec schreiben** (siehe `data/content_packs/example_spec.json`):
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
4. **Paket bauen**:
   ```bash
   python3 tools/build_content_pack.py \
     --spec data/content_packs/example_spec.json \
     --out build/packs/deutsch-k2-2026-11.fillpack.json
   ```
   Erzeugt Paket + `.sha256`-Datei.
5. **Paket prüfen**:
   ```bash
   python3 tools/build_content_pack.py --check build/packs/deutsch-k2-2026-11.fillpack.json
   ```
6. **Import testen**:
   ```bash
   GODOT_BIN=/pfad/zu/godot tools/run_checks.sh
   ```
   (enthält `check_content_packs.gd`: Validierung, Installation, Loader,
   Override, Entfernen)
7. **Veröffentlichen**: Paket + `.sha256` auf die Download-Seite legen.

### Koexistenz mit App-Releases

Ein installiertes Paket hat Vorrang vor dem gebündelten Basisabschnitt, wenn es
dieselbe Abschnitts-ID verwendet. Das ist für kurzfristige Korrekturen richtig,
kann aber einen späteren App-Stand überdecken. Deshalb gilt:

1. Korrekturen zuerst als Paket ausliefern (schnell, ohne Store-Review).
2. Beim nächsten App-Release die Korrektur in `data/lessons/` übernehmen.
3. Danach das alte Paket entfernen oder eine neue Paketversion veröffentlichen,
   die nur noch **neue** Abschnitte enthält.
4. `pack_id` und `version` im Changelog dokumentieren.

## 4. Verteilung

| Plattform | Weg |
|---|---|
| **Android/F-Droid** | Datei aus „Downloads“ im Elternbereich importieren |
| **Desktop** | Datei auswählen oder ins Fenster ziehen |
| **Web** | Paket beim Build mitliefern oder Datei im Elternbereich auswählen (Browser-Freigabe); Drag-and-drop, wo der Browser es unterstützt |
| **Schule/Offline** | Paket per E-Mail, USB-Stick oder Schulserver verteilen |

Wichtig: Die App prüft beim Import nur JSON-Struktur und Grenzen. Es gibt keine
automatische Verbindung zu einem Server. Wer Pakete bereitstellt, ist die
Vertrauensinstanz (Eltern/Lehrkraft/Schule).

## 5. Versionierung, Rollback, Speicherort

- Installierte Pakete liegen unter `user://content_packs/<pack_id>/pack.json`.
- Beim Ersetzen wird die alte Datei als `pack.json.bak` gesichert.
- Der Elternbereich listet Paket, Version und Abschnittszahl und kann jedes
  Paket wieder entfernen.
- Ein Paket mit gleicher `pack_id` und höherer `version` ersetzt das alte.
- Rollback: neues Paket entfernen oder die `.bak`-Datei wiederherstellen
  (Support-Fall, nur mit Dateizugriff).
- Eine installierte Version bleibt auch nach App-Updates erhalten; App-Updates
  überschreiben `user://` nicht.

### Fortschritt

- Neue Abschnitte hängen hinten an; bestehende Indizes bleiben gültig.
- Wird ein Paket entfernt, können sich Indizes für spätere Abschnitte
  verschieben. Der Lernfortschritt pro Abschnitt ist derzeit indexbasiert.
  Empfehlung: Pakete, die neue Abschnitte hinzufügen, nicht mitten im Schuljahr
  entfernen; oder vorher den Abschnittsfortschritt zurücksetzen.

## 6. Sicherheit und Datenschutz

- Kein Netzwerkzugriff, kein Tracking, keine Telemetrie.
- Nur JSON; keine Skripte, Shader oder Binärdateien.
- Harte Grenzen: 2 MB, 100 Abschnitte, 50 Aufgaben/Abschnitt, 5.000 Aufgaben.
- IDs müssen dateisicher sein (kein `../`, keine Sonderzeichen).
- Unbekannte Fächer, Klassenstufen, Aufgabentypen oder doppelte IDs werden
  abgelehnt.
- SHA-256-Prüfsumme liegt neben dem Paket; die App zeigt sie nach dem Import
  im Ergebnis (Support).
- Optional für später: Ed25519-Signatur mit eingebettetem Public Key. Für v1
  bewusst nicht, weil der Elternbereich die Vertrauensinstanz ist.

## 7. Qualitätssicherung / CI

```bash
python3 tools/validate_lessons.py
python3 tools/build_content_pack.py --check build/packs/<paket>.fillpack.json
GODOT_BIN=/pfad/zu/godot tools/run_checks.sh
```

`run_checks.sh` prüft zusätzlich:

- `tools/check_content_packs.gd`: gültiges/ungültiges Paket, Installation,
  Ersetzen, Override, Loader-Einbindung, Entfernen.
- `tools/check_scenes.gd`: 23 Szenen inkl. `ContentPacksView`.
- `tools/check_save.gd`, `check_credits.gd`, `check_math.gd`.

Die CI (`.github/workflows/ci.yml`) führt denselben Lauf aus.

## 8. Roadmap

1. **Signierte Pakete** (Ed25519) für Schul-/Verlagsinhalte.
2. **Delta-Pakete**: nur geänderte Abschnitte, kleinere Downloads.
3. **Opt-in-Paketkatalog im Web** (nur nach ausdrücklicher Zustimmung, keine
   automatischen Abfragen).
4. **Abschnitts-Fortschritt über IDs** statt Indizes, damit Entfernen und
   Umsortieren ohne Nebenwirkungen bleibt.
5. **Paket-Editor** auf Basis des Aufgaben-Generators (Export als `.fillpack`).
6. **Mehrsprachige Pakete** mit `language` pro Abschnitt.

## 9. Checkliste vor Veröffentlichung eines Pakets

- [ ] Basis-Lehrpläne validiert (`validate_lessons.py`, 0 Fehler).
- [ ] Neue/geänderte Abschnitte didaktisch geprüft.
- [ ] IDs eindeutig; Patches nutzen bewusst die bestehende ID.
- [ ] `pack_id`, `version`, `min_app_version` gesetzt.
- [ ] `build_content_pack.py --check` grün.
- [ ] `run_checks.sh` grün.
- [ ] Import auf Desktop **und** Android getestet (Datei aus Downloads).
- [ ] Paket + `.sha256` veröffentlicht, Versionshinweise geschrieben.
- [ ] Rollback beschrieben (Paket entfernen / `.bak`).
