#!/usr/bin/env python3
"""Erzeugt den ruhigen Lern-Loop für Fill.

Der Track ist vollständig synthetisch: Rhodes, Bass, Marimba, Fläche,
leise Drums, Vinyl-Textur und ein synthetischer Raum. Es werden keine
fremden Samples verwendet.

Ausgabe:
  assets/audio/music/fill_study_loop.ogg   (72 s, nahtloser Loop)
  music_source/fill_study_loop.mid         (bearbeitbares Arrangement)

Aufruf:
  PYTHONPATH=/tmp/opencode/pylibs python3 tools/generate_study_music.py
"""
from __future__ import annotations

import argparse
import math
import os
import shutil
import struct
import subprocess
import tempfile
from pathlib import Path

import numpy as np
from scipy import signal

ROOT = Path(__file__).resolve().parents[1]
OGG_PATH = ROOT / "assets" / "audio" / "music" / "fill_study_loop.ogg"
MIDI_PATH = ROOT / "music_source" / "fill_study_loop.mid"

SR = 44_100
BPM = 80.0
BEAT = 60.0 / BPM
BAR = 4.0 * BEAT
BARS = 24
LOOP_SECONDS = BARS * BAR
TAIL_SECONDS = 6.0
TOTAL_SECONDS = LOOP_SECONDS + TAIL_SECONDS
TOTAL_SAMPLES = int(round(TOTAL_SECONDS * SR))
LOOP_SAMPLES = int(round(LOOP_SECONDS * SR))
RNG = np.random.default_rng(20261213)

# Akkorde als MIDI-Noten: Cmaj9, Am9, Fmaj9, G9sus.
CHORDS = [
    [52, 55, 59, 62],
    [52, 55, 59, 60],
    [53, 57, 60, 64],
    [53, 57, 60, 62],
]
ROOTS = [36, 33, 41, 43]
FIFTHS = [43, 40, 48, 50]


def midi_hz(note: float) -> float:
    return 440.0 * (2.0 ** ((note - 69.0) / 12.0))


def add_note(track: list[dict], bar: float, beat: float, note: int,
             duration: float, velocity: int, channel: int) -> None:
    track.append({
        "start": (bar * 4.0 + beat) * BEAT,
        "duration": duration * BEAT,
        "note": int(note),
        "velocity": int(np.clip(velocity, 1, 127)),
        "channel": channel,
    })


def add_at_time(track: list[dict], start_seconds: float, note: int,
                duration_seconds: float, velocity: int, channel: int) -> None:
    track.append({
        "start": start_seconds,
        "duration": duration_seconds,
        "note": int(note),
        "velocity": int(np.clip(velocity, 1, 127)),
        "channel": channel,
    })


def human(amount: float = 0.004) -> float:
    return float(RNG.uniform(-amount, amount))


def pan_gains(pan: float) -> tuple[float, float]:
    pan = float(np.clip(pan, -1.0, 1.0))
    angle = (pan + 1.0) * math.pi / 4.0
    return math.cos(angle), math.sin(angle)


def place(buffer: np.ndarray, signal_mono: np.ndarray,
          start_seconds: float, pan: float, gain: float) -> None:
    start = int(round(start_seconds * SR))
    if start >= buffer.shape[1] or signal_mono.size == 0:
        return
    if start < 0:
        signal_mono = signal_mono[-start:]
        start = 0
    length = min(signal_mono.size, buffer.shape[1] - start)
    if length <= 0:
        return
    left, right = pan_gains(pan)
    buffer[0, start:start + length] += signal_mono[:length] * gain * left
    buffer[1, start:start + length] += signal_mono[:length] * gain * right


def envelope(length: int, attack: float, release_start: float,
             release: float) -> np.ndarray:
    t = np.arange(length) / SR
    env = np.ones(length)
    if attack > 0:
        env *= np.clip(t / attack, 0.0, 1.0)
    if release > 0:
        env *= np.clip((release_start + release - t) / release, 0.0, 1.0)
    return env


def lowpass(x: np.ndarray, cutoff: float, order: int = 2) -> np.ndarray:
    sos = signal.butter(order, min(cutoff, SR * 0.49) / (SR / 2.0),
                        btype="low", output="sos")
    return signal.sosfilt(sos, x)


