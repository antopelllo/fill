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
- `place_parts` („An die richtige Stelle“) wird unterstützt: `pieces`, `slots`,
  `prefilled`, `board_image`, `show_ghosts` und `explanation` wie in
  `ARCHITECTURE.md` §7. Die referenzierten Bilder müssen im App-Paket liegen.
- `puzzle` (Zahlenhaus, fehlende Zahl, Uhrzeit lesen, Zahl nachspuren,
  Geräusch zu Bild) wird mit `puzzle_kind` und den Feldern aus
  `ARCHITECTURE.md` §7 unterstützt.
- Maximal 2 MB, 100 Abschnitte, 50 Aufgaben pro Abschnitt, 5.000 Aufgaben.
- Nur JSON, keine Skripte, keine Pfade außerhalb des Pakets.

### Neue Abschnitte vs. Patches

- **Neue ID** (z. B. `de_k2_pack_2026_11_01`): Abschnitt wird hinten angehängt.
- **Bestehende ID** (z. B. `de_k2_s03`): Abschnitt wird ersetzt (Content-Patch).
  Anzahl und Reihenfolge bleiben gleich, Fortschrittsindizes verschieben sich
  nicht. So lassen sich Fehler in vorhandenen Aufgaben korrigieren.

Innerhalb eines Pakets müssen Abschnitts- und Aufgaben-IDs eindeutig sein.

### 2.1 Wimmelbild-Aufgaben (`type: "wimmel"`)

Content-Packs dürfen den Typ `wimmel` enthalten. Das Szenenbild muss aus dem
App-Paket kommen (`res://assets/wimmel/...`); eigene Eltern-Bilder mit
`user://`-Pfaden gehören **nicht** in ein Content-Pack. Für eigene Bilder und
Klassen-Backups gibt es das lokale Format **`.fillwimmel`** (ZIP mit
`manifest.json` + `scene.png`) aus der Wimmel-Werkstatt. Beim Import werden
nur diese beiden Einträge akzeptiert, Bild und Task neu validiert und das Bild
neu kodiert. Details und Validierung: `docs/WIMMEL_PLAN.md`,
`src/minigames/wimmel/WimmelPack.gd`.

## 3. Autoren-Workflow

### Variante A: aus dem Repo (Builder)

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

### Variante B: direkt im Elternbereich bauen

Der **Fill Content Creator** (`creator/index.html`) ist ein eigenständiges
Browser-Tool nur zum Aufgabenbauen. Er lädt seine Typdefinitionen aus
`creator/task_types.js` (erzeugt aus `data/task_types.json`) und bietet damit
alle Lesson-Typen: häufige als Formular, komplexe Feldtypen als JSON-Editor mit
Vorlage. Importierte Pakete erscheinen in der App unter **Meine Lektionen**.
Alternativ kann der Aufgaben-Generator in der Haupt-App eine Sammlung als
fertiges Content-Paket exportieren – ohne Texteditor:

1. Elternbereich → **Aufgaben-Generator**, Fach und Klasse wählen.
2. Sammlung anlegen, Aufgaben bearbeiten, **Sammlung speichern**.
3. **Bilder** über „Bild wählen“ aus der Bibliothek anklicken (Suche und
   Kategorien, keine Pfade tippen).
4. **Als Paket exportieren**:
   - Desktop: Zielort wählen (z. B. `data/content_packs/`).
   - Android: wird nach „Downloads“ geschrieben (Fallback: Dateiauswahl).
   - Web: Browser-Download.
5. Das Ergebnis ist ein `.fillpack.json` mit `pack_id`, Version, Autor und
   SHA-256-Datei. Es kann direkt importiert oder ins Repo gelegt werden.

Für das Repo die Datei als `data/content_packs/<pack_id>.json` ablegen; der
Release-Workflow erkennt fertige Pakete am `"format": "fill.contentpack"`.
Für saubere IDs/Titel und mehrere Abschnitte den CLI-Weg (Variante A) nutzen.

**Nach dem Import bearbeiten:** Elternbereich → Zusatzinhalte → „Bearbeiten“.
Dort lassen sich Aufgaben der installierten Pakete ändern, löschen und neue
hinzufügen. Gespeichert wird nur lokal (`pack.json`, Backup `pack.json.bak`);
die Paketversion bleibt gleich. Ein späterer Import einer neueren Release-
Version ersetzt die lokalen Änderungen.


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

