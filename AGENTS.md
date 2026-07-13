# Developer & Agent Guide: Creating New Particle Overlays

This document describes the step-by-step workflow for adding a new visual particle effect preset (e.g., *sakura-drift*, *fireflies*) to the `particle-overlay` monorepo.

---

## 🛠️ Step 1: Define the Preset Schema

All effects are driven by parameter configurations (density, speed, size, color, etc.). Define your parameters in the shared presets manifest file:

*   **File**: `packages/flutter/assets/presets.json` (and sync to NPM target)
*   **JSON Format**:
    ```json
    {
      "id": "new-preset-id",
      "name": "Friendly Preset Name",
      "description": "Short explanation of the particle animation",
      "icon": "iconify://mdi:some-icon-name",
      "parameters": [
        { "key": "density", "label": "Particle Count", "type": "number", "min": 5, "max": 100, "step": 5, "default": 20 },
        { "key": "speed", "label": "Animation Speed", "type": "number", "min": 0.5, "max": 5, "step": 0.1, "default": 1.5 },
        { "key": "color", "label": "Tint Color", "type": "color", "default": "#ffffff" }
      ]
    }
    ```

---

## ⚙️ Step 2: Implement Physics in the Rust Core

Write the particle spawning, boundary resetting, and update calculations in the Rust physics core. This keeps calculation off the JavaScript main thread.

*   **File**: `core/src/lib.rs`
*   **Workflow**:
    1.  Add a check in the tick function for your new preset:
        ```rust
        #[wasm_bindgen]
        pub fn tick_simulation(dt: f32, preset_id: &str, params_json: &str) -> usize {
            unsafe {
                // Parse params_json to configure velocity/wind
                // Loop through PARTICLES array and apply delta time physics
                // Reset particles when they go offscreen based on screen boundaries
                PARTICLES.len()
            }
        }
        ```
    2.  Use standard trigonometric swaying or gravity equations inside Rust for high performance.

---

## 🌐 Step 3: Implement Web Render logic

If your overlay requires custom drawing shapes (like drawing a leaf, sakura blossom, emoji glyph, or digital columns), update the rendering logic in the JS Web Worker.

*   **File**: `packages/js/worker.js`
*   **Workflow**:
    *   Read the particle properties out of the WASM `Float32Array` heap.
    *   Add your custom rendering canvas drawing path (using context `ctx` operations like `ellipse`, `bezierCurveTo`, or `fillText`):
        ```javascript
        if (kind === KIND_GLYPH) {
          ctx.font = `${size}px sans-serif`;
          ctx.fillText(charStr, x, y);
        } else if (kind === KIND_LEAF) {
          // Custom canvas path drawing a leaf...
        }
        ```

---

## 📱 Step 4: Implement Flutter Render logic

On Flutter, the Dart layer binds to the Rust memory pointers using FFI.

*   **File**: `packages/flutter/lib/particle_overlay.dart`
*   **Workflow**:
    *   Initialize the FFI bindings.
    *   Feed the `ParticleStruct` pointer list into a Flutter `CustomPainter`.
    *   Trigger paints by looping through the pointers and drawing them to the Flutter `Canvas` object.

---

## ⚡ Step 5: Compile & Build

Once the code changes are complete, run the build script to compile Rust to WebAssembly and copy the binary to the distribution package:

```powershell
./scripts/build_all.ps1
```
