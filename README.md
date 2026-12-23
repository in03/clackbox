<p align="center">
  <img src="docs/banner.png" alt="Clackbox: a telegraph key that types back" width="100%">
</p>

<p align="center">
  <em>Type a message and a real Morse key taps it out. Tap the key and your words appear on screen.</em>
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
  <b>No hardware?</b> <a href="#try-it-in-a-minute-no-hardware-needed">Try the simulator</a>
</p>

---

**Clackbox** is a desk-sized Morse telegraph. A Raspberry Pi Pico W lives inside a box with a real
telegraph key on the lid. A solenoid taps the key by itself, and a small speaker beeps every dot and dash.

It makes Morse code something you can *see, hear and feel*:

- **Text to Morse.** Join the box's Wi-Fi, open a web page, type a message and press Send. The key clacks it out, one dot and dash at a time.
- **Morse to text.** Tap the key yourself. The box listens, works out each letter and writes your message on the page.
- **Remote play.** A friend on the other side of the world opens a link, taps their screen, and *your* key moves.

It started as a handmade gift and works as a conversation piece, a teaching toy and a way to
get kids curious about Morse. It is a gadget first. It is not a licence-exam trainer.

<table>
  <tr>
    <td align="center"><img src="docs/app-text-to-morse.png" width="300" alt="Text to Morse tab: a message is being sent, the current letter and its dots and dashes are shown"><br><sub><b>Text to Morse</b><br>Watch the dots and dashes go out.</sub></td>
    <td align="center"><img src="docs/app-morse-to-text.png" width="300" alt="Morse to text tab: the letters HI have been decoded from key taps"><br><sub><b>Morse to text</b><br>Tap the key, read your words.</sub></td>
  </tr>
</table>

## Highlights

- **Nothing to set up.** The box makes its own Wi-Fi. Join it, open one page, done. No app, no account, no internet.
- **Both directions.** Type to send, tap to receive, with a hold-to-fix gesture so a slip of the finger isn't a disaster.
- **Learn as you go.** A first-visit tour, a pull-up Morse alphabet card, and pitch and colour cues while you hold the key.
- **Remote play.** Share a code and a friend can drive your box from their browser. Only one of you has control at a time, and either of you can take it.
- **Built to survive.** A watchdog restarts the box if it ever hangs, and the solenoid can't be left on long enough to burn out.
- **Hackable.** Plain MicroPython and one settings file. The whole thing also runs on your PC as a simulator, with tests.
- **Silly option.** Swap the beep for a goat. See [goat mode](docs/goat-mode.md).

## Try it in a minute (no hardware needed)

The simulator runs the same web page and the same logic on your computer, using only Python's standard library. From the repo folder:

```bash
uv run dev/dev_server.py        # then open http://127.0.0.1:8080
```

Type a message and press **Send**. Your browser beeps the Morse (click the page once so it is allowed
to make sound). On the **Morse to text** tab, press the big key button, or hold <kbd>Space</kbd>, to tap.

Plain `python dev/dev_server.py` works too. To run the checks (about 11 seconds):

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

**Sending:** the Pico pulses the solenoid, which works the key's lever, and sounds the speaker in step. It ignores the
key while it does, so it never reads its own taps back.

**Receiving:** tap the key by hand and the Pico reads its contact, times each press and writes the letters on the page.

## Build one

You need a **Raspberry Pi Pico W**, a **telegraph key** (any normally-open key works), a small **solenoid**
with a MOSFET driver, an **I2S amplifier** and a **speaker**, plus power and a box to put it all in.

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

The [build guide](docs/build.md) has the parts list, full wiring, a no-parts bench test and troubleshooting.

## The box

The case is 3D printed (98 × 175 × 49.5 mm) and modelled in OpenSCAD. Getting a vintage key to sit on a lid
with a solenoid that can really move it took **about 35 revisions in three weeks**.

