#!/usr/bin/env bash
# linux.sh <carpeta del .deb> <carpeta de capturas>
# Instala el paquete en un Debian 13 limpio, lo usa con ratón y teclado y lo desinstala.
# Corre como root en un contenedor desechable.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
aqui=$(cd "$(dirname "$0")" && pwd)
deb=$(realpath "$1"/*.deb); mkdir -p "$2"; capturas=$(realpath "$2")

# Primero solo el paquete: si le falta una dependencia, lo que instala la prueba no lo esconde.
apt-get update -q
apt-get install -qy --no-install-recommends "$deb" >/dev/null
if ldd /usr/lib/artery/artery | grep 'not found'; then exit 1; fi
for x in secret-tool gio notify-send ssh-keyscan setpriv; do command -v "$x" >/dev/null || { echo "Falta $x"; exit 1; }; done

apt-get install -qy --no-install-recommends python3 python3-pyftpdlib python3-openssl openssl procps xvfb xauth xdotool imagemagick dbus dbus-bin gnome-keyring desktop-file-utils >/dev/null
desktop-file-validate /usr/share/applications/artery.desktop
export CI=true
xvfb-run -a -s '-screen 0 1400x900x24' dbus-run-session -- bash -c '
  set -e
  printf prueba | gnome-keyring-daemon --unlock --components=secrets >/dev/null
  python3 "$1/paquete.py" /usr/bin/artery /usr/lib/artery/rclone "$2"' _ "$aqui" "$capturas"

apt-get remove -qy artery >/dev/null
if [ -e /usr/bin/artery ] || [ -e /usr/lib/artery ]; then echo "La desinstalación dejó archivos"; exit 1; fi
echo "Instala, funciona y se desinstala"
