# F-Droid-Einreichung: Copy-and-paste

Vorher `tools/set_repo_url.sh` ausführen und den Tag `v1.5.0` pushen.
Das RFP-Issue #4891 ist angelegt; dort den neuen Tag/Kommentar ergänzen.

## RFP-Issue (Text)

**Wo:** <https://gitlab.com/fdroid/rfp/-/issues/new>

**Titel:** `RFP: Fill – Lern-App für Vorschule bis Klasse 4 (org.fill.learning)`

**Text:**

```markdown
### App

- **Name:** Fill
- **Package:** org.fill.learning
- **License:** MIT (Code); Fill Art License 1.0 (Kunst-Assets)
- **Category:** Education
- **Source:** https://github.com/antopelllo/fill
- **Mirror:** (optional) https://codeberg.org/DEINNAME/fill
- **Tag:** v1.5.0
- **Version:** 1.5.0 (versionCode 13)

### Beschreibung

Fill ist eine kindgerechte Lern-App für Vorschule bis Klasse 4. Sie übt
Mathematik, Deutsch, Englisch, erste Programmierkonzepte, Sachunterricht und
Medienkompetenz – mit Vorlesefunktion, echten Tierstimmen und drei
handgezeichneten Minigames. **Fills Wimmelwelt** bietet fünf Wasserfarben-
Szenen mit Hörsuche, Wissenskarten und Wimmel-Werkstatt für eigene Bilder.
FillCode bringt ein Garten-Spielfeld mit Block-Programmen, Hilfestufen,
Level-Karte, Bedingungen, Winter-Welt und „Bau dein Level“; Fill Catcher hat
Zeituhren für Extrazeit.
Der neue Limonaden-Garten führt mit Namensschildern, Wimmel-Tür und
beschrifteter Leiste durch die App; der Elternbereich enthält Lernbericht,
Kompetenz-Heatmap, Wochenplan und Export für bis zu vier Kinder. Die App ist
vollständig offline nutzbar, zeigt keine Werbung, sammelt keine Daten und hat
keine Internet-Berechtigung. Auf Android wird die System-TTS verwendet;
Piper/espeak-ng ist nicht in der APK.

### Build

- Godot 4.7.2 (FOSS), Export-Templates werden im prebuild geladen.
- Rezept: `fdroid/prebuild.sh` + `fdroid/build.sh`
- Ergebnis: unsigniertes APK (`Android F-Droid`-Preset), F-Droid signiert selbst.
- Android SDK: compile/target 36, minSdk 24, arm64-v8a.

### Lizenzen

- Quellcode, eigene Pixelart und eigene Lern-Musik: MIT (`LICENSE`)
- Mit Recraft erstellte Kunst-Assets: Fill Art License 1.0
  (`LICENSES/FILL-ART-LICENSE-1.0.txt`); Nutzung, Bearbeitung, Weitergabe und
  kommerzielle Nutzung erlaubt, kein Training von KI-Modellen mit den Assets.
  Dateiliste: `LICENSES/ART-ASSETS.md`
- Vom Auftraggeber gelieferte Aquarelle: separate schriftliche Freigabe
  (`ASSET_PROVENANCE.md`); nicht automatisch Teil der FAL
- Schriften: Noto, OFL 1.1 (`LICENSES/OFL-1.1.txt`)
- Tierstimmen: 14× CC0, 1× Public Domain, 2× CC BY
  (`LICENSES/ANIMAL-SOUNDS.md`)
- Keine Google Play Services, keine Werbe- oder Tracking-SDKs.

Die FAL ist keine OSI-Lizenz. F-Droid erlaubt für Artwork „less restrictive“
Lizenzen, solange die Weitergabe möglich ist; die FAL erlaubt das. Ob die
No-AI-Trainings-Bedingung als zusätzliche Einschränkung gewertet wird, ist
eine Einzelfallentscheidung. Der Quellcode bleibt MIT.

### Anti-Features

Keine Tracking-/Werbefeatures. Der Code ist MIT; die Kunst-Assets stehen unter
der Fill Art License 1.0. Falls F-Droid die FAL als „Non-Free Asset“ einstuft,
ist das die einzige Einschränkung.
```

## Kommentar zum RFP-Issue #4891 (1.5.0)

```markdown
Update: Fill 1.5.0 ist veröffentlicht.

- Tag: v1.5.0
- Version: 1.5.0 (versionCode 13)
- Änderungen: handgezeichnete Fill-Posen, Fächer-Icons, Icons, Bildbibliothek,
  Führerschein, Schneemann-/Organe-Puzzle, Sticker und Minigame-Items (MIT);
  FillCode zweite Ausbaustufe mit Garten-Spielfeld, Block-Programmleiste,
  Hilfestufen, Vorführung, Level-Karte, Code-Sternen, Bedingungen, Winter-Welt,
  „Bau dein Level“ und 18 eigenen Tönen; Fill-Catcher-Zeituhren (+2 s und
  seltene Uhr +10 s); Lemon-Jump-Trampolin und sichere Plattformen;
  44 Sammel-Sticker; 2.262 Aufgaben in 197 Abschnitten.
- Lizenzen: Quellcode, Handzeichnungen und eigene Lern-Musik MIT;
  Recraft-Kunst-Assets unter Fill Art License 1.0 (Weitergabe und kommerzielle
  Nutzung erlaubt, kein KI-Training).
- Android weiterhin ohne Internet-Berechtigung, ohne Tracking, System-TTS.

Die aktualisierten Metadaten liegen im Repo unter
`fdroid/org.fill.learning.yml` (Build für v1.5.0/versionCode 13).
```

