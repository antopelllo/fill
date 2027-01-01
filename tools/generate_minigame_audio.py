#!/usr/bin/env python3
"""Erzeugt Musik und Soundeffekte für die drei Mini-Games mit Ardour.

Ablauf:
  1. Die Klangbausteine (Instrumente, Percussion, Effekte) werden wie beim
     Lern-Loop vollständig synthetisch mit NumPy/SciPy gerendert. Keine
     fremden Samples.
  2. Für jeden Song werden getrennte Stem-WAVs erzeugt und in ein echtes
     Ardour-9-Projekt (Flatpak) importiert. Fader, Master-Gain, Summierung
     und Export laufen über Ardour (`ardour9-export`).
  3. Die exportierten WAVs werden mit ffmpeg/libvorbis als OGG kodiert.
     Die fertigen Ardour-Projekte bleiben unter ~/FillAudioArdour zum
     Weiterbearbeiten liegen.

Ausgabe:
  assets/audio/music/minigame_flight_loop.ogg
  assets/audio/music/minigame_jump_loop.ogg
  assets/audio/music/minigame_catcher_loop.ogg
  assets/audio/minigames/mg_*.ogg

Die bearbeitbaren Ardour-Projekte (Stems, Fader, Master-Gain) liegen unter
~/FillAudioArdour (per FILL_ARDOUR_DIR änderbar).

Aufruf:
  PYTHONPATH=/tmp/opencode/pylibs python3 tools/generate_minigame_audio.py
  ... --only sfx            # nur Soundeffekte
  ... --only music          # nur Musik-Loops
  ... --only flight|jump|catcher
"""
from __future__ import annotations

import argparse
import base64
import copy
import math
import os
import re
import shutil
import subprocess
import xml.etree.ElementTree as ET
import zlib
from pathlib import Path

import numpy as np
import soundfile as sf
from scipy import signal

ROOT = Path(__file__).resolve().parents[1]
MUSIC_DIR = ROOT / "assets" / "audio" / "music"
SFX_DIR = ROOT / "assets" / "audio" / "minigames"
ARD_DIR = Path(os.environ.get("FILL_ARDOUR_DIR", Path.home() / "FillAudioArdour"))
WORK_DIR = Path(os.environ.get("FILL_AUDIO_WORK", Path.home() / ".cache" / "fill-minigame-audio"))

SR = 44100
TICKS_PER_SECOND = 282240000
RNG = np.random.default_rng(20261217)

# Komprimierte Ardour-9-Track-/Playlist-Vorlage (eine Stereo-Audiospur inkl.
# TriggerBox, Disk-Reader/-Writer, Fader, Meter), erzeugt aus einem echten
# Ardour-9.11-Projekt. Wird pro Stem geklont und mit frischen IDs versehen.
_ARD_TEMPLATE_B85 = (
    "c-rk-ZExE~68@fFAqco{Va$CYms=?5^?JR7f#e+2`5vsLl|+~#Rg$vfqCftgSuQC`qHHI26MvA=Cg#4(%+AZRGvs9Q^OsdNy0K-I7WvyTdlQa-emD8_Zt{DvsqJ<`g`pge(%IXw5XpFyo0WY#u5DF+uIlk<X6I&;)j@r?#<1DU(qcTS>N1_yL0W+9cx0w^dSl(MGn*IX%4EU1ENY8!Vi1l;D_h$#SQlwtza4*|hmS>7|HsU1iA`yB4O;E=zwvl}@v*diy4l<CZ?;-<4Xz|gu+Gd~mR8s%LlPxR7x~KObue8P=@dJD+0@0#)aew2iWvs}=L8(Tdo^-D6ELc<!H}%y`MekvCD^_l^YLh&nMFk;!0A(Irq{18XztQNFVi9`uu4R+P*P~E$D^~3=C4IwmqnJDtIT?ZR#@+~9E*<hr(&_l?CamH$v&kkJ09JbY-63uDx1v%+SNSa7ds2C?t;x4+P7x4H#{qD^WMaRvIJ?>$)g`7kKdG;+Rh%yqcU^rnJBi$<bXCU-lKbdvG0zKRwBu1%GSTm^Y!M4r?!;H&P7@8Qaf{NKBxHzvhDcyA@Q?EQsR%NG&wuJc<`jr4vC9R{iLHJ@b5dTC%>iCm^N?bM@7A)!1!P)1mTYI`r0`o?vE9QKesUa9$|JA{s9=+Y#y!fYYRRdEWLgYRI&N%4<^lDUvA2>*yOWIo6p8>{UaiPmbDQUJto5LrM6z0sw1cFi6yr%NORyj&J*s?ZNad}dpg<<(vg9y?PEa9`nW~cL=KIu2?S_CRo`XSA@;PiblMt60u-&Fv=%qrAuHf37GBKfyY_jQcMqpj_#^oDF^qp_0s1Z!e`nqZ#K7j{fnEarBP8f)Unk$0|4zt#Z|18aPwS#=*vs&lU4L?R2nCamCU^Gk$v6Z=CJ)S?DO_{ehK20lXbVJdqTSOTp>&(hwsevKI*+1aGkfFC(o%}QmD0S#_!UyU_5u#Sl~UF@Zo(g=F$ByH`{$u0q9bndKFzHuzuHG1CBlL7)ejJ2$B*<65a7UZ*bfk*=X2tD*$)E7**;>Rm@1~Ws*2J>wruN3V7aTSe(LhuUe&m%P~cHrkx%bjXkZ{X7;F+nDi&|cw5H0iAv#nz?8_lqIjCNICMi&Bx%%`dSIJwhpUQNxu;sssFW=0uZb)1aiJ7U*Zb9yAR@ScqJkx5&hy0+IYdl&w`?GC5%fpZ<rU*&q0JY*am?HD7TX_RNnAv<$FP(gQBkZs6FN{vjy55v<u}x{3gx*hNc46wKsJ*dSF-_~cz|QAL>-*G<%kt?p!j-v7Gc0nme{4)%r+@BIG@E?7Y#sa}x0lPJ-lr78%jvK`9q?dp$Cq`nrU@#b>*<nQx>3r;e%>j04Q>3qHdyo->+*%I+(N(cbMuPf*D|fv6n``O#n<u+_fn#^t97vt{wJ&a2&=G@RbHS~_{l0S&?@3&l^19gd9un2v`Tcc$_unge6q?5w2C@e<po+LIa%ceT1B6%@)E1aQ*r+y&2p;lU!+-1<^78^%c;J9k!Cp+_%G5d4^{Y+v;8kGle6y2(6MhtiE6(UeS~}^6!gtsiq;*0qhF>H-E#Y7wSLMcsnz(YAF&+~-(zvCz2<$fpc5@u)W!J>A1;SK+LI*HX1En-+q3vzuzR0gZ#%8nPB+EF_KlxI;|6=5s&I;$_I$^>N`CvYE^;_{YO=pk;Uvkf!Xy1`3fEz)@TPy*2|i-qta?Y~zE8~TpmqAIITg1s5p{{WJ@iz#Cdg*e|JsrFazRhDtQwD?M{1EK`}X@UO`hBGa%r<{bal5jRpr6Yv0uAcx;nBnzqYfWE`pN!!yi`oWoB-iHMgrSrzW#ld6Uj?DP3D!1^K)vr<Tx?nB3nm*>8Cgdg}{A&60j`nlB!tyWdBqp4^Oi*c<mX4W5%T*MUzDlaIcC-M4uiI?>)|{&W%4)QKK+{rc+#?6r2!Jmhh}c)-+%^EZ)r6Vbbzr72<8Ti_=axgMl>S^R06#{6lqx=M2!6zhtfyF>qO7u03DC(O3<wOE@!d{pAnzxJbK_af*GwAeFsPq#~WXfRK+Mja_G&$4lD`vuXJo2<Eg@A7G|GG$97v-3JA=0UYa;^0Q0hUMPSGM&x*nbt*>IyCD`X0mifs>`bszF0M%<!eLyjpNazJBBBm%Md^Rq+usYORrgJa>M}$WkGNIcCaJl2{f5RbFO7NZ$jHOp}=*6ZHqwd`@;wjI{`~)+eSk<rB`bkw5Sqp+rZ~$MjgM0V}-{KzaZ!#QagVzc4ZN<u#)dwpok7|??BI+S+mT!DpPyDIZw-~4(yEVkr(w6$D_vn4Wgg2HNm6qk<lYA#Fgv64)zx9j<#zlJ<DxY(Kq5Ay8Y(W@)Z|gt4V(l&Y$TL?27;)><yXmoe4+mmGdfr`<5OiXMU<L^4YG;{p<Abh!g5iKmVFbpDf#6`;r~&W&L$i-q_g_5Bnx;ei)0BIMhnQvg(zI5mck_O(<2AFwGQ#OmVIxe`T2F&76+HC=O-JcoMOY#qldc1q{tG$pw>%<T8mA*8)0~GHIp~%_GL8)`D{ubMeYVDt1#`L|~_}E9Cei1~U~lg7AbXxLX{BA%2S^@Jd7@hu|uVl~(wR39y9pI&Q=e3Q~bk%rK%MDWngRMh?j${0Bxc{h~yKImpw@MR0&P5)w`zSS&T>glr^<yuL&PZdgbAq-sQoWC+D20u@}$b)+QbNE9~*wo$CPjI<D;#sQ$!MwFN(EYhG!JGG!)Nz_OZM-paHV9I02NQYxOX(WlUMd^^^|3oL6bizZgWyOUOP$QR;hYF{_9P?^c5hT-*W}ur$N0SS$X9aE%Ocx47n&1K_=h7=WVG{PyaS~x8WTt(Q*K{Hok02ka0+n#Zh+phAoy2j-p<^wQB+)P)1(??~MiPNDk}Kg@q!zBdrZpakwU%0uLP1l6UelT<0!HVF(g`GqrT0BIC&@+$)+z`f7~Dt*uWB4yYOXcTfdj^5bs@d3wSpa31XiF5-Qw&b^122WFpD*gog`d`v`;ZF3$)LflrWuwXETz8wz)YSNrjVRDcLrpKnV4>A<I6DOwQ?Fja2rD@S^`tc=0YWtO?O6_dtPBr`rR)$E|7)&4pi&Svk@1G3Q_*m&cq64EQl;WaLvvoEQ;w)cIK?;$uMrypqR)4O-*Jg4BWXvEaTJ6uhE`z=V5E4}cJ4K89U@_V@_m@z`s604TZgnjQdHo_I|U0J8|gqkt}$*Yv<efHXxOyFY~RnjW}zMC3I+a9fG^_$4Qlhu?v_5#_HudZ)t7{OD!eg30hT{<R2m1W;T8bFrzv5@L!?-6n0}--|Kcl3FJT92CVpiz3|f(KcD}=!0+xF^_6>o2#_w!^i^_uJUcJGJrm9uHw-rj$^nfODLAwT*af0qI4qSl5JBJ4?ghE7(k(<+@>l+*wdye4tp439Kb-wE(zni7pUYQihv`MU8>Sx52{@pkb8Z!smdVs_zToyk3<L}f)bJRa+L;q!i0he@#6Ni$%@Aw_%DSS59404GK4)XE)8K%o2+>3VKRpIODW=Bvf{7@k(S^Th&a_xRvPeuKS<JnV!d2t2z=UH1rbX>h)YBmmc+eWr2!uqF~$@iC{n###et86o)N540T6n*${zTrq?fCB@ZkyYL*Y7Ny<DXM9~>Khk(=~$l?HrpsX=A2WN|N5*~1=!<Stcdum?T_07|6jXDSYQA{}w;1`@(mpBr5cP^6#0JPBUd52%pZyk<ymZDMn%?l!L(FjAY>9GbRGYX%&mO=|}Hs7q@G{I5%E2K=^5YX<ziOKS$=q)TfCs~`{2hhf=eH3QMyWi>-6a4&jzH4mXqo7D`URhQKapj?;M44`9|*9?_GZC*2g#$8@BfZ|<VGl2eGUNcw*wYTBnWz*#~hgVdW)(l*1U0O3(1+^FA;WgT&H3PSAm(>hh+TUCu4dcn=ta&}!zRqo5;<`7wm+rmQ?wiwpynl0RZs;Z7wRLc_|L&~)*P-sMF1-ZHO}(MliM#I}{Y$Xs4Q!b%2z`1VeY^L|pWgi+orJkR"
)

NOTE_OFFSETS = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


# ---------------------------------------------------------------------------
# Allgemeine Helfer
# ---------------------------------------------------------------------------

def midi_hz(note) -> float:
    if isinstance(note, str):
        note = note_to_midi(note)
    return 440.0 * (2.0 ** ((float(note) - 69.0) / 12.0))


