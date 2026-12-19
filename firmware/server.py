"""Minimal HTTP server on asyncio (same code on MicroPython and CPython)."""
try:
    import asyncio
except ImportError:
    import uasyncio as asyncio


async def _client(app, reader, writer):
    try:
        req = await reader.readline()
        parts = req.decode().split() if req else []
        if len(parts) < 2:
            return
        clen = 0
        while True:
            line = await reader.readline()
            if not line or line in (b"\r\n", b"\n"):
                break
            if line[:15].lower() == b"content-length:":
                clen = int(line[15:].strip())
        live = getattr(app, "streams", {}).get(parts[1].split("?")[0])
        if live:
            await live(writer)              # a page that stays open: /stream pushes the Pi's progress
            return
        path = app.file_for(parts[0], parts[1]) if hasattr(app, "file_for") else None
        if path:
            # The page is ~40 KB: send it a piece at a time. Reading it whole (and then copying it again into
            # the send buffer) needs ~80 KB of the Pico's ~150 KB of free memory in one go, which fails.
            with open(path, "rb") as f:
                size = f.seek(0, 2)
                f.seek(0)
                writer.write(("HTTP/1.0 200 OK\r\nContent-Type: text/html; charset=utf-8\r\n"
                              "Content-Length: %d\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n"
                              % size).encode())
                buf = bytearray(1024)
                while True:
                    n = f.readinto(buf)
                    if not n:
                        break
                    writer.write(bytes(memoryview(buf)[:n]))
                    await writer.drain()
            return
        if clen > 4096:
            status, ctype, payload = "413 Payload Too Large", "text/plain", b"too big"
        else:
            body = await reader.readexactly(clen) if clen else b""
            status, ctype, payload = app.handle(parts[0], parts[1], body)
        head = ("HTTP/1.0 %s\r\nContent-Type: %s\r\nContent-Length: %d\r\n"
                "Cache-Control: no-store\r\nConnection: close\r\n\r\n"
                % (status, ctype, len(payload)))
        writer.write(head.encode())
        if payload:
            writer.write(payload)
        await writer.drain()
    except Exception as e:
        print("http error:", e)
        if isinstance(e, MemoryError):
            import gc
            gc.collect()                # free what we can so the next request has room
    finally:
        try:
            writer.close()
            await writer.wait_closed()
        except Exception:
            pass


async def serve(app, host, port):
    async def cb(reader, writer):
        await _client(app, reader, writer)

    return await asyncio.start_server(cb, host, port)