## 5. Release-Wege: Git und Play Store

### Wann welcher Weg?

| Änderung | Weg | App-Update? |
|---|---|---|
| neue oder korrigierte Aufgaben | Content-Paket als Git-Release | nein |
| App-Code, UI, Grafiken, Engine | Play-Store-Release (AAB) | ja |
| beides gleichzeitig | erst App-Release, dann Paket mit `min_app_version` | ja |
| Fehler in einem Paket | neue `version`, gleiche `pack_id`, neues Tag | nein |

Der Play Store kann **keine JSON-Dateien in eine bereits installierte App
schieben**. Content-Pakete sind der Update-Kanal; Play Asset Delivery würde
Code, Netzwerk und Play-Dienste voraussetzen und wird bewusst nicht genutzt.

### A. Git-Release für Content-Pakete (Beispiel)

1. **Spec versionieren** in `data/content_packs/<pack_id>.json`:
   `"version": "2026.11.2"` (und ggf. neue Abschnitte ergänzen).
2. **Paket bauen und prüfen**:
   ```bash
   tools/release_content_pack.sh data/content_packs/deutsch-k2-2026-11.json
   ```
   Das prüft die Lehrpläne, baut
   `build/packs/deutsch-k2-2026-11-2026.11.2.fillpack.json` und die
   `.sha256`-Datei.
3. **Import testen**: `GODOT_BIN=… tools/run_checks.sh`; zusätzlich auf einem
   Android-Gerät aus „Downloads“ importieren.
4. **Committen und taggen**:
   ```bash
   git add data/content_packs/deutsch-k2-2026-11.json
   git commit -m "Content: deutsch-k2-2026-11 2026.11.2"
   git tag content-deutsch-k2-2026-11@2026.11.2
   git push origin HEAD "content-deutsch-k2-2026-11@2026.11.2"
   ```
5. **CI veröffentlicht**: `.github/workflows/content-release.yml` baut das
   Paket erneut, prüft die Version gegen den Tag und hängt Paket + `.sha256` an
   das GitHub-Release.
6. **Link teilen**: GitHub-Release-Link an Eltern/Schulen; die Datei landet im
   Download-Ordner und wird im Elternbereich importiert.

Ohne GitHub Actions: die Dateien aus `build/packs/` manuell an ein Release,
eine Website oder einen Schulserver hängen. Das Paket ist < 2 MB.

### B. Play-Store-Release für App-Updates (Beispiel)

Nur nötig, wenn Code, UI oder Assets geändert wurden – nicht für reine
Aufgaben-Updates.

1. **Version erhöhen** (muss größer als der bisherige `versionCode` sein):
   ```bash
   tools/bump_app_version.sh 1.1.0 2
   ```
   Setzt `config/version` und `version/code`/`version/name` in allen
   Android-Presets.
2. **Inhalte bündeln** (optional): neue Abschnitte aus dem Paket in
   `data/lessons/` übernehmen, damit neue Installationen sie sofort haben.
   `python3 tools/validate_lessons.py`.
3. **AAB bauen**:
   ```bash
   tools/install_android_template.sh
   export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
   export FILL_KEYSTORE_PASSWORD="…"
   tools/build_android_release.sh
   ```
4. **Play Console**: internen Testtrack → geschlossener Test → Produktion mit
   gestaffeltem Rollout (10 % → 50 % → 100 %). Bei Abstürzen Rollout stoppen.
5. **App taggen** (optional, unabhängig vom Content-Tag):
   ```bash
   git tag v1.1.0
   git push origin v1.1.0
   ```

Regeln:

- `versionCode` niemals wiederverwenden; er ist die technische Update-Kennung.
- `versionName` ist die sichtbare Version (z. B. `1.1.0`).
- Nach dem App-Release alte Pakete, deren Inhalt jetzt im Basisstand ist,
  entfernen oder mit neuer Version nur noch neue Abschnitte ausliefern.
- `min_app_version` im Paket schützt ältere Apps vor inkompatiblen Inhalten.

### C. Ablauf für Android-Nutzer

