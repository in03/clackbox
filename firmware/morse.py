"""Pure Morse logic. Runs on MicroPython and CPython so it can be tested on a PC."""

CODE = {
    "A": ".-", "B": "-...", "C": "-.-.", "D": "-..", "E": ".", "F": "..-.",
    "G": "--.", "H": "....", "I": "..", "J": ".---", "K": "-.-", "L": ".-..",
    "M": "--", "N": "-.", "O": "---", "P": ".--.", "Q": "--.-", "R": ".-.",
    "S": "...", "T": "-", "U": "..-", "V": "...-", "W": ".--", "X": "-..-",
    "Y": "-.--", "Z": "--..",
    "0": "-----", "1": ".----", "2": "..---", "3": "...--", "4": "....-",
    "5": ".....", "6": "-....", "7": "--...", "8": "---..", "9": "----.",
    ".": ".-.-.-", ",": "--..--", "?": "..--..", "'": ".----.", "!": "-.-.--",
    "/": "-..-.", "(": "-.--.", ")": "-.--.-", "&": ".-...", ":": "---...",
    ";": "-.-.-.", "=": "-...-", "+": ".-.-.", "-": "-....-", "_": "..--.-",
    '"': ".-..-.", "$": "...-..-", "@": ".--.-.",
}
DECODE = {v: k for k, v in CODE.items()}


def unit_ms(wpm):
    """Length of one dot in ms (PARIS standard)."""
    return 1200 // wpm


def encode(text):
    """Text -> [(on, units, char_index), ...].

    dot=1, dash=3, gap inside a letter=1, between letters=3, between words=7.
    Characters with no Morse equivalent are skipped. A gap is tagged with the
    character before it, so a progress counter never runs ahead.
    """
    out = []
    gap = 3
    last = -1
    for i in range(len(text)):
        ch = text[i].upper()
        if ch in " \t\r\n":
            if out:
                gap = 7
            continue
        code = CODE.get(ch)
        if code is None:
            continue
        if out:
            out.append((False, gap, last))
        gap = 3
        for j in range(len(code)):
            if j:
                out.append((False, 1, i))
            out.append((True, 1 if code[j] == "." else 3, i))
        last = i
    return out


class Decoder:
    """Turns key down/up times (ms) into text, using fixed thresholds you can tune.

      press longer than dash_ms  -> dash, otherwise dot
      silence of letter_ms       -> the letter is finished
      silence of word_ms         -> a space is added

    Feed it press(now) / release(now) and call tick(now) regularly.
    release() returns "dot", "dash", "clear_letter", "clear_word" or None.
    Holding the key to clear: clear_letter_ms backspaces one letter, clear_word_ms removes the last word.
    `log` keeps the last few taps, [("p", press_ms) / ("g", pause_ms), ...], so the
    page can show what you actually did.
    """

    MAX_TEXT = 400
    LOG = 12

    def __init__(self, dash_ms=350, letter_ms=900, word_ms=2200,
                 clear_letter_ms=2000, clear_word_ms=3000):
        self.dash_ms = dash_ms
        self.letter_ms = letter_ms
        self.word_ms = word_ms
        self.clear_letter_ms = clear_letter_ms
        self.clear_word_ms = clear_word_ms
        self._order()
        self.text = ""
        self.cur = ""          # dots/dashes of the letter in progress
        self.down_at = None
        self.up_at = None      # last release time while a letter/space is pending
        self.last_up = None    # last release time, for the tap log
        self.log = []

    def _order(self):
        """Keep each setting above the one it depends on, so they can't contradict each other:
             dash <= letter pause <= word pause - 200 ms
             dash + 300 ms <= backspace hold <= word-delete hold - 500 ms
        A setting that breaks the rule is raised; raising one pushes the ones above it up."""
        self.letter_ms = max(self.letter_ms, self.dash_ms)
        self.word_ms = max(self.word_ms, self.letter_ms + 200)
        self.clear_letter_ms = max(self.clear_letter_ms, self.dash_ms + 300)
        self.clear_word_ms = max(self.clear_word_ms, self.clear_letter_ms + 500)

    def set_timing(self, dash_ms=None, letter_ms=None, word_ms=None,
                   clear_letter_ms=None, clear_word_ms=None):
        if dash_ms is not None:
            self.dash_ms = dash_ms
        if letter_ms is not None:
            self.letter_ms = letter_ms
        if word_ms is not None:
            self.word_ms = word_ms
        if clear_letter_ms is not None:
            self.clear_letter_ms = clear_letter_ms
        if clear_word_ms is not None:
            self.clear_word_ms = clear_word_ms
        self._order()

    def reset_timing(self):
        """Forget any half-finished press or letter (used around transmissions)."""
        self.down_at = None
        self.up_at = None
        self.last_up = None
        self.cur = ""

    def press(self, now):
        self.down_at = now
        if self.last_up is not None and now - self.last_up < 10000:
            self._note("g", now - self.last_up)

    def release(self, now):
        if self.down_at is None:
            return None
        held = now - self.down_at
        self.down_at = None
        self._note("p", held)
        if held >= self.clear_word_ms:
            self.clear_word()
            return "clear_word"
        if held >= self.clear_letter_ms:
            self.clear_letter()
            self.up_at = now             # the word-pause clock restarts, so the cursor can go idle after a backspace too
            return "clear_letter"
        sym = "-" if held > self.dash_ms else "."
        self.cur += sym
        self.up_at = self.last_up = now
        if len(self.cur) >= 8:       # runaway letter, give up on it
            self._commit()
        return "dash" if sym == "-" else "dot"

    def tick(self, now):
        """End a letter after a pause, add a space after a longer one. True if text changed."""
        if self.down_at is not None or self.up_at is None:
            return False
        idle = now - self.up_at
        changed = False
        if self.cur and idle >= self.letter_ms:
            self._commit()
            changed = True
        if not self.cur and idle >= self.word_ms:
            if self.text and not self.text.endswith(" "):
                self.text += " "
                changed = True
            self.up_at = None
        return changed

    def clear_letter(self):
        """Backspace: drop the letter in progress, or else the last letter in the text."""
        if self.cur:
            self.cur = ""
        else:
            self.text = self.text.rstrip(" ")[:-1]       # a trailing word space isn't worth a whole hold
        self.up_at = self.last_up = None

    def clear_word(self):
        self.cur = ""
        self.up_at = self.last_up = None
        t = self.text.rstrip(" ")
        i = t.rfind(" ")
        self.text = t[:i + 1] if i >= 0 else ""

    def clear_all(self):
        self.cur = ""
        self.text = ""
        self.up_at = self.last_up = None

    def _commit(self):
        self.text = (self.text + DECODE.get(self.cur, "?"))[-self.MAX_TEXT:]
        self.cur = ""

    def _note(self, kind, ms):
        self.log.append((kind, int(ms)))
        if len(self.log) > self.LOG:
            del self.log[0]
