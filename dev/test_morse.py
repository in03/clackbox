"""Checks for the Morse logic and the app. Run:  python dev/test_morse.py"""
import asyncio
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "firmware"))
sys.path.insert(0, HERE)

import morse                      # noqa: E402
from app import MorseApp          # noqa: E402
from hw_sim import SimHW          # noqa: E402


def flat(text):
    return [(on, u) for on, u, _ in morse.encode(text)]


def test_encode():
    # S = ... ; letter gap 3 ; O = --- ; letter gap 3 ; S
    assert flat("SOS") == [
        (True, 1), (False, 1), (True, 1), (False, 1), (True, 1), (False, 3),
        (True, 3), (False, 1), (True, 3), (False, 1), (True, 3), (False, 3),
        (True, 1), (False, 1), (True, 1), (False, 1), (True, 1)]
    assert flat("E T") == [(True, 1), (False, 7), (True, 3)]
    assert flat("  e   t \n") == [(True, 1), (False, 7), (True, 3)]
    assert flat("E~T") == [(True, 1), (False, 3), (True, 3)]      # unknown char skipped
    assert flat("") == [] and flat("~~~") == []
    idx = [i for _, _, i in morse.encode("EE")]
    assert idx == [0, 0, 1]                                       # gap tagged with prior char
    assert morse.unit_ms(10) == 120 and morse.unit_ms(20) == 60
    print("encode ok")


def feed(dec, elements, unit, t=1000):
    for on, units, _ in elements:
        d = units * unit
        if on:
            dec.press(t)
            t += d
            assert dec.release(t) in ("dot", "dash")
        else:
            end = t + d
            while t < end:
                t = min(t + 5, end)
                dec.tick(t)
    for _ in range(200):          # trailing silence
        t += 5
        dec.tick(t)
    return t


def norm(text):
    return " ".join("".join(c for c in w.upper() if c in morse.CODE) for w in text.split()).strip()


def mk(unit):
    """A decoder with thresholds midway between the ideal lengths for this dot length."""
    return morse.Decoder(dash_ms=2 * unit, letter_ms=2 * unit, word_ms=5 * unit)


def test_roundtrip():
    samples = ["SOS", "HELLO WORLD", "Merry Christmas, Dad!", "THE QUICK BROWN FOX 0123456789",
               "".join(morse.CODE), "Meet @ 5:30? (bring $20) a=b+c/d"]
    for unit in (60, 120, 200):
        for s in samples:
            dec = mk(unit)
            feed(dec, morse.encode(s), unit)
            assert dec.text.strip() == norm(s), (unit, s, dec.text)
    print("round trip ok")


def test_timing_rules():
    d = morse.Decoder()
    assert (d.dash_ms, d.letter_ms, d.word_ms, d.clear_letter_ms, d.clear_word_ms) == (350, 900, 2200, 2000, 3000)
    d.set_timing(dash_ms=1000)                                     # a dash can't outlast the letter pause
    assert d.letter_ms == 1000 and d.word_ms == 2200 and d.clear_letter_ms == 2000
    d.set_timing(letter_ms=300)                                    # ...and a letter pause can't be shorter than a dash
    assert d.letter_ms == 1000
    d.set_timing(letter_ms=2500)                                   # raising one pushes the next up
    assert d.word_ms == 2700
    d.set_timing(word_ms=500)
    assert d.word_ms == 2700
    d.set_timing(dash_ms=100, letter_ms=200, word_ms=300)          # lowering never drags the others down
    assert (d.dash_ms, d.letter_ms, d.word_ms) == (100, 200, 400)
    d = morse.Decoder()
    d.set_timing(clear_word_ms=1000)                               # delete-word hold stays 500 ms above backspace hold
    assert d.clear_word_ms == 2500
    d.set_timing(clear_letter_ms=4000)
    assert d.clear_word_ms == 4500
    d.set_timing(dash_ms=800, clear_letter_ms=900)                 # backspace hold stays well above a dash
    assert d.clear_letter_ms == 1100
    d = morse.Decoder(dash_ms=900, letter_ms=100, word_ms=100, clear_letter_ms=100, clear_word_ms=100)
    assert (d.letter_ms, d.word_ms, d.clear_letter_ms, d.clear_word_ms) == (900, 1100, 1200, 1700)
    print("timing rules ok")


def test_novice_taps():
    """The default thresholds (350 / 900 / 2200 ms) read a wobbly beginner reliably."""
    import random
    for seed in range(200):
        rnd = random.Random(seed)
        dec = morse.Decoder()
        t = 1000
        for on, units, _ in morse.encode("SOS HELP"):
            if on:
                d = rnd.randint(80, 250) if units == 1 else rnd.randint(450, 900)
                dec.press(t)
                t += d
                dec.release(t)
            else:
                d = (rnd.randint(100, 450) if units == 1 else
                     rnd.randint(1000, 1800) if units == 3 else rnd.randint(2400, 4000))
                end = t + d
                while t < end:
                    t = min(t + 20, end)
                    dec.tick(t)
        for _ in range(300):
            t += 20
            dec.tick(t)
        assert dec.text.strip() == "SOS HELP", (seed, dec.text)
    print("novice taps ok")


def test_timing_and_log():
    dec = morse.Decoder()
    dec.set_timing(dash_ms=200, letter_ms=500, word_ms=520)
    assert (dec.dash_ms, dec.letter_ms, dec.word_ms) == (200, 500, 700)   # word pause stays longer
    dec.press(0)
    assert dec.release(150) == "dot"
    dec.press(400)
    assert dec.release(700) == "dash"
    assert dec.cur == ".-" and dec.log == [("p", 150), ("g", 250), ("p", 300)], dec.log
    for i in range(30):
        dec.press(1000 + i * 1000)
        dec.release(1000 + i * 1000 + 100)
    assert len(dec.log) == morse.Decoder.LOG
    print("timing + tap log ok")


def test_clear_rules():
    dec = mk(100)
    feed(dec, morse.encode("HELLO WORLD"), 100)
    assert dec.text.strip() == "HELLO WORLD"
    t = 100000
    dec.press(t); assert dec.release(t + 1900) == "dash"          # just under 2s: a plain dash
    dec.cur = ""
    dec.press(t); assert dec.release(t + 2000) == "clear_letter"   # backspace
    assert dec.text.rstrip() == "HELLO WORL", repr(dec.text)
    dec.press(t); assert dec.release(t + 2999) == "clear_letter"
    assert dec.text.rstrip() == "HELLO WOR", repr(dec.text)
    dec.press(t); assert dec.release(t + 3000) == "clear_word"     # delete the last word
    assert dec.text == "HELLO ", repr(dec.text)
    dec.press(t); assert dec.release(t + 4000) == "clear_word"
    assert dec.text == ""
    dec.cur = ".-"                                                 # backspace on a half-typed letter
    dec.text = "AB"
    dec.press(t); assert dec.release(t + 2100) == "clear_letter"
    assert dec.cur == "" and dec.text == "AB", (dec.cur, dec.text)
    dec.press(t); assert dec.release(t + 2100) == "clear_letter"
    assert dec.text == "A"
    dec.text = "HI THER"                                           # after a backspace the word pause still ends the word
    dec.press(t); assert dec.release(t + 2100) == "clear_letter"
    assert dec.text == "HI THE" and not dec.tick(t + 2100 + dec.word_ms - 1)
    assert dec.tick(t + 2100 + dec.word_ms) and dec.text == "HI THE "
    dec.clear_all()
    assert dec.text == "" and dec.cur == ""
    assert dec.release(t + 5) is None                              # release with no press
    print("clear rules ok")


