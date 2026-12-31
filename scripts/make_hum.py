#!/usr/bin/env python3
"""Makes the hum of the lamp: the buzz of the mains at 50 Hz, in one second that repeats without a click.

    python3 scripts/make_hum.py src/props/lamp/hum.wav
"""

import array
import math
import random
import sys
import wave

RATE = 44100
# Hertz and strength. All are whole numbers of hertz, so that the second ends where it starts.
TONES = [(50, 0.25), (100, 1.0), (200, 0.5), (300, 0.35), (400, 0.2), (600, 0.15), (1200, 0.06), (2400, 0.03)]
PEAK = 0.5


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit("Usage: make_hum.py <file.wav>")
    rng = random.Random(1)  # The same file every time
    tones = [(hertz, strength, rng.uniform(0.0, math.tau)) for hertz, strength in TONES]
    samples = [sum(s * math.sin(math.tau * h * i / RATE + p) for h, s, p in tones) for i in range(RATE)]
    loudest = max(abs(sample) for sample in samples)
    data = array.array("h", (round(sample / loudest * PEAK * 32767) for sample in samples))
    if sys.byteorder == "big":
        data.byteswap()
    with wave.open(sys.argv[1], "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(data.tobytes())


if __name__ == "__main__":
    main()
