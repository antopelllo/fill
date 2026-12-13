# Piper TTS – optionales Stimmenpaket (Linux/Desktop)

Fill funktioniert **ohne** dieses Paket: Standard ist die System-Sprachausgabe
(Linux `spd-say`, Android/Windows/macOS System-TTS, Web Browser-Stimme).
Die neuronale Piper-Stimme ist ein **optionales Zusatzpaket** und standardmäßig
aus. Aktiviert wird sie im Elternbereich unter „Neuronale Stimme“.

## Warum optional?

Die Piper-Engine selbst ist MIT, sie enthält aber **espeak-ng (GPLv3+)** und
große ONNX-Modelle (je ~60–115 MB). Damit der Fill-Quellcode unter MIT bleiben
kann und nicht versehentlich GPL-Binaries mitverteilt werden, liegen diese
Dateien **nicht im Repository** (siehe `.gitignore`) und werden nur auf Wunsch
lokal installiert:

```bash
tools/fetch_piper.sh              # nach assets/tts/piper/ (Entwicklung)
tools/fetch_piper.sh --user-dir   # nach user://piper (exportierte Builds)
```

## Aufbau

```text
<basis>/piper/
├── linux-x86_64/            Piper-Binaries + espeak-ng (GPLv3+, nicht im Repo)
│   ├── piper
│   ├── espeak-ng, libespeak-ng.so*, espeak-ng-data/
│   ├── piper_phonemize, libpiper_phonemize.so*
│   ├── libonnxruntime.so*        (MIT)
│   └── libtashkeel_model.ort     (nur Arabisch, für Fill ungenutzt)
└── voices/
    ├── de_DE-thorsten-high.onnx    (+ .json)   Linux/Desktop, CC0
    ├── en_GB-cori-high.onnx        (+ .json)   Linux/Desktop, public domain
    ├── de_DE-thorsten-medium.onnx  (+ .json)   Web-Build, CC0
    └── en_GB-cori-medium.onnx      (+ .json)   Web-Build, CC BY 4.0
```

Suchreihenfolge zur Laufzeit: `user://piper` → `res://assets/tts/piper`.

## Stimmen

**Web-Build (itch.io):**

- **Deutsch:** `de_DE-thorsten-medium` – Thorsten-Voice, Datensatz CC0.
  https://huggingface.co/rhasspy/piper-voices/tree/main/de/de_DE/thorsten/medium
- **Englisch:** `en_GB-cori-medium` – Cori Samuel, Hi-Fi TTS, **CC BY 4.0**
  (NVIDIA Corporation). Namensnennung: `LICENSES/TTS-VOICES.md`.
  https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_GB/cori/medium

**Linux/Desktop (optional):**

- **Deutsch:** `de_DE-thorsten-high` – Thorsten-Voice, Datensatz CC0.
  https://huggingface.co/rhasspy/piper-voices/tree/main/de/de_DE/thorsten/high
- **Englisch:** `en_GB-cori-high` – LibriVox, gemeinfrei (public domain).
  https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_GB/cori/high

Das Stimmen-Repository `rhasspy/piper-voices` steht unter MIT; die Model Cards
nennen zusätzlich die Lizenz der Trainingsdaten. Die Medium-Stimmen sind
kleinere Modellstufen derselben Sprecher (ca. 63 MB statt ca. 114 MB), keine
anderen Personen.

## Web-Paket laden

```bash
tools/fetch_piper.sh --web-medium   # Medium-Stimmen + Piper-WASM
tools/fetch_piper.sh --web          # High-Stimmen + Piper-WASM (Linux/Desktop)
```

## Lizenzen

- `LICENSE-Piper.txt` – MIT-Lizenz der Piper-Engine
- `MODEL_CARD-thorsten-medium.txt` / `MODEL_CARD-thorsten-high.txt` – Deutsch
- `MODEL_CARD-en_GB-cori-medium.txt` / `MODEL_CARD-en_GB-cori-high.txt` – Englisch
- espeak-ng: GPLv3+ (Volltext in `LICENSES/GPL-3.0.txt`)
- ONNX Runtime: MIT (siehe `THIRD-PARTY-NOTICES.md`)

Wer ein Paket **mit** diesem Ordner veröffentlicht, verteilt GPLv3-Binaries und
muss die GPLv3-Pflichten erfüllen (Lizenztext, Quellenangabe). Der Fill-Quellcode
selbst bleibt davon unberührt, solange das Paket getrennt bleibt.
