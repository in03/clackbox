"""Runs automatically on power-up."""
import gc
import time

try:
    import asyncio
except ImportError:
    import uasyncio as asyncio

import machine
import network

import config
import server
from app import MorseApp
from hw_pico import PicoHW
from guard import Guard


def no_power_save(wlan):
    """The radio's power saving makes replies arrive in uneven bursts. It's a mains-or-battery box, not a phone."""
    try:
        wlan.config(pm=getattr(network.WLAN, "PM_NONE", 0xA11140))
    except Exception:
        pass


def set_country():
    """Unset, the radio uses the most cautious worldwide rules (fewer channels, lower power)."""
    if not config.WIFI_COUNTRY:
        return
    try:
        network.country(config.WIFI_COUNTRY)
    except Exception:
        try:
            import rp2
            rp2.country(config.WIFI_COUNTRY)        # older MicroPython builds
        except Exception:
            pass


def start_ap():
    ap = network.WLAN(network.AP_IF)
    ap.config(essid=config.AP_SSID, password=config.AP_PASSWORD)
    ap.active(True)
    no_power_save(ap)
    while not ap.active():
        time.sleep(0.1)
    return ap.ifconfig()[0]


def start_wifi():
    set_country()
    if config.WIFI_MODE == "sta" and config.STA_SSID:
        try:
            network.hostname(config.HOSTNAME)
        except Exception:
            pass
        wlan = network.WLAN(network.STA_IF)
        wlan.active(True)
        no_power_save(wlan)
        wlan.connect(config.STA_SSID, config.STA_PASSWORD)
        for _ in range(40):
            if wlan.isconnected():
                return wlan.ifconfig()[0]
            time.sleep(0.5)
        wlan.active(False)
        print("Home wifi failed, falling back to access point")
    return start_ap()


async def main():
    gc.collect()
    gc.threshold(gc.mem_free() // 4 + gc.mem_alloc())     # tidy up as we go, not only when memory runs out
    hw = PicoHW()
    app = MorseApp(hw, settings_path="settings.json")
    ip = start_wifi()
    print("Clackbox ready: http://%s:%d" % (ip, config.PORT))
    app.start()
    try:
        import link
        link.start(app)             # USB serial: a computer on the cable can drive the box (see link.py)
    except Exception as e:
        print("serial link off:", e)
    await server.serve(app, "0.0.0.0", config.PORT)
    guard = Guard(app, reset=machine.reset)
    guard.install()
    if config.WATCHDOG_MS:                  # only now: wifi start-up can take a while, and a watchdog can't be stopped
        guard.wdt = machine.WDT(timeout=min(8388, config.WATCHDOG_MS))
    asyncio.create_task(guard.run())
    while True:
        await asyncio.sleep(3600)


try:
    asyncio.run(main())
except Exception as e:                      # a crash at start-up stays visible; a later one restarts the box
    import sys
    sys.print_exception(e)
    if time.ticks_ms() > 15000:
        try:
            with open("crash.txt", "w") as f:
                f.write("main stopped: %r" % (e,))
        except Exception:
            pass
        machine.reset()
    raise
