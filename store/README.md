# Store-Grafiken

Grafiken für Play Store, F-Droid und itch.io. Sie sind **nicht** Teil der
App-Auslieferung. Store-Texte: [`docs/STORE_LISTING.md`](../docs/STORE_LISTING.md).

| Datei | Format | Verwendung |
|---|---|---|
| `icon-512.png` | 512×512 PNG, 32 Bit | Play-Store-Icon, F-Droid-Fallback |
| `feature-graphic-1024x500.png` | 1024×500 PNG, RGB | Play-Store-Feature-Grafik |
| `itch-cover-630x500.png` | 630×500 PNG, RGB | itch.io-Cover |
| `screenshots/*.png` | 18 × 1280×720 PNG | Play, F-Droid, itch.io, Website |
| `video/fill-promo-1080p.mp4` | 1920×1080, 43,9 s | Vorstellungsvideo (nicht im Git) |

Feature-Grafik und itch-Cover zeigen den handgezeichneten Zitronengarten als
Polaroid auf Karopapier, schwarz-weiß und unter Fills Lupe bunt („Suchen,
finden – und alles wird bunt!“), dazu Fill und Noto Sans. Neu bauen:

```bash
python3 tools/generate_store_graphics.py
```

## Screenshots

Echte Aufnahmen aus der App (1280×720), erzeugt mit `tools/_shot_product.gd`.
`docs/screenshots/` enthält dieselben Dateien für die Website;
`tools/check_docs_sync.py` meldet abweichende Kopien.

| Datei | Motiv |
|---|---|
| `01-hauptmenue.png` | Hauptmenü „Mein Heft“ mit Gartenfoto, Fill, Wimmel-Haftnotiz und Karteikarten |
| `02-mathe.png` | FillMath: „Wie viel ist 7 + 5?“ mit Zahlenblock |
| `03-deutsch.png` | FillDeutsch: „Wo ist die Ente?“ |
| `04-englisch.png` | FillEnglish: „Listen and drag the correct picture“ |
| `05-tierstimme.png` | Sachunterricht: Tierstimme hören und Tier erkennen |
| `06-code.png` | FillCode im Heft-Look mit Papierkärtchen |
| `07-wimmelwelt.png` | Wimmelwelt „Im Zitronengarten“, zwei Funde schon bunt |
| `08-minigames.png` | Spiele-Auswahl mit echten Spiel-Covers |
| `09-fuehrerschein.png` | Medien-Führerschein: Stadtrundfahrt durch die Medienstadt |
| `10-zertifikat.png` | Papier-Zertifikat mit rotem Stempel |
| `11-avatar-editor.png` | Avatar-Editor „Dein Profil“ |
| `12-sticker-album.png` | Stickerbuch mit Sticker-Zeichnungen und Wochen-Trophäen |
| `13-elternbereich.png` | Lernbericht in Alltagssprache |
| `14-lernreport-heatmap.png` | Kompetenz-Heatmap pro Fach und Klasse |
| `15-lernreport-aufgaben.png` | „Aufgaben, die noch haken“ |
| `16-elternbereich-wochenplan.png` | Adaptiver Wochenplan mit Zeitbudget |
| `17-minigame-karopapier.png` | Fill Flight im Vollbild auf Karopapier |
| `18-wimmelwelt-auswahl.png` | Wimmelwelt-Auswahl: Zitronengarten, Medienwerkstatt, „Coming soon“ |

Play Store: mindestens 2 Querformat-Screenshots, 320–3840 px pro Seite, maximal
8 pro Gerätetyp. Weitere Aufnahmen vom Gerät:
`adb exec-out screencap -p > store/screenshots/NN-name.png` (danach nach
`docs/screenshots/` kopieren). Nur echte App-Bildschirme, keine Mockups.

## Vorstellungsvideo

`store/video/fill-promo-1080p.mp4` (nicht im Git, ca. 39 MB): 43,9 s,
1920×1080, 30 fps, H.264 + AAC, −16 LUFS. Ablauf im Takt der Musik:
Titelkarte „Lernen wie im eigenen Heft“ → Hauptmenü → Zitronengarten (Funde,
„Geschafft!“, das Bild wird bunt) → Mathe → FillCode → Fill Flight →
Stickerbuch → Lernbericht → Abspann „werbefrei · offline · ohne Tracking“.
Alles echte App-Bildschirme; Einblendungen legt `tools/_promo_video.gd`
darüber. Musik: `assets/audio/music/minigame_jump_loop.ogg` (CC BY-NC-SA 4.0).

Neu erzeugen (braucht ein Display, ca. 1,5 min):

```bash
GODOT_BIN=/pfad/zu/godot FFMPEG=ffmpeg tools/make_promo_video.sh
```

Das Skript setzt für die Aufnahme kurz eine `override.cfg` (1920×1080) und
entfernt sie wieder. Der Play Store nimmt nur YouTube-Links: Video auf YouTube
hochladen (Werbung aus, „speziell für Kinder“) und die URL im Store-Eintrag
angeben.

## Gestaltung

- Heft-Look: Karopapier `#FDF8E8`, Tinte `#342C24`, Textmarker-Gelb `#FFD94A`,
  Stempelrot `#C24E4E`.
- Schrift: Noto Sans (OFL). Fill und der Zitronengarten sind Handzeichnungen
  (`assets/mascot/hd/`, `ASSET_PROVENANCE.md`).
- Lizenz: Store-Grafiken, Screenshots und Video stehen unter CC BY-NC-SA 4.0,
  © 2026-2027 Antonino Filippello (siehe `NOTICE`).
- Keine Marken Dritter, keine Logos, keine irreführenden Bewertungen.

## itch.io-Seite

`tools/generate_itch_page.py` erzeugt unter `store/itch/` Banner (960 px),
Karopapier-Hintergrund, das Bild hinter „Run game“ (1280×720), die
Fächer-Karteikarten, das Foto von Stickerbuch und Lernbericht sowie drei GIFs
aus dem Vorstellungsvideo (`FFMPEG=…` setzen). Der Seitentext liegt in
`store/itch/description.html`, Farben und Schrift stehen in
`docs/STORE_LISTING.md`.

