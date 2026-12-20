"""Synthesize the LCARS-style sound set (original, stdlib only).

Set v3 (context/sources/sonidos-star-trek.md, section 4; chosen by listening on 2026-12-06): fixed-pitch notes
with the LCARS "pair" timbre, fifths on the C# pentatonic, tails that ring out, 2-5 note figures.

    python tools/make_sounds.py             # writes rainmeter/LCARS/@Resources/Sounds/*.wav
    python tools/make_sounds.py --selftest  # checks every sound, writes nothing
"""
import math
import os
import random
import struct
import sys
import wave
from pathlib import Path

RATE = 44100
PEAK = 0.5
OUT = Path(__file__).resolve().parent.parent / "rainmeter" / "LCARS" / "@Resources" / "Sounds"


# TNG traits (context/sources/sonidos-star-trek.md, section 4): fixed pitch, LCARS "pair" timbre (a partial at
# 11/12), fifths on the C# pentatonic, notes that ring out instead of being cut (no click at the end).
def note(f, ms, f1=None, timbre="pair", attack_ms=5, tau_s=0.06):
    """One note: pitch f (gliding to f1 within ms if given), then a free tail to about -60 dB."""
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


def working(seconds=0.8, seed=1701, gain=0.3):
    """'Processing' chatter: pairs of 14 ms blips 30 ms apart, one pair every 100 ms, pentatonic C#7-A#7."""
    rng = random.Random(seed)
    events = []
    for k in range(int(seconds * 10)):
        f = rng.choice([2217, 2489, 2960, 3322, 3729])
        blip = [gain * x for x in note(f, 14, timbre="key", attack_ms=3, tau_s=0.007)]
        events += [(k * 100, blip), (k * 100 + 30, blip)]
    return mix(*events)


SOUNDS = {
    "click": lambda: note(1865, 60, timbre="key", attack_ms=4, tau_s=0.03),
    "hover": lambda: note(2217, 15, timbre="key", attack_ms=3, tau_s=0.012),
    "confirm": lambda: mix((0, note(1109, 60)), (125, note(1661, 90))),
    "deny": lambda: mix((0, note(830, 90, 622)), (125, note(622, 120, 466))),
    "alert": lambda: mix((0, note(622, 180, tau_s=0.12)), (220, note(622, 180, tau_s=0.12))),
    # Rising chirp, then the computer "processing" while the frame fades in (the panels finish at ~880 ms).
    # One file on purpose: Rainmeter's Play cuts the previous sound, so a second Play would chop the tail.
    "boot": lambda: mix(*[(i * 62.5, note(f, 50)) for i, f in enumerate([1109, 1245, 1480, 1661])],
                        (250, note(2217, 170, tau_s=0.1)), (450, working())),
    "notify": lambda: mix((0, note(1661, 60)), (125, note(2489, 100))),
    "usb-in": lambda: mix((0, note(1480, 60)), (62.5, note(2217, 90))),
    "usb-out": lambda: mix((0, note(2217, 60)), (62.5, note(1480, 90))),
}


LEVEL = {"hover": 0.35}  # relative to PEAK: hover repeats a lot, keep it faint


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
        assert abs(s[-1]) < 0.01 * PEAK, (name, "ends with a click")
    print("selftest ok")


if __name__ == "__main__":
    if "--selftest" in sys.argv:
        selftest()
    else:
        OUT.mkdir(exist_ok=True)
        for name, make in SOUNDS.items():
            write(OUT / f"{name}.wav", normalize(make(), name))
        print(f"wrote {len(SOUNDS)} sounds to {OUT}")
