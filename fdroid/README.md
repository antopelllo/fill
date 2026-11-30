# F-Droid-Vorbereitung für Fill

**Status:** Die Android-APK ist permissiv (MIT + OFL + CC0/PD/CC BY) und nutzt
die **Android-System-TTS**. Das Piper-Paket ist **nicht** in der APK; es enthält
espeak-ng (GPLv3+) und wäre auf Android ohnehin nicht lauffähig (das vorhandene
Binary ist Linux x86_64). Der Web-/Desktop-Release bündelt Piper separat mit
Quellenangebot (`SOURCE-OFFER.md`).

Die fertige Metadaten-Vorlage liegt unter `fdroid/org.fill.learning.yml`
(Version 1.0.5, Tag `v1.0.5`). Vor der Einreichung die Platzhalter ersetzen:

```bash
tools/set_repo_url.sh https://github.com/antopelllo/fill \
                      https://codeberg.org/DEINNAME/fill
```

Die unsignierte APK für die Einreichung liegt nach
`tools/package_releases.sh` unter
`dist/fill-1.0.5/fill-1.0.5-fdroid-unsigned.apk` (oder
`build/android/fill-unsigned.apk`).

## Was für F-Droid gebraucht wird

- Öffentliches Git-Repository mit diesem Projekt (ohne `build/`, `.godot/`,
  `assets/tts/piper/linux-x86_64/`, `.onnx`, `ort/`, `piper_phonemize.*`).
- Godot **4.7.2** + Export-Templates; der Prebuild lädt beides.
- Android SDK (targetSdk 36, minSdk 24) und ein JDK; `ANDROID_HOME`/`JAVA_HOME`
  werden vom Buildserver gesetzt.
- Die **unsignierte** Release-APK aus dem Preset **Android F-Droid**
  (`build/android/fill-unsigned.apk`).
- Metadaten aus `fdroid/org.fill.learning.yml` in das `fdroiddata`-Repository
  übernehmen (Platzhalter `<dein-repo>` vorher ersetzen) und den Tag `v1.0.5`
  veröffentlichen.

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
- AntiFeatures: keine.

## Piper auf Android?

Das aktuelle Piper-Binary ist **Linux x86_64** und läuft nicht auf Android.
Für eine neuronale Stimme auf Android gibt es zwei Wege:

1. **sherpa-onnx** (Apache-2.0) als Godot-Android-Plugin; es unterstützt
   Piper-VITS-Modelle und wäre auch F-Droid-freundlich (permissiv).
2. Einen eigenen Piper-Android-Port bauen (espeak-ng → GPLv3; dann gelten die
   GPLv3-Pflichten auch für die Android-App).

Bis dahin bleibt die Android-App bei der System-TTS. Der Web-/Desktop-Release
enthält Piper fest und dokumentiert die GPLv3-Quellen in `SOURCE-OFFER.md`.

## Lizenzlage der APK

- App-Code: MIT (`LICENSE`).
- Schriften: Noto, OFL 1.1 (`LICENSES/OFL-1.1.txt`).
- Bilder: eigene Pixelart (`.aseprite`-Quellen).
- Tierstimmen: 14× CC0, 1× Public Domain, 2× CC BY
  (`LICENSES/ANIMAL-SOUNDS.md`; Namensnennung für Affe und Schwein).
- Keine GPL-Komponenten in der Android-APK; `THIRD-PARTY-NOTICES.md` und
  `LICENSES/` liegen in der APK bei.
