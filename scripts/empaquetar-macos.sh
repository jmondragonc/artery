#!/usr/bin/env bash
# empaquetar-macos.sh <ejecutable> <arm64|x64> <carpeta de salida>
# Crea Artery.app con rclone dentro y la mete en un .dmg. Sin firma de desarrollador: solo la firma local que exige macOS.
set -euo pipefail
exe=$(cd "$(dirname "$1")" && pwd)/$(basename "$1"); arq=$2; mkdir -p "$3"; salida=$(cd "$3" && pwd)
cd "$(dirname "$0")/.."
version=$(cat VERSION)
dir=$(mktemp -d); trap 'rm -rf "$dir"' EXIT
app="$dir/dmg/Artery.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$dir/rclone"

case $arq in arm64) paquete=rclone-v1.76.1-osx-arm64 ;; x64) paquete=rclone-v1.76.1-osx-amd64 ;; *) echo "Arquitectura desconocida: $arq" >&2; exit 1 ;; esac
curl -fsSL --retry 3 -o "$dir/rclone.zip" "https://downloads.rclone.org/v1.76.1/$paquete.zip"
echo "$(awk -v a="$paquete.zip" '$2 == a { print $1 }' recursos/rclone.sha256)  $dir/rclone.zip" | shasum -a 256 -c -
unzip -q "$dir/rclone.zip" -d "$dir/rclone"

install -m 755 "$exe" "$app/Contents/MacOS/artery"
install -m 755 "$dir/rclone/$paquete/rclone" "$app/Contents/MacOS/rclone"
cp recursos/artery.icns "$app/Contents/Resources/"
cp -R recursos/licencias "$app/Contents/Resources/licenses"
cp LICENSE "$app/Contents/Resources/licenses/Artery.txt"
sed "s/@VERSION@/$version/g" recursos/Info.plist > "$app/Contents/Info.plist"
plutil -lint -s "$app/Contents/Info.plist"
# macOS mira estas carpetas para saber en qué idiomas mostrar sus propios menús.
for i in es en pt-BR fr de ru zh-Hans; do mkdir "$app/Contents/Resources/$i.lproj"; done
xattr -cr "$app"
codesign -f -s - "$app/Contents/MacOS/rclone"
codesign -f -s - "$app"
codesign --verify --deep --strict "$app"

ln -s /Applications "$dir/dmg/Applications"
# En las máquinas de GitHub falla a veces con «Resource busy» mientras el sistema revisa los archivos nuevos.
for intento in 1 2 3 4 5; do
  hdiutil create -volname Artery -srcfolder "$dir/dmg" -format UDZO -ov "$salida/Artery-$version-macos-$arq.dmg" && break
  [ "$intento" -lt 5 ] || exit 1
  sleep 5
done
echo "$salida/Artery-$version-macos-$arq.dmg"
