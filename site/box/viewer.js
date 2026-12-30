// Shared 3D viewer for the box designs. Each page defines MODEL, DATA, PARTS and TREE, then loads this file.
(() => {
const $ = id => document.getElementById(id);
const status = $('status');
if (!window.THREE || !THREE.OrbitControls) { status.textContent = 'The 3D library did not load. Check the connection and reload.'; return; }

const touch = matchMedia('(pointer: coarse)').matches;
const title = document.querySelector('h1').textContent;
const chev = '<svg viewBox="0 0 10 10" aria-hidden="true"><path d="M3 1l4 4-4 4" fill="none" stroke="currentColor" stroke-width="1.8"/></svg>';
const halfSquare = '<svg viewBox="0 0 18 18" aria-hidden="true"><rect x="2.5" y="2.5" width="13" height="13" rx="2" fill="none" stroke="currentColor" stroke-width="1.5"/><path d="M15.5 4v9.5a2 2 0 0 1-2 2H4z" fill="currentColor"/></svg>';
const slider = (id, label, min, max, step, value) =>
  `<div class="slider"><label for="${id}">${label} <output id="${id}Out"></output></label><input type="range" id="${id}" min="${min}" max="${max}" step="${step}" value="${value}"></div>`;

status.insertAdjacentHTML('beforebegin', `
<main id="stage">
  <div id="view" role="img" aria-label="3D model of the ${title}. Drag to turn it, pinch or scroll to zoom, tap a part to pick it."></div>
  <div id="cams" role="group" aria-label="Camera views">
    <button type="button" data-cam="iso">Iso</button>
    <button type="button" data-cam="top">Top</button>
    <button type="button" data-cam="front">Front</button>
    <button type="button" data-cam="left">Left</button>
    <button type="button" id="fit">Fit</button>
  </div>
  <div class="hint">${touch ? 'Tap a part to pick it · drag to turn · pinch to zoom' : 'Click a part to pick it · drag to orbit · scroll to zoom · right-drag to pan'}</div>
  <div id="empty" hidden>Everything is hidden <button type="button" id="emptyShow">Show all</button></div>
  <div id="picked" hidden>
    <div class="who"><b id="pickedName"></b><span id="pickedInfo"></span></div>
    <button type="button" id="pHide">Hide</button>
    <button type="button" id="pGhost">See-through</button>
    <button type="button" id="pOnly">Only this</button>
    <button type="button" id="pClose">Done</button>
  </div>
</main>
<div id="tabs" role="group" aria-label="Panel">
  <button type="button" id="tabParts" data-tab="parts" aria-controls="drawer">Parts</button>
  <button type="button" id="tabView" data-tab="view" aria-controls="drawer">View</button>
</div>
<aside id="drawer" aria-label="Controls">
  <div id="panel">
    <div class="dhead"><h2 id="drawerTitle">Parts</h2><button type="button" id="drawerClose" aria-label="Close panel">✕</button></div>
    <section id="partsSec">
      <div class="tools">
        <button type="button" id="showAll">Show all</button>
        <button type="button" id="hideAll">Hide all</button>
        <button type="button" id="foldAll">Open all</button>
      </div>
      <ul class="tree" id="tree" aria-label="Parts"></ul>
    </section>
    <section id="viewSec">
      ${MODEL.motion ? slider('press', MODEL.motion.label, 0, 100, 1, 0) : ''}
      ${slider('explode', 'Explode', 0, MODEL.explodeMax, 1, 0)}
      ${slider('cut', 'Section cut (height)', MODEL.cut[0], MODEL.cut[1], 0.5, MODEL.cut[1])}
      <div><h3>See-through</h3><div class="seg" id="quick"></div></div>
      <div>
        <h3>Overlays</h3>
        <label class="toggle"><input type="checkbox" id="edges" checked> Outline edges</label>
        <label class="toggle"><input type="checkbox" id="bed" checked> Print bed outline</label>
        <div class="bedrow">
          <label>X <input type="number" id="bedW" min="50" max="1000" step="5" value="220"> mm</label>
          <label>Y <input type="number" id="bedD" min="50" max="1000" step="5" value="220"> mm</label>
          <button type="button" id="bedReset" title="Anycubic Kobra Go">220</button>
        </div>
        <div class="readout" id="bedInfo"></div>
      </div>
      ${MODEL.note ? `<p class="note">${MODEL.note}</p>` : ''}
      <div><button type="button" id="reset">Reset everything</button></div>
    </section>
  </div>
</aside>`);

/* ---------- scene ---------- */
const BOX = MODEL.box;
const CENTER = new THREE.Vector3(...MODEL.center);
const host = $('view');
let renderer;
try { renderer = new THREE.WebGLRenderer({ antialias: true }); }
catch (e) { status.textContent = 'This browser could not start 3D graphics (WebGL).'; return; }
renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
renderer.localClippingEnabled = true;
host.appendChild(renderer.domElement);

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(35, 1, 5, 4000);
camera.up.set(0, 0, 1);
const controls = new THREE.OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
controls.dampingFactor = 0.12;
scene.add(new THREE.HemisphereLight(0xffffff, 0x778899, 0.75));
const sun = new THREE.DirectionalLight(0xffffff, 0.7);
camera.add(sun); sun.position.set(0.4, 0.6, 1);
scene.add(camera);

const clipPlane = new THREE.Plane(new THREE.Vector3(0, 0, -1), 1e4);
function decode(b64) {
  const bin = atob(b64), u8 = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) u8[i] = bin.charCodeAt(i);
  return new Float32Array(u8.buffer);
}

const parts = {};
for (const p of PARTS) {
  let geo;
  if (p.size) {   // a plain placeholder block, described by its size and centre
    geo = new THREE.BoxGeometry(...p.size).toNonIndexed();
    geo.translate(...p.at);
  } else {
    geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(decode(DATA[p.id]), 3));
    geo.computeVertexNormals();
  }
  geo.computeBoundingBox();
  const mat = new THREE.MeshStandardMaterial({ color: p.color, roughness: 0.62, metalness: 0.05, side: THREE.DoubleSide, clippingPlanes: [clipPlane] });
  const mesh = new THREE.Mesh(geo, mat);
  let lines = null;
  if (!p.noedge) {
    lines = new THREE.LineSegments(new THREE.EdgesGeometry(geo, 28), new THREE.LineBasicMaterial({ transparent: true, opacity: 0.35, clippingPlanes: [clipPlane] }));
    mesh.add(lines);
  }
  scene.add(mesh);
  parts[p.id] = {
    def: p, mesh, lines,
    alpha: p.ghost ? (p.opacity || 0.33) : (p.opacity < 1 ? p.opacity : 0.22),
    ghostByDefault: !!p.ghost || p.opacity < 1
  };
}
const IDS = Object.keys(parts);

