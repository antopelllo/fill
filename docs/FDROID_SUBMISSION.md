# F-Droid-Einreichung

Vorlagen zum Kopieren für die Aufnahme von Fill (`org.fill.learning`) in
F-Droid. Den Gesamtablauf (Version, Tag, Build) beschreibt
[`docs/RELEASE_GUIDE.md`](RELEASE_GUIDE.md).

## Stand

- Version **1.0.0**, Tag `v1.0.0`, versionCode **17**.
- RFP: <https://gitlab.com/fdroid/rfp/-/work_items/4891> ist **offen**. Nach
  dem Push von `v1.0.0` dort den neuen Lizenz- und Versionsstand melden
  (Vorlage „Kommentar zum RFP“ unten).
- Metadaten: [`fdroid/org.fill.learning.yml`](../fdroid/org.fill.learning.yml)
  mit `Builds`-Eintrag für `v1.0.0` (versionCode 17) und
  `AntiFeatures: NonFreeAssets`.
- Build-Rezept: [`fdroid/prebuild.sh`](../fdroid/prebuild.sh) (lädt Godot
  4.7.2 und die Export-Templates) und [`fdroid/build.sh`](../fdroid/build.sh)
  (Preset `Android F-Droid`, unsigniertes APK; F-Droid signiert selbst).
- Unsigniertes APK lokal: `dist/fill-1.0.0/fill-1.0.0-fdroid-unsigned.apk`
  (nach `tools/package_releases.sh`).
- Lizenz: **MIT (Code) + CC BY-NC-SA 4.0 (Assets)**. Anti-Feature:
  **NonFreeAssets** (Bilder, Musik, eigene Sounds und Lerninhalte nicht
  kommerziell).

## Vor jeder Meldung

1. Version setzen: `tools/bump_app_version.sh <version> <versionCode>`.
2. `fdroid/org.fill.learning.yml` prüfen: `Builds`-Eintrag,
   `CurrentVersion` und `CurrentVersionCode` passen
   (`python3 tools/check_docs_sync.py`).
3. Repo-URLs prüfen; bei einem zusätzlichen Spiegel
   `tools/set_repo_url.sh https://github.com/antopelllo/fill <spiegel-url>`.
4. Tag `v<version>` pushen – F-Droid baut aus dem Tag.

## Kommentar zum RFP (#4891)

**Wo:** <https://gitlab.com/fdroid/rfp/-/work_items/4891>

```markdown
### App

- **Name:** Fill
- **Package:** org.fill.learning
- **License:** MIT (code) + CC BY-NC-SA 4.0 (assets)
- **Anti-Features:** NonFreeAssets
- **Category:** Education
- **Source:** https://github.com/antopelllo/fill
- **Tag:** v1.0.0
- **Version:** 1.0.0 (versionCode 17)

### Beschreibung

Fill ist eine kindgerechte Lern-App für Vorschule bis Klasse 4: Mathematik,
Deutsch, Englisch, erste Programmierkonzepte, Sachunterricht und
Medienkompetenz mit Vorlesefunktion, echten Tierstimmen, drei Minigames,
Medien- und Code-Führerschein und einem Elternbereich mit Lernbericht und
Wochenplan für bis zu vier Kinder. Fills Wimmelwelt bietet handgezeichnete
Suchbilder mit Hörsuche und eine Wimmel-Werkstatt für eigene Bilder. Die App
ist vollständig offline, zeigt keine Werbung, sammelt keine Daten und hat
keine Internet-Berechtigung.

### Build

- Godot 4.7.2 (FOSS); Export-Templates werden im prebuild geladen.
- Rezept: `fdroid/prebuild.sh` + `fdroid/build.sh`
- Ergebnis: unsigniertes APK (Preset `Android F-Droid`).
- Android SDK: compile/target 36, minSdk 24, arm64-v8a.

### Lizenzen

- Quellcode: MIT (`LICENSE`)
- Bilder, eigene Musik und Sounds, Lerninhalte: CC BY-NC-SA 4.0
  (`LICENSES/CC-BY-NC-SA-4.0.txt`, `LICENSES/ART-ASSETS.md`,
  `LICENSES/MUSIC.md`) – nicht kommerziell, daher NonFreeAssets
- Schriften: Noto, SIL OFL 1.1 (`LICENSES/OFL-1.1.txt`)
- Tierstimmen, Geräusche, Suchgeräusche: CC0, CC BY, CC BY-SA, Public Domain
  (`LICENSES/ANIMAL-SOUNDS.md`, `LICENSES/SOUNDS.md`,
  `LICENSES/WIMMEL_SOUNDS.md`)
- Piper/espeak-ng (GPLv3+) gehört nur zum Web-Build; der Android-Export
  schließt `assets/tts/*` aus und nutzt die System-TTS.
- Keine Google Play Services, keine Werbe- oder Tracking-SDKs.

Übersicht: `NOTICE`. Metadaten: `fdroid/org.fill.learning.yml`.
```

## Kommentar bei späteren Versionen (RFP #4891)

```markdown
Update: Fill <version> ist veröffentlicht.

- Tag: v<version>
- Version: <version> (versionCode <code>)
- Release: https://github.com/antopelllo/fill/releases/tag/v<version>
- Änderungen: <Kurzfassung aus CHANGELOG.md>
- Prüfungen: tools/run_checks.sh grün; Paket org.fill.learning, minSdk 24,
  targetSdk 36.
- Lizenz: MIT (Code) + CC BY-NC-SA 4.0 (Assets); Anti-Feature: NonFreeAssets.
- Android ohne Internet-Berechtigung, ohne Tracking, System-TTS.

Die Metadaten liegen unter `fdroid/org.fill.learning.yml`.
```

## Merge Request im fdroiddata-Repo

1. <https://gitlab.com/fdroid/fdroiddata> forken.
2. `fdroid/org.fill.learning.yml` als `metadata/org.fill.learning.yml`
   übernehmen.
3. Lokal prüfen:

   ```bash
   fdroid rewritemeta org.fill.learning
   fdroid lint org.fill.learning
   fdroid build org.fill.learning
   ```

4. Commit-Nachricht `New app: Fill (org.fill.learning)`, MR gegen `master`
   stellen und mit RFP #4891 verlinken.

## Häufige Rückfragen

- **Warum liegt GPL-Code im Repo, aber nicht in der APK?**
  `assets/tts/web/piper_phonemize.*` gehört zum Web-Build (Piper/espeak-ng).
  Der Android-Export schließt `assets/tts/*` aus.
- **Sind alle Medien frei?**
  Nein. Bilder, eigene Musik und Sounds sowie die Lerninhalte stehen unter
  CC BY-NC-SA 4.0 (nicht kommerziell); deshalb ist NonFreeAssets gesetzt.
  Der Quellcode ist MIT; Schriften OFL; Fremd-Audio CC0, CC BY, CC BY-SA
  oder Public Domain mit Namensnennung in `LICENSES/`.
- **Warum keine Internet-Berechtigung?**
  Die App ist vollständig offline; Content-Pakete werden lokal importiert.
- **Reproduzierbarer Build?**
  `fdroid/prebuild.sh` pinnt Godot 4.7.2 und die Export-Templates; es gibt
  keine proprietären Abhängigkeiten.
