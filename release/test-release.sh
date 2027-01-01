#!/usr/bin/env bash
# Run from kit/release. Stage fixtures and mock GitHub calls in a temporary directory.
set -euo pipefail
kit=$PWD
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
export GITHUB_OUTPUT="$work/output" PATH="$work:$PATH"
unset GH_TOKEN GITHUB_TOKEN
cat > gh <<'MOCK'
#!/usr/bin/env bash
set -eu
echo "$1 $2" >> ../calls
case "$1 $2" in
  "api repos/$GITHUB_REPOSITORY/commits/$GITHUB_REF_NAME") echo "${REMOTE_SHA:-$GITHUB_SHA}" ;;
  "release view") [[ $3 == "$GITHUB_REF_NAME" && ${EXISTS:-false} == true ]] ;;
  "release create") printf '%s\n' "$@" > ../created ;;
  *) exit 2 ;;
esac
MOCK
chmod +x gh

plan() {
  : > "$GITHUB_OUTPUT"
  PROFILE=$1 bash "$kit/plan.sh"
  MATRIX=$(sed -n 's/^matrix=//p' "$GITHUB_OUTPUT")
  [[ $(jq -er '[.include[].target] | join(" ")' <<< "$MATRIX") == "$2" ]]
  jq -e 'all(.include[]; .runner | length > 0)' <<< "$MATRIX" >/dev/null
}
export MATRIX
if PROFILE=unknown bash "$kit/plan.sh"; then exit 1; fi
for profile in linux cli server tool chat desktop; do plan "$profile" linux-x64; done
plan os os-x64
plan ide "linux-x64 web-any"
plan browser "linux-x64 macos-arm64 macos-x64 windows-x64"

export GITHUB_REPOSITORY=example/app GITHUB_SERVER_URL=https://example.invalid
export PRODUCT=app GITHUB_EVENT_NAME=push GITHUB_SHA=abc123 PUBLISH=true
prepare() {
  export VERSION=$1 PRERELEASE=$2 GITHUB_REF_NAME="v$1" GITHUB_REF="refs/tags/v$1"
  rm -rf dist calls created
  mkdir dist
  for suffix in linux-x64.tar.gz macos-{arm64,x64}.tar.gz windows-x64.zip; do
    echo test > "dist/app-v$1-$suffix"
  done
}
reject() {
  if bash "$kit/ship.sh" >/dev/null; then echo "Unexpected release success" >&2; exit 1; fi
  [[ ! -e created ]]
  rm -f dist/SHA256SUMS
}
prepare 1.0.0 false
MATRIX='{' reject
MATRIX='{"include":[]}' reject
MATRIX='{"include":[{"target":"../bad"}]}' reject
touch dist/unexpected
reject
rm dist/unexpected dist/*windows-x64.zip
reject
touch dist/app-v1.0.0-windows-x64.zip
reject
ln -sf app-v1.0.0-linux-x64.tar.gz dist/app-v1.0.0-windows-x64.zip
reject
[[ ! -e calls ]]

prepare 1.0.0 false
PUBLISH=false GITHUB_EVENT_NAME=workflow_dispatch bash "$kit/ship.sh"
[[ ! -e calls ]]
(cd dist && sha256sum -c SHA256SUMS)

prepare 1.0.0 false
GITHUB_REF=refs/heads/main reject
[[ ! -e calls ]]
REMOTE_SHA=def456 reject
[[ $(wc -l < calls) == 1 ]]
EXISTS=true reject
grep -Fx 'release view' calls

publish() {
  prepare "$1" "$2"
  bash "$kit/ship.sh"
  (cd dist && [[ $(wc -l < SHA256SUMS) == 4 ]] && sha256sum -c SHA256SUMS)
  for arg in "v$1" --verify-tag --generate-notes SHA256SUMS; do grep -Fxq -- "$arg" created; done
  for file in dist/app-*; do grep -Fxq -- "${file#dist/}" created; done
  if grep -Fxq -- --prerelease created; then [[ $2 == true ]]; else [[ $2 == false ]]; fi
}
publish 1.0.0-rc.1 true
publish 1.0.0 false