<p align="center">
  <a href="https://in03.github.io/clackbox/f1b.html"><img src="docs/box-f1b.png" alt="The final box design, exploded: key, lid, solenoid line, board, speaker and base" width="520"></a>
  <br><sub><b>F1b</b>, the final design: a solenoid in the base pulls the key with a fishing line over a sheave.</sub>
</p>

**Explore the prototyping journey** in interactive 3D ([all on one page](https://in03.github.io/clackbox/)):

| Model | What it tried | How it went |
|---|---|---|
| [v2](https://in03.github.io/clackbox/v02.html) | First flat prototype | A first look, with guessed sizes |
| [v16](https://in03.github.io/clackbox/v16.html) | Solenoid in a cradle, linked to the arm | Too hard to integrate, weak at the cradle |
| [v22](https://in03.github.io/clackbox/v22.html) | Solenoid mounted from the lid, on the key's studs | Good in theory, not enough force |
| [D1](https://in03.github.io/clackbox/d1.html) | Two solenoids | Never tested: the tails poked through the base |
| [**F1b**](https://in03.github.io/clackbox/f1b.html) | Fishing line and sheave | **The final design** |
| [G1](https://in03.github.io/clackbox/g1.html) | Solenoid upright, pushing the arm directly | Never printed |
| [Mk2c](https://in03.github.io/clackbox/mk2c.html) | All-printed key, better solenoid placement | Untested concept |

**Want to print one?** The OpenSCAD source and STL files for every version are in [`hardware/`](hardware/).
[Designing the box](docs/box-design.md) has the longer story.

## Play with a friend

Plug the box into a computer by USB, open **[clackbox.trevatt.co](https://clackbox.trevatt.co)** in Chrome or
Edge, press **Connect my box**, then **Share with a friend**. Send them the code or link. They can use the
page, and tap the key, from any browser, phone included.

The box never goes on the internet. Your computer's browser relays between the USB cable and your friend.
See [remote play](docs/remote-play.md) for how it works and how to host the site yourself.

## Make it yours

Everything adjustable lives in [`firmware/config.py`](firmware/config.py): sending speed, how long a press counts
as a dash, the note you hear, the pitch scale, volume, Wi-Fi name and password, and more. Most of it can also
be changed live from the page, and the box remembers your choices. Details are in the
[configuration guide](docs/configuration.md).

## Documentation

| Guide | What is in it |
|---|---|
| [Build guide](docs/build.md) | Parts, wiring, flashing the Pico, a bench test without a key or solenoid, troubleshooting |
| [Configuration](docs/configuration.md) | Every setting, how taps are read, pitch hints, saved settings |
| [Remote play](docs/remote-play.md) | Sharing your box over the internet, limits, running your own copy of the site |
| [Goat mode](docs/goat-mode.md) | Turning your own audio clip into a beep |
| [How it works inside](docs/internals.md) | Live updates, self-protection, the tests |
| [Designing the box](docs/box-design.md) | The printed case: 35 revisions, seven 3D models to explore, what went wrong |
| [3D files](hardware/README.md) | OpenSCAD and STL for each version, which to print, print settings |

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
No. Text to Morse and Morse to text work with nothing but the box and a phone. Only remote play needs a connection, and only on the two computers involved.

**Can I use my own key?**
Yes. Any Morse key that closes a contact when pressed works. The solenoid has to be able to move its lever, so a small hand key is the easiest place to start.

**Is it a good way to learn Morse?**
It is a good way to get a feel for it: the rhythm, the sound, the tap. It does not include a structured course or the tuned timing that serious training uses. Think of it as a toy that makes you curious.

**Why is it called Clackbox?**
Listen to it.

## Licence

[MIT](LICENSE). Use it, change it and share it, as long as the licence notice stays with it.

## Credits

Remote play uses [PeerJS](https://peerjs.com) (MIT licence, copy in [`site/PEERJS-LICENSE`](site/PEERJS-LICENSE)). Clackbox is an independent hobby project and is not affiliated with or endorsed by Raspberry Pi Ltd.
