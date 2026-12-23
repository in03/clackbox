# Remote play

Someone far away, such as a friend on a video call, can use the page and tap your box's key. The box itself is never
on the internet. It stays on its USB cable and your computer's browser passes messages back and forth.

```
 Friend's browser  <--- WebRTC (PeerJS) --->  your browser  <--- USB serial --->  box
   (any browser)                              (Chrome or Edge)
```

## Using it

1. Plug the box into your computer by USB. Open **[clackbox.trevatt.co](https://clackbox.trevatt.co)** in **Chrome or Edge** (Web Serial needs them, and needs `https`, so it can't run from `http://192.168.4.1`). Close Thonny and `mpremote` first: only one program can use the port.
2. Press **Connect my box**, pick the Pico, then **Share with a friend**. You get a 6-character code and a link.
3. Your friend opens the link (any browser, phone included) or types the code. A bar shows "Friend connected" with a Disconnect button.

### Who is in control

Only one of you controls the box at a time. The other screen follows along, including what is typed and which tab is open.
Each side shows who has control ("You're controlling" or "Friend controlling") and a **Take control** button, so you
can hand it back and forth.

The person in control can send and stop messages, clear, backspace or delete a word, change settings, beep, and tap the
key. Their **Hold to tap** button (or <kbd>Space</kbd>) works the box's real key through the solenoid. Nothing else is
exposed to the friend.

## Limits and safety

- **Solenoid limit:** never held on for more than `SOL_MAX_ON_MS` (10 s). Then it lets go, refuses to move for `SOL_COOLDOWN_MS` (30 s), and both pages show "Solenoid too hot. Please wait and try again later."
- An unused code expires after 15 minutes.
- Only one friend at a time. If they drop mid-tap the key is let go.
- `/rkey` (hold the solenoid down) is accepted **only** over the USB link. Over Wi-Fi it answers 403.

## How it works

- `firmware/link.py` reads JSON lines from the USB serial port and tunnels the normal web API over it, and pushes state the way `/stream` does. It says nothing until the page speaks, and stops when the pings stop.
- `site/remote.js` is the Web Serial side plus WebRTC (via PeerJS) between the two browsers.
- Taps are timestamped by the friend's browser and replayed on yours `PLAYOUT` ms later (150 by default, `?delay=` in the URL to try another), so their dots and dashes keep their length. The friend hears their own tap straight away.
- Matchmaking uses PeerJS's free public server and free STUN/TURN relays. If they prove flaky, run your own `peer` server and add `{host, port, path, secure}` to `PEER` in `remote.js`. A relay (TURN) is only needed for the roughly 1 in 5 networks that block direct connections.

## Hosting the site yourself

```bash
python dev/build_site.py
```

This makes `site/dist/`: the box's own page plus PeerJS and `remote.js`. It is plain static files, so upload that
folder to Vercel or anything that serves https. `site/vercel.json` is included.

## Testing without a box

```bash
python dev/dev_server.py
python dev/build_site.py
```

Then open `http://127.0.0.1:8080/remote`. `dev/serial_mock.js` is a pretend Web Serial port for browser tests.
