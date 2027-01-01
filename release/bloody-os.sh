#!/usr/bin/env bash
set -euo pipefail
[[ $PRODUCT == bloody-os && $TARGET == os-x64 && $(uname -sm) == 'Linux x86_64' ]]
[[ $STAGE == /* && -d $STAGE ]]

# The source names the major.minor series. Stamp the full validated tag in the guest and its tests.
[[ $VERSION =~ ^([0-9]+\.[0-9]+)\.[0-9]+([+-][A-Za-z0-9.+-]+)?$ ]]
series=${BASH_REMATCH[1]}
(( ${#VERSION} < 59 )) || { echo "Version would wrap the VGA banner" >&2; exit 1; }
grep -Fxq "# Bloody OS $series" README.md
marker="Bloody OS ${series/./[.]}([^0-9A-Za-z.+-]|$)"
for path in main.blood shell.blood host/vm.blood README.md; do
  expected=1
  if [[ $path == host/vm.blood ]]; then expected=2; fi
  [[ $(grep -Ec "$marker" "$path") == "$expected" ]]
  sed -Ei "s/$marker/Bloody OS $VERSION\\1/g" "$path"
done

sudo apt-get update -qq
sudo apt-get install -y --no-install-recommends binutils qemu-system-x86 seabios
make check
make smoke

# Preserve the documented path but publish the disk that just booted.
[[ $(stat -c %s build/bloody-os.img) == 1048576 ]]
install -Dm644 build/bloody-os.img "$STAGE/boot/bloody-os.img"
cp -R README.md STORAGE.md BENCHMARKS.md PERFORMANCE.md host *.blood notices "$STAGE/"
(cd "$STAGE" && sha256sum boot/bloody-os.img > SHA256SUMS)
