/* A pretend Web Serial port for testing remote.js without a box: bytes go to / come from the dev server's Link. */
(function () {
  const port = {
    getInfo: () => ({usbVendorId: 0x2e8a}),
    async open() {
      this.readable = new ReadableStream({
        start(c) { this.es = new EventSource("/_serial/r"); this.es.onmessage = e => c.enqueue(new TextEncoder().encode(JSON.parse(e.data))); },
        cancel() { this.es.close(); },
      });
      this.writable = new WritableStream({write(chunk) { return fetch("/_serial/w", {method: "POST", body: new TextDecoder().decode(chunk)}); }});
    },
    async setSignals() {}, async close() {},
  };
  const sp = {requestPort: async () => port, getPorts: async () => [], addEventListener() {}};
  Object.defineProperty(navigator, "serial", {value: sp, configurable: true});
})();
