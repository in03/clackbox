/* Clackbox remote: lets the page drive a box over USB (Web Serial) and share it with a friend's browser (WebRTC).
   Loaded only on the public site, before the page's own script (dev/build_site.py puts it there).

   The page asks window.TR for three things: api(path, body), live(onState, onTap) and key(down).
   Whichever way is connected answers them: the USB cable to the box (host), or the host's browser (guest). */
(function () {
"use strict";
const Q = new URLSearchParams(location.search);
const PLAYOUT = +Q.get("delay") || 150;                 // ms the host holds a friend's taps back, so their rhythm survives the trip
const ID = "morsepi-";
const ALPHA = "23456789ABCDEFGHJKMNPQRSTUVWXYZ";        // no 0/O, 1/I/L
const PICO = 0x2e8a;                                    // Raspberry Pi's USB vendor id
const PEER = Q.get("peerhost") ? {host: Q.get("peerhost"), port: +Q.get("peerport") || 9000, path: "/", secure: false} : {};
const ALLOWED = {"GET /state": 1, "POST /send": 1, "POST /stop": 1, "POST /clear": 1, "POST /settings": 1, "POST /beep": 1};
const $ = id => document.getElementById(id);
const now = () => performance.now();
const ascii = s => s.replace(/[\u007f-\uffff]/g, c => "\\u" + ("0000" + c.charCodeAt(0).toString(16)).slice(-4));   // only ASCII goes down the cable

/* ---------- what the page talks to ---------- */
const H = {s: null, e: null};                           // the page's handlers for pushed state and taps
const TR = window.TR = {
  cur: null,                                            // the connected way: {api, key}
  api: (p, b) => TR.cur ? TR.cur.api(p, b) : Promise.reject(new Error("not connected")),
  live: (s, e) => { H.s = s; H.e = e; },
  key: d => { if (TR.cur) TR.cur.key(d); },
};
let lastState = null;
const onS = s => { lastState = s; H.s && H.s(s); };
const onE = e => { H.e && H.e(e); };

/* ---------- the box on the USB cable ---------- */
class SerialBox {
  constructor() { this.pend = new Map(); this.n = 0; this.buf = ""; this.up = false; this.taps = []; this.state = []; }
  async open(port) {
    this.port = port;
    await port.open({baudRate: 115200});
    try { await port.setSignals({dataTerminalReady: true, requestToSend: true}); } catch (e) {}
    this.writer = port.writable.getWriter();
    this.enc = new TextEncoder();
    this.reading = this.readLoop();
    const t0 = now();
    while (!this.up && now() - t0 < 5000) {            // knock until the box answers
      this.write({hello: 1});
      await new Promise(r => setTimeout(r, 300));
    }
    if (!this.up) { await this.close(); throw new Error("The box didn't answer. Is it plugged in and running the Clackbox software? Unplug it, plug it back in and try again."); }
    this.pinger = setInterval(() => this.write({ping: 1}), 2000);
  }
  write(obj) { return this.writer.write(this.enc.encode(ascii(JSON.stringify(obj)) + "\n")).catch(() => {}); }
  async readLoop() {
    const dec = new TextDecoder();
    try {
      this.reader = this.port.readable.getReader();
      for (;;) {
        const {value, done} = await this.reader.read();
        if (done) break;
        this.feed(dec.decode(value, {stream: true}));
      }
    } catch (e) {}
    this.gone();
  }
  feed(t) {
    this.buf += t;
    let i;
    while ((i = this.buf.indexOf("\n")) >= 0) {
      const l = this.buf.slice(0, i).trim();
      this.buf = this.buf.slice(i + 1);
      if (l[0] === "{") { try { this.line(JSON.parse(l)); } catch (e) {} }
    }
    if (this.buf.length > 20000) this.buf = "";
  }
  line(m) {
    if (m.ev === "hello") this.up = true;
    else if (m.ev === "s") { onS(m.d); if (guestSend) guestSend({t: "s", d: m.d}); }
    else if (m.ev === "e") { onE(m.d); if (guestSend) guestSend({t: "e", d: m.d}); }
    else if (m.i !== undefined) {
      const p = this.pend.get(m.i);
      if (!p) return;
      this.pend.delete(m.i); clearTimeout(p.t);
      if (m.c >= 200 && m.c < 300 && m.b) { m.b.__a = p.a; p.res(m.b); } else p.rej(new Error("box said " + m.c));
    }
  }
  request(method, path, body) {
    return new Promise((res, rej) => {
      const i = ++this.n, a = now();
      const t = setTimeout(() => { this.pend.delete(i); rej(new Error("timeout")); }, 3500);
      this.pend.set(i, {res, rej, t, a});
      const m = {i, m: method, p: path};
      if (body !== undefined) m.b = body;
      this.write(m);
    });
  }
  async close() {
    clearInterval(this.pinger); this.pinger = 0;
    try { await this.reader.cancel(); } catch (e) {}
    try { this.reader && this.reader.releaseLock(); } catch (e) {}
    try { this.writer && this.writer.releaseLock(); } catch (e) {}
    try { await this.port.close(); } catch (e) {}
  }
  gone() {
    clearInterval(this.pinger); this.pinger = 0;
    this.pend.forEach(p => { clearTimeout(p.t); p.rej(new Error("closed")); });
    this.pend.clear();
    if (this.onGone) this.onGone();
  }
}

/* ---------- the panel ---------- */
const css = document.createElement("style");
css.textContent = `
#rmt{position:fixed;inset:0;z-index:70;display:flex;align-items:flex-start;justify-content:center;padding:70px 14px 14px;background:rgba(6,4,2,.88);overflow:auto}
#rmt .rcard{width:100%;max-width:460px;padding:22px;border-radius:6px;background:#241c14;border:1px solid #060403;box-shadow:0 10px 40px rgba(0,0,0,.7),inset 0 1px 0 rgba(255,255,255,.08)}
#rmt h2{margin:0 0 6px;font:700 24px/1.2 var(--sans)} #rmt h3{margin:20px 0 6px;font:700 17px/1.3 var(--sans)}
#rmt p{margin:0 0 .7em;color:var(--text)} #rmt .row{display:flex;gap:10px;align-items:stretch} #rmt .btn{margin:0}
#rcode{flex:1;min-width:0;padding:10px 12px;font:700 22px/1 var(--mono);letter-spacing:.25em;text-transform:uppercase;text-align:center;color:var(--paper);background:#0d0a07;border:1px solid #060403;border-radius:4px}
#rskip{display:block;margin:6px auto 0;padding:6px 10px;background:none;border:0;color:var(--mute);text-decoration:underline;cursor:pointer;font:inherit;font-size:14px}
#rmsg{color:#ffcfb8;min-height:1.4em} #rmt hr{border:0;border-top:1px solid #3a2e1f;margin:20px 0 0}
#rbar{display:flex;flex-wrap:wrap;gap:8px 12px;align-items:center;margin:0 16px 10px;padding:8px 12px;border-radius:6px;background:#0d0a07;border:1px solid #060403;color:var(--text);font-size:14px}
#rbar b{font:700 17px/1 var(--mono);letter-spacing:.18em;color:var(--paper)} #rbar .sp{flex:1}
#rbar .btn{padding:7px 12px;font-size:14px;margin:0}
#rbar .who{display:inline-flex;align-items:center;gap:8px;padding:5px 11px;border-radius:14px;font-weight:600;background:#1b1611;border:1px solid #3a2e1f;white-space:nowrap}
#rbar .who.me{color:#c9f0b8;border-color:#2f6a1d} #rbar .who.them{color:#ffd58a;border-color:#a65f00}
#rbar .btn.dim{opacity:.5;box-shadow:none}
#rbar{gap:8px;padding:8px 10px}
#rbar .btn{min-height:36px;padding:6px 14px;box-shadow:0 2px 0 rgba(0,0,0,.65),inset 0 1px 0 rgba(255,255,255,.22)}
#rbar .btn:active:not(:disabled){transform:translateY(2px);box-shadow:inset 0 1px 0 rgba(255,255,255,.2)}
#rbar .g{display:flex;flex:1 0 100%;flex-wrap:wrap;align-items:center;gap:6px 8px;min-width:0}
#rbar .g.c .who{flex:1 1 0;min-width:0;justify-content:flex-start}
#rbar .g.c .btn{flex:0 0 auto}
#rbar .g.a .btn{flex:1 1 0;min-width:0}
#rbar:not([hidden])~#banner{display:none!important}
@media(max-width:560px){#rbar{margin:0 10px 10px}}
@media(max-width:360px){#rbar{font-size:13px}#rbar b{font-size:15px;letter-spacing:.1em}#rbar .who{padding:5px 8px;gap:6px}#rbar .btn{font-size:13px}#rrtt{display:none}}
body.viewonly #simkey,body.viewonly #send,body.viewonly #stop,body.viewonly #clr,body.viewonly #rxclr{opacity:.45}
body.viewonly #msg{caret-color:transparent}
#sheet .sbody h2{padding-right:96px}
#sheet .gh{position:absolute;top:18px;right:16px;padding:4px 10px;border:1px solid #9a8450;border-radius:14px;color:#5a4620;text-decoration:none;font-size:13px;line-height:1.4}
`;
document.head.appendChild(css);

const ov = document.createElement("div");
ov.id = "rmt"; ov.hidden = true;                      // not until the tour is done (see offer)
ov.innerHTML = `<div class="rcard">
<h2>Connect</h2>
<h3>I have the box</h3>
<p id="rhow">Use it over its USB cable, no Wi-Fi needed. Once it is connected you can also share it with a friend.</p>
<button id="rconn" class="btn dark">Connect my box</button>
<hr>
<h3>Join a friend</h3>
<p>Have a code from someone sharing their box?</p>
<div class="row"><input id="rcode" maxlength="6" placeholder="CODE" autocomplete="off" autocapitalize="characters" spellcheck="false" aria-label="Code"><button id="rjoin" class="btn">Join</button></div>
<p id="rmsg" role="status"></p>
<button id="rskip" class="skip">Not now</button>
</div>`;
const bar = document.createElement("div");
bar.id = "rbar"; bar.hidden = true;
const msg = t => { $("rmsg").textContent = t || ""; };
const setBar = html => { bar.innerHTML = html; bar.hidden = !html; };
const place = () => {
  document.body.appendChild(ov);
  const b = $("banner"); if (b) b.parentNode.insertBefore(bar, b);
  const bn = $("banner"); if (bn) bn.textContent = "Lost the connection to the box. Trying to reconnect\u2026";
};
place();
if (!navigator.serial) {
  $("rconn").disabled = true;
  $("rhow").textContent = "Connecting a box needs Chrome or Edge on a computer. To join a friend, use the code below.";
}
const hash = (location.hash || "").replace("#", "").toUpperCase();
if (/^[A-Z0-9]{4,8}$/.test(hash)) $("rcode").value = hash;
const hide = () => { ov.hidden = true; };
const show = () => { ov.hidden = false; };

/* The connect panel waits for the first-visit tour to finish, then appears once. "Not now" leaves a small bar to open it again. */
let asked = false;
const idle = () => {
  if (box || (gconn && gconn.open)) return;
  setBar('<span>Not connected</span><span class="sp"></span><button class="btn dark" id="ropen">Connect\u2026</button>');
  $("ropen").onclick = () => { setBar(""); show(); };
};
const skip = () => { hide(); idle(); };
$("rskip").onclick = skip;
addEventListener("keydown", e => { if (e.key === "Escape" && !ov.hidden && !(typeof hmode !== "undefined" && hmode)) skip(); });
const offer = () => { if (!asked) { asked = true; show(); } };
addEventListener("DOMContentLoaded", () => {
  if (typeof hmode !== "undefined" && hmode) {          // the tour is open: wait for it to close
    const close = window.helpClose;
    window.helpClose = function () { const was = hmode; close.apply(this, arguments); if (was && !hmode) offer(); };
  } else offer();
});

/* ---------- who has the controls ----------
   Once a friend is connected only one of the two pages can send, tap or change settings; the other follows along (same tab, same draft
   message, the box's state is already shared). Either can press Take control. The host decides who has it, so a tie can't split them. */
let ctl = "host", me = "host", lastDraft = null;
const linked = () => me === "host" ? !!guest : !!(gconn && gconn.open);
const mine = () => !linked() || ctl === me;
const peerSend = o => { try { if (me === "host") { if (guestSend) guestSend(o); } else if (gconn && gconn.open) gconn.send(o); } catch (e) {} };
function paintLock() {
  const lock = !mine();
  document.querySelectorAll(".tabs, .strip, #p-ttm, #p-mtt").forEach(el => { el.inert = lock; });
  document.body.classList.toggle("viewonly", lock);
  const b = $("rtake"), w = $("rwho");
  if (b) { b.textContent = "Take control"; b.className = mine() ? "btn dark dim" : "btn"; b.title = mine() ? "You already have control" : "Take control from your friend"; }   // always there on both sides; it only does something when your friend has control
  if (w) { w.className = "who " + (mine() ? "me" : "them"); w.innerHTML = '<i class="lamp ' + (mine() ? "ok" : "on") + '"></i>' + (mine() ? "You\u2019re controlling" : "Friend controlling"); }
  if (lock && typeof simKey === "function" && simKey.d) simKey(false);   // a key held as control moves is let go
}
const sendDraft = () => {
  if (!linked() || !mine()) return;
  const v = $("msg").value;
  if (v !== lastDraft) { lastDraft = v; peerSend({t: "draft", v}); }
};
function syncOut() { lastDraft = null; peerSend({t: "tab", v: typeof tab === "string" ? tab : "ttm"}); sendDraft(); }
function setCtl(who) { ctl = who; paintLock(); if (who === "host") dropGuestKey(); }
function takeControl() {
  if (!linked() || mine()) return;
  if (me === "host") { setCtl("host"); peerSend({t: "ctl", who: "host"}); syncOut(); }
  else { ctl = "guest"; paintLock(); peerSend({t: "take"}); syncOut(); }          // the host confirms; its answer is the one that counts
}
bar.addEventListener("click", e => { if (e.target && e.target.id === "rtake") takeControl(); });
TR.sync = {linked, mine, peerSend, sendDraft};            // for the hooks below, which sit outside this block
function onPeer(m) {                                   // control, tab and draft messages from the other page
  if (m.t === "take" && me === "host") { setCtl("guest"); peerSend({t: "ctl", who: "guest"}); }
  else if (m.t === "ctl" && me === "guest" && (m.who === "host" || m.who === "guest")) setCtl(m.who);
  else if (m.t === "tab" && !mine() && (m.v === "ttm" || m.v === "mtt") && typeof setTab === "function") setTab(m.v);
  else if (m.t === "draft" && !mine() && typeof m.v === "string") {
    const a = $("msg"), v = m.v.slice(0, 300);
    lastDraft = v;
    if (a.value !== v) { a.value = v; if (typeof updateInput === "function") updateInput(); }
  }
}

/* ---------- host: the box on USB, shared by a code ---------- */
let box = null, peer = null, guest = null, code = "", wantBox = false, guestSend = null;

async function pickPort() {
  const known = (await navigator.serial.getPorts()).filter(p => (p.getInfo().usbVendorId === PICO));
  if (known.length === 1) return known[0];
  return navigator.serial.requestPort({filters: [{usbVendorId: PICO}]});
}
$("rconn").onclick = async () => {
  msg("");
  $("rconn").disabled = true;
  try {
    const port = await pickPort();
    await connectBox(port);
    hide();
  } catch (e) {
    msg(e.name === "NotFoundError" ? "No box chosen." : e.message || String(e));
  }
  $("rconn").disabled = false;
};
async function connectBox(port) {
  const b = new SerialBox();
  b.onGone = () => {
    if (box !== b) return;
    box = null; TR.cur = null; stopShare(true);
    if (wantBox) { setBar('<span>Box unplugged. Plug it back in\u2026</span><span class="sp"></span><button class="btn dark" id="rre">Connect again</button>'); $("rre").onclick = () => { show(); }; }
  };
  await b.open(port);
  box = b; wantBox = true; RK.q.length = 0; RK.down = false;
  TR.cur = {
    api: (p, body) => box ? box.request(body === undefined ? "GET" : "POST", p, body) : Promise.reject(new Error("no box")),
    key: d => { if (d && !mine()) return; rkey(d); },
  };
  hostBar();
  box.request("GET", "/state").then(s => onS(s)).catch(() => {});
}
function hostBar() {
  if (!box) return;
  if (!peer) { setBar('<span><i class="lamp ok"></i> Box connected</span><span class="sp"></span><button class="btn" id="rshare">Share with a friend</button>'); $("rshare").onclick = startShare; return; }
  const link = location.origin + location.pathname + "#" + code;
  setBar('<div class="g i"><span>Code <b id="rc">' + (code || "\u2026") + '</b></span><span id="rst">' + (guest ? "Friend connected" : "Waiting for your friend\u2026") + '</span><span class="sp"></span></div>' +
    (guest ? '<div class="g c"><span class="who" id="rwho" role="status"></span><button class="btn dark" id="rtake"></button></div>' : "") +
    '<div class="g a"><button class="btn dark" id="rcopy">Copy link</button><button class="btn dark" id="rstop">' + (guest ? "Disconnect" : "Stop sharing") + "</button></div>");
  paintLock();
  $("rcopy").onclick = () => { (navigator.clipboard ? navigator.clipboard.writeText(link) : Promise.reject()).then(() => { $("rcopy").textContent = "Copied"; }, () => { prompt("Copy this link", link); }); };
  $("rstop").onclick = () => stopShare();
}
function makeCode() {
  const a = new Uint8Array(6); crypto.getRandomValues(a);
  return [...a].map(x => ALPHA[x % ALPHA.length]).join("");
}
function startShare() {
  if (peer) return;
  me = "host"; ctl = "host";
  code = makeCode();
  const p = peer = new Peer(ID + code, PEER);
  p.on("open", hostBar);
  p.on("error", e => {
    if (peer !== p) return;
    if (e.type === "unavailable-id") { p.destroy(); peer = null; startShare(); return; }
    setBar('<span>Couldn\'t reach the matchmaking server (' + e.type + ').</span><span class="sp"></span><button class="btn dark" id="rtry">Try again</button>');
    $("rtry").onclick = () => { stopShare(true); hostBar(); };
  });
  p.on("connection", conn => {
    if (guest) { conn.on("open", () => { conn.send({t: "busy"}); setTimeout(() => conn.close(), 300); }); return; }
    acceptGuest(conn);
  });
  setTimeout(() => { if (peer === p && !guest) { stopShare(); } }, 15 * 60 * 1000);   // an unused code expires
  hostBar();
}
function stopShare(quiet) {
  if (guest) { try { guest.close(); } catch (e) {} }
  endGuest();
  if (peer) { try { peer.destroy(); } catch (e) {} peer = null; }
  code = "";
  if (!quiet) hostBar();
}
/* a friend's key taps are replayed here a little later than they were made, with their spacing kept */
const PQ = {off: Infinity, last: 0, lastT: 0, held: false, timers: new Set()};
function playKey(m) {
  const t = now();
  PQ.off = Math.min(PQ.off + 0.001 * (t - PQ.last), t - m.at);     // the quickest the trip has been, creeping up slowly
  PQ.last = t;
  const at = Math.max(m.at + PQ.off + PLAYOUT, PQ.lastT + 1);       // never out of order
  PQ.lastT = at;
  const id = setTimeout(() => { PQ.timers.delete(id); keyBox(m.d); }, Math.max(0, at - t));
  PQ.timers.add(id);
}
function keyBox(d) {
  PQ.held = !!d;
  rkey(!!d);
}
/* The solenoid has to stay on long enough for the key's contact to close and be seen, or a quick tap moves it and says nothing.
   So every tap lasts at least MINTAP and two taps are kept TAPGAP apart; the requests wait in a line and go out in order. Longer taps go through untouched. */
const MINTAP = 70, TAPGAP = 30;
const RK = {down: false, at: 0, up: -1e9, q: [], t: 0};
function rkey(d) { RK.q.push(!!d); rkPump(); }
function rkPump() {
  clearTimeout(RK.t);
  while (RK.q.length) {
    const d = RK.q[0], t = performance.now();
    if (d === RK.down) { RK.q.shift(); continue; }                         // the box is already so
    const at = d ? RK.up + TAPGAP : RK.at + MINTAP;
    if (t < at) { RK.t = setTimeout(rkPump, at - t); return; }
    RK.q.shift(); RK.down = d; RK[d ? "at" : "up"] = t;
    if (box) box.request("POST", "/rkey", {down: d}).catch(() => {});
  }
}
function dropGuestKey() {                                // a friend's tap in flight when control moves back is dropped
  PQ.timers.forEach(clearTimeout); PQ.timers.clear();
  if (PQ.held) keyBox(false);
}
function acceptGuest(conn) {
  guest = conn; ctl = "host";
  const send = o => { try { conn.send(o); } catch (e) {} };
  conn.on("open", () => {
    hostBar();
    if (lastState) send({t: "s", d: lastState});
    send({t: "ctl", who: "host"}); syncOut();
  });
  conn.on("data", m => {
    if (!m || typeof m !== "object") return;
    if (m.t === "key") { if (ctl === "guest" || !m.d) playKey(m); }
    else if (m.t === "ping") send({t: "pong", at: m.at});
    else if (m.t === "take" || m.t === "tab" || m.t === "draft") onPeer(m);
    else if (m.t === "req") {
      const ok = ALLOWED[m.m + " " + m.p] && box && (m.m === "GET" || ctl === "guest");
      if (!ok) { send({t: "res", i: m.i, c: 403}); return; }
      box.request(m.m, m.p, m.b).then(b => { delete b.__a; send({t: "res", i: m.i, c: 200, b}); }, () => send({t: "res", i: m.i, c: 502}));
    }
  });
  conn.on("close", () => { if (guest === conn) { endGuest(); hostBar(); } });
  conn.on("error", () => { if (guest === conn) { endGuest(); hostBar(); } });
  guestSend = send;
  hostBar();
}
function endGuest() {
  guest = null; guestSend = null; ctl = "host";
  PQ.timers.forEach(clearTimeout); PQ.timers.clear(); PQ.off = Infinity; PQ.lastT = 0;
  if (PQ.held) keyBox(false);                         // a friend who vanishes mid-tap doesn't leave the key down
  paintLock();
}
/* ---------- guest: another browser on the end of a code ---------- */
let gpeer = null, gconn = null, gcode = "", gwant = false, greq = new Map(), gn = 0, gping = 0, rtt = 0, gtimer = 0;
$("rjoin").onclick = () => joinCode($("rcode").value.trim().toUpperCase());
$("rcode").onkeydown = e => { if (e.key === "Enter") $("rjoin").click(); };
function joinCode(c) {
  if (!/^[A-Z0-9]{4,8}$/.test(c)) { msg("That doesn't look like a code."); return; }
  msg("Connecting\u2026");
  $("rjoin").disabled = true;
  gcode = c; gwant = true; me = "guest"; ctl = "host";
  gpeer = new Peer(PEER);
  gpeer.on("open", () => dial(true));
  gpeer.on("error", e => {
    if (e.type === "peer-unavailable") { fail("No box is sharing that code. Check it with your friend."); return; }
    fail("Couldn't connect (" + e.type + ").");
  });
}
function fail(t) {
  if (gconn && gconn.open) return;
  $("rjoin").disabled = false;
  if (!ov.hidden) msg(t);
}
function dial(first) {
  if (!gwant) return;
  const c = gconn = gpeer.connect(ID + gcode, {reliable: true, serialization: "json"});
  const guard = setTimeout(() => { if (!c.open) { try { c.close(); } catch (e) {} fail("Couldn't connect. Ask your friend to share again."); } }, 12000);
  c.on("open", () => {
    clearTimeout(guard);
    TR.cur = {api: gApi, key: gKey};
    ctl = "host";
    ov.hidden = true; $("rjoin").disabled = false; msg("");
    gBar();
    gping = setInterval(() => c.send({t: "ping", at: now()}), 2000);
    c.send({t: "ping", at: now()});
    gApi("/state").then(onS).catch(() => {});
  });
  c.on("data", m => {
    if (!m) return;
    if (m.t === "s") onS(m.d);
    else if (m.t === "e") onE(m.d);
    else if (m.t === "pong") { rtt = Math.round(now() - m.at); gBar(); }
    else if (m.t === "ctl" || m.t === "tab" || m.t === "draft") onPeer(m);
    else if (m.t === "busy") { gwant = false; fail("Someone else is already connected to that box."); }
    else if (m.t === "res") {
      const p = greq.get(m.i);
      if (!p) return;
      greq.delete(m.i); clearTimeout(p.t);
      if (m.c === 200) { m.b.__a = p.a; p.res(m.b); } else p.rej(new Error("box said " + m.c));
    }
  });
  const lost = () => {
    clearTimeout(guard); clearInterval(gping);
    if (gconn !== c) return;
    TR.cur = null;
    greq.forEach(p => { clearTimeout(p.t); p.rej(new Error("closed")); }); greq.clear();
    paintLock();
    if (gwant) { setBar('<span>Lost the connection. Trying again\u2026</span><span class="sp"></span><button class="btn dark" id="rleave">Leave</button>'); $("rleave").onclick = leave; clearTimeout(gtimer); gtimer = setTimeout(() => dial(false), 2500); }
  };
  c.on("close", lost); c.on("error", lost);
}
function gBar() {
  if (!$("rrtt")) {                                    // built once, so a tap on Take control never lands on a bar that is being redrawn
    setBar('<div class="g i"><span><i class="lamp ok"></i> Connected to <b>' + gcode + '</b></span><span id="rrtt"></span><span class="sp"></span><button class="btn dark" id="rleave">Leave</button></div><div class="g c"><span class="who" id="rwho" role="status"></span><button class="btn dark" id="rtake"></button></div>');
    $("rleave").onclick = leave;
  }
  $("rrtt").textContent = rtt ? rtt + " ms" : "";
  paintLock();
}
function leave() {
  gwant = false; clearTimeout(gtimer); clearInterval(gping);
  if (gKey.d) gKey(false);
  try { gconn && gconn.close(); } catch (e) {}
  try { gpeer && gpeer.destroy(); } catch (e) {}
  gconn = gpeer = null; TR.cur = null; setBar("");
  me = "host"; ctl = "host"; paintLock();
  show(); $("rjoin").disabled = false;
}
function gApi(path, body) {
  return new Promise((res, rej) => {
    if (!gconn || !gconn.open) { rej(new Error("not connected")); return; }
    const i = ++gn, a = now();
    const t = setTimeout(() => { greq.delete(i); rej(new Error("timeout")); }, 3500);
    greq.set(i, {res, rej, t, a});
    gconn.send({t: "req", i, m: body === undefined ? "GET" : "POST", p: path, b: body});
  });
}
let ac = null, osc = null, gain = null;
/* the pitch steps the box plays while its key is held, copied from firmware/scales.py (cents from the dot note); dev/test_morse.py checks they match */
const CENTS = {lydian_dominant: [-200, 1000, 1400], altered: [-200, 600, 1000], whole_tone: [-200, 800, 1000], hirajoshi: [-400, 700, 1200], pentatonic: [-300, 700, 1200], double_harmonic: [-400, 800, 1100]};
const ROOT = 650;
const cueHz = i => i ? ROOT * 2 ** (((lastState && CENTS[lastState.scale]) || CENTS.lydian_dominant)[i - 1] / 1200) : ROOT;
let cueT = [];
function side(on, hz) {                               // the tap you hear yourself, straight away
  try {
    if (!ac) {
      ac = new (window.AudioContext || window.webkitAudioContext)();
      gain = ac.createGain(); gain.gain.value = 0;
      osc = ac.createOscillator(); osc.frequency.value = ROOT; osc.connect(gain); gain.connect(ac.destination); osc.start();
    }
    ac.resume();
    if (hz) osc.frequency.setTargetAtTime(hz, ac.currentTime, .003);
    const v = on ? .25 : 0;                           // fixed: the Volume slider is the box's, your own volume is your device's
    gain.gain.setTargetAtTime(v, ac.currentTime, .004);
  } catch (e) {}
}
function notes(seq) {                                 // the little tune the box plays when a hold clears a letter or a word
  let t = 0;
  seq.forEach(([hz, ms]) => {
    cueT.push(setTimeout(() => side(true, hz), t)); t += ms;
    cueT.push(setTimeout(() => side(false), t)); t += 40;
  });
}
function gKey(d) {
  if (d && !mine()) return;                           // only the page with control can tap
  if (gKey.d === d) return;
  gKey.d = d;
  const st = lastState || {}, hot = st.hot > 0;
  cueT.forEach(clearTimeout); cueT = [];
  if (d) {
    gKey.t0 = performance.now();
    side(!hot, ROOT);
    if (!hot && st.hints) [[st.dash_ms, 1], [st.clear_letter_ms, 2], [st.clear_word_ms, 3]].forEach(([ms, i]) => {
      if (ms) cueT.push(setTimeout(() => { if (gKey.d) side(true, cueHz(i)); }, ms + 1));   // pitch steps at the same holds as the box's
    });
  } else {
    side(false);
    const held = performance.now() - (gKey.t0 || 0);
    if (!hot && st.clear_word_ms && held >= st.clear_word_ms) notes([[cueHz(3), 70], [cueHz(2), 70], [ROOT, 160]]);
    else if (!hot && st.clear_letter_ms && held >= st.clear_letter_ms) notes([[cueHz(2), 70], [ROOT, 120]]);
  }
  if (gconn && gconn.open) gconn.send({t: "key", d: d ? 1 : 0, at: now()});
}
})();

