"""Real Pico W hardware: key input, solenoid output, speaker (PWM or I2S), onboard LED."""
import os
from array import array

from machine import Pin, PWM

import audio
import config
import goatfmt

try:
    import asyncio
except ImportError:
    import uasyncio as asyncio


GOAT_CHUNK = 256        # samples per write, about 12 ms of audio
G_IDLE, G_LOOP, G_FADE, G_FULL = 0, 1, 2, 3     # goat voice: quiet / key held / fading out / whole-clip preview


def _scale(src, dst, n, gain, off=0, fade=0):
    """dst[off+i] = src[i] * gain / 256 for n samples. With fade, the gain also ramps down to silence
    across `fade` samples counted from the start of the chunk."""
    if fade:
        for i in range(n):
            dst[off + i] = (src[i] * gain * (fade - off - i) // fade) >> 8
    else:
        for i in range(n):
            dst[off + i] = (src[i] * gain) >> 8


def _level(percent):
    """Volume slider (0-100) -> 0..1 loudness. Squared, so the slider feels even to the ear."""
    p = max(0, min(100, percent)) / 100
    return p * p


class PicoHW:
    sim = False

    def __init__(self):
        # Key closes to GND, so the pin idles high and reads low when pressed.
        self.key = Pin(config.KEY_PIN, Pin.IN, Pin.PULL_UP)
        if config.LOOPBACK:
            # Fake key: float the pin normally, pull it low to "press".
            self.sol = Pin(config.SOLENOID_PIN, Pin.IN)
        else:
            self.sol = Pin(config.SOLENOID_PIN, Pin.OUT, value=0)
        try:
            self.led = Pin("LED", Pin.OUT)
        except Exception:
            self.led = None

        self.volume = max(0, min(100, int(config.VOLUME)))
        self._on = False
        self._freq = config.TONE_HZ
        self._tones = {}
        self.pwm = None
        self._i2s = None
        self.goat = False           # beep with the goat sample instead of a sine
        self.goat_ok = False        # the sample file is on the Pico
        self._gfs = [None] * 4      # open sample files (normal + three pitch versions) while goat mode is on
        self._gh = [None] * 4       # their headers: (header bytes, loop start, loop end, pitch ratio, size)
        self._gstage = 0            # which pitch version is sounding
        self._gstages = {}          # beep pitch (Hz) -> stage
        self._gmode = G_IDLE
        self._gon = False           # the beep is on (so the goat is sounding or has run out)
        self._gpos = 0              # next byte to play, counted from the end of the header
        if config.AUDIO == "i2s":
            self._init_i2s()
            try:
                os.stat(config.GOAT_FILE)
                self.goat_ok = True
            except OSError:
                pass
        else:
            self.pwm = PWM(Pin(config.SPEAKER_PIN))
            self.pwm.freq(config.TONE_HZ)
            self.pwm.duty_u16(0)
            print("audio: PWM on GP%d (set AUDIO = 'i2s' for an I2S amp)" % config.SPEAKER_PIN)

    def _init_i2s(self):
        from machine import I2S
        bclk, din = config.I2S_BCLK_PIN, config.I2S_DIN_PIN
        if bclk is None or din is None:
            raise ValueError("AUDIO = 'i2s': set I2S_BCLK_PIN and I2S_DIN_PIN in config.py")
        # On the RP2040 the word-select (LRC) pin must be the GPIO right after BCLK.
        self._i2s = I2S(0, sck=Pin(bclk), ws=Pin(bclk + 1), sd=Pin(din),
                        mode=I2S.TX, bits=16, format=I2S.MONO,
                        rate=audio.RATE, ibuf=1024)
        self._silence = audio.silence_buf()
        self._buf = self._silence
        print("audio: I2S  BCLK=GP%d  LRC=GP%d  DIN=GP%d" % (bclk, bclk + 1, din))

    async def run(self):
        """I2S needs a steady sample stream; PWM needs nothing."""
        if self._i2s is None:
            return
        try:
            sw = asyncio.StreamWriter(self._i2s)
            while True:
                sw.write(self._next_buf())      # silence unless a tone is on
                await sw.drain()
        except Exception as e:
            print("I2S audio stream stopped:", repr(e))
            raise

    def key_pressed(self):
        return self.key.value() == 0

    def solenoid(self, on):
        if config.LOOPBACK:
            if on:
                self.sol.init(Pin.OUT, value=0)
            else:
                self.sol.init(Pin.IN)
        else:
            self.sol.value(1 if on else 0)

    def tone(self, on, freq=None, stage=None):
        f = freq or config.TONE_HZ
        if self.goat:
            self._goat_tone(on, f, stage)
        self._on = on
        self._freq = f
        self._apply()
        if self.led:
            self.led.value(1 if on else 0)

    def set_volume(self, percent):
        """0-100. Takes effect straight away, even mid-beep."""
        percent = max(0, min(100, int(percent)))
        if percent == self.volume:
            return                      # nothing changed: don't rebuild buffers (the fader sends the same value a lot)
        self.volume = percent
        self._tones = {}                # cached tone buffers were built at the old level
        self._apply()

    def drop_tones(self):
        """The hold-cue notes changed (a new scale): forget the cached tone buffers."""
        self._tones = {}
        self._apply()

    def set_goat(self, on):
        """Goat mode: beeps play a recorded goat, streamed from flash a chunk at a time."""
        on = bool(on) and self.goat_ok
        if on and not self.goat:
            on = self._goat_open()
        elif not on and self.goat:
            self._goat_close()
        self.goat = on
        self._apply()                   # back to the sine: pick up whatever tone is on now

    def goat_full(self):
        """Play the whole clip once, tail and all (the preview when goat mode is switched on)."""
        if self.goat:
            self._goat_start(0, G_FULL)

    # ---- goat voice ---------------------------------------------------------
    def _goat_open(self):
        base = config.GOAT_FILE
        for stage in range(4):
            path = goatfmt.stage_path(base, stage)
            try:
                f = open(path, "rb")
                size = os.stat(path)[6]
                head = f.read(goatfmt.HEADER)
                info = goatfmt.unpack(head)
                if info is None:                    # an old headerless file: plays once, no loop
                    f.seek(0)
                    self._gh[stage] = (0, 0, 0, 1000, size)
                else:
                    ls, le, ratio = info
                    self._gh[stage] = (goatfmt.HEADER, ls * 2, le * 2, ratio, size - goatfmt.HEADER)
                self._gfs[stage] = f
            except OSError:
                self._gfs[stage] = self._gh[stage] = None
                if stage == 0:
                    self._goat_close()
                    return False
        self._gstages = {}
        for stage, hz in enumerate(goatfmt.stage_hz()):
            if self._gfs[stage] is not None and hz not in self._gstages:
                self._gstages[hz] = stage           # a missing pitch version: that hint stays on the normal one
        self._gin = array("h", [0] * GOAT_CHUNK)
        self._gout = array("h", [0] * GOAT_CHUNK)
        self._gmode, self._gon = G_IDLE, False
        return True

    def _goat_close(self):
        for i, f in enumerate(self._gfs):
            if f is not None:
                f.close()
            self._gfs[i] = self._gh[i] = None
        self._gmode, self._gon = G_IDLE, False

    def _goat_start(self, stage, mode):
        self._gstage, self._gmode, self._gpos = stage, mode, 0
        self._gfs[stage].seek(self._gh[stage][0])

    def _goat_tone(self, on, freq, stage=None):
        if stage is None:
            stage = self._gstages.get(freq, 0)      # by pitch (the notes the goat files were made at)
        elif self._gfs[stage] is None:
            stage = 0                               # no file for that hint: it stays on the normal one
        if on and not self._gon:
            self._gon = True
            self._goat_start(stage, G_LOOP)
        elif on:
            if stage != self._gstage and self._gmode == G_LOOP:
                self._goat_switch(stage)            # pitch hint: carry on from the same moment, new pitch
        elif self._gon:
            self._gon = False
            if self._gmode == G_LOOP:
                self._gmode = G_FADE                # key lifted: no tail, one quick fade-out

    def _goat_switch(self, stage):
        hdr, ls, le, ratio, size = self._gh[self._gstage]
        nhdr, nls, nle, nratio, nsize = self._gh[stage]
        pos = (self._gpos * ratio // nratio) & ~1   # the same moment of the bleat in the other version
        if nls < nle and pos >= nle:                # past its loop end: land inside the loop
            pos = (nls + (pos - nls) % (nle - nls)) & ~1
        elif pos >= nsize:
            self._gstage, self._gmode = stage, G_IDLE
            return
        self._gstage, self._gpos = stage, pos
        self._gfs[stage].seek(nhdr + pos)

    def _next_buf(self):
        """The next slice of audio for the amp: silence, the sine tone, or part of the goat."""
        if not self.goat:
            return self._buf
        if self._gmode == G_IDLE:
            return self._silence
        out = self._goat_chunk(self._gmode == G_FADE)
        if out is None:
            return self._silence
        return out

    def _goat_chunk(self, fade):
        """The next GOAT_CHUNK samples at the current volume, wrapping round the loop section.
        Fewer at the very end of a one-shot; None if there's nothing left."""
        stage = self._gstage
        f = self._gfs[stage]
        hdr, ls, le, _r, size = self._gh[stage]
        loop = self._gmode != G_FULL and 0 <= ls < le <= size
        gain = int(256 * config.I2S_MAX_AMPLITUDE * _level(self.volume))
        pos, done = self._gpos, 0
        while done < GOAT_CHUNK:
            end = le if loop else size
            if pos >= end:
                if not loop:
                    break
                pos = ls
                f.seek(hdr + pos)
            nread = f.readinto(self._gin) or 0
            k = min(nread, end - pos) // 2
            if k <= 0:
                break
            k = min(k, GOAT_CHUNK - done)
            _scale(self._gin, self._gout, k, gain, done, GOAT_CHUNK if fade else 0)
            pos += k * 2
            done += k
            if k * 2 != nread:                      # used less than we read: put the file back
                f.seek(hdr + pos)
        self._gpos = pos
        if fade or done < GOAT_CHUNK:               # faded out, or reached the end of the file
            self._gmode = G_IDLE
        if not done:
            return None
        out = bytes(self._gout)
        return out if done == GOAT_CHUNK else out[:done * 2]

    def _apply(self):
        if self._i2s is not None:
            if self.goat:
                return                  # _next_buf handles it
            if self._on:
                buf = self._tones.get(self._freq)
                if buf is None:
                    amp = config.I2S_MAX_AMPLITUDE * _level(self.volume)
                    buf = self._tones[self._freq] = audio.tone_buf(self._freq, volume=amp)
                self._buf = buf
            else:
                self._buf = self._silence
        elif self._on:
            self.pwm.freq(int(self._freq + 0.5))
            self.pwm.duty_u16(int(65535 * config.SPEAKER_DUTY * _level(self.volume)))
        else:
            self.pwm.duty_u16(0)
