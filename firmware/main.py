"""Runs automatically on power-up."""
import time

try:
    import asyncio
except ImportError:
    import uasyncio as asyncio

import network

import config
import server
from app import MorseApp
from hw_pico import PicoHW


def no_power_save(wlan):
    """The radio's power saving makes replies arrive in uneven bursts. It's a mains-or-battery box, not a phone."""
    try:
        wlan.config(pm=getattr(network.WLAN, "PM_NONE", 0xA11140))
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
    hw = PicoHW()
    app = MorseApp(hw, settings_path="settings.json")
    ip = start_wifi()
    print("MorsePi ready: http://%s:%d" % (ip, config.PORT))
    app.start()
    await server.serve(app, "0.0.0.0", config.PORT)
    while True:
        await asyncio.sleep(3600)


asyncio.run(main())
