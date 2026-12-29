#!/usr/bin/env bash
# vsql-mbt playground build: moon js bundle -> static playground dir.
# Zero build dependencies: moon toolchain only.
set -euo pipefail
cd "$(dirname "$0")/.."
moon build --target js
mkdir -p playground
cp _build/js/debug/build/adapters/playground/playground.js playground/playground.js
echo "ok: playground/playground.js"
