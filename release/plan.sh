#!/usr/bin/env bash
set -euo pipefail
case "$PROFILE" in
  browser) targets=(linux-x64 macos-arm64 macos-x64 windows-x64) ;;
  ide) targets=(linux-x64 web-any) ;;
  os) targets=(os-x64) ;;
  linux|cli|server|tool|chat|desktop) targets=(linux-x64) ;;
  *) echo "Unknown release profile" >&2; exit 1 ;;
esac
matrix=$(
  for target in "${targets[@]}"; do
    runner=ubuntu-24.04
    case "$target" in
      macos-arm64) runner=macos-15 ;;
      macos-x64) runner=macos-15-intel ;;
      windows-x64) runner=windows-latest ;;
      linux-x64) if [[ $PROFILE == browser ]]; then runner=ubuntu-22.04; fi ;;
    esac
    jq -cn --arg target "$target" --arg runner "$runner" '{$target, $runner}'
  done | jq -sc '{include: .}'
)
printf 'matrix=%s\n' "$matrix" >> "$GITHUB_OUTPUT"