def highpass(x: np.ndarray, cutoff: float, order: int = 2) -> np.ndarray:
    sos = signal.butter(order, cutoff / (SR / 2.0), btype="high", output="sos")
    return signal.sosfilt(sos, x)


def bandpass(x: np.ndarray, low: float, high: float, order: int = 2) -> np.ndarray:
    sos = signal.butter(order, [low / (SR / 2.0), high / (SR / 2.0)],
                        btype="band", output="sos")
    return signal.sosfilt(sos, x)


# ---------------------------------------------------------------------------
# Instrumente
# ---------------------------------------------------------------------------

def rhodes(note: int, duration: float, velocity: float) -> np.ndarray:
    f = midi_hz(note)
    ring = min(4.2, max(1.3, duration + 1.9))
    n = int(ring * SR)
    t = np.arange(n) / SR
    attack = 1.0 - np.exp(-t / 0.0035)
    body_env = attack * np.exp(-t * 2.05)
    body_env *= np.clip((duration + 1.9 - t) / 0.7, 0.0, 1.0)

    # FM-Kern mit abklingendem Modulationsindex und tineartigem Anschlag.
    index = (1.25 * np.exp(-t * 3.4) + 0.16)
    carrier = np.sin(2.0 * np.pi * f * t + index * np.sin(2.0 * np.pi * 2.0 * f * t))
    tine = 0.28 * np.sin(2.0 * np.pi * 7.0 * f * t + 0.4) * np.exp(-t * 14.0)
    lower = 0.20 * np.sin(2.0 * np.pi * f * t + 0.2) * np.exp(-t * 1.2)
    tremolo = 1.0 + 0.035 * np.sin(2.0 * np.pi * 4.1 * t + float(RNG.uniform(0, 6.28)))
    sig = (carrier * 0.72 + tine + lower) * body_env * tremolo
    sig = lowpass(sig, 6400.0, 2)
    return sig * (velocity ** 1.35)


def electric_bass(note: int, duration: float, velocity: float) -> np.ndarray:
    f = midi_hz(note)
    length = duration + 0.16
    n = int(length * SR)
    t = np.arange(n) / SR
    # Kleiner Pitch-Fall beim Anschlag, danach stabil.
    freq = f * (1.0 + 0.011 * np.exp(-t / 0.035))
    phase = 2.0 * np.pi * np.cumsum(freq) / SR
    env = envelope(n, 0.008, duration, 0.11)
    sig = (np.sin(phase) + 0.28 * np.sin(2.0 * phase + 0.2)
           + 0.07 * np.sin(3.0 * phase + 0.7))
    sig = np.tanh(sig * 1.35) * env
    sig = lowpass(sig, 480.0, 2)
    sig = highpass(sig, 32.0, 2)
    return sig * (velocity ** 1.2)


def marimba(note: int, duration: float, velocity: float) -> np.ndarray:
    f = midi_hz(note)
    ring = min(2.8, max(1.1, duration + 1.3))
    n = int(ring * SR)
    t = np.arange(n) / SR
    attack = np.clip(t / 0.0025, 0.0, 1.0)
    sig = (
        np.sin(2.0 * np.pi * f * t) * np.exp(-t * 2.0)
        + 0.24 * np.sin(2.0 * np.pi * f * 3.93 * t + 0.3) * np.exp(-t * 4.4)
        + 0.045 * np.sin(2.0 * np.pi * f * 9.1 * t + 1.1) * np.exp(-t * 7.5)
    )
    mallet = bandpass(RNG.standard_normal(n), 1400.0, 6500.0)
    mallet *= np.exp(-t * 85.0) * 0.07
    sig = (sig * 0.72 + mallet) * attack
    sig *= np.clip((ring - t) / 0.28, 0.0, 1.0)
    sig = lowpass(sig, 8200.0, 2)
    return sig * (velocity ** 1.25)


def glass_note(note: int, velocity: float) -> np.ndarray:
    f = midi_hz(note)
    n = int(2.4 * SR)
    t = np.arange(n) / SR
    sig = (
        np.sin(2.0 * np.pi * f * t) * np.exp(-t * 2.6)
        + 0.18 * np.sin(2.0 * np.pi * f * 2.01 * t) * np.exp(-t * 3.4)
        + 0.05 * np.sin(2.0 * np.pi * f * 5.4 * t) * np.exp(-t * 5.0)
    )
    sig *= np.clip(t / 0.003, 0.0, 1.0)
    return lowpass(sig, 7200.0, 2) * velocity


