import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import * as initialSources from "./sources.js";

let sources = initialSources;
const $ = (id) => document.getElementById(id);

// ---------------------------------------------------------------------
// Engine worker
// ---------------------------------------------------------------------
const worker = new Worker(new URL("./worker.js", import.meta.url), { type: "module" });
let seq = 0;
const waiting = new Map();
worker.onmessage = (e) => {
  const done = waiting.get(e.data.seq);
  waiting.delete(e.data.seq);
  if (done) done(e.data);
};
function call(msg) {
  return new Promise((resolve) => {
    const id = ++seq;
    waiting.set(id, resolve);
    worker.postMessage({ ...msg, seq: id });
  });
}

// ---------------------------------------------------------------------
// State
// ---------------------------------------------------------------------
const state = {
  path: null,        // current file path
  source: "",        // its text
  schema: [],        // customizer params
  overrides: {},     // name -> typed value (only the ones that differ from default)
  extra: {},         // name -> literal, for variant params not in the schema
  variant: "",       // "set/name" or ""
  needFit: true,
  mesh: null,        // last good render { positions, normals }
};

const store = {
  get(key) { try { return JSON.parse(localStorage.getItem(key)); } catch { return null; } },
  set(key, v) { try { localStorage.setItem(key, JSON.stringify(v)); } catch { /* private mode */ } },
};

const currentFile = () => sources.files.find((f) => f.path === state.path);
const paramByName = (n) => state.schema.find((p) => p.name === n);

// OpenSCAD literals <-> typed values
function toLiteral(p, v) {
  if (p.type === "bool") return v ? "true" : "false";
  if (p.type === "string") return JSON.stringify(String(v));
  if (p.type === "vector") return "[" + v.join(",") + "]";
  return String(v);
}
function fromLiteral(p, s) {
  if (p.type === "bool") return s === "true";
  if (p.type === "string") return s.replace(/^"(.*)"$/, "$1");
  if (p.type === "vector") { try { return JSON.parse(s); } catch { return p.value; } }
  const n = Number(s);
  return Number.isFinite(n) ? n : p.value;
}
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);

function engineParams() {
  const out = { ...state.extra };
  for (const [n, v] of Object.entries(state.overrides)) {
    const p = paramByName(n);
    out[n] = p ? toLiteral(p, v) : String(v);
  }
  return out;
}

function save() {
  store.set("scadviewer:last", state.path);
  store.set("scadviewer:" + state.path, { overrides: state.overrides, extra: state.extra, variant: state.variant });
}

// ---------------------------------------------------------------------
// 3D view (Z up, millimetres)
// ---------------------------------------------------------------------
const view = $("view");
const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setPixelRatio(window.devicePixelRatio);
view.appendChild(renderer.domElement);

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(35, 1, 0.1, 10000);
camera.up.set(0, 0, 1);
camera.position.set(80, -120, 90);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;

scene.add(new THREE.HemisphereLight(0xffffff, 0x8890a0, 1.6));
const sun = new THREE.DirectionalLight(0xffffff, 1.4);
sun.position.set(0.4, -0.3, 1);
camera.add(sun);
scene.add(camera);

const material = new THREE.MeshStandardMaterial({ color: 0x4a86d4, roughness: 0.55, metalness: 0.05 });
let model = null;
let grid = null;

function themeColors() {
  const css = getComputedStyle(document.documentElement);
  scene.background = new THREE.Color(css.getPropertyValue("--view").trim() || "#e9ecf1");
}
themeColors();
matchMedia("(prefers-color-scheme: dark)").addEventListener("change", themeColors);

function setGrid(size) {
  if (grid) { scene.remove(grid); grid.geometry.dispose(); }
  const step = size > 300 ? 50 : 10;
  const s = Math.max(step * 4, Math.ceil(size / step) * step);
  grid = new THREE.GridHelper(s, s / step, 0x8a93a6, 0xb9c0cc);
  grid.rotation.x = Math.PI / 2;
  grid.material.transparent = true;
  grid.material.opacity = 0.5;
  scene.add(grid);
}
setGrid(100);

function showMesh(positions, normals) {
  const g = new THREE.BufferGeometry();
  g.setAttribute("position", new THREE.BufferAttribute(positions, 3));
  g.setAttribute("normal", new THREE.BufferAttribute(normals, 3));
  g.computeBoundingBox();
  if (model) { scene.remove(model); model.geometry.dispose(); }
  model = new THREE.Mesh(g, material);
  scene.add(model);
  return g.boundingBox;
}

