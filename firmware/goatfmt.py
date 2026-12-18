"""Goat sample files, shared by the Pico firmware, the PC simulator and tools/make_goat.py.

A goat sample is a few files of 16-bit mono 22050 Hz audio, each starting with a 16-byte header:

    goat.raw    the clip as it is                        (normal beep)
    goat1.raw   the same clip pitch-shifted (same length and timing) for the dash hint
    goat2.raw   ...for the backspace hint
    goat3.raw   ...for the delete-word hint

The header holds the loop section (the steady part of the bleat, in samples) and the speed the file plays
at against the clip (1000 = the clip's own timing, which is what the pitch versions use, so a switch from
one pitch to another carries on from the same moment; an older file made by resampling says e.g. 738).

A held key plays the clip up to the end of the loop section, repeats that section until the key lifts,
then fades out sharply. The tail after the loop is only heard in the whole-clip preview. A file with no header (an old goat.raw) still plays: once through, no loop.
"""
import struct

import config

MAGIC = b"GOAT"
HEADER = 16                     # bytes: magic, loop start, loop end (samples), ratio (permille), spare
_FMT = "<4sIIHH"


def pack(loop_start, loop_end, ratio_pm, pcm):
    """-> the bytes of a goat file. `pcm` is little-endian 16-bit mono."""
    return struct.pack(_FMT, MAGIC, loop_start, loop_end, ratio_pm, 0) + bytes(pcm)


def unpack(head):
    """-> (loop_start, loop_end, ratio_pm), or None if `head` isn't a goat header."""
    if len(head) < HEADER:
        return None
    magic, ls, le, ratio, _ = struct.unpack(_FMT, head[:HEADER])
    if magic != MAGIC:
        return None
    return ls, le, ratio


def stage_path(path, stage):
    """goat.raw, 2 -> goat2.raw"""
    if not stage:
        return path
    dot = path.rfind(".")
    if dot <= path.rfind("/"):
        return path + str(stage)
    return path[:dot] + str(stage) + path[dot:]


def stage_hz():
    """The beep pitch for each stage: normal, dash hint, backspace hint, delete-word hint."""
    return (config.TONE_HZ, config.DASH_CUE_HZ, config.CLEAR_LETTER_CUE_HZ, config.CLEAR_WORD_CUE_HZ)


def stage_ratios():
    """Pitch of each stage against the normal beep, in permille (normal = 1000). Used to make the files."""
    base = stage_hz()[0]
    return [int(1000 * hz / base + 0.5) for hz in stage_hz()]
