# Store-Grafiken

Diese Dateien sind für Play Store, F-Droid und itch.io gedacht und **nicht**
Teil der App-Auslieferung.

| Datei | Format | Verwendung |
|---|---|---|
| `icon-512.png` | 512×512 PNG, 32 Bit | Play-Store-Icon (Pflicht), F-Droid-Fallback |
| `feature-graphic-1024x500.png` | 1024×500 PNG, RGB | Play-Store-Feature-Grafik (Pflicht) |
| `itch-cover-630x500.png` | 630×500 PNG, RGB | itch.io-Cover |
| `source/feature_bg_watercolor.webp` | 2048×1024 WebP | ältere Recraft-Bühne (Reserve) |
| `source/itch_cover_bg_watercolor.webp` | 1280×1024 WebP | ältere Recraft-Bühne (Reserve) |

Die beiden Store-Grafiken werden mit
`python3 tools/generate_store_graphics.py` aus der Wimmel-Szene
`assets/wimmel/scenes/hafen.webp` und Noto Sans reproduzierbar neu gebaut und
bewerben **Fills Wimmelwelt** (Suchen, Finden, Lernen). Die älteren
Recraft-Bühnen unter `source/` bleiben als Reserve erhalten.

## Screenshots

Fertige Aufnahmen aus der App (1280×720, 16:9), neu aufgenommen mit
`tools/_shot_product.gd` (Motto „komplette Produkt-Tour“). Sie liegen in
`store/screenshots/`:

> `docs/screenshots/` enthält dieselben Dateien für die GitHub-Pages-Seite und
> muss bei jedem neuen Screenshot mitgezogen werden. `tools/check_repo_hygiene.py`
> meldet abweichende Kopien.

| Datei | Motiv |
|---|---|
| `01-hauptmenue.png` | Fills Limonaden-Garten: Startbildschirm mit Namensschildern, Wimmel-Tür, Tagesziel und beschrifteter Leiste |
| `02-mathe.png` | FillMath: „Wie viel ist 7 + 5?“ mit Zahlenblock und Antwort 12 |
| `03-deutsch.png` | FillDeutsch: Bild zum Wort „Ente“ aus vier Tierbildern wählen |
| `04-englisch.png` | FillEnglish: „Listen and drag the correct picture“ mit Kleidungsstücken |
| `05-tierstimme.png` | Sachunterricht: Tierstimme hören und Tier erkennen |
| `06-code.png` | FillCode: 5×5-Raster mit Programmbefehlen für den Weg zum Ziel |
| `07-wimmelwelt.png` | Fills Wimmelwelt: „Am Hafen“ mit Suchauftrag, Zielbildern und Fortschritt |
| `08-minigames.png` | Minigame-Auswahl: Fill Flight, Lemon Jump, Fill Catcher und Fills Wimmelwelt |
| `09-fuehrerschein.png` | Medien-Führerschein: Wasserfarben-Reise mit Modulen und Prüfungsflagge |
| `10-zertifikat.png` | Ausgestelltes Medien-Führerschein-Zertifikat mit Modulen und Stempel |
| `11-avatar-editor.png` | Avatar-Editor „Dein Profil“ mit Live-Vorschau und Kleidungsauswahl |
| `12-sticker-album.png` | Sticker-Album mit goldenen Sammel-Stickern, NEU-Badges und Fortschritt |
| `13-elternbereich.png` | Elternbereich: neuer Bericht in Alltagssprache mit Ampel, Fächerstatus und Tipps |
| `14-lernreport-heatmap.png` | Lernreport: Kompetenz-Heatmap pro Fach und Klasse |
| `15-lernreport-aufgaben.png` | „Aufgaben, die noch haken“ mit Fach, Thema und Fehlversuchen |
| `16-elternbereich-wochenplan.png` | Adaptiver Wochenplan mit Wiederholungen, neuen Themen und Zeitbudget |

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