function fit() {
  if (!model) return;
  const box = model.geometry.boundingBox;
  const size = box.getSize(new THREE.Vector3());
  const center = box.getCenter(new THREE.Vector3());
  const radius = Math.max(size.length() / 2, 1);
  const dist = radius / Math.sin(THREE.MathUtils.degToRad(camera.fov / 2)) * 1.1;
  const dir = new THREE.Vector3(0.55, -0.9, 0.75).normalize();
  camera.position.copy(center).addScaledVector(dir, dist);
  camera.near = dist / 100;
  camera.far = dist * 20;
  camera.updateProjectionMatrix();
  controls.target.copy(center);
  setGrid(Math.max(size.x, size.y) * 1.4);
}

function resize() {
  const w = view.clientWidth, h = view.clientHeight;
  if (!w || !h) return;
  renderer.setSize(w, h, false);
  renderer.domElement.style.width = w + "px";
  renderer.domElement.style.height = h + "px";
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
}
new ResizeObserver(resize).observe(view);
renderer.setAnimationLoop(() => { controls.update(); renderer.render(scene, camera); });

// ---------------------------------------------------------------------
// Rendering (debounced; only the latest request is shown)
// ---------------------------------------------------------------------
let timer = null, running = false, again = false, t0 = 0;

function requestRender(delay = 200) {
  clearTimeout(timer);
  timer = setTimeout(doRender, delay);
}

async function doRender() {
  if (running) { again = true; return; }
  running = true;
  const status = $("status");
  status.className = "busy";
  status.textContent = "render in corso…";
  t0 = performance.now();
  const tick = setInterval(() => {
    status.textContent = `render in corso… ${((performance.now() - t0) / 1000).toFixed(1)} s`;
  }, 200);
  const { result: r } = await call({ kind: "render", source: state.source, params: engineParams() });
  clearInterval(tick);
  running = false;
  if (again) { again = false; doRender(); return; }
  status.className = "";
  showResult(r);
}

function showResult(r) {
  const log = $("log");
  log.innerHTML = "";
  const add = (text, cls) => {
    if (!text) return;
    const span = document.createElement("span");
    if (cls) span.className = cls;
    span.textContent = text.trim() + "\n";
    log.appendChild(span);
  };
  add(r.echo);
  add(r.warnings, "warn");
  if (!r.ok) {
    add("ERRORE: " + r.error, "err");
    $("status").textContent = "errore (l'ultima geometria valida resta visibile)";
    return;
  }
  state.mesh = { positions: r.positions, normals: r.normals };
  const box = showMesh(r.positions, r.normals);
  const s = box.getSize(new THREE.Vector3());
  $("status").textContent =
    `${s.x.toFixed(1)} × ${s.y.toFixed(1)} × ${s.z.toFixed(1)} mm · ` +
    `${(r.volume / 1000).toFixed(1)} cm³ · ${r.triangles.toLocaleString("it")} triangoli · ` +
    `${(r.ms / 1000).toFixed(2)} s`;
  if (state.needFit) { fit(); state.needFit = false; }
}

// ---------------------------------------------------------------------
// Customizer
// ---------------------------------------------------------------------
function buildParams() {
  const aside = $("params");
  aside.innerHTML = "";
  if (!state.schema.length) {
    aside.innerHTML = '<div class="empty">Nessun parametro per il Customizer in questo file.</div>';
    return;
  }
  const groups = new Map();
  for (const p of state.schema) {
    const g = p.group || "Parametri";
    if (!groups.has(g)) groups.set(g, []);
    groups.get(g).push(p);
  }
  for (const [g, params] of groups) {
    const det = document.createElement("details");
    det.open = true;
    det.innerHTML = `<summary></summary>`;
    det.querySelector("summary").textContent = g;
    for (const p of params) det.appendChild(paramRow(p));
    aside.appendChild(det);
  }
}