1. Link vom GitHub-Release/Schulserver öffnen und `.fillpack.json` herunterladen.
2. Fill öffnen → Elternbereich (PIN) → **Inhalte** → „Paket importieren …“.
3. Datei aus „Downloads“ wählen; Version und Abschnittszahl erscheinen.
4. Bei Problemen: Paket entfernen; der Basisstand bleibt erhalten.

### D. Tag- und Ablage-Konventionen

| Zweck | Tag | Inhalt |
|---|---|---|
| Content-Paket | `content-<pack_id>@<version>` | JSON + SHA-256 am GitHub-Release |
| App-Release | `v<semver>` | AAB im Play Store, Tag im Git |
| Paket-Spec | `data/content_packs/<pack_id>.json` | versioniert im Repo |

Gebaute Pakete werden **nicht** ins Repository committet; sie hängen am
Release. So bleibt das Repo klein und die ausgelieferte Datei hat eine
Prüfsumme.

## 6. Versionierung, Rollback, Speicherort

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

## 7. Sicherheit und Datenschutz

- Kein Netzwerkzugriff, kein Tracking, keine Telemetrie.
- Nur JSON; keine Skripte, Shader oder Binärdateien.
- Bilder werden nur referenziert. **Neue Bilddateien** müssen im App-Build
  enthalten sein (App-Release); ein Paket kann keine Bilder mitbringen.
  Dafür `min_app_version` im Paket setzen.
- Harte Grenzen: 2 MB, 100 Abschnitte, 50 Aufgaben/Abschnitt, 5.000 Aufgaben.
- IDs müssen dateisicher sein (kein `../`, keine Sonderzeichen).
- Unbekannte Fächer, Klassenstufen, Aufgabentypen oder doppelte IDs werden
  abgelehnt.
- SHA-256-Prüfsumme liegt neben dem Paket; die App zeigt sie nach dem Import
  im Ergebnis (Support).
- Optional für später: Ed25519-Signatur mit eingebettetem Public Key. Für v1
  bewusst nicht, weil der Elternbereich die Vertrauensinstanz ist.

## 8. Qualitätssicherung / CI

```bash
python3 tools/validate_lessons.py
python3 tools/build_content_pack.py --check build/packs/<paket>.fillpack.json
GODOT_BIN=/pfad/zu/godot tools/run_checks.sh
```

`run_checks.sh` prüft zusätzlich:

- `tools/check_content_packs.gd`: gültiges/ungültiges Paket, Installation,
  Ersetzen, Override, Loader-Einbindung, Entfernen.
- `tools/check_scenes.gd`: 28 Szenen inkl. `HomeView`, `FuehrerscheinView`,
  `CertificateView`, `ContentPacksView` und `PackEditorView`.
- `tools/check_save.gd`, `check_credits.gd`, `check_math.gd`.

Die CI (`.github/workflows/ci.yml`) führt denselben Lauf aus.

## 9. Roadmap

1. **Signierte Pakete** (Ed25519) für Schul-/Verlagsinhalte.
2. **Delta-Pakete**: nur geänderte Abschnitte, kleinere Downloads.
3. **Opt-in-Paketkatalog im Web** (nur nach ausdrücklicher Zustimmung, keine
   automatischen Abfragen).
4. **Abschnitts-Fortschritt über IDs** statt Indizes, damit Entfernen und
   Umsortieren ohne Nebenwirkungen bleibt.
5. **Paket-Editor** auf Basis des Aufgaben-Generators (Export als `.fillpack`).
6. **Mehrsprachige Pakete** mit `language` pro Abschnitt.

## 10. Checkliste vor Veröffentlichung eines Pakets

- [ ] Basis-Lehrpläne validiert (`validate_lessons.py`, 0 Fehler).
- [ ] Neue/geänderte Abschnitte didaktisch geprüft.
- [ ] IDs eindeutig; Patches nutzen bewusst die bestehende ID.
- [ ] `pack_id`, `version`, `min_app_version` gesetzt.
- [ ] `build_content_pack.py --check` grün.
- [ ] `run_checks.sh` grün.
- [ ] Import auf Desktop **und** Android getestet (Datei aus Downloads).
- [ ] Paket + `.sha256` veröffentlicht, Versionshinweise geschrieben.
- [ ] Rollback beschrieben (Paket entfernen / `.bak`).
