#!/usr/bin/env python3
"""Generate Silent Lens's original synthesized UI cues. No samples or external audio."""
import math
import os
import random
import struct
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "audio")
os.makedirs(OUT, exist_ok=True)
SR = 44100


def write_wav(name, samples):
    path = os.path.join(OUT, name)
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", max(-32767, min(32767, int(s * 32767)))) for s in samples))


def env(i, n, attack=0.008, release=0.12):
    a = max(1, int(SR * attack))
    r = max(1, int(SR * release))
    return min(1.0, i / a) * min(1.0, (n - i) / r)


def tone(freq, dur, vol=0.35, attack=0.008, release=0.12, harmonic=0.15):
    n = int(SR * dur)
    out = []
    for i in range(n):
        t = i / SR
        v = math.sin(2 * math.pi * freq * t) + harmonic * math.sin(2 * math.pi * freq * 2 * t)
        out.append(v * vol * env(i, n, attack, release))
    return out


def mix(a, b, offset=0.0):
    off = int(SR * offset)
    n = max(len(a), off + len(b))
    out = [0.0] * n
    for i, v in enumerate(a):
        out[i] += v
    for i, v in enumerate(b):
        out[off + i] += v
    return out


def silence(dur):
    return [0.0] * int(SR * dur)


def shutter():
    rng = random.Random(1616)
    dur = 0.18
    n = int(SR * dur)
    out = []
    for i in range(n):
        t = i / SR
        click = math.exp(-55 * t) * rng.uniform(-1, 1) * 0.55
        body = math.exp(-26 * t) * math.sin(2 * math.pi * 150 * t) * 0.42
        out.append((click + body) * env(i, n, 0.001, 0.03))
    return out


def build():
    write_wav("shutter.wav", shutter())
    write_wav("focus.wav", tone(880, 0.07, 0.22, 0.003, 0.04, 0.1))
    write_wav("select.wav", tone(520, 0.06, 0.2, 0.003, 0.04, 0.1))
    write_wav("star.wav", mix(tone(660, 0.18, 0.24), tone(990, 0.24, 0.22), 0.09))
    write_wav("advance.wav", mix(tone(440, 0.16, 0.22), tone(660, 0.26, 0.2), 0.1))
    write_wav("complete.wav", mix(mix(tone(523.25, 0.24, 0.22), tone(659.25, 0.26, 0.22), 0.12), tone(783.99, 0.38, 0.24), 0.24))
    print("generated", len(os.listdir(OUT)), "audio files")


if __name__ == "__main__":
    build()