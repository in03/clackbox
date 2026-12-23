# Goat mode

Swap the beep for a goat. Beeps play a recorded clip instead of a sine wave, and a sine/goat toggle appears beside the volume fader.

It needs a clip on the Pico, which this repository can't ship: get a clip you're allowed to use (CC0 or public domain, or your own), trim it the way you want it (the tool doesn't edit it) and run:

```bash
uv run tools/make_goat.py clip.mp3
```

Anything but WAV needs ffmpeg. Goat mode needs I2S audio (`AUDIO = "i2s"`), and `GOAT_MODE` in `config.py` sets the starting state.

## How it works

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
