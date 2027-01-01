#!/usr/bin/env python3
"""Erzeugt die 18 Töne für FillCode (`assets/audio/code/code_*.ogg`) mit Ardour.

Ablauf (wie bei den Mini-Game-Tönen, `tools/generate_minigame_audio.py`):
  1. Jeder Ton wird vollständig synthetisch mit NumPy/SciPy gerendert
     (Sinus, Glöckchen, Marimba, gefiltertes Rauschen). Keine fremden Samples,
     keine SoundFonts.
  2. Er wird als Stem in ein echtes Ardour-9-Projekt importiert; Pegel,
     Master und Export laufen über Ardour (`ardour9-export`, Flatpak
     `org.ardour.Ardour`). Die Projekte liegen unter ~/FillAudioArdour/CodeSFX.
  3. Das exportierte WAV wird mit ffmpeg zu OGG Vorbis (mono, 44,1 kHz) kodiert.

Die Vorgaben stehen in `assets/audio/code/SOUNDS_SPEC.md`.

Aufruf:
  PYTHONPATH=<ordner mit numpy, scipy, soundfile> python3 tools/generate_code_audio.py
  ... --only code_goal code_step     # nur einzelne Töne
  ... --check                        # prüft die vorhandenen Dateien gegen den Steckbrief
"""
from __future__ import annotations

import argparse
import importlib.util
import math
import subprocess
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets" / "audio" / "code"
MAX_SECONDS = 1.6
PEAK_LIMIT_DB = -1.0


def _load_base():
    """Lädt die gemeinsamen Klang-Bausteine und die Ardour-Sitzung aus dem Mini-Game-Skript."""
    spec = importlib.util.spec_from_file_location("generate_minigame_audio", ROOT / "tools" / "generate_minigame_audio.py")
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    assert spec.loader is not None
    spec.loader.exec_module(module)
    return module


base = _load_base()
SR = base.SR
RNG = np.random.default_rng(20261220)
_tone, _bell, _glide = base._tone, base._bell, base._freq_glide
place, marimba = base.place, base.marimba
lowpass, highpass, bandpass = base.lowpass, base.highpass, base.bandpass
midi_hz, note_to_midi = base.midi_hz, base.note_to_midi


def _buf(seconds: float) -> np.ndarray:
    return np.zeros((2, int(round(seconds * SR))))


def _noise(seconds: float) -> np.ndarray:
    return RNG.standard_normal(int(seconds * SR))


def _t(seconds: float) -> np.ndarray:
    return np.arange(int(seconds * SR)) / SR


def _phase(freq: np.ndarray) -> np.ndarray:
    return 2 * np.pi * np.cumsum(freq) / SR


def _finish(buf: np.ndarray, fade: float = 0.004) -> np.ndarray:
    """Weiche Kanten, damit nichts knackt; Stille am Rand bleibt unter 10 ms."""
    n = buf.shape[1]
    f = max(2, int(fade * SR))
    buf[:, :f] *= np.linspace(0.0, 1.0, f)
    buf[:, n - f:] *= np.linspace(1.0, 0.0, f)
    return buf


# ---------------------------------------------------------------------------
# Bewegung auf dem Spielfeld
# ---------------------------------------------------------------------------

def snd_step():
    buf = _buf(0.10)
    t = _t(0.10)
    thud = np.sin(_phase(_glide(190, 110, 0.10, 0.8))) * np.exp(-t * 48)
    grass = lowpass(_noise(0.10), 2400) * np.exp(-t * 55) * 0.55
    place(buf, thud * 0.8 + grass, 0.0, 0.0, 1.0)
    return _finish(buf, 0.003)


def snd_turn():
    buf = _buf(0.15)
    t = _t(0.15)
    swish = bandpass(_noise(0.15), 500, 2600) * np.sin(np.pi * np.clip(t / 0.15, 0, 1)) ** 1.5
    tone = _tone(_glide(380, 760, 0.15, 0.8), 0.15, 14, "sine", 0.28)
    place(buf, swish * 0.9 + tone, 0.0, 0.0, 1.0)
    return _finish(buf)


def snd_bump():
    buf = _buf(0.20)
    t = _t(0.20)
    plop = np.sin(_phase(_glide(300, 130, 0.20, 0.6))) * np.exp(-t * 20)
    knock = lowpass(_noise(0.20), 900) * np.exp(-t * 60) * 0.5
    place(buf, lowpass(plop * 0.9 + knock, 1800), 0.0, 0.0, 1.0)
    return _finish(buf)


