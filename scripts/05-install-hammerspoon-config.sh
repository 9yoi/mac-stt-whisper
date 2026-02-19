#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${REPO_ROOT}/hammerspoon/init.lua"
DST_DIR="${HOME}/.hammerspoon"
DST="${DST_DIR}/init.lua"

mkdir -p "${DST_DIR}"
cp "${SRC}" "${DST}"

echo "Installed Hammerspoon config to ${DST}"