function paramRow(p) {
  const row = document.createElement("div");
  row.className = "row";
  const value = () => (p.name in state.overrides ? state.overrides[p.name] : p.value);
  const changed = () => p.name in state.overrides;

  const head = document.createElement("div");
  head.className = "head";
  const name = document.createElement("span");
  name.className = "name";
  name.textContent = p.name;
  const undo = document.createElement("button");
  undo.className = "undo";
  undo.textContent = "↺ default";
  undo.title = "Default: " + toLiteral(p, p.value);
  head.append(name, undo);
  row.appendChild(head);
  if (p.description) {
    const d = document.createElement("div");
    d.className = "desc";
    d.textContent = p.description;
    row.appendChild(d);
  }

  const ctl = document.createElement("div");
  ctl.className = "ctl";
  const inputs = [];
  const c = p.control || {};

  function set(v) {
    if (same(v, p.value)) delete state.overrides[p.name];
    else state.overrides[p.name] = v;
    refresh();
    save();
    requestRender();
  }

  if (c.kind === "checkbox") {
    const i = document.createElement("input");
    i.type = "checkbox";
    i.onchange = () => set(i.checked);
    inputs.push(() => (i.checked = value()));
    ctl.appendChild(i);
  } else if (c.kind === "dropdown") {
    const s = document.createElement("select");
    for (const o of c.options || []) {
      const opt = document.createElement("option");
      opt.value = JSON.stringify(o.value);
      opt.textContent = o.label ?? String(o.value);
      s.appendChild(opt);
    }
    s.onchange = () => set(JSON.parse(s.value));
    inputs.push(() => (s.value = JSON.stringify(value())));
    ctl.appendChild(s);
  } else if (c.kind === "slider") {
    const r = document.createElement("input");
    r.type = "range";
    r.min = c.min; r.max = c.max;
    r.step = c.step ?? "any";
    const n = document.createElement("input");
    n.type = "number";
    n.step = c.step ?? "any";
    r.oninput = () => { n.value = r.value; set(Number(r.value)); };
    n.onchange = () => { if (n.value !== "") set(Number(n.value)); };
    inputs.push(() => { r.value = value(); n.value = value(); });
    ctl.append(r, n);
  } else if (c.kind === "text") {
    const t = document.createElement("input");
    t.type = "text";
    if (c.maxLength) t.maxLength = c.maxLength;
    t.onchange = () => set(t.value);
    inputs.push(() => (t.value = value()));
    ctl.appendChild(t);
  } else if (c.kind === "vector") {
    const box = document.createElement("div");
    box.className = "vec ctl";
    const parts = [];
    for (let k = 0; k < (c.length || p.value.length); k++) {
      const n = document.createElement("input");
      n.type = "number";
      n.step = "any";
      n.onchange = () => set(parts.map((x) => Number(x.value)));
      parts.push(n);
      box.appendChild(n);
    }
    inputs.push(() => value().forEach((v, k) => parts[k] && (parts[k].value = v)));
    ctl.appendChild(box);
  } else {
    const n = document.createElement("input");
    n.type = "number";
    n.step = "any";
    n.onchange = () => { if (n.value !== "") set(Number(n.value)); };
    inputs.push(() => (n.value = value()));
    ctl.appendChild(n);
  }
  row.appendChild(ctl);

  function refresh() {
    inputs.forEach((f) => f());
    row.classList.toggle("changed", changed());
    undo.style.visibility = changed() ? "visible" : "hidden";
  }
  undo.onclick = () => set(p.value);
  refresh();
  return row;
}

// ---------------------------------------------------------------------
// File & variant pickers
// ---------------------------------------------------------------------
function fillFiles() {
  const sel = $("file");
  sel.innerHTML = "";
  const byProject = new Map();
  for (const f of sources.files) {
    if (!byProject.has(f.project)) byProject.set(f.project, []);
    byProject.get(f.project).push(f);
  }
  for (const [proj, files] of byProject) {
    const og = document.createElement("optgroup");
    og.label = proj;
    for (const f of files) {
      const o = document.createElement("option");
      o.value = f.path;
      o.textContent = f.file;
      og.appendChild(o);
    }
    sel.appendChild(og);
  }
  sel.value = state.path;
}