def snd_splash():
    buf = _buf(0.30)
    t = _t(0.30)
    spray = bandpass(_noise(0.30), 1300, 6200) * (np.clip(t / 0.01, 0, 1) * np.exp(-t * 14))
    place(buf, spray * 0.8, 0.0, 0.0, 1.0)
    for at, f0, f1 in ((0.03, 620, 1500), (0.09, 820, 1900), (0.15, 700, 1700)):
        place(buf, _tone(_glide(f0, f1, 0.06, 1.2), 0.06, 40, "sine", 0.35), at, 0.0, 1.0)
    return _finish(buf)


def snd_ice():
    buf = _buf(0.25)
    for at, note, vel in ((0.0, "E7", 0.55), (0.05, "A6", 0.5), (0.11, "C#7", 0.45), (0.17, "G7", 0.35)):
        place(buf, _bell(midi_hz(note), 0.14, 28.0, vel), at, 0.0, 1.0)
    t = _t(0.25)
    crackle = highpass(_noise(0.25), 3200) * np.exp(-t * 30) * 0.25
    place(buf, crackle, 0.0, 0.0, 1.0)
    return _finish(buf)


def snd_slide():
    buf = _buf(0.30)
    t = _t(0.30)
    env = np.clip(t / 0.03, 0, 1) * np.clip((0.30 - t) / 0.10, 0, 1)
    hiss = highpass(_noise(0.30), 2300) * env * (0.7 + 0.3 * np.sin(2 * np.pi * 14 * t))
    zing = _tone(_glide(1000, 1500, 0.30, 1.0), 0.30, 3, "sine", 0.14)
    place(buf, hiss * 0.55 + zing, 0.0, 0.0, 1.0)
    return _finish(buf)


def snd_jump():
    buf = _buf(0.25)
    t = _t(0.25)
    base_f = _glide(230, 620, 0.25, 0.55) * (1.0 + 0.04 * np.sin(2 * np.pi * 22 * t) * np.exp(-t * 7))
    phase = _phase(base_f)
    sig = np.sin(phase) + 0.3 * np.sin(2 * phase) + 0.12 * np.sin(3 * phase)
    sig *= np.clip(t / 0.006, 0, 1) * np.exp(-t * 9.0)
    place(buf, lowpass(sig, 3800) * 0.8, 0.0, 0.0, 1.0)
    return _finish(buf)


# ---------------------------------------------------------------------------
# Zitronen-Pling (Tonleiter C-D-E-G-A), Ziel, Bausteine, Hilfe, Bonus, Fuchs
# ---------------------------------------------------------------------------

def _pling(note: str):
    def make():
        buf = _buf(0.15)
        place(buf, _bell(midi_hz(note), 0.15, 17.0, 0.9), 0.0, 0.0, 1.0)
        place(buf, marimba(note_to_midi(note), 0.12, 0.6), 0.0, 0.0, 0.45)
        return _finish(buf, 0.003)
    return make


def snd_goal():
    buf = _buf(1.05)
    for note, at in (("C5", 0.0), ("E5", 0.11), ("G5", 0.22), ("C6", 0.33)):
        place(buf, _bell(midi_hz(note), 0.5, 7.0, 0.85), at, 0.0, 1.0)
        place(buf, marimba(note_to_midi(note), 0.25, 0.7), at, 0.0, 0.6)
    for note in ("C5", "E5", "G5", "C6"):
        place(buf, _bell(midi_hz(note), 0.62, 4.5, 0.6), 0.48, 0.0, 0.8)
        place(buf, marimba(note_to_midi(note), 0.4, 0.55), 0.48, 0.0, 0.5)
    shimmer = highpass(_noise(0.5), 5200) * np.exp(-_t(0.5) * 7.0) * 0.04
    place(buf, shimmer, 0.48, 0.0, 1.0)
    return _finish(buf, 0.006)


def snd_block_place():
    buf = _buf(0.06)
    t = _t(0.06)
    tick = np.sin(2 * np.pi * 980 * t) * np.exp(-t * 85)
    click = bandpass(_noise(0.06), 1800, 5200) * np.exp(-t * 160) * 0.35
    place(buf, tick * 0.7 + click, 0.0, 0.0, 1.0)
    return _finish(buf, 0.002)


