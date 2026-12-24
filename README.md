<p align="center">
  <img src="docs/banner.png" alt="Clackbox" width="100%">
</p>

<p align="center">
  <em>A Soviet telegraph key with Wi-Fi. Type and it taps, tap and it types.</em>
</p>

<p align="center">
  <img alt="MicroPython" src="https://img.shields.io/badge/firmware-MicroPython-2b6cb0">
  <img alt="Raspberry Pi Pico W" src="https://img.shields.io/badge/hardware-Pico%20W-c51a4a">
  <img alt="No dependencies" src="https://img.shields.io/badge/dependencies-none-2f855a">
  <img alt="Works offline" src="https://img.shields.io/badge/works-offline-b7791f">
  <a href="LICENSE"><img alt="MIT licence" src="https://img.shields.io/badge/licence-MIT-718096"></a>
</p>

<p align="center">
  <b>Remote play:</b> <a href="https://clackbox.trevatt.co">clackbox.trevatt.co</a>
  &nbsp;·&nbsp;
  <b>Docs:</b> <a href="#documentation">below</a>
  &nbsp;·&nbsp;
  <b>No hardware?</b> <a href="#try-it-without-hardware">Try the simulator</a>
</p>

---

<p align="center">
  <img src="docs/photos/clackbox.jpg" alt="The finished Clackbox: a white printed box with a telegraph key bolted to the lid" width="720">
</p>

**Clackbox is a telegraph key mounted on a box with a Raspberry Pi Pico W inside. Type a message on your phone and a
solenoid actuates the key to send it in Morse. Tap the key yourself and the letters show on the page.**

## Features

