# Standalone I2S amp test, no Clackbox code involved.
#
#   1. Set the three GPIO numbers below to where the amp is wired.
#   2. From the project folder:   mpremote run tools/i2s_test.py
#   3. You should hear three rising beeps. Then:   mpremote reset
#
# LRC (word select) must be wired to the GPIO right after BCLK, so LRC = BCLK + 1.
from machine import Pin, I2S
import math
import time
from array import array

BCLK = 10       # BCLK / SCK   <-- change me
DIN = 9         # DIN / SD     <-- change me
VOLUME = 0.3    # 0..1
RATE = 22050

print("I2S test: BCLK=GP%d  LRC=GP%d  DIN=GP%d" % (BCLK, BCLK + 1, DIN))
i2s = I2S(0, sck=Pin(BCLK), ws=Pin(BCLK + 1), sd=Pin(DIN),
          mode=I2S.TX, bits=16, format=I2S.MONO, rate=RATE, ibuf=4096)


def beep(freq, ms):
    n = RATE // freq
    one = [int(32767 * VOLUME * math.sin(2 * math.pi * i / n)) for i in range(n)]
    cycles = freq * ms // 1000
    buf = bytes(array("h", one * 8))
    for _ in range(max(1, cycles // 8)):
        i2s.write(buf)


silence = bytes(2 * 2000)
for f in (440, 660, 880):
    beep(f, 300)
    i2s.write(silence)
time.sleep_ms(300)
i2s.deinit()
print("done")
