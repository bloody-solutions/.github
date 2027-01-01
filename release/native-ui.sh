#!/usr/bin/env bash
set -euo pipefail
[[ $PROFILE == desktop || $PROFILE == chat ]]
[[ $TARGET == linux-x64 && $(uname -sm) == 'Linux x86_64' ]]
[[ $PRODUCT =~ ^[a-z0-9][a-z0-9-]*$ && $STAGE == /* && -d $STAGE && -n $VERSION ]]

sudo apt-get update -qq
sudo apt-get install -y --no-install-recommends clang-19 lld-19 patchelf unzip \
  libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev libvulkan1 \
  libfreetype-dev libharfbuzz-dev libfontconfig-dev mesa-vulkan-drivers

prefix=$(mktemp -d "$RUNNER_TEMP/wgpu.XXXXXXXX")
trap 'rm -rf "$prefix"' EXIT
fetch() {
  curl -fsSL --retry 3 --proto '=https' "$1" -o "$2"
  printf '%s  %s\n' "$3" "$2" | sha256sum -c -
}

release=https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1
fetch "$release/wgpu-linux-x86_64-release.zip" "$prefix/wgpu.zip" \
  95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a
unzip -q "$prefix/wgpu.zip" 'include/webgpu/*.h' lib/libwgpu_native.so -d "$prefix"

# Blood clears compiler search paths. Pass them through the linker probes too.
mkdir "$prefix/bin"
export BLOOD_CPU=generic BLOOD_CC="$prefix/bin/wgpu-clang"
cat > "$BLOOD_CC" <<'CLANG'
#!/usr/bin/env bash
set -eu
prefix=$(cd "$(dirname "$0")/.." && pwd)
if [[ ${1:-} == -v && $# -le 2 ]]; then exec clang-19 "$@"; fi
exec clang-19 -Qunused-arguments -DUI_LINUX_HAS_SHELL=1 -DUI_LINUX_HAS_TEXT=1 \
  -DUI_LINUX_HAS_WGPU=1 -I"$prefix/include" -L"$prefix/lib" "-Wl,-rpath,$prefix/lib" "$@"
CLANG
chmod +x "$BLOOD_CC"
case "$PROFILE" in
  desktop)
    make ci
    binary="./$PRODUCT"
    if [[ -d lib ]]; then cp -a lib "$STAGE/"; fi
    shopt -s nullglob
    for manifest in ./*-manifest.json; do cp "$manifest" "$STAGE/"; done
    ;;
  chat)
    make check
    mkdir -p build
    binary="./build/$PRODUCT"
    blood build --release -o "$binary"
    ;;
esac

# Replace the test directory with a relative runtime path before shipping.
app="$STAGE/$PRODUCT"
file -b "$binary" | grep -q '^ELF 64-bit .*x86-64'
install -Dm755 "$binary" "$app"
install -Dm755 "$prefix/lib/libwgpu_native.so" "$STAGE/lib/libwgpu_native.so"
patchelf --set-rpath '$ORIGIN/lib' "$app"
links=$(env -u LD_LIBRARY_PATH ldd "$app")
[[ $links == *"libwgpu_native.so => $STAGE/lib/libwgpu_native.so "* && $links != *"not found"* ]] ||
  { echo "$links" >&2; exit 1; }

raw=https://raw.githubusercontent.com
lic="$STAGE/licences"
mkdir -p "$lic"
fetch "$raw/gfx-rs/wgpu-native/v29.0.1.1/LICENSE.MIT" "$lic/wgpu.MIT" \
  c7fea58d1cfe49634cd92e54fc10a9d871f4b275321a4cd8c09e449122caaeb4
fetch "$raw/gfx-rs/wgpu-native/v29.0.1.1/LICENSE.APACHE" "$lic/wgpu.APACHE" \
  a6cba85bc92e0cff7a450b1d873c0eaa2e9fc96bf472df0247a26bec77bf3ff9
fetch "$raw/anomalyco/blood/v0.0.30/LICENSE" "$lic/blood.MIT" \
  b1fe69afe2f6fe0884efc8936dab69bbdf3a319b3828a965ee1304fbd6a60021
fetch "$raw/anomalyco/blood/v0.0.30/UNICODE-LICENSE.txt" "$lic/UNICODE-LICENSE.txt" \
  e7a93b009565cfce55919a381437ac4db883e9da2126fa28b91d12732bc53d96
fetch "$raw/anomalyco/blood/v0.0.30/THIRD-PARTY-NOTICES.md" "$lic/THIRD-PARTY-NOTICES.md" \
  0be1dcd249c70068ec305d9ce9412d53a1934e66acb0cf0da09eec11f6a68f50