def pad_chord(notes: list[int], duration: float, velocity: float) -> np.ndarray:
    length = duration + 1.6
    n = int(length * SR)
    t = np.arange(n) / SR
    env = envelope(n, 1.0, duration, 1.6) ** 1.4
    out = np.zeros(n)
    for note in notes:
        f = midi_hz(note)
        for detune, amp in ((-0.004, 0.5), (0.004, 0.5)):
            ff = f * (1.0 + detune)
            # Additive Sägezahnfläche, bandbegrenzt und weich.
            for k in range(1, 9):
                if ff * k >= SR * 0.45:
                    break
                out += (amp / k) * np.sin(2.0 * np.pi * ff * k * t
                                          + float(RNG.uniform(0, 6.28)))
    out = lowpass(out, 900.0, 2) * env
    return out * velocity


def kick(velocity: float) -> np.ndarray:
    n = int(0.55 * SR)
    t = np.arange(n) / SR
    freq = 42.0 + 82.0 * np.exp(-t * 28.0)
    phase = 2.0 * np.pi * np.cumsum(freq) / SR
    body = np.sin(phase) * np.exp(-t * 8.5)
    click = bandpass(RNG.standard_normal(n), 900.0, 5000.0) * np.exp(-t * 90.0) * 0.12
    sig = np.tanh((body + click) * 1.5)
    return sig * velocity


def snare(velocity: float) -> np.ndarray:
    n = int(0.48 * SR)
    t = np.arange(n) / SR
    noise = bandpass(RNG.standard_normal(n), 1000.0, 5200.0)
    clap = np.zeros(n)
    for offset in (0.0, 0.008, 0.016):
        idx = int(offset * SR)
        burst = bandpass(RNG.standard_normal(n - idx), 1400.0, 4300.0)
        clap[idx:] += burst * np.exp(-np.arange(n - idx) / SR * 55.0)
    body = np.sin(2.0 * np.pi * 178.0 * t) * np.exp(-t * 16.0)
    sig = noise * np.exp(-t * 19.0) * 0.65 + clap * 0.18 + body * 0.42
    sig = highpass(sig, 180.0, 2)
    return sig * velocity


def hat(velocity: float, open_hat: bool = False) -> np.ndarray:
    length = 0.42 if open_hat else 0.12
    n = int(length * SR)
    t = np.arange(n) / SR
    noise = highpass(RNG.standard_normal(n), 6800.0, 3)
    decay = 10.0 if open_hat else 62.0
    sig = noise * np.exp(-t * decay)
    sig *= np.clip(t / 0.0015, 0.0, 1.0)
    return sig * velocity


def shaker(velocity: float) -> np.ndarray:
    n = int(0.16 * SR)
    t = np.arange(n) / SR
    noise = bandpass(RNG.standard_normal(n), 3200.0, 9000.0)
    env = np.clip(t / 0.012, 0.0, 1.0) * np.exp(-t * 28.0)
    return noise * env * velocity


def rim(velocity: float) -> np.ndarray:
    n = int(0.11 * SR)
    t = np.arange(n) / SR
    sig = (np.sin(2.0 * np.pi * 940.0 * t) * 0.6
           + np.sin(2.0 * np.pi * 1660.0 * t) * 0.25)
    sig *= np.exp(-t * 42.0)
    return bandpass(sig, 500.0, 4000.0) * velocity


def cymbal_swell(velocity: float) -> np.ndarray:
    n = int(2.6 * SR)
    t = np.arange(n) / SR
    noise = highpass(RNG.standard_normal(n), 4200.0, 3)
    env = np.clip(t / 2.1, 0.0, 1.0) ** 2.2
    env *= np.clip((2.6 - t) / 0.35, 0.0, 1.0)
    return noise * env * velocity


# ---------------------------------------------------------------------------
# Arrangement
# ---------------------------------------------------------------------------

