# How it works inside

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

## Self-protection (`guard.py`)

The box restarts itself if it runs out of memory or the key loop stops, tidies memory when nothing is beeping, and keeps a hardware watchdog fed only while the key loop is alive. Open `http://192.168.4.1/mem` to see free memory, the biggest single block available (fragmentation shows up here), the lowest of each, and why the box last restarted (stored in `crash.txt` on the Pico). Set `WATCHDOG_MS = 0` in `config.py` while you are editing over USB: with the watchdog on, a program stopped at the REPL is reset after about 8 seconds. Copy `guard.py` along with `main.py`, `app.py`, `server.py`, `hw_pico.py` and `config.py`.
