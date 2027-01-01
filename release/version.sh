#!/usr/bin/env bash
# Run from the shared release directory. Never source the caller's manifests.
set -euo pipefail
versions=()
read -ra paths <<< "${MANIFESTS:-}"
for path in "${paths[@]}"; do
  [[ $path =~ ^([a-zA-Z0-9_-]+/)*package\.blood$ ]]
  file="../../src/$path"
  [[ -f $file && ! -L $file ]]
  version=$(sed -nE 's/^[[:space:]]*version:[[:space:]]*"([^"]+)"[[:space:]]*$/\1/p' "$file")
  [[ -n $version ]] || { echo "Missing version in $path" >&2; exit 1; }
  versions+=("$version")
done

# A branch rehearsal uses the declared product version or a local test version.
tag="v${versions[0]:-0.1.0}"
if [[ $GITHUB_REF_TYPE == tag ]]; then tag=$GITHUB_REF_NAME; fi
./gate "$tag" "${versions[@]}" >> "$GITHUB_OUTPUT"
