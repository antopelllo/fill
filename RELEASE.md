# Release-Vorbereitung (P0)

Diese Datei ist die Abhakliste für die Veröffentlichung. Stand: 10.12.2026.

## Status

| Punkt | Status | Nachweis / nächster Schritt |
|---|---|---|
| Git-Repository | **erledigt** | `origin` = GitHub; 1.2.0 veröffentlicht (Tag `v1.2.0`) |
| GitHub-Release | **erledigt** | <https://github.com/antopelllo/fill/releases/tag/v1.2.0> mit APK, AAB, F-Droid-APK, itch-ZIP und SHA256 |
| Web-Export-Hänger | **erledigt** | Export nach `/tmp` und `build/web/` je 2–3 s, Exit 0; Bauskript prüft jetzt zusätzlich die Artefakte |
| Web-Build mit Piper | **im Browser geprüft** | Desktop-Chromium: DE 63.532 Bytes, EN 83.500 Bytes, keine Konsolenfehler |
| Web-Build ohne Piper | **im Browser geprüft** | 64 MB (1.2.0), Profil-Dialog und Limonaden-Garten laden, keine Konsolenfehler |
| Lizenz-/Credits-Bildschirm | **erledigt** | Elternbereich → „Über Fill & Lizenzen“, `tools/check_credits.gd` grün |
| Versionsnummer | **erledigt** | `application/config/version="1.2.0"`, im Credits-Screen sichtbar |
| Herkunfts-/Lizenznachweis | **aktualisiert** | `ASSET_PROVENANCE.md` und `LICENSES/ART-ASSETS.md` auf FAL 1.0; separate Client-Freigabe für die gelieferten Aquarelle weiterhin einholen |
| Android-Gerätetest | **offen** | Checkliste unten, Gerät per `adb` anschließen |
| Android-Gradle-Vorlage | **erledigt** | `tools/install_android_template.sh` (entpackt `android_source.zip`, setzt `android/.build_version`) |
| Release-Keystore | **erledigt (lokal)** | `~/.config/fill/fill-release.keystore`, Alias `fill`, Passwort separat; **sichern** |
| Release-APK | **erledigt** | `dist/fill-1.2.0/fill-1.2.0-release.apk` (49 MB), `apksigner` gültig |
| Play-AAB | **gebaut, wartet auf Closed Test** | `dist/fill-1.2.0/fill-1.2.0-play.aab` (49 MB), `jarsigner` gültig; Upload/Update erst zum offiziellen Release |
| F-Droid-APK | **erledigt** | `dist/fill-1.2.0/fill-1.2.0-fdroid-unsigned.apk` (49 MB) |
| itch.io-Web-ZIP | **erledigt** | `dist/fill-1.2.0/fill-1.2.0-itch-web.zip` (33 MB, `index.html` im Root) |
| itch.io-Seite | **veröffentlicht** | https://fill-a-gab-games.itch.io/fill-lernabenteuer |
| itch.io 1.2.0 | **erledigt** | butler: `html5` und `android` auf 1.2.0 (Builds #2663113/#2663115) |
| Store-Metadaten | **aktualisiert** | Texte in `docs/STORE_LISTING.md`, Icon/Feature-Grafik in `store/`; Datenschutz-URL gesetzt; sechs neue Screenshots (Garten, Führerschein, Zertifikat) in `store/screenshots/` für 1.2.0 |
| F-Droid-Metadaten | **aktualisiert, Einreichung offen** | `fdroid/org.fill.learning.yml` auf 1.2.0/`v1.2.0`; RFP #4891 muss noch kommentiert bzw. der fdroiddata-MR gestellt werden (GitLab-Login); Text in `docs/FDROID_SUBMISSION.md` |
| Markenrecherche „Fill“ | **offen** | Recherche links unten, vor kommerzieller Veröffentlichung |
| Content-Updates | **erledigt** | Offline-Pakete, Import im Elternbereich; `CONTENT_UPDATES.md` |

## 1. Release-Keystore

Der Keystore ist die Identität der App. **Einmal anlegen, sicher sichern.**
Geht er verloren, sind keine Updates im Play Store mehr möglich.

```bash
export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
export FILL_KEYSTORE_USER="fill"
tools/create_release_keystore.sh
```

Sicher aufbewahren (nicht im Repository):

- `fill-release.keystore`
- Passwort (Passwortmanager)
- Alias (`fill`)
- Zertifikats-Fingerprint (`keytool -list -v -keystore …`)

Das Skript legt die Datei mit `chmod 600` an; `*.keystore`, `*.jks`,
`*.p12`, `*.pepk` und lokale Signing-Properties sind in `.gitignore`.

**Wichtig:** `export_presets.cfg` bleibt absichtlich im Repository, damit
Beitragende und F-Droid bauen können. Trage dort **niemals** Keystore-Pfad oder
Passwort ein – Godot speichert beides im Klartext. Die Felder
`keystore/release*` und `keystore/debug*` müssen leer bleiben; Zugangsdaten
kommen ausschließlich über Umgebungsvariablen. `tools/check_repo_hygiene.py`
bricht den Build ab, wenn dort etwas eingetragen ist.

## 2. Signiertes AAB bauen

```bash
tools/install_android_template.sh          # einmalig, für Gradle-Build
export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
export FILL_KEYSTORE_PASSWORD="$(cat "$HOME/.config/fill/keystore-password.txt")"
tools/build_android_release.sh
# → build/android/fill-release.aab

# Alle Upload-Dateien auf einmal:
GODOT_BIN=/pfad/zu/godot tools/package_releases.sh
# → dist/fill-1.2.0/ (APK, AAB, F-Droid-APK, itch-ZIP, SHA256)
```

Das Skript übergibt die Zugangsdaten nur über die von Godot unterstützten
Umgebungsvariablen (`GODOT_ANDROID_KEYSTORE_RELEASE_*`). Sie landen **nicht** in
`export_presets.cfg`.

Die Gradle-Vorlage belegt entpackt ca. 1,1 GB unter `android/` und ist
vollständig per `.gitignore` ausgeschlossen. Sie wird nicht mit ausgeliefert.

Voraussetzungen:

- Android SDK + JDK in Godot unter *Editor → Editor-Einstellungen → Export →
  Android* hinterlegt.
- Export-Templates 4.7.2 installiert.
- `version/code` in `export_presets.cfg` vor jedem Upload erhöhen.

Signatur prüfen:

```bash
jarsigner -verify -verbose build/android/fill-release.aab | head
keytool -printcert -jarfile build/android/fill-release.aab
```

### Getestet am 03.12.2026

- Vorlage installiert, `android/.build_version` = `4.7.2.stable`.
- Signiertes AAB mit Release-Keystore gebaut (`fill-release.aab`, 29 MB).
- `jarsigner -verify`: gültig; `apksigner verify` für die Release-APK: gültig.
- Package `org.fill.learning`, versionCode 9, versionName 1.2.0,
  minSdk 24, targetSdk 36.

## 3. Google-Play-Pflichten

- [ ] `version/code` erhöht, `version/name` gesetzt
      (`tools/bump_app_version.sh 1.2.0 2`).
- [ ] Content-Pakete für dieses Release geprüft (`CONTENT_UPDATES.md` §5).
- [ ] Datenschutzerklärung: keine Datenerhebung, keine Netzwerkberechtigung,
      Daten bleiben lokal (`user://save_data.json`).
- [ ] Zielgruppe „Kinder“: keine Werbung, keine In-App-Käufe, kein Tracking.
- [ ] Store-Eintrag: Screenshots (Tablet + Handy, Querformat), Beschreibung,
      Icon 512×512, Feature-Grafik.
- [ ] Data-Safety-Formular: „keine Daten erfasst/übertragen“.
- [ ] Signiertes AAB im Play Console Upload testen (interner Testtrack).

## 4. Android-Gerätetest

APK installieren und starten:

```bash
adb devices
adb install -r build/android/fill-debug.apk
adb shell monkey -p org.fill.learning -c android.intent.category.LAUNCHER 1
adb logcat -c && sleep 3 && adb logcat -d > build/android/logcat-start.txt
```

Auf dem Gerät prüfen:

- [ ] Erster Start: Profil anlegen, Hauptmenü erscheint im Querformat.
- [ ] Safe Area: Notch/Statusleiste überdecken keine Buttons.
- [ ] Vorlesen: System-TTS liest Deutsch; Hinweis, falls keine Stimme installiert ist.
- [ ] Eine komplette Runde je Fach (Mathe, Deutsch, Englisch, Code, Sach, Medien).
- [ ] Mini-Game startet, Münze wird abgezogen, Highscore bleibt nach Neustart.
- [ ] Elternbereich: PIN setzen, Dashboard, „Über Fill & Lizenzen“, Lizenztexte lesbar.
- [ ] Elternbereich → Zusatzinhalte: Paket aus „Downloads“ importieren, Liste und Entfernen prüfen.
- [ ] Rotation/Split-Screen: App bleibt im Querformat, beide Landscape-Richtungen funktionieren, Layout bricht nicht.
- [ ] App in den Hintergrund und zurück: Fortschritt und laufende Aufgabe bleiben erhalten.
- [ ] Flugmodus: App startet und funktioniert vollständig offline.
- [ ] Speicher voll / App beenden: Save wird wiederhergestellt (`save_data.bak`).
- [ ] Gerät mit Android 7 (minSdk 24) und ein aktuelles Gerät.
- [ ] `adb logcat` enthält keine `ERROR`-/`SCRIPT ERROR`-Zeilen der App.

## 5. Markenrecherche „Fill“

„Fill“ ist ein häufiges Wort. Vor einer kommerziellen Veröffentlichung ist eine
Recherche in den relevanten Nizza-Klassen nötig:

- Klasse **9**: Lernsoftware, Apps, digitale Medien
- Klasse **41**: Bildung, Ausbildung, Online-Kurse
- Klasse **42**: Softwareentwicklung, SaaS

Recherche:

- DPMA-Register: <https://register.dpma.de/DPMAregister/marke/einsteiger>
- EUIPO eSearch: <https://euipo.europa.eu/eSearch/>
- WIPO Global Brand Database: <https://branddb.wipo.int/>

Die Recherche ist keine Rechtsberatung. Bei Treffern in Klasse 9/41/42 vor der
Veröffentlichung rechtliche Beratung einholen oder einen Zusatz im Namen wählen
(z. B. „Fill Lernwelt“).

## 6. Web-Veröffentlichung

```bash
GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64" tools/build_web.sh
# oder permissiv und klein:
FILL_NO_PIPER=1 GODOT_BIN=… tools/build_web.sh
```

- Standardbau: 306 MB inkl. Piper (GPLv3+ wegen espeak-ng) mit
  `SOURCE-OFFER.md` und `LICENSES/`.
- Permissiver Bau: ca. 43 MB, nur Browser-TTS.
- Vor dem Upload `build/web/` über HTTPS ausliefern (kein `file://`).
- itch.io: Querformat, Vollbild, `index.html` als Einstieg.
- Direkt-Upload: `tools/install_butler.sh`, einmalig `butler login`, dann
  `tools/publish_itch.sh --build --with-apk`. Ziel und Channel lassen sich über
  `ITCH_TARGET`/`ITCH_CHANNEL` überschreiben (Standard:
  `fill-a-gab-games/fill-lernabenteuer:html5`). Beim ersten Push den Channel
  im Dashboard unter *Uploads* als „Play in browser“ markieren und alte
  manuelle Uploads löschen.

## 7. Automatische Prüfungen

```bash
GODOT_BIN=/pfad/zu/godot tools/run_checks.sh
```

Das umfasst Inhalte, Marken, Import, SaveManager (PIN-Hash, Sperre,
Backup-Fallback), 25 Szenen, Lesson-UI (Kopfzeile/Memory-Barrierefreiheit),
Credits und 35.500 Mathe-Aufgaben. Alle Schritte
müssen mit Exit-Code 0 enden; dieselbe Prüfung läuft in der CI.
