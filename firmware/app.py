"""Clackbox core: key listener + decoder, text-to-Morse sender, tiny JSON API.

Hardware-agnostic. `hw` is anything with:
    key_pressed() -> bool        key contact closed?
    solenoid(on)                 tap the key
    tone(on, freq=None, stage=None)    speaker on/off (stage: which hold-cue note this is, for goat mode)
Key -> text beeps from the key contact. Text -> Morse beeps straight from the sender
(config.TX_BEEP_DIRECT), or from the key contact if that is switched off.
"""
import json
import time

try:
    import asyncio
except ImportError:  # old MicroPython
    import uasyncio as asyncio

import config
import morse
import scales

try:
    _ticks, _diff = time.ticks_ms, time.ticks_diff
except AttributeError:  # CPython
    def _ticks():
        return int(time.monotonic() * 1000)

    def _diff(a, b):
        return a - b


async def sleep_ms(ms):
    await asyncio.sleep(ms / 1000)


def _wpm(value, default):
    try:
        return max(3, min(30, int(value)))
    except (TypeError, ValueError):
        return default


def _ms(value, lo, hi):
    """Clamp a milliseconds setting; None (not supplied) or junk stays None."""
    try:
        return max(lo, min(hi, int(value)))
    except (TypeError, ValueError):
        return None


_SSE_HEAD = (b"HTTP/1.0 200 OK\r\nContent-Type: text/event-stream\r\nCache-Control: no-store\r\n"
             b"Connection: close\r\n\r\nretry: 1000\n\n")


class _Feed:
    """What one open page is waiting to hear. Anything put() here is written out straight away."""

    def __init__(self):
        self.buf = []
        self.ev = asyncio.Event()
        self.closing = False

    def put(self, text):
        if len(self.buf) < 100:
            self.buf.append(text)
        self.ev.set()


def _nodelay(writer):
    """Send each small event the moment it's written instead of waiting for the last one to be acknowledged."""
    try:
        sock = writer.get_extra_info("socket")
    except Exception:
        sock = None
    sock = sock or getattr(writer, "s", None)
    try:
        sock.setsockopt(6, 1, 1)            # IPPROTO_TCP, TCP_NODELAY
    except Exception:
        pass