def note_to_midi(value) -> int:
    if isinstance(value, (int, np.integer)):
        return int(value)
    text = str(value).strip()
    offset = 0
    rest = text[1:]
    if rest.startswith("#"):
        offset = 1
        rest = rest[1:]
    elif rest.startswith("b"):
        offset = -1
        rest = rest[1:]
    return 12 * (int(rest) + 1) + NOTE_OFFSETS[text[0].upper()] + offset


def pan_gains(pan: float) -> tuple[float, float]:
    pan = float(np.clip(pan, -1.0, 1.0))
    angle = (pan + 1.0) * math.pi / 4.0
    return math.cos(angle), math.sin(angle)


def place(buffer: np.ndarray, mono: np.ndarray, start_seconds: float,
          pan: float, gain: float) -> None:
    if mono.size == 0 or gain == 0.0:
        return
    start = int(round(start_seconds * SR))
    if start >= buffer.shape[1]:
        return
    if start < 0:
        mono = mono[-start:]
        start = 0
    length = min(mono.size, buffer.shape[1] - start)
    if length <= 0:
        return
    left, right = pan_gains(pan)
    buffer[0, start:start + length] += mono[:length] * gain * left
    buffer[1, start:start + length] += mono[:length] * gain * right


def place_stereo(buffer: np.ndarray, stereo: np.ndarray, start_seconds: float,
                 gain: float) -> None:
    if stereo.size == 0 or gain == 0.0:
        return
    start = int(round(start_seconds * SR))
    if start >= buffer.shape[1]:
        return
    if start < 0:
        stereo = stereo[:, -start:]
        start = 0
    length = min(stereo.shape[1], buffer.shape[1] - start)
    if length <= 0:
        return
    buffer[:, start:start + length] += stereo[:, :length] * gain


def lowpass(x: np.ndarray, cutoff: float, order: int = 2) -> np.ndarray:
    sos = signal.butter(order, min(cutoff, SR * 0.49) / (SR / 2.0), btype="low", output="sos")
    return signal.sosfilt(sos, x)


def highpass(x: np.ndarray, cutoff: float, order: int = 2) -> np.ndarray:
    sos = signal.butter(order, min(cutoff, SR * 0.49) / (SR / 2.0), btype="high", output="sos")
    return signal.sosfilt(sos, x)


def bandpass(x: np.ndarray, low: float, high: float, order: int = 2) -> np.ndarray:
    sos = signal.butter(order, [low / (SR / 2.0), high / (SR / 2.0)], btype="band", output="sos")
    return signal.sosfilt(sos, x)


