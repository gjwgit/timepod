#!/usr/bin/env python3
#
# Usage: python3 support/sound_chime.py assets/sounds/break_chime.wav
#
# Generate TimePod's break chime: two soft bell strikes, G5 then C6, ringing
# away over 2.5s, played once as a break comes due. The partials of a bell
# are not whole multiples of the note, which gives the bell its shimmer.
import math, struct, sys, wave

RATE = 22050
LENGTH = 2.5
STRIKES = [(0.0, 783.99), (0.35, 1046.5)]  # G5 then C6
PARTIALS = [(1.0, 1.0, 3.0), (2.76, 0.3, 5.0), (5.4, 0.1, 9.0)]

samples = [0.0] * int(RATE * LENGTH)
for at, freq in STRIKES:
    start = int(at * RATE)
    for i in range(len(samples) - start):
        t = i / RATE
        attack = min(1.0, t / 0.004)
        tone = sum(gain * math.exp(-t * decay)
                   * math.sin(2 * math.pi * ratio * freq * t)
                   for ratio, gain, decay in PARTIALS)
        samples[start + i] += 0.45 * attack * tone / 1.4

with wave.open(sys.argv[1], 'wb') as out:
    out.setnchannels(1)
    out.setsampwidth(2)
    out.setframerate(RATE)
    out.writeframes(b''.join(
        struct.pack('<h', int(max(-1, min(1, s)) * 32767)) for s in samples))