class MorseApp:
    def __init__(self, hw, html_path="index.html", settings_path=None):
        self.hw = hw
        self.html_path = html_path
        self.settings_path = settings_path      # where the page's settings are kept across power-ups (None: don't)
        self.tx_wpm = _wpm(config.TX_WPM, 10)
        self.dec = morse.Decoder(config.RX_DASH_MS, config.RX_LETTER_MS, config.RX_WORD_MS,
                                 config.CLEAR_LETTER_MS, config.CLEAR_WORD_MS)
        self.volume = max(0, min(100, int(config.VOLUME)))
        if hasattr(hw, "set_volume"):
            hw.set_volume(self.volume)
        self.hints = bool(config.HOLD_CUES)     # pitch steps while the key is held
        self.goat = False
        if getattr(hw, "goat_ok", False):
            self.goat = bool(config.GOAT_MODE)
            hw.set_goat(self.goat)
        self._cue = 0               # which pitch the held key is currently sounding
        self.scale = config.SCALE if scales.valid(config.SCALE) else scales.DEFAULT
        self._cues = scales.cues(self.scale, config.TONE_HZ)     # dot, dash, backspace, delete-word pitches
        self.queue = []
        self.tx_text = ""
        self.tx_pos = 0
        self.tx_busy = False
        self.tx_t0 = 0              # when the current message started, and the dot length it uses:
        self.tx_unit = 0            # the page follows along from these between its polls
        self.presses = 0            # key closures seen since power-up (wiring diagnostic)
        self.clock = 0              # ms since start, immune to ticks wrap-around
        self.guard_until = 0        # ignore the key until this clock value
        self._cancel = False
        self.streams = {"/stream": self.stream}     # paths that stay open (see server.py)
        self._feed = None           # the one page listening to /stream, if any
        self._sig_last = None
        self._saved = None          # the settings file as last written or read
        self._changed_at = None     # when a setting last changed and hasn't been saved yet
        self.beat = 0               # ticks up every pass of the key loop; guard.py checks it is still going
        self.key_down = False       # debounced key state, so housekeeping can wait for quiet moments
        self.hold = 0               # 0 dot, 1 dash, 2 backspace, 3 delete-word: how far the held key has got
        self.rkey = False           # the remote key (serial link only) is holding the solenoid down
        self._rk_hold = False       # the remote key was let go before the key contact was seen: the solenoid stays on until it is
        self._edge_at = 0           # when the debounced key contact last changed
        self._remote = False        # the key contact is closing because of the remote key: count it as a person tapping
        self._rk_off = 0
        self.sol_since = None       # when the solenoid went on, for the overheat limit
        self.hot_until = 0          # while clock < this the solenoid is cooling down and refuses to move
        self._link = None           # the serial link, if a computer is talking to the box over USB
        self.status_fn = None       # guard.py's report, shown at /mem
        self.oom_fn = None          # guard.py's note_oom: called when a request runs out of memory
        self._load_settings()

    def start(self):
        if hasattr(self.hw, "run"):         # I2S audio streaming task (Pico only)
            asyncio.create_task(self.hw.run())
        asyncio.create_task(self._key_loop())
        asyncio.create_task(self._tx_loop())
        asyncio.create_task(self._feed_loop())
        asyncio.create_task(self._save_loop())
        asyncio.create_task(self._feedback(((523, 90), (784, 140))))  # "ready" chirp

    # ---- receive side -------------------------------------------------------
    async def _key_loop(self):
        hw, dec = self.hw, self.dec
        last = _ticks()
        stable = False
        cand = False
        cand_since = 0
        while True:
            self.beat += 1
            now = _ticks()
            self.clock += _diff(now, last)
            last = now
            if self.sol_since is not None and self.clock - self.sol_since >= config.SOL_MAX_ON_MS:
                self._overheat()
            if self._remote and not self.rkey and not self._rk_hold and not stable and self.clock - self._rk_off > 250:
                self._remote = False
            raw = hw.key_pressed()
            if raw != cand:
                cand = raw
                cand_since = self.clock
            if cand != stable and self.clock - cand_since >= config.DEBOUNCE_MS:
                stable = cand
                self.key_down = stable
                self._edge_at = self.clock
                if not (self.tx_busy and config.TX_BEEP_DIRECT):
                    hw.tone(stable)         # beep follows the key contact
                self._on_edge(stable)
            if self._rk_hold and (self.sol_since is None or (stable and self.clock - self._edge_at >= config.RKEY_MIN_MS)
                                  or self.clock - self.sol_since >= config.RKEY_WAIT_MS):
                self._rk_hold = False       # the tap has been seen (or the contact never came): now let go
                self._rk_off = self.clock
                self._sol(False)
            if stable and dec.down_at is not None:
                held = self.clock - dec.down_at
                stage = (3 if held >= dec.clear_word_ms else 2 if held >= dec.clear_letter_ms
                         else 1 if held > dec.dash_ms else 0)
                self.hold = stage               # what a release would do: the page's cursor colour shows it
                if self.hints and stage != self._cue:       # and so do the pitch steps
                    self._cue = stage
                    hw.tone(True, self._cues[stage], stage)
            elif self.hold:
                self.hold = 0
            if not self.tx_busy and self.clock >= self.guard_until:
                dec.tick(self.clock)
            await sleep_ms(2)

    def _sol(self, on):
        """The one way to move the solenoid: it refuses while cooling down, and the key loop lets go after SOL_MAX_ON_MS."""
        if on:
            if self.clock < self.hot_until:
                return False
            if self.sol_since is None:
                self.sol_since = self.clock
        else:
            self.sol_since = None
        self.hw.solenoid(on)
        return True

    def _overheat(self):
        self.hw.solenoid(False)
        self.sol_since = None
        self.hot_until = self.clock + config.SOL_COOLDOWN_MS
        if self.rkey or self._rk_hold:
            self.rkey = self._rk_hold = False
            self._rk_off = self.clock
        self.queue = []
        self._cancel = True
        self._push_state()

    def _rkey(self, down):
        """The remote key: a person far away tapping this box's key by way of the solenoid."""
        if down:
            if self.tx_busy or self.rkey or self.clock < self.hot_until:
                return
            self._remote = True
            if self._sol(True):
                self.rkey = True
                self._rk_hold = False       # a quick second tap carries on from a release that was being held back
        elif self.rkey:
            self.rkey = False
            self._rk_off = self.clock
            if self.key_down and self.clock - self._edge_at >= config.RKEY_MIN_MS:
                self._sol(False)
            else:                           # a tap shorter than the key takes to close would move the solenoid and register nothing:
                self._rk_hold = True        # keep it on until the contact is seen (or RKEY_WAIT_MS passes), then the key loop lets go

    def is_idle(self):
        """Nothing is beeping, tapping or being keyed: a safe moment for memory cleanup."""
        return not (self.tx_busy or self.key_down or getattr(self.hw, "_on", False))

    def _on_edge(self, pressed):
        if pressed:
            self.presses += 1
            self._cue = 0
        if (self.tx_busy or self.clock < self.guard_until) and not self._remote:
            return                  # that was us tapping, not a human (a remote key press counts as one)
        if pressed:
            self.dec.press(self.clock)
        else:
            ev = self.dec.release(self.clock)
            c = self._cues              # on release the pitches come back down to home: the hold was the tension, this is the answer
            if ev == "clear_letter":
                asyncio.create_task(self._feedback(((c[2], 70), (c[0], 120))))
            elif ev == "clear_word":
                asyncio.create_task(self._feedback(((c[3], 70), (c[2], 70), (c[0], 160))))

    async def _feedback(self, notes):
        for freq, ms in notes:
            self.hw.tone(True, freq)
            await sleep_ms(ms)
            self.hw.tone(False)
            await sleep_ms(40)

    # ---- send side ----------------------------------------------------------
    async def _tx_loop(self):
        hw = self.hw
        while True:
            if not self.queue:
                await sleep_ms(10)
                continue
            if self.rkey or self._rk_hold or self.clock < self.hot_until:
                if self.clock < self.hot_until:
                    self.queue = []
                await sleep_ms(10)
                continue
            text = self.queue.pop(0)
            self.tx_text, self.tx_pos = text, 0
            self.tx_busy, self._cancel = True, False
            self.dec.reset_timing()
            unit = morse.unit_ms(self.tx_wpm)
            self.tx_unit, self.tx_t0 = unit, _ticks()
            ideal = 0                               # where the message should be by now, ms from its start
            direct = config.TX_BEEP_DIRECT
            self._push_state()                      # the page learns the message has started...
            try:
                for k, (on, units, idx) in enumerate(morse.encode(text)):
                    if self._cancel:
                        break
                    self.tx_pos = idx
                    self._push_tx(k, idx, on)       # ...and then each dot, dash and gap as it begins
                    d = units * unit
                    ideal += d
                    if on:
                        # Solenoid pulse is d + trim; the beep (if direct) is exactly d.
                        t = max(10, d + config.SOL_TRIM_MS)
                        if not self._sol(True):         # cooling down
                            break
                        if direct:
                            hw.tone(True)
                        if t <= d:
                            await sleep_ms(t)
                            self._sol(False)
                            await sleep_ms(d - t)
                            if direct:
                                hw.tone(False)
                        else:
                            await sleep_ms(d)
                            if direct:
                                hw.tone(False)
                            await sleep_ms(t - d)
                            self._sol(False)
                    else:
                        # Each wait overshoots a little; a gap waits until the ideal time instead of for a fixed
                        # length, so the overshoots never add up and the message ends when it should.
                        await sleep_ms(max(10, ideal - _diff(_ticks(), self.tx_t0)))
            finally:
                self._sol(False)
                if direct:
                    hw.tone(False)
                self.tx_pos = len(text)
                self.dec.reset_timing()
                self.guard_until = self.clock + 400   # let the key settle
                self.tx_busy = False
                self._push_state()

    # ---- live feed to the open page (Server-Sent Events) ----------------------
    def _sig(self):
        d = self.dec
        return (d.text, d.cur, self.tx_busy, self.tx_text, len(self.queue), None if self.tx_busy else self.presses, self.tx_wpm,
                self.volume, d.dash_ms, d.letter_ms, d.word_ms, d.clear_letter_ms, d.clear_word_ms,
                self.hints, self.goat, self.hold, self.rkey, self.clock < self.hot_until, self._link is not None, len(d.log), d.log[-1] if d.log else None)

    def _push_state(self):
        f, ln = self._feed, self._link
        if f or ln:
            self._sig_last = self._sig()
            text = json.dumps(self.state())
            if f:
                f.put("event: s\ndata: " + text + "\n\n")
            if ln:
                ln.send('{"ev":"s","d":' + text + '}')

    def _push_tx(self, k, idx, on):
        f, ln = self._feed, self._link
        if f or ln:
            ev = "[%d,%d,%d,%d]" % (k, idx, 1 if on else 0, _diff(_ticks(), self.tx_t0))
            if f:
                f.put("event: e\ndata: " + ev + "\n\n")
            if ln:
                ln.send('{"ev":"e","d":' + ev + '}')

    async def _feed_loop(self):
        """While a page is listening: send the whole state whenever anything in it changes, and a keep-alive."""
        quiet = 0
        while True:
            await sleep_ms(25)
            f = self._feed
            if not (f or self._link):
                continue
            if self._sig() != self._sig_last:
                self._push_state()
                quiet = 0
            quiet += 1
            if quiet >= 400:                    # every ~10 s of nothing, so the connection isn't thought dead
                quiet = 0
                if f:
                    f.put(": keep-alive\n\n")

    async def stream(self, writer):
        """GET /stream: one page at a time. A newer page takes over and the older one is told to stop asking."""
        old = self._feed
        if old:
            old.closing = True
            old.put("event: bye\ndata: 1\n\n")
        feed = self._feed = _Feed()
        try:
            _nodelay(writer)
            writer.write(_SSE_HEAD)
            self._push_state()
            while True:
                await feed.ev.wait()
                feed.ev.clear()
                out, feed.buf = "".join(feed.buf), []
                if out:
                    writer.write(out.encode())
                    await writer.drain()
                if feed.closing:
                    break
        except Exception:
            pass                                # the page went away
        finally:
            if self._feed is feed:
                self._feed = None

    # ---- web API ------------------------------------------------------------
    def state(self):
        return {
            "rx": self.dec.text,
            "pending": self.dec.cur,
            "tx": {"busy": self.tx_busy, "text": self.tx_text,
                   "pos": self.tx_pos, "queued": len(self.queue), "unit": self.tx_unit,
                   "ms": _diff(_ticks(), self.tx_t0) if self.tx_busy else 0},
            "tx_wpm": self.tx_wpm,
            "volume": self.volume,
            "dash_ms": self.dec.dash_ms,
            "letter_ms": self.dec.letter_ms,
            "word_ms": self.dec.word_ms,
            "clear_letter_ms": self.dec.clear_letter_ms,
            "clear_word_ms": self.dec.clear_word_ms,
            "hints": self.hints,
            "hold": self.hold,
            "rkey": self.rkey,
            "hot": max(0, self.hot_until - self.clock),
            "link": self._link is not None,
            "scale": self.scale,
            "goat": self.goat,
            "goat_ok": bool(getattr(self.hw, "goat_ok", False)),
            "taps": [list(t) for t in self.dec.log],
            "sim": bool(getattr(self.hw, "sim", False)),
            "loopback": bool(config.LOOPBACK),
            "presses": self.presses,
        }

    def out_of_memory(self):
        """A request couldn't get memory. Free what we can and tell guard.py, which restarts the box if it keeps happening."""
        try:
            import gc
            gc.collect()
        except ImportError:
            pass
        if self.oom_fn:
            self.oom_fn()
        return "503 Service Unavailable", "text/plain", b"out of memory, try again"

    def _json(self, obj, status="200 OK"):
        return status, "application/json", json.dumps(obj).encode()

    # ---- settings (kept on the box, so they're the same from any phone) --------
    def _apply_settings(self, data):
        if "tx_wpm" in data:
            self.tx_wpm = _wpm(data["tx_wpm"], self.tx_wpm)
        vol = _ms(data.get("volume"), 0, 100)
        if vol is not None:
            self.volume = vol
            if hasattr(self.hw, "set_volume"):
                self.hw.set_volume(vol)
        if "hints" in data:
            self.hints = bool(data["hints"])
        if scales.valid(data.get("scale")) and data["scale"] != self.scale:
            self.scale = data["scale"]
            self._cues = scales.cues(self.scale, config.TONE_HZ)
            if hasattr(self.hw, "drop_tones"):
                self.hw.drop_tones()                # the cached tone buffers were for the old notes
        if "goat" in data and getattr(self.hw, "goat_ok", False):
            self.goat = bool(data["goat"])
            self.hw.set_goat(self.goat)
        self.dec.set_timing(
            _ms(data.get("dash_ms"), 100, 1000),
            _ms(data.get("letter_ms"), 200, 3000),
            _ms(data.get("word_ms"), 500, 6000),
            _ms(data.get("clear_letter_ms"), 500, 5000),
            _ms(data.get("clear_word_ms"), 1000, 8000))
        self._changed_at = self.clock if self.clock else 1

    def _settings_json(self):
        d = self.dec
        return json.dumps({"tx_wpm": self.tx_wpm, "volume": self.volume, "hints": self.hints, "scale": self.scale, "goat": self.goat,
                           "dash_ms": d.dash_ms, "letter_ms": d.letter_ms, "word_ms": d.word_ms,
                           "clear_letter_ms": d.clear_letter_ms, "clear_word_ms": d.clear_word_ms})

    def _load_settings(self):
        self._saved = self._settings_json()         # what config.py gave us
        if not self.settings_path:
            return
        try:
            with open(self.settings_path) as f:
                text = f.read()
            self._apply_settings(json.loads(text))
            self._saved = self._settings_json()
        except Exception:
            pass                                    # no file yet, or an unreadable one: keep the defaults
        self._changed_at = None

    def _reset_settings(self):
        """Back to what config.py says, and forget the saved file."""
        d = self.dec
        self.tx_wpm = _wpm(config.TX_WPM, 10)
        d.dash_ms, d.letter_ms, d.word_ms = config.RX_DASH_MS, config.RX_LETTER_MS, config.RX_WORD_MS
        d.clear_letter_ms, d.clear_word_ms = config.CLEAR_LETTER_MS, config.CLEAR_WORD_MS
        d._order()
        self._apply_settings({"volume": config.VOLUME, "hints": bool(config.HOLD_CUES),
                              "scale": config.SCALE if scales.valid(config.SCALE) else scales.DEFAULT,
                              "goat": bool(config.GOAT_MODE)})
        self._changed_at = None
        if self.settings_path:
            try:
                import os
                os.remove(self.settings_path)
            except Exception:
                pass
            self._saved = None

    async def _save_loop(self):
        """Write the settings to flash a couple of seconds after the last change, not on every slider tick."""
        while True:
            await sleep_ms(500)
            if self._changed_at is None or self.clock - self._changed_at < 2000:
                continue
            self._changed_at = None
            if not self.settings_path:
                continue
            text = self._settings_json()
            if text == self._saved:
                continue
            try:
                import os
                with open(self.settings_path + ".tmp", "w") as f:
                    f.write(text)
                try:
                    os.remove(self.settings_path)
                except OSError:
                    pass
                os.rename(self.settings_path + ".tmp", self.settings_path)   # never leaves a half-written file
                self._saved = text
            except Exception as e:
                print("couldn't save settings:", e)

    def _tones_path(self):
        p = self.html_path
        return p[:max(p.rfind("/"), p.rfind("\\")) + 1] + "tones.html"

    def file_for(self, method, path):
        """The server sends the pages themselves, in pieces (see server.py), instead of through handle()."""
        if method != "GET":
            return None
        path = path.split("?")[0]
        if path == "/":
            return self.html_path
        if path in ("/tones", "/tones/"):       # the easter egg: the scale lab
            try:
                import os
                os.stat(self._tones_path())
                return self._tones_path()
            except OSError:
                return None                     # not on the box: handle() answers 404
        return None

    def handle(self, method, path, body, link=False):
        """-> (status, content_type, payload_bytes). link: the request came over the USB serial link, not the network."""
        path = path.split("?")[0]
        try:
            if method == "GET":
                if path == "/":
                    with open(self.html_path, "rb") as f:
                        return "200 OK", "text/html; charset=utf-8", f.read()
                if path in ("/tones", "/tones/"):
                    with open(self._tones_path(), "rb") as f:
                        return "200 OK", "text/html; charset=utf-8", f.read()
                if path == "/state":
                    return self._json(self.state())
                if path == "/mem":      # for diagnosing crashes: free memory and why the box last restarted
                    return "200 OK", "text/plain", (self.status_fn() if self.status_fn else "no guard").encode()
                if path == "/favicon.ico":
                    return "204 No Content", "text/plain", b""
            elif method == "POST":
                data = json.loads(body.decode()) if body else {}
                if path == "/send":
                    text = str(data.get("text", ""))[:300]
                    if "wpm" in data:
                        self.tx_wpm = _wpm(data["wpm"], self.tx_wpm)
                        self._changed_at = self.clock if self.clock else 1
                    if morse.encode(text) and len(self.queue) < 5 and self.clock >= self.hot_until:
                        self.queue.append(text)
                elif path == "/stop":
                    self.queue = []
                    self._cancel = True
                elif path == "/clear":
                    if data.get("what") == "word":
                        self.dec.clear_word()
                    elif data.get("what") == "letter":
                        self.dec.clear_letter()
                        self.dec.up_at = self.clock         # as when the key does it: the word-pause clock starts again
                    else:
                        self.dec.clear_all()
                elif path == "/settings":
                    if data.get("reset"):
                        self._reset_settings()
                    else:
                        self._apply_settings(data)
                elif path == "/beep":       # speaker test, independent of the key input
                    if data.get("full") and self.goat and hasattr(self.hw, "goat_full"):
                        self.hw.goat_full()     # goat mode preview: the whole clip, tail and all
                    elif data.get("cues"):      # the four hold notes of the chosen scale, for the Advanced menu
                        asyncio.create_task(self._feedback(tuple((f, 260) for f in self._cues)))
                    else:
                        asyncio.create_task(self._feedback(((config.TONE_HZ, 500),)))
                elif path == "/rkey":
                    if not link:
                        return self._json({"error": "the remote key only works over the serial link"}, "403 Forbidden")
                    self._rkey(bool(data.get("down")))
                elif path == "/sim/key" and hasattr(self.hw, "set_virtual"):
                    self.hw.set_virtual(bool(data.get("down")))
                else:
                    return self._json({"error": "not found"}, "404 Not Found")
                return self._json(self.state())
            return self._json({"error": "not found"}, "404 Not Found")
        except MemoryError:     # no block big enough, which fragmented memory can cause: see guard.py
            return self.out_of_memory()
        except Exception as e:  # keep the server alive whatever the client sends
            return self._json({"error": str(e)}, "400 Bad Request")
