# Particle Overlay 🌌

A high-performance, cross-platform particle overlay rendering engine. Driven by a fast Rust physics core, it streams particle simulations directly to WebAssembly (JS/Web via OffscreenCanvas Web Workers) and native Flutter plugins (using Dart FFI) with zero-copy memory overhead.

---

## 📂 Directory Structure

The repository is structured as a monorepo to maintain code boundaries between the simulation core and client-facing plugins:

```
particle-overlay/
├── README.md                   # This documentation file
├── AGENTS.md                   # Guide for creating new particle overlays
├── core/                       # Rust simulation core
│   ├── Cargo.toml
│   └── src/
│       └── lib.rs              # Particle physics logic
├── packages/
│   ├── js/                     # NPM Package (Web Host & Worker)
│   │   ├── package.json
│   │   ├── host.js             # Main thread OffscreenCanvas manager
│   │   └── worker.js           # Web Worker running WASM simulation
│   └── flutter/                # Flutter/Dart Plugin
│       ├── pubspec.yaml
│       └── lib/
│           └── particle_overlay.dart # FFI bindings for native execution
└── scripts/
    └── build_all.ps1           # Windows PowerShell build utility
```

---

## 🎨 Included Particle Overlays

The engine supports the following particle overlay presets out-of-the-box (configurations are normalized against the schema in `presets.json`):

1.  **`falling-hearts`**: Romantic hearts drifting down with swaying rotations.
2.  **`rain-shower`**: Falling rain drops with splashing effects along the bottom boundary.
3.  **`snow-fall`**: Gentle snowflakes drifting and wobbling down the viewport.
4.  **`floating-bubbles`**: Translucent bubbles rising from the bottom with side-to-side oscillation.
5.  **`thunderstorm`**: Heavy rain paired with randomized screen-wide lightning flash effects.
6.  **`fireworks`**: Colorful bursting particles that explode from launchers and fade out.
7.  **`starry-night`**: Twinkling background stars with occasional high-speed shooting stars.
8.  **`drifting-clouds`**: Soft, low-opacity clouds floating lazily across the screen.
9.  **`matrix-rain`**: Columns of glowing green digital code characters cascading downward.
10. **`sakura-petals`**: Cherry blossom petals fluttering and spinning down with wind physics.
11. **`moonlight`**: A glowing crescent moon casting soft light beams and floating ambient dust.
12. **`autumn-leaves`**: Wind-swept leaves in warm orange and red hues drifting down.

---

## 🛠️ Getting Started

### Prerequisites

*   **Rust**: For compiling the particle core (`rustc`, `cargo`, and `wasm-pack`).
*   **Node.js / Bun**: For packaging the web module.
*   **Flutter SDK**: For running the Dart plugin.

---

## 🚀 Building & Packaging

To compile the Rust core into WebAssembly and copy it directly to the JS package, run the build script:

```powershell
./scripts/build_all.ps1
```

### 1. Publishing JS Package (NPM)
```bash
cd packages/js
npm publish
```

### 2. Publishing Flutter Plugin (pub.dev)
```bash
cd packages/flutter
flutter pub publish
```

---

## 📄 License

MIT License. See [LICENSE](LICENSE) for details.
