# Store-Grafiken

Diese Dateien sind für Play Store, F-Droid und itch.io gedacht und **nicht**
Teil der App-Auslieferung.

| Datei | Format | Verwendung |
|---|---|---|
| `icon-512.png` | 512×512 PNG, 32 Bit | Play-Store-Icon (Pflicht), F-Droid-Fallback |
| `feature-graphic-1024x500.png` | 1024×500 PNG, RGB | Play-Store-Feature-Grafik (Pflicht) |
| `itch-cover-630x500.png` | 630×500 PNG, RGB | itch.io-Cover |

## Screenshots

Fertige Aufnahmen aus der App (1280×720, 16:9) liegen in
`store/screenshots/`:

> `docs/screenshots/` enthält dieselben Dateien für die GitHub-Pages-Seite und
> muss bei jedem neuen Screenshot mitgezogen werden. `tools/check_repo_hygiene.py`
> meldet abweichende Kopien.

| Datei | Motiv |
|---|---|
| `01-hauptmenue.png` | Hauptmenü mit Fächerkacheln, Münzen und Stickern |
| `02-mathe.png` | Mathe-Aufgabe mit Zahlenblock |
| `03-tierstimme.png` | Tierstimmen-Aufgabe (Hören → Bild wählen) |
| `04-minigames.png` | Minigame-Auswahl (Fill Flight, Lemon Jump, Fill Catcher) |
| `05-an-die-richtige-stelle.png` | „An die richtige Stelle“: Schneemann-Puzzle (neu in 1.0.4) |

Play Store verlangt mindestens **2 Querformat-Screenshots**, empfohlen 16:9,
mindestens 320 px, maximal 3840 px pro Seite. Die Dateien können direkt
hochgeladen werden.

Weitere Aufnahmen auf Android:

```bash
adb exec-out screencap -p > store/screenshots/05-android.png
```

Keine Gemini-Mockups oder Referenzbilder aus `beispiel bilder/` verwenden.

## Gestaltung

- Hintergrund: Tiefes Teal `#0E4A55`, Akzent Gelb `#F6C453`, Creme `#FFFAEC`.
- Schrift: Noto Sans (OFL), Mascot: eigene Pixelart aus `assets/mascot/hd/`.
- Keine Marken Dritter, keine Logos, keine irreführenden Bewertungen.
