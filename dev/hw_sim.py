"""Fake hardware for running the app on a PC. The solenoid closes the same
"key contact" a finger would, just like the jumper-wire loopback on the Pico."""
import os
import time

import config
import goatfmt


class SimHW:
    sim = True

    def __init__(self, verbose=True, goat_file=None):
        self.verbose = verbose
        self.goat_file = goat_file
        self.goat_ok = bool(goat_file) and os.path.exists(goat_file)
        self.goat = False
        self.goat_loops = [None] * 4    # per pitch version: (start, end) in seconds of the section that repeats
        self._goat_hdr = [0] * 4        # bytes of header before the audio, per file
        self._stage = {}                # beep pitch -> which pitch version plays
        if self.goat_ok:
            self._read_goat()
        self.sol_on = False
        self.virtual = False
        self.no_contact = False     # pretend the solenoid isn't connected to the key
        self.tone_on = False
        self._freq = config.TONE_HZ
        self._t_on = 0.0
        self.log = []           # (seconds, "sol"|"tone", on) for tests
        self.listeners = []     # asyncio.Queues that want {"on": bool, "freq": int} events

    def key_pressed(self):
        return (self.sol_on and not self.no_contact) or self.virtual

    def solenoid(self, on):
        if on != self.sol_on:
            self.log.append((time.monotonic(), "sol", on))
        self.sol_on = on

    def set_volume(self, percent):
        self.volume = percent       # the browser applies it to the sound it plays

    def _read_goat(self):
        for stage, hz in enumerate(goatfmt.stage_hz()):         # same fallback as the Pico: no file for a
            path = goatfmt.stage_path(self.goat_file, stage)    # pitch, then that hint stays on the normal one
            if not os.path.exists(path):
                continue
            with open(path, "rb") as f:
                info = goatfmt.unpack(f.read(goatfmt.HEADER))
            if info:
                self._goat_hdr[stage] = goatfmt.HEADER
                if info[0] < info[1]:
                    self.goat_loops[stage] = (info[0] / 22050, info[1] / 22050)
            self._stage.setdefault(hz, stage)

    def goat_pcm(self, stage=0):
        """One of the samples as plain 16-bit mono audio, header removed (None if there's no such file)."""
        path = goatfmt.stage_path(self.goat_file, stage)
        if not os.path.exists(path):
            return None
        with open(path, "rb") as f:
            f.seek(self._goat_hdr[stage])
            return f.read()

    def _goat_event(self, on, freq, stage=None, **extra):
        if stage is None:
            stage = self._stage.get(freq, 0)
        ev = {"on": on, "freq": freq, "goat": True, "stage": stage,
              "loops": [list(x) if x else None for x in self.goat_loops]}
        ev.update(extra)
        return ev

    def goat_full(self):
        """Play the whole clip once (the preview when goat mode is switched on)."""
        if self.goat:
            self.log.append((time.monotonic(), "goat_full", True))
            for q in self.listeners:
                q.put_nowait(self._goat_event(True, config.TONE_HZ, full=True, stage=0))

    def set_goat(self, on):
        self.goat = bool(on) and self.goat_ok

    def set_virtual(self, down):
        self.virtual = down

    def drop_tones(self):
        pass                                      # nothing cached here: the browser makes the sound

    def tone(self, on, freq=None, stage=None):
        f = freq or config.TONE_HZ
        if on and self.tone_on:
            if f != self._freq:                   # pitch change while sounding (hold cues)
                self._freq = f
                for q in self.listeners:
                    q.put_nowait(self._goat_event(True, f, stage) if self.goat else {"on": True, "freq": f})
            return
        if on == self.tone_on:
            return
        self._freq = f
        self.tone_on = on
        now = time.monotonic()
        self.log.append((now, "tone", on))
        for q in self.listeners:
            q.put_nowait(self._goat_event(on, f, stage) if self.goat else {"on": on, "freq": f, "goat": False})
        if not self.verbose:
            return
        if on:
            self._t_on = now
        else:
            ms = int((now - self._t_on) * 1000)
            print("beep %4d ms  %s" % (ms, "#" * max(1, ms // 40)))
