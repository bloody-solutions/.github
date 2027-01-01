#!/usr/bin/env bash
set -euo pipefail
[[ $PRODUCT == bloody-linux && $TARGET == linux-x64 && $(uname -sm) == 'Linux x86_64' ]]
[[ $STAGE == /* && -d $STAGE ]]

# Stamp the guest and the boot assertions together. Reject a tag from another series.
[[ $VERSION =~ ^([0-9]+\.[0-9]+)\.[0-9]+([+-][A-Za-z0-9.+-]+)?$ ]]
series=${BASH_REMATCH[1]}
release=tree/etc/os-release
grep -Fxq "VERSION_ID=\"$series\"" "$release"
grep -Fxq "PRETTY_NAME=\"Bloody Linux $series\"" "$release"
sed -i "s/^VERSION_ID=.*/VERSION_ID=\"$VERSION\"/" "$release"
marker="(Bloody Linux +)${series/./[.]}([^0-9A-Za-z.+-]|$)"
for path in "$release" system/mounts.blood host/vm_smoke.blood README.md; do
  expected=1
  if [[ $path == host/vm_smoke.blood ]]; then expected=2; fi
  [[ $(grep -Ec "$marker" "$path") == "$expected" ]]
  sed -Ei "s/$marker/\\1$VERSION\\2/g" "$path"
done

sudo apt-get update -qq
sudo apt-get install -y --no-install-recommends bc binutils bison curl flex gcc glibc-source \
  libc6-dev libelf-dev libssl-dev make perl python3 qemu-system-x86 seabios tar xz-utils

# Use the kernel archive and checksum pinned in the project's Blood builder.
unset KERNEL
make check
make smoke
test -s build/bloody-linux.img
install -m644 build/bloody-linux.img "$STAGE/"
cp -R README.md BUILD.md SOURCES.md BENCHMARKS.md PROCESS.md PROFILES.md PERFORMANCE.md kernel.config host notices "$STAGE/"
printf "%s\n" "To boot the packaged disk, see Run a built disk elsewhere in BUILD.md." > "$STAGE/START.txt"

# Preserve the exact build inputs and guest objects for relinking.
cp build/linux-*.tar.xz "$STAGE/"
cp build/kernel-*/.config "$STAGE/kernel-full.config"
tar -C /usr/src -czf "$STAGE/glibc-source.tar.gz" glibc
tar -czf "$STAGE/source.tar.gz" Makefile workspace.blood kernel.config \
  apps boot host pack system tree build/{apps,init}-ir/*.o
