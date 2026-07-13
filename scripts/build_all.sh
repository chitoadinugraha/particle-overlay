#!/bin/bash
# Linux Build Script for Particle Overlay Monorepo
# Compiles Rust core to WebAssembly and copies it to packages/js/dist/

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "1. Building WebAssembly core using wasm-pack..."
cd "$PROJECT_ROOT/core"

if command -v wasm-pack &> /dev/null; then
    wasm-pack build --target web --out-dir temp_pkg
else
    echo "Error: wasm-pack is not installed. Please install it."
    exit 1
fi

echo "2. Copying WebAssembly binary to packages/js/dist/..."
JS_DIST="$PROJECT_ROOT/packages/js/dist"
mkdir -p "$JS_DIST"

cp "$PROJECT_ROOT/core/temp_pkg/particle_overlay_bg.wasm" "$JS_DIST/particle_overlay.wasm"
rm -rf "$PROJECT_ROOT/core/temp_pkg"

echo "Build complete! WebAssembly binary is now ready in packages/js/dist/"
