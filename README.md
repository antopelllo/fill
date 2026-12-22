# Fill – All-in-One Lernplattform

Fill ist eine kindgerechte Lern-App für Vorschule bis Klasse 4. Die Zitrone **Fill**
begleitet die Kinder durch **FillMath**, **FillDeutsch**, **FillEnglish**,
**FillCode**, **FillSach** und **FillMedien**. Die App ist modular erweiterbar, läuft im Querformat und ist für
Android (APK/AAB), Web (HTML5/itch.io) und F-Droid gedacht.

- Engine: Godot 4.7 (GDScript), GL Compatibility
- Auflösung: 1280×720, Landscape, `canvas_items`-Stretch
- Speicherung: lokal in `user://save_data.json` (atomar mit `.tmp` + `.bak`)
- Sprachausgabe: Standard System-/Browser-TTS; Piper (neuronal, offline) fest im itch.io-Web-Build (Deutsch/Englisch, Medium) und optional auf Linux; im Elternbereich abschaltbar; Musik, Systemtöne, Tierstimmen/Geräusche/Audio und Sprache haben getrennte Lautstärkeregler. Der eigene ruhige Lern-Loop „Fill's Lernzeit“ (72 s, 80 BPM) läuft über `MusicManager`.
- Mini-Games: Fill Flight, Lemon Jump, Fill Catcher – mit Countdown, Pause,
  Medaillen, Sammelobjekten, Combos/Fieber-Modus, Partikeln und Screenshake;
  neue Wasserfarben-Bühnen und animierter Fill, auf Desktop im Retro-TV-Gehäuse;
  Lemon Jump und Fill Catcher steuern auf Android zusätzlich per Neigungssensor;
  eigene Mini-Game-Musik-Loops (mit Ardour produziert) und 21 synthetische
  Soundeffekte unter `assets/audio/minigames/`
- **Fills Wimmelwelt:** Suchen, finden, Fakten hören, Sterne sammeln; dazu die
  PIN-geschützte **Wimmel-Werkstatt** für eigene Bilder. Eigene Wimmelbilder
  werden als Lektionen gespeichert und erscheinen ausschließlich unter
  „Meine Lektionen“. Enthält fünf dichte Wasserfarben-Szenen aus Recraft:
  **„Am Hafen“**, **„Wald und Wiese“**, **„Unsere Stadt“**,
  **„Wasser, Energie und Klima“** und **„Medienwerkstatt“**. Jede Szene hat
  eine **Hörsuche**: Ton abspielen und das passende Ding im Bild finden.
  Ziele lassen sich in einer Großansicht öffnen; die Wimmelwelt läuft ohne
  TV-Gehäuse im Vollbild.
- Keine Werbung, keine In-App-Käufe, keine Netzwerk-/Tracking-Dienste
- Sprache der Oberfläche: Deutsch

<img src="store/feature-graphic-1024x500.png" alt="Fill 1.5.0 – Fills Limonaden-Garten, Wimmelwelt und Medien-Führerschein im Wasserfarben-Stil." width="100%">

Die verbindliche Modul- und Pfadübersicht steht in [`ARCHITECTURE.md`](ARCHITECTURE.md).
Der aktuelle Arbeitsstand, Builds und nächste Schritte stehen in
[`HANDOFF.md`](HANDOFF.md). Die Produkt-Spezifikation liegt unter
`prudukt-spezifikation/PRD`.