def test_goat_tool():
    """tools/make_goat.py: exact base clip, loop section, pitch versions, header."""
    import array
    import contextlib
    import io
    import math
    import tempfile
    import wave

    import goatfmt
    sys.path.insert(0, os.path.join(HERE, "..", "tools"))
    import make_goat

    rate = 22050
    n = int(1.2 * rate)
    # a 440 Hz "bleat" that swells in, holds, and dies away
    pcm = array.array("h", [int(20000 * min(1, i / (0.4 * rate), (n - i) / (0.3 * rate)) *
                                math.sin(2 * math.pi * 440 * i / rate)) for i in range(n)])
    d = tempfile.mkdtemp()
    wav = os.path.join(d, "clip.wav")
    with wave.open(wav, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(pcm.tobytes())

    def run(*args):
        old = sys.argv
        sys.argv = ["make_goat.py"] + list(args)
        try:
            with contextlib.redirect_stdout(io.StringIO()) as out:
                make_goat.main()
        finally:
            sys.argv = old
        return out.getvalue()

    def read(path):
        b = open(path, "rb").read()
        arr = array.array("h")
        arr.frombytes(b[goatfmt.HEADER:])
        return goatfmt.unpack(b), arr

    def crossings(a, start, count):
        seg = a[start:start + count]
        return sum(1 for x, y in zip(seg, seg[1:]) if (x < 0) != (y < 0))

    out = os.path.join(d, "goat.raw")
    text = run(wav, "--loop", "0.5", "0.9", "-o", out)
    assert "0.50-0.90" in text
    ratios = goatfmt.stage_ratios()
    assert ratios == [1000, 738, 1354, 1846], ratios
    for stage, pm in enumerate(ratios):
        info, a = read(goatfmt.stage_path(out, stage))
        ls, le, got = info
        assert got == 1000                                                   # every version keeps the clip's timing
        assert abs(len(a) - n) < 4, (stage, len(a))
        assert ls == int(0.5 * rate) and abs(le - 0.9 * rate) <= 300         # loop start as asked, end nudged to line up
        f = crossings(a, int(0.45 * rate), 4000) / 2 / (4000 / rate)
        assert abs(f - 440 * pm / 1000) < 440 * pm / 1000 * 0.03, (stage, f)  # the pitch is what was asked for
        step = max(abs(x - y) for x, y in zip(a[ls:le], a[ls + 1:le]))
        assert abs(a[ls] - a[le - 1]) <= step, (stage, a[ls], a[le - 1], step)   # jumping back is no bigger than a normal step
    info, base = read(out)
    ls, le, _ = info
    assert base[:le - 882] == pcm[:le - 882] and base[le:] == pcm[le:]       # untouched but the 40 ms before the join

    # no --loop: it picks the steady middle, not the swell or the decay
    text = run(wav, "-o", out)
    info, _ = read(out)
    assert 0.35 * rate < info[0] and info[1] < 0.95 * rate and info[1] - info[0] > 0.1 * rate, info

    # --single: just the one file, and old pitch versions are cleared away
    text = run(wav, "--single", "-o", out)
    assert not os.path.exists(goatfmt.stage_path(out, 1)) and os.path.exists(out)
    assert goatfmt.unpack(open(out, "rb").read())[2] == 1000

    # bad loops are refused
    for bad in (["0.5", "5"], ["0.5", "0.51"]):
        try:
            run(wav, "--loop", *bad, "-o", out)
            raise AssertionError("should refuse --loop " + " ".join(bad))
        except SystemExit:
            pass
    print("goat tool ok")


async def tx_clock():
    """State tells the page how far through the message the Pi is, so it can follow along between polls."""
    import config
    from hw_sim import SimHW
    html = open(os.path.join(HERE, "..", "firmware", "index.html")).read()
    app = MorseApp(SimHW(verbose=False), html)
    app.start()
    await asyncio.sleep(0.1)
    st = json.loads(app.handle("GET", "/state", b"")[2])
    assert st["tx"]["busy"] is False and st["tx"]["ms"] == 0
    app.handle("POST", "/send", json.dumps({"text": "EEE", "wpm": 24}).encode())    # unit 50 ms
    await asyncio.sleep(0.25)
    tx = json.loads(app.handle("GET", "/state", b"")[2])["tx"]
    assert tx["busy"] and tx["unit"] == 50, tx
    assert 150 <= tx["ms"] <= 400, tx                       # about how long ago it started
    await asyncio.sleep(0.2)
    assert json.loads(app.handle("GET", "/state", b"")[2])["tx"]["ms"] > tx["ms"]
    await asyncio.sleep(0.6)
    tx = json.loads(app.handle("GET", "/state", b"")[2])["tx"]
    assert tx["busy"] is False and tx["ms"] == 0
    print("tx clock ok")


async def live_feed():
    """/stream: the whole state on connect, then every dot, dash and gap as it begins, then the state again."""
    import time
    from hw_sim import SimHW

    class Out:                                  # stands in for the network connection
        def __init__(self):
            self.chunks, self.at = [], []

        def write(self, b):
            self.chunks.append(b)
            self.at.append(time.monotonic())

        async def drain(self):
            pass

        def text(self):
            return b"".join(self.chunks).decode()

    html = open(os.path.join(HERE, "..", "firmware", "index.html")).read()
    app = MorseApp(SimHW(verbose=False), html)
    app.start()
    out = Out()
    task = asyncio.create_task(app.stream(out))
    await asyncio.sleep(0.1)
    t = out.text()
    assert t.startswith("HTTP/1.0 200 OK") and "text/event-stream" in t and "event: s" in t
    app.handle("POST", "/send", json.dumps({"text": "SOS E", "wpm": 25}).encode())    # unit 48 ms
    await asyncio.sleep(0.1)
    assert '"busy": true' in out.text()                          # the start is announced before any element
    await asyncio.sleep(3.2)
    t = out.text()
    events = [json.loads(m.split("data: ")[1]) for m in t.split("\n\n") if m.startswith("event: e")]
    want = [[k, i, int(on)] for k, (on, _, i) in enumerate(morse.encode("SOS E"))]
    assert [e[:3] for e in events] == want, (events, want)
    assert [e[3] for e in events] == sorted(e[3] for e in events) and events[-1][3] > 1400    # the Pi's own clock
    assert t.rfind("event: s") > t.rfind("event: e")              # and the end of the message is announced
    assert '"busy": false' in t[t.rfind("event: s"):]
    # a change from elsewhere (a volume slider on another device) reaches the page within a few ticks
    n = t.count("event: s")
    app.handle("POST", "/settings", json.dumps({"volume": 33}).encode())
    await asyncio.sleep(0.15)
    assert out.text().count("event: s") == n + 1 and '"volume": 33' in out.text()
    # an idle page hears nothing but the occasional keep-alive; a new page takes over
    n = len(out.chunks)
    await asyncio.sleep(0.3)
    assert len(out.chunks) == n
    out2 = Out()
    task2 = asyncio.create_task(app.stream(out2))
    await asyncio.sleep(0.1)
    assert "event: bye" in out.text() and "event: s" in out2.text()
    await asyncio.wait_for(task, 1)                              # the first connection is let go
    app.handle("POST", "/send", json.dumps({"text": "E", "wpm": 25}).encode())
    await asyncio.sleep(0.4)
    assert "event: e" in out2.text() and out.text().count("event: e") == len(want)
    task2.cancel()
    await asyncio.sleep(0.05)
    assert app._feed is None or app._feed.closing is False
    print("live feed ok")


async def saved_settings():
    """Settings are written to a file a couple of seconds after they stop changing, and read back at power-up."""
    import tempfile
    from hw_sim import SimHW
    path = os.path.join(tempfile.mkdtemp(), "settings.json")

    def post(app, p, obj):
        return json.loads(app.handle("POST", p, json.dumps(obj).encode())[2])

    app = MorseApp(SimHW(verbose=False), "x", path)
    app.start()
    first = post(app, "/settings", {})                      # nothing changed yet
    d = {k: first[k] for k in ("tx_wpm", "volume", "dash_ms", "letter_ms", "hints")}
    post(app, "/settings", {"volume": 33, "dash_ms": 420})
    post(app, "/settings", {"volume": 35, "letter_ms": 900, "hints": False, "tx_wpm": 17})
    await asyncio.sleep(1.2)
    assert not os.path.exists(path)                          # still being moved: don't touch the flash yet
    await asyncio.sleep(2.2)
    saved = json.load(open(path))
    assert saved["volume"] == 35 and saved["dash_ms"] == 420 and saved["letter_ms"] == 900
    assert saved["hints"] is False and saved["tx_wpm"] == 17, saved
    assert not os.path.exists(path + ".tmp")
    mtime = os.stat(path).st_mtime_ns
    post(app, "/settings", {"volume": 35})                   # same value again: nothing to write
    await asyncio.sleep(3)
    assert os.stat(path).st_mtime_ns == mtime
    # "power cycle"
    again = MorseApp(SimHW(verbose=False), "x", path)
    st = json.loads(again.handle("GET", "/state", b"")[2])
    assert (st["volume"], st["dash_ms"], st["letter_ms"], st["hints"], st["tx_wpm"]) == (35, 420, 900, False, 17), st
    # a sending speed chosen with Send is kept too
    post(app, "/send", {"text": "E", "wpm": 22})
    await asyncio.sleep(3.2)
    assert json.load(open(path))["tx_wpm"] == 22
    # a damaged file is ignored
    open(path, "w").write("{oops")
    broken = MorseApp(SimHW(verbose=False), "x", path)
    assert json.loads(broken.handle("GET", "/state", b"")[2])["volume"] == d["volume"]
    # reset goes back to config.py and removes the file
    post(app, "/settings", {"reset": True})
    st = json.loads(app.handle("GET", "/state", b"")[2])
    assert {k: st[k] for k in d} == d, (st, d)
    assert not os.path.exists(path)
    await asyncio.sleep(3)
    assert not os.path.exists(path)                          # and it isn't written straight back
    print("saved settings ok")


def goat_files(directory, stages=(0, 1, 2, 3), loop=True, header=True):
    """A goat set whose sample values spell out where they came from: stage s, sample i -> 5000*(s+1) + i.
    Stage 0 is 1000 samples with its loop at 400-700; the pitch versions are the same, scaled by their ratio."""
    import array as _arr

    import goatfmt
    ratios = goatfmt.stage_ratios()
    for s in stages:
        n = 1000 * 1000 // ratios[s]
        pcm = _arr.array("h", [5000 * (s + 1) + i for i in range(n)]).tobytes()
        ls, le = (400 * 1000 // ratios[s], 700 * 1000 // ratios[s]) if loop else (0, 0)
        with open(goatfmt.stage_path(os.path.join(directory, "goat.raw"), s), "wb") as f:
            f.write(goatfmt.pack(ls, le, ratios[s], pcm) if header else pcm)
    return os.path.join(directory, "goat.raw")


def goat_engine(hw_pico, config):
    """The Pico goat voice: attack, looped sustain, pitch versions, sharp fade, whole-clip preview."""
    import struct
    import tempfile

    import goatfmt

    def samples(buf):
        return struct.unpack("<%dh" % (len(buf) // 2), buf)

    def idx(buf):                       # which source sample each output sample came from
        return [v % 5000 for v in samples(buf)]

    saved_amp = config.I2S_MAX_AMPLITUDE
    config.I2S_MAX_AMPLITUDE = 1.0      # gain of exactly 1 at full volume, so values pass through untouched
    try:
        d = tempfile.mkdtemp()
        config.GOAT_FILE = goat_files(d)
        hw = hw_pico.PicoHW()
        assert hw.goat_ok and not hw.goat
        hw.set_goat(True)
        assert hw.goat
        hw.set_volume(100)
        assert hw._next_buf() == hw._silence                   # tone off: silence

        # hold: the clip up to the end of the loop section, then that section over and over
        hw.tone(True)
        got = []
        for _ in range(8):
            c = hw._next_buf()
            assert len(c) == 512
            got += idx(c)
        want = (list(range(700)) + list(range(400, 700)) * 5)[:2048]
        assert got == want, [(i, a, b) for i, (a, b) in enumerate(zip(got, want)) if a != b][:5]
        assert {v // 5000 for v in samples(c)} == {1}          # still the normal-pitch file

        # lift the key mid-loop: one faded chunk made of loop audio (no tail), then quiet
        hw.tone(False)
        fade = samples(hw._next_buf())
        assert len(fade) == 256 and abs(fade[0]) > 100 * abs(fade[-1]) and abs(fade[-1]) < 100, (fade[0], fade[-1])
        assert all(a >= b for a, b in zip(fade, fade[1:]))     # a steady ramp down
        assert hw._next_buf() == hw._silence and hw._next_buf() == hw._silence

        # a dot: lifted before the loop is reached, so the fade is the start of the clip
        hw.tone(True)
        assert idx(hw._next_buf())[:3] == [0, 1, 2]
        hw.tone(False)
        fade = samples(hw._next_buf())
        assert fade[0] > 0 and fade[-1] < 100 and fade[1] > fade[-1]
        assert hw._next_buf() == hw._silence
        hw.tone(True)                                          # a new beep starts from the top
        assert idx(hw._next_buf())[:2] == [0, 1]

        # pitch hints swap to the pre-made version, from the same moment of the bleat
        first = idx(hw._next_buf())[0]                         # 256
        assert first == 256
        hw.tone(True, 880)                                     # backspace hint: stage 2, ratio 1.354
        c = hw._next_buf()
        assert {v // 5000 for v in samples(c)} == {3}
        assert idx(c)[0] == (1024 * 1000 // 1354 & ~1) // 2, idx(c)[0]    # 512 samples in -> 378 samples in
        hw.tone(True, 480)                                     # dash hint: stage 1, slower (ratio 0.738)
        c = hw._next_buf()
        assert {v // 5000 for v in samples(c)} == {2}
        hw.tone(True, 1200)                                    # delete-word hint
        assert {v // 5000 for v in samples(hw._next_buf())} == {4}
        hw.tone(True, 650)
        assert {v // 5000 for v in samples(hw._next_buf())} == {1}
        hw.tone(False)

        # switching from the short version to the long one carries the position across, still inside the loop
        hw.tone(True, 1200)                                    # stage 3 first (short version)
        for _ in range(6):
            hw._next_buf()
        hw.tone(True, 480)                                     # to the long version: position scales up
        c = hw._next_buf()
        assert {v // 5000 for v in samples(c)} == {2}
        ls, le = 400 * 1000 // 738, 700 * 1000 // 738
        assert all(ls <= i < le for i in idx(c) if i), (min(idx(c)), max(idx(c)))
        hw.tone(False)
        hw._next_buf()

        # a pitch the clip has no version for plays the normal one
        hw.tone(True, 784)
        assert {v // 5000 for v in samples(hw._next_buf())} == {1}
        hw.tone(False)
        hw._next_buf()

        # a scale's own notes aren't the goat's pitches: the stage number says which version to play
        hw.tone(True, 579.08, 1)
        assert {v // 5000 for v in samples(hw._next_buf())} == {2}
        hw.tone(True, 1158.17, 3)
        assert {v // 5000 for v in samples(hw._next_buf())} == {4}
        hw.tone(False)
        hw._next_buf()

        # volume applies live
        config.I2S_MAX_AMPLITUDE = 1.0
        hw.set_volume(50)
        hw.tone(True)
        assert samples(hw._next_buf())[1] == 5001 // 4        # squared curve: 50% -> a quarter
        hw.set_volume(0)
        assert max(abs(x) for x in samples(hw._next_buf())) == 0
        hw.set_volume(100)
        hw.tone(False)
        hw._next_buf()

        # the preview: the whole clip once, in order, tail and all, no looping
        hw.goat_full()
        got, lens = [], []
        while True:
            c = hw._next_buf()
            if c == hw._silence:
                break
            lens.append(len(c))
            got += idx(c)
        assert got == list(range(1000)) and lens == [512, 512, 512, 464], lens   # 3 x 256 + 232 samples
        assert hw._next_buf() == hw._silence
        hw.goat_full()
        hw._next_buf()
        hw.tone(False)                                         # a stray "off" doesn't cut the preview
        assert idx(hw._next_buf())[:2] == [256, 257]
        hw.tone(True)                                          # pressing the key takes over
        assert idx(hw._next_buf())[:2] == [0, 1]
        hw.tone(False)
        hw._next_buf()

        # an old headerless sample: plays once, then stays quiet while the key is held
        d2 = tempfile.mkdtemp()
        config.GOAT_FILE = goat_files(d2, stages=(0,), header=False)
        hw = hw_pico.PicoHW()
        hw.set_goat(True)
        hw.set_volume(100)
        hw.tone(True)
        got = []
        for _ in range(6):
            c = hw._next_buf()
            if c == hw._silence:
                break
            got += idx(c)
        assert got == list(range(1000))
        hw.tone(True, 880)
        assert hw._next_buf() == hw._silence
        hw.tone(False)
        assert hw._next_buf() == hw._silence

        # only the normal file on the Pico: pitch hints leave the sound as it is
        d3 = tempfile.mkdtemp()
        config.GOAT_FILE = goat_files(d3, stages=(0,))
        hw = hw_pico.PicoHW()
        hw.set_goat(True)
        hw.set_volume(100)
        hw.tone(True)
        hw._next_buf()
        hw.tone(True, 880)
        assert idx(hw._next_buf())[0] == 256 and {v // 5000 for v in samples(hw._next_buf())} == {1}

        # goat off: the sine is back, files are closed
        hw.tone(False)
        hw.set_goat(False)
        assert hw._gfs == [None] * 4 and hw._next_buf() == hw._buf
        hw.tone(True, 784)
        assert hw._buf != hw._silence
        hw.tone(False)

        config.GOAT_FILE = os.path.join(d, "missing.raw")
        hw = hw_pico.PicoHW()
        hw.set_goat(True)
        assert not hw.goat_ok and not hw.goat                  # no sample on the Pico: stays sine
    finally:
        config.I2S_MAX_AMPLITUDE = saved_amp
    print("goat engine ok")


def test_audio_and_pico_hw():
    """I2S tone buffers, and PicoHW driven against a fake `machine` module."""
    import struct
    import types

    import audio
    import config

    b = audio.tone_buf(650)
    s = struct.unpack("<%dh" % (len(b) // 2), b)
    peak = int(32767 * 0.3)
    import math
    assert s[0] == 0 and max(s) <= peak and min(s) >= -peak and max(s) > peak * 0.9
    step = max(abs(x - y) for x, y in zip(s, s[1:]))
    assert abs(s[-1] - s[0]) <= step                             # a whole number of cycles: loops without a click

    def cents(f, got):
        return abs(1200 * math.log2(got / f))

    for f in (480, 523.25, 579.1, 650, 691.7, 919.2, 1000, 1160.3, 1245.3, 1300.1, 1463.3):   # every note of every scale and a few more
        cyc, n = audio._fit(f, audio.RATE, 220)
        assert 220 <= n <= 1100 and cents(f, cyc * audio.RATE / n) < 2, (f, cyc, n)
        assert len(audio.tone_buf(f)) == 2 * n
    assert cents(1200, int(22050 / 1200 + 0.5) and 22050 / int(22050 / 1200)) > 30   # what whole-sample rounding did to 1.2 kHz
    assert len(audio.silence_buf()) == 440

    m = types.ModuleType("machine")

    class Pin:
        IN, OUT, PULL_UP = 0, 1, 2

        def __init__(self, id, mode=None, pull=None, value=None):
            self.id, self.v = id, 1 if mode == Pin.IN and pull == Pin.PULL_UP else 0

        def value(self, v=None):
            if v is None:
                return self.v
            self.v = v

        def init(self, mode=None, value=None):
            pass

    class PWM:
        def __init__(self, pin):
            self.pin, self.f, self.duty = pin, None, 0

        def freq(self, f):
            self.f = f

        def duty_u16(self, d):
            self.duty = d

    class I2S:
        TX, MONO = 1, 2

        def __init__(self, id, **kw):
            self.id, self.kw = id, kw

    m.Pin, m.PWM, m.I2S = Pin, PWM, I2S
    saved = sys.modules.get("machine"), sys.modules.pop("hw_pico", None)
    sys.modules["machine"] = m
    try:
        import hw_pico
        config.AUDIO = "pwm"
        hw = hw_pico.PicoHW()
        assert hw.key_pressed() is False
        hw.tone(True, 523)
        assert hw.pwm.f == 523 and hw.pwm.duty > 0 and hw.led.value() == 1
        hw.tone(False)
        assert hw.pwm.duty == 0 and hw.led.value() == 0
        hw.set_volume(100)
        hw.tone(True, 523)
        full = hw.pwm.duty
        hw.set_volume(50)                                      # changes mid-beep
        assert 0.2 * full < hw.pwm.duty < 0.3 * full, (full, hw.pwm.duty)   # squared curve: 50% -> ~25%
        hw.set_volume(0)
        assert hw.pwm.duty == 0
        hw.tone(False)

        config.AUDIO = "i2s"
        config.I2S_BCLK_PIN = config.I2S_DIN_PIN = None
        try:
            hw_pico.PicoHW()
            raise AssertionError("should refuse missing I2S pins")
        except ValueError:
            pass
        config.I2S_BCLK_PIN, config.I2S_DIN_PIN = 10, 9
        hw = hw_pico.PicoHW()
        kw = hw._i2s.kw
        assert (kw["sck"].id, kw["ws"].id, kw["sd"].id) == (10, 11, 9), kw   # LRC = BCLK + 1
        assert kw["rate"] == audio.RATE and kw["bits"] == 16
        assert hw._buf == hw._silence
        hw.tone(True, 784)
        assert hw._buf != hw._silence and len(hw._tones) == 1
        hw.tone(False)
        assert hw._buf == hw._silence

        def peak(buf):
            return max(abs(x) for x in struct.unpack("<%dh" % (len(buf) // 2), buf))

        hw.set_volume(100)
        hw.tone(True, 784)
        full = peak(hw._buf)
        assert abs(full - int(32767 * config.I2S_MAX_AMPLITUDE)) < 100, full   # the ceiling
        hw.set_volume(50)                                      # changes mid-beep
        assert 0.2 * full < peak(hw._buf) < 0.3 * full
        hw.set_volume(0)
        assert peak(hw._buf) == 0
        hw.tone(False)

        goat_engine(hw_pico, config)
    finally:
        config.AUDIO, config.I2S_BCLK_PIN, config.I2S_DIN_PIN = "pwm", None, None
        config.GOAT_FILE = "goat.raw"
        sys.modules.pop("hw_pico", None)
        if saved[0] is None:
            sys.modules.pop("machine", None)
        else:
            sys.modules["machine"] = saved[0]
    print("audio + pico hw ok")


async def tap(hw, ms):
    hw.set_virtual(True)
    await asyncio.sleep(ms / 1000)
    hw.set_virtual(False)


async def hints_and_goat():
    import tempfile
    import config

    def settings(app, **kw):
        return json.loads(app.handle("POST", "/settings", json.dumps(kw).encode())[2])

    html = os.path.join(HERE, "..", "firmware", "index.html")
    # the rules, through the API
    app = MorseApp(SimHW(verbose=False), html)
    st = settings(app, dash_ms=800, letter_ms=300)
    assert st["dash_ms"] == 800 and st["letter_ms"] == 800
    st = settings(app, clear_word_ms=1000)
    assert st["clear_word_ms"] == st["clear_letter_ms"] + 500
    st = settings(app, clear_letter_ms=3000)
    assert st["clear_letter_ms"] == 3000 and st["clear_word_ms"] == 3500
    st = settings(app, clear_letter_ms=50, clear_word_ms=99999)    # out-of-range values are clamped first
    assert st["clear_letter_ms"] == 1100 and st["clear_word_ms"] == 8000, st
    assert st["goat_ok"] is False and st["goat"] is False
    assert settings(app, goat=True)["goat"] is False               # no sample: can't turn it on

    # hints off: the timing still applies, the pitch steps don't
    hw = SimHW(verbose=False)
    app = MorseApp(hw, html)
    app.start()
    await asyncio.sleep(0.4)
    assert app.hints is True and json.loads(app.handle("GET", "/state", b"")[2])["hints"] is True
    settings(app, clear_letter_ms=1000, clear_word_ms=2000)

    async def hold(ms):
        q = asyncio.Queue()
        hw.listeners.append(q)
        await tap(hw, ms)
        await asyncio.sleep(0.5)
        hw.listeners.remove(q)
        out = []
        while not q.empty():
            e = q.get_nowait()
            if e["on"]:
                out.append(e["freq"])
        return out

    import scales
    cu = scales.cues(config.SCALE, config.TONE_HZ)
    app.dec.text = "ABC"
    assert (await hold(1200))[:3] == [650, cu[1], cu[2]]           # hints on: dot pitch, dash, backspace point
    assert app.dec.text == "AB"
    assert settings(app, hints=False)["hints"] is False
    got = await hold(1200)
    assert got == [650, cu[2], cu[0]], got                         # hints off: one steady tone, then only the answer chirp...
    assert app.dec.text == "A"                                     # ...and the backspace still happens
    app.dec.text = "HI THERE"
    got = await hold(2300)
    assert got == [650, cu[3], cu[2], cu[0]], got
    assert app.dec.text == "HI ", app.dec.text                     # and so does the word delete (2 s)

    # the cursor colour follows the held key, whether or not the pitch hints are on
    async def hold_stages(ms):
        seen = [json.loads(app.handle("GET", "/state", b"")[2])["hold"]]
        hw.set_virtual(True)
        for _ in range(ms // 100):
            await asyncio.sleep(0.1)
            seen.append(json.loads(app.handle("GET", "/state", b"")[2])["hold"])
        hw.set_virtual(False)
        await asyncio.sleep(0.4)
        seen.append(json.loads(app.handle("GET", "/state", b"")[2])["hold"])
        return seen
    app.dec.text = "HI THERE"
    st = await hold_stages(2400)
    assert st[0] == 0 and st[-1] == 0, st                          # idle before, back to idle after the release
    assert set(st) == {0, 1, 2, 3} and st == sorted(st[:-1]) + [0], st      # dot, dash, backspace point, delete point, in order
    settings(app, hints=True)
    app.dec.text = "AB"
    st = await hold_stages(1300)
    assert set(st) == {0, 1, 2} and st[-1] == 0, st                # hints on: same stages (delete point not reached)

    # goat mode: needs the sample; tone events say which sound to play, and how
    d = tempfile.mkdtemp()
    path = goat_files(d)
    hw = SimHW(verbose=False, goat_file=path)
    app = MorseApp(hw, html)
    app.start()
    await asyncio.sleep(0.4)
    st = json.loads(app.handle("GET", "/state", b"")[2])
    assert st["goat_ok"] is True and st["goat"] is False
    assert hw.goat_loops[0] == (400 / 22050, 700 / 22050) and all(hw.goat_loops)
    q = asyncio.Queue()
    hw.listeners.append(q)

    def events():
        out = []
        while not q.empty():
            out.append(q.get_nowait())
        return out

    await tap(hw, 100)
    await asyncio.sleep(0.2)
    assert [e.get("goat") for e in events()] == [False, False]
    assert settings(app, goat=True)["goat"] is True and hw.goat
    await tap(hw, 100)
    await asyncio.sleep(0.2)
    ev = events()
    assert [e["goat"] for e in ev] == [True, True] and [e["on"] for e in ev] == [True, False]
    assert ev[0]["loops"][0] == [400 / 22050, 700 / 22050] and ev[0]["stage"] == 0 and len(ev[0]["loops"]) == 4

    await tap(hw, 700)                                         # held past the dash point: the pitch hint is a ratio
    await asyncio.sleep(0.3)
    ev = events()
    assert [e["on"] for e in ev] == [True, True, False], ev
    assert ev[1]["freq"] == cu[1] and ev[1]["stage"] == 1 and ev[1]["goat"] is True     # the stage rides along, whatever the scale

    app.handle("POST", "/beep", b"{}")                         # plain speaker test: an ordinary beep
    await asyncio.sleep(0.7)
    ev = events()
    assert [e["on"] for e in ev] == [True, False] and not any(e.get("full") for e in ev)
    app.handle("POST", "/beep", json.dumps({"full": True}).encode())   # preview: the whole clip, no "off"
    await asyncio.sleep(0.3)
    ev = events()
    assert len(ev) == 1 and ev[0]["full"] is True and ev[0]["goat"] and ev[0]["stage"] == 0, ev
    assert [x for x in hw.log if x[1] == "goat_full"]
    assert settings(app, goat=False)["goat"] is False and not hw.goat
    app.handle("POST", "/beep", json.dumps({"full": True}).encode())   # goat off: just the sine beep
    await asyncio.sleep(0.7)
    ev = events()
    assert [e["on"] for e in ev] == [True, False] and not any(e.get("full") or e.get("goat") for e in ev)

    st, ct, body = app.handle("GET", "/goat.wav", b"")
    assert st.startswith("404")                                    # plain MorseApp doesn't serve it; the sim does
    from dev_server import SimApp
    sim = SimApp(hw, html)
    st, ct, body = sim.handle("GET", "/goat.wav", b"")
    assert st.startswith("200") and ct == "audio/wav" and len(body) == 44 + 1000 * 2    # header stripped
    import struct
    assert struct.unpack("<h", body[44:46])[0] == 5000
    st, ct, body = sim.handle("GET", "/goat.wav?stage=2", b"")                          # a pitch version
    assert st.startswith("200") and struct.unpack("<h", body[44:46])[0] == 15000

    config.GOAT_MODE = True                                        # starting state from config
    app2 = MorseApp(SimHW(verbose=False, goat_file=path), html)
    assert app2.goat is True
    config.GOAT_MODE = False
    # a sample with no pitch versions: the hint changes nothing the browser should act on
    d2 = tempfile.mkdtemp()
    hw3 = SimHW(verbose=False, goat_file=goat_files(d2, stages=(0,)))
    hw3.set_goat(True)
    q3 = asyncio.Queue()
    hw3.listeners.append(q3)
    hw3.tone(True)
    hw3.tone(True, 480)
    assert [q3.get_nowait()["stage"] for _ in range(2)] == [0, 0]
    assert SimApp(hw3, html).handle("GET", "/goat.wav?stage=1", b"")[0].startswith("204")
    print("hints + goat ok")


async def integration():
    hw = SimHW(verbose=False)
    app = MorseApp(hw, os.path.join(HERE, "..", "firmware", "index.html"))
    app.start()
    await asyncio.sleep(0.4)          # let the startup chirp finish

    # --- web API basics
    st, ct, body = app.handle("GET", "/", b"")
    assert st.startswith("200") and b"Morse Pi" in body
    st, ct, body = app.handle("GET", "/state", b"")
    assert json.loads(body)["sim"] is True
    # --- volume setting: applied to the hardware, clamped, junk ignored
    def vol(v):
        return json.loads(app.handle("POST", "/settings", json.dumps({"volume": v}).encode())[2])["volume"]
    assert vol(35) == 35 and hw.volume == 35
    assert vol(150) == 100 and vol(-5) == 0 and hw.volume == 0
    assert vol("loud") == 0 and vol(70) == 70
    assert app.handle("POST", "/send", b"{bad")[0].startswith("400")
    assert app.handle("GET", "/nope", b"")[0].startswith("404")

    # --- text -> morse through the "solenoid"; decoder must stay quiet meanwhile
    hw.log.clear()
    q = asyncio.Queue()
    hw.listeners.append(q)                                        # what the browser stream gets
    app.handle("POST", "/send", json.dumps({"text": "ET", "wpm": 20}).encode())
    for _ in range(300):
        await asyncio.sleep(0.02)
        if not app.tx_busy and not app.queue and hw.log:
            break
    await asyncio.sleep(0.6)
    sol = [(t, on) for t, k, on in hw.log if k == "sol"]
    assert len(sol) == 4, sol
    dot = (sol[1][0] - sol[0][0]) * 1000
    gap = (sol[2][0] - sol[1][0]) * 1000
    dash = (sol[3][0] - sol[2][0]) * 1000
    assert 45 < dot < 90 and 150 < gap < 220 and 150 < dash < 230, (dot, gap, dash)
    assert 2.4 < dash / dot < 3.8
    beeps = [on for t, k, on in hw.log if k == "tone"]
    assert beeps == [True, False, True, False], beeps             # beep follows contact
    evs = []
    while not q.empty():
        evs.append(q.get_nowait())
    assert [e["on"] for e in evs] == beeps and evs[0]["freq"] == 650, evs
    hw.listeners.remove(q)
    assert app.presses == 2, app.presses                          # key closures counted

    # --- text -> morse beeps even when nothing closes the key (no solenoid, no jumper)
    hw.no_contact = True
    n, p = len(hw.log), app.presses
    app.handle("POST", "/send", json.dumps({"text": "ET", "wpm": 20}).encode())
    await asyncio.sleep(0.9)
    tones = [(t, on) for t, k, on in hw.log[n:] if k == "tone"]
    assert [on for t, on in tones] == [True, False, True, False], tones
    assert 45 < (tones[1][0] - tones[0][0]) * 1000 < 90 and 150 < (tones[3][0] - tones[2][0]) * 1000 < 230
    assert app.presses == p and app.dec.text == ""
    hw.no_contact = False

    # --- solenoid trim changes the solenoid pulse but not the beep or the overall rhythm
    import config
    for trim in (30, -30):
        config.SOL_TRIM_MS = trim
        n = len(hw.log)
        app.handle("POST", "/send", json.dumps({"text": "E E", "wpm": 20}).encode())
        await asyncio.sleep(1.3)
        ev = hw.log[n:]
        s_on = [t for t, k, on in ev if k == "sol" and on]
        s_off = [t for t, k, on in ev if k == "sol" and not on]
        t_on = [t for t, k, on in ev if k == "tone" and on]
        t_off = [t for t, k, on in ev if k == "tone" and not on]
        assert len(s_on) == len(t_on) == 2, ev
        assert 45 < (t_off[0] - t_on[0]) * 1000 < 90, (trim, t_off[0] - t_on[0])
        assert abs((s_off[0] - s_on[0]) * 1000 - (60 + trim)) < 20, (trim, s_off[0] - s_on[0])
        assert abs((t_on[1] - t_on[0]) * 1000 - 480) < 40, (trim, t_on[1] - t_on[0])
    config.SOL_TRIM_MS = 0

    # --- direct speaker test works without touching the key input
    n, p = len(hw.log), app.presses
    assert app.handle("POST", "/beep", b"{}")[0].startswith("200")
    await asyncio.sleep(0.7)
    assert [on for t, k, on in hw.log[n:] if k == "tone"] == [True, False]
    assert app.presses == p and app.dec.text == ""
    assert app.dec.text == "" and app.dec.cur == "", "decoder heard our own solenoid"
    print("send ok  dot=%.0fms gap=%.0fms dash=%.0fms" % (dot, gap, dash))

    # --- key -> text
    app.handle("POST", "/settings", json.dumps({"dash_ms": 120, "letter_ms": 150, "word_ms": 360}).encode())
    u = 0.06
    for letter in ("...", "---", "..."):
        for s in letter:
            await tap(hw, 60 if s == "." else 180)
            await asyncio.sleep(u)
        await asyncio.sleep(u * 3)                                # 4u total -> letter gap
    await asyncio.sleep(u * 8)                                    # word gap
    await tap(hw, 60)
    await asyncio.sleep(u * 5)
    assert app.dec.text == "SOS E", repr(app.dec.text)
    print("receive ok   ->", repr(app.dec.text))

    # --- long presses
    await tap(hw, 2150)                                           # 2 s: backspace
    await asyncio.sleep(0.4)
    assert app.dec.text == "SOS ", repr(app.dec.text)
    q = asyncio.Queue()
    hw.listeners.append(q)
    await tap(hw, 3150)                                           # 3 s: delete the last word
    await asyncio.sleep(0.4)
    hw.listeners.remove(q)
    assert app.dec.text == "", repr(app.dec.text)
    assert app.dec.cur == ""
    freqs = []
    while not q.empty():
        e = q.get_nowait()
        if e["on"]:
            freqs.append(e["freq"])
    import scales
    c = scales.cues(config.SCALE, config.TONE_HZ)
    assert freqs[:4] == list(c), freqs                             # dot pitch, dash, 2 s, 3 s cues
    assert freqs[4:] == [c[3], c[2], c[0]], freqs                  # then the answer: back down to home
    print("hold-to-clear ok")

    # --- stop mid-message
    app.handle("POST", "/send", json.dumps({"text": "HELLO WORLD", "wpm": 20}).encode())
    await asyncio.sleep(0.3)
    assert app.tx_busy
    app.handle("POST", "/stop", b"{}")
    await asyncio.sleep(0.3)
    assert not app.tx_busy and not hw.sol_on
    print("stop ok")


def scale_checks():
    """scales.py, the Advanced-menu setting, and the /tones page."""
    import tempfile

    import config
    import scales
    from app import MorseApp
    from hw_sim import SimHW

    # every scale: dash below home but not a semitone (that is the start of Fur Elise), the later notes rise and stay in range
    assert scales.DEFAULT == "lydian_dominant" == config.SCALE and len(set(scales.ids())) == len(scales.SCALES) == 6
    for name, label, dash, back, word in scales.SCALES:
        assert -600 <= dash < 0 and dash != -100, name
        assert 0 < back < word <= 1400, name
        c = scales.cues(name, 650)
        assert c[0] == 650 and c[1] < 650 < c[2] < c[3] <= 650 * 2 ** (1400 / 1200) + 0.01, (name, c)
        assert 500 < c[1] and c[3] < 1500, (name, c)
    assert scales.cues("altered", 650) == (650, 579.08, 919.24, 1158.17)
    assert scales.cues("nonsense", 650) == scales.cues("lydian_dominant", 650)
    assert scales.cues("hirajoshi", 440)[3] == 880.0               # an octave is an octave
    assert scales.valid("whole_tone") and not scales.valid("x") and not scales.valid(None) and not scales.valid(5)

    # the page's menu offers exactly these, in this order, with the same names
    html = open(os.path.join(HERE, "..", "firmware", "index.html")).read()
    import re
    opts = re.findall(r'<option value="([a-z_]+)">([^<]+)</option>', html[html.index('id="scale"'):])
    assert opts[:len(scales.SCALES)] == [(n, l) for n, l, *_ in scales.SCALES], opts

    # the public site's copy of the pitch steps (the friend hears them on their own page) matches scales.py
    rj = open(os.path.join(HERE, "..", "site", "remote.js")).read()
    m = re.search(r"const CENTS = \{(.*?)\};", rj)
    got = {k: [int(x) for x in v.split(",")] for k, v in re.findall(r"(\w+): \[([-\d, ]+)\]", m.group(1))}
    assert got == {n: [d, b, w] for n, _l, d, b, w in scales.SCALES}, got
    assert "const ROOT = %d;" % config.TONE_HZ in rj

    # choosing one: validated, applied, saved and restored, reset puts the default back
    d = tempfile.mkdtemp()
    path = os.path.join(d, "settings.json")
    hw = SimHW(verbose=False)
    app = MorseApp(hw, "x", path)
    assert app.state()["scale"] == "lydian_dominant" and app._cues == scales.cues("lydian_dominant", config.TONE_HZ)
    app.handle("POST", "/settings", json.dumps({"scale": "altered"}).encode())
    assert app.state()["scale"] == "altered" and app._cues == scales.cues("altered", config.TONE_HZ)
    app.handle("POST", "/settings", json.dumps({"scale": "bogus"}).encode())
    app.handle("POST", "/settings", json.dumps({"scale": 7}).encode())
    assert app.state()["scale"] == "altered"                       # junk is ignored
    app._changed_at = 1
    app.clock = 10000
    asyncio.run(_save_once(app))
    again = MorseApp(SimHW(verbose=False), "x", path)
    assert again.scale == "altered" and again._cues[3] == scales.cues("altered", config.TONE_HZ)[3]
    app.handle("POST", "/settings", json.dumps({"reset": True}).encode())
    assert app.scale == "lydian_dominant" and not os.path.exists(path)
    # a hardware that caches tones is told to forget them
    seen = []
    hw.drop_tones = lambda: seen.append(1)
    app.handle("POST", "/settings", json.dumps({"scale": "whole_tone"}).encode())
    app.handle("POST", "/settings", json.dumps({"scale": "whole_tone"}).encode())
    assert seen == [1]                                             # once per change, not per message

    # /tones: served when the file is there, a 404 when it isn't
    fw = os.path.join(HERE, "..", "firmware")
    live = MorseApp(SimHW(verbose=False), os.path.join(fw, "index.html"))
    assert live.file_for("GET", "/tones") == os.path.join(fw, "tones.html")
    assert live.file_for("GET", "/tones/?x=1") == os.path.join(fw, "tones.html")
    assert live.file_for("POST", "/tones") is None and live.file_for("GET", "/") == os.path.join(fw, "index.html")
    st, ct, body = live.handle("GET", "/tones", b"")
    assert st.startswith("200") and ct.startswith("text/html") and b"Tone lab" in body
    gone = MorseApp(SimHW(verbose=False), os.path.join(d, "index.html"))
    assert gone.file_for("GET", "/tones") is None
    print("scales ok")


async def _save_once(app):
    app.start()
    await asyncio.sleep(0.8)
    for t in asyncio.all_tasks():
        if t is not asyncio.current_task():
            t.cancel()


async def guard_checks():
    """guard.py: feeds the watchdog while the key loop lives, restarts when it stops or memory runs out."""
    import tempfile
    from guard import Guard, STUCK_TICKS
    from hw_sim import SimHW
    log = os.path.join(tempfile.mkdtemp(), "crash.txt")

    class Wdt:
        fed = 0

        def feed(self):
            self.fed += 1

    resets = []
    hw = SimHW(verbose=False)
    app = MorseApp(hw, "x")
    app.start()
    g = Guard(app, wdt=Wdt(), reset=lambda: resets.append(1), log_path=log)
    assert app.handle("GET", "/mem", b"")[0] == "200 OK"
    assert "last restart reason: none" in app.handle("GET", "/mem", b"")[2].decode()
    for _ in range(STUCK_TICKS + 3):                    # a healthy box: the watchdog is fed, no restart
        await asyncio.sleep(0.02)
        assert g.tick()
    assert g.wdt.fed == STUCK_TICKS + 3 and not resets and not os.path.exists(log)
    assert app.is_idle()
    app.tx_busy = True
    assert not app.is_idle()
    app.tx_busy = False

    dead = MorseApp(SimHW(verbose=False), "x")          # never started: its key loop never ticks
    dead.hw.solenoid(True)
    g2 = Guard(dead, wdt=Wdt(), reset=lambda: resets.append(2), log_path=log)
    seen = []
    while not seen or seen[-1]:                         # run() stops at the first False, so does this
        seen.append(g2.tick())
        assert len(seen) <= STUCK_TICKS + 2
    assert len(seen) == STUCK_TICKS + 1 and resets == [2], (seen, resets)
    assert g2.wdt.fed == STUCK_TICKS                    # the tick that gave up did not feed it
    assert not dead.hw.sol_on                           # tap released before the restart
    assert "key loop stopped" in open(log).read()
    g3 = Guard(app, reset=lambda: resets.append(3), log_path=log)   # next boot reads why
    assert "key loop stopped" in app.handle("GET", "/mem", b"")[2].decode()

    g3.on_exception(None, {"exception": ValueError("x")})           # logged, but no restart
    assert resets == [2] and "task error" in open(log).read()
    g3.on_exception(None, {"exception": MemoryError()})            # out of memory: restart
    assert resets == [2, 3] and "out of memory" in open(log).read()
    # a web request that runs out of memory: first is a blip, a second soon after restarts the box
    app_m = MorseApp(SimHW(verbose=False), "x")
    g4 = Guard(app_m, reset=lambda: resets.append(4), log_path=log)
    status, ctype, body = app_m.out_of_memory()
    assert status.startswith("503") and resets == [2, 3]
    app_m.out_of_memory()
    assert resets == [2, 3, 4] and "out of memory 2 times" in open(log).read()
    g5 = Guard(MorseApp(SimHW(verbose=False), "x"), reset=lambda: resets.append(5), log_path=log)
    g5.note_oom()
    g5.ticks = 100                                      # a minute and more later: counts afresh
    g5.note_oom()
    assert resets == [2, 3, 4]
    import gc
    from guard import biggest_block
    assert biggest_block() == -1 and "biggest_block=-1" in g3.report()      # PC: can't tell
    gc.mem_free = lambda: 1 << 20                       # pretend we're on a Pico with lots of memory
    try:
        assert biggest_block() == 131072
        text = g3.report()                              # report() is what records the lowest value
        assert "biggest_block=131072" in text and g3.min_block == 131072 and "lowest_block=131072" in text
    finally:
        del gc.mem_free
    m1 = os.path.getmtime(log)
    g3._write_log(open(log).read())                     # same text again: file is left alone
    g3._write_log("x" * 500)
    assert os.path.getmtime(log) >= m1 and len(open(log).read()) == 200
    print("guard ok")


async def link_checks():
    """The USB serial link, the remote key (serial only) and the solenoid's overheat limit."""
    import config
    import link
    from hw_sim import SimHW

    class IO:                                   # stands in for the USB port
        def __init__(self):
            self.inp, self.out = "", []

        def read(self):
            c, self.inp = self.inp, ""
            return c

        def write(self, t):
            self.out.append(t)

        def lines(self):
            return [json.loads(l) for t in self.out for l in t.split("\n") if l.strip()]

    def ask(i, m, p, b=None):
        d = {"i": i, "m": m, "p": p}
        if b is not None:
            d["b"] = b
        return json.dumps(d) + "\n"

    old = config.SOL_MAX_ON_MS, config.SOL_COOLDOWN_MS
    config.SOL_MAX_ON_MS, config.SOL_COOLDOWN_MS = 600, 700
    try:
        hw = SimHW(verbose=False)
        app = MorseApp(hw, "x")
        app.start()
        io = IO()
        ln = link.start(app, io)
        await asyncio.sleep(0.1)
        assert io.out == [] and app._link is None           # silent until the computer speaks
        assert app.handle("POST", "/rkey", b'{"down":true}')[0].startswith("403") and not hw.sol_on   # not over wifi
        assert app.handle("POST", "/rkey", b'{"down":true}', True)[0].startswith("200") and hw.sol_on
        app.handle("POST", "/rkey", b'{"down":false}', True)
        await asyncio.sleep(0.1)
        app.dec.clear_all()

        io.inp = "boot noise\nnot json {\n" + json.dumps({"ping": 1}) + "\n"
        await asyncio.sleep(0.1)
        got = io.lines()
        assert got[0] == {"ev": "hello", "v": 1} and got[1]["ev"] == "s" and got[1]["d"]["link"] is True, got
        io.out.clear()
        io.inp = json.dumps({"hello": 1}) + "\n"                # a new session while the old one never closed: answered again
        await asyncio.sleep(0.1)
        assert [x for x in io.lines() if x.get("ev") == "hello"] and any(x.get("ev") == "s" for x in io.lines())
        io.out.clear()

        io.inp = ask(7, "GET", "/state")
        await asyncio.sleep(0.1)
        r = [x for x in io.lines() if "i" in x]
        assert r == [dict(i=7, c=200, b=r[0]["b"])] and r[0]["b"]["rkey"] is False and r[0]["b"]["hot"] == 0
        io.out.clear()

        io.inp = ask(8, "POST", "/send", {"text": "E", "wpm": 20}) + ask(9, "GET", "/nope")
        await asyncio.sleep(0.05)
        assert {x["i"]: x["c"] for x in io.lines() if "i" in x} == {8: 200, 9: 404}
        await asyncio.sleep(0.4)
        evs = [x for x in io.lines() if "ev" in x]
        assert any(x["ev"] == "e" for x in evs) and any(x["ev"] == "s" for x in evs)    # sending is pushed
        io.out.clear()

        # remote key: a dot, then a dash, read by the decoder as if a person tapped
        for ms in (60, 450):
            io.inp = ask(10, "POST", "/rkey", {"down": True})
            await asyncio.sleep(ms / 1000)
            assert hw.sol_on and app.rkey
            io.inp = ask(11, "POST", "/rkey", {"down": False})
            await asyncio.sleep(0.25)
            assert not hw.sol_on and not app.rkey
        assert app.dec.cur == ".-", app.dec.cur
        io.inp = ask(12, "POST", "/clear", {"what": "letter"})
        await asyncio.sleep(0.05)
        assert app.dec.cur == ""
        app.dec.text = "HI THERE"
        io.inp = ask(13, "POST", "/clear", {"what": "letter"})
        await asyncio.sleep(0.05)
        assert app.dec.text == "HI THER"
        io.out.clear()

        # held too long: let go by itself, then cooling down
        io.inp = ask(14, "POST", "/rkey", {"down": True})
        await asyncio.sleep(0.9)
        assert not hw.sol_on and not app.rkey and app.clock < app.hot_until
        st = [x for x in io.lines() if x.get("ev") == "s"][-1]["d"]
        assert st["hot"] > 0 and st["rkey"] is False, st
        io.inp = ask(15, "POST", "/rkey", {"down": False}) + ask(16, "POST", "/rkey", {"down": True})
        await asyncio.sleep(0.1)
        assert not hw.sol_on and not app.rkey                # refused while hot
        io.inp = ask(17, "POST", "/send", {"text": "E"})
        await asyncio.sleep(0.1)
        assert app.queue == [] and not app.tx_busy and not hw.sol_on
        io.inp = ask(18, "POST", "/rkey", {"down": False})
        await asyncio.sleep(0.8)                             # cooled
        assert app.state()["hot"] == 0
        io.inp = ask(19, "POST", "/rkey", {"down": True})
        await asyncio.sleep(0.1)
        assert hw.sol_on
        io.inp = ask(20, "POST", "/rkey", {"down": False})
        await asyncio.sleep(0.2)

        # a message sent normally still works, and never trips the limit
        app.handle("POST", "/send", json.dumps({"text": "SOS", "wpm": 20}).encode())
        await asyncio.sleep(0.5)
        assert app.tx_busy
        await asyncio.sleep(2.0)
        assert not app.tx_busy and app.clock >= app.hot_until

        # the computer goes quiet while the key is down: it is let go, and the link closes
        io.inp = ask(21, "POST", "/rkey", {"down": True})
        await asyncio.sleep(0.1)
        assert hw.sol_on
        app.clock += link.IDLE_MS + 10           # pretend the pings stopped
        await asyncio.sleep(0.2)
        assert app._link is None and not hw.sol_on and not app.rkey
        n = len(io.out)
        app._push_state()
        assert len(io.out) == n                              # nothing written to a port nobody is reading
    finally:
        config.SOL_MAX_ON_MS, config.SOL_COOLDOWN_MS = old
    print("link ok")


async def short_taps():
    """A remote tap shorter than the key takes to close must still register: the solenoid stays on until the contact is seen."""
    import time
    import config

    class SlowKey(SimHW):                       # the contact only closes 25 ms after the solenoid comes on, as a real key does
        t_on = 0.0

        def solenoid(self, on):
            if on and not self.sol_on:
                self.t_on = time.monotonic()
            super().solenoid(on)

        def key_pressed(self):
            return self.virtual or (self.sol_on and not self.no_contact and time.monotonic() - self.t_on >= 0.025)

    hw = SlowKey(verbose=False)
    app = MorseApp(hw, "x")
    app.start()
    await asyncio.sleep(0.1)

    async def tap(ms, gap=0.15):
        app._rkey(True)
        await asyncio.sleep(ms / 1000)
        app._rkey(False)
        await asyncio.sleep(gap)

    await tap(3, 0.4)                                       # far shorter than the contact needs
    assert app.dec.cur == "." and not hw.sol_on and not app.rkey and not app._rk_hold, (app.dec.cur, hw.sol_on)
    await tap(3)
    await tap(3)
    assert app.dec.cur == "...", app.dec.cur                # three quick taps, three dots
    await tap(450, 0.3)
    assert app.dec.cur == "...-" and not hw.sol_on, app.dec.cur       # a long press is left alone
    t0 = time.monotonic()
    await tap(80, 0.1)
    assert app.dec.cur == "...-." and not hw.sol_on
    held = [t for t, k, on in hw.log if k == "sol"]
    assert 0.06 < held[-1] - held[-2] < 0.14, held[-2:]     # about as long as asked: nothing stretched an ordinary tap
    app.dec.clear_all()

    hw.no_contact = True                                    # a key that never closes: let go after RKEY_WAIT_MS, not never
    app._rkey(True)
    await asyncio.sleep(0.003)
    app._rkey(False)
    await asyncio.sleep(0.1)
    assert hw.sol_on and app._rk_hold
    await asyncio.sleep(config.RKEY_WAIT_MS / 1000 + 0.15)
    assert not hw.sol_on and not app._rk_hold and app.dec.cur == ""
    hw.no_contact = False

    app._rkey(True)                                         # a second tap while a release is held back carries on, and ends cleanly
    await asyncio.sleep(0.003)
    app._rkey(False)
    await asyncio.sleep(0.01)
    app._rkey(True)
    await asyncio.sleep(0.003)
    app._rkey(False)
    await asyncio.sleep(0.4)
    assert not hw.sol_on and not app.rkey and not app._rk_hold and app.dec.cur in (".", ".."), app.dec.cur
    print("short taps ok")


if __name__ == "__main__":
    test_encode()
    test_roundtrip()
    test_clear_rules()
    test_timing_rules()
    test_novice_taps()
    test_timing_and_log()
    test_goat_tool()
    test_audio_and_pico_hw()
    scale_checks()
    asyncio.run(tx_clock())
    asyncio.run(live_feed())
    asyncio.run(saved_settings())
    asyncio.run(integration())
    asyncio.run(hints_and_goat())
    asyncio.run(guard_checks())
    asyncio.run(link_checks())
    asyncio.run(short_taps())
    print("ALL OK")
