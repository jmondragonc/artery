#!/usr/bin/env bash
# Compila Artery y lo instala para este usuario: ejecutable, icono, menú de aplicaciones y escritorio.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/opt/blood-0.0.28:$PATH"
bin="$HOME/.local/bin/artery"
menu="$HOME/.local/share/applications"
iconos="$HOME/.local/share/icons/hicolor/scalable/apps"
mkdir -p "$(dirname "$bin")" "$menu" "$iconos"
tmp=$(mktemp -d)
trap 'rm -rf "${tmp:?}"' EXIT
blood build cliente.main -o "$tmp/artery"
# `install` crea un archivo nuevo: una ventana abierta sigue con la versión anterior sin romperse.
install -m 755 "$tmp/artery" "$bin"
install -m 644 recursos/artery.svg "$iconos/artery.svg"
sed "s#@BIN@#$bin#" recursos/artery.desktop > "$tmp/artery.desktop"
desktop-file-validate "$tmp/artery.desktop"
install -m 644 "$tmp/artery.desktop" "$menu/artery.desktop"
escritorio=$(xdg-user-dir DESKTOP 2>/dev/null || true)
if [ -n "$escritorio" ] && [ "$escritorio" != "$HOME" ] && [ -d "$escritorio" ]; then
  install -m 755 "$tmp/artery.desktop" "$escritorio/artery.desktop"
fi
# Restos del nombre anterior.
rm -f "$HOME/.local/bin/phoenix-ftp" "$menu/phoenix-ftp.desktop" "$iconos/phoenix-ftp.svg"
if [ -n "$escritorio" ]; then rm -f "$escritorio/phoenix-ftp.desktop"; fi
update-desktop-database "$menu" 2>/dev/null || true
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 >/dev/null 2>&1 || true
echo "Artery instalado. Búscalo en el menú de aplicaciones."
