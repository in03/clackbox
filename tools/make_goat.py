"""Turn a sound clip into the goat files for the Pico. Your clip plays exactly as it is: trim it first.

    uv run tools/make_goat.py my_goat.mp3                 (anything but WAV needs ffmpeg on your PATH)
    uv run tools/make_goat.py my_goat.mp3 --loop 0.55 0.85
    uv run tools/make_goat.py my_goat.mp3 --single        (no pitch versions: the hold hints stay one pitch)

Writes four files into firmware/, 16-bit mono at 22050 Hz (stereo is mixed down):

    goat.raw    your clip
    goat1.raw   the clip re-pitched to match the dash hint, goat2.raw the backspace hint,
    goat3.raw   the delete-word hint (pitches come from config.py)

How a beep plays: from the start of the clip up to the END of the loop section, then that section
repeats for as long as the key is held, then a quick fade when it lifts. Whatever comes after the loop
section is never heard in a beep; it only plays in the preview when you flip the goat switch.
Choose the loop section with --loop START END (seconds into your clip): somewhere steady, like the
middle of the "baaa". Without --loop the tool picks the loudest, steadiest stretch and tells you where.
It nudges the end a hair so the join doesn't click, and blends the last 40 ms (--blend MS) into the audio before the start.
The pitch versions keep the clip's timing (pitch shifted, then stretched back), so the bleat's own wobble
doesn't speed up or slow down with the hints.

Keep the clip short: 1 s is about 44 KB, and the four files together come to roughly four times that.

Then:  mpremote cp firmware/goatfmt.py :    and each goat*.raw file     and   mpremote reset
"""
import argparse
import array
import math
import operator
import os
import shutil
import subprocess
import sys
import wave

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "firmware"))
import goatfmt  # noqa: E402

RATE = 22050