/* ---------- parts tree data ---------- */
const rows = [], groups = [], leaves = [];
const idsOf = n => n.kids ? n.kids.flatMap(idsOf) : n.ids;
const leafCount = n => n.kids ? n.kids.reduce((a, k) => a + leafCount(k), 0) : 1;
const sizeText = ids => {
  const b = new THREE.Box3(); for (const id of ids) b.union(parts[id].mesh.geometry.boundingBox);
  const s = b.getSize(new THREE.Vector3()), f = v => (Math.abs(v % 1) > 0.05 && v < 100 ? v.toFixed(1) : v.toFixed(0));
  return `${f(s.x)} × ${f(s.y)} × ${f(s.z)} mm`;
};

/* ---------- saved state ---------- */
const STORE = 'box-viewer:' + (location.pathname.split('/').pop() || 'index');
const offByDefault = n => n.kids ? n.kids.flatMap(offByDefault) : (n.off ? n.ids : []);
const defaultHidden = () => new Set([...IDS.filter(id => parts[id].def.off), ...TREE.flatMap(offByDefault)]);
const defaultGhost = () => new Set(IDS.filter(id => parts[id].ghostByDefault));
let saved = null;
try { saved = JSON.parse(localStorage.getItem(STORE)); } catch (e) {}
const known = list => new Set(list.filter(id => parts[id]));
let hidden = saved ? known(saved.hidden) : defaultHidden();
let ghost = saved ? known(saved.ghost) : defaultGhost();
let open = saved ? new Set(saved.open) : null;
let tab = saved ? saved.tab : null;       // which drawer tab is open: 'parts', 'view' or null
let picked = null, beforeOnly = null;
const save = () => {
  try { localStorage.setItem(STORE, JSON.stringify({ hidden: [...hidden], ghost: [...ghost], open: [...open], tab })); } catch (e) {}
};