def snd_block_remove():
    buf = _buf(0.08)
    t = _t(0.08)
    puff = lowpass(_noise(0.08), 2300) * np.clip(t / 0.008, 0, 1) * np.exp(-t * 38)
    place(buf, puff, 0.0, 0.0, 1.0)
    return _finish(buf, 0.003)


def snd_hint():
    buf = _buf(0.30)
    place(buf, _bell(midi_hz("E6"), 0.30, 9.0, 0.8), 0.0, 0.0, 1.0)
    place(buf, _bell(midi_hz("B6"), 0.24, 11.0, 0.5), 0.07, 0.0, 1.0)
    return _finish(buf, 0.003)


def snd_bonus():
    buf = _buf(1.5)
    for index, note in enumerate(("G4", "C5", "E5", "G5", "C6")):
        at = index * 0.09
        place(buf, _bell(midi_hz(note), 0.5, 6.0, 0.8), at, 0.0, 1.0)
        place(buf, marimba(note_to_midi(note), 0.25, 0.7), at, 0.0, 0.6)
    chord_at = 0.55
    for note in ("C5", "E5", "G5", "C6", "E6"):
        place(buf, base.brass_stab(note_to_midi(note), 0.7, 0.55), chord_at, 0.0, 0.42)
        place(buf, _bell(midi_hz(note), 0.9, 3.4, 0.7), chord_at, 0.0, 0.8)
    place(buf, base.glock(note_to_midi("C7"), 0.5, 0.5), chord_at + 0.1, 0.0, 0.5)
    shimmer = highpass(_noise(0.9), 5000) * np.exp(-_t(0.9) * 4.0) * 0.05
    place(buf, shimmer, chord_at, 0.0, 1.0)
    return _finish(buf, 0.008)


def snd_fox():
    buf = _buf(0.20)
    for at, f0, f1 in ((0.0, 760, 1150), (0.095, 700, 1050)):
        t = _t(0.075)
        phase = _phase(_glide(f0, f1, 0.075, 0.8))
        saw = sum(np.sin(k * phase) / k for k in range(1, 7)) * (2.0 / np.pi)
        voiced = bandpass(saw, 700, 2800) * np.clip(t / 0.006, 0, 1) * np.exp(-t * 22)
        place(buf, voiced * 0.9, at, 0.0, 1.0)
    return _finish(buf, 0.004)


# (Dateiname, Funktion, Pegel-Versatz in dB relativ zur Grundlautheit, Beschreibung)
SOUNDS = [
    ("code_step", snd_step, -9.0, "weicher Schritt auf Gras"),
    ("code_turn", snd_turn, -5.0, "kurzes Wusch beim Drehen"),
    ("code_bump", snd_bump, -2.0, "gedämpftes Plopp am Busch/Fels"),
    ("code_splash", snd_splash, -4.0, "kleiner Spritzer im Teich"),
    ("code_ice", snd_ice, -4.0, "Eis knirscht/klirrt"),
    ("code_slide", snd_slide, -6.0, "Rutschen über Eis"),
    ("code_jump", snd_jump, -2.0, "Boing beim Sprung"),
    ("code_lemon_1", _pling("C5"), -1.0, "Zitronen-Pling C"),
    ("code_lemon_2", _pling("D5"), -1.0, "Zitronen-Pling D"),
    ("code_lemon_3", _pling("E5"), -1.0, "Zitronen-Pling E"),
    ("code_lemon_4", _pling("G5"), -1.0, "Zitronen-Pling G"),
    ("code_lemon_5", _pling("A5"), -1.0, "Zitronen-Pling A"),
    ("code_goal", snd_goal, 0.0, "fröhlicher Ziel-Jingle"),
    ("code_block_place", snd_block_place, -7.0, "Klick beim Ablegen eines Blocks"),
    ("code_block_remove", snd_block_remove, -8.0, "weiches Pff beim Löschen"),
    ("code_hint", snd_hint, -3.0, "heller Glöckchen-Ton für die Hilfe"),
    ("code_bonus", snd_bonus, 0.0, "Fanfare für den Münz-Bonus"),
    ("code_fox", snd_fox, -3.0, "kurzes Fuchs-Kläffen"),
]
TARGET_RMS_DB = -19.0