def load(path):
    """-> array('h') of mono samples at RATE."""
    ffmpeg = shutil.which("ffmpeg")
    if ffmpeg:
        out = subprocess.run([ffmpeg, "-v", "error", "-i", path, "-ac", "1", "-ar", str(RATE),
                              "-f", "s16le", "-"], capture_output=True, check=True).stdout
        a = array.array("h")
        a.frombytes(out[:len(out) // 2 * 2])
        if sys.byteorder == "big":
            a.byteswap()
        return a
    if not path.lower().endswith(".wav"):
        sys.exit("This file type needs ffmpeg (winget install ffmpeg), or save the clip as a 16-bit WAV.")
    with wave.open(path, "rb") as w:
        if w.getsampwidth() != 2:
            sys.exit("Need a 16-bit WAV (or install ffmpeg to read anything).")
        ch, rate = w.getnchannels(), w.getframerate()
        raw = array.array("h")
        raw.frombytes(w.readframes(w.getnframes()))
        if sys.byteorder == "big":
            raw.byteswap()
    mono = [sum(raw[i:i + ch]) // ch for i in range(0, len(raw) - ch + 1, ch)]
    if rate == RATE:
        return array.array("h", mono)
    n = int(len(mono) * RATE / rate)
    out = array.array("h")
    if rate > RATE:                         # downsample: average what each new sample covers
        cum = [0]
        for x in mono:
            cum.append(cum[-1] + x)
        for i in range(n):
            lo = int(i * rate / RATE)
            hi = min(len(mono), max(lo + 1, int((i + 1) * rate / RATE)))
            out.append((cum[hi] - cum[lo]) // (hi - lo))
        return out
    for i in range(n):                      # upsample: linear interpolation
        x = i * rate / RATE
        j = int(x)
        f = x - j
        b = mono[min(j + 1, len(mono) - 1)]
        out.append(int(mono[j] * (1 - f) + b * f))
    return out


def repitch(s, ratio):
    """The clip played `ratio` times faster: the pitch goes up by `ratio` and it gets shorter by the same.
    Windowed-sinc resampling, so a squashed clip doesn't alias."""
    if ratio == 1:
        return array.array("h", s)
    fc = min(1.0, 1.0 / ratio)              # low-pass at the new Nyquist when speeding up
    half = 8.0 / fc
    n = len(s)
    out = array.array("h")
    for j in range(int((n - 1) / ratio) + 1):
        pos = j * ratio
        acc = 0.0
        for k in range(max(0, int(pos - half) + 1), min(n, int(pos + half) + 1)):
            x = k - pos
            a = math.pi * fc * x
            acc += s[k] * fc * (math.sin(a) / a if a else 1.0) * (0.5 + 0.5 * math.cos(math.pi * x / half))
        out.append(max(-32768, min(32767, int(round(acc)))))
    return out


def stretch(y, factor, win=512, reach=160):
    """`y` made `factor` times longer without changing its pitch (WSOLA: overlap-add short windows,
    each picked from near where it should be so that its waveform carries on from the last one)."""
    half = win // 2
    want = int(len(y) * factor)
    last = len(y) - win
    hann = [0.5 - 0.5 * math.cos(2 * math.pi * i / win) for i in range(win)]
    sq = [0]
    for v in y:
        sq.append(sq[-1] + v * v)
    out = [0.0] * (want + 2 * win)
    for i in range(half):                       # the very start is kept as it is, not faded in
        out[i] = y[i]
    for i in range(half, win):
        out[i] += y[i] * hann[i]
    prev, k = 0, 1
    while k * half < want:
        nominal = min(last, int(k * half / factor))
        target = y[prev + half:prev + win]      # what the last window would have played next
        best, at = None, nominal
        for c in range(max(0, nominal - reach), min(last, nominal + reach) + 1):
            e = sq[c + half] - sq[c]
            if e <= 0:
                continue
            score = sum(map(operator.mul, target, y[c:c + half])) / math.sqrt(e)
            if best is None or score > best:
                best, at = score, c
        base = k * half
        for i in range(win):
            out[base + i] += y[at + i] * hann[i]
        prev, k = at, k + 1
    return array.array("h", [max(-32768, min(32767, int(round(v)))) for v in out[:want]])


def shift_pitch(s, ratio):
    """The clip with its pitch times `ratio` and its length and timing unchanged."""
    if ratio == 1:
        return array.array("h", s)
    return stretch(repitch(s, ratio), ratio)


def auto_loop(s):
    """-> (start, end) in samples: the loudest, steadiest stretch of the clip (None for a very short clip)."""
    frame = RATE // 100
    rms = [math.sqrt(sum(x * x for x in s[i:i + frame]) / frame) for i in range(0, len(s) - frame + 1, frame)]
    want = min(30, int(len(rms) * 0.4))     # about 0.3 s
    if want < 10:
        return None
    best, at = None, 0
    for i in range(len(rms) - want + 1):
        w = rms[i:i + want]
        mean = sum(w) / want
        score = mean - math.sqrt(sum((x - mean) ** 2 for x in w) / want)     # loud, and not wobbling
        if best is None or score > best:
            best, at = score, i
    return at * frame, (at + want) * frame


def best_end(s, start, near, span=300, ctx=64):
    """Nudge the loop end (within `span` samples of `near`) to where the waveform lines up with the start,
    so that jumping from the end back to the start doesn't click."""
    lo = max(start + RATE // 20, near - span)
    hi = min(len(s), near + span)
    best, at = None, min(near, len(s))
    for e in range(lo, hi + 1):
        c = min(ctx, start, e)
        err = sum((s[e - i] - s[start - i]) ** 2 for i in range(1, c + 1))
        if best is None or err < best:
            best, at = err, e
    return at


def blend_loop(s, start, end, fade=882):
    """Fade the last 40 ms or so before `end` into the audio just before `start`, so the jump back is seamless."""
    x = min(fade, start, (end - start) // 2)
    for i in range(x):
        w = (i + 1) / x
        s[end - x + i] = int(round(s[end - x + i] * (1 - w) + s[start - x + i] * w))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("clip")
    ap.add_argument("--loop", nargs=2, type=float, metavar=("START", "END"),
                    help="the section to repeat while the key is held, in seconds into your clip")
    ap.add_argument("--blend", type=int, default=40, metavar="MS",
                    help="how long the loop join is blended, in milliseconds (default 40; longer hides the join "
                         "better but changes more of the clip before the loop end)")
    ap.add_argument("--single", action="store_true", help="only goat.raw, no pitch versions")
    ap.add_argument("-o", "--out", default=os.path.join(HERE, "..", "firmware", "goat.raw"),
                    help="where goat.raw goes; the other files are named after it")
    a = ap.parse_args()

    s = load(a.clip)
    if not len(s):
        sys.exit("That clip is empty.")
    secs = len(s) / RATE
    if a.loop:
        ls, le = int(a.loop[0] * RATE), int(a.loop[1] * RATE)
        if not 0 <= ls < le <= len(s):
            sys.exit("--loop must be inside the clip, which is %.2f s long." % secs)
        if le - ls < RATE // 20:
            sys.exit("--loop needs at least 0.05 s between its start and end.")
        loop = (ls, le)
    else:
        loop = auto_loop(s)
        if loop is None:
            print("Clip is too short to loop: it will play once and then go quiet.")

    ratios = [1000] if a.single else goatfmt.stage_ratios()
    out_dir = os.path.dirname(os.path.abspath(a.out))
    total = 0
    for stage, pm in enumerate(ratios):
        if stage:
            print("pitching to x%.2f ..." % (pm / 1000), flush=True)
        pcm = shift_pitch(s, pm / 1000)     # same length and timing as the clip, only the pitch moves
        ls = le = 0
        if loop:
            ls = loop[0]
            le = best_end(pcm, ls, loop[1])
            blend_loop(pcm, ls, le, a.blend * RATE // 1000)
        if sys.byteorder == "big":
            pcm.byteswap()
        path = goatfmt.stage_path(os.path.abspath(a.out), stage)
        with open(path, "wb") as f:
            f.write(goatfmt.pack(ls, le, 1000, pcm.tobytes()))     # 1000: plays at the clip's own speed
        size = os.path.getsize(path)
        total += size
        print("wrote %-10s %.2f s  pitch x%.2f  loop %s  %d KB" % (
            os.path.basename(path), len(pcm) / RATE, pm / 1000,
            "%.2f-%.2f s" % (ls / RATE, le / RATE) if loop else "none", (size + 1023) // 1024))
    if a.single:                            # don't leave pitch versions from an earlier run behind
        for stage in range(1, 4):
            old = goatfmt.stage_path(os.path.abspath(a.out), stage)
            if os.path.exists(old):
                os.remove(old)
                print("removed old", os.path.basename(old))
    print("%d KB in all.  Copy goatfmt.py and the goat*.raw files to the Pico, then reset it." % ((total + 1023) // 1024))
    if secs > 2.5:
        print("That's long for the Pico's flash; consider trimming the clip.")
    if loop:
        print("Loop section in your clip: %.2f-%.2f s" % (loop[0] / RATE, loop[1] / RATE))


if __name__ == "__main__":
    main()
