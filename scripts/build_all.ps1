# Build Script for Particle Overlay Monorepo
# Compiles Rust core to WebAssembly and copies it to packages/js/dist/

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Resolve-Path (Join-Path $ScriptDir "..")

Write-Host "1. Building WebAssembly core using wasm-pack..." -ForegroundColor Cyan
cd "$ProjectRoot/core"

# Check if wasm-pack is installed
if (Get-Command wasm-pack -ErrorAction SilentlyContinue) {
    wasm-pack build --target web --out-dir temp_pkg
} else {
    Write-Host "wasm-pack is not installed. Please install it using: cargo install wasm-pack" -ForegroundColor Red
    exit 1
}

Write-Host "2. Copying WebAssembly binary to packages/js/dist/..." -ForegroundColor Cyan
$jsDist = Join-Path $ProjectRoot "packages/js/dist"
if (!(Test-Path $jsDist)) {
    New-Item -ItemType Directory -Path $jsDist | Out-Null
}

Copy-Item -Path "$ProjectRoot/core/temp_pkg/particle_overlay_bg.wasm" -Destination (Join-Path $jsDist "particle_overlay.wasm") -Force
Remove-Item -Path "$ProjectRoot/core/temp_pkg" -Recurse -Force | Out-Null

Write-Host "Build complete! WebAssembly binary is now ready in packages/js/dist/" -ForegroundColor Green
