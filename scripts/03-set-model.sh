#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <model-file-name>"
  echo "Example: $0 ggml-large-v3.bin"
  exit 1
fi

MODEL_NAME="$1"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="${REPO_ROOT}/hammerspoon/init.lua"

if [[ ! -f "${TEMPLATE}" ]]; then
  echo "Template not found: ${TEMPLATE}"
  exit 1
fi

if [[ ! -f "${HOME}/.local/share/whisper/${MODEL_NAME}" ]]; then
  echo "Model file not found: ${HOME}/.local/share/whisper/${MODEL_NAME}"
  echo "Download it first with: ./scripts/02-download-model.sh ${MODEL_NAME}"
  exit 1
fi

sed -i '' -E "s|/\.local/share/whisper/ggml-[^/]+\.bin|/.local/share/whisper/${MODEL_NAME}|" "${TEMPLATE}"

echo "Updated template model to ${MODEL_NAME}"
echo "Now run: ./scripts/05-install-hammerspoon-config.sh"
