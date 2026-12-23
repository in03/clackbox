# Configuration

Everything adjustable is in [`firmware/config.py`](../firmware/config.py). Edit that file rather than the code. Many settings can also be changed live from the page, and the box keeps your choices (see [saved settings](#saved-settings)).

## The essentials

| Setting | Default | What it does |
|---|---|---|
| `TX_WPM` | `10` | Sending speed in words per minute. Solenoids prefer 8 to 15. |
| `TONE_HZ` | `650` | The home note, used for dots. |
| `VOLUME` | `70` | Volume at power-up, 0 to 100. The slider on the page changes it. |
| `RX_DASH_MS` | `350` | A press longer than this is a dash. |
| `RX_LETTER_MS` | `900` | This much silence finishes a letter. |
| `RX_WORD_MS` | `2200` | This much silence adds a space. |
| `CLEAR_LETTER_MS` / `CLEAR_WORD_MS` | `2000` / `3000` | Hold the key this long, then release, to backspace a letter or delete a word. |
| `WIFI_MODE` | `"ap"` | `"ap"`: the box makes its own network. `"sta"`: join your home Wi-Fi (falls back to `"ap"`). |
| `AP_SSID` / `AP_PASSWORD` | `"Clackbox"` / `"morsecode"` | The box's own network. The password needs at least 8 characters. |
| `WATCHDOG_MS` | `8000` | Restart if the key loop stops. `0` turns it off (do this while editing over USB). |

Pins, audio output and solenoid settings are covered in the [build guide](build.md).

## Details

- `TX_WPM`: sending speed. Start at 8-10; solenoids need time to move and return.
- `SOL_TRIM_MS`: if dashes and dots look wrong (solenoid releases late), try -10 to -30.
- **Reading your taps** (fixed thresholds, no guessing): `RX_DASH_MS` (a press longer than this is a dash, default
  350), `RX_LETTER_MS` (this much silence finishes a letter, 900) and `RX_WORD_MS` (this much silence adds a space,
  2200). You can change all three live with the sliders under **Advanced** on the Morse to text tab, which also show your last taps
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
- **Goat mode**: swap the beep for a goat. See [goat mode](goat-mode.md).
- `TX_BEEP_DIRECT`: `True` beeps from the sender; `False` makes the beep follow the key contact instead.
- **Volume:** the slider at the top of the page (0-100). It follows a squared curve so it feels even to the ear, and when
  you let go it plays a short beep at the new level. `VOLUME` is the level at power-up and `I2S_MAX_AMPLITUDE` (0-1)
  is how loud 100 is; lower it if your small speaker buzzes or distorts at the top.
- `TONE_HZ`, `SPEAKER_DUTY`.

## Saved settings

- Volume, sending speed, the timing sliders, the hints switch, the scale and the goat toggle are kept on the box, not in the
  browser, so they are the same from any phone. About 2 seconds after you stop changing something, the Pico writes
  them to `settings.json` and reads them back at power-up. **Reset all settings** (Advanced, two taps) goes back to
  the defaults in `config.py` and deletes that file; deleting `settings.json` by hand does the same. If you change a
  default in `config.py`, reset (or delete `settings.json`) for it to take effect. The simulator keeps its own copy in
  `dev/sim_settings.json`.
