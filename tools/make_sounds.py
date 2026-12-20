"""Synthesize the LCARS-style sound set (original, stdlib only).

Recipe (see context/sources/repos-referencia.md, section 6), softened after a listening test: 1-2 kHz chirps
that glide in pitch, faint harmonics, ~12 ms attack, short exponential decay, 2-4 note sequences.

    python tools/make_sounds.py             # writes rainmeter/LCARS/@Resources/Sounds/*.wav
    python tools/make_sounds.py --selftest  # checks every sound, writes nothing
    python tools/make_sounds.py --preview preview/sounds-v3  # v3 next to v2, for listening
"""
import math
import os
import random
import shutil
import struct
import sys
import wave
from pathlib import Path

RATE = 44100
PEAK = 0.5
OUT = Path(__file__).resolve().parent.parent / "rainmeter" / "LCARS" / "@Resources" / "Sounds"


def tone(f0, ms, f1=None, gain=1.0, attack_ms=12, tau_s=0.07):
    """One chirp: pitch glides exponentially f0 -> f1; sine + faint 2nd/3rd harmonics (rounder than a beep)."""
    f1 = f1 or f0
    n = int(RATE * ms / 1000)
    attack = max(1, int(RATE * attack_ms / 1000))
    out, phase = [], 0.0
    for i in range(n):
        t = i / RATE
        freq = f0 * (f1 / f0) ** (i / n)
        phase += 2 * math.pi * freq / RATE
        env = min(1.0, i / attack) * math.exp(-t / tau_s)
        out.append(gain * env * (math.sin(phase) + 0.2 * math.sin(2 * phase) + 0.05 * math.sin(3 * phase)))
    return out


def seq(notes):
    """notes: (f0, f1, ms, pause_ms[, gain]) tuples played back to back."""
    out = []
    for f0, f1, ms, pause, *gain in notes:
        out += tone(f0, ms, f1, *gain)
        out += [0.0] * int(RATE * pause / 1000)
    return out


SOUNDS = {
    "click": lambda: tone(1600, 55, 1000),
    "hover": lambda: tone(2000, 22, 1700, attack_ms=4, tau_s=0.02),
    "confirm": lambda: seq([(1200, 1500, 45, 25), (1800, 2200, 75, 0)]),
    "deny": lambda: seq([(900, 700, 90, 30), (700, 500, 120, 0)]),
    "alert": lambda: seq([(500, 750, 180, 40)] * 2),
    "boot": lambda: seq([(1046, 1175, 70, 45), (1318, 1480, 70, 45), (1568, 1760, 70, 45), (2093, 2349, 170, 0)]),
    "notify": lambda: seq([(1318, 1568, 60, 25), (1975, 2349, 100, 0)]),
    "usb-in": lambda: seq([(880, 1320, 60, 20), (1320, 1760, 90, 0)]),
    "usb-out": lambda: seq([(1760, 1320, 60, 20), (1320, 880, 90, 0)]),
}


# v3 preview (context/sources/sonidos-star-trek.md, section 4): fixed pitch, LCARS "pair" timbre (a partial at
# 11/12), fifths on the C# pentatonic, notes that ring out instead of being cut (no click at the end).
def note(f, ms, f1=None, timbre="pair", attack_ms=5, tau_s=0.06):
    """One v3 note: pitch f (gliding to f1 within ms if given), then a free tail to about -60 dB."""
    f1 = f1 or f
    gate = int(RATE * ms / 1000)
    n = gate + int(RATE * 7 * tau_s)
    attack = max(1, int(RATE * attack_ms / 1000))
    out, phase = [], 0.0
    for i in range(n):
        phase += 2 * math.pi * f * (f1 / f) ** (min(i, gate) / gate) / RATE
        env = min(1.0, i / attack) * math.exp(-i / RATE / tau_s)
        body = math.sin(phase) + (0.55 * math.sin(phase * 11 / 12) if timbre == "pair" else 0.2 * math.sin(2 * phase))
        out.append(env * body)
    return out


