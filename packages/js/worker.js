/**
 * Particle Overlay - Web Worker
 * Performs physics calculations and renders directly to the OffscreenCanvas.
 */

let canvas = null;
let ctx = null;
let wasm = null;
let animFrameId = null;
let presetId = null;
let params = null;

self.onmessage = async function(e) {
  const { action, canvas: transferredCanvas, presetId: nextPresetId, params: nextParams } = e.data;

  if (action === 'start') {
    canvas = transferredCanvas;
    ctx = canvas.getContext('2d');
    presetId = nextPresetId;
    params = nextParams;
    
    // Load and compile WASM
    wasm = await initWasm();
    if (wasm) {
      startLoop();
    }
  } else if (action === 'update') {
    params = nextParams;
    if (wasm && presetId) {
      wasm.overlay_init(presetId, JSON.stringify(params ?? {}), canvas.width, canvas.height);
    }
  } else if (action === 'stop') {
    if (animFrameId) {
      cancelAnimationFrame(animFrameId);
    }
    self.close();
  }
};

async function initWasm() {
  try {
    // Load the WASM binary (CDNs can serve this dynamically)
    const response = await fetch('./dist/particle_overlay.wasm');
    const bytes = await response.arrayBuffer();
    const { instance } = await WebAssembly.instantiate(bytes, {});
    return instance.exports;
  } catch (err) {
    console.error("Failed to load particle-overlay WASM in worker:", err);
    return null;
  }
}

function startLoop() {
  // Initialize the engine inside WASM
  if (!wasm.overlay_init(presetId, JSON.stringify(params ?? {}), canvas.width, canvas.height)) {
    console.error(`WASM overlay_init failed for preset: ${presetId}`);
    return;
  }

  const tick = () => {
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    
    // 1. Advance physics inside WASM
    const count = wasm.overlay_tick(1 / 60);

    // 2. Read direct memory pointer
    const stride = wasm.overlay_particle_stride();
    const ptr = wasm.overlay_particles_ptr();
    const mem = wasm.memory.buffer;
    const floats = new Float32Array(mem, ptr, count * stride);

    // 3. Draw particles directly from WASM memory view
    // Note: Rendering paths for custom kinds (LINE, GLYPH, SAKURA, LEAF, etc.) 
    // are implemented in host.js, or can be drawn here.
    for (let i = 0; i < count; i++) {
      const o = i * stride;
      const kind = floats[o];
      const x = floats[o + 1];
      const y = floats[o + 2];
      const a = floats[o + 3];
      const b = floats[o + 4];
      const rot = floats[o + 5];
      const opacity = floats[o + 6];
      const color = colorFromU32(floats[o + 7]);

      ctx.globalAlpha = opacity;
      
      // Simple fallback drawing: draw circle
      ctx.beginPath();
      ctx.arc(x, y, a || 4, 0, Math.PI * 2);
      ctx.fillStyle = color;
      ctx.fill();
    }

    ctx.globalAlpha = 1;
    animFrameId = requestAnimationFrame(tick);
  };

  tick();
}

function colorFromU32(n) {
  const v = n >>> 0;
  const r = (v >> 16) & 0xff;
  const g = (v >> 8) & 0xff;
  const b = v & 0xff;
  return `rgb(${r},${g},${b})`;
}
