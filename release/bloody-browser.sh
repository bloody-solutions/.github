#!/usr/bin/env bash
set -euo pipefail
[[ $PRODUCT == bloody-browser && -d $STAGE && -n $VERSION ]]

case "$TARGET" in
    linux-x64)
        [[ $(uname -sm) == 'Linux x86_64' ]]
        make check
        sudo apt-get update -qq
        sudo apt-get install -y --no-install-recommends libwebkit2gtk-4.1-dev \
            libjson-glib-dev libgtk-3-dev xvfb xauth x11-utils libxtst6 librsvg2-common
        make -j2
        WEBKIT_DISABLE_COMPOSITING_MODE=1 make smoke
        cp -R build/bloody-browser build/ui "$STAGE/"
        test -x "$STAGE/bloody-browser"
        test -s "$STAGE/ui/index.html"
        ;;
    windows-x64)
        [[ $RUNNER_OS == Windows && $RUNNER_ARCH == X64 ]]
        dotnet publish windows/BloodyBrowser.csproj -c Release -r win-x64 \
            --self-contained false -p:Version="$VERSION" -o build
        python tests/launch.py build/BloodyBrowser.exe
        cp -R build/. "$STAGE/"
        test -s "$STAGE/BloodyBrowser.exe"
        test -s "$STAGE/ui/index.html"
        ;;
    macos-arm64|macos-x64)
        arch=arm64
        if [[ $TARGET == macos-x64 ]]; then arch=x86_64; fi
        [[ $(uname -sm) == "Darwin $arch" ]]
        sh macos/build.sh
        app="build/Bloody Browser.app"
        binary="$app/Contents/MacOS/BloodyBrowser"
        plist="$app/Contents/Info.plist"
        # Apple requires a numeric short version. Keep the full SemVer alongside it.
        plutil -replace CFBundleShortVersionString -string "${VERSION%%[-+]*}" "$plist"
        plutil -insert BloodyReleaseVersion -string "$VERSION" "$plist"
        # Produce one package per architecture and test that exact signed slice.
        xcrun lipo "$binary" -thin "$arch" -output "$binary.native"
        mv "$binary.native" "$binary"
        codesign --force --sign - --entitlements macos/Browser.entitlements "$app"
        codesign --verify --strict "$app"
        python3 tests/launch.py "$binary"
        ditto "$app" "$STAGE/Bloody Browser.app"
        ;;
    *) echo "Unsupported Browser target $TARGET" >&2; exit 1 ;;
esac
