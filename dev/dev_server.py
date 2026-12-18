"""Run the whole Morse Pi app on your PC, no Pico needed.

    uv run dev/dev_server.py        then open http://127.0.0.1:8080

Type text and press Send: the "solenoid" taps a virtual key, your browser plays
the beeps, and the terminal prints each one. Use the Practice key button (or hold
Space) to test decoding. The first click on the page switches the sound on
(browsers don't allow audio before that); there's a Sound button to mute it.
"""
import asyncio
import json
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
FW = os.path.join(HERE, "..", "firmware")
sys.path.insert(0, FW)
sys.path.insert(0, HERE)

import server                      # noqa: E402
from app import MorseApp           # noqa: E402
from hw_sim import SimHW           # noqa: E402


def wav_from_raw(raw, rate=22050):
    """Wrap 16-bit mono samples in a WAV header so the browser can play them."""
    return (b"RIFF" + struct.pack("<I", 36 + len(raw)) + b"WAVEfmt " +
            struct.pack("<IHHIIHH", 16, 1, 1, rate, rate * 2, 2, 16) +
            b"data" + struct.pack("<I", len(raw)) + raw)


class SimApp(MorseApp):
    """Adds a live beep stream (Server-Sent Events) for the browser to play."""

    def __init__(self, *a, **k):
        super().__init__(*a, **k)
        self.streams["/events"] = self.beeps

    def handle(self, method, path, body):
        if method == "GET" and path.split("?")[0] == "/goat.wav" and getattr(self.hw, "goat_ok", False):
            stage = 0
            if "stage=" in path:
                try:
                    stage = int(path.split("stage=")[1].split("&")[0])
                except ValueError:
                    pass
            pcm = self.hw.goat_pcm(stage)
            if pcm is None:
                return "204 No Content", "text/plain", b""      # no such pitch version (quietly, no console error)
            return "200 OK", "audio/wav", wav_from_raw(pcm)
        return super().handle(method, path, body)

    async def beeps(self, writer):
        q = asyncio.Queue()
        self.hw.listeners.append(q)
        try:
            writer.write(b"HTTP/1.0 200 OK\r\nContent-Type: text/event-stream\r\n"
                         b"Cache-Control: no-store\r\nConnection: close\r\n\r\n")
            await writer.drain()
            while True:
                try:
                    ev = await asyncio.wait_for(q.get(), 15)
                    writer.write(b"data: " + json.dumps(ev).encode() + b"\n\n")
                except asyncio.TimeoutError:
                    writer.write(b": keepalive\n\n")
                await writer.drain()
        except Exception:
            pass                    # browser went away
        finally:
            self.hw.listeners.remove(q)


async def main(port=8080):
    goat = os.environ.get("GOAT_FILE") or os.path.join(FW, "goat.raw")   # optional sample
    app = SimApp(SimHW(goat_file=goat), os.path.join(FW, "index.html"),
                 os.environ.get("SETTINGS_FILE") or os.path.join(HERE, "sim_settings.json"))   # kept between runs
    app.start()
    srv = await server.serve(app, "127.0.0.1", port)
    print("Morse Pi simulator: http://127.0.0.1:%d   (Ctrl+C to stop)" % port)
    async with srv:
        await srv.serve_forever()


if __name__ == "__main__":
    try:
        asyncio.run(main(int(sys.argv[1]) if len(sys.argv) > 1 else 8080))
    except KeyboardInterrupt:
        pass
