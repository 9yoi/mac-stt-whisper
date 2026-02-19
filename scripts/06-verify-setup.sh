#!/usr/bin/env bash
set -euo pipefail

check_bin() {
  local name="$1"
  if command -v "$name" >/dev/null 2>&1; then
    echo "[ok] ${name}: $(command -v "$name")"
  else
    echo "[missing] ${name}"
  fi
}

check_file() {
  local path="$1"
  if [[ -f "$path" ]]; then
    echo "[ok] file: $path"
  else
    echo "[missing] file: $path"
  fi
}

check_bin brew
check_bin sox
check_bin whisper-cli

CONFIG_PATH="${HOME}/.hammerspoon/init.lua"
check_file "${CONFIG_PATH}"

if [[ -f "${CONFIG_PATH}" ]]; then
  MODEL_SUFFIX="$(sed -n 's|^local model = os.getenv("HOME") .. "\(.*\)"|\1|p' "${CONFIG_PATH}" | head -n 1)"
  if [[ -n "${MODEL_SUFFIX}" ]]; then
    check_file "${HOME}${MODEL_SUFFIX}"
  else
    echo "[warn] Could not parse model path from ${CONFIG_PATH}"
  fi
fi

echo "If missing items remain, rerun previous scripts."
