"""Keeps the box running without anyone unplugging it.

* feeds the hardware watchdog, but only while the key loop is still ticking
* tidies memory when nothing is beeping, and remembers the lowest free memory it has seen
* restarts the Pico if it runs out of memory or a core task dies, after writing why to crash.txt
Open http://192.168.4.1/mem to read the numbers and the last crash.
Pure Python: the PC tests drive it with a fake watchdog and a fake reset.
"""
import gc

try:
    import asyncio
except ImportError:
    import uasyncio as asyncio

STUCK_TICKS = 5         # seconds with no key-loop activity before we give up and restart
OOM_LIMIT = 2           # failed requests within OOM_WINDOW seconds that cause a restart
OOM_WINDOW = 60
LOG = "crash.txt"


def biggest_block(limit=131072):
    """The largest single block the heap can hand out right now, to the nearest KB. -1 where we can't tell (PC).
    Fragmented memory fails big requests while plenty is 'free', so this is the number to watch."""
    try:
        free = gc.mem_free()
    except AttributeError:
        return -1
    gc.collect()
    lo, hi = 0, min(free, limit) // 1024
    while lo < hi:
        mid = (lo + hi + 1) // 2
        b = None
        try:
            b = bytearray(mid * 1024)
            ok = True
        except MemoryError:
            ok = False
        b = None
        gc.collect()
        if ok:
            lo = mid
        else:
            hi = mid - 1
    return lo * 1024


class Guard:
    def __init__(self, app, wdt=None, reset=None, log_path=LOG, period_ms=1000):
        self.app, self.wdt, self.reset = app, wdt, reset
        self.log_path, self.period_ms = log_path, period_ms
        self.ticks = 0
        self.min_free = None
        self.min_block = None
        self._beat = -1
        self._stuck = 0
        self.oom_count = 0
        self._oom_tick = 0
        app.oom_fn = self.note_oom
        self.last_crash = self._read_log()
        app.status_fn = self.report

    # ---- crash log -----------------------------------------------------------------------------------
    def _read_log(self):
        try:
            with open(self.log_path) as f:
                return f.read(200)
        except Exception:
            return ""

    def _write_log(self, why):
        why = why[:200]                 # one small file, overwritten: it can never grow
        if why == self._read_log():
            return                      # same reason again: don't wear the flash in a restart loop
        try:
            with open(self.log_path, "w") as f:
                f.write(why)
        except Exception:
            pass                    # no room or no file system: still restart

    def report(self):
        try:
            free, used = gc.mem_free(), gc.mem_alloc()
        except AttributeError:      # CPython (PC tests)
            free = used = -1
        block = self._note_block()
        return ("free=%d used=%d lowest_free=%s\nbiggest_block=%d lowest_block=%s\nuptime_s=%d\nlast restart reason: %s\n"
                % (free, used, self.min_free, block, self.min_block, self.ticks * self.period_ms // 1000,
                   self.last_crash or "none"))

    def _note_block(self):
        block = biggest_block()
        if block >= 0 and (self.min_block is None or block < self.min_block):
            self.min_block = block
        return block

    # ---- restart -------------------------------------------------------------------------------------
    def crash(self, why):
        """Tap off, beep off, note why, restart. Does nothing more if there is no reset (PC)."""
        print("GUARD restart:", why)
        try:
            self.app.hw.solenoid(False)
            self.app.hw.tone(False)
        except Exception:
            pass
        self._write_log(why)
        if self.reset:
            self.reset()

    def note_oom(self):
        """A web request ran out of memory. Once is a blip, twice within a minute means memory is stuck: restart."""
        if self.oom_count and self.ticks - self._oom_tick > OOM_WINDOW:
            self.oom_count = 0
        self.oom_count += 1
        self._oom_tick = self.ticks
        if self.oom_count >= OOM_LIMIT:
            self.crash("web requests out of memory %d times" % self.oom_count)

    def on_exception(self, loop, context):
        """asyncio calls this when a task dies with nobody waiting for it (it used to be a silent death)."""
        exc = context.get("exception") if context else None
        print("GUARD task error:", repr(exc), context.get("message") if context else "")
        if isinstance(exc, MemoryError):
            gc.collect()
            self.crash("out of memory in a task")
        else:
            self._write_log("task error: %r" % (exc,))

    def install(self, loop=None):
        loop = loop or asyncio.get_event_loop()
        loop.set_exception_handler(self.on_exception)

    # ---- the loop ------------------------------------------------------------------------------------
    def tick(self):
        """One second of housekeeping. Returns False once it has asked for a restart."""
        self.ticks += 1
        beat = self.app.beat
        self._stuck = self._stuck + 1 if beat == self._beat else 0
        self._beat = beat
        if self._stuck >= STUCK_TICKS:
            self.crash("key loop stopped")
            return False
        if self.wdt:
            self.wdt.feed()
        try:
            if self.app.is_idle() and (self.ticks % 5 == 0 or gc.mem_free() < 40000):
                gc.collect()
            free = gc.mem_free()
        except AttributeError:      # CPython (PC tests)
            return True
        if self.min_free is None or free < self.min_free:
            self.min_free = free
        if self.ticks % 30 == 0 and self.app.is_idle():
            self._note_block()          # watch the biggest block over time, not only when /mem is opened
        if self.ticks % 60 == 0:
            print("mem free=%d lowest=%d biggest_block=%s lowest_block=%s" % (free, self.min_free, biggest_block(), self.min_block))
        return True

    async def run(self):
        while True:
            await asyncio.sleep(self.period_ms / 1000)
            if not self.tick():
                return