**Links:** [GitHub-Repository](https://github.com/antopelllo/fill) ·
[Releases](https://github.com/antopelllo/fill/releases) ·
[itch.io](https://fill-a-gab-games.itch.io/fill-lernabenteuer) ·
[Datenschutz](https://antopelllo.github.io/fill/privacy.html)

---

## Neu in 1.5.0

- **Handgezeichnete Kunst in der ganzen App:** neue Fill-Posen (Jubel,
  Standard, Rückansicht), alle sechs Fächer-Icons, Haus/Glühbirne/Lautsprecher,
  Play/Haken/Kreuz/Schloss/Wiederholen/Herz, Bildbibliotheks-Motive,
  Führerschein-Icons, Badges und Nummernschild, Schneemann- und
  Organe-Puzzle-Teile, Sticker, Fill-Catcher-Items und die Lemon-Jump-
  Bruchplattform sind eigene Zeichnungen unter MIT. Alte Fassungen liegen im
  Archiv `assets/alt/`.
- **FillCode, zweite Ausbaustufe:** Garten-Spielfeld mit Fill als Figur,
  Block-Programmleiste mit Einfügemarke, drei Hilfestufen, Vorführung,
  Level-Karte mit 10 Leveln und Münz-Bonus, vier Code-Sterne-Sticker,
  „Wiederhole bis Ziel“ und „Wenn-Dann“ in Klasse 4, Winter-Welt,
  „Bau dein Level“ für Kinder und 18 eigene `code_*`-Töne. Insgesamt
  **2.262 Aufgaben in 197 Abschnitten**.
- **Fill Catcher mit Zeituhren:** handgezeichnete Zitrone, Stern, regelmäßige
  Uhr (+2 s) und seltene Uhr (+10 s) mit eigenem Sound und Leuchteffekt;
  Lemon Jump zeigt beim Trampolin eine Bounce-Animation und bleibt über
  200 geprüfte Plattformen sicher erreichbar.
- **44 Sammel-Sticker**, einheitliche Fächer-Icons in allen Ansichten, eine
  Karte „Fill unterstützen“ im Elternbereich (Spendenlink folgt) und ein mit
  dem Finger scrollbares Sticker-Album.

## Screenshots

Echte Aufnahmen aus Fill 1.5.0 (1280 × 720), aufgenommen mit
`tools/_shot_product.gd`:

<img src="store/screenshots/01-hauptmenue.png" alt="Fills Limonaden-Garten: Startbildschirm mit Namensschildern, Wimmel-Tür, Tagesziel, Münzen, Lektionen, Stickern, Spielen und Elternbereich." width="100%">

**Fills Limonaden-Garten** – der neue Startbildschirm mit Namensschildern, Wimmel-Tür, „Weiter“-Schild, Tagesziel, Münzen, Lektionen, Stickern, Spielen und Elternbereich.

<table>
  <tr>
    <td width="50%"><img src="store/screenshots/02-mathe.png" alt="FillMath: Aufgabe 7 + 5 mit dem Zahlenblock und eingegebener Antwort 12." width="100%"><br><sub>FillMath: Plus und Minus mit dem großen Zahlenblock.</sub></td>
    <td width="50%"><img src="store/screenshots/03-deutsch.png" alt="FillDeutsch: Bild zum Wort Ente aus vier Tierbildern auswählen." width="100%"><br><sub>FillDeutsch: Bilder erkennen und Wörter zuordnen.</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="store/screenshots/04-englisch.png" alt="FillEnglish: Listen and drag the correct picture mit Schuh, Hut und Hose." width="100%"><br><sub>FillEnglish: Hören, verstehen und Bilder ziehen.</sub></td>
    <td width="50%"><img src="store/screenshots/05-tierstimme.png" alt="Sachunterricht: Tierstimme anhören und das richtige Tier auswählen." width="100%"><br><sub>FillSach: echte Tierstimmen hören und Tiere erkennen.</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="store/screenshots/06-code.png" alt="FillCode: Fill läuft durch den Garten, das Programm besteht aus Blöcken mit einem Wiederhole-Block, der gerade abläuft." width="100%"><br><sub>FillCode: Wege programmieren mit Blöcken, Wiederholungen und Zitronen sammeln.</sub></td>
    <td width="50%"><img src="store/screenshots/08-minigames.png" alt="Minigame-Auswahl mit Fill Flight, Lemon Jump, Fill Catcher und Fills Wimmelwelt." width="100%"><br><sub>Minigames und Wimmelwelt im Spielplatz.</sub></td>
  </tr>
</table>

<img src="store/screenshots/07-wimmelwelt.png" alt="Fills Wimmelwelt: Am Hafen mit Suchauftrag, Zielbildern und Fortschritt." width="100%">

**Fills Wimmelwelt** – „Am Hafen“: Suchen, finden, Fakten anhören und Sterne sammeln.

<img src="store/screenshots/09-fuehrerschein.png" alt="Medien-Führerschein: Wasserfarben-Reise mit Modul-Knoten, Prüfungsflagge und Zertifikat-Emblem." width="100%">

**Medien- und Code-Führerschein** – fünf Stufen auf einer ruhigen Wasserfarben-Reise, Prüfungen mit Stempeln und ein Zertifikat zum Speichern.

<table>
  <tr>
    <td width="50%"><img src="store/screenshots/10-zertifikat.png" alt="Ausgestelltes Medien-Führerschein-Zertifikat mit Modulen und Stempel." width="100%"><br><sub>Geschafft: Das Zertifikat lässt sich direkt als Bild speichern.</sub></td>
    <td width="50%"><img src="store/screenshots/11-avatar-editor.png" alt="Avatar-Editor: Dein Profil mit Live-Vorschau, Klasse und Kleidungsauswahl." width="100%"><br><sub>Avatar-Editor: 379 Bausteine, Live-Vorschau und 300 Presets.</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="store/screenshots/12-sticker-album.png" alt="Sticker-Album mit goldenen Sammel-Stickern, NEU-Badges und Fortschritt 13 von 44." width="100%"><br><sub>44 Sammel-Sticker mit Gold-Glanz, NEU-Badges und Münzbelohnung.</sub></td>
    <td width="50%"><img src="store/screenshots/13-elternbereich.png" alt="Elternbereich: neuer Bericht mit Zusammenfassung „Lena ist gut dabei!“, Fächerstatus und Stärken." width="100%"><br><sub>Elternbereich: neuer Bericht in Alltagssprache mit Ampel, Fächerstatus und Tipps.</sub></td>
  </tr>
</table>

<table>
  <tr>
    <td width="50%"><img src="store/screenshots/14-lernreport-heatmap.png" alt="Lernreport mit Kompetenz-Heatmap pro Fach und Klasse." width="100%"><br><sub>Kompetenz-Heatmap pro Fach und Klasse.</sub></td>
    <td width="50%"><img src="store/screenshots/15-lernreport-aufgaben.png" alt="Aufgaben, die noch haken: konkrete Aufgaben mit Fach, Thema, Fehlversuchen und Fälligkeit." width="100%"><br><sub>Aufgaben, die noch haken: mit Fach, Thema und Fehlversuchen.</sub></td>
  </tr>
</table>

<img src="store/screenshots/16-elternbereich-wochenplan.png" alt="Elternbereich: adaptiver Wochenplan mit Wiederholungen, neuen Themen und Zeitbudget." width="100%">

**Adaptiver Wochenplan** – Wiederholungen zuerst, dann das nächste Lernziel – passend zur verfügbaren Lernzeit pro Tag.

Im Browser spielen: [fill-a-gab-games.itch.io/fill-lernabenteuer](https://fill-a-gab-games.itch.io/fill-lernabenteuer)

---

## 1. Projekt starten

### Voraussetzungen

- [Godot 4.7](https://godotengine.org/download) oder neuer (Standardversion, keine .NET-Variante)
- Optional für Android: JDK 17, Android Studio mit SDK (API 34+)
- Optional für Web: ein lokaler HTTP-Server (z. B. `python3 -m http.server`)

### Öffnen und starten

1. Godot starten → **Import** → `project.godot` im Projektordner auswählen.
2. Projekt öffnen und mit **F5** starten.
3. Beim ersten Start wird automatisch ein Spielstand mit Default-Werten angelegt.

Alternativ per Kommandozeile:

```bash
godot --path . --editor
godot --path .
```

### Steuerung

- Alles per Touch/Maus; im Editor ist „Touch aus Maus emulieren“ aktiviert.
- Beim ersten Start führt ein kurzes Profil-Onboarding zu Name, Avatar und Klasse;
  der Avatar-Editor bietet 2 Geschlechter, 8 Hauttöne, 12 Frisuren, 10 Haarfarben,
  8 Outfits, 10 Accessoires und 4 Hintergründe zum freien Kombinieren. Name,
  Avatar und Klasse lassen sich später über den Profil-Button im Hauptmenü ändern.
- Vorlesen startet nur auf ausdrücklichen Klick auf Fill bzw. den Lautsprecher.
- In Fill Flight: Screen-Tap, Mausklick oder Leertaste = Hüpfen.
- Zurück-Navigation ist auf jedem Bildschirm möglich.

---

## 2. Projektstruktur (Kurzfassung)

```text
res://
├── ARCHITECTURE.md        Datei-Map, APIs, Save-Schema, Fahrplan
├── README.md              diese Anleitung
├── LICENSE                MIT-Lizenz (Code + eigene Pixelart + Handzeichnungen + eigene Musik)
├── NOTICE                 Lizenzübersicht: Code/Musik MIT, Kunst-Assets FAL
├── LICENSES/              Volltexte (MIT, OFL, GPL-3.0, Fill Art License) + ART-ASSETS.md + MUSIC.md
├── THIRD-PARTY-NOTICES.md Fremdlizenzen und optionale Pakete
├── LICENSE_AUDIT.md       Lizenz-, Marken- und TTS-Audit
├── ASSET_PROVENANCE.md    Herkunftsnachweis für Grafiken, Texte und Töne
├── RELEASE.md             P0-Abhakliste für Veröffentlichung (Keystore, Gerät, Marke)
├── MAINTENANCE.md         Abhakliste: aktualisieren, veröffentlichen, verteilen
├── CHANGELOG.md           Versionshistorie
├── PRIVACY.md             Datenschutzerklärung (Play/F-Droid/Web)
├── SECURITY.md            Keystore-/Secret-Regeln und Meldeweg
├── docs/                  Release-Guide, Store-Texte, F-Droid/Play/itch-Anleitung,
│                          Asset-Produktionsplan (Wasserfarben-Storybook)
├── store/                 Icon 512×512 und Feature-Grafik 1024×500
├── dist/                  lokale Release-Artefakte (nicht im Git)
├── CONTENT_UPDATES.md     Content-Pakete: Format, Workflow, Verteilung, Rollback
├── creator/               Fill Content Creator (eigenständiges HTML-Tool)
├── export_presets.cfg     Web-, Android-APK- und Android-AAB-Presets
├── tools/build_web.sh     Web-Export + Piper-Paket (Medium für itch.io)
├── tools/build_android_release.sh  Signiertes AAB (Play Store)
├── tools/create_release_keystore.sh Release-Keystore anlegen
├── tools/install_android_template.sh Android-Gradle-Vorlage installieren
├── tools/package_releases.sh  APK, AAB und itch-ZIP bauen/paketieren
├── tools/install_butler.sh  itch.io-butler installieren/aktualisieren
├── tools/publish_itch.sh   Web-Build direkt zu itch.io hochladen
├── tools/set_repo_url.sh  GitHub-/Codeberg-URL in Metadaten einsetzen
├── tools/fetch_piper.sh   Piper-Paket/Stimmen laden (nicht im Repo)
├── tools/check_brands.py  Marken-Check für Inhalte und UI-Texte
├── tools/check_animal_sounds.py Manifest, Lizenzen und Geräusche-Aufgaben
├── tools/check_repo_hygiene.py Keystore-/Secret-/Build-Artefakt-Check
├── tools/check_docs_sync.py Version, Zähler und Screenshot-Kopien abgleichen
├── tools/check_credits.gd Rauchtest für den Lizenz-/Credits-Bildschirm
├── tools/check_save.gd    PIN/Save-Tests (isoliertes Test-Verzeichnis)
├── tools/check_scenes.gd  Szenen-Rauchtest (31 Szenen)
├── tools/check_lemon_jump.gd Android-Neigung, Deadzone und Sensor-Fallback
├── tools/check_spot_error.gd „Fehler finden“: Editor, Anzeige und Altaufgaben
├── tools/check_learn_quiz.gd Lernkarten-Quiz: Merksätze in Vorschau/Popup
├── tools/test_minigame_animations.gd Posen, Schatten und Gyro-Steuerung
├── tools/check_lesson_ui.gd Kopfzeile + Memory-Barrierefreiheit
├── tools/check_content_packs.gd Paket-Import/-Override/-Loader-Test
├── tools/build_content_pack.py  Content-Paket bauen und prüfen
├── tools/generate_creator_images.py Bildliste für den Creator erzeugen
├── tools/release_content_pack.sh Content-Release bauen/taggen
├── tools/bump_app_version.sh     App-Version + versionCode setzen
├── tools/run_checks.sh    alle Prüfungen in einem Lauf
├── .github/workflows/ci.yml CI für Inhalte und Godot-Tests
├── .github/workflows/content-release.yml Content-Pakete als GitHub-Release
├── project.godot          Autoloads, Landscape, Renderer, App-Icon, Version
├── main.tscn              Einstiegsszene
├── assets/                audio, fonts, mascot, ui, tts
│                          ui/lessons/: Lernraum + Kartenpapier für „Meine Lektionen“
├── data/lessons/          JSON-Lehrpfade (deutsch_k0–k4, english_k1–k4, code_k0–k4)
├── data/task_types.json   gemeinsame Typdefinition für Generator und Creator
├── data/content_packs/    Beispiel-Spec für Content-Pakete
└── src/
    ├── autoload/          SaveManager, CoinManager, TaskLibrary, ContentPacks,
    │                      SubjectRegistry, AnalyticsManager, SFXManager,
    │                      AnimalSounds, TTSManager, LessonLaunchManager
    ├── core_ui/           Hauptmenü, GradeSelector, LessonShell, Numpad,
    │                      Voll-Tastatur, ProgressTracker, Drag & Drop,
    │                      MyLessonsView (eigene Lektionen),
    │                      CreditsView (Über Fill & Lizenzen)
    ├── parent_zone/       PIN, Erwachsenen-Aufgabe, Dashboard, Analytics-Tabs,
    │                      Aufgaben-Generator, Asset-Auswahl, Credits-Zugang,
    │                      Zusatzinhalte (ContentPacksView)
    ├── subjects/          fill_math, fill_deutsch (isoliert pro Fach)
    └── minigames/         fill_flight
```

---

## 3. Autoloads & Speicherung

| Autoload | Aufgabe |
|---|---|
| `SaveManager` | Atomares Speichern/Laden, `.tmp`/`.bak`-Backup, PIN, Einstellungen |
| `CoinManager` | Münzstand, Aufladen/Ausgeben, Transaktions-Signale |
| `SubjectRegistry` | Registrierung aller Fächer, Aktiv-Status, Szenen-Pfade |
| `AnalyticsManager` | Erfolgsquote, abgeschlossene Abschnitte, Lernzeit |
| `SFXManager` | Prozedurale Sounds, Mini-Game-Sounds (`assets/audio/minigames/mg_*.ogg`) + Tierstimmen/Geräusche (`play_animal`) + optionales Custom-Audio |
| `MusicManager` | Lern-Loop „Fill's Lernzeit“ (`assets/audio/music/fill_study_loop.ogg`) und Mini-Game-Loops (`play_track`) mit Eltern-Regler |
| `AnimalSounds` | Tierstimmen und Geräusche aus `data/animal_sounds.json`: Liste, Labels, Bildpfade, Wiedergabe |
| `TTSManager` | Vorlesen: System-/Browser-TTS; Piper im itch-Web-Build fest (de/en, Medium), Linux optional; per Settings-Toggle abschaltbar |
| `BreakReminder` | Nicht-blockierender Pausenhinweis nach der im Elternbereich gewählten Zeit |
| `ContentPacks` | Offline-Content-Pakete: Import, Validierung, Overrides, Entfernen |

### Speicherorte

- Desktop: `%APPDATA%/Godot/app_userdata/Fill/` bzw. `~/.local/share/godot/app_userdata/Fill/`
- Android: app-interner Speicher (`user://`)
- Web: IndexedDB des Browsers

Dateien: `save_data.json`, `save_data.json.tmp`, `save_data.bak`.
Der Spielstand wird nie direkt überschrieben: erst `.tmp` schreiben und prüfen,
dann das alte Save als `.bak` sichern und `.tmp` atomar umbenennen.

### Zurücksetzen

Elternbereich → **Fortschritt löschen** (nach PIN/Erwachsenen-Aufgabe) löscht
Münzen, Fortschritt, Analysen und Highscores; die Eltern-PIN und Einstellungen
bleiben erhalten. Zum vollständigen Löschen kann die App-Datei über die
Betriebssystem-Einstellungen entfernt werden.

### Zusatzinhalte (ohne App-Update)

Elternbereich → **Zusatzinhalte** → „Paket importieren …“. Pakete sind reine
JSON-Dateien (`fill.contentpack`, Version 1); es wird kein Code ausgeführt und
nichts übertragen. Neue Abschnitte werden angehängt, gleiche Abschnitts-IDs
ersetzen den Basisabschnitt (Content-Patch). Importierte Pakete lassen sich
unter **Zusatzinhalte → Bearbeiten** direkt im Elternbereich ändern (Aufgaben
ergänzen, korrigieren, löschen); gespeichert wird lokal mit `.bak`. Details, Format und Rollback:
[`CONTENT_UPDATES.md`](CONTENT_UPDATES.md) enthält auch die Release-Wege für
Git/GitHub (ohne Play Store) und Play Store (App-Update).

Aufgaben ohne Haupt-App bauen: `creator/index.html` doppelklicken. Neue
Bilder in `assets/ui/pictures/` oder `assets/ui/animals/` werden nach
`python3 tools/generate_creator_images.py` automatisch in der Bildbibliothek
angeboten. Der
[Fill Content Creator](creator/README.md) hat drei Bereiche (Formular,
Live-Vorschau, Export) und schreibt direkt ein `.fillpack.json` mit Prüfsumme.

```bash
python3 tools/build_content_pack.py --spec data/content_packs/example_spec.json \
  --out build/packs/deutsch-k2-2026-11.fillpack.json
python3 tools/build_content_pack.py --check build/packs/deutsch-k2-2026-11.fillpack.json
```

### Meine Lektionen

Das kleine Schild unter dem Medien-Blumenschild im Garten öffnet
**„Meine Lektionen“**. Dort stehen alle aktiven Eltern-Sammlungen und
importierten Creator-Pakete als Wasserfarben-Karten; ein Tipp startet die
Lektion direkt. Die neueste Eltern-Lektion bekommt einen goldenen
`certificate_shine.gdshader` und ein „Neu“-Badge. Der normale Lehrpfad wird
durch eigene Lektionen nicht verschoben. Im Elternbereich gibt es zusätzlich
den Button **Lektionen** und im Aufgaben-Generator **Starten**.

Der HTML-Creator bietet jetzt alle Aufgabentypen aus
`data/task_types.json`; häufige Typen haben eigene Formulare, komplexe Typen
einen JSON-Editor mit Vorlage. In beiden Erstellungsbereichen gibt es
**„Testen“**: Die aktuelle Aufgabe wird einmal im Kinderbereich geöffnet,
danach geht es zurück ins Bearbeiten-Fenster. Nach Änderungen an der
Typdefinition:

```bash
godot --headless --path . --script res://tools/export_task_types.gd
python3 tools/generate_creator_task_types.py
```

### Save-Schema

Siehe [`ARCHITECTURE.md`](ARCHITECTURE.md#4-speicherschema). Kurz:

```json
{
  "coins": 0,
  "selected_grade": 0,
  "completed_sections": 0,
  "parent_settings": {
    "pin_hash": "", "pin_salt": "", "pin_iterations": 50000,
    "pin_setup_completed": false, "minigames_enabled": true
  },
  "subject_analytics": {},
  "highscores": {},
  "settings": {
    "tts_enabled": true, "tts_autoplay": false, "reduced_motion": false,
    "break_reminder_minutes": 0, "sfx_volume": 0.2, "media_volume": 1.0,
    "music_volume": 0.2
  }
}
```

Neue Felder immer zuerst in `SaveManager._build_defaults()` ergänzen – der
Ladevorgang merged bestehende Spielstände automatisch mit den Defaults.

Die Eltern-PIN liegt **nicht** im Klartext im Save, sondern als
PBKDF2-HMAC-SHA256-Hash mit eigenem Salt (50.000 Runden). Alte Spielstände mit
Klartext-PIN werden beim Laden automatisch migriert. Nach fünf Fehlversuchen
gilt eine Sperre (30 s, danach verdoppelt bis 5 min).

---

## 4. Didaktik & Spielregeln (MVP)

- Jeder Abschnitt hat **genau 10 Aufgaben**.
- **60 %-Regel:** 0–4 Fehler (≥ 6/10 richtig) → **eine Münze**.
  5–10 Fehler → **0 Münzen**, Aufmunterung und Neustart des Abschnitts.
- Abbruch vor Aufgabe 10 setzt den Durchgang zurück (kein Fortschritt).
- Feedback: 1 Sekunde grüner Haken bzw. rotes X bei Fill, dann automatisch weiter.
- Vorlesen: Klick auf Fill/Lautsprecher liest den Aufgabentext; Klick auf ein
  Antwort-Element liest genau dieses Element. Bei Diktaten liest derselbe
  Vorlese-Button Kontextsatz und Wort zusammen vor.
- Deutsch-Aufgaben: Bild-Auswahl und Bild-Drag-and-Drop in der Vorschule,
  Anlaute/Silben/Reime, Bild-Wort-Zuordnung, Diktate im Kontext,
  Satzbausteine, Wortarten/Wortfamilien, Rechtschreibung und Leseverstehen.
- **An die richtige Stelle** (`place_parts`): Bildpuzzle mit Drag-and-Drop oder
  Antippen – Schneemann (Vorschule), Körperteile (K1), Organe (K2), Auto-Teile
  (K3) und Computer/Programmieren (K4), jeweils mit kindgerechter Erklärung.
- **Puzzle** (`puzzle`): Zahlenhäuser, fehlende Zahlen („4 + ? = 10“),
  Uhrzeit lesen am Ziffernblatt, Zahlen 0–9 nachspuren und Geräusch zu Bild
  ziehen (Tierstimme hören, passendes Bild in den Rahmen legen).
- **Notizblatt** (`scratchpad: true`): Bei schriftlichen Rechenaufgaben und
  allen Aufgaben mit aktivierter Option öffnet der Button **Notizblatt** ein
  Vollbild-Kästchenpapier mit Stift, Radieren, Löschen und Fertig – für
  Rechenwege und Überträge per Finger, Stylus oder Maus. Die Zeichnung bleibt
  innerhalb der Aufgabe erhalten. Im Eltern-Generator und HTML-Creator lässt
  sich die Option pro Aufgabe ein- und ausschalten.
- eine Münze = ein Versuch in **Fill Flight** (Permadeath). Ein Screen-Tap lässt Fill
  hüpfen; 1 Punkt pro Lücke. Lücken werden schmaler, Röhren schneller und bewegen
  sich vertikal. Der Highscore wird gespeichert; „Nochmal“ kostet wieder eine Münze.
- Eltern-Reset behält die PIN; der Mini-Game-Toggle sperrt Start und Retry.

---

## 5. Qualitätssicherung vor jedem Build

```bash
# Projekt importieren und auf Parse-/Szenenfehler prüfen
godot --headless --path . --editor --quit

# Optional: Start im Fenster
godot --path .
```

Alle automatisierten Prüfungen mit einem Befehl:

```bash
GODOT_BIN=/pfad/zu/godot tools/run_checks.sh
```

Das umfasst Lehrplan-Validator, Marken-Check, Import/Parse, SaveManager-Tests
(PIN-Hash, Migration, Sperre, Backup-Fallback), Content-Paket-Tests,
Szenen-Rauchtest (30 Szenen), Credits-Screen, Führerschein-Pfad und 35.500 Mathe-Aufgaben. Die CI
führt dieselben Schritte aus (`.github/workflows/ci.yml`).

Checkliste:

- [ ] Projekt startet ohne Fehler in der Debug-Konsole.
- [ ] Alle Autoloads sind grün (keine „Failed to instantiate“-Meldungen).
- [ ] Hauptmenü zeigt 6 Fächer (breit: 6×1, schmal: 3×2); inaktive Fächer öffnen ComingSoon.
- [ ] Elternbereich: PIN, PIN-Reset (17 × 4), Minigame-Toggle, getrennte
  Lautstärke für Systemtöne/Sprache, Fortschritt löschen,
  „Über Fill & Lizenzen“ mit Versionsnummer und lesbaren Lizenztexten,
  „Kontakt & Rechtliches“ (GitHub-Issues, Datenschutz, Quellcode),
  Barrierefreiheit (Bewegung reduzieren, automatisches Vorlesen,
  Pausen-Erinnerung nach 10/15/20/30 Minuten).
- [ ] Lektion: 10 Zitronen, Numpad/Tastatur/Choice/Drag, 1-s-Feedback, Münzvergabe.
- [ ] „Meine Lektionen“: Schild unter Medien, Karten für Eltern/Creator, neueste Eltern-Karte mit Shine und „Neu“, Direktstart ohne Verschieben des Lehrpfads.
- [ ] Fill Flight: Münzabzug, Permadeath, Highscore, gesperrter Zugang bei Toggle.
- [ ] Browser/Android: Touch, Landscape, TTS-Fallback.

---

## 6. Export

> Die Export-Presets sind in `export_presets.cfg` enthalten: **`Web`**,
> **`Android APK`** und **`Android AAB`** (Package `org.fill.learning`, App-Icon
> gesetzt). Zuerst im Editor unter **Editor → Manage Export Templates** die
> Templates für die installierte Godot-Version herunterladen. Für **Android AAB**
> zusätzlich **Projekt → Install Android Build Template** ausführen (Gradle-Build).
>
> Bereits erzeugte Builds in diesem Projekt:
> - `build/web/` – HTML5-Build (`index.html`, `.wasm`, `.pck`, `.js`)
> - `build/android/fill-debug.apk` – signierte Debug-APK (arm64-v8a, Package
>   `org.fill.learning`, Landscape)
> - `build/android/fill-release.apk` – signierte Release-APK
> - `build/android/fill-release.aab` – signiertes Play-AAB
>
> Der Release-Keystore liegt **außerhalb** des Repos (Standard:
> `~/.config/fill/fill-release.keystore`). Keystore und Passwort sichern; ohne
> sie sind keine Play-Updates möglich. Kompletter Ablauf:
> [`docs/RELEASE_GUIDE.md`](docs/RELEASE_GUIDE.md). Alle Upload-Dateien auf
> einmal erzeugen:
>
> ```bash
> FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore" \
> FILL_KEYSTORE_PASSWORD="$(cat "$HOME/.config/fill/keystore-password.txt")" \
> GODOT_BIN=/pfad/zu/godot tools/package_releases.sh
> # → dist/fill-1.5.0/ (GitHub-APK, Play-AAB, F-Droid-APK, itch-ZIP, SHA256)
> ```
>
> Der Standard-Web-Build ist permissiv (nur Browser-TTS, ca. **118 MB**,
> ZIP ca. **87 MB**). Optional baut `tools/package_releases.sh --with-piper`
> den Web-Build mit den beiden **Medium-Piper-Stimmen** (ca. **247 MB**):
> Piper-WASM, ONNX Runtime, `de_DE-thorsten-medium` und `en_GB-cori-medium`.
> Das Paket enthält **espeak-ng (GPLv3+)**; Quellenangebot und Lizenztexte
> liegen im Build (`SOURCE-OFFER.md`, `LICENSES/`). Die Piper-Stimmen werden
> erst nach der ersten Interaktion geladen; der Seitenstart lädt keine
> 63-MB-Stimme im Hintergrund.

### 6.1 Web (HTML5)

1. Projekt → Export → Preset **Web** → Export nach `build/web/index.html`.
2. Sicherstellen, dass **GL Compatibility** genutzt wird (bereits eingestellt).
3. Ordner `build/web/` vollständig auf einen HTTPS-fähigen Webspace laden
   (`index.html`, `.wasm`, `.pck`, `.js`, Icons).
4. Lokal testen:

```bash
cd build/web
python3 -m http.server 8000
# http://localhost:8000 öffnen
```

5. **Wichtig:** Der Helfer kopiert die Browser-Brücke (`fill_tts.js`) und das
   Piper-Paket (WASM, ONNX Runtime, Stimmen) nach `build/web/tts-assets/`.
   Fehlt das Paket, lädt `tools/fetch_piper.sh --web-medium` es nach.

   ```bash
   tools/fetch_piper.sh --web-medium
   FILL_WEB_VOICE=medium GODOT_BIN=/pfad/zu/godot tools/build_web.sh  # itch-Build
   FILL_NO_PIPER=1 GODOT_BIN=/pfad/zu/godot tools/build_web.sh       # permissiv
   ```

   Ein reiner Editor-Export enthält die TTS-Dateien nicht automatisch.
6. Für itch.io den **gesamten Inhalt** von `build/web/` zippen (die `index.html`
   muss im ZIP-Root liegen, nicht in einem Unterordner).

Hinweis: Falls die Web-Export-Vorlage Threads nutzt, braucht der Server
`Cross-Origin-Opener-Policy: same-origin` und
`Cross-Origin-Embedder-Policy: require-corp`. Für itch.io ist der
Single-Thread-Export bzw. die „SharedArrayBuffer“-Option in den Exporteinstellungen
zu wählen. Die App selbst benötigt keine Threads.

### 6.2 Android (APK/AAB)

#### Einmalige Einrichtung

1. **JDK 17** installieren (nicht 21+ für ältere Godot-4.x-Versionen).
2. **Android Studio** installieren, SDK Platform 36, Build-Tools und Platform-Tools.
3. In Godot: **Editor → Editor Settings → Export → Android**
   - `Android SDK Path` setzen (z. B. `~/Android/Sdk`)
   - `Debug Keystore` und `Debug Keystore User/Password` eintragen
     (Standard: `androiddebugkey`, Passwort `android`).
4. Export-Templates installieren.
5. Für AAB: **Projekt → Install Android Build Template** ausführen und Gradle
   installieren lassen; das AAB-Preset nutzt den Gradle-Build.

#### Debug-APK

```bash
mkdir -p build/android
godot --headless --path . --export-debug "Android APK" build/android/fill-debug.apk
```

APK auf ein Gerät installieren:

```bash
adb install -r build/android/fill-debug.apk
```

#### Release-Keystore erstellen

```bash
keytool -genkeypair -v \
  -keystore fill-release.keystore \
  -alias fill \
  -keyalg RSA -keysize 2048 -validity 10000
```

Den Keystore **niemals** committen. Für Releases den Pfad **nicht** in
`export_presets.cfg` eintragen (Godot speichert Passwörter dort im Klartext),
sondern die Umgebungsvariablen von `tools/build_android_release.sh` nutzen:

```bash
export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
export FILL_KEYSTORE_USER="fill"
export FILL_KEYSTORE_PASSWORD="…"   # aus dem Passwortmanager
tools/build_android_release.sh
```

Ohne denselben Keystore sind spätere Updates im Play Store nicht möglich.
`python3 tools/check_repo_hygiene.py` prüft, dass keine Keystore-Felder oder
Schlüsseldateien im Repository landen.

#### Release-Builds

```bash
godot --headless --path . --export-release "Android APK" build/android/fill.apk
godot --headless --path . --export-release "Android AAB" build/android/fill.aab
```

In den Presets für Release zusätzlich setzen:

- **Package Name:** z. B. `org.fill.learning` (dauerhaft, nicht mehr ändern)
- **Version Code / Version Name:** bei jedem Store-Update erhöhen
- **Screen Orientation:** Landscape (Sensor Landscape – beide Querformat-Richtungen)
- **Minimum SDK:** 24+ (je nach Godot-Vorgabe)
- **Target SDK:** 36 (bzw. die aktuell von Google Play geforderte Version)
- **Permissions:** keine unnötigen Berechtigungen; Internet nur, falls später
  externe Audio-Inhalte nachgeladen werden (aktuell nicht nötig).

---

## 7. Veröffentlichung

### 7.1 itch.io

**Veröffentlicht:** https://fill-a-gab-games.itch.io/fill-lernabenteuer

1. Kostenlosen itch.io-Account erstellen → **Dashboard → Create new project**.
2. Titel, Beschreibung, Screenshots und Cover hochladen.
3. **Kind of project:** HTML (für den Web-Build) oder Download (APK).
4. Web-Build: `fill-1.5.0-itch-web.zip` aus `dist/` im Dashboard hochladen
   („This file will be played in the browser“, Viewport 1280×720) – oder direkt
   per butler: `tools/install_butler.sh`, einmalig `butler login`, dann
   `tools/publish_itch.sh --build --with-apk`. Beim ersten Push die Channels
   einmal im Dashboard als „Play in browser“ markieren und alte manuelle
   Uploads entfernen.
5. APK optional als zusätzlicher Download (Android).
6. Sichtbarkeit „Public“, Preis frei wählbar (z. B. 0 oder Spende), veröffentlichen.

### 7.2 F-Droid

F-Droid verlangt freie Software; für Artwork sind „less restrictive“ Lizenzen
möglich, solange die Weitergabe erlaubt ist. Voraussetzungen:

1. **Lizenz:** Der Quellcode, die eigene Pixelart, die eigenen
   Handzeichnungen und die eigene Lern-Musik stehen unter der MIT-Lizenz
   (`LICENSE`, `LICENSES/MUSIC.md`, `LICENSES/ART-ASSETS.md`). Die mit
   Recraft erstellten Kunst-Assets stehen
   unter der Fill Art License 1.0 (`LICENSES/FILL-ART-LICENSE-1.0.txt`):
   Nutzung, Bearbeitung, Weitergabe und kommerzielle Nutzung sind erlaubt;
   das Training von KI-Modellen mit den Assets ist untersagt. Dateiliste:
   `LICENSES/ART-ASSETS.md`. Die FAL ist keine OSI-Lizenz; der Code bleibt
   MIT. Die F-Droid-Einreichung muss diese Trennung nennen.
2. Öffentliches Git-Repository mit Quellcode und reproduzierbarem Build.
3. Keine proprietären Abhängigkeiten, keine Google Play Services, keine Werbe-SDKs.
4. Build-Anleitung muss ohne proprietäre Tools funktionieren; Godot ist FOSS.
5. F-Droid-Metadata (`fdroid/org.fill.learning.yml`) mit
   `Builds`, `AutoUpdateMode`, `UpdateCheckMode` und Anti-Features ergänzen;
   Platzhalter mit `tools/set_repo_url.sh https://github.com/antopelllo/fill`
   ersetzen.
6. Einreichung als RFP-Issue im `fdroid/rfp`-Projekt
   (<https://gitlab.com/fdroid/rfp/-/issues/new>) oder per Merge
   Request im `fdroiddata`-Repository
   (<https://gitlab.com/fdroid/fdroiddata>). Komplette Anleitung und
   Copy-and-paste-Text: [`docs/RELEASE_GUIDE.md`](docs/RELEASE_GUIDE.md#6-f-droid-einreichen)
   und [`docs/FDROID_SUBMISSION.md`](docs/FDROID_SUBMISSION.md).

Hinweise: Die App sammelt keine Daten und benötigt kein Internet. Die
Android-APK enthält **kein** Piper-Paket und nutzt die System-TTS; die
F-Droid-Vorbereitung (unsigniertes Preset, Metadaten, Build-Skripte) liegt
unter `fdroid/`. Piper auf Android wäre ein separater Port (z. B. sherpa-onnx,
Apache-2.0). Der
Android-Release-Build muss aus dem veröffentlichten Quellcode reproduzierbar sein;
abhängige Binärblobs (z. B. Audio) nur mit freier Lizenz aufnehmen.

### 7.3 Google Play Store

1. **Google Play Console**-Account erstellen (einmalige Gebühr).
2. Neue App anlegen: Name „Fill – Lernabenteuer“, Standardsprache Deutsch,
   App-Typ „App“, kostenlos.
3. **Store-Eintrag:** Kurz-/Langbeschreibung, Screenshots (Landscape),
   Feature-Grafik, App-Icon (512×512 PNG), Datenschutzerklärung-URL
   (`https://antopelllo.github.io/fill/privacy.html`).
   Fertige Texte und Grafiken: [`docs/STORE_LISTING.md`](docs/STORE_LISTING.md),
   `store/icon-512.png`, `store/feature-graphic-1024x500.png`.
4. **App-Inhalte:**
   - Zielgruppe: Kinder (Altersfreigabe ausfüllen, Families-Policy beachten)
   - Keine Werbung, keine In-App-Käufe
   - Datensicherheit: „Es werden keine Daten erhoben/übertragen“
   - Inhaltsbewertung: Fragebogen ausfüllen
5. **Signierung:** AAB aus `dist/fill-1.5.0/fill-1.5.0-play.aab` (oder
   `tools/package_releases.sh`) in der Play Console unter **App-Bundle**
   hochladen. Der Keystore liegt außerhalb des Repos; Backup nicht vergessen.
6. **Test:** Interner Testtrack → Tester einladen → Feedback abwarten.
7. **Produktion:** Version Code erhöhen (`tools/bump_app_version.sh`), Build
   hochladen, Rollout starten.

Wichtig für Kinder-Apps: keine personalisierte Werbung, keine externen Links ohne
Elternschutz, keine Datenerhebung. Der Elternbereich ist PIN-geschützt; externe
Links (Datenschutz, Store) gehören ausschließlich dorthin.

### 7.4 Datenschutz (Kurztext für Store/Policy)

Fill speichert ausschließlich lokal auf dem Gerät: Münzen, Fortschritt,
Lernstatistiken, Einstellungen und die Eltern-PIN. Es gibt keine Konten, keine
Netzwerkübertragung, kein Tracking und keine Werbung. Die PIN ist eine
Kindersperre und kein verschlüsselter Schutz der lokalen Datei; sie hält
neugierige Kinder fern, nicht jemanden mit vollem Dateizugriff. Vorlesen erfolgt
über die System-TTS des Geräts, die Browser-Sprachausgabe oder – im
itch.io-Web-Build – über das mitgelieferte Piper-Paket. Die App selbst überträgt
keine Daten; ob die jeweilige System-/Browser-Stimme lokal oder online arbeitet,
hängt vom installierten Sprachpaket bzw. Browser ab. Piper synthetisiert
vollständig lokal. Ein Fortschritts-Reset ist im Elternbereich möglich.

---

## 8. Fehlerbehebung

| Problem | Lösung |
|---|---|
| „Failed to load resource“ beim Start | Godot einmal mit `--headless --path . --editor --quit` importieren, danach neu starten. |
| Kein Ton im Web | Browser-Autoplay-Regel: erst nach der ersten Nutzer-Interaktion wird Audio freigeschaltet (App wartet auf Klick). |
| TTS stumm | Elternbereich → „Sprache“-Regler prüfen; Linux: System-TTS (`spd-say`) prüfen; optional Piper über Elternbereich → „Neuronale Stimme“ und `tools/fetch_piper.sh`. Android: System-Sprachpaket und Medienlautstärke prüfen. Web: „Neuronale Stimme“ aktivieren; der itch-Build lädt die Medium-Stimme beim ersten Vorlesen („Lädt …“). |
| Android-Export: SDK/Keystore fehlt | Editor-Settings → Export → Android konfigurieren; Debug-Keystore eintragen. |
| Web-Export lädt nicht | `index.html` niemals per `file://` öffnen. Im Ordner `build/web` einen HTTP-Server starten: `python3 -m http.server 8000`, dann http://localhost:8000 öffnen. |
| „Failed to fetch“ im Web-Build | Ursache ist meist `file://`: Browser blockieren `fetch` für `.wasm`/`.pck`. Lokalen HTTP-Server verwenden (siehe oben). |
| Spielstand beschädigt | `.bak` wird automatisch geladen; notfalls Elternbereich → Fortschritt löschen. |

---

## 9. Lizenz & Credits

Der **Quellcode, die eigene Pixelart, die eigenen Handzeichnungen und die
eigene Lern-Musik** stehen unter der **MIT-Lizenz** (siehe `LICENSE`), soweit
in `LICENSES/ART-ASSETS.md` nicht anders angegeben. Die handgezeichneten
Icons und Motive des Projektauftraggebers sind MIT; die Sticker mit
Recraft-Rahmen sind FAL-1.0-Mischkompositionen (Motive MIT). Die Lern-Musik „Fill's Lernzeit“ ist zusätzlich in
`LICENSES/MUSIC.md` und `assets/audio/music/LICENSE` ausdrücklich als
MIT-lizenziert eingetragen (Copyright (c) 2026 Fill contributors); das gilt
auch für die MIDI-Quelle `music_source/fill_study_loop.mid`.
Die mit **Recraft** erstellten Kunst-Assets (Fill-Posen,
Home-Bühnen, Führerschein- und Zertifikatsbilder, Welt-Requisiten) stehen
unter der **Fill Art License 1.0** (`LICENSES/FILL-ART-LICENSE-1.0.txt`):
Nutzung, Bearbeitung, Weitergabe und kommerzielle Nutzung sind erlaubt; das
Training von KI-Modellen mit den Assets ist untersagt. Die vollständige
Dateiliste steht in `LICENSES/ART-ASSETS.md`, eine Kurzübersicht in `NOTICE`.

Vom Projektauftraggeber gelieferte Aquarelle (`assets/ui/home/limonadenstand.png`
und die Wasserfarben-Referenz der Fill-Posen) sind nicht automatisch Teil der
FAL; dafür ist die separate schriftliche Freigabe in `ASSET_PROVENANCE.md`
erforderlich.

Fremdteile sind vollständig gelistet in **`THIRD-PARTY-NOTICES.md`**; die
Lizenztexte liegen unter `LICENSES/` und werden in die Builds kopiert. In der
App sind sie unter **Elternbereich → Über Fill & Lizenzen** einsehbar; der
Herkunftsnachweis für die Medien steht in `ASSET_PROVENANCE.md`.

**Die App ist damit „MIT-Code + MIT-Musik + MIT-Handzeichnungen + Fill Art
License 1.0 für die KI-gestützten Illustrationen und Sticker-Mischkompositionen“
– nicht komplett MIT, weil die Kunst-Assets unter der FAL stehen.** Die FAL ist keine OSI-Lizenz; Code und Musik bleiben
OSI-konform MIT.

**Enthalten:**
- MIT-Lizenz für Code, eigene Pixelart, eigene Handzeichnungen und die
  Lern-Musik (`LICENSE`, `LICENSES/ART-ASSETS.md`, `LICENSES/MUSIC.md`,
  `assets/audio/music/LICENSE`).
- Fill Art License 1.0 für die Recraft-Kunst-Assets
  (`LICENSES/FILL-ART-LICENSE-1.0.txt`) und die Dateiliste
  `LICENSES/ART-ASSETS.md`.
- Noto Sans / Noto Sans Math / Noto Sans Symbols 2 – **SIL OFL 1.1**
  (`LICENSES/OFL-1.1.txt`).
- Godot Engine – **MIT** (`LICENSES/MIT-Godot.txt`).
- `assets/tts/web/fill_tts.js` – gebündelte MIT-Pakete (ONNX Runtime Web,
  piper-tts-web, piper-wasm, Piper); Hinweise stehen am Ende der Datei.

**Piper-Paket (nur itch.io-Web-Release; Android nicht):**
Der itch.io-Web-Release enthält Piper, Piper-WASM und die beiden
**Medium-Stimmen**. Es enthält **espeak-ng (GPLv3+)**; die GPL-Pflichten sind
mit `LICENSES/GPL-3.0.txt` und `SOURCE-OFFER.md` erfüllt. Die Android-APK
enthält das Paket **nicht** und nutzt die System-TTS (kein GPL in der APK).
Liegt das Paket für Linux/Web vor, aktiviert Fill es beim ersten Start
automatisch; der Schalter im Elternbereich („Neuronale Stimme“) bleibt
verfügbar. Installation:

```bash
tools/fetch_piper.sh                    # Linux: assets/tts/piper/ (High)
tools/fetch_piper.sh --user-dir         # exportierte Linux-Builds: user://piper
tools/fetch_piper.sh --web-medium       # Web-Paket (WASM + Medium-Stimmen)
tools/fetch_piper.sh --web              # Web-Paket (WASM + High-Stimmen)
FILL_WEB_VOICE=medium tools/build_web.sh  # itch-Web-Build (GPLv3)
FILL_NO_PIPER=1 tools/build_web.sh        # permissiver Web-Build (42 MB)
```

Der Android-Build (`Android APK`/`Android AAB`/`Android F-Droid`) schließt
`assets/tts/*` aus und nutzt die System-TTS. Die F-Droid-Vorbereitung liegt
unter `fdroid/`.

Stimmen im Web-Build: `de_DE-thorsten-medium` (Thorsten-Voice, Datensatz CC0)
und `en_GB-cori-medium` (Cori Samuel, Hi-Fi TTS, **CC BY 4.0**, NVIDIA
Corporation; Namensnennung in `LICENSES/TTS-VOICES.md`). Die optionalen
Linux-High-Stimmen sind `de_DE-thorsten-high` (CC0) und `en_GB-cori-high`
(LibriVox, public domain). Alle Modelle stammen aus dem MIT-lizenzierten
Repository `rhasspy/piper-voices`; Details in den Model Cards unter
`assets/tts/piper/`.

Wer ein Paket **mit** Piper-Dateien veröffentlicht, verteilt GPLv3-Binaries
und muss die GPLv3-Pflichten erfüllen (Lizenztext, Quellenangabe). Für eine rein
permissive Veröffentlichung das Paket weglassen – Fill funktioniert ohne.

Die Stimme kann ausgetauscht werden: passende Piper-ONNX-Datei unter
`assets/tts/piper/voices/` ablegen und `PIPER_VOICE_FILES` in
`src/autoload/TTSManager.gd` anpassen. Für eine kindlichere Klangfarbe stehen im
Piper-Katalog u. a. `de_DE-kerstin` (weiblich, CC0) oder
`de_DE-thorsten_emotional` (fröhlich, CC0) zur Auswahl. Der itch.io-Web-Build
nutzt bei aktivierter neuronaler Stimme zuerst Piper (Medium) und fällt bei
einem Ladefehler auf die Browser-Stimme zurück (`assets/tts/web/README.md`).
Ist keine Stimme verfügbar, stürzt nichts ab: Die LessonShell zeigt „Vorlesen
nicht verfügbar – lies den Text“, hebt den Aufgabentext hervor und spielt einen
SFX.