/* ---------- parts tree ---------- */
function makeNode(n, key, trail) {
  const ids = idsOf(n), li = document.createElement('li');
  const row = document.createElement('div'); row.className = 'row' + (n.kids ? ' grp' : ''); li.append(row);
  const r = { node: n, key, trail, ids, row };
  let twist = document.createElement('span');
  if (n.kids) {
    twist = document.createElement('button'); twist.type = 'button'; twist.className = 'twist'; twist.innerHTML = chev;
    twist.setAttribute('aria-label', 'Show what is in ' + n.name);
    twist.onclick = () => { open.has(key) ? open.delete(key) : open.add(key); paint(); save(); };
    r.twist = twist;
  }
  const label = document.createElement('label');
  label.innerHTML = `<input type="checkbox"><span class="sw"></span><span class="nm"><span></span><span class="dim">${sizeText(ids)}${n.kids ? ' · ' + leafCount(n) + ' parts' : ''}</span></span>`;
  label.querySelector('.sw').style.background = n.color;
  label.querySelector('.nm > span').textContent = n.name;
  r.box = label.querySelector('input');
  r.box.setAttribute('aria-label', 'Show ' + n.name);
  r.box.onchange = () => {
    const show = ids.some(id => hidden.has(id));
    for (const id of ids) show ? hidden.delete(id) : hidden.add(id);
    beforeOnly = null; refresh();
  };
  r.ghost = document.createElement('button'); r.ghost.type = 'button'; r.ghost.className = 'ghost'; r.ghost.innerHTML = halfSquare;
  r.ghost.title = 'See-through';
  r.ghost.setAttribute('aria-label', 'Make see-through: ' + n.name);
  r.ghost.onclick = () => toggleGhost(ids);
  row.append(twist, label, r.ghost);
  rows.push(r);
  if (n.kids) {
    groups.push(r);
    r.ul = document.createElement('ul');
    n.kids.forEach((k, i) => r.ul.append(makeNode(k, key + '.' + i, trail.concat(n.name))));
    li.append(r.ul);
  } else leaves.push(r);
  return li;
}
TREE.forEach((n, i) => $('tree').append(makeNode(n, String(i), [])));
if (!open) open = new Set(groups.filter(g => g.node.open).map(g => g.key));

function toggleGhost(ids) {
  const on = !ids.every(id => ghost.has(id));
  for (const id of ids) on ? ghost.add(id) : ghost.delete(id);
  refresh();
}
const quickButtons = (MODEL.quick || []).map(([name, ids]) => {
  const b = document.createElement('button'); b.type = 'button'; b.textContent = name; b.onclick = () => toggleGhost(ids);
  $('quick').append(b); return [b, ids];
});
if (!quickButtons.length) $('quick').parentElement.hidden = true;

/* ---------- showing the state ---------- */
const HIGHLIGHT = new THREE.Color('#d81b60'), NONE = new THREE.Color(0);
function paint() {
  const edges = $('edges').checked;
  for (const id of IDS) {
    const p = parts[id], g = ghost.has(id), sel = !!picked && picked.ids.includes(id), m = p.mesh.material;
    p.mesh.visible = !hidden.has(id);
    if (m.transparent !== g) { m.transparent = g; m.needsUpdate = true; }
    m.opacity = g ? p.alpha : 1; m.depthWrite = !g;
    m.emissive.copy(sel ? HIGHLIGHT : NONE); m.emissiveIntensity = 0.55;
    p.mesh.renderOrder = g ? 1 : 0;
    if (p.lines) {
      p.lines.visible = sel || (edges && !(p.def.ghost && g));
      p.lines.material.color.copy(sel ? HIGHLIGHT : edgeColor);
      p.lines.material.opacity = sel ? 1 : 0.35;
    }
  }
  for (const r of rows) {
    const on = r.ids.filter(id => !hidden.has(id)).length, gh = r.ids.filter(id => ghost.has(id)).length;
    r.box.checked = on === r.ids.length; r.box.indeterminate = on > 0 && on < r.ids.length;
    r.ghost.setAttribute('aria-pressed', gh === 0 ? 'false' : gh === r.ids.length ? 'true' : 'mixed');
    r.row.classList.toggle('sel', r === picked);
    if (r.ul) { r.ul.hidden = !open.has(r.key); r.twist.setAttribute('aria-expanded', String(open.has(r.key))); }
  }
  for (const [b, ids] of quickButtons) b.setAttribute('aria-pressed', String(ids.every(id => ghost.has(id))));
  $('foldAll').textContent = groups.every(g => open.has(g.key)) ? 'Close all' : 'Open all';
  $('empty').hidden = IDS.some(id => !hidden.has(id));
  $('picked').hidden = !picked;
  $('stage').classList.toggle('picking', !!picked);
  if (picked) {
    $('pickedName').textContent = picked.node.name;
    $('pickedInfo').textContent = picked.trail.concat(sizeText(picked.ids)).join(' · ');
    $('pGhost').setAttribute('aria-pressed', String(picked.ids.every(id => ghost.has(id))));
    $('pOnly').textContent = beforeOnly ? 'Show the rest' : 'Only this';
  }
}
function refresh() {
  if (picked && picked.ids.every(id => hidden.has(id))) picked = null;
  const cardWas = !$('picked').hidden;
  paint(); save();
  // On a small view the card would cover the model, so make room for it (or take the room back).
  if (autoFit && host.clientHeight < 360 && cardWas !== !!picked) fit();
}

