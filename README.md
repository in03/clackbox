# Clackbox

Pico W + vintage key + solenoid in a wooden box. Type text on a web page and the box taps it out
on the key (and beeps); tap the key and the text appears on the page.

```
firmware/   copy all of these onto the Pico W (MicroPython)
dev/        PC-only: simulator + tests
```

## 1. Try it on your PC (no hardware)

```
uv run dev/dev_server.py        # then open http://127.0.0.1:8080
uv run dev/test_morse.py        # unit + end-to-end checks (about 11 s)
```

Standard library only, so `uv run` needs no installs (plain `python` works too).

Type a message and press Send: your browser plays the beeps (the first click or keypress on the page
switches sound on, since browsers block audio before that; there's a Sound button to mute) and the terminal
prints each one. Use the "Practice key" button (or hold Space) to test decoding and the hold-to-clear behaviour.

## 2. Test on the bare Pico W (jumper wires only)

1. Install MicroPython for the Pico W if it isn't already (Thonny > Interpreter > Install MicroPython).
2. Copy everything in `firmware/` onto the Pico. `main.py` runs on every power-up. Either use Thonny
   (open each file, File > Save as > Raspberry Pi Pico), or with uv, from this folder (Pico plugged in):
   ```
   uvx mpremote cp firmware/config.py firmware/morse.py firmware/app.py firmware/server.py firmware/hw_pico.py firmware/audio.py firmware/goatfmt.py firmware/scales.py firmware/guard.py firmware/link.py firmware/index.html firmware/tones.html firmware/main.py :
   uvx mpremote reset
   ```
   (`uvx mpremote` with no arguments gives a REPL, handy for seeing print output and errors.)
3. Wire (GP numbers, not physical pin numbers):

| Pico pin | Goes to | Notes |
|---|---|---|
| GP16 | optional jumper to GP0 | fake solenoid-to-key link (`LOOPBACK = True`, the default). Not needed for beeping, only to exercise the key input |
| GP0 (pin 1) | (later) key, other side to GND (pin 3) | internal pull-up, key closes to GND |
| GP13 | speaker / analog amp input | `AUDIO = "pwm"`. For an I2S amp board use the I2S pins instead, see "Speaker" below |
| GND | speaker GND, key | |

4. Join the wifi **Clackbox** (password `morsecode`) and open **http://192.168.4.1**.
5. Send some text: the speaker beeps (and the onboard LED flashes) in Morse, straight from the sender, so no
   key, solenoid or jumper is needed (`TX_BEEP_DIRECT = True`).
   With the GP16-GP0 jumper fitted, the "key closures detected" counter also rises as the box sends, which
   proves the key-input path.
6. Receive test (this beeps from the key contact): touch a wire from GND to GP0 in taps. Text appears on the page. Hold 2 s to backspace
   one letter, 3 s to delete the last word (the Clear button on the page clears everything). The pitch steps at each point; after you release you hear a short
   two- or three-note chirp that comes back down to the home note.

If your home wifi is easier, set `WIFI_MODE = "sta"` plus `STA_SSID`/`STA_PASSWORD` in `config.py`
(it falls back to the Clackbox network if it can't connect).

## 3. Final wiring (when the parts arrive)

- **Key:** one terminal to GP0 (physical pin 1), the other to GND (physical pin 3). Set `LOOPBACK = False` in `config.py` and remove the GP16-GP0 jumper.
- **Solenoid:** GP16 -> 100 ohm -> gate of a logic-level N-MOSFET (e.g. IRLZ44N or a ready-made MOSFET driver
  board), 10k gate to GND, source to GND, solenoid between battery + and drain, **flyback diode** (1N4001 or
  1N5819) across the solenoid (stripe to +). Add a 470-1000 uF capacitor across the solenoid supply; without it
  the Pico tends to brown-out and reboot on every tap. Power the solenoid from the battery, never from a GPIO.
- **Speaker:** two ways, chosen by `AUDIO` in `config.py`.
  - `"i2s"` for I2S amp/DAC boards (MAX98357A and similar: pins BCLK, LRC, DIN). They ignore a PWM tone, so
    this is the mode for them. Set `I2S_BCLK_PIN` and `I2S_DIN_PIN` to the GPIO numbers they're wired to. LRC has to
    be on the GPIO right after BCLK (BCLK + 1), an RP2040 requirement. Use the same wiring as any earlier MicroPython
    I2S project (look for the `I2S(` line in its code). Loudness is set by the Volume slider on the page, capped by `I2S_MAX_AMPLITUDE`.
  - `"pwm"` for analog amp boards (PAM8302 and similar): signal into GP13. A bare speaker straight on a GPIO is
    very quiet; an NPN transistor (2N2222 / BC337, 1k base resistor) works better.
- **Pico power:** battery to VSYS through a Schottky diode, or use a USB power bank for the first prototype.

## 4. Tuning (`config.py`)

- `TX_WPM`: sending speed. Start at 8-10; solenoids need time to move and return.
- `SOL_TRIM_MS`: if dashes and dots look wrong (solenoid releases late), try -10 to -30.
- **Reading your taps** (fixed thresholds, no guessing): `RX_DASH_MS` (a press longer than this is a dash, default
  350), `RX_LETTER_MS` (this much silence finishes a letter, 900) and `RX_WORD_MS` (this much silence adds a space,
  2200). You can change all three live with the sliders in the page's Timing panel, which also shows your last taps
  in ms (dot / dash, and the pause before each next tap). If a letter splits in two, raise the letter pause; if two
  letters run together, lower it; if dots turn into dashes, raise the dash point.
- **Hold to clear** (`CLEAR_LETTER_MS` 2000, `CLEAR_WORD_MS` 3000): hold the key and release to backspace one letter or delete
  the last word. Both, and the other timings, have sliders under Advanced on the Morse to text tab. The sliders keep each
  other in order: the letter pause can't be shorter than the dash point, the word pause stays 200 ms above the letter pause,
  the backspace hold stays 300 ms above the dash point and the word-delete hold 500 ms above the backspace hold. Raising one
  pushes the ones that depend on it up.
- **Pitch hints while you hold the key** (`HOLD_CUES`, also a switch under Advanced): normal pitch = dot, lower once you pass
  the dash point, higher at the backspace point and higher again at the word-delete point. Switched off, the timing still
  applies; you just get one steady tone.
- **Cursor colour** (Morse to text screen): the blinking block cursor shows where you are without any extra beeps.
  Grey = between words (a new word would start), green = in the middle of a word, yellow = releasing the key now would
  backspace a letter, red = it would delete the word. It follows the held key even with the pitch hints switched off.
- **Scale for the pitch hints** (`SCALE`, also a menu under Advanced that plays the four notes when you pick one): the dot
  (`TONE_HZ`, 650 Hz) is home and the hold notes are chosen to lean away from it rather than settle, so a backspace never
  sounds like the end of a tune. The choices are in `firmware/scales.py` (Lydian dominant, the default, altered, whole tone,
  Hirajoshi, major pentatonic, double harmonic); each is three offsets in cents from the dot. Tones are built to land
  within about a cent of the pitch (a buffer of a few cycles), because rounding to a whole number of samples
  per cycle would put the higher notes up to a third of a piano key out of tune. The release chirps use the same scale.
  Goat mode keeps the pitches its goat files were made at (`GOAT_STAGE_HZ`).
- **/tones**: a hidden page on the box (`firmware/tones.html`): a listening lab with every scale above and a few more,
  playable in the browser, with a tag on the one the box is using. Nothing links to it.
- **Goat mode** (`GOAT_MODE`, and a sine/goat toggle beside the volume fader): beeps play a goat instead of a sine. It needs
  a clip on the Pico, which I can't ship; get a clip you're allowed to use (CC0 / public domain, or your own), trim it the way
  you want it (the tool doesn't edit it) and run `uv run tools/make_goat.py clip.mp3` (anything but WAV needs ffmpeg).
  - How a beep plays: the clip from its start up to the *end of the loop section*, then that section repeats for as long
    as the key is held, then a quick fade when it lifts. The tail after the loop section is never heard in a beep, so a held
    key is an endless "baaaa". Flipping the goat switch on plays the **whole** clip once as a preview.
  - Pick the loop section with `--loop START END` (seconds into your clip), somewhere steady like the middle of the bleat.
    Leave it out and the tool picks the loudest, steadiest stretch and tells you where. It nudges the end so the join doesn't
    click and blends the last 40 ms of the loop into the audio before its start (`--blend MS` changes that; longer hides the
    join better). Everything else in the clip is left exactly as it was.
  - For the best loop, pick a stretch where the pitch and loudness hold fairly steady and make it longer rather than
    shorter: a very short loop turns into an audible buzz or pulse.
  - The pitch hints still work: the tool also writes `goat1.raw` (dash hint), `goat2.raw` (backspace) and `goat3.raw`
    (delete word), your clip re-pitched to the `GOAT_STAGE_HZ` values in `config.py`. They are pitch-shifted and then stretched
    back, so they keep the clip's length and timing: the wobble and the loop don't speed up or slow down with the pitch.
    A hint swaps to the matching file from the same moment of the bleat. If you change those pitches, run the tool again. `--single` skips them (then the hints don't
    change the goat's pitch).
  - Dots are as long as the key press, so a clip that takes half a second to swell to full volume makes quiet dots. Start
    the clip close to its loudest part if you want crisp ones.
  - The four files come to about four times the clip's size (a 1.2 s clip: roughly 180 KB of the Pico's 2 MB flash).
  - Put them on the Pico: `mpremote cp firmware/goatfmt.py :`, then each `firmware/goat*.raw` the same way, then
    `mpremote reset`. The toggle only appears once `goat.raw` is on the Pico. A bare `goat.raw` from an older version still
    works: it plays once and stops.
- `TX_BEEP_DIRECT`: `True` beeps from the sender; `False` makes the beep follow the key contact instead.
- **Volume:** the slider at the top of the page (0-100). It follows a squared curve so it feels even to the ear, and when
  you let go it plays a short beep at the new level. `VOLUME` is the level at power-up and `I2S_MAX_AMPLITUDE` (0-1)
  is how loud 100 is; lower it if your small speaker buzzes or distorts at the top.
- `TONE_HZ`, `SPEAKER_DUTY`.

## Behaviour notes

- The web page has two tabs, Text to Morse and Morse to text. The first time a browser opens it, a short tour
  runs (remembered in that browser's local storage); the **?** button at the top right replays it. The tour points at the
  dot-dash button beside it, which slides a Morse alphabet up from the bottom of the page and keeps
  it there while you work; close it with its x, the same button, or Esc. The last few taps (dots, dashes and the pauses
  between them, in milliseconds) sit above the timing sliders under **Advanced** on the Morse to text tab, and stay in
  view while you scroll the sliders.

- The page keeps one live connection open to the Pico (`/stream`, Server-Sent Events). The Pico pushes each dot,
  dash and gap the moment it starts, plus the whole state whenever anything changes, so the tape and the received
  text follow the box with only the Wi-Fi's own delay. It is built for one page at a time: opening the box in a second
  browser tab or device hands the live feed over to it, and the first one quietly drops back to checking every
  1.5 s (switching back to that tab takes it over again). If the connection drops, the page goes back to asking
  for updates 3 times a second and following along by working out the timing itself. `main.py` also turns the
  Wi-Fi chip's power saving off, which otherwise makes replies arrive in uneven bursts.

- The key is ignored while the box is sending (and for 0.4 s after) so the solenoid's own taps don't
  show up as received text.
- Press-and-hold clears fire when you release the key, so you hear the whole hold as one long beep,
  then the confirmation chirp.
- Volume, sending speed, the timing sliders, the hints switch, the scale and the goat toggle are kept on the box, not in the
  browser, so they are the same from any phone. About 2 seconds after you stop changing something, the Pico writes
  them to `settings.json` and reads them back at power-up. **Reset all settings** (Advanced, two taps) goes back to
  the defaults in `config.py` and deletes that file; deleting `settings.json` by hand does the same. If you change a
  default in `config.py`, reset (or delete `settings.json`) for it to take effect. The simulator keeps its own copy in
  `dev/sim_settings.json`.

## Self-protection (guard.py)

The box restarts itself if it runs out of memory or the key loop stops, tidies memory when nothing is beeping, and keeps a hardware watchdog fed only while the key loop is alive. Open `http://192.168.4.1/mem` to see free memory, the biggest single block available (fragmentation shows up here), the lowest of each, and why the box last restarted (stored in `crash.txt` on the Pico). Set `WATCHDOG_MS = 0` in `config.py` while you are editing over USB: with the watchdog on, a program stopped at the REPL is reset after about 8 seconds. Copy `guard.py` along with `main.py`, `app.py`, `server.py`, `hw_pico.py` and `config.py`.

## Remote play (USB, plus a friend's browser)

Lets someone far away tap the box's key and run the app, e.g. a friend on a video call. The box itself never goes
on the internet: it stays on its USB cable, and your computer's browser is the go-between.

**How to use it**
1. Plug the box into your computer by USB. Open the public site in **Chrome or Edge** (Web Serial needs them, and
   needs `https`, so it can't run from `http://192.168.4.1`). Close Thonny / `mpremote` first: only one program can
   have the port.
2. Press **Connect my box**, pick the Pico, then **Share with a friend**. You get a 6-character code and a link.
3. Your friend opens the link (any browser, phone included) or types the code. A bar shows "Friend connected"
   with a Disconnect button. Their **Hold to tap** button (or Space) works the box's real key through the solenoid.

**How it works**
- `firmware/link.py` reads JSON lines from the USB serial port and tunnels the normal web API over it (and pushes
  state like `/stream` does). It says nothing until the page speaks, and stops when the pings stop.
- `/rkey` (hold the solenoid down) is accepted **only** over that serial link; over wifi it answers 403.
- `site/remote.js` is the Web Serial side plus WebRTC (PeerJS) between the two browsers. Taps are timestamped by
  the friend's browser and replayed on yours `PLAYOUT` ms later (150 by default, `?delay=` in the URL to try
  another) so their dots and dashes keep their length. The friend hears their own tap straight away.
- The friend can use: send, stop, clear / backspace / delete word, settings, beep, and the key. Nothing else.
- **Solenoid limit:** never held on for more than `SOL_MAX_ON_MS` (10 s); then it lets go, refuses to move for
  `SOL_COOLDOWN_MS` (30 s) and both pages show "Solenoid too hot. Please wait and try again later."
- An unused code expires after 15 minutes; only one friend at a time; if they drop mid-tap the key is let go.

**Publishing the site**: `python dev/build_site.py` makes `site/dist/` (the box's own page plus PeerJS and
`remote.js`). It's plain static files: upload that folder to Vercel (or anything that serves https).
Matchmaking uses PeerJS's free public server and free STUN/TURN relays; if they prove flaky, run your own
`peer` server and add `{host, port, path, secure}` to `PEER` in `remote.js`. A relay (TURN) is only needed for
the ~1 in 5 networks that block direct connections.

**Testing without a box**: `python dev/dev_server.py`, `python dev/build_site.py`, then open
`http://127.0.0.1:8080/remote`. `dev/serial_mock.js` is a pretend Web Serial port for browser tests.

**Not yet tried on the real board**: reading the USB port from MicroPython (`link.StdIO`), the 10 s limit on the
real solenoid, and a connect/unplug/replug cycle. Check these before relying on it.
