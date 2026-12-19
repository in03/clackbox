"""Tone buffers for I2S amps/DACs. Pure Python, runs on MicroPython and CPython."""
import math
from array import array

RATE = 22050


def _fit(freq, rate, min_samples, max_samples=1100):
    """-> (cycles, samples): a whole number of cycles in a buffer of `samples` that plays at (almost exactly) `freq`.

    Rounding to a whole number of samples per cycle is out by up to ~35 cents at 1.2 kHz (a third of a piano key),
    which is audible in a scale. A buffer a few cycles long can land within a cent or so of any pitch."""
    best, best_err = None, 9.0
    for n in range(max(2, min_samples), max_samples + 1):
        c = int(n * freq / rate + 0.5)
        if c < 1:
            continue
        err = abs(c * rate / (n * freq) - 1)
        if err < best_err:
            best, best_err = (c, n), err
            if err < 0.0006:                # under a cent: good enough
                break
    return best


def tone_buf(freq, rate=RATE, volume=0.3, min_samples=220):
    """16-bit mono sine, a whole number of cycles long so it loops without clicks, tuned to `freq` within a cent or so."""
    cycles, n = _fit(freq, rate, min_samples)
    amp = int(32767 * max(0.0, min(1.0, volume)))
    k = 2 * math.pi * cycles / n
    return bytes(array("h", [int(amp * math.sin(k * i)) for i in range(n)]))


def silence_buf(samples=220):
    return bytes(2 * samples)