/* ---------- explode, section cut and solenoid travel ---------- */
function layout() {
  const e = +$('explode').value, motion = MODEL.motion, t = motion ? +$('press').value / 100 : 0;
  $('explodeOut').textContent = e + ' mm';
  if (motion) $('pressOut').textContent = $('press').value + '%';
  for (const id of IDS) {
    const m = parts[id].mesh, at = new THREE.Vector3();
    if (motion && motion.swing[id]) {
      const [y, z, deg] = motion.swing[id], a = deg * Math.PI / 180 * t;
      m.rotation.x = a;
      at.set(0, y, z).sub(new THREE.Vector3(0, y, z).applyAxisAngle(new THREE.Vector3(1, 0, 0), a));
    }
    if (motion && motion.slide[id]) at.set(...motion.slide[id]).multiplyScalar(t);
    at.z += e * parts[id].def.explode;
    m.position.copy(at);
  }
  const c = $('cut'), v = +c.value, off = v >= +c.max;
  clipPlane.constant = off ? 1e4 : v;
  $('cutOut').textContent = off ? 'Off' : 'z ≤ ' + v + ' mm';
}

/* ---------- print bed ---------- */
const bed = new THREE.Group();
const bedMat = new THREE.LineBasicMaterial({ transparent: true, opacity: 0.9 });
const gridMat = new THREE.LineBasicMaterial({ transparent: true, opacity: 0.55 });
scene.add(bed);
function buildBed(w, d) {
  while (bed.children.length) bed.children.pop().geometry.dispose();
  const x0 = BOX.x / 2 - w / 2, x1 = x0 + w, y0 = BOX.y / 2 - d / 2, y1 = y0 + d, V = (x, y, z) => new THREE.Vector3(x, y, z || 0);
  bed.add(new THREE.LineLoop(new THREE.BufferGeometry().setFromPoints([V(x0, y0), V(x1, y0), V(x1, y1), V(x0, y1)]), bedMat));
  const pts = [], step = 20;
  for (let x = Math.ceil(x0 / step) * step; x < x1; x += step) pts.push(V(x, y0, -0.05), V(x, y1, -0.05));
  for (let y = Math.ceil(y0 / step) * step; y < y1; y += step) pts.push(V(x0, y, -0.05), V(x1, y, -0.05));
  bed.add(new THREE.LineSegments(new THREE.BufferGeometry().setFromPoints(pts), gridMat));
}
function bedUpdate() {
  const w = Math.min(1000, Math.max(50, +$('bedW').value || 220)), d = Math.min(1000, Math.max(50, +$('bedD').value || 220));
  buildBed(w, d);
  const fits = (BOX.x <= w && BOX.y <= d) || (BOX.x <= d && BOX.y <= w);
  $('bedInfo').innerHTML = fits ? `Box ${BOX.x} × ${BOX.y} mm fits` : `<span class="warn">Box ${BOX.x} × ${BOX.y} mm is bigger than this bed</span>`;
  try { localStorage.setItem('morseBed', JSON.stringify([w, d])); } catch (e) {}
}

