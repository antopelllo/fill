# F-Droid-Einreichung: Copy-and-paste

Vorher `tools/set_repo_url.sh` ausführen und den Tag `v1.0.0` pushen.

## RFP-Issue (Text)

**Wo:** <https://forum.f-droid.org/c/requests-for-packaging/11>

**Titel:** `RFP: Fill – Lern-App für Vorschule bis Klasse 4 (org.fill.learning)`

**Text:**

```markdown
### App

- **Name:** Fill
- **Package:** org.fill.learning
- **License:** MIT
- **Category:** Education
- **Source:** https://github.com/antopelllo/fill
- **Mirror:** (optional) https://codeberg.org/DEINNAME/fill
- **Tag:** v1.0.0
- **Version:** 1.0.0 (versionCode 1)

### Beschreibung

Fill ist eine kindgerechte Lern-App für Vorschule bis Klasse 4. Sie übt
Mathematik, Deutsch, Englisch, erste Programmierkonzepte, Sachunterricht und
Medienkompetenz – mit Vorlesefunktion, echten Tierstimmen und drei Minigames.
Die App ist vollständig offline nutzbar, zeigt keine Werbung, sammelt keine
Daten und hat keine Internet-Berechtigung. Auf Android wird die System-TTS
verwendet; Piper/espeak-ng ist nicht in der APK.

### Build

- Godot 4.7.2 (FOSS), Export-Templates werden im prebuild geladen.
- Rezept: `fdroid/prebuild.sh` + `fdroid/build.sh`
- Ergebnis: unsigniertes APK (`Android F-Droid`-Preset), F-Droid signiert selbst.
- Android SDK: compile/target 36, minSdk 24, arm64-v8a.

### Lizenzen

- Code und eigene Grafiken: MIT (`LICENSE`)
- Schriften: Noto, OFL 1.1 (`LICENSES/OFL-1.1.txt`)
- Tierstimmen: 14× CC0, 1× Public Domain, 2× CC BY
  (`LICENSES/ANIMAL-SOUNDS.md`)
- Keine Google Play Services, keine Werbe- oder Tracking-SDKs.

### Anti-Features

Keine.
```

## Merge Request im fdroiddata-Repo

1. `https://gitlab.com/fdroid/fdroiddata` forken.
2. `metadata/org.fill.learning.yml` aus diesem Projekt übernehmen (URLs vorher
   ersetzen).
3. Lokal prüfen:

   ```bash
   fdroid rewritemeta org.fill.learning
   fdroid lint org.fill.learning
   fdroid build org.fill.learning
   ```

4. Commit-Nachricht: `New app: Fill (org.fill.learning)`.
5. MR gegen `master` mit dem RFP-Issue verlinken.

## Häufige Rückfragen

- **Warum ist GPL-Code im Repo, aber nicht in der APK?**
  `assets/tts/web/piper_phonemize.*` gehört zum Web-Build (Piper/espeak-ng).
  Der Android-Export schließt `assets/tts/*` aus und nutzt die System-TTS.
- **Sind die Tierstimmen frei?**
  Ja: 14× CC0, 1× Public Domain, 2× CC BY mit Namensnennung; Details in
  `LICENSES/ANIMAL-SOUNDS.md`.
- **Warum keine Internet-Berechtigung?**
  Die App ist vollständig offline; Content-Pakete werden lokal importiert.
- **Reproduzierbarer Build?**
  `fdroid/prebuild.sh` pinnt Godot 4.7.2 und die Export-Templates; der Build
  nutzt keine proprietären Abhängigkeiten.