def build_tracks() -> dict[str, list[dict]]:
    ep: list[dict] = []
    bass: list[dict] = []
    melody: list[dict] = []
    pad: list[dict] = []
    drums: list[dict] = []
    sparkle: list[dict] = []

    def chord_for(bar: int) -> list[int]:
        return CHORDS[bar % 4]

    # Rhodes-Komp: intro ruhig, danach mit sanften Offbeat-Antworten.
    for bar in range(BARS):
        chord = chord_for(bar)
        velocity = 74 if bar < 4 else (80 if bar < 20 else 70)
        add_note(ep, bar, 0.0, chord[0], 3.6, velocity, 0)
        if bar < 4:
            add_note(ep, bar, 0.0, chord[1], 3.6, velocity - 3, 0)
            add_note(ep, bar, 0.0, chord[2], 3.6, velocity - 5, 0)
            add_note(ep, bar, 0.0, chord[3], 3.6, velocity - 7, 0)
        else:
            add_note(ep, bar, 0.0, chord[1], 2.1, velocity - 6, 0)
            add_note(ep, bar, 0.0, chord[2], 3.5, velocity - 4, 0)
            add_note(ep, bar, 0.0, chord[3], 3.5, velocity - 2, 0)
            if bar >= 4 and bar not in (11, 19, 23):
                add_note(ep, bar, 2.52 + human(0.02), chord[1] + 12, 0.75,
                         max(30, velocity - 40), 0)
                add_note(ep, bar, 2.52 + human(0.02), chord[2], 0.8,
                         max(30, velocity - 38), 0)
                add_note(ep, bar, 2.52 + human(0.02), chord[3], 0.8,
                         max(30, velocity - 34), 0)
        if bar >= 12:
            add_note(ep, bar, 3.52 + human(0.02), chord[3], 0.55,
                     max(22, velocity - 54), 0)

    # Bass.
    for bar in range(4, BARS):
        root = ROOTS[bar % 4]
        fifth = FIFTHS[bar % 4]
        if bar < 12:
            add_note(bass, bar, 0.0, root, 1.35, 78, 1)
            add_note(bass, bar, 1.52 + human(), root, 0.52, 62, 1)
            add_note(bass, bar, 2.52 + human(), fifth, 0.76, 68, 1)
            if bar % 2 == 0:
                add_note(bass, bar, 3.52 + human(), root + 12, 0.34, 54, 1)
        elif bar < 20:
            add_note(bass, bar, 0.0, root, 0.9, 80, 1)
            add_note(bass, bar, 1.26 + human(), root, 0.38, 58, 1)
            add_note(bass, bar, 1.76 + human(), fifth, 0.32, 56, 1)
            add_note(bass, bar, 2.52 + human(), root, 0.82, 72, 1)
            add_note(bass, bar, 3.52 + human(), fifth + 12, 0.3, 48, 1)
        else:
            add_note(bass, bar, 0.0, root, 2.4, 66, 1)
            add_note(bass, bar, 2.52 + human(), fifth, 0.72, 50, 1)

    # Marimba-Melodie, bewusst luftig und ohne Dauerbeschallung.
    phrase_a = [
        (4, 2.0, 67, 0.5, 86), (4, 2.5, 71, 0.5, 80),
        (5, 0.5, 76, 1.2, 88), (5, 2.0, 74, 0.5, 78), (5, 2.5, 72, 0.75, 82),
        (6, 0.0, 69, 0.5, 80), (6, 1.0, 72, 0.75, 84), (6, 2.0, 76, 1.25, 92),
        (7, 0.0, 74, 0.75, 84), (7, 1.5, 72, 0.5, 78), (7, 2.5, 69, 1.0, 76),
        (8, 2.5, 67, 0.75, 78),
        (9, 0.5, 76, 1.0, 86), (9, 2.0, 72, 0.5, 76), (9, 2.5, 74, 0.75, 80),
        (10, 0.0, 72, 0.5, 80), (10, 1.0, 69, 0.75, 76), (10, 2.0, 72, 1.0, 82),
        (11, 0.0, 74, 1.0, 84), (11, 2.0, 76, 0.75, 86), (11, 3.0, 74, 0.5, 78),
        (11, 3.5, 72, 0.75, 80),
    ]
    phrase_b = [
        (12, 0.0, 79, 0.75, 90), (12, 1.0, 76, 0.5, 82), (12, 1.5, 74, 0.75, 84),
        (13, 2.0, 72, 0.5, 78), (13, 2.5, 76, 0.75, 84),
        (14, 0.0, 81, 1.0, 92), (14, 1.5, 79, 0.5, 84), (14, 2.0, 76, 1.0, 88),
        (15, 0.0, 74, 1.5, 86), (15, 2.5, 72, 0.75, 80),
        (16, 0.0, 76, 0.75, 88), (16, 1.0, 79, 0.75, 90), (16, 2.0, 74, 1.0, 84),
        (17, 0.0, 72, 1.0, 82), (17, 1.5, 69, 0.5, 76), (17, 2.0, 71, 1.0, 80),
        (18, 0.0, 72, 0.75, 82), (18, 1.0, 74, 0.5, 78), (18, 2.0, 76, 0.75, 86),
        (18, 3.0, 79, 1.0, 90),
        (19, 0.0, 74, 2.0, 86), (19, 3.0, 76, 0.5, 80),
    ]
    phrase_out = [
        (20, 2.5, 67, 0.75, 70),
        (21, 0.0, 76, 1.0, 78), (21, 2.0, 72, 0.75, 70),
        (22, 1.0, 69, 0.75, 68), (22, 2.5, 72, 1.0, 72),
        (23, 0.0, 74, 1.5, 74), (23, 2.0, 76, 1.0, 72), (23, 3.5, 74, 0.5, 64),
    ]
    intro_melody = [(2, 2.5, 67, 0.75, 64), (3, 2.0, 72, 0.5, 62), (3, 3.0, 76, 0.75, 60)]
    for bar, beat, note, length, velocity in intro_melody + phrase_a + phrase_b + phrase_out:
        add_note(melody, bar, beat + human(0.012), note, length, velocity, 2)

    # Ein paar hohe Glitzerpunkte an Phrasenenden.
    for bar, beat, note, velocity in [
        (7, 3.5, 91, 52), (11, 3.75, 88, 46), (15, 3.5, 91, 48),
        (19, 3.5, 88, 44), (23, 3.0, 91, 40),
    ]:
        add_at_time(sparkle, (bar * 4.0 + beat) * BEAT, note, 1.6, velocity, 4)

    # Fläche folgt den Akkorden, aber leise und mit langem Atem.
    for bar in range(0, BARS, 2):
        chord = chord_for(bar)
        add_note(pad, bar, 0.0, chord[0] - 12, 7.5, 42, 3)
        add_note(pad, bar, 0.0, chord[1], 7.5, 38, 3)
        add_note(pad, bar, 0.0, chord[2], 7.5, 36, 3)

    # Drums, mit Swing auf den Achteln.
    def swung(beat: float) -> float:
        # Offbeat-Achtel etwas nach hinten; geradzahlige Achtel bleiben gerade.
        return beat + (0.07 if abs((beat % 1.0) - 0.5) < 0.001 else 0.0)

    for bar in range(BARS):
        if bar < 4:
            continue
        for beat in (0.0, 2.5):
            add_at_time(drums, (bar * 4.0 + beat) * BEAT + human(0.003),
                        36, 0.2, 112 if beat == 0.0 else 92, 9)
        if bar >= 8 and bar % 2 == 0:
            add_at_time(drums, (bar * 4.0 + 1.78) * BEAT + human(0.003),
                        36, 0.18, 72, 9)
        if bar >= 12 and bar % 4 == 3:
            add_at_time(drums, (bar * 4.0 + 3.52) * BEAT + human(0.003),
                        36, 0.16, 64, 9)
        for beat in (1.0, 3.0):
            add_at_time(drums, (bar * 4.0 + beat) * BEAT + human(0.004),
                        38, 0.2, 100 if beat == 1.0 else 94, 9)
        if bar >= 8 and bar % 4 == 1:
            add_at_time(drums, (bar * 4.0 + 3.76) * BEAT + human(0.004),
                        38, 0.13, 38, 9)
        for step in range(8):
            beat = step * 0.5
            time_beat = swung(beat)
            velocity = (68 if step % 2 == 1 else 48) + int(RNG.integers(-4, 5))
            if bar >= 12:
                velocity += 8
            if bar >= 20:
                velocity -= 12
            add_at_time(drums, (bar * 4.0 + time_beat) * BEAT + human(0.004),
                        42, 0.09, velocity, 9)
        if bar in (11, 15, 19):
            add_at_time(drums, (bar * 4.0 + 3.52) * BEAT + human(0.004),
                        46, 0.35, 54, 9)
        if 12 <= bar < 20:
            for step in range(16):
                beat = step * 0.25
                if step % 2 == 0 and step % 4 != 0:
                    continue
                velocity = 28 + (8 if step % 4 == 0 else 0) + int(RNG.integers(-3, 4))
                add_at_time(drums, (bar * 4.0 + beat) * BEAT + human(0.004),
                            70, 0.1, max(18, velocity), 9)
            if bar % 2 == 0:
                add_at_time(drums, (bar * 4.0 + 2.76) * BEAT + human(0.004),
                            37, 0.12, 56, 9)

    add_at_time(drums, (3.0 * 4.0 + 2.0) * BEAT, 49, 1.8, 34, 9)
    add_at_time(drums, (23.0 * 4.0 + 3.0) * BEAT, 49, 2.2, 28, 9)

    return {
        "ep": ep,
        "bass": bass,
        "melody": melody,
        "pad": pad,
        "drums": drums,
        "sparkle": sparkle,
    }


