"""USB serial link: a computer can drive the box over the USB cable, the same way a phone does over wifi.

The computer sends one JSON object per line and the box answers the same way:

    -> {"i":7,"m":"POST","p":"/send","b":{"text":"SOS"}}       a request, like an HTTP one
    <- {"i":7,"c":200,"b":{...state...}}                         its answer (i is echoed back)
    <- {"ev":"s","d":{...state...}}                              pushed whenever anything changes (like /stream)
    <- {"ev":"e","d":[k,i,on,ms]}                                a dot, dash or gap just began while sending
    -> {"hello":1}                                               opens a session (the box answers {"ev":"hello"} and the state)
    -> {"ping":1}                                                every few seconds, so the box knows someone is there

The box says nothing until the computer has spoken, and stops again when the pings stop, so a cable that is only
providing power never makes it wait on a port nobody reads. Lines that aren't JSON (boot messages and the like) are
ignored in both directions. Only plain ASCII goes over the cable: a stray byte 3 would stop the program (Ctrl-C).
The remote key (/rkey) is accepted here and nowhere else.
"""
import json
import sys

try:
    import asyncio
except ImportError:
    import uasyncio as asyncio

IDLE_MS = 7000          # no line for this long and the link is considered gone
MAX_LINE = 1200


async def _sleep_ms(ms):
    await asyncio.sleep(ms / 1000)


class StdIO:
    """The USB serial port, read without waiting. The Pico's stdin/stdout are the USB port."""

    def __init__(self):
        import select
        self.poll = select.poll()
        self.poll.register(sys.stdin, select.POLLIN)

    def read(self):
        out, n = "", 0
        while n < 200 and self.poll.poll(0):
            c = sys.stdin.read(1)
            if not c:
                break
            out += c
            n += 1
        return out

    def write(self, text):
        sys.stdout.write(text)


class Link:
    def __init__(self, app, io):
        self.app, self.io = app, io
        self.seen = 0               # app.clock when the computer last said anything
        self.buf = ""

    # ---- out ----------------------------------------------------------------
    def send(self, text):
        """One line to the computer (only while one is listening)."""
        if self.app._link is self:
            self.io.write(text + "\n")

    # ---- in -----------------------------------------------------------------
    def feed(self, chunk):
        """Take whatever has arrived; handle each complete line."""
        self.buf += chunk
        while True:
            i = self.buf.find("\n")
            if i < 0:
                break
            line, self.buf = self.buf[:i], self.buf[i + 1:]
            self.line(line.strip())
        if len(self.buf) > MAX_LINE:
            self.buf = ""

    def line(self, line):
        if not line or line[0] != "{" or len(line) > MAX_LINE:
            return
        try:
            m = json.loads(line)
        except Exception:
            return
        if not isinstance(m, dict):
            return
        app = self.app
        self.seen = app.clock
        if app._link is None or "hello" in m:           # "hello" opens a session, even if the last one never closed
            app._rkey(False)
            app._link = self
            self.io.write('{"ev":"hello","v":1}\n')
            app._push_state()
        if "i" not in m:
            return                                          # a ping
        i = m["i"]
        try:
            body = json.dumps(m["b"]).encode() if "b" in m else b""
            status, ctype, payload = app.handle(str(m.get("m", "GET")), str(m.get("p", "/")), body, True)
            code = int(status[:3])
            if ctype == "application/json":
                self.io.write('{"i":%d,"c":%d,"b":%s}\n' % (i, code, payload.decode()))
            else:
                self.io.write('{"i":%d,"c":%d}\n' % (i, code))
        except Exception:
            self.io.write('{"i":%s,"c":500}\n' % json.dumps(i))

    async def run(self):
        app = self.app
        while True:
            chunk = self.io.read()
            if chunk:
                self.feed(chunk)
                await _sleep_ms(2)
                continue
            if app._link is self and app.clock - self.seen > IDLE_MS:
                app._link = None                            # the computer went away
                app._rkey(False)                            # ...so the key it was holding is let go
            await _sleep_ms(5 if app._link is self else 25)


def start(app, io=None):
    ln = Link(app, io or StdIO())
    asyncio.create_task(ln.run())
    return ln
