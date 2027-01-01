# F-Droid-Vorbereitung für Fill

**Stand:** Version **1.0.0**, Tag `v1.0.0`, versionCode **17**.
Lizenz: **MIT (Code) + CC BY-NC-SA 4.0 (Assets)**; Anti-Feature
**NonFreeAssets**, weil Bilder, Musik, eigene Sounds und Lerninhalte nicht
kommerziell genutzt werden dürfen. Der Quellcode ist offen (MIT).

Die Android-APK nutzt die **Android-System-TTS**. Das Piper-Paket ist
**nicht** in der APK; es enthält espeak-ng (GPLv3+) und wäre auf Android
ohnehin nicht lauffähig (das vorhandene Binary ist Linux x86_64). Der
Web-/Desktop-Release bündelt Piper separat mit Quellenangebot
(`SOURCE-OFFER.md`).

Die Metadaten liegen unter `fdroid/org.fill.learning.yml` (Build-Eintrag
`v1.0.0`, versionCode 18, `AntiFeatures: NonFreeAssets`). Repo-URLs prüfen
bzw. bei einem zusätzlichen Spiegel setzen:

```bash
tools/set_repo_url.sh https://github.com/antopelllo/fill [<spiegel-url>]
```

Die unsignierte APK für die Einreichung liegt nach
`tools/package_releases.sh` unter
`dist/fill-1.0.0/fill-1.0.0-fdroid-unsigned.apk` (bzw.
`build/android/fill-unsigned.apk`).

Einreichung und RFP: `docs/FDROID_SUBMISSION.md`.

## Was für F-Droid gebraucht wird

- Öffentliches Git-Repository mit diesem Projekt (ohne `build/`, `.godot/`,
  `assets/tts/piper/linux-x86_64/`, `.onnx`, `ort/`, `piper_phonemize.*`).
- Godot **4.7.2** + Export-Templates; der Prebuild lädt beides.
- Android SDK (targetSdk 36, minSdk 24) und ein JDK; `ANDROID_HOME`/`JAVA_HOME`
  werden vom Buildserver gesetzt.
- Die **unsignierte** Release-APK aus dem Preset **Android F-Droid**
  (`build/android/fill-unsigned.apk`).
- Metadaten aus `fdroid/org.fill.learning.yml` in das `fdroiddata`-Repository
  übernehmen und den Tag `v1.0.0` veröffentlichen.

## Build lokal testen

```bash
export ANDROID_HOME=/pfad/zum/Android/Sdk
export JAVA_HOME=/pfad/zum/jdk
./fdroid/prebuild.sh
./fdroid/build.sh
# Ausgabe: build/android/fill-unsigned.apk
```

Der Prebuild legt Godot nach `~/godot/`, die Export-Templates nach
`~/.local/share/godot/export_templates/4.7.2.stable`, erzeugt bei Bedarf den
Android-Debug-Keystore und eine minimale Godot-Editor-Konfiguration mit den
SDK-Pfaden.

## Anti-Features / Datenschutz

- Keine Werbung, keine In-App-Käufe, kein Tracking.
- Keine Internet-Berechtigung in der Android-APK.
- Alle Daten bleiben lokal (`user://save_data.json`); der Elternbereich ist
  PIN-geschützt.
- AntiFeatures: **NonFreeAssets** (Assets unter CC BY-NC-SA 4.0, nicht
  kommerziell).

## Piper auf Android?

Das aktuelle Piper-Binary ist **Linux x86_64** und läuft nicht auf Android.
Für eine neuronale Stimme auf Android gibt es zwei Wege:

1. **sherpa-onnx** (Apache-2.0) als Godot-Android-Plugin; es unterstützt
   Piper-VITS-Modelle.
2. Einen eigenen Piper-Android-Port bauen (espeak-ng → GPLv3; dann gelten die
   GPLv3-Pflichten auch für die Android-App).

Bis dahin bleibt die Android-App bei der System-TTS. Der Web-/Desktop-Release
enthält Piper fest und dokumentiert die GPLv3-Quellen in `SOURCE-OFFER.md`.

## Lizenzlage der APK

- App-Code: MIT (`LICENSE`).
- Bilder, eigene Musik und Sounds, Lerninhalte: CC BY-NC-SA 4.0,
  © 2026-2027 Antonino Filippello (`LICENSES/CC-BY-NC-SA-4.0.txt`,
  `LICENSES/ART-ASSETS.md`, `LICENSES/MUSIC.md`); fünf Sticker-Motive und
  die seltene Zeituhr © 2026 Dante Filippello, CC BY-NC-SA 4.0.
- Schriften: Noto, OFL 1.1 (`LICENSES/OFL-1.1.txt`).
- Tierstimmen: 14× CC0, 1× Public Domain, 2× CC BY
  (`LICENSES/ANIMAL-SOUNDS.md`; Namensnennung für Affe und Schwein).
- Geräusche: CC0 (`LICENSES/SOUNDS.md`); Wimmel-Suchgeräusche: CC0,
  CC BY-SA, Public Domain (`LICENSES/WIMMEL_SOUNDS.md`).
- Keine GPL-Komponenten in der Android-APK; `NOTICE`,
  `THIRD-PARTY-NOTICES.md` und `LICENSES/` liegen in der APK bei.