# ---------------------------------------------------------------------------
# Rendering
# ---------------------------------------------------------------------------

def render() -> tuple[np.ndarray, dict[str, list[dict]]]:
    tracks = build_tracks()
    dry = np.zeros((2, TOTAL_SAMPLES), dtype=np.float64)
    send = np.zeros((2, TOTAL_SAMPLES), dtype=np.float64)

    def render_track(events: list[dict], instrument, gain: float,
                     pan_spread: float, send_level: float,
                     channel_filter: set[int] | None = None) -> None:
        for event in events:
            if channel_filter is not None and event["channel"] not in channel_filter:
                continue
            note = int(event["note"])
            velocity = float(event["velocity"]) / 127.0
            if instrument is marimba:
                mono = marimba(note, event["duration"], velocity)
            elif instrument is glass_note:
                mono = glass_note(note, velocity)
            elif instrument is rhodes:
                mono = rhodes(note, event["duration"], velocity)
            elif instrument is electric_bass:
                mono = electric_bass(note, event["duration"], velocity)
            elif instrument is pad_chord:
                continue
            else:
                mono = instrument(note, event["duration"], velocity)
            pan = float(np.clip(RNG.normal(0.0, pan_spread), -0.65, 0.65))
            place(dry, mono, event["start"], pan, gain)
            if send_level > 0:
                place(send, mono, event["start"], pan * 1.3, gain * send_level)

    render_track(tracks["ep"], rhodes, 0.33, 0.32, 0.30)
    render_track(tracks["bass"], electric_bass, 0.40, 0.02, 0.015)
    render_track(tracks["melody"], marimba, 0.35, 0.28, 0.40)
    render_track(tracks["sparkle"], glass_note, 0.22, 0.45, 0.55)

    # Pad als Akkordfläche; pro Zwei-Takt-Block ein Akkord.
    for bar in range(0, BARS, 2):
        chord = CHORDS[bar % 4]
        mono = pad_chord(chord, 7.5 * BEAT, 0.70)
        place(dry, mono, bar * BAR, -0.1, 0.10)
        place(send, mono, bar * BAR, -0.1, 0.042)

    # Drums: eigener, trockener Bus mit wenig Raum.
    drum_gain = {
        36: 0.42, 38: 0.26, 42: 0.13, 46: 0.11,
        70: 0.085, 37: 0.14, 49: 0.06,
    }
    for event in tracks["drums"]:
        note = event["note"]
        velocity = float(event["velocity"]) / 127.0
        if note == 36:
            mono = kick(velocity)
        elif note == 38:
            mono = snare(velocity)
        elif note in (42, 46):
            mono = hat(velocity, open_hat=(note == 46))
        elif note == 70:
            mono = shaker(velocity)
        elif note == 37:
            mono = rim(velocity)
        elif note == 49:
            mono = cymbal_swell(velocity)
        else:
            continue
        pan = 0.0 if note in (36, 38) else (-0.24 if note in (42, 46) else 0.28)
        place(dry, mono, event["start"], pan, drum_gain[note])
        if note in (38, 37):
            place(send, mono, event["start"], pan, drum_gain[note] * 0.28)

    # Synthetischer Raum: kurze, dunkle Impulsantwort.
    ir_len = int(2.6 * SR)
    ir_t = np.arange(ir_len) / SR
    ir = []
    for _ in range(2):
        noise = RNG.standard_normal(ir_len)
        noise = lowpass(noise, 4800.0, 2)
        noise = highpass(noise, 180.0, 2)
        env = np.exp(-ir_t * 2.45) * np.clip(ir_t / 0.018, 0.0, 1.0)
        noise *= env
        for delay, amount in ((0.019, 0.34), (0.031, 0.23), (0.047, 0.16)):
            idx = int(delay * SR)
            noise[idx] += amount * 0.15
        noise /= np.sqrt(np.sum(noise ** 2) + 1e-12)
        ir.append(noise)
    wet = np.zeros_like(send)
    for ch in range(2):
        wet[ch] = signal.fftconvolve(send[ch], ir[ch], mode="full")[:TOTAL_SAMPLES]

    mixed = dry + wet * 0.9

    # Nahtloser Loop: Hall- und Instrumentenausläufer ans Ende des Loops legen.
    tail = TOTAL_SAMPLES - LOOP_SAMPLES
    mixed[:, :tail] += mixed[:, LOOP_SAMPLES:LOOP_SAMPLES + tail]
    mixed = mixed[:, :LOOP_SAMPLES]

    # Vinyl-Textur, ebenfalls loopfest.
    texture = np.zeros_like(mixed)
    for ch in range(2):
        hiss = RNG.standard_normal(LOOP_SAMPLES)
        hiss = lowpass(hiss, 7000.0, 2)
        hiss = highpass(hiss, 240.0, 2) * 0.0022
        crackle = np.zeros(LOOP_SAMPLES)
        count = int(LOOP_SECONDS * 7.5)
        positions = RNG.integers(0, LOOP_SAMPLES, count)
        for pos in positions:
            length = int(RNG.integers(40, 150))
            if pos + length >= LOOP_SAMPLES:
                continue
            burst = RNG.standard_normal(length) * np.exp(-np.arange(length) / 18.0)
            burst = highpass(burst, 900.0, 2)
            crackle[pos:pos + length] += burst * float(RNG.uniform(0.002, 0.009))
        texture[ch] = hiss + crackle
    mixed += texture

    # Sanfter Master: Rumpeln raus, Mitten etwas freistellen, Höhen zähmen,
    # kontrolliert begrenzen. Der Hochpass-Anteil ist ein breiter, weicher
    # Präsenz-Regler, kein harter EQ.
    for ch in range(2):
        mixed[ch] = highpass(mixed[ch], 28.0, 2)
        mixed[ch] = lowpass(mixed[ch], 15500.0, 2)
        presence = highpass(mixed[ch], 1300.0, 1)
        mud = bandpass(mixed[ch], 150.0, 430.0, 1)
        mixed[ch] += presence * 0.27 - mud * 0.07
    mixed *= 1.08
    knee = 0.72
    magnitude = np.abs(mixed)
    over = magnitude > knee
    limited = mixed.copy()
    limited[over] = np.sign(mixed[over]) * (
        knee + (1.0 - knee) * np.tanh((magnitude[over] - knee) / (1.0 - knee))
    )
    peak = float(np.max(np.abs(limited)))
    if peak > 0:
        limited *= 0.86 / peak
    # Minimaler DC-Anteil raus.
    limited -= np.mean(limited, axis=1, keepdims=True)
    return limited, tracks