/* One extra tour step, only on the public site (the box's own page has no remote play: it is on Wi-Fi, not USB).
   The page's STEPS list exists once its script has run, so add the step when the document has loaded. */
addEventListener("DOMContentLoaded", () => {
  try {                                                 // the page's tab and draft message follow whoever has control
    const st = window.setTab;
    window.setTab = function (t) { const r = st.apply(this, arguments); const y = TR.sync; if (y.linked() && y.mine()) y.peerSend({t: "tab", v: t}); return r; };
    const ui = window.updateInput;
    window.updateInput = function () { const r = ui.apply(this, arguments); TR.sync.sendDraft(); return r; };
    $("msg").addEventListener("input", () => TR.sync.sendDraft());
  } catch (e) {}
  try {
    STEPS.splice(STEPS.length - 1, 0, ["Remote play",
      "<p>Plug the box into a computer by USB and open this site in Chrome or Edge. Press <b>Connect my box</b>, then <b>Share with a friend</b>.</p>" +
      "<p>Send them the code or link and they can tap the key and use the app from their own browser, wherever they are.</p>" +
      "<p>Only one of you has control at a time. The other screen follows along, and <b>Take control</b> passes it over.</p>"]);
    if (hmode) helpDraw();                              // the first-visit tour is already open: refresh its step dots
  } catch (e) {}
});

/* A link to the source on the help sheet. It lives here, not in the box's page, because the box's Wi-Fi has no internet.
   The sheet is redrawn on every step of the tour, so put the link back each time. */
addEventListener("DOMContentLoaded", () => {
  const sheet = document.getElementById("sheet");
  if (!sheet) return;
  const add = () => {
    if (!sheet.firstChild || sheet.querySelector(".gh")) return;
    sheet.insertAdjacentHTML("afterbegin", '<a class="gh" href="https://github.com/in03/clackbox" target="_blank" rel="noopener">GitHub &#8599;</a>');
  };
  new MutationObserver(add).observe(sheet, { childList: true });
  add();
});
