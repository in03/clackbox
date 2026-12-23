# Build guide

How to put a Clackbox together, from a bare Pico W to a finished box. If you only want to see it work first,
use the [simulator](../README.md#try-it-in-a-minute-no-hardware-needed). No hardware needed.

## Parts

| Part | Notes |
|---|---|
| Raspberry Pi **Pico W** | The wireless one. MicroPython firmware. |
| **Telegraph key** | Any key that closes a contact when pressed. The reference build uses a vintage Soviet key. |
| **Solenoid** | Taps the key. The reference build uses a JF-0530B push-pull solenoid run from 5 V. |
| **MOSFET driver** | A ready-made MOSFET trigger module, or a logic-level N-MOSFET (IRLZ44N or similar) with a gate resistor. |
| **Flyback diode** | 1N4001 or 1N5819, across the solenoid. |
| **Capacitor** | 470 to 1000 µF across the solenoid supply. |
| **Amplifier and speaker** | An I2S amp board (MAX98357A class) and a small speaker, or an analog amp board for PWM audio. |
| **Power** | A USB power bank is the easy option. A battery to VSYS through a Schottky diode also works. |
| **Box** | The reference enclosure is 3D-printed, with the key mounted on the lid. OpenSCAD and STL files are in [`hardware/`](../hardware/). |

## 1. Put the firmware on the Pico

1. Install MicroPython for the Pico W if it isn't already (Thonny, then Interpreter, then Install MicroPython).
2. Copy everything in `firmware/` onto the Pico. `main.py` runs on every power-up. Either use Thonny
   (open each file, File, Save as, Raspberry Pi Pico), or with [uv](https://docs.astral.sh/uv/), from the repo folder with the Pico plugged in:

   ```bash
   uvx mpremote cp firmware/config.py firmware/morse.py firmware/app.py firmware/server.py firmware/hw_pico.py firmware/audio.py firmware/goatfmt.py firmware/scales.py firmware/guard.py firmware/link.py firmware/index.html firmware/tones.html firmware/main.py :
   uvx mpremote reset
   ```

   `uvx mpremote` with no arguments opens a REPL, handy for seeing print output and errors.
3. Join the Wi-Fi **Clackbox** (password `morsecode`) and open **http://192.168.4.1**.

If your home Wi-Fi is easier, set `WIFI_MODE = "sta"` plus `STA_SSID` and `STA_PASSWORD` in `config.py`.
It falls back to the Clackbox network if it can't connect.

## 2. Wire it up

GP numbers below are GPIO numbers, not physical pin numbers. All of them can be changed in `config.py`.

| Pico | Goes to | Setting |
|---|---|---|
| **GP0** (pin 1) | one side of the key; the other side to GND (pin 3). Internal pull-up, so the key closes to GND | `KEY_PIN` |
| **GP16** (pin 21) | MOSFET trigger or gate (through about 100 ohm for a bare MOSFET) | `SOLENOID_PIN` |
| **GP10** (pin 14) | I2S amp BCLK | `I2S_BCLK_PIN` |
| **GP11** (pin 15) | I2S amp LRC (must be the GPIO right after BCLK, an RP2040 requirement) | follows BCLK |
| **GP9** (pin 12) | I2S amp DIN | `I2S_DIN_PIN` |
| GND | amp, key, MOSFET module | |

### Solenoid

- Pico GP16 drives the MOSFET. The solenoid sits between the supply and the MOSFET drain.
- With a bare MOSFET: GP16, then about 100 ohm, to the gate. 10k from gate to GND, source to GND.
- Put the **flyback diode** across the solenoid, stripe towards +.
- Add the **470 to 1000 µF capacitor** across the solenoid supply. Without it the Pico tends to brown out and reboot on every tap.
- Never power the solenoid from a GPIO. Power it from the battery or the 5 V rail.

Make sure `LOOPBACK = False` in `config.py` (the default).

### Speaker

Two options, chosen by `AUDIO` in `config.py`:

- **`"i2s"`** (default). For I2S amp or DAC boards (MAX98357A and similar: pins BCLK, LRC, DIN). They ignore a PWM tone, so this is the mode for them. Loudness is set by the Volume slider on the page, capped by `I2S_MAX_AMPLITUDE`.
- **`"pwm"`**. For analog amp boards (PAM8302 and similar): signal into GP13 (`SPEAKER_PIN`). A bare speaker straight on a GPIO is very quiet. An NPN transistor (2N2222 or BC337, 1k base resistor) works better.

### Power

A USB power bank is the easy first option. For a battery, feed VSYS through a Schottky diode.

## 3. Test on the bench (no key or solenoid yet)

You can prove most of the box with just the Pico, jumper wires and a speaker.

1. In `config.py` set `LOOPBACK = True`. If you are using a PWM speaker rather than an I2S amp, also set `AUDIO = "pwm"` and wire the speaker as above.
2. Optionally jumper **GP16 to GP0**. This fakes the solenoid-to-key link, so the Pico "taps" its own key input.
3. Send some text from the page. The speaker beeps and the onboard LED flashes in Morse, straight from the sender, so no key, solenoid or jumper is needed (`TX_BEEP_DIRECT = True`). With the jumper fitted, the "Key input closed N times" counter under **Advanced** on the Morse to text tab also rises as the box sends, which proves the key-input path.
4. Receive test: touch a wire from GND to GP0 in taps. Text appears on the page. Hold 2 s and release to backspace one letter, 3 s to delete the last word (the Clear button clears everything). The pitch steps at each point, and after you release you hear a short chirp that comes back down to the home note.

When the real key and solenoid are fitted, set `LOOPBACK = False` and remove the jumper.

## 4. Tune the solenoid

- **`TX_WPM`**: sending speed. Start at 8 to 10. Solenoids need time to move and return.
- **`SOL_TRIM_MS`**: if dashes and dots look wrong (the solenoid releases late), try -10 to -30.
- Beeps from the sender are **direct** by default (`TX_BEEP_DIRECT = True`), so they stay in time whatever the key does. Set it to `False` to make the beep follow the key's contact instead.

## Troubleshooting

| Symptom | Try |
|---|---|
| Box reboots every time it taps | The solenoid supply is sagging. Add or enlarge the capacitor, and check the flyback diode. |
| Page won't load | Make sure your phone is on the box's Wi-Fi, not mobile data. "No internet" on the phone is normal. |
| No sound | Check `AUDIO` matches your amp board, and the Volume slider. I2S boards ignore PWM tones. |
| Dots and dashes look wrong | Adjust `TX_WPM` and `SOL_TRIM_MS`. |
| A letter splits in two, or two letters run together | Adjust the timing sliders. See [configuration](configuration.md). |
| `mpremote` says the device is busy | Close Thonny and anything else using the Pico's serial port. |
| The box resets a few seconds after you stop its program at the REPL | The watchdog is on. Set `WATCHDOG_MS = 0` while you are editing over USB, then put it back. |
