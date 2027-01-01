#!/usr/bin/env bash
set -euo pipefail
[[ $TARGET == linux-x64 && $(uname -sm) == 'Linux x86_64' ]]
[[ $BINARY =~ ^[a-z][a-z0-9-]*$ ]]
export BLOOD_CPU=generic
make check
test -x "bin/$BINARY"
file -b "bin/$BINARY" | grep -q '^ELF 64-bit .*x86-64'
install -Dm755 "bin/$BINARY" "$STAGE/bin/$BINARY"
if [[ $PROFILE == server ]]; then
  install -m755 run.sh "$STAGE/"
  cp -R public "$STAGE/"
  test -s "$STAGE/public/index.html"
fi
