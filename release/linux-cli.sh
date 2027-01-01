#!/usr/bin/env bash
set -euo pipefail
[[ $TARGET == linux-x64 && $(uname -sm) == 'Linux x86_64' ]]
[[ $STAGE == /* && -d $STAGE && -n $VERSION ]]
export BLOOD_CPU=generic

stage_binary() {
  test -x "$1"
  file -b "$1" | grep -q '^ELF 64-bit .*x86-64'
  install -Dm755 "$1" "$STAGE/$1"
}

case "$PRODUCT" in
  bloody-factory)
    sudo apt-get update -qq
    sudo apt-get install -y --no-install-recommends libsqlite3-dev git curl zip unzip
    make -j3 check
    stage_binary build/factory
    "$STAGE/build/factory" --help | grep -F 'Bloody Factory'
    cp README.md OPERATIONS.md bloody-factory@.service worker.env.example "$STAGE/"
    ;;
  bloody-restish)
    for manifest in package.blood plugins/{pkcs11,redact}/package.blood; do
      actual=$(awk -F'"' '/^[[:space:]]*version:/ {print $2}' "$manifest")
      if [[ $actual != "$VERSION" ]]; then
        echo "$manifest has version '$actual', expected '$VERSION'" >&2
        exit 1
      fi
    done
    make -j3 ci
    stage_binary bloody-restish
    "$STAGE/bloody-restish" --version | grep -Fx "bloody-restish $VERSION"
    for plugin in build/restish-{csv,pkcs11,redact}; do
      stage_binary "$plugin"
    done
    cp --parents README.md plugins/README.md plugins/{pkcs11,redact}/README.md \
      bench/README.md src/{bulk,csv,mcp}.blood prepare/patch.blood tls/{LICENSE,README.md,client_auth.blood} "$STAGE/"
    ;;
  *)
    echo "Unsupported Linux CLI $PRODUCT" >&2
    exit 1
    ;;
esac
