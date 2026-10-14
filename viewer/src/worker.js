// Runs the OpenRSCAD engine off the main thread.
// Uses the raw wasm-bindgen exports: the convenience wrapper in
// openrscad-engine 0.14.0 passes too few arguments to render_with_files.
import init, { render_with_files, parameters, version } from "openrscad-engine/web";

const ready = init();

self.onmessage = async (e) => {
  const { seq, kind, source, params } = e.data;
  try {
    await ready;
    if (kind === "version") {
      self.postMessage({ seq, kind, version: version() });
      return;
    }
    if (kind === "params") {
      self.postMessage({ seq, kind, schema: JSON.parse(parameters(source)) });
      return;
    }
    const names = Object.keys(params || {});
    const values = names.map((n) => params[n]);
    const t0 = performance.now();
    const r = render_with_files(source, names, values, [], [], [], [], []);
    let out;
    try {
      out = {
        ok: r.ok,
        error: r.error,
        positions: r.positions,
        normals: r.normals,
        triangles: r.triangle_count,
        volume: r.volume,
        echo: r.echo,
        warnings: r.warnings,
        ms: performance.now() - t0,
      };
    } finally {
      r.free();
    }
    self.postMessage({ seq, kind, result: out }, [out.positions.buffer, out.normals.buffer]);
  } catch (err) {
    self.postMessage({ seq, kind, result: { ok: false, error: String(err), echo: "", warnings: "" } });
  }
};
