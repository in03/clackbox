# Clackbox settings. Edit this file rather than the code.

# ---- Pins (GP numbers) ------------------------------------------------------
KEY_PIN = 0         # GP0 = physical pin 1. Key contact wired between this pin and GND (physical pin 3), internal pull-up. Moved from GP15 on 18 Dec
SOLENOID_PIN = 16   # GP16 = physical pin 21. MOSFET trigger for the real solenoid (or jumper to KEY_PIN, see below)
SPEAKER_PIN = 13    # AUDIO = "pwm": PWM tone out

# ---- Audio output -----------------------------------------------------------
# "pwm" = a square-wave tone on SPEAKER_PIN. For a transistor, a buzzer, or an
#         analog amp board (PAM8302 and similar).
# "i2s" = digital audio for I2S amp/DAC boards (MAX98357A and similar). These
#         ignore a PWM tone, so use this if your board has BCLK / LRC / DIN pins.
AUDIO = "i2s"
I2S_BCLK_PIN = 10     # GPIO number wired to BCLK (a.k.a. SCK). LRC / WS must be on the
                      # very next GPIO (BCLK + 1), an RP2040 requirement.
                      # Now: BCLK = GP10 (pin 14), LRC = GP11 (pin 15), DIN = GP9 (pin 12).
I2S_DIN_PIN = 9       # GPIO number wired to DIN (a.k.a. SD / data in)
I2S_MAX_AMPLITUDE = 0.35  # loudness at 100% on the slider (0..1); caps it to protect a small speaker
VOLUME = 70               # volume the box starts at, 0-100 (adjustable on the web page)

# LOOPBACK = True  -> no key or solenoid yet. Jumper SOLENOID_PIN to KEY_PIN.
#                     The Pico "taps" its own key input, so the whole path
#                     (solenoid -> key contact -> beep) is exercised. Touching a
#                     wire from GND to KEY_PIN acts as the key for receive tests.
# LOOPBACK = False -> SOLENOID_PIN drives a MOSFET (active high) for the real solenoid.
LOOPBACK = False

# Where the beep comes from:
#   Key -> text: always the key contact (close the circuit, hear a tone).
#   Text -> Morse: True  = the sender beeps the speaker itself, in step with the solenoid,
#                          so it works with no key, solenoid or jumper attached.
#                  False = the beep follows the key contact instead (needs the solenoid to
#                          really close the key, or a jumper from SOLENOID_PIN to KEY_PIN).
TX_BEEP_DIRECT = True

# ---- Sound ------------------------------------------------------------------
TONE_HZ = 650
SPEAKER_DUTY = 0.5  # 0..1, 0.5 is loudest for a square wave

# ---- Speed ------------------------------------------------------------------
TX_WPM = 10         # sending speed (words per minute); solenoids prefer 8-15
SOL_MAX_ON_MS = 10000     # the solenoid is never held on longer than this (it would cook): it's let go, then
SOL_COOLDOWN_MS = 30000   # it can't be used again for this long, and the page says "Solenoid too hot"
SOL_TRIM_MS = 0     # added to each solenoid pulse (can be negative) to cancel
                    # mechanical lag; the following gap is shortened to match
DEBOUNCE_MS = 5
RKEY_MIN_MS = 40         # a remote tap keeps the solenoid on until the key contact has been seen closed for this long, so
RKEY_WAIT_MS = 300       # even a very short tap registers a dot; if the contact never comes it lets go after this long

# ---- Reading the key (milliseconds). Also adjustable live on the web page. ---
RX_DASH_MS = 350      # a press longer than this is a dash, shorter is a dot
RX_LETTER_MS = 900    # this much silence finishes a letter
RX_WORD_MS = 2200     # this much silence adds a space

# While the key is held, the pitch tells you what you've reached:
# normal tone = dot (home), then a lower note = dash, then two higher notes at the two hold-to-clear points
# (first = backspace one letter, second = delete the last word). SCALE picks the notes (see scales.py) and
# is also a menu under Advanced on the page. Each is built from TONE_HZ, so the dot stays your home note.
# HOLD_CUES is the starting state of the switch under Advanced on the page.
HOLD_CUES = True
SCALE = "lydian_dominant"
# Goat mode only: the pitches its goat1/2/3.raw files were made at (tools/make_goat.py reads these).
GOAT_STAGE_HZ = (480, 880, 1200)

# ---- Goat mode -------------------------------------------------------------
# Swap the beep for a goat. Needs the sample files on the Pico: see tools/make_goat.py and the README.
# GOAT_FILE is the normal beep; goat1.raw, goat2.raw and goat3.raw next to it are its pitch versions.
# The toggle only appears on the page when GOAT_FILE exists on the Pico (I2S audio only).
GOAT_FILE = "goat.raw"
GOAT_MODE = False       # starting state; also a toggle next to the volume fader

# ---- Hold the key to clear (receive side) -----------------------------------
CLEAR_LETTER_MS = 2000   # hold this long, then release: backspace one letter
CLEAR_WORD_MS = 3000     # hold this long, then release: delete the last word
                         # (the Clear button on the page clears everything)

# ---- WiFi -------------------------------------------------------------------
# "ap"  = the Pico makes its own network (best for a gift: nothing to configure).
#         Join it, then open http://192.168.4.1
# "sta" = join your home wifi (falls back to "ap" if it can't connect).
WIFI_MODE = "ap"
WIFI_COUNTRY = "AU"         # radio rules for where the box lives; "" leaves the cautious worldwide default
AP_SSID = "Clackbox"
AP_PASSWORD = "morsecode"   # at least 8 characters
STA_SSID = ""
STA_PASSWORD = ""
HOSTNAME = "clackbox"       # STA mode: http://clackbox.local on most networks
PORT = 80

# ---- Self-protection (guard.py) ----------------------------------------------
# Restarts the box by itself if it runs out of memory or the key loop stops, and tidies memory when idle.
# 0 turns the hardware watchdog off. While it is on, a program stopped at the REPL (Ctrl-C) is reset after
# about WATCHDOG_MS: set this to 0 while you are editing the box, then put it back.
WATCHDOG_MS = 8000       # at most 8388