- Runs its own Wi-Fi network, so it works without a router or internet
- Used from a web page, with no app to install
- Sends typed text as Morse, and decodes what you tap
- Hold the key for 2 seconds to backspace a letter, or 3 seconds to delete a word
- A short tour, a Morse alphabet chart, and pitch and colour hints while you learn
- A friend can use your box from their own browser ([remote play](#play-with-a-friend))
- Restarts itself if it hangs, and limits how long the solenoid can stay on
- Can bleat like a goat instead of beeping ([goat mode](docs/goat-mode.md))

<table>
  <tr>
    <td align="center"><img src="docs/app-text-to-morse.png" width="300" alt="Text to Morse tab: a message is being sent, the current letter and its dots and dashes are shown"><br><sub>Sending a message</sub></td>
    <td align="center"><img src="docs/app-morse-to-text.png" width="300" alt="Morse to text tab: the letters HI have been decoded from key taps"><br><sub>Reading taps from the key</sub></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><a href="https://in03.github.io/clackbox/demo.mp4"><img src="docs/demo-thumb.jpg" width="620" alt="Demo video of the app and the key"></a><br><sub><a href="https://in03.github.io/clackbox/demo.mp4">See it in action</a> (1 minute, with sound)</sub></td>
  </tr>
</table>

## Why

I made it as a Christmas present for my Dad. (Merry Christmas Dad! ✝️🎁)
He likes vintage tech and handmade gifts. This seemed like a good challenge for me and a good gift for him.

Our agreement was second hand gifts this year, so the Soviet key was important. [I bought mine here](https://ebay.io/m/qcB33P).
In reality, any straight key should work with some design changes. I'm working on a variant that supports [a printed key](https://in03.github.io/clackbox/mk2c.html).


## Try it without hardware

The simulator runs the same web page and logic on your computer. It only needs Python. From the repo folder:

```bash
uv run dev/dev_server.py        # or: python dev/dev_server.py
```

Open http://127.0.0.1:8080, type a message and press **Send**. Click the page once first so the browser is allowed to
play sound. On the **Morse to text** tab, tap with the big key button or <kbd>Space</kbd>.

To run the tests (about 11 seconds):

```bash
uv run dev/test_morse.py
```

## How it works

```mermaid
flowchart TB
  phone["Phone or laptop<br/>(the web page)"] <-->|"Wi-Fi, the box's own network"| pico["Raspberry Pi Pico W<br/>MicroPython, serves the page"]
  pico -->|"Text to Morse"| sol["MOSFET + solenoid"]
  sol -->|"taps"| key["Telegraph key"]
  key -->|"key contact: Morse to text"| pico
  pico -->|"beeps"| spk["I2S amplifier + speaker"]
```

When sending, the Pico pulses the solenoid to move the key and plays the beep at the same time. It ignores the key
contact until it has finished, so it does not read its own taps.

When you tap the key by hand, the Pico times each press and turns it into letters.

## Build one

You need:

- a Raspberry Pi Pico W
- a telegraph key (any normally-open key)
- a small solenoid and a MOSFET driver
- an I2S amplifier and speaker
- power, and a box to put it in

With MicroPython installed on the Pico, copy the firmware across:

```bash
uvx mpremote cp firmware/config.py firmware/morse.py firmware/app.py firmware/server.py firmware/hw_pico.py firmware/audio.py firmware/goatfmt.py firmware/scales.py firmware/guard.py firmware/link.py firmware/index.html firmware/tones.html firmware/main.py :
uvx mpremote reset
```

Then join the Wi-Fi **Clackbox** (password `morsecode`) and open **http://192.168.4.1**.

| Part | Connects to |
|---|---|
| Key contact | GP0 and GND |
| Solenoid MOSFET trigger | GP16 |
| I2S amplifier | BCLK GP10, LRC GP11, DIN GP9 |

The [build guide](docs/build.md) has the parts list, full wiring, a bench test you can do before you have the key or solenoid,
and troubleshooting.

## The box

The case is 3D printed (98 × 175 × 49.5 mm) and drawn in OpenSCAD. It took about 35 revisions over three weeks, mostly
to find a way for a small solenoid to move the key.

<p align="center">
  <a href="https://in03.github.io/clackbox/f1b.html"><img src="docs/box-f1b.png" alt="Exploded view of the final box: key, lid, fishing line, board, speaker and base" width="520"></a>
</p>

In the final design, F1b, the solenoid sits in the base and pulls the key with fishing line over a small pulley wheel.

These are the versions along the way. Each link opens a 3D model you can rotate, or you can
[see them all on one page](https://in03.github.io/clackbox/).

| Model | Idea | Result |
|---|---|---|
| [v2](https://in03.github.io/clackbox/v02.html) | First flat prototype | Sizes were still guesses |
| [v16](https://in03.github.io/clackbox/v16.html) | Solenoid in a cradle, linked to the arm | Too hard to fit together, and weak at the cradle |
| [v22](https://in03.github.io/clackbox/v22.html) | Solenoid mounted from the lid | Not enough force where it met the arm |
| [D1](https://in03.github.io/clackbox/d1.html) | Two solenoids | Never tested. The tails stuck out through the base |
| [F1b](https://in03.github.io/clackbox/f1b.html) | Fishing line over a pulley | Final design |
| [G1](https://in03.github.io/clackbox/g1.html) | Solenoid pushing the arm directly | Never printed |
| [Mk2c](https://in03.github.io/clackbox/mk2c.html) | Key printed from scratch | Not tested yet |

If you want to print one, the OpenSCAD and STL files are in [`hardware/`](hardware/).
[Designing the box](docs/box-design.md) has more detail.

## Play with a friend

Plug the box into a computer by USB, open [clackbox.trevatt.co](https://clackbox.trevatt.co) in Chrome or Edge, press
**Connect my box**, then **Share with a friend**. Send them the code or link. They can use the page and tap the key from
any browser, including on a phone.

The box itself is never on the internet. Your browser passes messages between the USB cable and your friend. See
[remote play](docs/remote-play.md) for the details and for hosting the site yourself.

## Settings

Sending speed, volume, tap timing and pitch can be changed from the page, and the box remembers them. Wi-Fi name,
password, pins and the rest are in [`firmware/config.py`](firmware/config.py). See
[configuration](docs/configuration.md).

## Documentation

| Guide | Covers |
|---|---|
| [Build guide](docs/build.md) | Parts, wiring, flashing the Pico, bench test, troubleshooting |
| [Configuration](docs/configuration.md) | Settings, tap timing, pitch hints |
| [Remote play](docs/remote-play.md) | Sharing your box, limits, hosting the site |
| [Goat mode](docs/goat-mode.md) | Using your own audio clip as the beep |
| [How it works inside](docs/internals.md) | Live updates and self-protection |
| [Designing the box](docs/box-design.md) | Box versions and printing problems |
| [3D files](hardware/README.md) | What to print, and print settings |

## Project layout

```
firmware/   everything that goes on the Pico W (MicroPython and the web page)
dev/        PC-only: simulator, site builder and tests
site/       the public site: remote play (the box's page plus remote.js) and the 3D box models in site/box/
tools/      helper scripts (goat sound maker, I2S test)
hardware/   the box: OpenSCAD source and STL files
docs/       guides and images
```

## FAQ

**Does it need the internet?**
No. Only remote play does, and only on the two computers involved.

**Can I use my own key?**
Yes, if it closes a contact when pressed and the solenoid is strong enough to move its lever.
A small hand key is the easiest place to start.

**Will it teach me Morse?**
With timing tuned to real standards, it could be a useful tool to supplement training, but this is an experimental
toy more than a grounded teaching tool. You might consider checking out [Morse Pi](https://nerd-or-geek.org/Morse-Pi/)
if you are interested in something more aligned with real training. 

## Licence

[MIT](LICENSE)

## Credits

Remote play uses [PeerJS](https://peerjs.com) (MIT licence, copy in [`site/PEERJS-LICENSE`](site/PEERJS-LICENSE)). Clackbox is an independent hobby project and is not affiliated with or endorsed by Raspberry Pi Ltd.
