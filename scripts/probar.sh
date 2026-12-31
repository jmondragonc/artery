#!/usr/bin/env bash
# Abre la app con una carpeta personal temporal y un servidor SFTP local desechable.
# No usa tus servidores, tus claves ni tu known_hosts. KWallet sí es el tuyo si guardas una contraseña.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/opt/blood-0.0.28:$PATH"
rclone="$HOME/.local/opt/rclone-1.76.1/rclone"
dir=$(mktemp -d)
servidor=
trap '[ -n "$servidor" ] && kill "$servidor" 2>/dev/null; rm -rf "$dir"' EXIT

if [ "${1:-}" != "--sin-ventana" ]; then blood build cliente.main -o "$dir/cliente"; fi

mkdir -p "$dir/sftp/public/año nuevo" "$dir/sftp/public/assets" "$dir/casa/.config/artery"
mkdir -m 700 "$dir/casa/.ssh"
echo hola > "$dir/sftp/public/envíos.html"
echo hola > "$dir/sftp/public/señal ñandú.txt"
head -c 300000 /dev/urandom > "$dir/sftp/public/portada.webp"
echo local > "$dir/casa/archivo local.txt"
ssh-keygen -q -t ed25519 -N '' -f "$dir/casa/.ssh/id_ed25519"
HOME="$dir/casa" RCLONE_CONFIG=/dev/null "$rclone" serve sftp "$dir/sftp" --addr 127.0.0.1:0 \
  --user prueba --authorized-keys "$dir/casa/.ssh/id_ed25519.pub" >"$dir/sftp.log" 2>&1 &
servidor=$!
puerto=
for _ in $(seq 50); do
  puerto=$(ss -ltnp | grep "pid=$servidor," | grep -o '127\.0\.0\.1:[0-9]*' | cut -d: -f2 || true)
  [ -n "$puerto" ] && break
  sleep 0.1
done
[ -n "$puerto" ] || { cat "$dir/sftp.log"; exit 1; }
printf '[{"id":"prueba","nombre":"Servidor de prueba","protocolo":"Sftp","equipo":"127.0.0.1","puerto":"%s","usuario":"prueba","carpeta":"/public","acceso":"Clave","archivo_clave":"~/.ssh/id_ed25519"}]' \
  "$puerto" > "$dir/casa/.config/artery/servidores.json"
echo "Servidor de prueba listo en 127.0.0.1:$puerto, usuario prueba."
[ "${1:-}" = "--sin-ventana" ] && exit 0

HOME="$dir/casa" CLIENTE_RCLONE="$rclone" "$dir/cliente"
