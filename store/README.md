# Store-Grafiken

Diese Dateien sind für Play Store, F-Droid und itch.io gedacht und **nicht**
Teil der App-Auslieferung.

| Datei | Format | Verwendung |
|---|---|---|
| `icon-512.png` | 512×512 PNG, 32 Bit | Play-Store-Icon (Pflicht), F-Droid-Fallback |
| `feature-graphic-1024x500.png` | 1024×500 PNG, RGB | Play-Store-Feature-Grafik (Pflicht) |
| `itch-cover-630x500.png` | 630×500 PNG, RGB | itch.io-Cover |

## Screenshots (noch selbst aufnehmen)

Play Store verlangt mindestens **2 Querformat-Screenshots** (Handy und/oder
Tablet), empfohlen 16:9, mindestens 320 px, maximal 3840 px pro Seite.

Empfohlene Motive:

1. Hauptmenü mit Fächerkacheln und Fill
2. Mathe-Aufgabe mit Zahlenblock
3. Tierstimmen-Aufgabe (Hören → Bild wählen)
4. Fill Flight oder Lemon Jump
5. Elternbereich mit Fortschritt und Lautstärke

Aufnahme auf Android:

```bash
adb exec-out screencap -p > store/screenshot-01.png
```

Aufnahme im Browser: Fill im Querformat öffnen und einen Screenshot des
Canvas-Bereichs erstellen. Keine Gemini-Mockups oder Referenzbilder aus
`beispiel bilder/` verwenden.

## Gestaltung

- Hintergrund: Tiefes Teal `#0E4A55`, Akzent Gelb `#F6C453`, Creme `#FFFAEC`.
- Schrift: Noto Sans (OFL), Mascot: eigene Pixelart aus `assets/mascot/hd/`.
- Keine Marken Dritter, keine Logos, keine irreführenden Bewertungen.
