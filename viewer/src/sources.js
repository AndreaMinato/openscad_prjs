// Every project .scad and variants file in the repo, as raw text.
// Vite watches these files: saving one hot-updates this module, and main.js
// re-renders. New files are picked up automatically.

const scad = import.meta.glob("../../*/*.scad", { query: "?raw", import: "default", eager: true });
const variants = import.meta.glob("../../*/variants/*.txt", { query: "?raw", import: "default", eager: true });

// "../../panel-snap-hinge/panel_snap_hinge.scad" -> { project, file, path }
function info(key) {
  const path = key.replace(/^\.\.\/\.\.\//, "");
  const [project, ...rest] = path.split("/");
  return { project, file: rest.join("/"), path };
}

export const files = Object.entries(scad)
  .map(([k, source]) => ({ ...info(k), source }))
  .sort((a, b) => a.path.localeCompare(b.path));

// { project: [{ set, name, params: {k: literal}, qty }] }
export const variantsByProject = {};
for (const [k, text] of Object.entries(variants)) {
  const { project, file } = info(k);
  const set = file.replace(/^variants\//, "").replace(/\.txt$/, "");
  for (const raw of text.split("\n")) {
    const line = raw.replace(/#.*/, "").trim();
    if (!line) continue;
    const [name, ...kvs] = line.split(/\s+/);
    const params = {};
    let qty = 1;
    for (const kv of kvs) {
      const i = kv.indexOf("=");
      if (i < 1) continue;
      const key = kv.slice(0, i), val = kv.slice(i + 1);
      if (key === "qty") qty = Number(val) || 1;
      else params[key] = val;
    }
    (variantsByProject[project] ||= []).push({ set, name, params, qty });
  }
}
