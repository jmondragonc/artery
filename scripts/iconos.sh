#!/usr/bin/env bash
# Crea artery.icns y artery.ico a partir de artery.svg. En macOS, con `rsvg-convert`. Solo si cambia el dibujo.
set -euo pipefail
cd "$(dirname "$0")/../recursos"
dir=$(mktemp -d); trap 'rm -rf "$dir"' EXIT
mkdir "$dir/artery.iconset"
for t in 16 32 128 256 512; do
  rsvg-convert -w $t -h $t artery.svg -o "$dir/artery.iconset/icon_${t}x${t}.png"
  rsvg-convert -w $((t * 2)) -h $((t * 2)) artery.svg -o "$dir/artery.iconset/icon_${t}x${t}@2x.png"
done
iconutil -c icns "$dir/artery.iconset" -o artery.icns
for t in 16 24 32 48 64 256; do rsvg-convert -w $t -h $t artery.svg -o "$dir/$t.png"; done
python3 -c '
import struct, sys
dir, tallas = sys.argv[1], [16, 24, 32, 48, 64, 256]
datos = [open(f"{dir}/{t}.png", "rb").read() for t in tallas]
cabecera, donde = struct.pack("<HHH", 0, 1, len(tallas)), 6 + 16 * len(tallas)
for t, d in zip(tallas, datos):
    cabecera += struct.pack("<BBBBHHII", t % 256, t % 256, 0, 0, 1, 32, len(d), donde)
    donde += len(d)
open("artery.ico", "wb").write(cabecera + b"".join(datos))
' "$dir"