# ---------------------------------------------------------------------------
# MIDI (ohne externe Bibliothek)
# ---------------------------------------------------------------------------

def vlq(value: int) -> bytes:
    value = max(0, int(value))
    buffer = [value & 0x7F]
    value >>= 7
    while value:
        buffer.append((value & 0x7F) | 0x80)
        value >>= 7
    return bytes(reversed(buffer))


def midi_track(events: list[tuple[int, bytes]]) -> bytes:
    events = sorted(events, key=lambda item: (item[0], item[1][0] & 0xF0 != 0x90))
    data = bytearray()
    last_tick = 0
    for tick, message in events:
        data += vlq(tick - last_tick)
        data += message
        last_tick = tick
    data += vlq(1) + b"\xff\x2f\x00"
    return b"MTrk" + struct.pack(">I", len(data)) + bytes(data)


def write_midi(tracks: dict[str, list[dict]], path: Path) -> None:
    ppq = 480

    def tick(seconds: float) -> int:
        return int(round(seconds / BEAT * ppq))

    title = b"Fill Study Loop"
    conductor = [
        (0, b"\xff\x03" + vlq(len(title)) + title),
        (0, b"\xff\x51\x03" + int(60_000_000 / BPM).to_bytes(3, "big")),
        (0, b"\xff\x58\x04\x04\x02\x18\x08"),
    ]
    chunks = [midi_track(conductor)]

    def note_track(name: bytes, events: list[dict], channel: int,
                   program: int, pan: int) -> bytes:
        data = [
            (0, b"\xff\x03" + vlq(len(name)) + name),
            (0, bytes([0xC0 | channel, program])),
            (0, bytes([0xB0 | channel, 10, pan])),
        ]
        for event in events:
            start = tick(event["start"])
            end = tick(event["start"] + event["duration"])
            velocity = int(event["velocity"])
            data.append((start, bytes([0x90 | channel, event["note"], velocity])))
            data.append((end, bytes([0x80 | channel, event["note"], 0])))
        if channel == 9:
            # GM-Schlagzeug liegt auf Kanal 10; Programmpunkte sind dort unüblich.
            data = [item for item in data if not (item[1][0] & 0xF0) == 0xC0]
        return midi_track(data)

    chunks.append(note_track(b"Rhodes", tracks["ep"], 0, 4, 52))
    chunks.append(note_track(b"Bass", tracks["bass"], 1, 33, 64))
    chunks.append(note_track(b"Marimba", tracks["melody"], 2, 12, 74))
    chunks.append(note_track(b"Pad", tracks["pad"], 3, 89, 54))
    chunks.append(note_track(b"Drums", tracks["drums"], 9, 0, 64))
    chunks.append(note_track(b"Glass", tracks["sparkle"], 4, 9, 82))

    header = b"MThd" + struct.pack(">IHHH", 6, 1, len(chunks), ppq)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(header + b"".join(chunks))


