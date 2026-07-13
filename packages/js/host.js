/**
 * Particle Overlay - Host Manager
 * Manages OffscreenCanvas creation and offloads rendering to the Web Worker.
 */

export class ParticleOverlayHost {
  constructor(canvas, presetId, params = {}) {
    this.canvas = canvas;
    this.presetId = presetId;
    this.params = params;
    this.worker = null;
    this.init();
  }

  init() {
    if (!this.canvas.transferControlToOffscreen) {
      console.warn("OffscreenCanvas is not supported in this browser. Falling back to main-thread rendering placeholder.");
      return;
    }

    // Spawn the worker
    this.worker = new Worker(new URL('./worker.js', import.meta.url), { type: 'module' });

    // Transfer the canvas to the worker
    const offscreen = this.canvas.transferControlToOffscreen();
    this.worker.postMessage({
      action: 'start',
      canvas: offscreen,
      presetId: this.presetId,
      params: this.params
    }, [offscreen]);
  }

  updateParams(params) {
    if (this.worker) {
      this.worker.postMessage({
        action: 'update',
        params
      });
    }
  }

  destroy() {
    if (this.worker) {
      this.worker.postMessage({ action: 'stop' });
      this.worker.terminate();
      this.worker = null;
    }
  }
}