/* ---------- theme ---------- */
const cssVar = n => getComputedStyle(document.documentElement).getPropertyValue(n).trim();
const edgeColor = new THREE.Color();
function applyTheme() {
  scene.background = new THREE.Color(cssVar('--scene'));
  edgeColor.set(cssVar('--edge'));
  gridMat.color.set(cssVar('--grid')); bedMat.color.set(cssVar('--accent'));
  paint();
}
matchMedia('(prefers-color-scheme: dark)').addEventListener('change', applyTheme);

/* ---------- camera ---------- */
const BAR = 56;          // pixels kept clear under the camera buttons
let autoFit = true;      // keep the model filling the view until the camera is moved by hand
function fit(from) {
  let ids = IDS.filter(id => !hidden.has(id)); if (!ids.length) ids = IDS;
  const corners = [], all = new THREE.Box3();
  for (const id of ids) {
    const q = parts[id].mesh.geometry.boundingBox.clone().translate(parts[id].mesh.position);
    q.max.z = Math.min(q.max.z, clipPlane.constant);   // ignore what the section cut removes
    if (q.max.z < q.min.z) continue;
    all.union(q);
    for (let i = 0; i < 8; i++) corners.push(new THREE.Vector3(i & 1 ? q.max.x : q.min.x, i & 2 ? q.max.y : q.min.y, i & 4 ? q.max.z : q.min.z));
  }
  if (!corners.length) return;
  const d = (from ? new THREE.Vector3(...from) : camera.position.clone().sub(controls.target)).normalize();
  const right = new THREE.Vector3().crossVectors(camera.up, d).normalize(), up = new THREE.Vector3().crossVectors(d, right);
  const tv = Math.tan(camera.fov * Math.PI / 360), th = tv * camera.aspect;
  // Leave room for the camera buttons above and, if a part is picked, its card below.
  const h = host.clientHeight || 600, above = BAR / h, below = Math.min(0.45, ($('picked').offsetHeight || 0) / h);
  const shift = above - below, free = 1 - above - below;
  const mid = all.getCenter(new THREE.Vector3());
  let dist = all.getSize(new THREE.Vector3()).length() * 2 + 40;
  // Project the corners, then re-centre and re-scale a few times until the model fills the free area.
  for (let pass = 0; pass < 5; pass++) {
    camera.position.copy(mid).addScaledVector(d, dist); camera.lookAt(mid); camera.updateMatrixWorld();
    const seen = new THREE.Box2(), at = new THREE.Vector2();
    for (const c of corners) { const n = c.clone().project(camera); seen.expandByPoint(at.set(n.x, n.y)); }
    const off = seen.getCenter(new THREE.Vector2()), size = seen.getSize(new THREE.Vector2());
    mid.addScaledVector(right, off.x * dist * th).addScaledVector(up, (off.y + shift) * dist * tv);
    dist = Math.max(20, dist * Math.max(size.x / 2 / 0.9, size.y / 2 / (free * 0.9)));
  }
  controls.target.copy(mid); camera.position.copy(mid).addScaledVector(d, dist); controls.update();
}
let startPos = new THREE.Vector3(), startTarget = new THREE.Vector3();
controls.addEventListener('start', () => { startPos.copy(camera.position); startTarget.copy(controls.target); });
controls.addEventListener('end', () => { if (startPos.distanceTo(camera.position) > 0.5 || startTarget.distanceTo(controls.target) > 0.5) autoFit = false; });
for (const b of document.querySelectorAll('[data-cam]')) b.onclick = () => { autoFit = true; fit(MODEL.views[b.dataset.cam]); };
$('fit').onclick = () => { autoFit = true; fit(); };
function resize() {
  const w = host.clientWidth, h = host.clientHeight;
  if (!w || !h) return;
  renderer.setSize(w, h);
  camera.aspect = w / h; camera.updateProjectionMatrix();
  if (autoFit) fit();
  renderer.render(scene, camera);
}

