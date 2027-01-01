#!/usr/bin/env bash
# Read packages as data. Never extract or execute them with a write token.
set -euo pipefail
cd dist
targets=$(jq -er '.include[].target' <<< "$MATRIX")
files=()
for target in $targets; do
  [[ $target =~ ^[a-z]+-[a-z0-9]+$ ]]
  ext=tar.gz
  if [[ $target == windows-x64 ]]; then ext=zip; fi
  file="$PRODUCT-v$VERSION-$target.$ext"
  [[ -f $file && -s $file && ! -L $file ]] || { echo "Missing $file" >&2; exit 1; }
  files+=("$file")
done
(( ${#files[@]} > 0 ))
[[ $(find . -mindepth 1 | wc -l) == "${#files[@]}" ]]
sha256sum "${files[@]}" | tee SHA256SUMS
if [[ $PUBLISH != true ]]; then echo "Rehearsal complete"; exit 0; fi

[[ $GITHUB_EVENT_NAME == push && $GITHUB_REF == "refs/tags/v$VERSION" ]]
[[ $GITHUB_REF_NAME == "v$VERSION" ]]
repo="repos/$GITHUB_REPOSITORY"
sha=$(gh api "$repo/commits/$GITHUB_REF_NAME" --jq .sha)
[[ $sha == "$GITHUB_SHA" ]] || { echo "Tag moved" >&2; exit 1; }
if gh release view "$GITHUB_REF_NAME" --repo "$GITHUB_REPOSITORY" >/dev/null 2>&1; then
  echo "This release already exists" >&2
  exit 1
fi
opts=()
if [[ $PRERELEASE == true ]]; then opts+=(--prerelease); fi
notes=$(printf 'Targets\n\n%s\n\n[Usage and migration notes](%s/%s/tree/%s#readme)' \
  "$(printf '%s\n' "$targets" | sed 's/^/- /')" "$GITHUB_SERVER_URL" "$GITHUB_REPOSITORY" "$GITHUB_SHA")
gh release create "$GITHUB_REF_NAME" --repo "$GITHUB_REPOSITORY" --verify-tag \
  --title "$PRODUCT $GITHUB_REF_NAME" --generate-notes --notes "$notes" \
  "${opts[@]}" "${files[@]}" SHA256SUMS
