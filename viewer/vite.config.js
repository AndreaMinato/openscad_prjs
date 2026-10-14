import { defineConfig } from "vite";

export default defineConfig({
  server: {
    port: 5174,
    open: true,
    // the .scad projects live one level up, in the repo root
    fs: { allow: [".."] },
  },
  // the wasm glue resolves its .wasm via import.meta.url: keep it unbundled
  optimizeDeps: { exclude: ["openrscad-engine"] },
  worker: { format: "es" },
});