## Kommentar zum RFP-Issue #4891 (1.4.0)

```markdown
Update: Fill 1.4.0 ist veröffentlicht.

- Tag: v1.4.0
- Version: 1.4.0 (versionCode 12)
- Änderungen: neu aufgebautes Hauptmenü mit Namensschildern, Wimmel-Tür und
  beschrifteter Leiste; Elternbereich mit Lernbericht in Alltagssprache,
  Kompetenz-Heatmap, adaptivem Wochenplan und Export; Fills Wimmelwelt mit
  fünf Szenen, Hörsuche und Wimmel-Werkstatt; handgezeichnete Minigames mit
  eigenen Musik-Loops und 20 neuen Sounds; gemalte Bildränder für alle
  Formate; Standardlautstärke 20 % für Musik und Systemtöne.
- Lizenzen: Quellcode und eigene Lern-Musik MIT; Recraft-Kunst-Assets unter
  Fill Art License 1.0 (Weitergabe und kommerzielle Nutzung erlaubt, kein
  KI-Training).
- Android weiterhin ohne Internet-Berechtigung, ohne Tracking, System-TTS.

Die aktualisierten Metadaten liegen im Repo unter
`fdroid/org.fill.learning.yml` (Build für v1.4.0/versionCode 12).
```

## Kommentar zum RFP-Issue #4891 (1.3.1)

```markdown
Update: Fill 1.3.1 ist veröffentlicht.

- Tag: v1.3.1
- Version: 1.3.1 (versionCode 11)
- Änderungen: Fills Wimmelwelt mit fünf Szenen und Wimmel-Werkstatt,
  Notizblatt fürs Rechnen, adaptiver Wochenplan/Lernreport mit bis zu vier
  Kindern, neue Aufgabentypen (Farben, Zahlenstrahl, Uhr, Waage, Bezahlen),
  modularer Code und 15 neue Produkt-Screenshots.
- Lizenzen: Quellcode MIT; Recraft-Kunst-Assets unter Fill Art License 1.0
  (Weitergabe und kommerzielle Nutzung erlaubt, kein KI-Training).
- Android weiterhin ohne Internet-Berechtigung, ohne Tracking, System-TTS.

Die aktualisierten Metadaten liegen im Repo unter
`fdroid/org.fill.learning.yml` (Build für v1.3.1/versionCode 11).
```

## Kommentar zum RFP-Issue #4891 (1.3.0)

```markdown
Update: Fill 1.3.0 ist veröffentlicht.

- Tag: v1.3.0
- Version: 1.3.0 (versionCode 10)
- Änderungen: Avatar-Editor mit 379 Bausteinen, 40 Sammel-Sticker,
  Lernmusik und TV-Modus für die Minigames; Fill Catcher und Lemon Jump
  mit Android-Neigungssteuerung; neue Wasserfarben-Cover.
- Lizenzen: Quellcode MIT; Recraft-Kunst-Assets unter Fill Art License 1.0
  (Weitergabe und kommerzielle Nutzung erlaubt, kein KI-Training).
- Android weiterhin ohne Internet-Berechtigung, ohne Tracking, System-TTS.

Die aktualisierten Metadaten liegen im Repo unter
`fdroid/org.fill.learning.yml` (Build für v1.3.0/versionCode 10).
```

## Kommentar zum RFP-Issue #4891 (1.2.0)

```markdown
Update: Fill 1.2.0 ist veröffentlicht.

- Tag: v1.2.0
- Version: 1.2.0 (versionCode 9)
- Änderungen: Limonaden-Garten als Startbildschirm, Medien-/Code-Führerschein
  mit Zertifikat, neue Wasserfarben-Illustrationen.
- Lizenzen: Quellcode MIT; die mit Recraft erstellten Kunst-Assets stehen
  unter der Fill Art License 1.0 (Weitergabe und kommerzielle Nutzung erlaubt,
  kein KI-Training). Dateiliste: LICENSES/ART-ASSETS.md.
- Android weiterhin ohne Internet-Berechtigung, ohne Tracking, System-TTS.

Die aktualisierten Metadaten liegen im Repo unter
`fdroid/org.fill.learning.yml` (Build für v1.2.0/versionCode 9).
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
- **Warum ist die App nicht komplett MIT?**
  Der Quellcode ist MIT. Die mit Recraft erstellten Kunst-Assets (Fill-Posen,
  Home-Bühnen, Führerschein, Zertifikat) stehen unter der Fill Art License 1.0.
  Diese erlaubt Nutzung, Bearbeitung, Weitergabe und kommerzielle Nutzung,
  untersagt aber das Training von KI-Modellen mit den Assets. Die Bedingung
  kommt aus der Recraft-AGB und wird transparent weitergegeben. Details:
  `LICENSES/ART-ASSETS.md`.
- **Warum keine Internet-Berechtigung?**
  Die App ist vollständig offline; Content-Pakete werden lokal importiert.
- **Reproduzierbarer Build?**
  `fdroid/prebuild.sh` pinnt Godot 4.7.2 und die Export-Templates; der Build
  nutzt keine proprietären Abhängigkeiten.
