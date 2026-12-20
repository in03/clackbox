"""The pitch steps you hear while the key is held down.

The dot is "home": the normal beep (config.TONE_HZ). Holding on, the pitch steps to a dash note (below home),
then a backspace note, then a delete-word note. Each scale picks those three notes (as cents away from home,
100 cents = one piano semitone) so they lean away from home instead of settling, which means a hold never sounds
like the natural end of a tune.

Same code on MicroPython and CPython; also checked against firmware/index.html's menu (dev/test_morse.py).
"""

# id, name shown on the page, dash, backspace, delete-word (cents from the dot)
SCALES = (
    ("lydian_dominant", "Lydian dominant", -200, 1000, 1400),
    ("altered", "Altered (super-locrian)", -200, 600, 1000),
    ("whole_tone", "Whole tone", -200, 800, 1000),
    ("hirajoshi", "Hirajoshi", -400, 700, 1200),
    ("pentatonic", "Major pentatonic", -300, 700, 1200),
    ("double_harmonic", "Double harmonic", -400, 800, 1100),
)
DEFAULT = SCALES[0][0]


def ids():
    return [s[0] for s in SCALES]


def valid(name):
    return isinstance(name, str) and any(s[0] == name for s in SCALES)


def cues(name, root_hz):
    """-> (dot, dash, backspace, delete-word) in Hz for a scale. An unknown name gets the default."""
    row = SCALES[0]
    for s in SCALES:
        if s[0] == name:
            row = s
            break
    return (root_hz,) + tuple(round(root_hz * 2 ** (c / 1200), 2) for c in row[2:])