def mix(*events):
    """events: (start_ms, samples); overlapping tails add up."""
    starts = [int(RATE * t / 1000) for t, _ in events]
    out = [0.0] * max(st + len(s) for st, (_, s) in zip(starts, events))
    for st, (_, s) in zip(starts, events):
        for i, v in enumerate(s):
            out[st + i] += v
    return out


def working(seconds=1.0, seed=1701):
    """'Processing' chatter: pairs of 14 ms blips 30 ms apart, one pair every 100 ms, pentatonic C#7-A#7."""
    rng = random.Random(seed)
    events = []
    for k in range(int(seconds * 10)):
        f = rng.choice([2217, 2489, 2960, 3322, 3729])
        blip = note(f, 14, timbre="key", attack_ms=3, tau_s=0.007)
        events += [(k * 100, blip), (k * 100 + 30, blip)]
    return mix(*events)


PREVIEW = {
    "click": lambda: note(1865, 60, timbre="key", attack_ms=4, tau_s=0.03),
    "hover": lambda: note(2217, 15, timbre="key", attack_ms=3, tau_s=0.012),
    "confirm": lambda: mix((0, note(1109, 60)), (125, note(1661, 90))),
    "deny": lambda: mix((0, note(830, 90, 622)), (125, note(622, 120, 466))),
    "alert": lambda: mix((0, note(622, 180, tau_s=0.12)), (220, note(622, 180, tau_s=0.12))),
    "boot": lambda: mix(*[(i * 62.5, note(f, 50)) for i, f in enumerate([1109, 1245, 1480, 1661])],
                        (250, note(2217, 170, tau_s=0.1))),
    "notify": lambda: mix((0, note(1661, 60)), (125, note(2489, 100))),
    "usb-in": lambda: mix((0, note(1480, 60)), (62.5, note(2217, 90))),
    "usb-out": lambda: mix((0, note(2217, 60)), (62.5, note(1480, 90))),
    "working": working,
}


LEVEL = {"hover": 0.35, "working": 0.3}  # relative to PEAK: hover repeats a lot, keep it faint


def normalize(samples, name):
    top = max(abs(s) for s in samples) or 1.0
    return [s * PEAK * LEVEL.get(name, 1.0) / top for s in samples]


def write(path, samples):
    # Write aside, then rename over: Windows keeps recently played scheme sounds memory-mapped, and
    # truncating a mapped file fails (Errno 22), while replacing it works.
    tmp = path.with_suffix(".tmp")
    with wave.open(str(tmp), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(s * 32767)) for s in samples))
    os.replace(tmp, path)


def selftest():
    for name, make in SOUNDS.items():
        s = normalize(make(), name)
        ms = len(s) * 1000 / RATE
        assert 20 <= ms <= 1500, (name, ms)
        assert all(math.isfinite(x) for x in s), name
        assert max(abs(x) for x in s) <= PEAK + 1e-9, name
    for name, make in PREVIEW.items():
        s = normalize(make(), name)
        ms = len(s) * 1000 / RATE
        assert 20 <= ms <= 1500, (name, ms)
        assert all(math.isfinite(x) for x in s), name
        assert max(abs(x) for x in s) <= PEAK + 1e-9, name
        assert abs(s[-1]) < 0.01 * PEAK, (name, "ends with a click")
    assert set(SOUNDS) <= set(PREVIEW), "every current sound needs a v3 version"
    print("selftest ok")


if __name__ == "__main__":
    if "--selftest" in sys.argv:
        selftest()
    elif "--preview" in sys.argv:
        dest = Path(sys.argv[sys.argv.index("--preview") + 1])
        dest.mkdir(parents=True, exist_ok=True)
        for name, make in PREVIEW.items():
            write(dest / f"{name}-v3.wav", normalize(make(), name))
            if (OUT / f"{name}.wav").exists():
                shutil.copy(OUT / f"{name}.wav", dest / f"{name}-v2.wav")
        print(f"wrote {len(PREVIEW)} v3 sounds (and the current v2 ones) to {dest}")
    else:
        OUT.mkdir(exist_ok=True)
        for name, make in SOUNDS.items():
            write(OUT / f"{name}.wav", normalize(make(), name))
        print(f"wrote {len(SOUNDS)} sounds to {OUT}")
