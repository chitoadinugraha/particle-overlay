# Cursor Documentation: System Architecture & Deployment

This document provides developers and Cursor agents with a comprehensive overview of the `particle-overlay` monorepo structure, rendering mechanics, and deployment pipelines.

---

## 1. System Architecture

`particle-overlay` is structured as a **Monorepo** to separate the core physics simulation logic from the package delivery layers:

```
particle-overlay/
├── core/                       # 1. Rust Physics Engine (wasm-pack / C-FFI)
├── packages/
│   ├── js/                     # 2. JS/Web Wrapper & Web Worker (NPM)
│   └── flutter/                # 3. Flutter Plugin (pub.dev)
└── scripts/                    # 4. Build Utilities (PowerShell / Bash)
```

### Rendering Mechanics:
*   **Web (Off-Thread Canvas)**: Main JS thread spawns a Web Worker and transfers ownership of the `<canvas>` element using `canvas.transferControlToOffscreen()`. The worker compiles/runs the WebAssembly binary and draws frames directly to the `OffscreenCanvas` using a direct view (`Float32Array`) pointing to the WASM linear memory heap.
*   **Flutter (Dart CustomPainters)**: The Flutter plugin compiles the Rust core to native C-libraries (`.so`, `.dylib`, `.dll`) and binds Dart FFI directly to the memory pointer pointers to render particles, or falls back to optimized Dart `CustomPainter` simulation classes.

---

## 2. Parameter Normalization & Presets

All effects are defined declaratively in `presets.json`. Before rendering or saving an effect instance, parameters **must** be normalized against the schema (applying defaults, clamping values between min/max, and matching types).

The 12 built-in presets:
1.  `falling-hearts`
2.  `rain-shower`
3.  `snow-fall`
4.  `floating-bubbles`
5.  `thunderstorm`
6.  `fireworks`
7.  `starry-night`
8.  `drifting-clouds`
9.  `matrix-rain`
10. `sakura-petals`
11. `moonlight`
12. `autumn-leaves`

---

## 3. Local Development & Compilation

To compile changes to the Rust core and copy the WebAssembly binaries to the JS distribution package locally:

### Windows (PowerShell)
```powershell
./scripts/build_all.ps1
```

### Linux / macOS (Bash)
```bash
chmod +x scripts/build_all.sh
./scripts/build_all.sh
```

*Prerequisites: `cargo`, `rustc`, and `wasm-pack` (`cargo install wasm-pack`).*

---

## 4. Automated CI/CD Deployment

The repository uses **GitHub Actions** to automate builds and releases.

### Triggering a Release
Pushing a version tag matching `v*` (e.g. `v1.0.1`) triggers the `.github/workflows/release.yml` pipeline:

```bash
git add .
git commit -m "chore: version bump to 1.0.1"
git tag v1.0.1
git push origin main --tags
```

### Pipeline Actions
1.  **Environment Setup**: Installs Rust stable, Node.js, and compiles the Rust core to WebAssembly.
2.  **NPM Publication**: Publishes the compiled package (including `host.js`, `worker.js`, `presets.json`, and `.wasm` binary) to the NPM registry under `particle-overlay`.
3.  **GitHub Release**: Generates a GitHub Release corresponding to the pushed tag and attaches `particle_overlay.wasm` as a release asset.

### Credentials Configuration
The workflow requires a repository secret named **`NPM_TOKEN`**:
1.  Generate a **Classic Automation Token** on [npmjs.com](https://www.npmjs.com/).
2.  In the GitHub repo: Go to **Settings** $\rightarrow$ **Secrets and variables** $\rightarrow$ **Actions**.
3.  Add **New repository secret**: Name: `NPM_TOKEN`, Value: NPM access token.

---

## 5. CDN Distribution (jsDelivr)

Once the NPM package is published, clients can fetch the pre-compiled WebAssembly binary directly from jsDelivr's global edge network without locally compiling:

```
https://cdn.jsdelivr.net/npm/particle-overlay@VERSION/dist/particle_overlay.wasm
```
*Always pin a specific tag version (e.g. `@1.0.1`) rather than `@latest` in production web hosts to prevent cache mismatches.*
