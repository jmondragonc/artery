#!/usr/bin/env bash
# empaquetar-linux.sh <ejecutable> <carpeta de salida>
# Crea el .deb para Debian 13 y los sistemas basados en él, con rclone y wgpu-native dentro.
# Necesita dpkg-deb, patchelf, objdump, curl y unzip.
set -euo pipefail
exe=$(cd "$(dirname "$1")" && pwd)/$(basename "$1"); mkdir -p "$2"; salida=$(cd "$2" && pwd)
cd "$(dirname "$0")/.."
version=$(cat VERSION)
dir=$(mktemp -d); trap 'rm -rf "${dir:?}"' EXIT
raiz="$dir/raiz"; lib="$raiz/usr/lib/artery"; doc="$raiz/usr/share/doc/artery"

paquete=rclone-v1.76.1-linux-amd64
curl -fsSL --retry 3 -o "$dir/rclone.zip" "https://downloads.rclone.org/v1.76.1/$paquete.zip"
echo "$(awk -v a="$paquete.zip" '$2 == a { print $1 }' recursos/rclone.sha256)  $dir/rclone.zip" | sha256sum -c -
unzip -q "$dir/rclone.zip" -d "$dir/rclone"

# Artery busca rclone junto a su ejecutable, así que los dos van en la misma carpeta.
install -Dm755 "$exe" "$lib/artery"
install -Dm755 "$dir/rclone/$paquete/rclone" "$lib/rclone"
install -Dm644 /usr/local/lib/libwgpu_native.so "$lib/libwgpu_native.so"
patchelf --set-rpath '$ORIGIN' "$lib/artery"
mkdir -p "$raiz/usr/bin"; ln -s ../lib/artery/artery "$raiz/usr/bin/artery"
install -Dm644 recursos/artery.svg "$raiz/usr/share/icons/hicolor/scalable/apps/artery.svg"
mkdir -p "$raiz/usr/share/applications"
sed 's#@BIN@#artery#' recursos/artery.desktop > "$raiz/usr/share/applications/artery.desktop"
install -Dm644 LICENSE "$doc/copyright"
install -Dm644 -t "$doc/licenses" recursos/licencias/*
find "$raiz" -type d -exec chmod 755 {} +
chmod 644 "$raiz/usr/share/applications/artery.desktop"

# La versión de glibc más nueva que piden los dos ejecutables enlazados con ella.
glibc=$(objdump -T "$lib/artery" "$lib/libwgpu_native.so" | grep -oE 'GLIBC_[0-9.]+' | sort -uV | tail -1)
mkdir "$raiz/DEBIAN"
cat > "$raiz/DEBIAN/control" <<FIN
Package: artery
Version: $version
Architecture: amd64
Maintainer: jmondragonc <jmondragonc@users.noreply.github.com>
Installed-Size: $(du -sk "$raiz/usr" | cut -f1)
Depends: libc6 (>= ${glibc#GLIBC_}), libgcc-s1, libfontconfig1, libfreetype6, libharfbuzz0b, libwayland-client0, libxcb1, libxcb-randr0, libxkbcommon0, libvulkan1, mesa-vulkan-drivers | vulkan-icd, fonts-dejavu-core, ca-certificates, libglib2.0-bin, libnotify-bin, libsecret-tools, openssh-client, util-linux
Recommends: fonts-noto-cjk
Section: net
Priority: optional
Homepage: https://github.com/jmondragonc/artery
Description: two-pane SFTP, FTP and FTPS client
 Artery copies files between your computer and a server by dragging them,
 opens server files in your own apps and uploads them when you save.
 Passwords are kept in the system keychain.
FIN
dpkg-deb --root-owner-group --build "$raiz" "$salida/artery_${version}_amd64.deb"
