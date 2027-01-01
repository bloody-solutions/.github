#!/usr/bin/env bash
set -euo pipefail
[[ $PRODUCT =~ ^[a-zA-Z0-9][a-zA-Z0-9_-]*$ && $VERSION =~ ^[0-9][0-9A-Za-z.+-]+$ ]]
[[ $TARGET =~ ^[a-z]+-[a-z0-9]+$ ]]
kit="$PWD/kit/release"
out="$PWD/dist"
export STAGE="$PWD/stage"
mkdir "$STAGE" "$out"
cd src
case "$PROFILE" in
  linux|os|browser|ide) script="bloody-$PROFILE" ;;
  cli) script=linux-cli ;;
  tool|server) script=tools ;;
  desktop|chat) script=native-ui ;;
  *) exit 1 ;;
esac
if [[ $PROFILE != browser && $TARGET != web-any ]]; then
  export BLOOD_CC=/usr/bin/clang-19 CLANG=/usr/bin/clang-19
  if [[ $PROFILE != chat && $PROFILE != desktop && $PROFILE != ide ]]; then
    sudo apt-get update -qq
    sudo apt-get install -y --no-install-recommends clang-19 lld-19
  fi
fi
bash "$kit/$script.sh"
[[ -n $(ls -A "$STAGE") ]]
printf '%s\n' "$VERSION" > "$STAGE/VERSION"
printf '%s\n' "$GITHUB_SHA" > "$STAGE/REVISION"
if [[ $PROFILE != browser && $TARGET != web-any ]]; then
  cp "$kit/Blood-MIT.txt" "$STAGE/"
fi
for file in LICENSE* NOTICE* README.md; do
  if [[ -f $file && ! -e "$STAGE/$file" ]]; then cp "$file" "$STAGE/"; fi
done
if [[ -d notices && ! -d $STAGE/notices ]]; then cp -R notices "$STAGE/"; fi
cd "$STAGE"
name="$PRODUCT-v$VERSION-$TARGET"
if [[ $TARGET == windows-x64 ]]; then
  7z a -tzip "$out/$name.zip" .
  7z t "$out/$name.zip"
else
  tar -czf "$out/$name.tar.gz" .
  tar -tzf "$out/$name.tar.gz" > /dev/null
fi
