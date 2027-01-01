# Datenschutzerklärung / Privacy Policy

**Fill – Lern-App für Vorschule bis Klasse 4**
Stand: 01.01.2027

Verantwortlich: Antonino Filippello · Kontakt: Issues des Projekts ·
Projekt: `<https://github.com/antopelllo/fill>`

> Diese Erklärung ist auch als Seite für den Play-Store-Eintrag geeignet
> (GitHub Pages/Codeberg Pages) und muss unter einer öffentlich erreichbaren
> HTTPS-URL liegen.

## Kurzfassung

Fill sammelt **keine personenbezogenen Daten**, überträgt **keine Daten** an
Server und enthält **keine Werbung, kein Tracking und keine In-App-Käufe**.
Die Android-App hat **keine Internet-Berechtigung**. Alle Lernstände bleiben
lokal auf dem Gerät.

## 1. Welche Daten verarbeitet die App?

- **Lernstände und Einstellungen:** Name des Kindes (frei wählbar), Klasse,
  Avatar, Münzen, Sticker, Fortschritt, Highscores, Lautstärke- und
  TTS-Einstellungen. Diese Daten werden ausschließlich lokal in
  `user://save_data.json` gespeichert (mit `.tmp`/`.bak`-Sicherung).
- **Eigene Aufgaben und Content-Pakete:** lokal unter
  `user://generated_lessons/` bzw. `user://content_packs/`.
- **Eigene Wimmelbilder:** Von Eltern ausgewählte Bilder werden lokal unter
  `user://wimmel/` gespeichert, neu kodiert (ohne EXIF/Metadaten) und
  ausschließlich auf dem Gerät verwendet. Sie werden nicht hochgeladen.
- **Keine** Standort-, Kamera-, Mikrofon- oder Kontaktdaten.
- **Keine** Geräte-ID, Werbe-ID, IP-Adresse oder Nutzungsanalyse.

## 2. Netzwerk und Sprachausgabe

- Die Android-App besitzt keine Internet-Berechtigung und baut keine
  Verbindungen auf.
- Die Sprachausgabe nutzt die **System-TTS** des Geräts. Dabei kann das
  Betriebssystem oder die installierte TTS-Engine Text lokal verarbeiten oder –
  abhängig von der Systemeinstellung – Stimmen nachladen. Fill selbst sendet
  keinen Text an Server.
- Der Web-Build kann Browser-TTS oder ein optionales, lokal gebündeltes
  Piper-Paket nutzen. Auch dort werden keine Inhalte an Fill-Server gesendet.

## 3. Kinder und Jugendschutz

Fill richtet sich an Kinder im Vorschul- und Grundschulalter. Es werden
bewusst keine Konten, Chats, Werbung, Käufe oder externen Links für Kinder
angeboten. Der Elternbereich ist PIN-geschützt. Es werden keine Daten von
Kindern erhoben oder weitergegeben.

## 4. Speicherdauer und Löschung

- Daten bleiben so lange auf dem Gerät, bis die App gelöscht oder der
  Fortschritt im Elternbereich zurückgesetzt wird.
- **Fortschritt zurücksetzen:** Elternbereich → Einstellungen → Fortschritt
  löschen. Eigene Wimmelbilder und hochgeladene Bilder bleiben dabei
  erhalten und werden separat in der Wimmel-Werkstatt gelöscht.
- **Alles löschen:** App deinstallieren; damit werden die lokalen Daten
  entfernt.

## 5. Weitergabe an Dritte

Es findet keine Weitergabe statt. Die App enthält keine Analyse-, Werbe- oder
Crash-Reporting-SDKs. Eingebundene freie Komponenten (Godot, Noto-Schriften,
Tierstimmen) sind in `THIRD-PARTY-NOTICES.md` und `LICENSES/` dokumentiert.
Der Quellcode von Fill steht unter der MIT-Lizenz; Bilder, Musik und
Lerninhalte stehen unter CC BY-NC-SA 4.0. Details in `NOTICE` und
`LICENSES/ART-ASSETS.md`.

## 6. Änderungen

Änderungen dieser Erklärung werden im Repository veröffentlicht. Die jeweils
aktuelle Fassung gilt mit dem nächsten Release.

## 7. Kontakt

Fragen zum Datenschutz: über die Issues des Projekts:
<https://github.com/antopelllo/fill/issues>.

---

# Privacy Policy (English summary)

Fill collects **no personal data**, sends **no data to any server**, and
contains **no ads, tracking, or in-app purchases**. The Android app has **no
internet permission**. Learning progress and settings are stored only locally
in `user://save_data.json`. Speech output uses the device's system TTS; Fill
itself transmits no text. Data is deleted by uninstalling the app or resetting
progress in the parent area. Contact: project issues at
<https://github.com/antopelllo/fill/issues>.