/* ---------- picking a part ---------- */
const ray = new THREE.Raycaster();
let down = null;
renderer.domElement.addEventListener('pointerdown', e => { down = e.isPrimary && e.button === 0 ? { x: e.clientX, y: e.clientY } : null; });
renderer.domElement.addEventListener('pointerup', e => {
  if (!down || Math.hypot(e.clientX - down.x, e.clientY - down.y) > 6) return;
  down = null;
  const r = renderer.domElement.getBoundingClientRect();
  camera.updateMatrixWorld();
  ray.setFromCamera(new THREE.Vector2((e.clientX - r.left) / r.width * 2 - 1, 1 - (e.clientY - r.top) / r.height * 2), camera);
  const shown = IDS.filter(id => !hidden.has(id));
  const hits = ray.intersectObjects(shown.map(id => parts[id].mesh), false).filter(h => h.point.z <= clipPlane.constant);
  const idOf = hit => shown.find(id => parts[id].mesh === hit.object);
  // Solid parts win over see-through ones, so a part inside a see-through shell can be picked.
  const hit = hits.find(h => !ghost.has(idOf(h))) || hits[0];
  const row = hit && leaves.find(l => l.ids.includes(idOf(hit)));
  picked = !row || row === picked ? null : row;
  beforeOnly = null;
  if (picked) groups.forEach(g => { if (picked.key.startsWith(g.key + '.')) open.add(g.key); });
  refresh();
  if (picked && tab === 'parts') picked.row.scrollIntoView({ block: 'nearest' });
});
$('pHide').onclick = () => { picked.ids.forEach(id => hidden.add(id)); beforeOnly = null; refresh(); };
$('pGhost').onclick = () => toggleGhost(picked.ids);
$('pOnly').onclick = () => {
  if (beforeOnly) { hidden = beforeOnly; beforeOnly = null; }
  else { beforeOnly = new Set(hidden); hidden = new Set(IDS.filter(id => !picked.ids.includes(id))); }
  autoFit = true; refresh(); fit();
};
$('pClose').onclick = () => { picked = null; beforeOnly = null; refresh(); };

/* ---------- drawer ---------- */
function paintDrawer() {
  document.body.classList.toggle('open', !!tab);
  if (tab) {
    document.body.dataset.tab = tab;
    $('drawerTitle').textContent = tab === 'parts' ? 'Parts' : 'View';
  }
  for (const b of $('tabs').children) b.setAttribute('aria-expanded', String(tab === b.dataset.tab));
}
for (const b of $('tabs').children) b.onclick = () => {
  tab = tab === b.dataset.tab ? null : b.dataset.tab;
  paintDrawer(); $('panel').scrollTop = 0; save();
};
$('drawerClose').onclick = () => { const was = tab; tab = null; paintDrawer(); save(); $(was === 'view' ? 'tabView' : 'tabParts').focus(); };
addEventListener('keydown', e => {
  if (e.key !== 'Escape') return;
  if (picked) $('pClose').click(); else if (tab) $('drawerClose').click();
});

/* ---------- controls ---------- */
$('showAll').onclick = $('emptyShow').onclick = () => { hidden.clear(); beforeOnly = null; refresh(); };
$('hideAll').onclick = () => { hidden = new Set(IDS); beforeOnly = null; refresh(); };
$('foldAll').onclick = () => { open = new Set(groups.every(g => open.has(g.key)) ? [] : groups.map(g => g.key)); paint(); save(); };
for (const id of ['explode', 'cut'].concat(MODEL.motion ? ['press'] : [])) $(id).oninput = () => { layout(); if (autoFit && id === 'explode') fit(); };
$('edges').onchange = paint;
$('bed').onchange = e => { bed.visible = e.target.checked; };
$('bedW').oninput = $('bedD').oninput = bedUpdate;
$('bedReset').onclick = () => { $('bedW').value = $('bedD').value = 220; bedUpdate(); };
$('reset').onclick = () => {
  hidden = defaultHidden(); ghost = defaultGhost(); picked = null; beforeOnly = null;
  $('explode').value = 0; $('cut').value = $('cut').max; if (MODEL.motion) $('press').value = 0;
  $('edges').checked = $('bed').checked = bed.visible = true;
  layout(); autoFit = true; refresh(); fit(MODEL.start);
};

/* ---------- start ---------- */
try { const s = JSON.parse(localStorage.getItem('morseBed') || 'null'); if (s && s.length === 2) { $('bedW').value = s[0]; $('bedD').value = s[1]; } } catch (e) {}
status.remove();
paintDrawer();
layout();
bedUpdate();
applyTheme();
camera.position.set(...MODEL.start).add(CENTER);
controls.target.copy(CENTER);
new ResizeObserver(resize).observe(host);
resize();
(function loop() { controls.update(); renderer.render(scene, camera); requestAnimationFrame(loop); })();
})();
