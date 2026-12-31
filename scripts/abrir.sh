#!/usr/bin/env bash
# Compila la app si hace falta y la abre con tus servidores.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/opt/blood-0.0.28:$PATH"
app="${XDG_CACHE_HOME:-$HOME/.cache}/artery/artery"
mkdir -p "$(dirname "$app")"
if [ ! -x "$app" ] || [ -n "$(find . -maxdepth 1 \( -name '*.blood' -o -name package.lock \) -newer "$app")" ]; then
  blood build cliente.main -o "$app"
fi
exec "$app"