function fillVariants() {
  const sel = $("variant");
  const f = currentFile();
  const list = (f && sources.variantsByProject[f.project]) || [];
  sel.innerHTML = '<option value="">— default del file —</option>';
  const bySet = new Map();
  for (const v of list) {
    if (!bySet.has(v.set)) bySet.set(v.set, []);
    bySet.get(v.set).push(v);
  }
  for (const [set, vs] of bySet) {
    const og = document.createElement("optgroup");
    og.label = set;
    for (const v of vs) {
      const o = document.createElement("option");
      o.value = set + "/" + v.name;
      o.textContent = v.name + (v.qty > 1 ? `  ×${v.qty}` : "");
      og.appendChild(o);
    }
    sel.appendChild(og);
  }
  sel.disabled = list.length === 0;
  sel.value = state.variant;
  if (sel.value !== state.variant) state.variant = "";
}

function applyVariant(key) {
  state.variant = key;
  state.overrides = {};
  state.extra = {};
  if (key) {
    const f = currentFile();
    const v = (sources.variantsByProject[f.project] || []).find((x) => x.set + "/" + x.name === key);
    if (v) {
      for (const [n, lit] of Object.entries(v.params)) {
        const p = paramByName(n);
        if (!p) { state.extra[n] = lit; continue; }
        const val = fromLiteral(p, lit);
        if (!same(val, p.value)) state.overrides[n] = val;
      }
    }
  }
  state.needFit = true;
  save();
  buildParams();
  requestRender(0);
}

async function loadFile(path, { keepView = false } = {}) {
  const f = sources.files.find((x) => x.path === path) || sources.files[0];
  if (!f) {
    $("status").textContent = "Nessun file .scad trovato nelle cartelle della repo.";
    return;
  }
  const switching = f.path !== state.path;
  state.path = f.path;
  state.source = f.source;
  const { schema } = await call({ kind: "params", source: f.source });
  state.schema = schema.params || [];
  if (switching) {
    const saved = store.get("scadviewer:" + f.path) || {};
    state.overrides = saved.overrides || {};
    state.extra = saved.extra || {};
    state.variant = saved.variant || "";
    state.needFit = !keepView;
  }
  // drop overrides of parameters that no longer exist
  for (const n of Object.keys(state.overrides)) if (!paramByName(n)) delete state.overrides[n];
  fillFiles();
  fillVariants();
  buildParams();
  save();
  requestRender(0);
}

$("file").onchange = (e) => loadFile(e.target.value);
$("variant").onchange = (e) => applyVariant(e.target.value);
$("fit").onclick = fit;
$("reset").onclick = () => applyVariant("");

// ---------------------------------------------------------------------
// STL download (binary)
// ---------------------------------------------------------------------
$("download").onclick = () => {
  if (!state.mesh) return;
  const { positions: P, normals: N } = state.mesh;
  const n = P.length / 9;
  const buf = new ArrayBuffer(84 + n * 50);
  const dv = new DataView(buf);
  dv.setUint32(80, n, true);
  let o = 84;
  for (let t = 0; t < n; t++) {
    for (let k = 0; k < 3; k++) dv.setFloat32(o + k * 4, N[t * 9 + k], true);
    for (let k = 0; k < 9; k++) dv.setFloat32(o + 12 + k * 4, P[t * 9 + k], true);
    o += 50;
  }
  const f = currentFile();
  const base = state.variant ? state.variant.split("/").pop() : f.file.replace(/\.scad$/, "");
  const name = base + (Object.keys(state.overrides).length && !state.variant ? "_custom" : "") + ".stl";
  const a = document.createElement("a");
  a.href = URL.createObjectURL(new Blob([buf], { type: "model/stl" }));
  a.download = name;
  a.click();
  setTimeout(() => URL.revokeObjectURL(a.href), 1000);
};

// ---------------------------------------------------------------------
// Live reload: saving a .scad or variants file hot-updates sources.js
// ---------------------------------------------------------------------
if (import.meta.hot) {
  import.meta.hot.accept("./sources.js", (mod) => {
    if (!mod) return;
    sources = mod;
    const f = currentFile();
    const flash = $("flash");
    flash.classList.add("show");
    setTimeout(() => flash.classList.remove("show"), 1200);
    if (!f) { loadFile(null); return; }
    if (f.source !== state.source) loadFile(f.path, { keepView: true });
    else { fillFiles(); fillVariants(); }
  });
}

call({ kind: "version" }).then(({ version }) => {
  document.querySelector(".brand").title = "OpenRSCAD engine " + version;
});
loadFile(store.get("scadviewer:last"));
