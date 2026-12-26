"""Bildirishnoma ohanglarini sintez qiladi (original, uchinchi tomon yozuvi yo'q).
Ishga tushirish (repo ildizidan): python3 tools/sounds/make_tones.py"""
import math, shutil, struct, wave
from pathlib import Path

RATE = 22050
ROOT = Path(__file__).resolve().parents[2]
ANDROID = ROOT / "android/app/src/main/res/raw"
IOS = ROOT / "ios/Runner/Sounds"


def note(buf, start, freq, dur, partials, decay, amp=1.0):
    s0 = int(start * RATE)
    for i in range(int(dur * RATE)):
        t = i / RATE
        env = min(1.0, t / 0.006) * math.exp(-t * decay) * min(1.0, (dur - t) / 0.03)
        v = sum(a * math.sin(2 * math.pi * freq * m * t) for m, a in partials)
        buf[s0 + i] += amp * env * v


def render(total, notes):
    buf = [0.0] * int(total * RATE)
    for n in notes:
        note(buf, *n)
    peak = max(abs(x) for x in buf) or 1
    return [int(x / peak * 0.8 * 32767) for x in buf]


BELL = [(1, 1), (2.76, 0.45), (5.4, 0.2)]
SOFT = [(1, 1), (2, 0.25)]
WOOD = [(1, 1), (3.9, 0.3)]

TONES = {
    "tone_bell": (2.5, [(0, 660, 2.5, BELL, 2.2)]),
    "tone_chime": (2.4, [(0, 523.25, 1.6, SOFT, 3), (0.28, 659.25, 1.6, SOFT, 3),
                         (0.56, 783.99, 1.8, SOFT, 2.5)]),
    "tone_wood": (1.2, [(0, 440, 0.5, WOOD, 9), (0.22, 440, 0.5, WOOD, 9),
                        (0.5, 587.33, 0.6, WOOD, 8)]),
    "tone_harp": (3.0, [(i * 0.14, f, 2.0, SOFT, 2.8) for i, f in
                        enumerate([392, 493.88, 587.33, 783.99, 987.77])]),
    "tone_drop": (1.0, [(0, 1318.5, 0.35, SOFT, 14), (0.18, 880, 0.7, SOFT, 7)]),
    "tone_long_bell": (9.0, [(i * 2.2, 392, 2.4, BELL, 1.4) for i in range(3)]
                       + [(6.6, 523.25, 2.4, BELL, 1.3)]),
}

ANDROID.mkdir(parents=True, exist_ok=True)
IOS.mkdir(parents=True, exist_ok=True)
for name, (total, notes) in TONES.items():
    data = render(total, notes)
    path = ANDROID / f"{name}.wav"
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(struct.pack(f"<{len(data)}h", *data))
    shutil.copy(path, IOS / f"{name}.wav")
    print(name, total, path.stat().st_size)
