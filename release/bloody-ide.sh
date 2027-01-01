#!/usr/bin/env bash
set -euo pipefail
[[ $PRODUCT == bloody-ide && $STAGE == /* && -d $STAGE && -n $VERSION ]]
[[ $(uname -sm) == 'Linux x86_64' ]]

case "$TARGET" in
    web-any|linux-x64) ;;
    *) echo "Unsupported IDE target $TARGET" >&2; exit 1 ;;
esac

python3 -m venv "$RUNNER_TEMP/ide-env"
source "$RUNNER_TEMP/ide-env/bin/activate"
python3 -m pip install playwright==1.62.0
python3 -m playwright install --with-deps chromium

if [[ $TARGET == web-any ]]; then
    make check-web
    unzip -q Bloide-Pages.zip -d "$STAGE"
    test -s "$STAGE/index.html"
    test -s "$STAGE/classic.html"
    test -s "$STAGE/Bloide-Web.zip"
    exit 0
fi

sudo apt-get update -qq
sudo apt-get install -y --no-install-recommends clang-19 lld-19 \
    libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev \
    libfreetype-dev libharfbuzz-dev libfontconfig-dev ffmpeg \
    xz-utils unzip xvfb xauth xdotool
export BLOOD_CC=/usr/bin/clang-19 BLOIDE_FETCH_WGPU=1
make check-desktop
bash desktop/build.sh release

python3 -m pip install fonttools==4.59.0 brotli==1.1.0
npm install --prefix browser/host --no-save --no-package-lock sharp@0.35.6
archive="$PWD/.build/bloide.tar.gz"
bash desktop/package-linux.sh "$PWD/.build" "$archive"
bash desktop/test-linux.sh "$archive"

# Keep the tested launcher, runtime, extensions and licences together.
tar -xzf "$archive" -C "$STAGE"
app="$STAGE/Bloide-v$VERSION"
mv "$STAGE/Bloide-v11" "$app"
sed -i "s/Bloide-v11/Bloide-v$VERSION/g; s/x86_64-v11/x86_64-v$VERSION/g" "$app/README.md"
test -x "$app/bloide"
test -x "$app/runtime/bloide"
