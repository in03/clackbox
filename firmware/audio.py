"""Tone buffers for I2S amps/DACs. Pure Python, runs on MicroPython and CPython."""
import math
from array import array

RATE = 22050


def tone_buf(freq, rate=RATE, volume=0.3, min_samples=220):
    """16-bit mono sine, a whole number of cycles long so it loops without clicks.

    The pitch is rounded to a whole number of samples per cycle (650 Hz becomes ~653 Hz).
    """
    period = max(2, int(rate / freq + 0.5))
    reps = max(1, -(-min_samples // period))
    amp = int(32767 * max(0.0, min(1.0, volume)))
    one = [int(amp * math.sin(2 * math.pi * i / period)) for i in range(period)]
    return bytes(array("h", one * reps))


def silence_buf(samples=220):
    return bytes(2 * samples)