def fade_edges(x: np.ndarray, attack: float = 0.002, release: float = 0.01) -> np.ndarray:
    n = x.shape[-1]
    a = min(n // 2, max(1, int(attack * SR)))
    r = min(n // 2, max(1, int(release * SR)))
    env = np.ones(n)
    env[:a] = np.linspace(0.0, 1.0, a)
    env[-r:] *= np.linspace(1.0, 0.0, r)
    return x * env


def normalize_peak(stereo: np.ndarray, peak: float = 0.72) -> np.ndarray:
    top = float(np.max(np.abs(stereo)))
    if top > 1e-9:
        stereo = stereo * (peak / top)
    return stereo


# ---------------------------------------------------------------------------
# Instrumente (mono, bis auf Pad)
# ---------------------------------------------------------------------------

def marimba(note, dur, vel):
    f = midi_hz(note)
    ring = min(2.0, max(0.75, dur + 0.55))
    n = int(ring * SR)
    t = np.arange(n) / SR
    env = np.clip(t / 0.002, 0.0, 1.0)
    sig = (np.sin(2 * np.pi * f * t) * np.exp(-t * 3.4)
           + 0.28 * np.sin(2 * np.pi * f * 3.94 * t + 0.3) * np.exp(-t * 6.2)
           + 0.06 * np.sin(2 * np.pi * f * 9.2 * t + 0.9) * np.exp(-t * 10.0))
    mallet = bandpass(RNG.standard_normal(n), 1500.0, 6500.0) * np.exp(-t * 90.0) * 0.09
    sig = lowpass((sig * 0.78 + mallet) * env, 8500.0, 2)
    sig *= np.clip((ring - t) / 0.2, 0.0, 1.0)
    return sig * (vel ** 1.2)


def kalimba(note, dur, vel):
    f = midi_hz(note)
    ring = min(2.2, max(0.8, dur + 0.8))
    n = int(ring * SR)
    t = np.arange(n) / SR
    env = np.clip(t / 0.0025, 0.0, 1.0)
    sig = (np.sin(2 * np.pi * f * t) * np.exp(-t * 3.0)
           + 0.34 * np.sin(2 * np.pi * 2.0 * f * t + 0.2) * np.exp(-t * 5.2)
           + 0.12 * np.sin(2 * np.pi * 5.4 * f * t) * np.exp(-t * 9.0))
    click = bandpass(RNG.standard_normal(n), 1200.0, 5200.0) * np.exp(-t * 110.0) * 0.12
    sig = lowpass((sig + click) * env, 7200.0, 2)
    sig *= np.clip((ring - t) / 0.22, 0.0, 1.0)
    return sig * (vel ** 1.15)


def glock(note, dur, vel):
    f = midi_hz(note)
    length = min(2.4, max(0.7, dur + 1.1))
    n = int(length * SR)
    t = np.arange(n) / SR
    sig = (np.sin(2 * np.pi * f * t) * np.exp(-t * 3.4)
           + 0.42 * np.sin(2 * np.pi * f * 2.76 * t) * np.exp(-t * 5.5)
           + 0.2 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-t * 8.0)
           + 0.07 * np.sin(2 * np.pi * f * 8.93 * t) * np.exp(-t * 11.0))
    sig *= np.clip(t / 0.0015, 0.0, 1.0)
    sig = lowpass(sig, 10000.0, 2)
    return sig * 0.7 * vel


def rhodes(note, dur, vel):
    f = midi_hz(note)
    ring = min(3.4, max(0.9, dur + 1.35))
    n = int(ring * SR)
    t = np.arange(n) / SR
    index = 1.15 * np.exp(-t * 3.6) + 0.14
    carrier = np.sin(2 * np.pi * f * t + index * np.sin(2 * np.pi * 2.0 * f * t))
    tine = 0.24 * np.sin(2 * np.pi * 7.0 * f * t + 0.3) * np.exp(-t * 15.0)
    env = (1.0 - np.exp(-t / 0.004)) * np.exp(-t * 2.0)
    env *= np.clip((ring - t) / 0.45, 0.0, 1.0)
    trem = 1.0 + 0.03 * np.sin(2 * np.pi * 4.2 * t + float(RNG.uniform(0, 6.28)))
    sig = lowpass((carrier * 0.76 + tine) * env * trem, 5600.0, 2)
    return sig * (vel ** 1.2)


def flute(note, dur, vel):
    f = midi_hz(note)
    length = dur + 0.14
    n = int(length * SR)
    t = np.arange(n) / SR
    vib = 1.0 + 0.0055 * np.sin(2 * np.pi * 5.1 * t + 0.4) * np.clip(t / 0.15, 0.0, 1.0)
    phase = 2 * np.pi * np.cumsum(f * vib) / SR
    sig = np.sin(phase) + 0.2 * np.sin(2 * phase) + 0.06 * np.sin(3 * phase)
    breath = bandpass(RNG.standard_normal(n), 1400.0, 5200.0) * (0.05 + 0.05 * np.exp(-t * 18.0))
    env = np.clip(t / 0.035, 0.0, 1.0) * np.clip((length - t) / 0.11, 0.0, 1.0)
    sig = lowpass((sig + breath) * env, 6200.0, 2)
    return sig * 0.6 * vel


def pad_chord(notes, dur, vel):
    length = dur + 1.25
    n = int(length * SR)
    t = np.arange(n) / SR
    env = (np.clip(t / 0.65, 0.0, 1.0) * np.clip((length - t) / 1.15, 0.0, 1.0)) ** 1.3
    out = np.zeros((2, n))
    for note in notes:
        f = midi_hz(note)
        for ch, detune in ((0, -0.0035), (1, 0.0035)):
            for k in range(1, 7):
                if f * k >= SR * 0.42:
                    break
                out[ch] += (1.0 / (k * 1.25)) * np.sin(
                    2 * np.pi * f * (1.0 + detune) * k * t + float(RNG.uniform(0, 6.28))
                )
    for ch in range(2):
        out[ch] = lowpass(out[ch], 1050.0, 2) * env
    return out * 0.07 * vel


def tuba(note, dur, vel):
    f = midi_hz(note)
    length = dur + 0.14
    n = int(length * SR)
    t = np.arange(n) / SR
    phase = 2 * np.pi * f * t
    sig = np.sin(phase) + 0.42 * np.sin(2 * phase + 0.2) + 0.18 * np.sin(3 * phase) + 0.06 * np.sin(4 * phase)
    env = np.clip(t / 0.018, 0.0, 1.0) * np.exp(-t * 1.6) * np.clip((length - t) / 0.1, 0.0, 1.0)
    sig = lowpass(sig * env, 620.0, 2)
    return sig * 0.72 * (vel ** 1.15)


def electric_bass(note, dur, vel, bite=0.35):
    f = midi_hz(note)
    length = dur + 0.11
    n = int(length * SR)
    t = np.arange(n) / SR
    freq = f * (1.0 + 0.010 * np.exp(-t / 0.03))
    phase = 2 * np.pi * np.cumsum(freq) / SR
    env = np.clip(t / 0.006, 0.0, 1.0) * np.clip((length - t) / 0.09, 0.0, 1.0)
    env *= 0.55 + 0.45 * np.exp(-t * 5.0)
    sig = (np.sin(phase) + 0.32 * np.sin(2 * phase + 0.2)
           + 0.12 * np.sin(3 * phase + 0.5) + bite * 0.06 * np.sin(5 * phase))
    sig = np.tanh(sig * 1.3) * env
    sig = lowpass(sig, 520.0 + 380.0 * bite, 2)
    sig = highpass(sig, 32.0, 2)
    return sig * 0.8 * (vel ** 1.15)


def pluck_string(note, dur, vel):
    """Additiv modellierter Ukulelen-/Zupfklang (gestimmt, kurz)."""
    f = midi_hz(note)
    length = min(1.0, max(0.22, dur + 0.16))
    n = int(length * SR)
    t = np.arange(n) / SR
    sig = np.zeros(n)
    for k in range(1, 10):
        if f * k >= SR * 0.42:
            break
        amp = (1.0 / (k ** 1.35)) * np.exp(-t * (4.0 + 1.35 * k)) * np.sin(
            2 * np.pi * f * k * (1.0 + 0.00045 * k * k) * t
        )
        sig += amp
    pick = bandpass(RNG.standard_normal(n), 1600.0, 5600.0) * np.exp(-t * 130.0) * 0.16
    env = np.clip(t / 0.0015, 0.0, 1.0) * np.clip((length - t) / 0.08, 0.0, 1.0)
    sig = lowpass((sig + pick) * env, 6800.0, 2)
    return sig * 0.72 * (vel ** 1.1)


def strum(notes, direction, dur, vel, delay=0.014) -> list[tuple[int, float, float]]:
    ordered = list(notes) if direction == "down" else list(reversed(notes))
    out = []
    for index, note in enumerate(ordered):
        v = vel * (1.0 - 0.05 * index if direction == "down" else 0.9 - 0.05 * index)
        out.append((int(note), index * delay, v))
    return out


def clav(note, dur, vel):
    f = midi_hz(note)
    length = min(0.4, max(0.11, dur + 0.06))
    n = int(length * SR)
    t = np.arange(n) / SR
    phase = 2 * np.pi * f * t
    sig = np.zeros(n)
    for k in range(1, 14):
        if f * k >= SR * 0.42:
            break
        if k % 2 == 1:
            sig += (1.0 / k) * np.sin(k * phase)
        else:
            sig += (0.35 / k) * np.sin(k * phase)
    env = np.clip(t / 0.0015, 0.0, 1.0) * np.exp(-t * 15.0) * np.clip((length - t) / 0.03, 0.0, 1.0)
    sig = lowpass(highpass(sig * env, 180.0, 2), 2600.0, 2)
    return sig * 0.55 * (vel ** 1.1)


def brass_stab(note, dur, vel):
    f = midi_hz(note)
    length = dur + 0.1
    n = int(length * SR)
    t = np.arange(n) / SR
    phase = 2 * np.pi * f * t
    sig = np.zeros(n)
    for k in range(1, 9):
        if f * k >= SR * 0.42:
            break
        sig += (1.0 / k) * np.sin(k * phase + 0.2 * k)
    env = np.clip(t / 0.02, 0.0, 1.0) * np.clip((length - t) / 0.09, 0.0, 1.0)
    env *= 0.65 + 0.35 * np.exp(-t * 7.0)
    sig = lowpass(sig * env, 1750.0, 2)
    return sig * 0.42 * vel


# --- Percussion -------------------------------------------------------------

def kick(vel):
    n = int(0.36 * SR)
    t = np.arange(n) / SR
    freq = 44.0 + 92.0 * np.exp(-t * 30.0)
    phase = 2 * np.pi * np.cumsum(freq) / SR
    body = np.sin(phase) * np.exp(-t * 11.0)
    click = bandpass(RNG.standard_normal(n), 900.0, 4200.0) * np.exp(-t * 120.0) * 0.1
    sig = np.tanh((body + click) * 1.45)
    return sig * 0.9 * vel


def snare(vel):
    n = int(0.3 * SR)
    t = np.arange(n) / SR
    noise = bandpass(RNG.standard_normal(n), 1100.0, 5600.0) * np.exp(-t * 24.0)
    body = np.sin(2 * np.pi * 185.0 * t) * np.exp(-t * 19.0)
    sig = highpass(noise * 0.72 + body * 0.42, 170.0, 2)
    return sig * 0.62 * vel


def clap(vel):
    n = int(0.32 * SR)
    out = np.zeros(n)
    for offset in (0.0, 0.009, 0.018, 0.028):
        idx = int(offset * SR)
        burst = bandpass(RNG.standard_normal(n - idx), 1200.0, 4400.0)
        out[idx:] += burst * np.exp(-np.arange(n - idx) / SR * (55.0 if offset < 0.02 else 26.0))
    return out * 0.07 * vel


def hat(vel, open_hat=False):
    length = 0.32 if open_hat else 0.09
    n = int(length * SR)
    t = np.arange(n) / SR
    noise = highpass(RNG.standard_normal(n), 6800.0, 3)
    env = np.clip(t / 0.0015, 0.0, 1.0) * np.exp(-t * (13.0 if open_hat else 68.0))
    return noise * env * 0.22 * vel


def shaker(vel):
    n = int(0.13 * SR)
    t = np.arange(n) / SR
    noise = bandpass(RNG.standard_normal(n), 3200.0, 9200.0)
    env = np.clip(t / 0.01, 0.0, 1.0) * np.exp(-t * 32.0)
    return noise * env * 0.2 * vel


def tambourine(vel):
    n = int(0.22 * SR)
    t = np.arange(n) / SR
    noise = highpass(RNG.standard_normal(n), 5200.0, 3) * np.exp(-t * 26.0)
    jingles = np.zeros(n)
    for offset, amp in ((0.0, 1.0), (0.02, 0.55), (0.045, 0.35)):
        idx = int(offset * SR)
        jingles[idx:] += np.sin(2 * np.pi * (5200 + 170 * offset * 100) * t[: n - idx]) * np.exp(
            -np.arange(n - idx) / SR * 55.0
        ) * amp
    return (noise * 0.75 + highpass(jingles, 3800.0, 2) * 0.25) * 0.17 * vel


def rim(vel):
    n = int(0.1 * SR)
    t = np.arange(n) / SR
    sig = (np.sin(2 * np.pi * 960.0 * t) * 0.65 + np.sin(2 * np.pi * 1680.0 * t) * 0.3)
    sig = bandpass(sig * np.exp(-t * 52.0), 500.0, 4200.0)
    return sig * 0.55 * vel


def woodblock(vel):
    n = int(0.11 * SR)
    t = np.arange(n) / SR
    sig = (np.sin(2 * np.pi * 1120.0 * t) * 0.7 + np.sin(2 * np.pi * 1710.0 * t) * 0.35)
    sig *= np.exp(-t * 55.0)
    return lowpass(sig, 5200.0, 2) * 0.55 * vel


def conga(vel):
    n = int(0.24 * SR)
    t = np.arange(n) / SR
    freq = 175.0 + 85.0 * np.exp(-t * 28.0)
    phase = 2 * np.pi * np.cumsum(freq) / SR
    sig = np.sin(phase) * np.exp(-t * 16.0)
    slap = bandpass(RNG.standard_normal(n), 700.0, 2800.0) * np.exp(-t * 70.0) * 0.25
    return (sig + slap) * 0.55 * vel


def cymbal_swell(vel):
    n = int(2.2 * SR)
    t = np.arange(n) / SR
    noise = highpass(RNG.standard_normal(n), 4500.0, 3)
    env = np.clip(t / 1.8, 0.0, 1.0) ** 2.2 * np.clip((2.2 - t) / 0.3, 0.0, 1.0)
    return noise * env * 0.12 * vel


# ---------------------------------------------------------------------------
# Mini-Game-Soundeffekte
# ---------------------------------------------------------------------------

def _sfx_buf(seconds: float) -> np.ndarray:
    return np.zeros((2, int(round(seconds * SR))))


def _tone(freq, dur, decay, shape="sine", vel=1.0, attack=0.003):
    n = int(dur * SR)
    t = np.arange(n) / SR
    phase = 2 * np.pi * np.cumsum(freq if isinstance(freq, np.ndarray) else np.full(n, freq)) / SR
    if shape == "square":
        sig = np.tanh(np.sin(phase) * 3.0) * 0.6 + 0.3 * np.sin(phase)
    elif shape == "tri":
        sig = (2.0 / np.pi) * np.arcsin(np.sin(phase))
    else:
        sig = np.sin(phase)
    env = np.clip(t / max(attack, 1e-4), 0.0, 1.0) * np.exp(-t * decay)
    return sig * env * vel


def _bell(freq, dur, decay=5.0, vel=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = float(freq)
    sig = (np.sin(2 * np.pi * f * t) * np.exp(-t * decay)
           + 0.38 * np.sin(2 * np.pi * f * 2.76 * t) * np.exp(-t * decay * 1.55)
           + 0.16 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-t * decay * 2.2))
    sig *= np.clip(t / 0.0015, 0.0, 1.0)
    return lowpass(sig, 9000.0, 2) * 0.65 * vel


def _freq_glide(start, end, dur, curve=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    k = (t / max(dur, 1e-6)) ** curve
    return start * ((end / start) ** k)


def sfx_countdown():
    buf = _sfx_buf(0.15)
    t = np.arange(int(0.14 * SR)) / SR
    sig = (0.8 * np.sin(2 * np.pi * 760 * t) * np.exp(-t * 40)
           + 0.35 * np.sin(2 * np.pi * 1140 * t) * np.exp(-t * 52))
    n = len(sig)
    click = bandpass(RNG.standard_normal(n), 1600, 5200) * np.exp(-t * 150) * 0.16
    place(buf, lowpass(sig + click, 6500) * 0.7, 0.0, 0.0, 1.0)
    return normalize_peak(buf, 0.68)


def sfx_go():
    buf = _sfx_buf(0.72)
    for index, (note, at, pan) in enumerate([("D5", 0.0, -0.18), ("F#5", 0.06, 0.14),
                                              ("A5", 0.12, -0.08), ("D6", 0.18, 0.18)]):
        place(buf, _bell(midi_hz(note), 0.55, 5.0, 0.85), at, pan, 1.0)
        place(buf, marimba(note_to_midi(note), 0.2, 0.75), at, pan * 0.5, 0.7)
    shimmer = highpass(RNG.standard_normal(int(0.5 * SR)), 5200, 2) * np.exp(-np.arange(int(0.5 * SR)) / SR * 7.0) * 0.05
    place(buf, shimmer, 0.16, 0.0, 1.0)
    return normalize_peak(buf, 0.72)


def sfx_flap():
    buf = _sfx_buf(0.2)
    n = int(0.075 * SR)
    t = np.arange(n) / SR
    whoosh = bandpass(RNG.standard_normal(n), 420, 2300) * np.clip(t / 0.012, 0, 1) * np.exp(-t * 34)
    place(buf, whoosh * 0.9, 0.0, -0.12, 1.0)
    place(buf, _tone(_freq_glide(310, 540, 0.09), 0.09, 16, "sine", 0.5), 0.01, 0.15, 1.0)
    return normalize_peak(buf, 0.55)


def sfx_pipe():
    buf = _sfx_buf(0.24)
    n = int(0.14 * SR)
    t = np.arange(n) / SR
    whoosh = bandpass(RNG.standard_normal(n), 500, 2700) * np.clip(t / 0.018, 0, 1) * np.exp(-t * 27)
    place(buf, whoosh * 0.8, 0.0, 0.0, 1.0)
    place(buf, marimba(note_to_midi("D6"), 0.2, 0.62), 0.015, 0.0, 0.55)
    return normalize_peak(buf, 0.56)


def sfx_lemon():
    buf = _sfx_buf(0.24)
    pop = _tone(_freq_glide(680, 300, 0.09, 0.7), 0.09, 18, "sine", 0.85)
    place(buf, pop, 0.0, 0.0, 1.0)
    bubble = _tone(_freq_glide(1050, 1520, 0.06, 1.4), 0.06, 22, "tri", 0.35)
    place(buf, bubble, 0.025, 0.2, 1.0)
    place(buf, marimba(note_to_midi("A5"), 0.2, 0.65), 0.055, -0.15, 0.55)
    return normalize_peak(buf, 0.68)


def sfx_jump():
    buf = _sfx_buf(0.27)
    n = int(0.24 * SR)
    t = np.arange(n) / SR
    base = _freq_glide(250, 560, 0.24, 0.55) * (1.0 + 0.035 * np.sin(2 * np.pi * 21 * t) * np.exp(-t * 6))
    phase = 2 * np.pi * np.cumsum(base) / SR
    sig = (np.sin(phase) + 0.3 * np.sin(2 * phase) + 0.12 * np.sin(3 * phase))
    sig *= np.clip(t / 0.006, 0, 1) * np.exp(-t * 9.5)
    place(buf, lowpass(sig, 3800) * 0.75, 0.0, 0.0, 1.0)
    return normalize_peak(buf, 0.66)


def sfx_spring():
    buf = _sfx_buf(0.56)
    n = int(0.52 * SR)
    t = np.arange(n) / SR
    base = _freq_glide(165, 480, 0.52, 0.38)
    wobble = 1.0 + (0.11 * np.exp(-t * 6.5) + 0.02) * np.sin(2 * np.pi * 15.5 * t)
    phase = 2 * np.pi * np.cumsum(base * wobble) / SR
    sig = (np.sin(phase) + 0.34 * np.sin(2 * phase + 0.2) + 0.14 * np.sin(3 * phase))
    sig += 0.12 * np.sin(2 * np.pi * 3.02 * np.cumsum(base) / SR) * np.exp(-t * 4.0)
    sig *= np.clip(t / 0.008, 0, 1) * np.exp(-t * 6.2)
    sig = lowpass(sig, 5200)
    place(buf, sig * 0.72, 0.0, 0.0, 1.0)
    twang = bandpass(RNG.standard_normal(int(0.12 * SR)), 1400, 4200) * np.exp(-np.arange(int(0.12 * SR)) / SR * 35) * 0.08
    place(buf, twang, 0.015, -0.15, 1.0)
    return normalize_peak(buf, 0.7)


def sfx_break():
    buf = _sfx_buf(0.38)
    place(buf, _tone(_freq_glide(190, 70, 0.12, 0.6), 0.12, 18, "sine", 0.8), 0.0, 0.0, 0.9)
    for at, pan, gain, low, high in ((0.0, -0.2, 1.0, 700, 4200), (0.065, 0.18, 0.85, 900, 5000),
                                     (0.15, -0.05, 0.7, 1200, 6000), (0.225, 0.12, 0.45, 1500, 6500)):
        n = int(0.09 * SR)
        t = np.arange(n) / SR
        burst = bandpass(RNG.standard_normal(n), low, high) * np.exp(-t * 45)
        place(buf, burst, at, pan, gain * 0.75)
    return normalize_peak(buf, 0.68)


def sfx_fall():
    buf = _sfx_buf(0.6)
    n = int(0.55 * SR)
    t = np.arange(n) / SR
    freq = _freq_glide(720, 190, 0.55, 0.8) * (1.0 + 0.02 * np.sin(2 * np.pi * 6.2 * t))
    phase = 2 * np.pi * np.cumsum(freq) / SR
    sig = np.sin(phase) + 0.16 * np.sin(2 * phase) + 0.05 * np.sin(3 * phase)
    env = np.clip(t / 0.025, 0, 1) * np.clip((0.55 - t) / 0.1, 0, 1)
    place(buf, lowpass(sig * env, 5200) * 0.7, 0.0, 0.0, 1.0)
    return normalize_peak(buf, 0.38)


def sfx_star():
    buf = _sfx_buf(0.38)
    for note, at, pan in (("D6", 0.0, -0.2), ("F#6", 0.045, 0.15), ("A6", 0.09, -0.05)):
        place(buf, _bell(midi_hz(note), 0.3, 11.0, 0.78), at, pan, 1.0)
    return normalize_peak(buf, 0.65)


def sfx_perfect():
    buf = _sfx_buf(0.45)
    place(buf, _bell(midi_hz("A5"), 0.28, 9.0, 0.8), 0.0, -0.12, 1.0)
    place(buf, _bell(midi_hz("D6"), 0.36, 7.5, 0.9), 0.075, 0.14, 1.0)
    place(buf, glock(note_to_midi("A6"), 0.2, 0.45), 0.15, 0.0, 0.6)
    return normalize_peak(buf, 0.67)


def sfx_milestone():
    buf = _sfx_buf(0.95)
    for index, (note, at, pan) in enumerate((("D5", 0.0, -0.15), ("F#5", 0.09, 0.12),
                                             ("A5", 0.18, -0.08), ("D6", 0.27, 0.16))):
        place(buf, marimba(note_to_midi(note), 0.22, 0.72), at, pan, 0.95)
        place(buf, _bell(midi_hz(note), 0.35, 7.0, 0.55), at, pan, 0.75)
    for note, pan in (("D5", -0.2), ("F#5", 0.1), ("A5", 0.22)):
        place(buf, marimba(note_to_midi(note), 0.35, 0.55), 0.4, pan, 0.8)
    return normalize_peak(buf, 0.7)


def sfx_catch_lemon():
    buf = _sfx_buf(0.18)
    place(buf, _tone(_freq_glide(470, 760, 0.13, 0.7), 0.13, 17, "sine", 0.85), 0.0, 0.0, 1.0)
    place(buf, _tone(_freq_glide(900, 1180, 0.06, 1.0), 0.06, 24, "tri", 0.25), 0.02, 0.15, 0.7)
    return normalize_peak(buf, 0.65)


def sfx_catch_star():
    buf = _sfx_buf(0.22)
    place(buf, _bell(midi_hz("E6"), 0.18, 14.0, 0.8), 0.0, -0.1, 1.0)
    place(buf, _bell(midi_hz("A6"), 0.2, 12.0, 0.55), 0.045, 0.15, 1.0)
    return normalize_peak(buf, 0.62)


def sfx_coin():
    buf = _sfx_buf(0.34)
    place(buf, _tone(987.77, 0.11, 7.0, "square", 0.65), 0.0, -0.08, 1.0)
    place(buf, _tone(1318.51, 0.22, 6.0, "square", 0.6), 0.065, 0.08, 1.0)
    place(buf, _bell(midi_hz("E6"), 0.22, 10.0, 0.35), 0.065, 0.0, 1.0)
    return normalize_peak(buf, 0.66)


def sfx_golden():
    buf = _sfx_buf(0.85)
    for index, (note, at, pan) in enumerate((("D5", 0.0, -0.18), ("F#5", 0.055, 0.12),
                                             ("A5", 0.11, -0.06), ("D6", 0.165, 0.16),
                                             ("F#6", 0.22, -0.1))):
        place(buf, _bell(midi_hz(note), 0.55, 6.0, 0.8), at, pan, 1.0)
        place(buf, glock(note_to_midi(note), 0.2, 0.45), at, pan * 0.6, 0.7)
    n = int(0.5 * SR)
    t = np.arange(n) / SR
    shimmer = highpass(RNG.standard_normal(n), 5400, 2) * np.sin(np.pi * t / 0.5) ** 2 * 0.05
    place(buf, shimmer, 0.2, 0.0, 1.0)
    return normalize_peak(buf, 0.7)


def sfx_time():
    buf = _sfx_buf(0.55)
    # Drei helle Glockentöne wie ein Uhrschlag, darunter zwei leise Tick-Laute.
    for note, at, pan in (("D6", 0.0, -0.14), ("F#6", 0.08, 0.14), ("A6", 0.16, -0.06)):
        place(buf, _bell(midi_hz(note), 0.42, 8.0, 0.72), at, pan, 1.0)
        place(buf, glock(note_to_midi(note), 0.22, 0.55), at, pan * 0.5, 0.65)
    for at, pan in ((0.0, -0.12), (0.22, 0.12)):
        n = int(0.028 * SR)
        t = np.arange(n) / SR
        tick = bandpass(RNG.standard_normal(n), 1700, 5200) * np.exp(-t * 130)
        place(buf, tick * 0.35, at, pan, 1.0)
    return normalize_peak(buf, 0.68)


def sfx_hit():
    buf = _sfx_buf(0.32)
    place(buf, _tone(_freq_glide(230, 85, 0.22, 0.65), 0.22, 15, "sine", 0.9), 0.0, 0.0, 1.0)
    n = int(0.12 * SR)
    t = np.arange(n) / SR
    smack = bandpass(RNG.standard_normal(n), 300, 1900) * np.exp(-t * 42)
    place(buf, smack * 0.55, 0.0, 0.05, 1.0)
    place(buf, _tone(160, 0.08, 26, "tri", 0.35), 0.0, -0.12, 1.0)
    return normalize_peak(buf, 0.68)


def sfx_error():
    buf = _sfx_buf(0.58)
    for note, at, pan in (("D5", 0.0, -0.08), ("Bb4", 0.13, 0.06), ("F4", 0.27, -0.04)):
        n = int(0.26 * SR)
        t = np.arange(n) / SR
        f = midi_hz(note)
        phase = 2 * np.pi * f * t
        sig = (np.sin(phase) + 0.25 * np.sin(2 * phase)) * np.clip(t / 0.015, 0, 1) * np.exp(-t * 5.5)
        place(buf, lowpass(sig, 2400) * 0.6, at, pan, 1.0)
    return normalize_peak(buf, 0.61)


def sfx_fever():
    buf = _sfx_buf(0.82)
    n = int(0.55 * SR)
    t = np.arange(n) / SR
    sweep = highpass(RNG.standard_normal(n), 3500, 2) * np.clip(t / 0.35, 0, 1) ** 2 * np.clip((0.55 - t) / 0.1, 0, 1) * 0.12
    place(buf, sweep, 0.0, 0.0, 1.0)
    for note, at, pan in (("D5", 0.1, -0.2), ("F#5", 0.17, 0.16), ("A5", 0.24, -0.08),
                          ("D6", 0.31, 0.2), ("F#6", 0.38, -0.12)):
        place(buf, _bell(midi_hz(note), 0.42, 7.5, 0.75), at, pan, 1.0)
        place(buf, marimba(note_to_midi(note), 0.2, 0.6), at, pan * 0.5, 0.7)
    return normalize_peak(buf, 0.7)


def sfx_fanfare():
    buf = _sfx_buf(1.55)
    melody = [("D5", 0.0, 0.16), ("F#5", 0.15, 0.16), ("A5", 0.30, 0.16),
              ("D6", 0.45, 0.55), ("A5", 0.45, 0.16), ("F#5", 0.45, 0.16)]
    for note, at, length in melody:
        place(buf, brass_stab(note_to_midi(note), length, 0.62), at, -0.08, 0.75)
        place(buf, marimba(note_to_midi(note), length, 0.7), at, 0.12, 0.8)
        place(buf, glock(note_to_midi(note) + 12, 0.3, 0.45), at, -0.16, 0.55)
    for note, pan in (("D4", -0.2), ("F#4", 0.0), ("A4", 0.2), ("D5", 0.05)):
        place(buf, marimba(note_to_midi(note), 0.6, 0.55), 0.45, pan, 0.7)
    place(buf, brass_stab(note_to_midi("D4"), 0.5, 0.4), 0.45, 0.0, 0.6)
    return normalize_peak(buf, 0.72)


SFX_DEFS = [
    ("mg_countdown", sfx_countdown, "Countdown-Tick (3, 2, 1)"),
    ("mg_go", sfx_go, "Start-Jingle (Los!)"),
    ("mg_flap", sfx_flap, "Fill Flight: Flügelschlag/Tipp"),
    ("mg_pipe", sfx_pipe, "Fill Flight: Röhre durchflogen"),
    ("mg_lemon", sfx_lemon, "Fill Flight: Bonuszitrone"),
    ("mg_jump", sfx_jump, "Lemon Jump: Abpraller"),
    ("mg_spring", sfx_spring, "Lemon Jump: Federplattform"),
    ("mg_break", sfx_break, "Lemon Jump: Zerbrechende Plattform"),
    ("mg_fall", sfx_fall, "Lemon Jump: Sturz"),
    ("mg_star", sfx_star, "Lemon Jump: Sammelstern"),
    ("mg_perfect", sfx_perfect, "Lemon Jump: Perfekt-Landung"),
    ("mg_milestone", sfx_milestone, "Lemon Jump: Meilenstein"),
    ("mg_catch_lemon", sfx_catch_lemon, "Fill Catcher: Zitrone gefangen"),
    ("mg_catch_star", sfx_catch_star, "Fill Catcher: Stern gefangen"),
    ("mg_coin", sfx_coin, "Fill Catcher: Münze gefangen"),
    ("mg_golden", sfx_golden, "Fill Catcher: Goldene Zitrone"),
    ("mg_hit", sfx_hit, "Fill Catcher/Flug: Treffer"),
    ("mg_error", sfx_error, "Fill Catcher: Letztes Leben verloren"),
    ("mg_fever", sfx_fever, "Fill Catcher: Fieber-Modus"),
    ("mg_fanfare", sfx_fanfare, "Fill Catcher: Zeit-um-Fanfare"),
    ("mg_time", sfx_time, "Fill Catcher: Zeituhr (+2 s; seltene Uhr +10 s)"),
]


# ---------------------------------------------------------------------------
# Musik-Stücke
# ---------------------------------------------------------------------------

def make_reverb_ir(seconds: float = 2.3) -> np.ndarray:
    n = int(seconds * SR)
    t = np.arange(n) / SR
    ir = np.zeros((2, n))
    for ch in range(2):
        noise = RNG.standard_normal(n)
        noise = highpass(lowpass(noise, 5200.0, 2), 180.0, 2)
        env = np.exp(-t * (2.6 / seconds) * 2.2) * np.clip(t / 0.016, 0.0, 1.0)
        sig = noise * env
        for delay, amount in ((0.019, 0.20), (0.031, 0.14), (0.047, 0.10)):
            idx = int(delay * SR) + (0 if ch == 0 else 37)
            if idx < n:
                sig[idx] += amount * 0.35
        sig /= np.sqrt(np.sum(sig ** 2) + 1e-12)
        ir[ch] = sig
    return ir


class Mix:
    def __init__(self, loop_seconds: float, tail_seconds: float = 4.2):
        self.loop_n = int(round(loop_seconds * SR))
        self.tail_n = int(round(tail_seconds * SR))
        self.n = self.loop_n + self.tail_n
        self.ir = make_reverb_ir()
        self.stems: dict[str, dict[str, np.ndarray]] = {}

    def layer(self, name: str) -> dict[str, np.ndarray]:
        if name not in self.stems:
            self.stems[name] = {
                "dry": np.zeros((2, self.n)),
                "send": np.zeros((2, self.n)),
            }
        return self.stems[name]

    def add(self, stem: str, mono: np.ndarray, at: float, gain: float,
            pan: float = 0.0, send: float = 0.0) -> None:
        layer = self.layer(stem)
        at = max(0.0, at)
        place(layer["dry"], mono, at, pan, gain)
        if send > 0.0:
            place(layer["send"], mono, at, pan, gain * send)

    def add_stereo(self, stem: str, stereo: np.ndarray, at: float,
                   gain: float, send: float = 0.0) -> None:
        layer = self.layer(stem)
        at = max(0.0, at)
        place_stereo(layer["dry"], stereo, at, gain)
        if send > 0.0:
            place_stereo(layer["send"], stereo, at, gain * send)

    def finalize(self) -> dict[str, np.ndarray]:
        out = {}
        tail = self.n - self.loop_n
        for name, layer in self.stems.items():
            wet = np.zeros_like(layer["dry"])
            for ch in range(2):
                wet[ch] = signal.fftconvolve(layer["send"][ch], self.ir[ch], mode="full")[: self.n]
            mixed = layer["dry"] + wet
            mixed[:, :tail] += mixed[:, self.loop_n:self.loop_n + tail]
            out[name] = mixed[:, :self.loop_n]
        return out


def _add_melody(mix: Mix, stem: str, events: list[tuple], fn, gain: float,
                pan_spread: float = 0.16, send: float = 0.25) -> None:
    for bar, beat, note, beats, vel in events:
        at = (bar * 4.0 + beat) * BEAT + float(RNG.uniform(-0.004, 0.004))
        midi = note_to_midi(note)
        mono = fn(midi, beats * BEAT, min(1.0, vel / 127.0))
        pan = float(np.clip(RNG.normal(0.0, pan_spread), -0.5, 0.5))
        mix.add(stem, mono, at, gain, pan, send)


def _add_drums(mix: Mix, events: list[tuple], gains: dict[str, float]) -> None:
    pans = {"kick": 0.0, "snare": 0.02, "clap": -0.05, "hat": -0.28, "ohat": -0.24,
            "shaker": 0.32, "tamb": 0.36, "rim": -0.18, "wood": 0.22, "conga": 0.16,
            "conga_lo": 0.22, "swell": 0.0}
    funcs = {
        "kick": kick, "snare": snare, "clap": clap, "hat": lambda v: hat(v, False),
        "ohat": lambda v: hat(v, True), "shaker": shaker, "tamb": tambourine,
        "rim": rim, "wood": woodblock, "conga": conga, "conga_lo": conga,
        "swell": cymbal_swell,
    }
    for bar, beat, kind, vel in events:
        at = (bar * 4.0 + beat) * BEAT + float(RNG.uniform(-0.003, 0.003))
        mono = funcs[kind](min(1.0, vel / 127.0))
        gain = gains.get(kind, 0.6)
        send = 0.22 if kind in ("snare", "clap", "tamb", "rim") else 0.05
        mix.add("Drums", mono, at, gain, pans.get(kind, 0.0), send)


def build_flight() -> tuple[dict[str, np.ndarray], float, dict]:
    global BEAT
    bpm, bars = 120.0, 16
    BEAT = 60.0 / bpm
    loop_seconds = bars * 4.0 * BEAT
    mix = Mix(loop_seconds)
    bar_sec = 4.0 * BEAT

    chords = {
        "D": ("D2", ["D3", "A3", "D4", "F#4"], ["D4", "F#4", "A4", "D5", "F#5", "A5"]),
        "Bm": ("B1", ["B2", "F#3", "B3", "D4"], ["B3", "D4", "F#4", "B4", "D5", "F#5"]),
        "G": ("G2", ["G2", "D3", "G3", "B3"], ["G3", "B3", "D4", "G4", "B4", "D5"]),
        "A": ("A2", ["A2", "E3", "A3", "C#4"], ["A3", "C#4", "E4", "A4", "C#5", "E5"]),
    }
    progression = ["D", "Bm", "G", "A", "D", "Bm", "G", "A",
                   "G", "A", "Bm", "A", "G", "A", "D", "A"]

    # Pad
    for bar, name in enumerate(progression):
        root, pad_notes, arp = chords[name]
        stereo = pad_chord([note_to_midi(n) for n in pad_notes], bar_sec * 0.98, 1.0)
        mix.add_stereo("Pad", stereo, bar * bar_sec, 0.9, send=0.45)

    # Bass
    for bar, name in enumerate(progression):
        root = note_to_midi(chords[name][0])
        pattern = [(0.0, root, 1.15, 100), (1.5, root, 0.45, 78),
                   (2.0, root + 7, 0.45, 72), (2.5, root, 0.85, 88),
                   (3.5, root + 12, 0.35, 68)]
        for beat, note, beats, vel in pattern:
            mb = note_to_midi(note) if isinstance(note, str) else note
            mix.add("Bass", electric_bass(mb, beats * BEAT, vel / 127.0, bite=0.25),
                    bar * bar_sec + beat * BEAT + float(RNG.uniform(-0.003, 0.003)),
                    0.9, 0.0, 0.04)

    # Kalimba-Arpeggio
    arp_pattern_a = [0, 2, 1, 3, 2, 4, 3, 2]
    arp_pattern_b = [0, 2, 4, 2, 3, 4, 2, 3]
    for bar, name in enumerate(progression):
        arp = [note_to_midi(n) for n in chords[name][2]]
        pattern = arp_pattern_a if bar < 8 else arp_pattern_b
        for step, idx in enumerate(pattern):
            beat = step * 0.5
            accent = 1.0 if step in (0, 4) else (0.86 if step % 2 == 0 else 0.72)
            vel = int(68 * accent)
            mix.add("Kalimba", kalimba(arp[idx], 0.35, vel / 127.0),
                    bar * bar_sec + beat * BEAT + float(RNG.uniform(-0.005, 0.005)),
                    0.8, ((idx % 3) - 1) * 0.14, 0.3)

    melody = [
        (0, 0, "A4", 1.5, 88), (0, 1.5, "F#4", 0.5, 80), (0, 2, "A4", 1.0, 86), (0, 3, "D5", 1.0, 92),
        (1, 0, "B4", 1.5, 90), (1, 1.5, "A4", 0.5, 80), (1, 2, "F#4", 1.0, 84), (1, 3, "D4", 1.0, 78),
        (2, 0, "G4", 1.0, 84), (2, 1, "B4", 1.0, 88), (2, 2, "D5", 1.5, 94), (2, 3.5, "B4", 0.5, 80),
        (3, 0, "A4", 1.5, 88), (3, 1.5, "G4", 0.5, 80), (3, 2, "E4", 1.0, 82), (3, 3, "A4", 1.0, 86),
        (4, 0, "D5", 1.0, 92), (4, 1, "F#5", 1.0, 98), (4, 2, "A5", 1.5, 102), (4, 3.5, "F#5", 0.5, 88),
        (5, 0, "E5", 1.0, 94), (5, 1, "D5", 1.0, 90), (5, 2, "B4", 1.5, 88), (5, 3.5, "D5", 0.5, 84),
        (6, 0, "B4", 1.0, 88), (6, 1, "D5", 1.0, 92), (6, 2, "G5", 1.0, 98), (6, 3, "D5", 1.0, 88),
        (7, 0, "C#5", 1.5, 90), (7, 1.5, "E5", 0.5, 86), (7, 2, "A4", 1.5, 86),
        (8, 0, "B4", 1.0, 88), (8, 1, "D5", 1.0, 92), (8, 2, "G5", 1.5, 100), (8, 3.5, "F#5", 0.5, 88),
        (9, 0, "E5", 1.5, 96), (9, 1.5, "D5", 0.5, 84), (9, 2, "C#5", 1.0, 88), (9, 3, "E5", 1.0, 92),
        (10, 0, "F#5", 1.0, 96), (10, 1, "D5", 1.0, 90), (10, 2, "B4", 1.5, 88), (10, 3.5, "D5", 0.5, 84),
        (11, 0, "C#5", 1.0, 88), (11, 1, "E5", 1.0, 92), (11, 2, "A4", 1.0, 86), (11, 3, "G4", 0.5, 76), (11, 3.5, "E4", 0.5, 76),
        (12, 0, "G4", 0.5, 80), (12, 0.5, "B4", 0.5, 84), (12, 1, "D5", 1.0, 90), (12, 2, "G5", 1.5, 98), (12, 3.5, "A5", 0.5, 92),
        (13, 0, "G5", 0.5, 94), (13, 0.5, "E5", 0.5, 88), (13, 1, "C#5", 1.0, 88), (13, 2, "E5", 1.0, 92), (13, 3, "A4", 1.0, 86),
        (14, 0, "F#5", 1.0, 94), (14, 1, "D5", 1.0, 88), (14, 2, "A4", 2.0, 84),
        (15, 0, "E5", 0.5, 90), (15, 0.5, "C#5", 0.5, 84), (15, 1, "A4", 1.0, 86),
        (15, 2, "C#5", 0.5, 84), (15, 2.5, "E5", 0.5, 88), (15, 3, "A5", 1.0, 94),
    ]
    _add_melody(mix, "Flute", melody, flute, 0.95, 0.1, 0.34)

    # Glockenspiel-Akzente
    glock_notes = [(1, 3.5, "F#6", 60), (3, 3.5, "E6", 58), (5, 3.5, "F#6", 56),
                   (7, 3.0, "A6", 58), (9, 3.5, "A6", 56), (11, 3.5, "A6", 54),
                   (13, 3.5, "E6", 56), (15, 3.5, "A6", 62), (0, 0.0, "A5", 50),
                   (8, 0.0, "D6", 52), (12, 0.0, "D6", 54)]
    for bar, beat, note, vel in glock_notes:
        at = (bar * 4.0 + beat) * BEAT
        mix.add("Glockenspiel", glock(note_to_midi(note), 0.4, vel / 127.0), at, 0.85,
                float(RNG.choice([-0.28, 0.28])), 0.4)

    # Drums
    drums = []
    for bar in range(bars):
        drums += [(bar, 0.0, "kick", 106), (bar, 2.5, "kick", 82)]
        if bar >= 4:
            drums += [(bar, 1.75, "kick", 54)]
        drums += [(bar, 1.0, "snare", 86), (bar, 3.0, "snare", 90)]
        drums += [(bar, 1.0, "clap", 48), (bar, 3.0, "clap", 50)]
        for step in range(8):
            beat = step * 0.5
            vel = 66 if step % 2 == 1 else 48
            if bar >= 12:
                vel += 6
            drums.append((bar, beat, "shaker", vel))
        if bar >= 4:
            for step in range(8):
                beat = step * 0.5
                drums.append((bar, beat, "hat", 54 if step % 2 == 1 else 40))
            drums.append((bar, 3.5, "ohat", 52))
        if bar % 4 == 3:
            drums += [(bar, 3.25, "snare", 56), (bar, 3.5, "snare", 70), (bar, 3.75, "snare", 84)]
        if bar in (7, 15):
            drums.append((bar, 2.5, "swell", 46))
    _add_drums(mix, drums, {"kick": 0.9, "snare": 0.75, "clap": 0.8, "shaker": 0.7,
                            "hat": 0.65, "ohat": 0.6, "swell": 0.8})

    return mix.finalize(), loop_seconds, {
        "title": "Fill Flight – Über dem Zitronengarten",
        "bpm": bpm,
        "bars": bars,
        "faders": {"Drums": 0.95, "Bass": 0.98, "Kalimba": 0.86, "Pad": 0.7,
                   "Flute": 0.95, "Glockenspiel": 0.7},
        "stem_rms_db": {"Drums": -17.5, "Bass": -18.0, "Kalimba": -20.5, "Pad": -25.5,
                        "Flute": -19.0, "Glockenspiel": -27.0},
    }


def build_jump() -> tuple[dict[str, np.ndarray], float, dict]:
    global BEAT
    bpm, bars = 126.0, 24
    BEAT = 60.0 / bpm
    loop_seconds = bars * 4.0 * BEAT
    mix = Mix(loop_seconds)
    bar_sec = 4.0 * BEAT

    chords = {
        "G": ("G2", ["G3", "B3", "D4", "G4"], ["G4", "B4", "D5", "G5"]),
        "Em": ("E2", ["E3", "G3", "B3", "E4"], ["E4", "G4", "B4", "E5"]),
        "C": ("C2", ["C3", "E3", "G3", "C4"], ["E4", "G4", "C5", "E5"]),
        "D": ("D2", ["D3", "F#3", "A3", "D4"], ["D4", "F#4", "A4", "D5"]),
    }
    progression = ["G", "Em", "C", "D", "G", "Em", "C", "D",
                   "C", "D", "G", "Em", "C", "D", "G", "D",
                   "G", "C", "G", "D", "Em", "C", "D", "D"]

    # Tuba (Oom-Pah)
    for bar, name in enumerate(progression):
        root = note_to_midi(chords[name][0])
        fifth = root + 7
        hits = [(0.0, root, 0.85, 102), (2.0, fifth, 0.8, 84)]
        if bar % 2 == 1:
            hits.append((3.5, root, 0.35, 70))
        for beat, note, beats, vel in hits:
            mix.add("Tuba", tuba(note, beats * BEAT, vel / 127.0),
                    bar * bar_sec + beat * BEAT + float(RNG.uniform(-0.003, 0.003)),
                    0.95, 0.0, 0.06)

    # Ukulele-Strums
    ukulele_voicings = {
        "G": ["G3", "B3", "D4", "G4"],
        "Em": ["E3", "G3", "B3", "E4"],
        "C": ["G3", "C4", "E4", "G4"],
        "D": ["A3", "D4", "F#4", "A4"],
    }
    for bar, name in enumerate(progression):
        notes = [note_to_midi(n) for n in ukulele_voicings[name]]
        hits = [(1.0, "down", 84), (1.5, "up", 58), (3.0, "down", 78), (3.5, "up", 62)]
        if bar >= 16:
            hits.append((2.5, "up", 46))
        for beat, direction, vel in hits:
            for note, delay, v in strum(notes, direction, 0.45, vel / 127.0):
                mono = pluck_string(note, 0.35, v)
                mix.add("Ukulele", mono, bar * bar_sec + beat * BEAT + delay
                        + float(RNG.uniform(-0.004, 0.004)), 0.85,
                        float((note % 5 - 2) * 0.07), 0.22)

    melody = [
        # A (Takte 0-7)
        (0, 0, "D5", 0.5, 92), (0, 0.5, "G5", 0.5, 96), (0, 1, "B4", 0.5, 84), (0, 1.5, "D5", 0.5, 88),
        (0, 2, "G5", 0.5, 96), (0, 2.5, "E5", 0.5, 86), (0, 3, "D5", 0.5, 88), (0, 3.5, "B4", 0.5, 82),
        (1, 0, "E5", 0.5, 90), (1, 0.5, "G5", 0.5, 94), (1, 1, "B4", 0.5, 84), (1, 1.5, "E5", 0.5, 88),
        (1, 2, "G5", 0.5, 94), (1, 2.5, "F#5", 0.5, 86), (1, 3, "E5", 1.0, 90),
        (2, 0, "E5", 0.5, 90), (2, 0.5, "G5", 0.5, 94), (2, 1, "C5", 0.5, 86), (2, 1.5, "E5", 0.5, 88),
        (2, 2, "G5", 0.5, 94), (2, 2.5, "A5", 0.5, 96), (2, 3, "G5", 0.5, 90), (2, 3.5, "E5", 0.5, 84),
        (3, 0, "F#5", 0.5, 92), (3, 0.5, "A5", 0.5, 96), (3, 1, "D5", 0.5, 86), (3, 1.5, "F#5", 0.5, 88),
        (3, 2, "A5", 0.5, 94), (3, 2.5, "F#5", 0.5, 86), (3, 3, "E5", 0.5, 86), (3, 3.5, "D5", 0.5, 82),
        (4, 0, "B4", 0.5, 88), (4, 0.5, "D5", 0.5, 90), (4, 1, "G5", 0.75, 96), (4, 1.75, "F#5", 0.25, 84),
        (4, 2, "E5", 0.5, 88), (4, 2.5, "D5", 0.5, 86), (4, 3, "B4", 1.0, 86),
        (5, 0, "E5", 0.5, 90), (5, 0.5, "F#5", 0.5, 92), (5, 1, "G5", 0.5, 94), (5, 1.5, "B5", 0.5, 98),
        (5, 2, "G5", 0.5, 92), (5, 2.5, "E5", 0.5, 86), (5, 3, "D5", 0.5, 86), (5, 3.5, "E5", 0.5, 88),
        (6, 0, "C5", 0.5, 88), (6, 0.5, "E5", 0.5, 90), (6, 1, "G5", 0.5, 94), (6, 1.5, "E5", 0.5, 86),
        (6, 2, "A5", 0.5, 96), (6, 2.5, "G5", 0.5, 92), (6, 3, "E5", 0.5, 88), (6, 3.5, "C5", 0.5, 84),
        (7, 0, "D5", 0.75, 92), (7, 0.75, "E5", 0.25, 84), (7, 1, "F#5", 0.5, 92), (7, 1.5, "A5", 0.5, 96),
        (7, 2, "D6", 0.5, 100), (7, 2.5, "A5", 0.5, 90), (7, 3, "F#5", 1.0, 90),
        # B (Takte 8-15)
        (8, 0, "G5", 0.5, 94), (8, 0.5, "E5", 0.5, 88), (8, 1, "C5", 0.5, 86), (8, 1.5, "E5", 0.5, 88),
        (8, 2, "G5", 0.75, 96), (8, 2.75, "E5", 0.25, 84), (8, 3, "G5", 1.0, 92),
        (9, 0, "A5", 0.5, 96), (9, 0.5, "F#5", 0.5, 88), (9, 1, "D5", 0.5, 86), (9, 1.5, "F#5", 0.5, 88),
        (9, 2, "A5", 0.75, 96), (9, 2.75, "F#5", 0.25, 84), (9, 3, "A5", 1.0, 94),
        (10, 0, "B5", 0.5, 98), (10, 0.5, "G5", 0.5, 90), (10, 1, "D5", 0.5, 86), (10, 1.5, "G5", 0.5, 90),
        (10, 2, "B5", 0.5, 98), (10, 2.5, "A5", 0.5, 92), (10, 3, "G5", 1.0, 92),
        (11, 0, "G5", 0.5, 94), (11, 0.5, "E5", 0.5, 88), (11, 1, "B4", 0.5, 84), (11, 1.5, "E5", 0.5, 88),
        (11, 2, "G5", 0.5, 94), (11, 2.5, "F#5", 0.5, 88), (11, 3, "E5", 0.5, 88), (11, 3.5, "D5", 0.5, 84),
        (12, 0, "E5", 0.5, 90), (12, 0.5, "G5", 0.5, 94), (12, 1, "C6", 0.75, 100), (12, 1.75, "B5", 0.25, 90),
        (12, 2, "A5", 0.5, 94), (12, 2.5, "G5", 0.5, 90), (12, 3, "E5", 1.0, 90),
        (13, 0, "F#5", 0.5, 92), (13, 0.5, "A5", 0.5, 96), (13, 1, "D6", 0.75, 100), (13, 1.75, "A5", 0.25, 88),
        (13, 2, "A5", 0.5, 94), (13, 2.5, "G5", 0.5, 90), (13, 3, "F#5", 0.5, 90), (13, 3.5, "E5", 0.5, 86),
        (14, 0, "D5", 0.5, 88), (14, 0.5, "G5", 0.5, 94), (14, 1, "B5", 1.0, 98), (14, 2, "G5", 0.5, 92),
        (14, 2.5, "E5", 0.5, 88), (14, 3, "D5", 1.0, 88),
        (15, 0, "A4", 0.5, 86), (15, 0.5, "D5", 0.5, 88), (15, 1, "F#5", 0.5, 92), (15, 1.5, "A5", 0.5, 96),
        (15, 2, "D6", 0.5, 100), (15, 2.5, "A5", 0.5, 92), (15, 3, "F#5", 0.5, 90), (15, 3.5, "E5", 0.5, 86),
        # C (Takte 16-23)
        (16, 0, "D5", 0.5, 90), (16, 0.5, "G5", 0.5, 94), (16, 1, "B5", 0.5, 98), (16, 1.5, "D6", 0.5, 100),
        (16, 2, "B5", 0.5, 94), (16, 2.5, "A5", 0.5, 90), (16, 3, "G5", 1.0, 92),
        (17, 0, "E5", 0.5, 90), (17, 0.5, "G5", 0.5, 94), (17, 1, "C6", 0.5, 100), (17, 1.5, "G5", 0.5, 90),
        (17, 2, "E5", 0.5, 88), (17, 2.5, "G5", 0.5, 92), (17, 3, "C6", 1.0, 96),
        (18, 0, "B5", 0.5, 96), (18, 0.5, "G5", 0.5, 90), (18, 1, "D5", 0.5, 86), (18, 1.5, "G5", 0.5, 90),
        (18, 2, "B5", 0.5, 96), (18, 2.5, "A5", 0.5, 90), (18, 3, "G5", 1.0, 90),
        (19, 0, "F#5", 0.5, 90), (19, 0.5, "A5", 0.5, 94), (19, 1, "D6", 0.5, 100), (19, 1.5, "A5", 0.5, 90),
        (19, 2, "F#5", 0.5, 88), (19, 2.5, "E5", 0.5, 86), (19, 3, "D5", 1.0, 88),
        (20, 0, "E5", 0.5, 90), (20, 0.5, "G5", 0.5, 94), (20, 1, "B5", 0.5, 96), (20, 1.5, "G5", 0.5, 90),
        (20, 2, "E5", 0.5, 88), (20, 2.5, "D5", 0.5, 86), (20, 3, "E5", 1.0, 90),
        (21, 0, "C5", 0.5, 88), (21, 0.5, "E5", 0.5, 90), (21, 1, "G5", 0.5, 94), (21, 1.5, "C6", 0.5, 98),
        (21, 2, "G5", 0.5, 92), (21, 2.5, "E5", 0.5, 88), (21, 3, "C5", 1.0, 88),
        (22, 0, "D5", 0.5, 88), (22, 0.5, "F#5", 0.5, 92), (22, 1, "A5", 0.5, 96), (22, 1.5, "D6", 0.5, 100),
        (22, 2, "A5", 0.5, 92), (22, 2.5, "F#5", 0.5, 88), (22, 3, "D5", 0.5, 86), (22, 3.5, "E5", 0.5, 88),
        (23, 0, "D5", 0.5, 88), (23, 0.5, "E5", 0.5, 90), (23, 1, "F#5", 0.5, 92), (23, 1.5, "A5", 0.5, 96),
        (23, 2, "A5", 0.5, 92), (23, 2.5, "G5", 0.5, 88), (23, 3, "F#5", 0.5, 86), (23, 3.5, "E5", 0.5, 84),
    ]
    _add_melody(mix, "Marimba", melody, marimba, 0.95, 0.16, 0.28)

    # Warmes Pad als Kleber
    for bar, name in enumerate(progression):
        pad_notes = [note_to_midi(n) for n in chords[name][1]]
        stereo = pad_chord(pad_notes, bar_sec * 0.96, 0.8)
        mix.add_stereo("Pad", stereo, bar * bar_sec, 0.75, send=0.35)

    # Glockenspiel-Tupfer
    for bar in range(bars):
        name = progression[bar]
        notes = chords[name][2]
        if bar % 2 == 0:
            beat, note, vel = 2.5, notes[-1], 56
        elif bar % 4 == 3:
            beat, note, vel = 3.0, notes[-2], 52
        else:
            continue
        midi = note_to_midi(note) + 12
        mix.add("Glockenspiel", glock(midi, 0.35, vel / 127.0),
                bar * bar_sec + beat * BEAT, 0.7, float(RNG.choice([-0.3, 0.3])), 0.4)

    drums = []
    for bar in range(bars):
        drums += [(bar, 0.0, "kick", 92), (bar, 2.0, "kick", 72)]
        drums += [(bar, 1.0, "snare", 74), (bar, 3.0, "snare", 78)]
        drums += [(bar, 1.0, "clap", 44), (bar, 3.0, "clap", 46)]
        drums += [(bar, 1.0, "tamb", 58), (bar, 3.0, "tamb", 62)]
        for step in range(8):
            beat = step * 0.5
            drums.append((bar, beat, "shaker", 60 if step % 2 == 1 else 42))
        drums += [(bar, 0.5, "wood", 58), (bar, 2.5, "wood", 54), (bar, 3.5, "wood", 46)]
        if bar % 4 == 3:
            drums += [(bar, 3.25, "snare", 52), (bar, 3.5, "snare", 66), (bar, 3.75, "snare", 78)]
        if bar in (7, 15, 23):
            drums.append((bar, 2.75, "swell", 38))
    _add_drums(mix, drums, {"kick": 0.85, "snare": 0.66, "clap": 0.72, "tamb": 0.72,
                            "shaker": 0.62, "wood": 0.62, "swell": 0.7})

    return mix.finalize(), loop_seconds, {
        "title": "Lemon Jump – Hüpf hüpf!",
        "bpm": bpm,
        "bars": bars,
        "faders": {"Drums": 0.92, "Tuba": 0.95, "Ukulele": 0.86, "Marimba": 0.95,
                   "Pad": 0.62, "Glockenspiel": 0.66},
        "stem_rms_db": {"Drums": -17.5, "Tuba": -18.0, "Ukulele": -20.0, "Marimba": -19.0,
                        "Pad": -26.0, "Glockenspiel": -27.0},
    }


def build_catcher() -> tuple[dict[str, np.ndarray], float, dict]:
    global BEAT
    bpm, bars = 112.0, 20
    BEAT = 60.0 / bpm
    loop_seconds = bars * 4.0 * BEAT
    mix = Mix(loop_seconds)
    bar_sec = 4.0 * BEAT

    chords = {
        "Fmaj7": ("F2", ["F3", "A3", "C4", "E4"]),
        "Dm7": ("D2", ["D3", "F3", "A3", "C4"]),
        "Gm7": ("G2", ["G3", "Bb3", "D4", "F4"]),
        "C7": ("C2", ["E3", "G3", "Bb3", "C4"]),
        "Bbmaj7": ("Bb1", ["Bb3", "D4", "F4", "A4"]),
        "Am7": ("A2", ["A3", "C4", "E4", "G4"]),
    }
    progression = ["Fmaj7", "Dm7", "Gm7", "C7", "Fmaj7", "Dm7", "Gm7", "C7",
                   "Bbmaj7", "Am7", "Gm7", "C7", "Bbmaj7", "Am7", "Gm7", "C7",
                   "Fmaj7", "Dm7", "Gm7", "C7"]

    def swung(beat: float) -> float:
        # Leichter Shuffle auf den Achteln (nur für Rhythmushölzer/Clav)
        frac = beat - math.floor(beat)
        if abs(frac - 0.5) < 1e-6:
            return beat + 0.045
        if abs(frac - 0.25) < 1e-6 or abs(frac - 0.75) < 1e-6:
            return beat - 0.012
        return beat

    # Rhodes-Akkorde
    for bar, name in enumerate(progression):
        notes = [note_to_midi(n) for n in chords[name][1]]
        hits = [(0.0, 1.35, 78), (1.5, 0.45, 62), (2.5, 0.85, 68)]
        if bar >= 16:
            hits.append((3.5, 0.4, 54))
        for beat, beats, vel in hits:
            for index, note in enumerate(notes):
                at = bar * bar_sec + beat * BEAT + index * 0.008
                pan = (-0.12 if index % 2 == 0 else 0.12)
                mix.add("Rhodes", rhodes(note, beats * BEAT, vel / 127.0), at, 0.9, pan, 0.3)

    # Bass
    for bar, name in enumerate(progression):
        root = note_to_midi(chords[name][0])
        fifth = root + 7
        pattern = [(0.0, root, 0.45, 104), (0.75, root, 0.22, 78), (1.5, root + 12, 0.25, 84),
                   (2.0, root, 0.4, 96), (2.75, fifth, 0.25, 82), (3.25, root, 0.25, 84),
                   (3.5, fifth, 0.35, 88)]
        if bar % 4 == 3:
            pattern[-1] = (3.5, root + 12, 0.35, 90)
        for beat, note, beats, vel in pattern:
            mix.add("Bass", electric_bass(note, beats * BEAT, vel / 127.0, bite=0.62),
                    bar * bar_sec + swung(beat) * BEAT + float(RNG.uniform(-0.003, 0.003)),
                    0.9, 0.0, 0.05)

    # Clavinet-16tel-Funk
    clav_patterns = [
        [0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0],
        [0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1],
    ]
    for bar, name in enumerate(progression):
        notes = [note_to_midi(n) for n in chords[name][1]]
        p1, p2 = notes[-1] + 12, notes[-2] + 12
        pattern = clav_patterns[bar % 2]
        for step, hit in enumerate(pattern):
            if not hit:
                continue
            beat = step * 0.25
            vel = 74 if step % 4 == 2 else 58
            for note, pan in ((p1, -0.22), (p2, -0.15)):
                mix.add("Clav", clav(note, 0.12, vel / 127.0),
                        bar * bar_sec + swung(beat) * BEAT + float(RNG.uniform(-0.002, 0.002)),
                        0.8, pan, 0.16)

    # Brass-Stabs
    for bar, name in enumerate(progression):
        if bar % 4 in (1, 3) or bar in (19,):
            notes = [note_to_midi(n) + 12 for n in chords[name][1][-2:]]
            for beat, beats, vel in ((1.5, 0.35, 64), (3.5, 0.3, 58)):
                for note in notes:
                    mix.add("Brass", brass_stab(note, beats * BEAT, vel / 127.0),
                            bar * bar_sec + beat * BEAT, 0.8, 0.18, 0.3)

    melody = [
        (0, 0, "A4", 1.0, 88), (0, 1, "C5", 1.0, 90), (0, 2, "D5", 1.0, 94), (0, 3, "C5", 0.5, 86), (0, 3.5, "A4", 0.5, 82),
        (1, 0, "F4", 1.5, 84), (1, 1.5, "A4", 0.5, 82), (1, 2, "C5", 1.0, 90), (1, 3, "A4", 1.0, 86),
        (2, 0, "Bb4", 1.0, 88), (2, 1, "D5", 1.0, 92), (2, 2, "F5", 1.5, 98), (2, 3.5, "D5", 0.5, 86),
        (3, 0, "C5", 1.5, 92), (3, 1.5, "Bb4", 0.5, 82), (3, 2, "G4", 1.0, 84), (3, 3, "E4", 1.0, 82),
        (4, 0, "A4", 0.5, 84), (4, 0.5, "C5", 0.5, 86), (4, 1, "F5", 1.0, 94), (4, 2, "E5", 1.0, 92), (4, 3, "C5", 1.0, 88),
        (5, 0, "D5", 1.0, 90), (5, 1, "F5", 1.0, 94), (5, 2, "E5", 0.5, 86), (5, 2.5, "D5", 0.5, 84), (5, 3, "A4", 1.0, 86),
        (6, 0, "Bb4", 0.5, 84), (6, 0.5, "D5", 0.5, 86), (6, 1, "G5", 1.0, 96), (6, 2, "F5", 0.5, 88), (6, 2.5, "D5", 0.5, 84), (6, 3, "Bb4", 1.0, 86),
        (7, 0, "C5", 1.0, 88), (7, 1, "E5", 1.0, 92), (7, 2, "G4", 1.0, 84), (7, 3, "C5", 0.5, 86), (7, 3.5, "E5", 0.5, 88),
        (8, 0, "D5", 1.0, 92), (8, 1, "F5", 1.0, 94), (8, 2, "A5", 1.5, 100), (8, 3.5, "F5", 0.5, 88),
        (9, 0, "E5", 1.0, 92), (9, 1, "G5", 1.0, 94), (9, 2, "E5", 1.0, 88), (9, 3, "C5", 1.0, 86),
        (10, 0, "D5", 1.0, 90), (10, 1, "F5", 1.0, 92), (10, 2, "G5", 1.5, 98), (10, 3.5, "D5", 0.5, 86),
        (11, 0, "E5", 1.5, 92), (11, 1.5, "D5", 0.5, 84), (11, 2, "C5", 1.0, 88), (11, 3, "G4", 1.0, 84),
        (12, 0, "Bb4", 0.5, 84), (12, 0.5, "D5", 0.5, 86), (12, 1, "F5", 1.0, 92), (12, 2, "D5", 0.5, 86), (12, 2.5, "F5", 0.5, 88), (12, 3, "A5", 1.0, 96),
        (13, 0, "G5", 1.0, 94), (13, 1, "E5", 1.0, 90), (13, 2, "C5", 0.5, 84), (13, 2.5, "E5", 0.5, 86), (13, 3, "A5", 1.0, 96),
        (14, 0, "G5", 0.5, 92), (14, 0.5, "F5", 0.5, 88), (14, 1, "D5", 1.0, 88), (14, 2, "Bb4", 1.0, 84), (14, 3, "D5", 1.0, 86),
        (15, 0, "C5", 1.0, 88), (15, 1, "E5", 0.5, 88), (15, 1.5, "G5", 0.5, 92), (15, 2, "E5", 1.0, 88), (15, 3, "C5", 1.0, 86),
        (16, 0, "F5", 1.5, 94), (16, 1.5, "E5", 0.5, 86), (16, 2, "C5", 1.0, 88), (16, 3, "A4", 1.0, 86),
        (17, 0, "D5", 1.0, 90), (17, 1, "F5", 0.5, 88), (17, 1.5, "A5", 0.5, 92), (17, 2, "F5", 1.0, 90), (17, 3, "D5", 1.0, 86),
        (18, 0, "Bb4", 0.5, 84), (18, 0.5, "D5", 0.5, 86), (18, 1, "G5", 1.0, 94), (18, 2, "F5", 0.5, 88), (18, 2.5, "D5", 0.5, 84), (18, 3, "Bb4", 1.0, 86),
        (19, 0, "C5", 1.0, 88), (19, 1, "E5", 1.0, 90), (19, 2, "G5", 0.5, 92), (19, 2.5, "E5", 0.5, 86), (19, 3, "C5", 0.5, 84), (19, 3.5, "E5", 0.5, 88),
    ]
    _add_melody(mix, "Flute", melody, flute, 0.95, 0.1, 0.3)

    # Glockenspiel-Akzente
    for bar, name in enumerate(progression):
        if bar % 2 == 0:
            notes = chords[name][1]
            midi = note_to_midi(notes[-1]) + 24
            mix.add("Glockenspiel", glock(midi, 0.3, 44 / 127.0),
                    bar * bar_sec + swung(2.75) * BEAT, 0.7, float(RNG.choice([-0.3, 0.3])), 0.35)
        elif bar % 4 == 3:
            midi = note_to_midi(chords[name][1][-2]) + 24
            mix.add("Glockenspiel", glock(midi, 0.3, 40 / 127.0),
                    bar * bar_sec + 3.25 * BEAT, 0.65, float(RNG.choice([-0.3, 0.3])), 0.35)

    drums = []
    for bar in range(bars):
        drums += [(bar, 0.0, "kick", 104), (bar, 1.5, "kick", 62), (bar, 2.5, "kick", 80)]
        if bar % 4 == 3:
            drums.append((bar, 3.5, "kick", 58))
        drums += [(bar, 1.0, "snare", 82), (bar, 3.0, "snare", 88)]
        drums += [(bar, 1.0, "clap", 46), (bar, 3.0, "clap", 50)]
        drums += [(bar, 2.25, "snare", 34), (bar, 3.75, "snare", 30)]
        drums += [(bar, 1.0, "tamb", 58), (bar, 3.0, "tamb", 64)]
        for step in range(16):
            beat = step * 0.25
            vel = 34 if step % 2 == 1 else 24
            if step % 4 == 2:
                vel += 8
            drums.append((bar, swung(beat), "shaker", vel))
        for step in range(8):
            beat = step * 0.5
            drums.append((bar, swung(beat), "hat", 54 if step % 2 == 1 else 38))
        if bar % 2 == 1:
            drums.append((bar, swung(3.5), "ohat", 46))
        drums += [(bar, 1.75, "conga", 68), (bar, 3.25, "conga_lo", 58)]
        if bar % 2 == 0:
            drums.append((bar, swung(0.75), "rim", 50))
        if bar % 4 == 3:
            drums += [(bar, 3.5, "snare", 50), (bar, 3.75, "snare", 64)]
        if bar in (7, 15, 19):
            drums.append((bar, 2.5, "swell", 42))
    _add_drums(mix, drums, {"kick": 0.88, "snare": 0.62, "clap": 0.7, "tamb": 0.7,
                            "shaker": 0.56, "hat": 0.58, "ohat": 0.55, "conga": 0.7,
                            "conga_lo": 0.68, "rim": 0.58, "swell": 0.72})

    return mix.finalize(), loop_seconds, {
        "title": "Fill Catcher – Limonadenstand-Groove",
        "bpm": bpm,
        "bars": bars,
        "faders": {"Drums": 0.95, "Bass": 1.0, "Rhodes": 0.86, "Clav": 0.78,
                   "Brass": 0.7, "Flute": 0.95, "Glockenspiel": 0.62},
        "stem_rms_db": {"Drums": -17.0, "Bass": -17.5, "Rhodes": -20.5, "Clav": -23.0,
                        "Brass": -24.0, "Flute": -18.5, "Glockenspiel": -27.0},
    }


SONG_DEFS = [
    ("flight", "MinigameFlight", "minigame_flight_loop.ogg", build_flight),
    ("jump", "MinigameJump", "minigame_jump_loop.ogg", build_jump),
    ("catcher", "MinigameCatcher", "minigame_catcher_loop.ogg", build_catcher),
]

BEAT = 0.5


# ---------------------------------------------------------------------------
# Ardour-Session-Bau und Export
# ---------------------------------------------------------------------------

def _load_template_elements():
    xml = zlib.decompress(base64.b85decode(_ARD_TEMPLATE_B85))
    root = ET.fromstring(xml)
    children = list(root)
    route = [c for c in children if c.tag == "Route"][0]
    playlist = [c for c in children if c.tag == "Playlist"][0]
    source = [c for c in children if c.tag == "Source"][0]
    return route, playlist, source


class ArdourSession:
    def __init__(self, session_dir: Path, name: str, samplerate: int = SR):
        self.dir = session_dir
        self.name = name
        self.session_file = session_dir / f"{name}.ardour"
        if session_dir.exists():
            shutil.rmtree(session_dir)
        self._run_flatpak(["ardour9-new_session", "-s", str(samplerate), str(session_dir), name])
        self.tree = ET.parse(self.session_file)
        self.root = self.tree.getroot()
        tpl_route, tpl_playlist, tpl_source = _load_template_elements()
        self.tpl_route = tpl_route
        self.tpl_playlist = tpl_playlist
        self.tpl_source = tpl_source
        self.master = [r for r in self.root.find("Routes") if r.get("name") == "Master"][0]
        self.next_id = int(self.root.get("id-counter", "115")) + 1
        self.audio_dir = session_dir / "interchange" / name / "audiofiles"
        self.audio_dir.mkdir(parents=True, exist_ok=True)
        self.order = 1
        self.end_seconds = 0.0

    @staticmethod
    def _run_flatpak(args: list[str], check: bool = True) -> subprocess.CompletedProcess:
        cmd = ["flatpak", "run", "--command=" + args[0], "org.ardour.Ardour"] + args[1:]
        res = subprocess.run(cmd, capture_output=True, text=True)
        if check and res.returncode != 0:
            raise RuntimeError("Ardour-Aufruf fehlgeschlagen: %s\n%s\n%s" % (cmd, res.stdout[-1200:], res.stderr[-1200:]))
        return res

    def new_id(self) -> str:
        value = self.next_id
        self.next_id += 1
        return str(value)

    def _remap_ids(self, el: ET.Element) -> None:
        for e in el.iter():
            if e.get("id") and e.get("id").isdigit():
                e.set("id", self.new_id())

    def add_stem(self, stem_name: str, left_wav: Path, right_wav: Path,
                 gain: float = 1.0, pan: float = 0.5, start: float = 0.0) -> None:
        info = sf.info(str(left_wav))
        duration = info.frames / info.samplerate
        self.end_seconds = max(self.end_seconds, start + duration)
        for suffix, src in (("%L", left_wav), ("%R", right_wav)):
            shutil.copyfile(src, self.audio_dir / f"{stem_name}{suffix}.wav")

        src_l = copy.deepcopy(self.tpl_source)
        src_r = copy.deepcopy(self.tpl_source)
        for source, suffix in ((src_l, "L"), (src_r, "R")):
            source.set("id", self.new_id())
            source.set("name", f"{stem_name}%{suffix}.wav")
            source.set("channel", "0")
        self.root.find("Sources").append(src_l)
        self.root.find("Sources").append(src_r)

        route = copy.deepcopy(self.tpl_route)
        playlist = copy.deepcopy(self.tpl_playlist)
        self._remap_ids(route)
        self._remap_ids(playlist)
        route.set("id", self.new_id())
        route.set("name", stem_name)
        playlist.set("id", self.new_id())
        playlist.set("name", stem_name)
        playlist.set("orig-track-id", route.get("id"))
        route.set("audio-playlist", playlist.get("id"))

        pi = route.find("PresentationInfo")
        pi.set("order", str(self.order))
        self.order += 1
        pi.set("color", "4289374975")
        for io in route.findall("IO"):
            io.set("name", stem_name)
            for idx, port in enumerate(io.findall("Port"), 1):
                port.set("name", f"{stem_name}/audio_{'in' if io.get('direction') == 'Input' else 'out'} {idx}")
                if io.get("direction") == "Output":
                    for child in list(port):
                        if child.tag == "Connection":
                            port.remove(child)
                    conn = ET.SubElement(port, "Connection")
                    conn.set("other", f"Master/audio_in {idx}")
        for proc in route.findall("Processor"):
            ptype = proc.get("type")
            if ptype == "diskwriter":
                proc.set("name", f"recorder:{stem_name}")
            elif ptype == "diskreader":
                proc.set("name", f"player:{stem_name}")
            elif ptype == "meter":
                proc.set("name", f"meter-{stem_name}")
            elif ptype == "main-outs":
                proc.set("name", stem_name)
                proc.set("output", stem_name)
            elif ptype == "amp":
                ctrl = proc.find("Controllable[@name='gaincontrol']")
                if ctrl is not None:
                    ctrl.set("value", f"{gain:.8f}")
        pan_ctrl = route.find(".//Controllable[@name='pan-azimuth']")
        if pan_ctrl is not None:
            pan_ctrl.set("value", f"{pan:.6f}")

        region = playlist.find("Region")
        region.set("name", stem_name)
        region.set("id", self.new_id())
        region.set("start", "a0")
        region.set("length", f"a{int(round(duration * TICKS_PER_SECOND))}@a0")
        region.set("ancestral-start", "a0")
        region.set("ancestral-length", "a0@a0")
        region.set("source-0", src_l.get("id"))
        region.set("source-1", src_r.get("id"))
        region.set("master-source-0", src_l.get("id"))
        region.set("master-source-1", src_r.get("id"))
        region.set("channels", "2")
        region.set("whole-file", "0")
        region.set("fade-in-active", "0")
        region.set("fade-out-active", "0")
        region.set("envelope-active", "0")
        for e in region.iter():
            if e is not region and e.get("id") and e.get("id").isdigit():
                e.set("id", self.new_id())
        self.root.find("Routes").append(route)
        self.root.find("Playlists").append(playlist)

    def set_master_gain(self, linear: float) -> None:
        for proc in self.master.findall("Processor"):
            if proc.get("type") == "amp":
                ctrl = proc.find("Controllable[@name='gaincontrol']")
                if ctrl is not None:
                    ctrl.set("value", f"{linear:.8f}")
        mv = self.master.find("Controllable[@name='mastervolume']")
        if mv is not None:
            mv.set("value", f"{linear:.8f}")

    def _write(self) -> None:
        locs = self.root.find("Locations")
        for child in list(locs):
            locs.remove(child)
        loc = ET.SubElement(locs, "Location")
        loc.set("id", self.new_id())
        loc.set("name", "Projekt")
        loc.set("start", "a0")
        loc.set("end", f"a{int(round(self.end_seconds * TICKS_PER_SECOND))}")
        loc.set("flags", "IsSessionRange")
        loc.set("locked", "0")
        loc.set("timestamp", "1797544401")
        loc.set("cue", "0")
        self.root.set("id-counter", str(self.next_id))
        ET.indent(self.tree, space="  ")
        self.tree.write(self.session_file, encoding="UTF-8", xml_declaration=True)
        bak = self.session_file.with_suffix(".ardour.bak")
        if bak.exists():
            bak.unlink()

    def finish(self) -> None:
        self._write()

    def save(self) -> None:
        self._write()

    def export(self, out_wav: Path, samplerate: int = SR) -> Path:
        if out_wav.exists():
            out_wav.unlink()
        args = ["ardour9-export", "-s", str(samplerate), "-b", "24", "-o", str(out_wav),
                str(self.dir), self.name]
        self._run_flatpak(args)
        if not out_wav.exists():
            raise RuntimeError(f"Ardour-Export fehlgeschlagen: {out_wav}")
        return out_wav


# ---------------------------------------------------------------------------
# Audio-Ausgabe
# ---------------------------------------------------------------------------

def find_ffmpeg() -> str:
    explicit = os.environ.get("FFMPEG", "")
    if explicit and Path(explicit).is_file():
        return explicit
    found = shutil.which("ffmpeg")
    if found:
        return found
    try:
        import imageio_ffmpeg  # type: ignore
        return imageio_ffmpeg.get_ffmpeg_exe()
    except Exception:
        return ""


def encode_ogg(wav_path: Path, ogg_path: Path, title: str, album: str = "Fill Mini-Games") -> None:
    ffmpeg = find_ffmpeg()
    if not ffmpeg:
        raise RuntimeError("ffmpeg fehlt (FFMPEG=... oder pip install imageio-ffmpeg).")
    ogg_path.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        ffmpeg, "-hide_banner", "-loglevel", "error", "-y", "-i", str(wav_path),
        "-c:a", "libvorbis", "-q:a", "5",
        "-metadata", f"title={title}",
        "-metadata", "artist=Antonino Filippello",
        "-metadata", f"album={album}",
        "-metadata", "license=CC BY-NC-SA 4.0",
        "-metadata", "copyright=(c) 2026-2027 Antonino Filippello, CC BY-NC-SA 4.0",
        "-metadata", "comment=Original synthetic production, mixed and exported with Ardour; no third-party samples.",
        str(ogg_path),
    ]
    subprocess.run(cmd, check=True)


def measure_loudness(path: Path) -> tuple[float, float]:
    ffmpeg = find_ffmpeg()
    res = subprocess.run(
        [ffmpeg, "-hide_banner", "-nostats", "-i", str(path), "-filter_complex", "ebur128=peak=true", "-f", "null", "-"],
        capture_output=True, text=True,
    )
    text = res.stderr
    summary = text[text.rfind("Summary:"):] if "Summary:" in text else text
    lufs = re.search(r"Integrated loudness:\s+I:\s+([-0-9.]+)\s+LUFS", summary)
    peak = re.search(r"True peak:\s+Peak:\s+([-0-9.]+)\s+dBFS", summary)
    if not lufs or not peak:
        raise RuntimeError("Loudness-Messung fehlgeschlagen:\n" + summary[-500:])
    return float(lufs.group(1)), float(peak.group(1))


def write_stereo_wav(path: Path, stereo: np.ndarray) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    sf.write(str(path), np.ascontiguousarray(stereo.T, dtype=np.float32), SR, format="WAV", subtype="FLOAT")


def build_sfx(only: list[str] | None = None) -> None:
    work_sfx = WORK_DIR / "sfx_stems"
    work_out = WORK_DIR / "sfx_export"
    work_sfx.mkdir(parents=True, exist_ok=True)
    work_out.mkdir(parents=True, exist_ok=True)
    SFX_DIR.mkdir(parents=True, exist_ok=True)
    for name, fn, description in SFX_DEFS:
        if only and name not in only:
            continue
        stereo = fn()
        left = work_sfx / f"{name}_L.wav"
        right = work_sfx / f"{name}_R.wav"
        write_stereo_wav(left, stereo)
        write_stereo_wav(right, stereo)
        session = ArdourSession(ARD_DIR / "SFX" / name, name)
        session.add_stem(name, left, right, gain=1.0)
        session.set_master_gain(1.0)
        session.finish()
        out_wav = session.export(work_out / f"{name}.wav")
        encode_ogg(out_wav, SFX_DIR / f"{name}.ogg", f"Fill Mini-Game SFX – {name}")
        print(f"SFX  {name}.ogg  ({stereo.shape[1] / SR:.2f}s)  {description}")


def build_song(key: str, session_name: str, ogg_name: str, builder, target_lufs: float = -16.0) -> None:
    stems, loop_seconds, meta = builder()
    work = WORK_DIR / key
    work.mkdir(parents=True, exist_ok=True)
    sfx_stem_dir = work / "stems"
    sfx_stem_dir.mkdir(parents=True, exist_ok=True)
    print(f"\nSong {key}: {loop_seconds:.3f}s, {meta['bpm']:.0f} BPM, {meta['bars']} Takte")
    session = ArdourSession(ARD_DIR / session_name, session_name)
    for stem_name, stereo in stems.items():
        peak = float(np.max(np.abs(stereo)))
        rms = float(np.sqrt(np.mean(stereo ** 2)))
        gain = float(meta["faders"].get(stem_name, 1.0))
        target_db = meta.get("stem_rms_db", {}).get(stem_name)
        if target_db is not None and rms > 1e-9:
            scale = (10 ** (target_db / 20.0)) / (rms * gain)
            stereo = stereo * scale
            peak *= scale
            rms *= scale
        print(f"  Stem {stem_name:<13} peak {20 * math.log10(peak + 1e-12):6.1f} dBFS  RMS {20 * math.log10(rms + 1e-12):6.1f} dBFS")
        left = sfx_stem_dir / f"{stem_name}_L.wav"
        right = sfx_stem_dir / f"{stem_name}_R.wav"
        write_stereo_wav(left, stereo)
        write_stereo_wav(right, stereo)
        session.add_stem(stem_name, left, right, gain=gain)
    # Erst mit viel Headroom exportieren (verhindert Clipping im Mess-WAV),
    # dann Master-Gain für Ziel-Lautheit und True-Peak <= -1 dBFS setzen.
    initial_master = 0.25
    session.set_master_gain(initial_master)
    session.finish()
    out_wav = session.export(work / f"{session_name}_premaster.wav")
    lufs, peak = measure_loudness(out_wav)
    print(f"  Mess-Export: {lufs:.2f} LUFS, True Peak {peak:.2f} dBFS")
    gain_db = target_lufs - lufs
    if peak + gain_db > -1.0:
        gain_db = -1.0 - peak
    master_linear = initial_master * (10 ** (gain_db / 20.0))
    session.set_master_gain(master_linear)
    session.save()
    final_wav = session.export(work / f"{session_name}_master.wav")
    final_lufs, final_peak = measure_loudness(final_wav)
    print(f"  Master:      {final_lufs:.2f} LUFS, True Peak {final_peak:.2f} dBFS (Master-Gain {20 * math.log10(master_linear):+.2f} dB)")
    encode_ogg(final_wav, MUSIC_DIR / ogg_name, meta["title"])
    print(f"  -> {MUSIC_DIR / ogg_name}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--only", default="all",
                        help="all | music | sfx | flight | jump | catcher | einzelne mg_*-Namen")
    args = parser.parse_args()
    choice = args.only.strip()
    if choice in ("all", "music"):
        for key, session_name, ogg_name, builder in SONG_DEFS:
            build_song(key, session_name, ogg_name, builder)
    if choice in ("flight", "jump", "catcher"):
        for key, session_name, ogg_name, builder in SONG_DEFS:
            if key == choice:
                build_song(key, session_name, ogg_name, builder)
    if choice in ("all", "sfx"):
        build_sfx()
    elif choice.startswith("mg_"):
        build_sfx([choice])
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