def find_ffmpeg() -> str:
    explicit = os.environ.get("FFMPEG", "")
    if explicit and Path(explicit).is_file():
        return explicit
    on_path = shutil.which("ffmpeg")
    if on_path:
        return on_path
    try:
        import imageio_ffmpeg  # type: ignore
        return imageio_ffmpeg.get_ffmpeg_exe()
    except Exception:
        return ""


def encode_ogg(audio: np.ndarray, path: Path) -> None:
    """Schreibt PCM-WAV und kodiert mit ffmpeg/libvorbis.

    libsndfile stürzt in manchen Umgebungen beim direkten OGG-Schreiben ab;
    der WAV-Umweg ist robust und bleibt verlustfrei bis zur Kodierung.
    """
    import soundfile as sf

    ffmpeg = find_ffmpeg()
    if not ffmpeg:
        raise RuntimeError(
            "ffmpeg fehlt. Installiere ffmpeg oder setze FFMPEG=/pfad/zu/ffmpeg. "
            "Alternativ: pip install imageio-ffmpeg"
        )
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="fill-music-") as temp_dir:
        wav_path = Path(temp_dir) / "fill_study_loop.wav"
        sf.write(wav_path, audio.T.astype(np.float32), SR, subtype="PCM_16")
        subprocess.run(
            [
                ffmpeg, "-hide_banner", "-loglevel", "error", "-y",
                "-i", str(wav_path),
                "-c:a", "libvorbis", "-q:a", "5",
                "-metadata", "title=Fill's Lernzeit",
                "-metadata", "artist=Antonino Filippello",
                "-metadata", "album=Fill",
                "-metadata", "license=CC BY-NC-SA 4.0",
                "-metadata", "copyright=(c) 2026-2027 Antonino Filippello, CC BY-NC-SA 4.0",
                "-metadata",
                "comment=Original synthetic production; no third-party samples.",
                str(path),
            ],
            check=True,
        )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ogg", type=Path, default=OGG_PATH)
    parser.add_argument("--midi", type=Path, default=MIDI_PATH)
    parser.add_argument("--no-midi", action="store_true")
    args = parser.parse_args()

    audio, tracks = render()
    encode_ogg(audio, args.ogg)
    if not args.no_midi:
        write_midi(tracks, args.midi)

    peak = float(np.max(np.abs(audio)))
    rms = float(np.sqrt(np.mean(audio ** 2)))
    print(f"Audio: {args.ogg} ({audio.shape[1] / SR:.2f}s, "
          f"peak {20 * np.log10(peak + 1e-12):.1f} dBFS, "
          f"RMS {20 * np.log10(rms + 1e-12):.1f} dBFS)")
    if not args.no_midi:
        print(f"MIDI:  {args.midi}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
