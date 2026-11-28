# Sicherheit

## Unterstützte Versionen

Sicherheitsupdates werden für die jeweils neueste Release-Version bereitgestellt.
Aktuell: **1.0.1**.

## Sicherheitslücke melden

Bitte **keine** sensiblen Details (Tokens, Keystore-Passwörter, private Daten)
in einem öffentlichen GitHub-Issue posten. Öffne stattdessen ein kurzes Issue
ohne Details und bitte um einen privaten Kontaktweg:

<https://github.com/antopelllo/fill/issues>

## Keystore und Zugangsdaten

- Der Release-Keystore liegt **außerhalb** des Repositories, z. B. unter
  `~/.config/fill/fill-release.keystore`. Er wird nie committet.
- Passwörter werden nur über Umgebungsvariablen an
  `tools/build_android_release.sh` übergeben:
  `FILL_KEYSTORE`, `FILL_KEYSTORE_PASSWORD`, `FILL_KEYSTORE_USER`.
- `export_presets.cfg` bleibt im Repository, damit alle das Projekt bauen
  können. Die Felder `keystore/release`, `keystore/release_user`,
  `keystore/release_password` und die Debug-Felder müssen dort **leer** bleiben.
  Godot speichert eingetragene Passwörter im Klartext in dieser Datei.
- `.gitignore` schließt `*.keystore`, `*.jks`, `*.p12`, `*.pepk`,
  `keystore.properties`, `key.properties`, `signing.properties` und
  `export_presets.local.cfg` aus.
- `python3 tools/check_repo_hygiene.py` prüft vor jedem Release:
  leere Keystore-Felder, keine Schlüsseldateien, keine Build-Artefakte, keine
  großen Binärdateien und keine offensichtlichen Token-/Private-Key-Muster.

## Falls doch ein Secret committet wurde

1. Secret sofort widerrufen/rotieren (Token löschen, Keystore neu erstellen).
2. Datei aus dem aktuellen Stand entfernen und committen.
3. Geschichte bereinigen (`git filter-repo` oder BFG) und Force-Push nur nach
   Absprache, da alle Klone neu gezogen werden müssen.
4. GitHub Secret Scanning / Push Protection im Repository aktiv lassen.

## Build-Artefakte und große Binärdateien

- `build/`, `dist/`, `android/` und `.godot/` sind ignoriert.
- Piper-Binaries, ONNX-Stimmen und WASM-Dateien werden nicht getrackt, sondern
  bei Bedarf mit `tools/fetch_piper.sh` geladen. Die MIT-Browser-Brücke
  `assets/tts/web/fill_tts.js` bleibt im Repo, weil sie zum Bauen gebraucht wird.
- Release-Dateien liegen in GitHub Releases und auf itch.io, nicht im Git.

## Datenschutz

Die Android-App hat keine Internet-Berechtigung, kein Tracking und keine
Werbe-SDKs. Details: [PRIVACY.md](PRIVACY.md) und
<https://antopelllo.github.io/fill/privacy.html>.