def _leveled(stereo: np.ndarray, offset_db: float) -> np.ndarray:
    """Gleiche Grundlautheit (RMS über den hörbaren Teil), dann Pegel-Versatz, Spitze ≤ -1 dBFS."""
    mono = stereo[0]
    active = np.abs(mono) > (10 ** (-40.0 / 20.0)) * float(np.max(np.abs(mono)))
    rms = float(np.sqrt(np.mean(mono[active] ** 2))) if np.any(active) else 1e-6
    gain = 10 ** ((TARGET_RMS_DB + offset_db) / 20.0) / max(rms, 1e-9)
    out = stereo * gain
    peak_limit = 10 ** (PEAK_LIMIT_DB / 20.0)
    peak = float(np.max(np.abs(out)))
    if peak > peak_limit * 0.97:
        out *= peak_limit * 0.97 / peak
    return out


def build(only: list[str]) -> None:
    work = base.WORK_DIR / "code_sfx"
    (work / "stems").mkdir(parents=True, exist_ok=True)
    (work / "export").mkdir(parents=True, exist_ok=True)
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    ffmpeg = base.find_ffmpeg()
    ffmpeg_cmd = [ffmpeg] if ffmpeg else ["flatpak", "run", "--command=ffmpeg", "org.ardour.Ardour"]
    for name, fn, offset_db, description in SOUNDS:
        if only and name not in only:
            continue
        stereo = _leveled(fn(), offset_db)
        left = work / "stems" / f"{name}_L.wav"
        right = work / "stems" / f"{name}_R.wav"
        base.write_stereo_wav(left, stereo)
        base.write_stereo_wav(right, stereo)
        session = base.ArdourSession(base.ARD_DIR / "CodeSFX" / name, name)
        session.add_stem(name, left, right, gain=1.0)
        session.set_master_gain(1.0)
        session.finish()
        out_wav = session.export(work / "export" / f"{name}.wav")
        ogg = OUT_DIR / f"{name}.ogg"
        cmd = ffmpeg_cmd + [
            "-hide_banner", "-loglevel", "error", "-y", "-i", str(out_wav),
            "-ac", "1", "-ar", str(SR), "-c:a", "libvorbis", "-q:a", "5",
            "-metadata", f"title=Fill Code SFX - {name}",
            "-metadata", "artist=Antonino Filippello",
            "-metadata", "album=Fill Code",
            "-metadata", "license=CC BY-NC-SA 4.0",
            "-metadata", "copyright=(c) 2026-2027 Antonino Filippello, CC BY-NC-SA 4.0",
            "-metadata", "comment=Original synthetic production, mixed and exported with Ardour; no third-party samples.",
            str(ogg),
        ]
        subprocess.run(cmd, check=True)
        print(f"SFX  {name}.ogg  ({stereo.shape[1] / SR:.2f}s)  {description}")


def check() -> int:
    errors: list[str] = []
    for name, _fn, _offset, _description in SOUNDS:
        path = OUT_DIR / f"{name}.ogg"
        if not path.is_file():
            errors.append(f"{name}.ogg fehlt")
            continue
        data, rate = sf.read(str(path), always_2d=True)
        info = sf.info(str(path))
        if info.channels != 1:
            errors.append(f"{name}.ogg ist nicht mono ({info.channels} Kanäle)")
        if rate != 44100:
            errors.append(f"{name}.ogg hat {rate} Hz statt 44100 Hz")
        seconds = len(data) / rate
        if seconds > MAX_SECONDS:
            errors.append(f"{name}.ogg ist {seconds:.2f} s lang (max. {MAX_SECONDS} s)")
        peak = float(np.max(np.abs(data))) if len(data) else 0.0
        peak_db = 20 * math.log10(peak + 1e-12)
        if peak_db > -0.8:
            errors.append(f"{name}.ogg ist übersteuert ({peak_db:.1f} dBFS)")
        if peak_db < -20.0:
            errors.append(f"{name}.ogg ist fast stumm ({peak_db:.1f} dBFS)")
        lead = int(np.argmax(np.abs(data[:, 0]) > 0.02)) / rate
        if lead > 0.03:
            errors.append(f"{name}.ogg beginnt erst nach {lead * 1000:.0f} ms")
    if errors:
        for message in errors:
            print("FEHLER:", message)
        return 1
    print(f"generate_code_audio --check: OK ({len(SOUNDS)} Töne, mono, 44,1 kHz, ≤ {MAX_SECONDS} s, nicht übersteuert)")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--only", nargs="*", default=[], help="nur diese Töne (z. B. code_goal)")
    parser.add_argument("--check", action="store_true", help="vorhandene Dateien prüfen")
    args = parser.parse_args()
    if args.check:
        return check()
    build(args.only)
    return check() if not args.only else 0


if __name__ == "__main__":
    raise SystemExit(main())
