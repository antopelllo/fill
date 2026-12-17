# Store-Grafiken

Diese Dateien sind für Play Store, F-Droid und itch.io gedacht und **nicht**
Teil der App-Auslieferung.

| Datei | Format | Verwendung |
|---|---|---|
| `icon-512.png` | 512×512 PNG, 32 Bit | Play-Store-Icon (Pflicht), F-Droid-Fallback |
| `feature-graphic-1024x500.png` | 1024×500 PNG, RGB | Play-Store-Feature-Grafik (Pflicht) |
| `itch-cover-630x500.png` | 630×500 PNG, RGB | itch.io-Cover |
| `source/feature_bg_watercolor.webp` | 2048×1024 WebP | Recraft-Bühne für die Feature-Grafik |
| `source/itch_cover_bg_watercolor.webp` | 1280×1024 WebP | Recraft-Bühne für das itch-Cover |

Die beiden Store-Grafiken werden mit
`python3 tools/generate_store_graphics.py` aus den Bühnen, den
Wasserfarben-Fill-Posen und Noto Sans reproduzierbar neu gebaut.

## Screenshots

Fertige Aufnahmen aus der App (1280×720, 16:9) liegen in
`store/screenshots/`:

> `docs/screenshots/` enthält dieselben Dateien für die GitHub-Pages-Seite und
> muss bei jedem neuen Screenshot mitgezogen werden. `tools/check_repo_hygiene.py`
> meldet abweichende Kopien.

| Datei | Motiv |
|---|---|
| `01-hauptmenue.png` | Fills Limonaden-Garten: Startbildschirm mit sechs Fächer-Schildern |
| `02-mathe.png` | Mathe-Aufgabe mit Zahlenblock |
| `03-tierstimme.png` | Tierstimmen-Aufgabe (Hören → Bild wählen) |
| `04-minigames.png` | Minigame-Auswahl (Fill Flight, Lemon Jump, Fill Catcher) |
| `05-fuehrerschein.png` | Medien-Führerschein: Wasserfarben-Reise mit Modulen und Prüfungsflagge |
| `06-zertifikat.png` | Ausgestelltes Zertifikat mit Modulen und Stempel |
| `07-elternbereich.png` | Eltern-Cockpit: adaptiver Wochenplan, Kinderauswahl, Einstellungen |
| `08-lernreport-heatmap.png` | Lernreport: Kompetenz-Heatmap pro Fach und Klasse |
| `09-lernreport-aufgaben.png` | Aufgaben, die noch haken: konkrete Aufgaben mit Fehlversuchen |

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
- Schrift: Noto Sans (OFL), Mascot und Illustrationen: Recraft-Wasserfarben unter der Fill Art License 1.0
  (`assets/mascot/hd/`, `LICENSES/ART-ASSETS.md`).
- Keine Marken Dritter, keine Logos, keine irreführenden Bewertungen.
