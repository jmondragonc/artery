#!/usr/bin/env bash
# Instala lo que Blood y PoraUI necesitan en Debian 13. Pide sudo.
set -euo pipefail

sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  clang-19 lld-19 \
  libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev \
  libharfbuzz-dev libfreetype-dev libfontconfig1-dev fonts-dejavu-core \
  mesa-vulkan-drivers libvulkan1 vulkan-tools

# wgpu-native 29.0.1.1, con el hash que fija PoraUI v0.4.0.
zip=wgpu-linux-x86_64-release.zip
hash=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/$zip" -o "$tmp/$zip"
echo "$hash  $tmp/$zip" | sha256sum -c -
unzip -q "$tmp/$zip" -d "$tmp/wgpu"
sudo install -Dm644 "$(find "$tmp/wgpu" -name webgpu.h -print -quit)" /usr/local/include/webgpu/webgpu.h
sudo install -Dm644 "$(find "$tmp/wgpu" -name wgpu.h -print -quit)" /usr/local/include/webgpu/wgpu.h
sudo install -Dm755 "$(find "$tmp/wgpu" -name libwgpu_native.so -print -quit)" /usr/local/lib/libwgpu_native.so
sudo ldconfig
echo "Listo."
