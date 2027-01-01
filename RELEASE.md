# Release-Abhakliste

Stand: 01.01.2027. Vorbereitet ist die Erstveröffentlichung **1.0.0**
(versionCode 17) im neuen Repo `antopelllo/fill`. Ablauf:
[`MAINTENANCE.md`](MAINTENANCE.md) §3 und
[`docs/RELEASE_GUIDE.md`](docs/RELEASE_GUIDE.md).

## Status

| Punkt | Status | Nachweis / nächster Schritt |
|---|---|---|
| Version, CHANGELOG, F-Droid-Metadaten | erledigt | 1.0.0 / versionCode 17 in `project.godot`, `export_presets.cfg`, `fdroid/org.fill.learning.yml` |
| Repo und Tag | offen | neues Repo `antopelllo/fill`, Start-Commit, Tag `v1.0.0`, Push |
| Release-APK / Play-AAB / F-Droid-APK | offen | `tools/package_releases.sh` → `dist/fill-1.0.0/`, Signaturen prüfen |
| GitHub-Release 1.0.0 | offen | APK, AAB, F-Droid-APK, itch-ZIP, SHA256 |
| Web / itch.io | offen | `tools/publish_itch.sh --build --with-apk` (`html5` und `android`) |
| Credits-/Lizenzbildschirm | erledigt | Elternbereich → „Über Fill & Lizenzen“ (`check_credits.gd`) |
| Herkunfts-/Lizenznachweis | erledigt | `NOTICE`, `ASSET_PROVENANCE.md`, `LICENSES/ART-ASSETS.md`: Bilder CC BY-NC-SA 4.0 |
| Store-Texte und Screenshots | erledigt | `docs/STORE_LISTING.md`, 18 Screenshots in `store/` + `docs/` |
| Feature-Grafik / itch-Cover | erledigt | `tools/generate_store_graphics.py` (Zitronengarten) |
| Vorstellungsvideo | offen | `tools/make_promo_video.sh` → YouTube → URL in Play eintragen |
| Google Play | offen | AAB 1.0.0 (versionCode 17) in den geschlossenen Test laden, dann Rollout (Play-Login) |
| F-Droid | offen | RFP <https://gitlab.com/fdroid/rfp/-/work_items/4891> auf 1.0.0 aktualisieren (Anti-Feature NonFreeAssets); `fdroiddata`-MR (`docs/FDROID_SUBMISSION.md`) |
| Android-Gerätetest | offen | Checkliste §3 |
| Release-Keystore | lokal vorhanden | `~/.config/fill/fill-release.keystore`; Backup außerhalb des Rechners sichern |
| Markenrecherche „Fill“ | offen | §4 |
| Spendenlink | offen | `DONATION_URL` in `ParentDashboard.gd` leer; Einverständnis des Vereins einholen |

## 1. Vor dem Build

- [ ] `tools/bump_app_version.sh X.Y.Z N` (versionCode steigt immer; nach
      1.0.0/17 z. B. `tools/bump_app_version.sh 1.1.0 18`).
- [ ] Doku und Zähler laut `MAINTENANCE.md` §3.2.
- [ ] `GODOT_BIN=… tools/run_checks.sh` grün (Inhalte, Doku-Abgleich,
      Szenen, UI, Wimmelwelt und 35.500 Mathe-Aufgaben).
- [ ] `python3 tools/check_repo_hygiene.py` grün; `export_presets.cfg` ohne
      Keystore-Daten.

## 2. Google-Play-Pflichten

- [x] Keine Datenerhebung, keine Netzwerkberechtigung, Daten nur lokal
      (`user://save_data.json`).
- [x] Zielgruppe Kinder: keine Werbung, keine Käufe, kein Tracking.
- [x] Data-Safety: „keine Daten erfasst/übertragen“.
- [x] Icon 512×512, Feature-Grafik, Querformat-Screenshots.
- [ ] Vorstellungsvideo als YouTube-URL.
- [ ] Signiertes AAB im Testtrack geprüft, dann Produktion (gestaffelt).

## 3. Android-Gerätetest

```bash
adb install -r dist/fill-X.Y.Z/fill-X.Y.Z-release.apk
adb shell monkey -p org.fill.learning -c android.intent.category.LAUNCHER 1
adb logcat -d | grep -i "error" | head
```

- [ ] Erster Start: Profil anlegen, Hauptmenü im Querformat.
- [ ] Safe Area: Notch/Statusleiste verdecken keine Knöpfe.
- [ ] System-TTS liest Deutsch; Hinweis, wenn keine Stimme installiert ist.
- [ ] Eine Runde je Fach, FillCode mit Touch, Wimmelwelt (Zoom, Einfärben).
- [ ] Mini-Spiel: Münze wird abgezogen, Neigungssensor, Highscore bleibt.
- [ ] Android-Zurück-Taste in Menüs, Lektionen und Spielen.
- [ ] Elternbereich: PIN, Bericht, Lizenztexte, Paket aus „Downloads“
      importieren und entfernen.
- [ ] Hintergrund/Vordergrund, Flugmodus, beide Querformat-Richtungen.
- [ ] Altes Gerät (Android 7, minSdk 24) und aktuelles Gerät.
- [ ] `adb logcat` ohne `SCRIPT ERROR` der App.

## 4. Markenrecherche „Fill“

Vor einer kommerziellen Veröffentlichung in den Nizza-Klassen 9, 41 und 42
prüfen: [DPMA](https://register.dpma.de/DPMAregister/marke/einsteiger),
[EUIPO eSearch](https://euipo.europa.eu/eSearch/),
[WIPO Brand Database](https://branddb.wipo.int/). Keine Rechtsberatung; bei
Treffern rechtlich beraten lassen oder einen Namenszusatz wählen.

## 5. Keystore

Der Keystore ist die Identität der App; ohne ihn keine Play-Updates.

```bash
export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
tools/create_release_keystore.sh      # nur einmalig
```

Keystore, Passwort, Alias (`fill`) und Fingerprint im Passwortmanager bzw. auf
einem verschlüsselten Datenträger sichern. Nichts davon ins Repository.
